"""Render a President's Summary Report model to a Word document.

The structure is Appendix A of the Chancellor's Office template, in its order:

    title block      logo and program over a heavy rule, report title, campus
    header fields    Campus and Reporting year, Prepared by, ATI Executive Sponsor, Date submitted
    Executive Summary
    Status at a Glance   counts per status level and priority area, previous year in parentheses
    Web                  Milestones met, Automated and manual testing, Top priorities below Established
    Instructional Materials, Procurement   Milestones met, Top priorities below Established
    Support Requested from Leadership
    Addendum             how the report was prepared, set small (not part of the template)
    President's Acknowledgment   Reviewed by, Signature, Date, Comments

The template is two to three pages, so there is no cover and no contents page. Page one
is the briefing: the header fields, the Executive Summary as a tinted panel, and Status
at a Glance. Later pages carry a running header, and every page a footer with
"Page n of m". The colours, faces and low-level helpers are the annual report's
(annual_report.theme and annual_report.docx_renderer), so the two documents read as one
family. A text box with nothing saved prints a visible placeholder rather than
disappearing.

Nothing is a floating shape or a text box, and no table is used for layout: the masthead,
the header fields and the summary panel are ordinary paragraphs with tab stops, borders
and shading, so the reading order is the visual order.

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
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_TAB_ALIGNMENT
from docx.shared import Inches, Pt

from ..annual_report import theme as T
from ..annual_report.docx_renderer import (
    LOGO,
    _add_logo,
    _cell_margins,
    _field,
    _install_styles,
    _mark_updatable_fields,
    _page_setup,
    _set_col_widths,
    _set_font,
    _shade,
    _table_borders,
)

REPORT_TITLE = "ATI President's Summary Report"
EMPTY_TEXT = "No text has been saved for this section."
AUTHOR = "SFBRN Accessible Technology Initiative"
ADDENDUM_TITLE = "Addendum on the Preparation of This Report"
PREPARATION_NOTE = (
    "This report was drafted with AI assistance from the ATI evidence record, which holds "
    "the campus's meeting minutes, scan results, plans and documentation for the year. "
    "Staff reviewed each statement against its source before submission."
)

PREVIOUS_MARK = "*"
STATUS_NOTE_MARK = "**"
CONTENT_WIDTH = Inches(6.5)       # letter page less the two one-inch margins
PAGE_MARGIN_TOP = Inches(0.8)     # tighter than the annual report, so page one holds
PAGE_MARGIN_BOTTOM = Inches(0.85) # the summary and Status at a Glance together
META_LABEL = Inches(1.75)         # width of the label column in the header fields
META_SECOND = Inches(3.9)         # where a second field starts when two share a line
META_SECOND_LABEL = Inches(1.25)
LIST_INDENT = Inches(0.25)        # the numbering definition tabs its text to 0.25 inch
HANGING = Inches(0.25)
RULE_GAP = Pt(5)                  # white between a section's rule and its heading band
BAND_INSET = Pt(7.5)              # a heading band's side padding, kept inside the margins
CALLOUT_INSET = Inches(0.19)      # keeps the summary panel's bar and fill inside the margins
CALLOUT_PARAGRAPH_GAP = Pt(6)     # between two paragraphs of the summary panel
SIZE_LABEL = Pt(8)                # small capitals: field labels, running header and footer
SIZE_PREVIOUS = Pt(8.5)           # the previous year's count beside this year's
SIZE_COUNT = Pt(10.5)
TRACKING = 0.6                    # points of letter spacing on small capitals
_NUMBERED = re.compile(r"^\d+[.)]\s+(.*)$")
_BULLET = re.compile(r"^[-*•]\s+(.*)$")
_LEAD_KEY = re.compile(r"^([A-Z]{2,4}-\d+\.\d+:)(\s.*)$")

AREA_FIELDS = [
    ("milestones", "Milestones met"),
    ("testing", "Automated and manual testing"),
    ("priorities", "Top priorities below Established"),
]

# Word reads paragraph and run properties in schema order and may reject a file that
# breaks it. These are the properties this module inserts, with what must follow each.
_PPR_AFTER = {
    "w:pBdr": ("w:shd", "w:tabs", "w:suppressAutoHyphens", "w:kinsoku", "w:wordWrap",
               "w:overflowPunct", "w:topLinePunct", "w:autoSpaceDE", "w:autoSpaceDN",
               "w:bidi", "w:adjustRightInd", "w:snapToGrid", "w:spacing", "w:ind",
               "w:contextualSpacing", "w:mirrorIndents", "w:suppressOverlap", "w:jc",
               "w:textDirection", "w:textAlignment", "w:textboxTightWrap",
               "w:outlineLvl", "w:divId", "w:cnfStyle", "w:rPr", "w:sectPr",
               "w:pPrChange"),
}
_PPR_AFTER["w:shd"] = _PPR_AFTER["w:pBdr"][1:]
_RPR_AFTER = {
    "w:spacing": ("w:w", "w:kern", "w:position", "w:sz", "w:szCs", "w:highlight", "w:u",
                  "w:effect", "w:bdr", "w:shd", "w:fitText", "w:vertAlign", "w:rtl",
                  "w:cs", "w:em", "w:lang", "w:eastAsianLayout", "w:specVanish",
                  "w:oMath"),
}


# --------------------------------------------------------------------------- #
# Low-level helpers                                                            #
# --------------------------------------------------------------------------- #
def _replace_ordered(parent, name, element, after):
    """Put ``element`` in ``parent`` at its schema position, replacing any earlier one."""
    for old in parent.findall(qn(name)):
        parent.remove(old)
    parent.insert_element_before(element, *after[name])


def _borders(paragraph_or_style, **sides):
    """Paragraph borders: side=(size in eighths of a point, hex colour, space in points).
    Sides are top, left, bottom, right and between. Consecutive paragraphs with the
    same borders form one block, and 'between' draws the rule that separates them.
    Called with no sides, it clears the borders."""
    pbdr = OxmlElement("w:pBdr")
    for side in ("top", "left", "bottom", "right", "between"):
        if side not in sides:
            continue
        size, color, space = sides[side]
        el = OxmlElement(f"w:{side}")
        el.set(qn("w:val"), "single")
        el.set(qn("w:sz"), str(size))
        el.set(qn("w:space"), str(space))
        el.set(qn("w:color"), color)
        pbdr.append(el)
    _replace_ordered(paragraph_or_style._element.get_or_add_pPr(), "w:pBdr", pbdr, _PPR_AFTER)


def _paragraph_fill(paragraph, fill_hex: str):
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), fill_hex)
    _replace_ordered(paragraph._p.get_or_add_pPr(), "w:shd", shd, _PPR_AFTER)


def _track(run_or_style, points=TRACKING):
    """Letter spacing, which small capitals need to read as a label."""
    spacing = OxmlElement("w:spacing")
    spacing.set(qn("w:val"), str(int(points * 20)))
    _replace_ordered(run_or_style._element.get_or_add_rPr(), "w:spacing", spacing, _RPR_AFTER)


def _label(paragraph, text, *, size=SIZE_LABEL, color=T.SLATE, bold=True):
    """A run set as a small-capital label. The stored text keeps its case, so a
    screen reader and a copy-paste get ordinary words."""
    run = paragraph.add_run(text)
    _set_font(run, T.BODY_FONT, size, bold=bold, color=color)
    run.font.all_caps = True
    _track(run)
    return run


def _right_tab(paragraph, position=CONTENT_WIDTH):
    paragraph.paragraph_format.tab_stops.add_tab_stop(position, WD_TAB_ALIGNMENT.RIGHT)


def _align_to_margin(table, cell_margin=80):
    """Word hangs a table's edge outside the text margin by the cell padding. Indent it
    by the same amount (twentieths of a point) so its rules line up with the section
    rules above and below."""
    ind = OxmlElement("w:tblInd")
    ind.set(qn("w:w"), str(cell_margin))
    ind.set(qn("w:type"), "dxa")
    tblpr = table._element.tblPr
    anchor = tblpr.find(qn("w:tblBorders"))
    if anchor is not None:
        anchor.addprevious(ind)
    else:
        tblpr.append(ind)


def _repeat_as_header(row):
    """Mark a table row as the header row: assistive technology announces its cells as
    column headers, and Word repeats it if the table breaks across pages."""
    row._tr.get_or_add_trPr().append(OxmlElement("w:tblHeader"))


# --------------------------------------------------------------------------- #
# Building blocks                                                              #
# --------------------------------------------------------------------------- #
def _running_header(header, doc, model):
    """Pages after the first: the campus on the left, the report on the right. No rule:
    a page that opens with a section heading already has the heading's rule."""
    p = header.paragraphs[0]
    p.text = ""
    p.style = doc.styles["Normal"]
    p.paragraph_format.space_after = Pt(6)
    _right_tab(p)
    _label(p, model["campus"]["name"], color=T.NAVY)
    p.add_run("\t")
    _label(p, f"{model['year_label']} {REPORT_TITLE}", bold=False)


