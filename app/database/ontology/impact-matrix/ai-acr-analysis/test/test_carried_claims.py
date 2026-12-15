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
import terms  # noqa: E402

WEB = terms.value("Component.name", "Web")
SOFTWARE = terms.value("Component.name", "Software")
AUTHORING = terms.value("Component.name", "Authoring Tool")
CLOSED = terms.value("Component.name", "Closed")

NOTE = "note-1"
LICENSED = [{"note_id": NOTE, "category_id": "en-clause-9", "basis": "resolved"}, {"note_id": NOTE, "category_id": "en-clause-11", "basis": "resolved"},
            {"note_id": NOTE, "category_id": "508-ch5", "basis": "inferred"}]


def _link(target, category, result="x-1", through="wcag:1.1.1"):
    return {"result_id": result, "through_id": through, "target_id": target, "category_id": category, "editions": ["INT-2.5"]}


def _carry(also, undone=(), answered=(), spoken=None, template="INT-2.5"):
    return expand.carried("r", list(also), list(undone), LICENSED, [], template, set(answered), spoken or {})


def test_a_claim_is_carried_where_the_coverage_note_names_the_category():
    claims, declared, conflicts, stopped = _carry([_link("en:9.1.1.1", "en-clause-9"), _link("en:4.2.1", "en-clause-4")])
    assert [c["target_id"] for c in claims] == ["en:9.1.1.1"]   # Clause 4 is not named by the note
    assert not declared and not conflicts and not any(stopped.values())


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
    assert not conflicts and stopped["stopped_by_own_row"] == 1 and stopped["stopped_by_a_statement"] == 0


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


# ---- the document's own 'Also applies to' lines -----------------------------

CELL = ("1.4.2 Audio Control (Level A)\nAlso applies to:\nEN 301 549 Criteria\n● 9.1.4.2 (Web)\n● 11.1.4.2 (Open Functionality Software)\n"
        "● 11.1.4.2 (Closed Software) – Does not apply\n● 12.1.2 (Product Docs)\nRevised Section 508\n● 501 (Web)(Software)\n● 504.2 (Authoring Tool)")
CRITERIA = [{"criterion_id": "en:9.1.4.2", "number": "9.1.4.2", "category_id": "en-clause-9", "family": "EN 301 549"},
            {"criterion_id": "en:11.1.4.2", "number": "11.1.4.2", "category_id": "en-clause-11", "family": "EN 301 549"},
            {"criterion_id": "508:501", "number": "501", "category_id": "508-ch5", "family": "Revised Section 508"},
            {"criterion_id": "508:504.2", "number": "504.2", "category_id": "508-ch5", "family": "Revised Section 508"}]


def test_a_cell_is_read_line_by_line_under_its_standard():
    assert expand.printed_also(CELL) == [
        ("EN 301 549", "9.1.4.2", True, [WEB]), ("EN 301 549", "11.1.4.2", True, ["Open Functionality Software"]),
        ("EN 301 549", "11.1.4.2", False, ["Closed Software"]), ("EN 301 549", "12.1.2", True, ["Product Docs"]),
        ("Revised Section 508", "501", True, [WEB, SOFTWARE]), ("Revised Section 508", "504.2", True, [AUTHORING])]


def test_a_cell_with_no_such_lines_gives_none():
    assert expand.printed_also("1.4.2 Audio Control (Level A)") is None
    assert expand.printed_also(None) is None


def test_the_template_is_used_when_no_cell_prints_lines():
    assert expand.document_links([{"result_id": "x-1", "through_id": "wcag:1.4.2", "cell": "1.4.2 Audio Control (Level A)"}], CRITERIA) is None


def test_the_documents_lines_give_the_links_and_name_what_the_catalog_lacks():
    cells = [{"result_id": "x-1", "through_id": "wcag:1.4.2", "cell": CELL}, {"result_id": "x-2", "through_id": "wcag:1.1.1", "cell": "1.1.1 Non-text Content (Level A)"}]
    links, unknown = expand.document_links(cells, CRITERIA)
    assert [(l["through_id"], l["target_id"]) for l in links] == [("wcag:1.4.2", "en:9.1.4.2"), ("wcag:1.4.2", "en:11.1.4.2"), ("wcag:1.4.2", "508:501"), ("wcag:1.4.2", "508:504.2")]
    assert unknown == ["EN 301 549 12.1.2"]   # the row for 1.1.1 prints no line, so it carries nothing


