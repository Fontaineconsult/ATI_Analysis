"""Run the analysis stages on one ACR.

    from stage_controller import start, status, run

    graph_hash = start("path/to/acr.pdf")   # runs every stage in the background, returns at once
    status(graph_hash)                      # where the run is, and the data of each finished stage
    run("path/to/acr.pdf")                  # every stage in order, waits until the last one is done

    initialize("path/to/acr.pdf")           # stage 00 alone
    extract("path/to/acr.pdf")              # stage 01 alone
    expand("path/to/acr.pdf")               # stage 02 alone
    verify_initialize("<hash>")             # the stage 00 queries
    verify_extract("<hash>")                # the stage 01 queries
    verify_expand("<hash>")                 # the stage 02 queries

or from a terminal:

    python stage_controller.py run path/to/acr.pdf
    python stage_controller.py initialize path/to/acr.pdf
    python stage_controller.py extract path/to/acr.pdf
    python stage_controller.py expand path/to/acr.pdf
    python stage_controller.py verify_initialize <hash>
    python stage_controller.py verify_extract <hash>
    python stage_controller.py verify_expand <hash>

STAGES is the list of stages, in the order they run. The names in it are the
names a front end shows. A new stage is one new line in that list.

A run publishes its state to polling/ each time a stage starts and each time
one finishes. A finished stage carries the rows of its verify queries, so the
data is there to show before the next stage is done. status() reads only what
was published. It never opens the graph file.

A stage takes the ACR file. A verify takes the hash, which is the name of the
graph file in rl_files/ without '.rl'. The stage folders start with a digit, so
they are loaded by path.
"""
import hashlib
import importlib.util
import json
import sys
import threading
from pathlib import Path

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

sys.path.insert(0, str(HERE.parent / "neo4j"))

import acr_graph  # noqa: E402
import polling  # noqa: E402
import terms  # noqa: E402

# The report statuses a stage is run on, checked against the schema when this file is loaded.
PARSING = terms.value("Report.read_status", "parsing")
PARSED = terms.value("Report.read_status", "parsed")
PARSED_WITH_GAPS = terms.value("Report.read_status", "parsed_with_gaps")
READ_TO_THE_END = (PARSED, PARSED_WITH_GAPS)

# name: (folder, module). The module holds a function with the stage's name, and the folder holds verify.py.
STAGES = {
    "initialize": ("00_initialize", "initialize"),
    "extract": ("01_extract", "extract"),
    "expand": ("02_expand", "expand"),
}


def _load(folder, module):
    spec = importlib.util.spec_from_file_location(f"stage_{folder}_{module}", HERE / folder / f"{module}.py")
    loaded = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(loaded)
    return loaded


def stage(name, acr_path):
    """Run one stage on the ACR. Returns what the stage returns."""
    folder, module = STAGES[name]
    return getattr(_load(folder, module), name)(acr_path)


def verify(name, graph_hash):
    """The rows of one stage's verify queries, keyed by query name."""
    return _load(STAGES[name][0], "verify").verify(graph_hash)


def initialize(acr_path):
    """Stage 00: create rl_files/<hash>.rl for the ACR as a copy of the stub. Returns what was recorded."""
    return stage("initialize", acr_path)


def verify_initialize(graph_hash):
    return verify("initialize", graph_hash)


def extract(acr_path):
    """Stage 01: a model reads the ACR and records what it prints. Returns its calls and what it said."""
    return stage("extract", acr_path)


def verify_extract(graph_hash):
    return verify("extract", graph_hash)


def expand(acr_path):
    """Stage 02: connect what stage 01 recorded. Returns the number of each connection written."""
    return stage("expand", acr_path)


def verify_expand(graph_hash):
    return verify("expand", graph_hash)


# ---- when a stage is left out ----------------------------------------------

def _skip_extract(graph_hash):
    """Stage 01 runs only while the report's status is 'parsing'."""
    status = verify("initialize", graph_hash)["initialize"][0]["status"]
    return None if status == PARSING else f"the report's status is '{status}'"