def _running_footer(footer, doc, model):
    """Every page: the program on the left, 'Page n of m' on the right, under a hairline."""
    p = footer.paragraphs[0]
    p.text = ""
    p.style = doc.styles["Normal"]
    p.paragraph_format.space_after = Pt(0)
    _right_tab(p)
    _borders(p, top=(4, T.HAIRLINE, 5))
    _label(p, f"{T.SYSTEM_NAME}  ·  {T.PROGRAM_NAME}", bold=False)
    p.add_run("\t")
    start = len(p.runs)
    p.add_run("Page ")
    _field(p, "PAGE", "1")
    p.add_run(" of ")
    _field(p, "NUMPAGES", "1")
    for r in p.runs[start:]:
        _set_font(r, T.BODY_FONT, SIZE_LABEL, color=T.SLATE)


def _header_footer(doc, model):
    section = doc.sections[0]
    section.different_first_page_header_footer = True   # the title block heads page one
    section.header.is_linked_to_previous = False
    section.footer.is_linked_to_previous = False
    _running_header(section.header, doc, model)
    _running_footer(section.footer, doc, model)
    _running_footer(section.first_page_footer, doc, model)


def _meta_row(doc, label, values: list, second=None):
    """One header field: the label in small capitals, the value beside it on a hanging
    indent. Each value is (text, detail); several values stack in the value column.
    A field with no value keeps its line, for filling in by hand. ``second`` is a
    (label, text) pair for a short field that shares the line."""
    p = doc.add_paragraph()
    fmt = p.paragraph_format
    fmt.left_indent = META_LABEL
    fmt.first_line_indent = -META_LABEL
    fmt.tab_stops.add_tab_stop(META_LABEL)
    fmt.space_before = Pt(0)
    fmt.space_after = Pt(0)
    fmt.line_spacing = 1.15
    rule = (4, T.HAIRLINE, 4)
    _borders(p, top=rule, bottom=rule, between=rule)
    _label(p, label)
    p.add_run("\t")
    for i, (text, detail) in enumerate(values):
        if i:
            p.runs[-1].add_break()
        r = p.add_run(text)
        _set_font(r, T.BODY_FONT, T.SIZE_BODY, bold=bool(detail), color=T.INK)
        if detail:
            r = p.add_run(f", {detail}")
            _set_font(r, T.BODY_FONT, T.SIZE_BODY, color=T.SLATE)
    if second:
        fmt.tab_stops.add_tab_stop(META_SECOND)
        fmt.tab_stops.add_tab_stop(META_SECOND + META_SECOND_LABEL)
        p.add_run("	")
        _label(p, second[0])
        p.add_run("	")
        r = p.add_run(second[1])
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


