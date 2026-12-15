"""A note about part of a category answers only for the provisions its words name.

    pytest test/test_statement_provisions.py                      the program's check alone, no model
    ACR_MODEL_TESTS=1 pytest test/test_statement_provisions.py    the model and the check together, a few cents

The rule: a statement answers for a criterion only when its words name a provision of the template that contains
the criterion. A note names a provision by printing its number, alone or in a range, or by using the words of its
name. A note that describes the product and names nothing, such as "the product has no video", answers for nothing.

test/statement_cases.json holds notes written for this test, each with the criteria it answers for. 'under:5.1' is
every criterion numbered under 5.1, 'not:5.1.4' takes one out, and 'all' is every criterion of the category. A case
whose extent is whole_group is a note about its whole category, which can only take provisions out. The provisions are read from the catalog stub, so
no report graph is needed.

The first test gives the check the right picks and a wrong one, and reads what it keeps. The second asks the model
for the picks, as stage 02 does, and is skipped unless ACR_MODEL_TESTS is set.
"""
import json
import os
import sys
from pathlib import Path

import pytest

HERE = Path(__file__).resolve().parent
CORE = HERE.parent
GRAPH = CORE.parent / "neo4j"
for folder in (CORE, CORE / "02_expand", GRAPH):
    if str(folder) not in sys.path:
        sys.path.insert(0, str(folder))

import acr_graph  # noqa: E402
import expand  # noqa: E402

HELD = json.loads((HERE / "statement_cases.json").read_text(encoding="utf-8"))
CASES = HELD["cases"]
WHOLE = expand.WHOLE_GROUP
ROWS = acr_graph.read(GRAPH / "rl-files" / "vpat-catalog.stub.rl", (CORE / "cypher_queries" / "template_rows.cypher").read_text(encoding="utf-8"),
                      {"template": HELD["template"]})


def _offered(case):
    return expand.units(ROWS, [case["category"]])


def _expected(case):
    """The criterion numbers a case answers for, with each 'under:' filled in and each 'not:' taken out."""
    criteria = [c["number"] for c in _offered(case)[1]]
    wanted, out = set(), set()
    for entry in case["answers_for"]:
        if entry == "all":
            wanted.update(criteria)
            continue
        kind, _, number = entry.rpartition(":")
        reach = {n for n in criteria if n == number or expand._under(n, number)}
        assert reach, f"{entry} matches no criterion of {case['category']}"
        (out if kind == "not" else wanted).update(reach) if kind != "under" else wanted.update(reach)
    return wanted - out


def _covered(case, picked, excepted):
    heads, criteria = _offered(case)
    by_id = {c["criterion_id"]: c["number"] for c in criteria}
    return {by_id[c] for c in expand.named(case["note"], picked, excepted, heads, criteria, whole=case["extent"] == WHOLE)[1]}


@pytest.mark.parametrize("case", CASES, ids=[c["note"][:50] for c in CASES])
def test_the_check_keeps_what_the_note_names(case):
    """Given the right picks and every other provision of the category as a wrong pick, the check keeps the right ones."""
    heads, criteria = _offered(case)
    right = [e.rpartition(":")[2] for e in case["answers_for"] if not e.startswith("not:") and e != "all"]
    excepted = [e.rpartition(":")[2] for e in case["answers_for"] if e.startswith("not:")]
    assert _covered(case, right, excepted) == _expected(case)
    # A model that picks everything on offer gets no more than the note names, unless the note prints a number above it.
    everything = [u["number"] for u in heads + criteria]
    assert _covered(case, everything, excepted) == _expected(case), "the check kept a provision the note does not name"


@pytest.mark.skipif(not os.environ.get("ACR_MODEL_TESTS"), reason="calls the model. Set ACR_MODEL_TESTS=1 to run it.")
def test_the_model_and_the_check_together():
    """The picks the model gives, once checked, answer for the criteria each note names and no others."""
    entries = []
    for at, case in enumerate(CASES):
        heads, criteria = _offered(case)
        entries.append({"heading": f"Heading {at + 1}", "extent": case["extent"], "note": case["note"], "quote": case["note"], "groups": heads, "criteria": criteria})
    _, picks = expand.name_provisions(entries)
    wrong = []
    for at, case in enumerate(CASES):
        pick = picks.get(f"Heading {at + 1}", {"units": [], "excepted": []})
        got, want = _covered(case, pick["units"], pick["excepted"]), _expected(case)
        if got != want:
            wrong.append(f"{case['note']}\n    picked {pick['units']} less {pick['excepted']}\n    missing {sorted(want - got)} extra {sorted(got - want)}")
    assert not wrong, f"{len(wrong)} of {len(CASES)} notes:\n" + "\n".join(wrong)