def test_a_documents_line_is_not_held_to_the_template():
    link = dict(_link("en:9.1.1.1", "en-clause-9"), editions=None, lines_from=expand.FROM_DOCUMENT)
    claims, _, _, _ = _carry([link], template="WCAG-2.5")
    assert [(c["target_id"], c["lines_from"]) for c in claims] == [("en:9.1.1.1", expand.FROM_DOCUMENT)]


def test_a_hollow_bullet_printed_as_the_letter_o_is_a_list_mark():
    cell = "1.4.2 Audio Control (Level A)\nAlso applies to:\n• EN 301 549 Criteria\no 9.1.4.2 (Web)\n• Revised Section 508\no 501 (Web)(Software)"
    assert expand.printed_also(cell) == [("EN 301 549", "9.1.4.2", True, [WEB]), ("Revised Section 508", "501", True, [WEB, SOFTWARE])]


# ---- a row that answers by component ----------------------------------------

def _by_component(target, category, contexts, components):
    return dict(_link(target, category), contexts=contexts, components=components)


def test_a_web_answer_carries_to_the_web_line_only():
    also = [_by_component("en:9.1.1.1", "en-clause-9", [WEB], [WEB]), _by_component("en:11.1.1.1", "en-clause-11", ["Open Functionality Software"], [WEB]),
            _by_component("508:504.2", "508-ch5", [AUTHORING], [WEB]), _by_component("508:501", "508-ch5", [WEB, SOFTWARE], [WEB])]
    claims, _, _, stopped = _carry(also)
    assert [(c["target_id"], c["components"]) for c in claims] == [("en:9.1.1.1", [WEB]), ("508:501", [WEB])]
    assert stopped["stopped_by_component"] == 2


def test_a_row_with_one_answer_for_the_whole_product_is_carried_whole():
    claims, _, _, stopped = _carry([_by_component("en:11.1.1.1", "en-clause-11", ["Open Functionality Software"], [])])
    assert [(c["target_id"], c["components"]) for c in claims] == [("en:11.1.1.1", None)] and not stopped["stopped_by_component"]


def test_two_lines_for_one_criterion_are_read_together():
    also = [_by_component("en:11.1.4.2", "en-clause-11", ["Open Functionality Software"], [CLOSED, WEB]),
            _by_component("en:11.1.4.2", "en-clause-11", ["Closed Software"], [CLOSED, WEB])]
    claims, _, _, _ = _carry(also)
    assert [(c["target_id"], c["components"]) for c in claims] == [("en:11.1.4.2", [CLOSED])]


def test_a_label_outside_the_templates_five_matches_no_line():
    claims, _, _, stopped = _carry([_by_component("en:11.1.1.1", "en-clause-11", ["Open Functionality Software"], ["Mobile App"])])
    assert not claims and stopped["stopped_by_component"] == 1


def test_the_parentheses_of_a_line_name_a_component_or_none():
    named = {c: expand.component_of(c) for c in [WEB, "Non-web document", "Open Functionality Software", "Closed Software", SOFTWARE, AUTHORING, "Product Docs", "Support Docs"]}
    assert named == {WEB: expand.WEB, "Non-web document": expand.ELECTRONIC_DOCS, "Open Functionality Software": expand.SOFTWARE, "Closed Software": expand.CLOSED,
                     SOFTWARE: expand.SOFTWARE, AUTHORING: expand.AUTHORING_TOOL, "Product Docs": None, "Support Docs": None}


# ---- a coverage note that leaves something out -------------------------------

CATALOG = [{"criterion_id": "en:9.1.1.1", "number": "9.1.1.1", "category_id": "en-clause-9", "family": "EN 301 549"},
           {"criterion_id": "en:5.2", "number": "5.2", "category_id": "en-clause-5", "family": "EN 301 549"},
           {"criterion_id": "en:6.1", "number": "6.1", "category_id": "en-clause-6", "family": "EN 301 549"},
           {"criterion_id": "508:504.2", "number": "504.2", "category_id": "508-ch5", "family": "Revised Section 508"},
           {"criterion_id": "508:602.3", "number": "602.3", "category_id": "508-ch6", "family": "Revised Section 508"}]