def _hang(paragraph):
    """A list item's indents. An item never splits across two pages."""
    fmt = paragraph.paragraph_format
    fmt.keep_together = True
    fmt.left_indent = LIST_INDENT
    fmt.first_line_indent = -HANGING


def _write(paragraph, text):
    """Add ``text`` to a paragraph. An indicator key that opens the line ('WEB-1.2:')
    is set bold in navy, so a list of priorities can be scanned by indicator."""
    lead = _LEAD_KEY.match(text)
    if not lead:
        paragraph.add_run(text)
        return
    r = paragraph.add_run(lead.group(1))
    r.font.bold = True
    r.font.color.rgb = T.NAVY
    paragraph.add_run(lead.group(2))


def _callout(paragraph, *, first=True):
    """Set a paragraph as a panel: a tinted fill with a navy bar down the left edge.
    The top, bottom and right borders are drawn in the fill colour; they exist to give
    the fill its padding. A paragraph after the first opens with a gap, so the panel's
    paragraphs read as separate blocks. Word fills the gap because the borders match."""
    fmt = paragraph.paragraph_format
    fmt.left_indent = fmt.right_indent = CALLOUT_INSET
    fmt.line_spacing = 1.25
    fmt.space_before = Pt(0) if first else CALLOUT_PARAGRAPH_GAP
    fmt.space_after = Pt(0)
    _borders(paragraph, top=(4, T.TINT, 8), left=(24, T.NAVY_HEX, 11),
             bottom=(4, T.TINT, 8), right=(4, T.TINT, 11))
    _paragraph_fill(paragraph, T.TINT)


