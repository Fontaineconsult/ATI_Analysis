"""Keep the record of each stage run inside the graph file it worked on.

    import run_log
    run_id = run_log.start(db, report_id, "01_extract")
    run_log.call(db, run_id, 1, "record_title", {"printed_text": "..."}, "Recorded title.")
    run_log.finish(db, run_id, said="...", stop_reason="end_turn", model="...")

A run is a Run node on the report. Each call is a Call node on the run, written
as the call happens, so a run that stops part way still leaves its calls
behind. A run with no finished_at did not reach its end.

Runs and calls record the analysis. They are not the vendor's account, and
they are written whatever the report's status is.
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "neo4j"))

from acr_graph import run  # noqa: E402

COUNT_RUNS = "MATCH (:Report {id: $p.report_id})-[:HAS_RUN]->(x:Run {stage: $p.stage}) RETURN count(x) AS n"
START = """
    MATCH (r:Report {id: $p.report_id})
    CREATE (r)-[:HAS_RUN]->(x:Run {id: $p.id, stage: $p.stage, number: $p.number, started_at: datetime()})
    RETURN x.id AS id"""
CALL = """
    MATCH (x:Run {id: $p.run_id})
    CREATE (x)-[:HAS_CALL]->(c:Call {id: $p.run_id + '|call|' + toString($p.sequence), sequence: $p.sequence,
                                     function: $p.function, at: datetime()})
    SET c += $p.props
    RETURN c.id AS id"""
TURN = """
    MATCH (x:Run {id: $p.run_id})
    CREATE (x)-[:HAS_TURN]->(t:Turn {id: $p.run_id + '|turn|' + toString($p.sequence), sequence: $p.sequence})
    SET t += $p.props
    RETURN t.id AS id"""
FINISH = """
    MATCH (x:Run {id: $p.run_id})
    OPTIONAL MATCH (x)-[:HAS_CALL]->(c:Call)
    WITH x, count(c) AS calls
    SET x.finished_at = datetime(), x.call_count = calls, x += $p.props
    RETURN calls"""


def start(db, report_id, stage):
    """Open a run of one stage on the report. Returns the run's id."""
    number = run(db, COUNT_RUNS, {"report_id": report_id, "stage": stage})[0]["n"] + 1
    run_id = f"{report_id}|run|{stage}|{number}"
    run(db, START, {"report_id": report_id, "id": run_id, "stage": stage, "number": number})
    return run_id


def call(db, run_id, sequence, function, arguments, reply):
    """Record one call: the function or prompt name, the values passed, and the answer."""
    props = {}
    if arguments is not None:
        props["arguments"] = json.dumps(arguments, ensure_ascii=False)
    if reply is not None:
        props["reply"] = reply if isinstance(reply, str) else json.dumps(reply, ensure_ascii=False)
    run(db, CALL, {"run_id": run_id, "sequence": sequence, "function": function, "props": props})


TOOL_ERROR = """
    MATCH (x:Run {id: $p.run_id})
    CREATE (x)-[:HAS_TOOL_ERROR]->(e:ToolError {id: $p.run_id + '|tool-error|' + toString($p.sequence), sequence: $p.sequence})
    SET e += $p.props
    RETURN e.id AS id"""
COUNT_TOOL_ERRORS = "MATCH (x:Run {id: $p.run_id}) SET x.tool_error_count = $p.count, x.tool_errors_not_made_good = $p.open RETURN x.id AS id"


def calls_by_turn(records, errors):
    """How many calls of each turn reached a write function: the calls the turn asked for, less those that ended in an error."""
    failed = {}
    for error in errors or []:
        failed[error["turn"]] = failed.get(error["turn"], 0) + 1
    return [record["tool_calls"] - failed.get(sequence, 0) for sequence, record in enumerate(records, start=1)]


def tool_errors(db, run_id, errors):
    """Record each call that ended in an error, and the two counts on the run. An error dict carries 'made_good'."""
    for sequence, error in enumerate(errors, start=1):
        props = {"turn": error["turn"], "function": error["name"] or "(no name)", "error_text": error["error"] or "(no text)",
                 "made_good": bool(error.get("made_good"))}
        if error.get("input") is not None:
            props["arguments"] = json.dumps(error["input"], ensure_ascii=False, default=str)
        run(db, TOOL_ERROR, {"run_id": run_id, "sequence": sequence, "props": props})
    run(db, COUNT_TOOL_ERRORS, {"run_id": run_id, "count": len(errors), "open": sum(1 for e in errors if not e.get("made_good"))})


def turns(db, run_id, records, call_seconds, errors=None):
    """Record each turn of a tool loop, in order, with the seconds its calls spent writing.

    A record is what the controller reports for one turn: seconds, stop_reason, tool_calls and the token counts.
    call_seconds holds the seconds of every call that reached a write function, in order. Each turn takes as many of
    them as it made such calls. A call that ended in an error reached no function and has no seconds.
    """
    taken = 0
    for sequence, (record, reached) in enumerate(zip(records, calls_by_turn(records, errors)), start=1):
        own = call_seconds[taken:taken + reached]
        taken += reached
        props = {**record, "seconds": float(record["seconds"]), "write_seconds": round(float(sum(own)), 3)}
        run(db, TURN, {"run_id": run_id, "sequence": sequence, "props": props})


def finish(db, run_id, said=None, stop_reason=None, model=None, usage=None):
    """Close the run, with what the model said at the end, why it stopped and its token counts. Returns the number of calls."""
    props = {key: value for key, value in (("said", said), ("stop_reason", stop_reason), ("model", model)) if value}
    props.update(usage or {})
    return run(db, FINISH, {"run_id": run_id, "props": props})[0]["calls"]
