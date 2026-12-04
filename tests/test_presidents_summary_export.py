"""The President's Summary Report export: status counts, assembly, and a rendered document.
No database."""
from __future__ import annotations

import docx
import pytest

from app.database.tools.report_export.presidents_summary import model as M
from app.database.tools.report_export.presidents_summary.docx_renderer import (
    ADDENDUM_TITLE, EMPTY_TEXT, PREPARATION_NOTE, render,
)

pytestmark = pytest.mark.unit

YEAR = "2025-2026"
PREV = "2024-2025"


def test_year_labels():
    assert M.short_year(YEAR) == "2025-26"
    assert M.previous_year(YEAR) == PREV


def test_status_at_a_glance_counts_by_area_and_year():
    rows = [
        ("Web", YEAR, "Initiated", 3),
        ("Web", PREV, "Not Started", 2),
        ("Procurement", YEAR, "Defined", 4),
        ("Instructional Materials", YEAR, None, 1),          # no status set
        ("Communication & Training", YEAR, "Defined", 9),    # not a report area
        ("Web", "2023-2024", "Defined", 7),                  # neither year
    ]
    g = M.status_at_a_glance(rows, YEAR, PREV)
    by = {a["abbrev"]: a for a in g["areas"]}
    assert [a["abbrev"] for a in g["areas"]] == ["web", "ins", "pro"]
    assert by["web"]["current"]["Initiated"] == 3
    assert by["web"]["previous"]["Not Started"] == 2
    assert by["pro"]["current"]["Defined"] == 4
    assert g["total"]["current"]["Defined"] == 4
    assert g["total"]["current"]["Initiated"] == 3
    assert g["unset"] == {"current": 1, "previous": 0}
    assert g["levels"] == M.STATUS_ORDER


def _model(text):
    glance = M.status_at_a_glance([("Web", YEAR, "Initiated", 2)], YEAR, PREV)
    return M.assemble(
        YEAR, {"abbreviation": "csueb", "name": "CSU East Bay"}, text, glance,
        sponsors=[{"name": "A Sponsor", "title": "Provost", "email": ""}],
    )


def test_assemble_without_saved_report_keeps_every_box_empty():
    m = _model(None)
    assert m["executive_summary"] == "" and m["support_requested"] == ""
    assert [a["abbrev"] for a in m["areas"]] == ["web", "ins", "pro"]
    assert all(a["milestones"] == "" for a in m["areas"])
    assert m["year_label"] == "2025-26"


def test_render_follows_the_template_order(tmp_path):
    text = {
        "report_identifier": "2025-2026-csueb-psr",
        "executive_summary": "One sentence.",
        "support_requested": "Staff.",
        "areas": {
            "web": {"milestones": "1. First.\n2. Second.", "testing": "Homepage fails.", "priorities": "1. 1.2-web"},
            "ins": {"milestones": "IM done.", "testing": None, "priorities": None},
            "pro": {"milestones": None, "testing": None, "priorities": "1. 4.6-pro"},
        },
    }
    path = render(_model(text), str(tmp_path / "psr.docx"))
    d = docx.Document(path)
    headings = [(p.style.name, p.text) for p in d.paragraphs if p.style.name.startswith("Heading")]
    assert headings == [
        ("Heading 1", "Executive Summary"),
        ("Heading 1", "Status at a Glance"),
        ("Heading 1", "Web"),
        ("Heading 2", "Milestones met"),
        ("Heading 2", "Automated and manual testing"),
        ("Heading 2", "Top priorities below Established"),
        ("Heading 1", "Instructional Materials"),
        ("Heading 2", "Milestones met"),
        ("Heading 2", "Top priorities below Established"),
        ("Heading 1", "Procurement"),
        ("Heading 2", "Milestones met"),
        ("Heading 2", "Top priorities below Established"),
        ("Heading 1", "Support Requested from Leadership"),
        ("Heading 1", ADDENDUM_TITLE),
        ("Heading 1", "President's Acknowledgment"),
    ]
    body = [p.text for p in d.paragraphs]
    # The addendum's note follows its heading, at caption size.
    note = d.paragraphs[body.index(ADDENDUM_TITLE) + 1]
    assert (note.text, note.style.name) == (PREPARATION_NOTE, "Report Caption")
    # A typed "1. " line becomes a real Word list item; the typed marker is dropped.
    items = [p for p in d.paragraphs if p.text in ("First.", "Second.", "WEB-1.2", "PRO-4.6")]
    assert [p.style.name for p in items] == ["List Number"] * 4
    num_ids = [p._p.pPr.numPr.numId.val for p in items]
    assert num_ids[0] == num_ids[1]                  # one list per text box
    assert len({num_ids[0], num_ids[2], num_ids[3]}) == 3   # each box restarts at 1
    assert body.count(EMPTY_TEXT) == 2          # ins.priorities and pro.milestones
    # Header fields: label, tab, value. Campus and Reporting year share a line.
    assert "Campus	CSU East Bay	Reporting year	2025-26" in body
    assert "ATI Executive Sponsor	A Sponsor, Provost" in body
    assert "Prepared by	" in body and "Date submitted	" in body   # blank, kept to fill in
    # Status table: header row plus three areas and the total, "current (previous)" cells.
    table = d.tables[0]
    assert len(table.rows) == 5
    assert table.rows[1].cells[0].text == "Web"
    assert table.rows[1].cells[2].text == "2 (0)*"


