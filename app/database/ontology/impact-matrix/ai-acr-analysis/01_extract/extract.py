"""Stage 01: a model reads the ACR and records what it prints.

    python extract.py path/to/acr.pdf

The file must have been through stage 00 first. The model is given the
document, the prompt in extract.prompt.md and the write functions in
writes.py. It builds the graph up one call at a time. Each call is printed as
it happens and kept in the graph file as a Call node on the run.
"""
# functools.wraps copies a function's name and docstring onto its wrapper.
import functools
import json
import time
# hashlib gives the SHA-256 that names the graph file.
import hashlib
# inspect reads a function's parameter list, so it can be shortened for the model.
import inspect
# sys gives the import path and the command line arguments.
import sys
# Path handles file paths.
from pathlib import Path

# The folder this file is in: 01_extract.
HERE = Path(__file__).resolve().parent
# The folder above it: ai-acr-analysis.
CORE = HERE.parent
# The folder that holds one graph file per ACR.
RL_FILES = CORE / "rl_files"
# Both folders go on the import path, because a folder name that starts with a digit cannot be imported as a package.
for folder in (CORE, HERE):
    # Add a folder only once.
    if str(folder) not in sys.path:
        # Put it first, so these modules win over any others of the same name.
        sys.path.insert(0, str(folder))

# The one place the stages reach a model.
import acr_graph  # noqa: E402
import ai_controller  # noqa: E402
import decisions  # noqa: E402
import terms  # noqa: E402
# Turns a .pdf or .docx into text with a "[page N]" line before each page.
import document  # noqa: E402
# Loads a <name>.prompt.md file and fills in its {{name}} values.
import progress  # noqa: E402
import prompts  # noqa: E402
# Writes the Run node and the Call nodes into the graph file.
import run_log  # noqa: E402
# The 26 functions the model records with. This is writes.py in this folder.
import writes  # noqa: E402

PARSING = terms.value("Report.read_status", "parsing")
FAILED = terms.value("Report.read_status", "failed")
MODEL = terms.value("Decision.made_by", "model")
STATUS = "MATCH (r:Report) RETURN r.read_status AS status"
# What earlier runs of this stage recorded, for a run that carries on after one that was cut off.
EARLIER_CALLS = """
    MATCH (:Report)-[:HAS_RUN]->(x:Run {stage: '01_extract'})-[:HAS_CALL]->(c:Call)
    WHERE NOT c.reply STARTS WITH 'Nothing' AND NOT c.reply STARTS WITH 'Not finished'
    RETURN x.number AS run, c.sequence AS sequence, c.function AS function, c.arguments AS arguments
    ORDER BY run, sequence"""
ROW_FUNCTIONS = ("record_reported_result", "record_not_evaluated", "record_unmatched_row")
FIRST_MESSAGE = "Read the document and record what it prints."
# The most request-and-answer rounds the model gets. One round can hold many calls.
MAX_TURNS = 80
# The stop reasons of a run that was cut off: a turn that reached the output cap, and a loop that used up its turns
# while the model was still asking for calls. Such a run can be continued.
CUT_OFF = {"max_tokens": "on the output cap", "tool_use": f"after its {MAX_TURNS} turns"}


