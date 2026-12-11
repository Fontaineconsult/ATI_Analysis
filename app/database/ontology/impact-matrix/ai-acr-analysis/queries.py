"""Run the read queries in cypher_queries/ against one graph file.

    from queries import read
    read("97b564ca...", "initialize")

or from a terminal:

    python queries.py <hash> initialize
    python queries.py <hash> <name> key=value

Each query is one file, cypher_queries/<name>.cypher. A query reads its
parameters as $p.<name>. The graph file is opened read-only, so a query in
this folder cannot change it.

A query that needs one of the schema's value lists reads it as a parameter
named in SCHEMA_LISTS, such as $p.item_kinds. read() passes the list in from
the schema, so no query file holds its own copy.
"""
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
QUERIES = HERE / "cypher_queries"
RL_FILES = HERE / "rl_files"
sys.path.insert(0, str(HERE.parent / "neo4j"))

import acr_graph  # noqa: E402
import terms  # noqa: E402

# The parameter a query asks for, and the schema list it is given.
SCHEMA_LISTS = {"item_kinds": "EvaluationItem.kind"}


def read(graph_hash, name, **params):
    """The rows the named query returns for rl_files/<hash>.rl, as a list of dicts."""
    statement = (QUERIES / f"{name}.cypher").read_text(encoding="utf-8")
    for parameter, path in SCHEMA_LISTS.items():
        if f"$p.{parameter}" in statement:
            params.setdefault(parameter, terms.values(path))
    handle, path = tempfile.mkstemp(suffix=".json")
    with os.fdopen(handle, "w", encoding="utf-8") as f:
        json.dump(params, f)
    done = subprocess.run(
        [acr_graph._relate(), "query", statement, "--database", str(RL_FILES / f"{graph_hash}.rl"),
         "--read-only", "--json", "--max-rows", "0", "--fetch-params", f"p={path}"],
        capture_output=True, text=True, encoding="utf-8")
    os.unlink(path)
    if done.returncode != 0:
        raise RuntimeError(done.stderr.strip() or done.stdout.strip())
    return json.loads(done.stdout)["data"]


if __name__ == "__main__":
    print(read("97b564cae6e9d5801a81c6d781986a2d23107f550528e3a72a0905b85a34ec58", "initialize"))
    # values = dict(pair.split("=", 1) for pair in sys.argv[3:])
    # print(json.dumps(read(sys.argv[1], sys.argv[2], **values), indent=2, ensure_ascii=False))