def _prose(doc, text, *, callout=False):
    """Saved text as Word paragraphs. A line written as '1. ...' becomes an item of a
    real numbered list, a line written as '- ...' a real bullet, anything else a body
    paragraph. The typed marker is dropped because Word supplies its own. An empty
    box prints the placeholder. With ``callout`` the body paragraphs form a panel."""
    lines = [line.strip() for line in (text or "").splitlines() if line.strip()]
    if not lines:
        doc.add_paragraph(EMPTY_TEXT, style="Report Quiet")
        return
    num_id = None
    in_panel = False
    for line in lines:
        numbered = _NUMBERED.match(line)
        bullet = _BULLET.match(line)
        if numbered:
            if num_id is None:
                num_id = _restart_numbering(doc)
            p = doc.add_paragraph(style="List Number")
            _write(p, numbered.group(1))
            _number(p, num_id)
            _hang(p)
        elif bullet:
            num_id = None
            p = doc.add_paragraph(style="List Bullet")
            _write(p, bullet.group(1))
            _hang(p)
        else:
            num_id = None
            p = doc.add_paragraph()
            _write(p, line)
            if callout:
                _callout(p, first=not in_panel)
                in_panel = True


def _rule(doc):
    """The navy rule that opens a section, as a paragraph of its own. A paragraph's fill
    runs up to its border, so a rule drawn on the heading would touch the band. This
    paragraph holds no text, is one point tall, and stays with the heading below it."""
    p = doc.add_paragraph()
    fmt = p.paragraph_format
    fmt.space_before = Pt(10)
    fmt.space_after = RULE_GAP
    fmt.line_spacing = Pt(1)
    fmt.keep_with_next = True
    _set_font(p.add_run(), T.BODY_FONT, Pt(1))
    _borders(p, top=(8, T.NAVY_HEX, 0))


def _section_heading(doc, text, *, rule=True, band=True):
    """A section heading. It sits on a grey band that runs from margin to margin, under
    a navy rule with a strip of white between the two, so the sections read as separate
    blocks. The band's borders are drawn in its own colour and exist to pad the fill;
    the indents keep the padded band inside the margins. Without ``band`` the rule is
    the heading's own top border."""
    if rule and band:
        _rule(doc)
    h = doc.add_paragraph(text, style="Heading 1")
    fmt = h.paragraph_format
    if not band:
        fmt.space_before = Pt(14)
        if rule:
            _borders(h, top=(8, T.NAVY_HEX, 8))
        return h
    fmt.space_before = Pt(0) if rule else Pt(14)
    fmt.left_indent = fmt.right_indent = BAND_INSET
    fmt.space_after = Pt(6)
    _borders(h, top=(4, T.TINT_STRONG, 4), left=(4, T.TINT_STRONG, 7),
             bottom=(4, T.TINT_STRONG, 5), right=(4, T.TINT_STRONG, 7))
    _paragraph_fill(h, T.TINT_STRONG)
    return h


# --------------------------------------------------------------------------- #
# Sections                                                                     #
# --------------------------------------------------------------------------- #
def _title_block(doc, model):
    """The masthead: logo on the left, the system and program on the right, a heavy
    rule beneath. Then the report title and the campus it reports on."""
    if LOGO.is_file():
        _add_logo(doc, Inches(1.15))
        p = doc.paragraphs[-1]
    else:
        p = doc.add_paragraph()
    _right_tab(p)
    p.add_run("\t")
    _label(p, f"{T.SYSTEM_NAME}  ·  {T.PROGRAM_NAME}", color=T.STEEL)
    _borders(p, bottom=(18, T.NAVY_HEX, 9))
    p.paragraph_format.space_after = Pt(6)

    p = doc.add_paragraph(style="Title")
    p.add_run(f"{model['year_label']} {REPORT_TITLE}")
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(7)
    r = p.add_run(model["campus"]["name"])
    _set_font(r, T.HEADING_FONT, Pt(15), color=T.STEEL)


