"""Verify stage 01: run the queries that show what the stage added.

    python verify.py <hash>

QUERIES names the files in cypher_queries/ this stage is verified with. Every
stage folder has a verify.py of this shape, with its own list.
"""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))

import queries  # noqa: E402

QUERIES = ["extract", "digital_products", "evaluation_coverage", "test_configurations", "evaluation_items", "sample", "processes",
           "reading_notes", "term_definitions", "decisions", "deviations", "omissions", "tool_errors", "runs"]


def verify(graph_hash):
    """The rows each query returns for rl_files/<hash>.rl, keyed by query name."""
    return {name: queries.read(graph_hash, name) for name in QUERIES}


if __name__ == "__main__":

    print(json.dumps(verify(sys.argv[1]), indent=2, ensure_ascii=False))
