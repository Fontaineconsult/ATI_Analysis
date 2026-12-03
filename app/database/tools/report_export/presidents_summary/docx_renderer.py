"""Render a President's Summary Report model to a Word document.

The structure is Appendix A of the Chancellor's Office template, in its order:

    title block      program kicker, report title, campus
    header fields    Campus, Reporting year, Prepared by, ATI Executive Sponsor, Date submitted
    Executive Summary
    Status at a Glance   counts per status level and priority area, previous year in parentheses
    Web                  Milestones met, Automated and manual testing, Top priorities below Established
    Instructional Materials, Procurement   Milestones met, Top priorities below Established
    Support Requested from Leadership
    President's Acknowledgment   Reviewed by, Signature, Date, Comments

The template is two to three pages, so there is no cover and no contents page. The
visual system and the low-level helpers are the annual report's (annual_report.theme and
annual_report.docx_renderer), so the two documents read as one family. A text box with
nothing saved prints a visible placeholder rather than disappearing.

The renderer takes the model dict and never touches the graph.
"""
from __future__ import annotations

import re
from copy import deepcopy
from itertools import count

from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.shared import Inches, Pt

from ..annual_report import theme as T
from ..annual_report.docx_renderer import (
    LOGO,
    _add_logo,
    _cell_margins,
    _field,
    _fill_cell,
    _install_styles,
    _mark_updatable_fields,
    _page_setup,
    _paragraph_border_bottom,
    _set_col_widths,
    _set_font,
    _shade,
    _table_borders,
)

REPORT_TITLE = "ATI President's Summary Report"
EMPTY_TEXT = "No text has been saved for this section."

PREVIOUS_MARK = "*"
STATUS_NOTE_MARK = "**"
BODY_INDENT = Inches(0.25)
LIST_INDENT = Inches(0.55)
HANGING = Inches(0.3)
_NUMBERED = re.compile(r"^\d+[.)]\s+(.*)$")
_BULLET = re.compile(r"^[-*•]\s+(.*)$")

AREA_FIELDS = [
    ("milestones", "Milestones met"),
    ("testing", "Automated and manual testing"),
    ("priorities", "Top priorities below Established"),
]


# --------------------------------------------------------------------------- #
# Building blocks                                                              #
# --------------------------------------------------------------------------- #
def _header_footer(section, model):
    footer = section.footer
    footer.is_linked_to_previous = False
    p = footer.paragraphs[0]
    p.text = ""
    p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    run = p.add_run(f"{model['year_label']} {REPORT_TITLE}  ·  {model['campus']['name']}  ·  Page ")
    _set_font(run, T.BODY_FONT, T.SIZE_SMALL, color=T.SLATE)
    _field(p, "PAGE", "1")
    for r in p.runs[-4:]:
        _set_font(r, T.BODY_FONT, T.SIZE_SMALL, color=T.SLATE)


def _field_line(doc, label, value):
    """One header field: a bold label, then the value or a blank line to fill in."""
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(2)
    r = p.add_run(f"{label}: ")
    _set_font(r, T.BODY_FONT, T.SIZE_BODY, bold=True, color=T.NAVY)
    r = p.add_run(value or "")
    _set_font(r, T.BODY_FONT, T.SIZE_BODY, color=T.INK)
    return p


def _field_lines(doc, label, values: list):
    """A header field with several values: the label on its own line, then one value
    per line beneath it, indented."""
    if len(values) < 2:
        return _field_line(doc, label, values[0] if values else "")
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(0)
    p.paragraph_format.keep_with_next = True
    r = p.add_run(f"{label}:")
    _set_font(r, T.BODY_FONT, T.SIZE_BODY, bold=True, color=T.NAVY)
    for i, value in enumerate(values):
        v = doc.add_paragraph()
        v.paragraph_format.left_indent = BODY_INDENT
        v.paragraph_format.space_after = Pt(2) if i == len(values) - 1 else Pt(0)
        r = v.add_run(value)
        _set_font(r, T.BODY_FONT, T.SIZE_BODY, color=T.INK)
    return p