# Wraps one write function for the model. It runs once for each of the 26 functions.
def bind(function, db, report_id, run_id, calls):
    """The write function as the model sees it: without the graph file and report id, and with each call logged."""
    # The function's full parameter list, which starts with db and report_id.
    signature = inspect.signature(function)

    # Give the wrapper the original function's name and docstring, because the model is shown both.
    @functools.wraps(function)
    # The wrapper the model calls. It takes only the values the model chooses, by name.
    def bound(**values):
        # The clock before the write, so the time this call spends in the graph can be measured.
        began = time.perf_counter()
        # A report that has left 'parsing' takes no more writes. The functions match a report in 'parsing' and would
        # write nothing, and some would still answer as if they had.
        status = acr_graph.read(db, STATUS, {})[0]["status"]
        if status != PARSING:
            said = f"Nothing written: the reading of this report is over. Its status is '{status}'. Make no more calls."
        else:
            # Text passed as printed must be in the document. A call that passes other words is refused before any write.
            # Otherwise run the real write function on this report's graph file. It answers with a sentence.
            said = writes.not_printed(db, report_id, function.__name__, values) or function(db, report_id, **values)
        # Write the call into the graph file now, so a run that stops part way still leaves it behind.
        run_log.call(db, run_id, len(calls) + 1, function.__name__, values, said)   # kept in the graph as it happens
        # Keep the call in memory, with the seconds it took, so extract() can return every call at the end.
        calls.append({"function": function.__name__, "values": values, "said": said, "seconds": time.perf_counter() - began})
        # Publish the call to the poller, so a watcher sees the run move. progress.py decides what is published.
        progress.call(report_id, "01_extract", len(calls), function.__name__, values, said)
        # Print the call and its answer to the console as it happens.
        print(f"{function.__name__}({', '.join(f'{k}={v!r}' for k, v in values.items())})\n    -> {said}", flush=True)
        # Hand the sentence back to the model, which reads it before its next call.
        return said

    # Remove the link to the original function, so the SDK reads the shortened signature below and not the full one.
    del bound.__wrapped__
    # Drop the first two parameters, db and report_id. The model never sees or sets them.
    bound.__signature__ = signature.replace(parameters=list(signature.parameters.values())[2:])
    # The wrapped function, ready to be given to the model.
    return bound


def carry_on_message(db):
    """The user message for a run on a report an earlier run left at 'parsing', or None when no earlier run recorded anything.

    The earlier calls are in the graph, and the write functions refuse a repeat. The message says what is there, so the
    model goes on from the last row and does not spend its turns recording the same things again.
    """
    earlier = acr_graph.read(db, EARLIER_CALLS, {})
    if not earlier:
        return None
    counts = {}
    for call in earlier:
        counts[call["function"]] = counts.get(call["function"], 0) + 1
    lines = [FIRST_MESSAGE, "",
             "An earlier reading of this document was cut off before it ended. Everything it recorded is still held, and the "
             f"functions refuse to record a thing twice. It made {len(earlier)} calls that wrote something:", ""]
    lines += [f"- `{function}`: {count}" for function, count in counts.items()]
    rows = [json.loads(call["arguments"] or "{}") for call in earlier if call["function"] in ROW_FUNCTIONS]
    if rows:
        last = rows[-1]
        where = " ".join(part for part in (
            f"number {last['number']}" if last.get("number") else None,
            f"\"{' '.join(str(last.get('criterion_text') or '').split())[:80]}\"" if last.get("criterion_text") else None,
            f"on page {last['page']}" if last.get("page") else None,
            f"under the heading \"{last['heading_text']}\"" if last.get("heading_text") else None) if part)
        lines += ["", f"The last criteria row it recorded is {where}. Carry on from the row after it and record every row to the end "
                      "of the document, in the order printed."]
    else:
        lines += ["", "It recorded no criteria row. Record every row of the document, in the order printed."]
    lines += ["", "Then go through the parts of the document before that row and record whatever the list above shows is missing. "
                  "Do not call a function again for a thing the earlier reading recorded. End with `finish_reading` as usual."]
    return "\n".join(lines)