def _people(rows, *details) -> list:
    """(name, detail) per person, the detail joined from the named fields."""
    return [(p["name"], ", ".join(p[d] for d in details if p.get(d)))
            for p in rows or [] if p and p.get("name")]


def _header_fields(doc, model):
    submitted = model["date_submitted"]
    _meta_row(doc, "Campus", [(model["campus"]["name"], "")],
              second=("Reporting year", model["year_label"]))
    _meta_row(doc, "Prepared by", _people(model["prepared_by"], "title", "email"))
    _meta_row(doc, "ATI Executive Sponsor", _people(model["sponsors"], "title"))
    _meta_row(doc, "Date submitted", [(submitted, "")] if submitted else [])


def _executive_summary(doc, model):
    h = _section_heading(doc, "Executive Summary", rule=False)
    h.paragraph_format.space_before = Pt(8)
    _prose(doc, model["executive_summary"], callout=True)


def _count_cell(doc, cell, current, previous, *, total=False):
    """One count: this year's number carries the weight, the previous year's sits
    beside it in parentheses, small and grey. A zero is greyed so the eye lands on
    the levels that hold indicators."""
    p = cell.paragraphs[0]
    p.style = doc.styles["Report Table"]
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run(str(current))
    _set_font(r, T.BODY_FONT, SIZE_COUNT, bold=bool(current) or total,
              color=T.NAVY if total else T.INK if current else T.SLATE)
    r = p.add_run(f" ({previous}){PREVIOUS_MARK}")
    _set_font(r, T.BODY_FONT, SIZE_PREVIOUS, color=T.SLATE)


def _status_at_a_glance(doc, model):
    g = model["status_at_a_glance"]
    _section_heading(doc, "Status at a Glance")
    note = model.get("status_note")
    caption = doc.add_paragraph(
        f"Number of success indicators at each status level, from the {model['year_label']} "
        f"ATI Annual Report.{STATUS_NOTE_MARK if note else ''}",
        style="Report Caption",
    )
    caption.paragraph_format.space_after = Pt(6)
    caption.paragraph_format.keep_with_next = True
    levels = g["levels"]
    table = doc.add_table(rows=1, cols=len(levels) + 1)
    table.alignment = WD_TABLE_ALIGNMENT.LEFT
    _table_borders(table, outer_hex=T.NAVY_HEX)
    _align_to_margin(table)
    _cell_margins(table, top=50, bottom=50)
    _repeat_as_header(table.rows[0])

    for i, h in enumerate(["Priority area"] + levels):
        cell = table.rows[0].cells[i]
        cell.text = ""
        p = cell.paragraphs[0]
        p.style = doc.styles["Report Table"]
        if i == 0:
            _label(p, h, color=T.NAVY)
        else:
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            fill, color = T.STATUS_FILL.get(h, T.STATUS_FILL["Unset"])
            _shade(cell, fill)
            r = p.add_run(h)
            _set_font(r, T.BODY_FONT, T.SIZE_TABLE, bold=True, color=color)

    def add_row(label, current, previous, total=False):
        cells = table.add_row().cells
        p = cells[0].paragraphs[0]
        p.style = doc.styles["Report Table"]
        r = p.add_run(label)
        _set_font(r, T.BODY_FONT, T.SIZE_TABLE, bold=True, color=T.NAVY if total else T.INK)
        for i, lvl in enumerate(levels, 1):
            _count_cell(doc, cells[i], current[lvl], previous[lvl], total=total)
        if total:
            for c in cells:
                _shade(c, T.TINT)

    for area in g["areas"]:
        add_row(area["name"], area["current"], area["previous"])
    add_row("Total", g["total"]["current"], g["total"]["previous"], total=True)
    _set_col_widths(table, [Inches(1.7)] + [Inches(0.8)] * len(levels))
    for row in table.rows:               # the table and its first note stay on one page
        for cell in row.cells:
            cell.paragraphs[0].paragraph_format.keep_with_next = True

    first = doc.add_paragraph(
        f"{PREVIOUS_MARK} The number in parentheses is the previous year, {model['previous_year']}.",
        style="Report Caption",
    )
    first.paragraph_format.space_before = Pt(6)
    if note:
        first.paragraph_format.keep_with_next = True     # the notes stay with the table
        doc.add_paragraph(f"{STATUS_NOTE_MARK} {note}", style="Report Caption")
    unset = g["unset"]
    if unset["current"] or unset["previous"]:
        doc.add_paragraph(
            f"Indicators with no status set: {unset['current']} this year "
            f"({unset['previous']} in {model['previous_year']}). They are not counted above.",
            style="Report Caption",
        )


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
    """What the area is responsible for, set back from the content: italic, slate."""
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(2)
    p.paragraph_format.keep_with_next = True   # never stranded apart from the area's content
    r = p.add_run(text)
    _set_font(r, T.BODY_FONT, T.SIZE_BODY, italic=True, color=T.SLATE)


