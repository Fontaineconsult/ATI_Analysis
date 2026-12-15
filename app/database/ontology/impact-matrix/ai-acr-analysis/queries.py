"""Run the read queries in cypher_queries/ and user_queries/ against one graph file.

    from queries import read
    read("97b564ca...", "initialize")

or from a terminal:

    python queries.py <hash> initialize
    python queries.py <hash> <name> key=value

Each query is one file, <name>.cypher, in one of two folders. cypher_queries/
holds the queries the programs run: the stages, their verify.py and the
formatter. user_queries/ holds the queries written for a person to ask of a
graph. No name is used in both folders, so a query is asked for by name alone.

A query reads its parameters as $p.<name>. A query cannot change the graph: the file
is opened read-only, or the statement is rolled back when a stage holds the file
open for writing.

A query that needs one of the schema's value lists reads it as a parameter
named in SCHEMA_LISTS, such as $p.item_kinds. read() passes the list in from
the schema, so no query file holds its own copy.
"""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
# The queries the programs run, then the queries written for a person.
FOLDERS = [HERE / "cypher_queries", HERE / "user_queries"]
RL_FILES = HERE / "rl_files"
sys.path.insert(0, str(HERE.parent / "neo4j"))

import acr_graph  # noqa: E402
import terms  # noqa: E402

# The parameter a query asks for, and the schema list it is given.
SCHEMA_LISTS = {"item_kinds": "EvaluationItem.kind"}


def read(graph_hash, name, **params):
    """The rows the named query returns for rl_files/<hash>.rl, as a list of dicts."""
    statement = next(folder / f"{name}.cypher" for folder in FOLDERS if (folder / f"{name}.cypher").exists()).read_text(encoding="utf-8")
    for parameter, path in SCHEMA_LISTS.items():
        if f"$p.{parameter}" in statement:
            params.setdefault(parameter, terms.values(path))
    return acr_graph.read(RL_FILES / f"{graph_hash}.rl", statement, params)


if __name__ == "__main__":
    if len(sys.argv) < 3:
        print(read("2214868ff04f1f9c074e91d86eaf441ad9a7582daf264ac95d67fa2add43cb6d", "initialize"))
    else:
        values = dict(pair.split("=", 1) for pair in sys.argv[3:])
        print(json.dumps(read(sys.argv[1], sys.argv[2], **values), indent=2, ensure_ascii=False))