def _restart_numbering(doc) -> int:
    """A new numbering instance on the List Number definition, starting at 1, so each
    text box's list counts from one instead of continuing the previous box's list."""
    base = doc.styles["List Number"].element.pPr.numPr.numId.val
    numbering = doc.part.numbering_part.numbering_definitions._numbering
    abstract_id = numbering.num_having_numId(base).abstractNumId.val
    num = numbering.add_num(abstract_id)
    num.add_lvlOverride(ilvl=0).add_startOverride(1)
    return num.numId


def _number(paragraph, num_id: int):
    numpr = paragraph._p.get_or_add_pPr().get_or_add_numPr()
    numpr.get_or_add_ilvl().val = 0
    numpr.get_or_add_numId().val = num_id


def _indent(paragraph, *, hanging=False):
    fmt = paragraph.paragraph_format
    if hanging:
        fmt.left_indent = LIST_INDENT
        fmt.first_line_indent = -HANGING
    else:
        fmt.left_indent = BODY_INDENT


def _prose(doc, text):
    """Saved text as Word paragraphs. A line written as '1. ...' becomes an item of a
    real numbered list, a line written as '- ...' a real bullet, anything else a body
    paragraph. The typed marker is dropped because Word supplies its own. An empty
    box prints the placeholder."""
    lines = [line.strip() for line in (text or "").splitlines() if line.strip()]
    if not lines:
        _indent(doc.add_paragraph(EMPTY_TEXT, style="Report Quiet"))
        return
    num_id = None
    for line in lines:
        numbered = _NUMBERED.match(line)
        bullet = _BULLET.match(line)
        if numbered:
            if num_id is None:
                num_id = _restart_numbering(doc)
            p = doc.add_paragraph(numbered.group(1), style="List Number")
            _number(p, num_id)
            _indent(p, hanging=True)
        elif bullet:
            num_id = None
            p = doc.add_paragraph(bullet.group(1), style="List Bullet")
            _indent(p, hanging=True)
        else:
            num_id = None
            _indent(doc.add_paragraph(line))


def _section_heading(doc, text, *, rule=True):
    """A section heading. Every section after the Executive Summary opens with a rule
    and extra space, so the priority areas read as separate blocks."""
    h = doc.add_paragraph(text, style="Heading 1")
    if rule:
        _paragraph_border_top(h, T.NAVY_HEX, size=8, space=8)
        h.paragraph_format.space_before = Pt(22)
    return h


def _paragraph_border_top(paragraph, color_hex: str, size=8, space=6):
    ppr = paragraph._p.get_or_add_pPr()
    pbdr = OxmlElement("w:pBdr")
    top = OxmlElement("w:top")
    top.set(qn("w:val"), "single")
    top.set(qn("w:sz"), str(size))
    top.set(qn("w:space"), str(space))
    top.set(qn("w:color"), color_hex)
    pbdr.append(top)
    ppr.append(pbdr)


def _person_line(people: list) -> str:
    out = []
    for p in people or []:
        if not p or not p.get("name"):
            continue
        out.append(", ".join(x for x in (p["name"], p.get("title"), p.get("email")) if x))
    return "; ".join(out)


# --------------------------------------------------------------------------- #
# Sections                                                                     #
# --------------------------------------------------------------------------- #
def _title_block(doc, model):
    if LOGO.is_file():
        _add_logo(doc, Inches(1.4))
    p = doc.add_paragraph(style="Report Kicker")
    r = p.add_run(f"{T.SYSTEM_NAME}  ·  {T.PROGRAM_NAME}")
    _set_font(r, T.BODY_FONT, T.SIZE_KICKER, bold=True, color=T.STEEL)
    p = doc.add_paragraph(style="Title")
    p.add_run(f"{model['year_label']} {REPORT_TITLE}")
    _paragraph_border_bottom(p, T.NAVY_HEX, size=18, space=6)