# The stage itself. stage_controller calls this with the path of the ACR file.
def extract(acr_path):
    """Run the model over one ACR. Returns the calls it made and what it said at the end."""
    # The full path of the ACR file.
    path = Path(acr_path).resolve()
    # The SHA-256 of the file's bytes. It is the report's id and the name of its graph file.
    sha256 = hashlib.sha256(path.read_bytes()).hexdigest()
    # The graph file stage 00 made for this ACR.
    db = RL_FILES / f"{sha256}.rl"
    # Without that file there is nothing to write into.
    if not db.exists():
        # Stop here with an exception. This is the only failure this function raises itself.
        raise FileNotFoundError(f"No graph file for {path.name}. Run stage 00 on it first.")
    # Every call the model makes is added to this list by the wrappers.
    calls = []
    # Open a Run node on the report. It has a start time and no finish time yet.
    run_id = run_log.start(db, sha256, "01_extract")
    # Wrap all 26 write functions for this report and this run.
    functions = [bind(function, db, sha256, run_id, calls) for function in writes.FUNCTIONS]
    # The whole document as text. The model is given it, and the rows it holds are found in code first, so that
    # finish_reading can refuse a reading that leaves a row out.
    text = document.read(path)
    writes.note_rows_in_text(db, sha256, text)
    writes.note_document_text(sha256, text)
    # A report an earlier run left at 'parsing' is carried on from, not read again from the top.
    first_message = carry_on_message(db) or FIRST_MESSAGE
    # Run the model. This line returns only when the model stops, for whatever reason.
    done = ai_controller.run_functions(
        # The user message. The instructions are in the system prompt below.
        first_message,
        # The wrapped functions the model may call.
        functions,
        # The system prompt: extract.prompt.md with the whole document text placed inside it.
        system=prompts.load(HERE, "extract", document=text),
        # The limit on rounds. A run that reaches it stops without an error.
        max_turns=MAX_TURNS,
    )
    # A call that ended in an error reached no write function, so it is in none of the lists above. It is made good
    # when a later turn made a call to the same function, for the same thing, that wrote something.
    errors = done["errors"]
    reached = run_log.calls_by_turn(done["turns"], errors)
    turn_of = [turn for turn, count in enumerate(reached, start=1) for _ in range(count)]
    wrote = [(turn, writes.call_key(call["function"], call["values"])) for turn, call in zip(turn_of, calls)
             if not str(call["said"]).startswith("Nothing")]
    for error in errors:
        key = writes.call_key(error["name"], error["input"])
        error["made_good"] = any(turn > error["turn"] and made == key for turn, made in wrote)
        print(f"ERROR in turn {error['turn']}: {error['name']}({error['input']!r})\n    -> {error['error']}"
              f"\n    {'made good by a later call' if error['made_good'] else 'not made good'}", flush=True)
    run_log.tool_errors(db, run_id, errors)
    writes.note_failed_calls(db, sha256, errors)
    # Record each turn of the loop on the run: how long it took, how much of that was graph writes, and its token counts.
    run_log.turns(db, run_id, done["turns"], [call["seconds"] for call in calls], errors)
    # Close the Run node with a finish time, the model's last words, why it stopped, which model answered and the token counts.
    run_log.finish(db, run_id, said=done["said"], stop_reason=done["stop_reason"], model=done["model"], usage=done["usage"])
    # Make the database engine flush its pending writes into the graph file.
    acr_graph.checkpoint(db)
    # How the reading ended is the report's status. A stage that ends with the report still at 'parsing' did not
    # finish, and it fails, so stage_controller publishes the run as failed.
    if acr_graph.read(db, STATUS, {})[0]["status"] == PARSING:
        if done["stop_reason"] in CUT_OFF:
            # The calls made before the cut are in the graph and the report stays at 'parsing', so the run can be continued.
            raise RuntimeError(f"Stage 01 was cut off {CUT_OFF[done['stop_reason']]}, after {len(calls)} calls. "
                               f"The report stays at 'parsing' and the rest of {path.name} is not recorded.")
        # The model stopped by itself without finishing the reading or saying the file is not a report.
        why = " ".join((done["said"] or "The model said nothing at the end.").split())
        decisions.record(db, sha256, "01_extract", "read_status", decided=FAILED, made_by=MODEL,
                         reason=f"The reader stopped ({done['stop_reason']}) without finishing. It said: {why[:600]}")
        acr_graph.end_reading(db, sha256, FAILED)
        acr_graph.checkpoint(db)
        raise RuntimeError(f"Stage 01 ended without finishing the reading of {path.name}, after {len(calls)} calls. "
                           f"The report is marked 'failed'. The model said: {why[:300]}")
    # Hand back the result.
    return {"hash": sha256, "run": run_id, "calls": calls, "said": done["said"], "stop_reason": done["stop_reason"],
            "tool_errors": len(errors), "tool_errors_not_made_good": sum(1 for error in errors if not error["made_good"])}


# Runs only when this file is started from a terminal.
if __name__ == "__main__":
    # Run the stage on the file named on the command line.
    done = extract(sys.argv[1])
    # Print the number of calls, the stop reason and the model's last words.
    print(f"\n{len(done['calls'])} calls, stopped: {done['stop_reason']}\n{done['said']}")