TEMPLATE_NOTES = [
    {"templates": ["INT-2.5"], "text": "Tables 1 and 2 also document conformance with:\nEN 301 549: Chapter 9 - Web, Sections 10.1-10.4 of Chapter 10 - Non-Web documents\n"
                                       "Revised Section 508: Chapter 5 – 501.1 Scope, 504.2 Content Creation or Editing, and Chapter 6 – 602.3 Electronic Support Documentation."},
    {"templates": ["508-2.5"], "text": "Tables 1 and 2 also document conformance with Revised Section 508:\nChapter 5 – 501.1 Scope, 504.2 Content Creation or Editing\n"
                                       "Chapter 6 – 602.3 Electronic Support Documentation"}]


def _coverage(text, template=None):
    categories, criteria = expand.coverage([{"note_id": NOTE, "printed_text": text}], CATALOG, TEMPLATE_NOTES, template)
    return sorted((r["category_id"], r["basis"]) for r in categories), sorted((r["criterion_id"], r["basis"]) for r in criteria)


def test_a_note_that_prints_standard_and_chapter_is_resolved():
    assert _coverage("Tables 1 and 2 also document conformance with:\nEN 301 549: Chapter 9 - Web") == ([("en-clause-9", "resolved")], [])


def test_a_standard_named_with_no_chapter_reaches_what_the_templates_note_names():
    # Kudoboard prints this.
    categories, criteria = _coverage("Tables 1 and 2 also document conformance with Revised Section 508")
    assert categories == [("508-ch5", "inferred"), ("508-ch6", "inferred")]
    assert criteria == [("508:504.2", "inferred"), ("508:602.3", "inferred")]


def test_chapters_with_no_standard_belong_to_the_standard_whose_note_names_them():
    # Mentor Collective 2019 prints this. EN 301 549 has a Clause 5 and a Clause 6 too, and its note names neither.
    categories, criteria = _coverage("Tables 1 and 2 also document conformance with:\n Chapter 5 – 501.1 Scope, 504.2 Content Creation or Editing\n"
                                     " Chapter 6 – 602.3 Electronic Support Documentation")
    assert categories == [("508-ch5", "inferred"), ("508-ch6", "inferred")]
    assert criteria == [("508:504.2", "inferred"), ("508:602.3", "inferred")]


def test_a_first_line_alone_reaches_what_the_measured_templates_note_names():
    first = "Tables 1 and 2 also document conformance with:"
    assert _coverage(first, "508-2.5")[0] == [("508-ch5", "inferred"), ("508-ch6", "inferred")]
    assert _coverage(first, "INT-2.5")[0] == [("508-ch5", "inferred"), ("508-ch6", "inferred"), ("en-clause-9", "inferred")]
    assert _coverage(first, "WCAG-2.5") == ([], [])   # that template prints no coverage note
    assert _coverage(first) == ([], [])


def test_a_claim_takes_the_basis_of_the_note_that_reaches_it():
    claims, _, _, _ = _carry([_link("508:501", "508-ch5"), _link("en:9.1.1.1", "en-clause-9")])
    assert {c["target_id"]: c["basis"] for c in claims} == {"508:501": "inferred", "en:9.1.1.1": "resolved"}


def test_lines_run_together_are_read_and_2017_section_508_is_the_revised_one():
    # Kudoboard prints this in the heading of each WCAG table.
    heading = "Table 1: Success Criteria, Level A. Also applies to:2017 Section 508, 501\n(Web)(Software)."
    assert expand.printed_also(heading) == [("Revised Section 508", "501", True, [WEB, SOFTWARE])]


def test_a_line_in_the_tables_heading_stands_for_every_row_under_it():
    heading = "Table 1: Success Criteria, Level A. Also applies to:2017 Section 508, 501 (Web)(Software)."
    cells = [{"result_id": "x-1", "through_id": "wcag:1.1.1", "cell": "1.1.1 Non-text Content", "heading": heading},
             {"result_id": "x-2", "through_id": "wcag:1.4.2", "cell": CELL, "heading": heading}]
    links, _ = expand.document_links(cells, CRITERIA)
    assert [(l["through_id"], l["target_id"]) for l in links if l["through_id"] == "wcag:1.1.1"] == [("wcag:1.1.1", "508:501")]
    assert len([l for l in links if l["through_id"] == "wcag:1.4.2"]) == 4   # a row with lines of its own keeps them