def _header_fields(doc, model):
    _field_line(doc, "Campus", model["campus"]["name"])
    _field_line(doc, "Reporting year", model["year_label"])
    _field_line(doc, "Prepared by", _person_line(model["prepared_by"]))
    _field_lines(doc, "ATI Executive Sponsor", [
        _person_line([{"name": s["name"], "title": s.get("title")}])
        for s in model["sponsors"] if s and s.get("name")
    ])
    _field_line(doc, "Date submitted", model["date_submitted"])


def _executive_summary(doc, model):
    _section_heading(doc, "Executive Summary", rule=False)
    _prose(doc, model["executive_summary"])


def _status_at_a_glance(doc, model):
    g = model["status_at_a_glance"]
    _section_heading(doc, "Status at a Glance")
    note = model.get("status_note")
    doc.add_paragraph(
        f"Number of success indicators at each status level, from the {model['year_label']} "
        f"ATI Annual Report.{STATUS_NOTE_MARK if note else ''}",
        style="Report Caption",
    )
    levels = g["levels"]
    table = doc.add_table(rows=1, cols=len(levels) + 1)
    table.alignment = WD_TABLE_ALIGNMENT.LEFT
    _table_borders(table, vertical=True)
    _cell_margins(table)

    header = ["Priority area"] + levels
    for i, h in enumerate(header):
        cell = table.rows[0].cells[i]
        cell.text = ""
        p = cell.paragraphs[0]
        p.style = doc.styles["Report Table"]
        if i == 0:
            _shade(cell, T.TINT)
            r = p.add_run(h)
            _set_font(r, T.BODY_FONT, T.SIZE_TABLE, bold=True, color=T.NAVY)
        else:
            fill, color = T.STATUS_FILL.get(h, T.STATUS_FILL["Unset"])
            _shade(cell, fill)
            r = p.add_run(h)
            _set_font(r, T.BODY_FONT, T.SIZE_TABLE, bold=True, color=color)

    def add_row(label, current, previous, bold=False):
        cells = table.add_row().cells
        _fill_cell(doc, cells[0], label, T.SIZE_TABLE, bold=True)
        for i, lvl in enumerate(levels, 1):
            _fill_cell(doc, cells[i], f"{current[lvl]} ({previous[lvl]}){PREVIOUS_MARK}", T.SIZE_TABLE, bold=bold)
            if bold:
                _shade(cells[i], T.TINT)
        if bold:
            _shade(cells[0], T.TINT)

    for area in g["areas"]:
        add_row(area["name"], area["current"], area["previous"])
    add_row("Total", g["total"]["current"], g["total"]["previous"], bold=True)
    _set_col_widths(table, [Inches(1.6)] + [Inches(0.81)] * len(levels))

    doc.add_paragraph(
        f"{PREVIOUS_MARK} The number in parentheses is the previous year, {model['previous_year']}.",
        style="Report Caption",
    )
    if note:
        doc.add_paragraph(f"{STATUS_NOTE_MARK} {note}", style="Report Caption")
    unset = g["unset"]
    if unset["current"] or unset["previous"]:
        doc.add_paragraph(
            f"Indicators with no status set: {unset['current']} this year "
            f"({unset['previous']} in {model['previous_year']}). They are not counted above.",
            style="Report Caption",
        )
    doc.add_paragraph().paragraph_format.space_after = Pt(2)


def _priority_area(doc, area):
    _section_heading(doc, area["name"])
    if area.get("description"):
        _area_description(doc, area["description"])
    for key, label in AREA_FIELDS:
        if key == "testing" and area["abbrev"] != "web":
            continue
        doc.add_paragraph(label, style="Heading 2")
        _prose(doc, area[key])


def _area_description(doc, text):
    """What the area is responsible for, set back from the content: small, italic, slate."""
    p = doc.add_paragraph()
    _indent(p)
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.keep_with_next = True   # never stranded apart from the area's content
    r = p.add_run(text)
    _set_font(r, T.BODY_FONT, T.SIZE_SMALL, italic=True, color=T.SLATE)


def _support_requested(doc, model):
    _section_heading(doc, "Support Requested from Leadership")
    _prose(doc, model["support_requested"])


