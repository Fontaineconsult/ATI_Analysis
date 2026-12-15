"""The reader's page and the counts table must give the same numbers.

    pytest test/test_page_counts.py

The counts table is user_queries/conformance_counts.cypher. The page is built by format_acr.build. Both read the
outcome stage 02 stores on each LEAVES_UNCLAIMED edge, so they agree unless one of them stops reading it. This test
tallies the badges of every criteria row on the page and compares the tally with the table, for every graph in
rl_files that has a template to measure against. A graph with none has no counts to compare.

It reads graph files and calls no model. With no graph in rl_files it checks nothing.
"""
import sys
from pathlib import Path

import pytest

HERE = Path(__file__).resolve().parent
CORE = HERE.parent
for folder in (CORE, HERE):
    if str(folder) not in sys.path:
        sys.path.insert(0, str(folder))

import format_acr  # noqa: E402
import queries  # noqa: E402

GRAPHS = sorted(graph.stem for graph in (CORE / "rl_files").glob("*.rl"))
# The rows of the counts table that count unclaimed criteria, and the state the page gives such a row.
STATES = {"No answer in a row, left out of the report by the standards table": ["left_out"],
          "Not reported": ["not_reported"]}
ELSEWHERE = ["No answer in a row, answered by the note under a heading", "No answer in a row, answered in the text of the report",
             "No answer in a row, claimed through another row"]


@pytest.mark.parametrize("graph", GRAPHS)
def test_page_badges_match_the_counts(graph):
    counts = {row["answer"]: row for row in queries.read(graph, "conformance_counts")}
    if counts["Not reported"]["number"] is None:
        pytest.skip("no template to measure against")
    rows = [row for block in format_acr.build(graph) if block[0] == "table" for row in block[1] if isinstance(row, format_acr.Row) and row.state]
    states = [row.state for row in rows]
    for answer, held in STATES.items():
        assert sum(states.count(state) for state in held) == counts[answer]["number"], answer
    assert states.count("elsewhere") == sum(counts[answer]["number"] for answer in ELSEWHERE), "answered outside the row"
    claims = [claim["level"] for row in rows for claim in row.claims or []]
    for answer, row in counts.items():
        if row["counted"] == format_acr.CLAIMS and not answer.startswith("Of those"):
            assert claims.count(answer) == row["number"], answer
