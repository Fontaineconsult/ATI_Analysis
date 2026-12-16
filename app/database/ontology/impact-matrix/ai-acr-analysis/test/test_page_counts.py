"""The reader's page and the counts table must give the same numbers.

    pytest test/test_page_counts.py

The counts table is user_queries/conformance_counts.cypher. The page is built by format_acr.build. Both read the
outcome stage 02 stores on each LEAVES_UNCLAIMED edge, so they agree unless one of them stops reading it. This test
tallies the marks of every criteria row on the page and compares the tally with the table, for every graph in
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
import terms  # noqa: E402

# The rows of the counts table that count unclaimed criteria. The page gives such a row the outcome's own id as its state.
OUTCOMES = terms.values("LEAVES_UNCLAIMED.outcome")


@pytest.mark.parametrize("graph", GRAPHS)
def test_page_badges_match_the_counts(graph):
    counts = {row["id"]: row for row in queries.read(graph, "conformance_counts")}
    if counts["not_reported"]["number"] is None:
        pytest.skip("no template to measure against")
    rows = [row for block in format_acr.build(graph) if block[0] == "table" for row in block[1] if isinstance(row, format_acr.Row) and row.state]
    states = [row.state for row in rows]
    for outcome in OUTCOMES:
        assert states.count(outcome) == counts[outcome]["number"], outcome
    claims = [claim["level"] for row in rows for claim in row.claims or []]
    for row in counts.values():
        if row["definition"] is not None:   # one of the five levels, which alone has the template's definition
            assert claims.count(row["answer"]) == row["number"], row["answer"]


def test_the_page_has_words_for_every_value_it_prints():
    """Each outcome has a row mark, and each basis, fit and statement kind the graph can hold has a label and a definition."""
    marks = terms.report_row_marks()
    assert set(OUTCOMES) <= set(marks)
    assert all(mark["label"] and mark["definition"] for mark in marks.values())
    held = {"basis": terms.values("LEAVES_UNCLAIMED.basis"), "statement_kind": terms.values("SectionStatement.kind"),
            "fit": [fit for fit in terms.values("CLAIMS_CONFORMANCE.fit") if fit != format_acr.EXACT]}
    for kind, names in held.items():
        labels = terms.report_labels(kind)
        assert set(labels) == set(names), kind
        assert all(entry["label"] and entry["definition"] for entry in labels.values()), kind
    assert all(entry["term"] and entry["definition"] for group in terms.report_glossary() for entry in group["entries"])


def test_every_count_has_a_label_and_a_definition_in_the_schema():
    """Each row the counts query gives is a level or an id the schema defines, and the query repeats the schema's label."""
    defined = {entry["id"]: entry for entry in terms.report_counts()}
    assert all(entry["label"] and entry["definition"] and entry["group"] in terms.report_count_groups() for entry in defined.values())
    if not GRAPHS:
        pytest.skip("no graph to read the query on")
    rows = queries.read(GRAPHS[0], "conformance_counts")
    named = {row["id"]: row["answer"] for row in rows if row["id"] in defined}
    assert named == {name: entry["label"] for name, entry in defined.items()}
    assert all(row["id"] in defined or row["counted"] == format_acr.CLAIMS for row in rows)