# --------------------------------------------------------------------------- #
# Acknowledgment form                                                          #
# --------------------------------------------------------------------------- #
# The acknowledgment is a form built from Word content controls, laid out so it survives
# conversion to PDF:
#   - Word prints a control's placeholder text into the PDF, so every placeholder is
#     blank (non-breaking spaces) and the field is drawn as a rule or a box instead.
#   - The signature has no control. Word's Signature Line is a digital signature that
#     does not survive PDF conversion, so the signature is a rule to sign on paper or with
#     Acrobat's Fill & Sign.
#   - Acrobat's Prepare Form detects the rules and the comment box as fillable fields.
BLANK = "\u00a0" * 12   # non-breaking spaces: a placeholder that prints nothing
_sdt_ids = count(1)


def _sdt(paragraph, *, tag, title, kind="text", value="", multiline=False):
    """Append a content control to ``paragraph``. kind is 'text' or 'date'. An empty
    value shows a blank placeholder, so nothing prints when the field is unfilled."""
    sdt = OxmlElement("w:sdt")
    pr = OxmlElement("w:sdtPr")
    rpr = OxmlElement("w:rPr")
    fonts = OxmlElement("w:rFonts")
    for attr in ("w:ascii", "w:hAnsi", "w:cs"):
        fonts.set(qn(attr), T.BODY_FONT)
    rpr.append(fonts)
    sz = OxmlElement("w:sz")
    sz.set(qn("w:val"), str(int(T.SIZE_BODY.pt * 2)))
    rpr.append(sz)
    pr.append(rpr)
    for name, val in (("w:alias", title), ("w:tag", tag), ("w:id", str(next(_sdt_ids)))):
        el = OxmlElement(name)
        el.set(qn("w:val"), val)
        pr.append(el)
    lock = OxmlElement("w:lock")
    lock.set(qn("w:val"), "sdtLocked")          # the field can be filled but not deleted
    pr.append(lock)
    if not value:
        pr.append(OxmlElement("w:showingPlcHdr"))
    if kind == "date":
        date = OxmlElement("w:date")
        if value:
            date.set(qn("w:fullDate"), f"{value}T00:00:00Z")
        for name, val in (("w:dateFormat", "MMMM d, yyyy"), ("w:lid", "en-US"),
                          ("w:storeMappedDataAs", "dateTime"), ("w:calendar", "gregorian")):
            el = OxmlElement(name)
            el.set(qn("w:val"), val)
            date.append(el)
        pr.append(date)
    else:
        text = OxmlElement("w:text")
        if multiline:
            text.set(qn("w:multiLine"), "1")
        pr.append(text)
    sdt.append(pr)

    content = OxmlElement("w:sdtContent")
    run = OxmlElement("w:r")
    run.append(deepcopy(rpr))
    t = OxmlElement("w:t")
    t.set(qn("xml:space"), "preserve")
    if kind == "date" and value:
        y, m, d = (int(x) for x in value.split("-"))
        t.text = f"{_MONTHS[m - 1]} {d}, {y}"
    else:
        t.text = value or BLANK
    run.append(t)
    content.append(run)
    sdt.append(content)
    paragraph._p.append(sdt)
    return sdt


_MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August",
           "September", "October", "November", "December"]


def _cell_borders(cell, **sides):
    """Set the given borders on one cell: side=(size in eighths of a point, hex colour)."""
    tcpr = cell._element.get_or_add_tcPr()
    borders = OxmlElement("w:tcBorders")
    for side in ("top", "left", "bottom", "right"):
        el = OxmlElement(f"w:{side}")
        if side in sides:
            size, color = sides[side]
            el.set(qn("w:val"), "single")
            el.set(qn("w:sz"), str(size))
            el.set(qn("w:color"), color)
        else:
            el.set(qn("w:val"), "nil")
        el.set(qn("w:space"), "0")
        borders.append(el)
    tcpr.append(borders)