def _support_requested(doc, model):
    _section_heading(doc, "Support Requested from Leadership")
    _prose(doc, model["support_requested"])


def _addendum(doc):
    """How the report was prepared. It is a section of its own, so a screen reader finds
    it under a first-level heading, but it is set at caption size in slate so the eye
    passes over it to the acknowledgment."""
    h = _section_heading(doc, ADDENDUM_TITLE, band=False)
    h.paragraph_format.space_after = Pt(3)
    for r in h.runs:
        _set_font(r, T.BODY_FONT, Pt(9.5), bold=True, color=T.SLATE)
    doc.add_paragraph(PREPARATION_NOTE, style="Report Caption")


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
        c.paragraphs[0].paragraph_format.keep_with_next = True   # the form never splits here
    spacer.height = Inches(0.15)
    _sdt(_form_row(doc, table, "Comments (optional)", height=Inches(1.4), box=True),
         tag="ack-comments", title="Comments (optional)", value=ack.get("comments", ""),
         multiline=True)

    _set_col_widths(table, [Inches(1.6), Inches(4.9)])


# --------------------------------------------------------------------------- #
# Entry                                                                        #
# --------------------------------------------------------------------------- #
def _install_report_styles(doc):
    """The annual report's styles, set for a three-page briefing: a serif title and
    section headings, and second-level headings as small-capital labels."""
    _install_styles(doc)
    styles = doc.styles
    title = styles["Title"]
    title.font.size = Pt(23)
    title.paragraph_format.space_after = Pt(2)
    _borders(title)                      # the built-in Title style carries its own rule
    styles["Heading 1"].font.size = Pt(15)
    styles["Heading 1"].paragraph_format.space_before = Pt(14)
    styles["Heading 1"].paragraph_format.space_after = Pt(5)
    h2 = styles["Heading 2"]
    h2.font.name = T.BODY_FONT
    fonts = h2.element.rPr.find(qn("w:rFonts"))
    for attr in ("w:ascii", "w:hAnsi", "w:eastAsia", "w:cs"):
        fonts.set(qn(attr), T.BODY_FONT)
    h2.font.size = Pt(8.5)
    h2.font.bold = True
    h2.font.all_caps = True
    h2.font.color.rgb = T.STEEL
    _track(h2, 0.8)
    h2.paragraph_format.space_before = Pt(11)
    h2.paragraph_format.space_after = Pt(4)
    for name in ("List Number", "List Bullet"):
        styles[name].paragraph_format.space_after = Pt(4)


def _document_properties(doc, model):
    """The title a screen reader announces and a PDF shows in its title bar."""
    props = doc.core_properties
    props.title = f"{model['year_label']} {REPORT_TITLE}: {model['campus']['name']}"
    props.subject = f"{T.SYSTEM_NAME} {T.PROGRAM_NAME}"
    props.author = AUTHOR
    props.language = "en-US"


def render(model: dict, path: str) -> str:
    """Write the document for ``model`` to ``path`` and return the path."""
    global _sdt_ids
    _sdt_ids = count(1)   # control ids restart per document, so equal models give equal files
    doc = Document()
    _install_report_styles(doc)
    _page_setup(doc)
    doc.sections[0].top_margin = PAGE_MARGIN_TOP
    doc.sections[0].bottom_margin = PAGE_MARGIN_BOTTOM
    _header_footer(doc, model)
    _document_properties(doc, model)

    _title_block(doc, model)
    _header_fields(doc, model)
    _executive_summary(doc, model)
    _status_at_a_glance(doc, model)
    for area in model["areas"]:
        _priority_area(doc, area)
    _support_requested(doc, model)
    _addendum(doc)
    _acknowledgment(doc, model)

    _mark_updatable_fields(doc)
    doc.save(path)
    return path