def _skip_expand(graph_hash):
    """Stage 02 runs only on a report stage 01 has read to the end, with or without gaps. It can be run again: it replaces what it wrote."""
    status = verify("initialize", graph_hash)["initialize"][0]["status"]
    return None if status in READ_TO_THE_END else f"the report's status is '{status}'"


SKIP = {"extract": _skip_extract, "expand": _skip_expand}   # name: a function of the hash that returns why the stage is left out, or None


# ---- every stage -----------------------------------------------------------

def hash_of(acr_path):
    """The SHA-256 of the ACR file. It names the graph file and is the key a run is polled by."""
    return hashlib.sha256(Path(acr_path).resolve().read_bytes()).hexdigest()


def _short(done):
    """The result with a stage's list of calls cut down to a count."""
    if isinstance(done, dict):
        return {key: len(value) if key == "calls" else _short(value) for key, value in done.items()}
    return done


def _plain(value):
    """The value as plain JSON, with anything else written as text."""
    return json.loads(json.dumps(value, default=str))


def run(acr_path):
    """Run every stage on one ACR, in order, and verify each one.

    The state is published under the file's hash when each stage starts and
    when each one finishes. A stage whose work is already in the graph is not
    run again: stage 00 leaves an existing graph file alone, and SKIP says
    when a later stage is left out.
    """
    graph_hash = hash_of(acr_path)
    steps = [{"name": name, "status": "pending"} for name in STAGES]

    def publish(status, current=None, **more):
        polling.set_state(graph_hash, status=status, current=current, stages=steps, **more)

    out = {"hash": graph_hash}
    publish("running", source_file=Path(acr_path).name)
    for step in steps:
        name = step["name"]
        step["status"] = "running"
        publish("running", name)
        try:
            why = SKIP[name](graph_hash) if name in SKIP else None
            out[name] = {"skipped": why} if why else stage(name, acr_path)
            out[f"verify_{name}"] = verify(name, graph_hash)
        except Exception as error:
            step.update(status="failed", error=f"{type(error).__name__}: {error}")
            publish("failed", name)
            acr_graph.close()   # on the thread that opened the graph file, so the file is written out and released
            raise
        step.update(status="skipped" if why else "done", result=_plain(_short(out[name])),
                    data=_plain(out[f"verify_{name}"]))
        publish("running", name)
    acr_graph.close()   # on the thread that opened the graph file, so the file is written out and released
    publish("done")
    return out


def start(acr_path):
    """Run every stage in a background thread. Returns the hash to poll with, at once."""
    graph_hash = hash_of(acr_path)
    polling.set_state(graph_hash, status="queued", current=None, source_file=Path(acr_path).name,
                      stages=[{"name": name, "status": "pending"} for name in STAGES])
    threading.Thread(target=run, args=(acr_path,), name=f"acr-{graph_hash[:8]}", daemon=True).start()
    return graph_hash


def status(graph_hash, after=0):
    """What a run has published: its state, and the entries added after the cursor."""
    return polling.read(graph_hash, after)


COMMANDS = {"run": run, "initialize": initialize, "extract": extract, "expand": expand,
            "verify_initialize": verify_initialize, "verify_extract": verify_extract, "verify_expand": verify_expand}


if __name__ == "__main__":
    run(r"C:\Users\Fonta\PycharmProjects\ATI_Analysis\app\database\ontology\impact-matrix\ai-acr-analysis\test\example_acrs\Euromonitor+Passport+VPAT2.5Rev_WCAG_February2025.pdf")

    if len(sys.argv) != 3 or sys.argv[1] not in COMMANDS:
        raise SystemExit(f"Usage: python stage_controller.py <{'|'.join(COMMANDS)}> <acr file or hash>")
    print(json.dumps(_short(COMMANDS[sys.argv[1]](sys.argv[2])), indent=2, ensure_ascii=False, default=str))
