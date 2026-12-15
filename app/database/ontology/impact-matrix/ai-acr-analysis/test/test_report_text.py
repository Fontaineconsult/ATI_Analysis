"""A sentence of the report outside its tables answers only for the categories its words reach.

    pytest test/test_report_text.py                      the program's check alone, no model
    ACR_MODEL_TESTS=1 pytest test/test_report_text.py    the model and the check together, a few cents

The rule is the one test_statement_provisions.py tests, one size up. A sentence reaches a category when it names the
category, by its label ("Chapter 4", "Level AAA") or by the words of its title. It also reaches every WCAG level
above the level it says the report was measured against. A sentence that describes the product and names no
category reaches none.

test/report_text_cases.json holds sentences written for this test and five copied from the example documents.
'reaches' maps a category id to 'any' for a category the sentence names and to 'level' for one above the level it states.
The categories are read from the catalog stub.

The standards list has its own two tests here, which need no model: a row that names a level with no Yes or No, and
a list that names other standards and none of a category's.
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

HELD = json.loads((HERE / "report_text_cases.json").read_text(encoding="utf-8"))
CASES = HELD["cases"]
CATEGORIES = acr_graph.read(GRAPH / "rl-files" / "vpat-catalog.stub.rl", (CORE / "cypher_queries" / "template_categories.cypher").read_text(encoding="utf-8"),
                            {"template": HELD["template"]})
NAMED = [kind for kind in expand.STATEMENT_KINDS if kind != expand.NOT_INCLUDED][0]


def _reached(case, sentences):
    rows = expand.report_scope([{"place": "notes", "text": case["text"]}], sentences, CATEGORIES)
    return {row["category_id"]: "level" if row["by_level"] else "any" for row in rows}


@pytest.mark.parametrize("case", CASES, ids=[c["text"][:50] for c in CASES])
def test_the_check_keeps_what_the_sentence_reaches(case):
    """Given the right answer, the check keeps it. Given every category and level, it keeps nothing the words do not print."""
    by_id = {k["category_id"]: k for k in CATEGORIES}
    target = expand.level_named(case["text"]) if "level" in case["reaches"].values() else expand.NO_LEVEL
    named = [by_id[k]["name"] for k, how in case["reaches"].items() if how == "any"]
    right = [{"quote": case["text"], "categories": named, "kind": NAMED if named else expand.NO_STATEMENT, "table_removed": False,
              "target_level": target, "reason": "test"}]
    assert _reached(case, right) == case["reaches"]
    # A model that names everything. The check cannot tell a level a sentence states as its target from one it mentions,
    # or a category a sentence speaks to from one whose label it prints for another reason. The model decides those.
    # What the check does hold: nothing is reached unless the sentence prints its label, its title or a level below it.
    everything = [{"quote": case["text"], "categories": [k["name"] for k in CATEGORIES], "kind": NAMED, "table_removed": False,
                   "target_level": level, "reason": "test"} for level in expand.WCAG_LEVELS]
    stated = expand.level_named(case["text"])
    for category_id in _reached(case, everything):
        k = by_id[category_id]
        above = bool(stated and k["level"] and expand.WCAG_LEVELS.index(k["level"]) > expand.WCAG_LEVELS.index(stated))
        assert above or expand.names_category(case["text"], k, CATEGORIES), f"{k['name']} is reached and the sentence does not print it"
    if not stated and not case["reaches"]:
        assert _reached(case, everything) == {}


def test_a_quote_that_is_not_in_the_text_is_dropped():
    said = [{"quote": "Chapter 4 does not apply.", "categories": ["Chapter 4: Hardware"], "kind": NAMED, "table_removed": False, "target_level": "none", "reason": "test"}]
    assert expand.report_scope([{"place": "notes", "text": "The product is a website."}], said, CATEGORIES) == []


def _category(level, rows, listed=("WCAG 2.2, Level AA",)):
    return {"report_id": "r", "category_id": f"wcag-{level.lower()}", "category": f"Level {level}", "level": level, "rows": rows,
            "standards": ["Web Content Accessibility Guidelines 2.2"], "listed": list(listed)}


def test_a_row_that_names_a_level_leaves_the_higher_level_out():
    row = {"standard_id": "wcag-2.2", "standard": "Web Content Accessibility Guidelines 2.2", "printed_name": "WCAG 2.2, Level AA", "included_text": None,
           "level_a": None, "level_aa": None, "level_aaa": None, "included": None, "highest_level_named": "AA"}
    unanswered = [{"criterion_id": f"c-{level}", "category_id": f"wcag-{level.lower()}"} for level in expand.WCAG_LEVELS]
    statements, _, covers = expand.standards_statements([_category(level, [row]) for level in expand.WCAG_LEVELS], unanswered)
    assert [(s["category_id"], s["props"]["basis"]) for s in statements] == [("wcag-aaa", expand.INFERRED)]
    assert [c["criterion_id"] for c in covers] == ["c-AAA"]


def test_a_list_that_names_none_of_a_category_standards_leaves_it_out():
    chapter = {"report_id": "r", "category_id": "508-ch4", "category": "Chapter 4: Hardware", "level": None, "rows": [],
               "standards": ["Revised Section 508 standards"], "listed": ["Web Content Accessibility Guidelines 2.2"]}
    unanswered = [{"criterion_id": "c-402", "category_id": "508-ch4"}]
    statements, _, covers = expand.standards_statements([chapter], unanswered)
    assert [(s["props"]["kind"], s["props"]["basis"]) for s in statements] == [(expand.NOT_INCLUDED, expand.INFERRED)]
    assert [c["criterion_id"] for c in covers] == ["c-402"]
    # A document that lists no standard at all says nothing about any of them.
    assert expand.standards_statements([{**chapter, "listed": []}], unanswered) == ([], [], [])


@pytest.mark.skipif(not os.environ.get("ACR_MODEL_TESTS"), reason="calls the model. Set ACR_MODEL_TESTS=1 to run it.")
def test_the_model_and_the_check_together():
    """One request for each sentence, as stage 02 makes one for each report. The checked answer reaches the categories expected."""
    wrong = []
    for case in CASES:
        answer = expand.name_report_scope([{"place": "notes", "text": case["text"]}], CATEGORIES)
        got = _reached(case, answer["sentences"])
        if got != case["reaches"]:
            wrong.append(f"{case['text']}\n    got {got}\n    want {case['reaches']}")
    assert not wrong, f"{len(wrong)} of {len(CASES)} sentences:\n" + "\n".join(wrong)