def test_each_area_prints_its_description(tmp_path):
    m = _model(None)
    assert all(a["description"] for a in m["areas"])
    d = docx.Document(render(m, str(tmp_path / "psr.docx")))
    texts = [p.text for p in d.paragraphs]
    for a in m["areas"]:
        assert texts[texts.index(a["name"]) + 1] == a["description"]


def test_composite_keys_print_in_report_form():
    assert M.report_keys("1.6-ins: x. 1.2-web and 4.6-pro; 2025-26 stays") == \
        "IM-1.6: x. WEB-1.2 and PRO-4.6; 2025-26 stays"
    m = _model({"areas": {"ins": {"priorities": "1. 5.16-ins: Publish."}}})
    assert m["areas"][1]["priorities"] == "1. IM-5.16: Publish."


def test_status_note_prints_only_for_its_year(tmp_path):
    m = _model(None)
    assert "Bar Coverage" in m["status_note"]
    texts = [p.text for p in docx.Document(render(m, str(tmp_path / "a.docx"))).paragraphs]
    assert any(t.startswith("** ") and "Bar Coverage" in t for t in texts)
    assert any(t.endswith("ATI Annual Report.**") for t in texts)
    later = M.assemble("2026-2027", {"abbreviation": "x", "name": "X"}, None,
                       M.status_at_a_glance([], "2026-2027", "2025-2026"))
    assert later["status_note"] == ""


def test_acknowledgment_is_a_form_of_content_controls(tmp_path):
    from docx.oxml.ns import qn
    d = docx.Document(render(_model(None), str(tmp_path / "f.docx")))
    sdts = d.element.body.findall(".//" + qn("w:sdt"))
    tags = [s.find(qn("w:sdtPr")).find(qn("w:tag")).get(qn("w:val")) for s in sdts]
    assert tags == ["ack-reviewed-by", "ack-date", "ack-comments"]
    date_pr = sdts[1].find(qn("w:sdtPr"))
    assert date_pr.find(qn("w:date")) is not None
    # Unfilled fields print nothing: the placeholder is non-breaking spaces only.
    for s in sdts:
        text = "".join(t.text for t in s.iter(qn("w:t")))
        assert text.strip(" ") == ""
    assert "______________" not in "".join(p.text for p in d.paragraphs)


def test_logo_has_alt_text(tmp_path):
    from docx.oxml.ns import qn
    d = docx.Document(render(_model(None), str(tmp_path / "l.docx")))
    doc_prs = d.element.body.findall(".//" + qn("wp:docPr"))
    assert [p.get("descr") for p in doc_prs] == ["SFBRN logo"]


def _rendered(tmp_path, text=None):
    return docx.Document(render(_model(text), str(tmp_path / "r.docx")))


def test_executive_summary_is_a_tinted_panel(tmp_path):
    from docx.oxml.ns import qn
    d = _rendered(tmp_path, {"executive_summary": "One sentence.", "support_requested": "Staff."})
    by_text = {p.text: p for p in d.paragraphs}
    summary = by_text["One sentence."]._p.pPr
    assert summary.find(qn("w:shd")) is not None
    assert summary.find(qn("w:pBdr")).find(qn("w:left")) is not None
    # Only the summary: every other box is plain body text.
    assert by_text["Staff."]._p.pPr is None or by_text["Staff."]._p.pPr.find(qn("w:shd")) is None


def test_leading_indicator_key_is_bold_and_the_text_is_unchanged(tmp_path):
    d = _rendered(tmp_path, {"areas": {"web": {"priorities": "1. 1.2-web: Build the list."}}})
    item = next(p for p in d.paragraphs if p.text == "WEB-1.2: Build the list.")
    assert [(r.text, bool(r.font.bold)) for r in item.runs] == [("WEB-1.2:", True), (" Build the list.", False)]


def test_footer_counts_pages_and_page_one_has_no_running_header(tmp_path):
    from docx.oxml.ns import qn
    d = _rendered(tmp_path)
    section = d.sections[0]
    assert section.different_first_page_header_footer
    assert section.first_page_header.paragraphs[0].text == ""
    assert section.header.paragraphs[0].text == "CSU East Bay	2025-26 ATI President's Summary Report"
    for footer in (section.footer, section.first_page_footer):
        fields = [i.text.strip() for i in footer._element.iter(qn("w:instrText"))]
        assert fields == ["PAGE", "NUMPAGES"]


def test_document_title_and_table_header_row(tmp_path):
    from docx.oxml.ns import qn
    d = _rendered(tmp_path)
    assert d.core_properties.title == "2025-26 ATI President's Summary Report: CSU East Bay"
    assert d.core_properties.author != "python-docx"
    assert d.tables[0].rows[0]._tr.trPr.find(qn("w:tblHeader")) is not None