def _form_row(doc, table, label, *, height, box=False):
    """One form row: the label on the left, the field cell on the right drawn as a rule
    (or a box). Returns the field cell's paragraph."""
    from docx.enum.table import WD_ROW_HEIGHT_RULE, WD_CELL_VERTICAL_ALIGNMENT
    row = table.add_row()
    row.height = height
    row.height_rule = WD_ROW_HEIGHT_RULE.AT_LEAST
    trpr = row._tr.get_or_add_trPr()
    trpr.append(OxmlElement("w:cantSplit"))
    label_cell, field_cell = row.cells
    _cell_borders(label_cell)
    rule = (8, T.NAVY_HEX)
    if box:
        _cell_borders(field_cell, top=rule, left=rule, bottom=rule, right=rule)
    else:
        _cell_borders(field_cell, bottom=rule)
    label_cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.TOP if box else WD_CELL_VERTICAL_ALIGNMENT.BOTTOM
    field_cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.TOP if box else WD_CELL_VERTICAL_ALIGNMENT.BOTTOM
    lp = label_cell.paragraphs[0]
    lp.paragraph_format.space_after = Pt(2)
    lp.paragraph_format.keep_with_next = True
    r = lp.add_run(label)
    _set_font(r, T.BODY_FONT, T.SIZE_BODY, bold=True, color=T.NAVY)
    fp = field_cell.paragraphs[0]
    fp.paragraph_format.space_after = Pt(2)
    fp.paragraph_format.keep_with_next = True
    return fp


def _acknowledgment(doc, model):
    ack = model["acknowledgment"]
    _section_heading(doc, "President's Acknowledgment")
    by = ack.get("by") or {}

    table = doc.add_table(rows=0, cols=2)
    table.alignment = WD_TABLE_ALIGNMENT.LEFT
    table.autofit = False
    _cell_margins(table, top=40, bottom=40, left=60, right=60)

    _sdt(_form_row(doc, table, "Reviewed by", height=Inches(0.4)),
         tag="ack-reviewed-by", title="Reviewed by (president's name)", value=by.get("name", ""))
    _form_row(doc, table, "Signature", height=Inches(0.6))
    _sdt(_form_row(doc, table, "Date", height=Inches(0.4)),
         tag="ack-date", title="Date", kind="date", value=ack.get("date", ""))
    spacer = table.add_row()
    for c in spacer.cells:
        _cell_borders(c)
    spacer.height = Inches(0.15)
    _sdt(_form_row(doc, table, "Comments (optional)", height=Inches(1.4), box=True),
         tag="ack-comments", title="Comments (optional)", value=ack.get("comments", ""),
         multiline=True)

    _set_col_widths(table, [Inches(1.6), Inches(4.9)])


# --------------------------------------------------------------------------- #
# Entry                                                                        #
# --------------------------------------------------------------------------- #
def _install_report_styles(doc):
    """The annual report's styles, scaled for a two-to-three page briefing."""
    _install_styles(doc)
    styles = doc.styles
    styles["Title"].font.size = Pt(22)
    styles["Heading 1"].font.size = Pt(14)
    styles["Heading 1"].paragraph_format.space_before = Pt(14)
    styles["Heading 2"].font.size = Pt(11.5)
    styles["Heading 2"].font.color.rgb = T.STEEL
    styles["Heading 2"].paragraph_format.space_before = Pt(8)
    styles["Heading 2"].paragraph_format.space_after = Pt(3)


def render(model: dict, path: str) -> str:
    """Write the document for ``model`` to ``path`` and return the path."""
    global _sdt_ids
    _sdt_ids = count(1)   # control ids restart per document, so equal models give equal files
    doc = Document()
    _install_report_styles(doc)
    _page_setup(doc)
    _header_footer(doc.sections[0], model)

    _title_block(doc, model)
    _header_fields(doc, model)
    _executive_summary(doc, model)
    _status_at_a_glance(doc, model)
    for area in model["areas"]:
        _priority_area(doc, area)
    _support_requested(doc, model)
    _acknowledgment(doc, model)

    _mark_updatable_fields(doc)
    doc.save(path)
    return path
