"""A carried claim is withheld where the document answers the criterion itself or says the opposite.

    pytest test/test_carried_claims.py

carried() in 02_expand/expand.py is given plain rows here, so the test needs no graph and no model.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
CORE = HERE.parent
for folder in (CORE, CORE / "02_expand", CORE.parent / "neo4j"):
    if str(folder) not in sys.path:
        sys.path.insert(0, str(folder))

import expand  # noqa: E402

NOTE = "note-1"
LICENSED = [{"note_id": NOTE, "category_id": "en-clause-9"}, {"note_id": NOTE, "category_id": "en-clause-11"}, {"note_id": NOTE, "category_id": "508-ch5"}]


def _link(target, category, result="x-1", through="wcag:1.1.1"):
    return {"result_id": result, "through_id": through, "target_id": target, "category_id": category, "editions": ["INT-2.5"]}


def _carry(also, undone=(), answered=(), spoken=None, template="INT-2.5"):
    return expand.carried("r", list(also), list(undone), LICENSED, [], template, set(answered), spoken or {})


def test_a_claim_is_carried_where_the_coverage_note_names_the_category():
    claims, declared, conflicts, stopped = _carry([_link("en:9.1.1.1", "en-clause-9"), _link("en:4.2.1", "en-clause-4")])
    assert [c["target_id"] for c in claims] == ["en:9.1.1.1"]   # Clause 4 is not named by the note
    assert not declared and not conflicts and stopped == {"stopped_by_own_row": 0, "stopped_by_a_statement": 0}


def test_no_claim_onto_a_criterion_with_a_row_of_its_own():
    claims, _, conflicts, stopped = _carry([_link("en:11.8.2", "en-clause-11")], answered=["en:11.8.2"])
    assert not claims and not conflicts and stopped["stopped_by_own_row"] == 1


def test_no_claim_into_a_category_the_document_speaks_to_and_the_conflict_is_kept():
    also = [_link("en:11.1.1.1", "en-clause-11", result="x-1"), _link("en:11.1.1.1", "en-clause-11", result="x-2"), _link("en:9.1.1.1", "en-clause-9")]
    claims, _, conflicts, stopped = _carry(also, spoken={"en-clause-11": "statement-11"})
    assert [c["target_id"] for c in claims] == ["en:9.1.1.1"]
    assert conflicts == [{"statement_id": "statement-11", "note_id": NOTE, "claims_withheld": 2}]
    assert stopped["stopped_by_a_statement"] == 2


def test_a_row_of_its_own_comes_before_a_statement():
    _, _, conflicts, stopped = _carry([_link("en:11.8.2", "en-clause-11")], answered=["en:11.8.2"], spoken={"en-clause-11": "statement-11"})
    assert not conflicts and stopped == {"stopped_by_own_row": 1, "stopped_by_a_statement": 0}


def test_a_not_evaluated_row_is_carried_as_not_evaluated():
    undone = [{"through_id": "wcag:1.4.3", "target_id": "en:9.1.4.3", "category_id": "en-clause-9", "editions": ["INT-2.5"]}]
    claims, declared, _, _ = _carry([], undone=undone)
    assert not claims and [(d["target_id"], d["result_id"]) for d in declared] == [("en:9.1.4.3", None)]


def test_a_line_the_measured_template_does_not_print_carries_nothing():
    claims, declared, _, _ = _carry([_link("en:9.1.1.1", "en-clause-9")], template="WCAG-2.5")
    assert not claims and not declared


def test_a_statement_that_refers_elsewhere_stops_nothing():
    statements = [{"id": "s-9", "props": {"kind": expand.REFERS_ELSEWHERE}}, {"id": "s-8", "props": {"kind": expand.NOT_INCLUDED}}]
    accounts = [{"statement_id": "s-9", "category_id": "en-clause-9"}, {"statement_id": "s-8", "category_id": "en-clause-8"}]
    assert expand.spoken_to(statements, [], accounts) == {"en-clause-8": "s-8"}
