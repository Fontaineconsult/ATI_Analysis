"""Stage 01: a model reads the ACR and records what it prints.

    python extract.py path/to/acr.pdf

The file must have been through stage 00 first. The model is given the
document, the prompt in extract.prompt.md and the write functions in
writes.py. It builds the graph up one call at a time. Each call is printed as
it happens and kept in the graph file as a Call node on the run.
"""
import functools
import hashlib
import inspect
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
CORE = HERE.parent
RL_FILES = CORE / "rl_files"
for folder in (CORE, HERE):
    if str(folder) not in sys.path:
        sys.path.insert(0, str(folder))

import ai_controller  # noqa: E402
import document  # noqa: E402
import prompts  # noqa: E402
import run_log  # noqa: E402
import writes  # noqa: E402

MAX_TURNS = 80


def bind(function, db, report_id, run_id, calls):
    """The write function as the model sees it: without the graph file and report id, and with each call logged."""
    signature = inspect.signature(function)

    @functools.wraps(function)
    def bound(**values):
        said = function(db, report_id, **values)
        calls.append({"function": function.__name__, "values": values, "said": said})
        run_log.call(db, run_id, len(calls), function.__name__, values, said)   # kept in the graph as it happens
        print(f"{function.__name__}({', '.join(f'{k}={v!r}' for k, v in values.items())})\n    -> {said}", flush=True)
        return said

    del bound.__wrapped__
    bound.__signature__ = signature.replace(parameters=list(signature.parameters.values())[2:])
    return bound


def extract(acr_path):
    """Run the model over one ACR. Returns the calls it made and what it said at the end."""
    path = Path(acr_path).resolve()
    sha256 = hashlib.sha256(path.read_bytes()).hexdigest()
    db = RL_FILES / f"{sha256}.rl"
    if not db.exists():
        raise FileNotFoundError(f"No graph file for {path.name}. Run stage 00 on it first.")
    calls = []
    run_id = run_log.start(db, sha256, "01_extract")
    functions = [bind(function, db, sha256, run_id, calls) for function in writes.FUNCTIONS]
    done = ai_controller.run_functions(
        "Read the document and record what it prints.",
        functions,
        system=prompts.load(HERE, "extract", document=document.read(path)),
        max_turns=MAX_TURNS,
    )
    run_log.finish(db, run_id, said=done["said"], stop_reason=done["stop_reason"], model=done["model"])
    writes.run(db, ".checkpoint")
    return {"hash": sha256, "run": run_id, "calls": calls, "said": done["said"], "stop_reason": done["stop_reason"]}


if __name__ == "__main__":
    done = extract(sys.argv[1])
    print(f"\n{len(done['calls'])} calls, stopped: {done['stop_reason']}\n{done['said']}")
