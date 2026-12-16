"""Print one ACR graph as text or as a web page, laid out like the VPAT template its document names.

    python format_acr.py <name of a file in rl_files, with or without .rl>
    python format_acr.py <name> --html      writes html_reports/<source file>.html and prints its path
    python format_acr.py all --html         writes a page for every graph in rl_files, and index.html

    from format_acr import render, render_html
    print(render("7f1672f6..."))

build() reads the graph and lays the report out as a list of blocks. to_text() and
to_html() each print that one list, so the two outputs hold the same things in the
same order. The page adds what a screen can show: a level badge on each claim, the
counts as tiles, a list of sections, and a filter on the criteria rows.

It first asks the graph which template the document names (format_template.cypher).
When the document names none, the best fitting template is used. It then prints
what that template asks for, in the template's order, and after that what the
document reports beyond it. Everything printed comes from the graph. Where the
document printed nothing, the text says so in square brackets.

What stage 02 added is printed in square brackets too, with its basis in the reader's words. The head of each category comes from its
CategoryLayout: the note the document prints there, what accounts for rows it
does not print, and whether the template's rows are folded away. A row
that claims no level is marked with the heading's note that answers for it, the
standards table that leaves its level out, or the results carried to it, before
it is called not reported. A remark is
followed by the views it names and the criteria it points to.

The header says how the reading ended. Under it, the counts are printed in three groups: what the
template asks for, the answers the document gives, and the criteria with no level in their own row
(user_queries/conformance_counts.cypher). Each count has a label and a plain definition, which the
schema holds under extensions.custom.report_counts. A report that was not read to the end
prints its header and its reading notes and no layout. The reading notes at the
foot list the decisions, what the reading left out, the row check, the calls
that ended in an error and each run of each stage.

The page's own words are held in the schema, under extensions.custom: the label and definition of each
count (report_counts), the mark on a row that gives no level (report_row_marks), the words for a basis, for a level
printed in other words and for the reason a statement gives (report_labels), and the terms the last section of the
page defines (report_glossary).
"""
import html
import re
import sys
import textwrap
from pathlib import Path

CORE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(CORE))

import queries  # noqa: E402
import terms  # noqa: E402

# The values this file compares against, checked against the schema when the file is loaded.
EVALUATION_METHODS = terms.value("EvaluationItem.found_in", "evaluation_methods")
OUTSIDE_TEMPLATE = terms.value("COVERS.standing", "outside_declared_template")
UNLISTED_STANDARD = terms.value("Deviation.kind", "unlisted_standard")
ITEM_KINDS = terms.values("EvaluationItem.kind")
IN_A_SENTENCE = terms.value("Report.edition_printed_as", "sentence")
GAP_KINDS = terms.setting("Omission.kind", "gap_kinds")
# What each status of the reading means for a reader of this text. A status not named here is printed as it is.
READ_IN_FULL = terms.value("Report.read_status", "parsed")
READ_WITH_GAPS = terms.value("Report.read_status", "parsed_with_gaps")
HOW_IT_ENDED = {
    READ_IN_FULL: "The document was read in full. A thing not printed below is a thing the document does not print.",
    READ_WITH_GAPS: "The document was read to the end with parts left unrecorded. They are listed under 'What the reading left out', "
                    "and nothing is concluded from their absence.",
    terms.value("Report.read_status", "parsing"): "The reading was cut off before the end, or has not started. A gap below is not an absence.",
    terms.value("Report.read_status", "failed"): "The reader stopped without finishing. Nothing below is complete.",
    terms.value("Report.read_status", "unreadable"): "The file gave no text, such as a scan. Nothing was read.",
    terms.value("Report.read_status", "not_an_acr"): "The reader found the file is not an accessibility conformance report.",
}
READ_TO_THE_END = (READ_IN_FULL, READ_WITH_GAPS)

WIDTH = 118
COLUMNS = [("Criteria", 40), ("Conformance Level", 24), ("Remarks and Explanations", 48)]

# What changes with the template version.
VERSIONS = {
    "2.4": {"released": "February 2020"},
    "2.4Rev": {"released": "March 2022"},
    "2.5": {"released": "November 2023"},
    "2.5Rev": {"released": "April 2025"},
}
FRONT_PAGE = [("Name of Product/Version", "name_of_product_version"), ("Report Date", "report_date_text"),
              ("Product Description", "product_description"), ("Contact Information", "contact_information"),
              ("Notes", "notes"), ("Evaluation Methods Used", "evaluation_methods")]
NOT_PRINTED = "[not in the document]"
# What the counts table calls one of the things it counts.
ONE_OF = {"rows": "row", "criteria": "criterion", "claims": "answer"}
MANY = {"claims": "answers"}   # the page calls a claim an answer, which is the word its headings use
# What the counts table counts a level in, and the fit of a claim whose printed words are the level's own.
CLAIMS = "claims"
EXACT = terms.value("CLAIMS_CONFORMANCE.fit", "exact")
PAGES = CORE / "html_reports"
# The words the page uses for a reader who has not read the schema. All of them are held in the schema.
MARKS = terms.report_row_marks()              # the mark on a row that gives no level: {state: {'label', 'definition'}}
BASIS = terms.report_labels("basis")
FIT = terms.report_labels("fit")
STATEMENT_KIND = terms.report_labels("statement_kind")
DECLARED = "declared_not_evaluated"           # the states a row takes that are no outcome of the graph
TEMPLATE_TEXT = "template_text_rows"
NO_LEVEL_ASKED = "no_level_asked"
assert {DECLARED, TEMPLATE_TEXT, NO_LEVEL_ASKED} <= set(MARKS)


class Row(list):
    """The cells of one table row. A criteria row also says what it claims, for the page's badges and filter."""
    claims = None    # the levels the row claims, when it is a row of a criteria table
    state = None     # 'claimed', or the id of one of the schema's row marks
    page = None      # the page of the document the row is printed on


def wrap(text, width):
    lines = []
    for part in (text or "").split("\n"):
        lines.extend(textwrap.wrap(part, width) or [""])
    return lines or [""]


def table(rows, columns=COLUMNS):
    return [("table", rows, columns)]


def text(said):
    """A paragraph, wrapped to the width when it is printed as text."""
    return [("text", said)]


def line(said=""):
    """One line, printed as it is."""
    return [("line", said)]


def table_text(rows, columns=COLUMNS):
    """Rows of cells as a ruled text table with wrapped cells."""
    rule = "+" + "+".join("-" * (width + 2) for _, width in columns) + "+"
    out = [rule]
    for n, cells in enumerate([[name for name, _ in columns]] + rows):
        wrapped = [wrap(cell, width) for cell, (_, width) in zip(cells, columns)]
        for i in range(max(len(w) for w in wrapped)):
            out.append("| " + " | ".join((w[i] if i < len(w) else "").ljust(width) for w, (_, width) in zip(wrapped, columns)) + " |")
        out.append(rule.replace("-", "=") if n == 0 else rule)
    return out


def heading(said, mark):
    return [("heading", said, mark)]


def field(label, value, labels_found):
    return [("field", label, value, label in (labels_found or []))]


def field_text(label, value, found):
    labels_found = [label] if found else []
    if value:
        lines = wrap(f"{label}: {value}", WIDTH)
        return [lines[0]] + ["    " + line for line in wrap(" ".join(lines[1:]), WIDTH - 4)] if len(lines) > 1 else lines
    return [f"{label}: " + ("[label printed, nothing after it]" if label in (labels_found or []) else NOT_PRINTED)]


def criteria_cell(row):
    """The Criteria cell as the document printed it where it differs from the template, with a mark when it is printed out of place."""
    text = row.get("printed_cell") or row.get("template_text") or f"{row['number']} {row.get('name') or ''}".strip()
    return text + ("\n[printed under another category's heading]" if row.get("placement") == "out_of_category" else "")


def by_number(number):
    """A criterion number as a sort key, so that 5.1.3.2 comes before 5.1.3.10."""
    return [int(part) if part.isdigit() else 0 for part in number.split(".")]


def basis(held):
    """The basis of a fact in the reader's words. A basis the schema gives no words for is printed as it is."""
    return BASIS.get(held, {}).get("label", held)


def carried_from(carry):
    """The WCAG rows whose answers pass to a criterion, as 'number: conformance' pairs in number order."""
    pairs = sorted(zip(carry["through"], carry["conformance"]), key=lambda pair: by_number(pair[0]))
    return "; ".join(f"{number}: {term}" for number, term in pairs)


def grouped(rows):
    """Rows by the criterion whose row they belong under, each group in number order."""
    out = {}
    for row in sorted(rows, key=lambda r: (r.get("family") or "", by_number(r["number"]))):
        out.setdefault(row["criterion_id"], []).append(row)
    return out


def remarks_cell(row, mentions, referred):
    """The remarks as printed, then what stage 02 found in them, then what the rows they point to report.

    Nothing is added that the document does not point to. A remark that names no row stands alone.
    """
    found = mentions.get(row["criterion_id"], {})
    marks = [f"[names the sampled view {view['name']} ({basis(view['basis'])})]" for view in found.get("views", [])]
    for target in referred.get(row["criterion_id"], []):
        said = f"{target['conformance'] or '[blank]'}. {target['remarks'] or '[no remark]'}" if target["reported"] else "[no row]"
        marks.append(f"[points to {target['number']} {target['name']}: {said}]")
    return "\n".join([row["remarks"] or ""] + marks).strip()


def conformance_cell(row):
    """The conformance cell as printed. A cell that keeps the template's own text for a row that takes no answer is marked."""
    if row.get("template_row"):
        return f"{row['template_row_text']}\n[the template's own text for a {row['template_row']} row, which takes no level]"
    return row["conformance"] or "[blank]"


def reported_row(row, mentions, referred):
    """The three cells of a row the document prints, with what the row claims."""
    cells = Row([criteria_cell(row), conformance_cell(row), remarks_cell(row, mentions, referred)])
    cells.claims, cells.page = row["claims"], row.get("page")
    # A printed row with no level is not reported only when the graph says the report leaves its criterion unclaimed.
    # Any other such row is one the template asks no answer for: a row outside the template, or a row that takes none.
    cells.state = (TEMPLATE_TEXT if row.get("template_row") else "claimed" if row["claims"] else DECLARED if row["not_evaluated"]
                   else NOT_REPORTED if row.get("outcome") else NO_LEVEL_ASKED)
    return cells


STANDARDS_TABLE = terms.value("SectionStatement.source", "standards_table")
REPORT_TEXT = terms.value("SectionStatement.source", "report_text")
SOURCE_ORDER = [terms.value("SectionStatement.source", "heading_note"), STANDARDS_TABLE, REPORT_TEXT]
TABLE = terms.value("CategoryLayout.printed_as", "table")
HEADING_ONLY = terms.value("CategoryLayout.printed_as", "heading_only")


def reason(statement):
    """The reason a statement gives, in the reader's words, and whether it says the vendor removed the table."""
    return STATEMENT_KIND[statement["kind"]]["label"] + (", table removed" if statement.get("table_removed") else "")


def layout_blocks(layout):
    """What stands at the head of a category, read from its CategoryLayout: (blocks, fold label).

    The blocks are the notes the document prints under the category's headings, in its own words, and then what
    accounts for the rows it does not print. The fold label is set when the document prints no row of the category and
    a statement accounts for that. The template's rows are then folded away under the label. A category with no row
    and no statement is a gap, and its rows stay open.
    """
    if not layout:
        return [], None
    out = []
    for section in sorted(layout["sections"], key=lambda s: s["position"]):
        if (section["notes"] or "").strip():
            out += text(f"Note under '{section['heading_text']}'" + (f" (page {section['page']})" if section["page"] else "") + f": {section['notes']}")
    if layout["printed_as"] == TABLE:
        return out, None
    said = sorted(layout["statements"], key=lambda t: SOURCE_ORDER.index(t["source"]))   # a heading's note comes first
    rows = f"{layout['rows_asked']} row{'s' if layout['rows_asked'] != 1 else ''}"
    if not said:
        printed = "its heading and no rows" if layout["printed_as"] == HEADING_ONLY else "nothing"
        missing = layout["rows_asked"] - layout["rows_printed"]
        if layout.get("not_reported") is not None and layout["not_reported"] < missing:
            return out + text(f"[gap: the document prints {printed} for this category. What it says accounts for {missing - layout['not_reported']} of the {rows} "
                              f"the template asks for, and nothing it says accounts for the other {layout['not_reported']}]"), None
        return out + text(f"[gap: the document prints {printed} for this category, and nothing it says accounts for the {rows} the template asks for]"), None
    if said[0]["source"] == STANDARDS_TABLE:
        out += text(f"[The document's list of standards leaves this category out of the report. It prints {said[0]['quote']} ({basis(said[0]['basis'])}). The document prints no rows for this category.]")
    elif said[0]["source"] == REPORT_TEXT:
        out += text(f"[The report says \"{said[0]['quote']}\". The program read the sentence as {reason(said[0])} for {said[0]['covers']} criteria ({basis(said[0]['basis'])}). The document prints no rows here.]")
    else:
        out += text(f"[The program read the note as {reason(said[0])} for {said[0]['covers']} criteria ({basis(said[0]['basis'])}). The document prints no rows here.]")
    withheld = sum(t.get("withheld") or 0 for t in said)
    if withheld:
        out += text(f"[Another note in the document says its WCAG answers also apply to this category. The statement above says otherwise, so the program "
                    f"passes no WCAG answer here. {withheld} answer{'s' if withheld != 1 else ''} would have passed.]")
    return out, f"The template's {rows} for this category, which the document does not print"


BY_NOTE = terms.value("LEAVES_UNCLAIMED.outcome", "answered_by_heading_note")
BY_TABLE = terms.value("LEAVES_UNCLAIMED.outcome", "left_out_by_standards_table")
BY_TEXT = terms.value("LEAVES_UNCLAIMED.outcome", "answered_in_report_text")
BY_CARRY = terms.value("LEAVES_UNCLAIMED.outcome", "claimed_through_another_row")
BY_NOTHING = terms.value("LEAVES_UNCLAIMED.outcome", "not_reported")
# The state a row takes on the page is the outcome itself. The schema holds a row mark for each one.
assert {BY_NOTE, BY_TABLE, BY_TEXT, BY_CARRY, BY_NOTHING} <= set(MARKS)


def outside_row(row, covered, carried):
    """How the document speaks to an unclaimed criterion outside its row, as (note, state). (None, None) for a claimed one.

    The outcome is read from the graph, where stage 02 set it. Nothing here decides which source comes first. The
    statement or the carried results are looked up only for the words of the note.
    """
    outcome = row.get("outcome")
    if not outcome:
        return None, None
    note, carry = covered.get(row["criterion_id"]), carried.get(row["criterion_id"])
    if outcome == BY_NOTHING:
        return None, outcome
    if outcome == BY_CARRY:
        return f"Takes the answer of {carried_from(carry)} ({basis(carry['basis'])})", outcome
    if outcome == BY_TABLE:
        return f"The document's list of standards leaves out {note['category']}. It prints {note['quote']} ({basis(note['basis'])})", outcome
    if outcome == BY_TEXT:
        return f"The report says \"{note['quote']}\", read as {reason(note)} ({basis(note['basis'])})", outcome
    names = note.get("names") or []
    about = f" about {', '.join(names[:3])}" + (f" and {len(names) - 3} more" if len(names) > 3 else "") if names else ""
    return f"The note under '{note['heading_text']}' says \"{note['quote']}\", read as {reason(note)}{about} ({basis(note['basis'])})", outcome


def no_row(row, covered, carried):
    """What stands in for a row the document does not print: a heading's note, the list of standards, a WCAG row's answer, or nothing."""
    note, state = outside_row(row, covered, carried)
    return f"[no row. {note}]" if note else "[no row printed]"


def item_text(item):
    """One evaluation item as a line: the text as printed, then what was recorded about it, in square brackets."""
    said = item["printed_text"] + (f" ({item['applied_text']})" if item["applied_text"] else "")
    marks = []
    if item.get("version_text"):
        marks.append(f"version {item['version_text']}")
    if item.get("method_type"):
        marks.append(item["method_type"])
    if item.get("methodology_name"):
        marks.append(f"methodology: {item['methodology_name']}")
    if item.get("methodology_stages"):
        marks.append("governs " + ", ".join(item["methodology_stages"]))
    if item.get("methodology_source_text"):
        marks.append(f"set out at {item['methodology_source_text']} ({item['methodology_source_kind']})")
    if item["found_in"] != EVALUATION_METHODS:
        marks.append(f"in {item['found_in']}")
    return said + (f" [{'; '.join(marks)}]" if marks else "")


def reading_notes(read, front, deviations):
    """How the reading went: the decisions, what was left out, the row check, the failed calls and the runs."""
    out = heading("Reading notes", "=")
    for d in read("decisions"):
        out += text(f"Decision ({d['stage']}, {d['about']}): {d['decided']}. {d['reason']}")

    omissions = read("omissions")
    out += heading("What the reading left out", "-")
    if not omissions:
        out += line("Nothing was declared as left out.")
    for o in omissions:
        gap = "leaves a gap" if o["kind"] in GAP_KINDS else "no function takes it, no gap"
        out += text(f"{o['position']}. [{o['kind']}, by the {o['made_by']}, {gap}]" + (f" page {o['page']}." if o["page"] else "")
                    + f" {o['what']}" + (f" Why: {o['why']}" if o["why"] else ""))

    out += heading("The row check", "-")
    if not front["rows_checked"]:
        out += line("The reading was made before the row check existed, or stage 01 has not run.")
    else:
        out += text(f"The text holds {front['rows_in_text']} criterion numbers that start a line with a title after them. "
                    f"finish_reading was refused {front['finish_refusals']} time{'s' if front['finish_refusals'] != 1 else ''} over rows not recorded."
                    + (f" The reader said these are not rows: {', '.join(front['rows_dismissed'])}." if front["rows_dismissed"] else ""))

    errors = read("tool_errors")
    out += heading("Calls that ended in an error", "-")
    if not errors:
        out += line("None recorded.")
    for e in errors:
        out += text(f"{e['stage']} run {e['run']}, turn {e['turn']}: {e['function']}. {e['error']} "
                    f"[{'made good by a later call' if e['made_good'] else 'not made good'}]")

    out += heading("Runs", "-")
    for r in read("runs"):
        more = [f"{r['calls']} calls" if r["calls"] is not None else "not finished"]
        if r["stop_reason"]:
            more.append(f"stopped on {r['stop_reason']}")
        if r["tool_errors"]:
            more.append(f"{r['tool_errors']} errors, {r['tool_errors_not_made_good']} not made good")
        if r["output_tokens"]:
            more.append(f"{r['output_tokens']} output tokens")
        out += line(f"{r['stage']} run {r['run']}: " + ", ".join(more) + (f" ({r['model']})" if r["model"] else ""))

    # A deviation kept once for each distinct wording carries the number of rows it stands for.
    counts = {}
    for d in deviations:
        counts[d["kind"]] = counts.get(d["kind"], 0) + (d["rows"] or 1)
    out += line() + line("Deviations, by rows affected: " + (", ".join(f"{kind} {n}" for kind, n in sorted(counts.items())) or "none"))
    return out


def build(name):
    """The report as a list of blocks, read from the graph."""
    graph = name[:-3] if name.endswith(".rl") else name
    read = lambda query, **params: queries.read(graph, query, **params)  # noqa: E731

    # 1. Which template is this? The one the document names, or the best fit when it names none. The layout follows from it.
    template = read("format_template")[0]
    version = VERSIONS.get(template["version"], {})
    front = read("format_front_page")[0]
    deviations = read("deviations")
    # What stage 02 added, by criterion. All three are empty on a report stage 02 has not run on.
    covered = {row["criterion_id"]: row for row in read("format_covered")}
    # How the document prints each category, written by stage 01. Empty on a graph read before the node existed.
    layouts = {row["category_id"]: row for row in read("format_layouts")}
    carried = {row["criterion_id"]: row for row in read("format_carried")}
    headed = set()   # the categories whose heading the page prints
    mentions = {row["criterion_id"]: row for row in read("format_mentions")}
    referred = grouped(read("format_referred"))

    banner = []
    if template["declared_template"]:
        banner += line(f"Template the document names: {template['edition_name']}, VPAT version {template['version']}"
                       + (f" ({version['released']})" if version else ""))
    else:
        banner += line(f"The document names no template of the catalog. It prints: edition '{template['printed_edition'] or NOT_PRINTED}', "
                       f"version '{template['printed_version'] or NOT_PRINTED}'")
        banner += line(f"Laid out on the best fitting template: {template['template']}" if template["template"]
                       else "No template fits, so the claims are listed by category.")
    banner += line(f"Source: {template['source_file']}    Status: {template['status']}")
    banner += text(HOW_IT_ENDED.get(template["status"], f"Status '{template['status']}'."))
    size = [f"{front['page_count']} pages" if front["page_count"] else None,
            f"{front['text_characters']} characters of text" if front["text_characters"] is not None else None,
            f"text hash {front['text_sha256'][:12]}" if front["text_sha256"] else None]
    if any(size):
        banner += line("File: " + ", ".join(part for part in size if part))
    out = [("banner", banner, {"source": template["source_file"], "status": template["status"], "title": front["title"]})]
    if template["status"] not in READ_TO_THE_END and not read("extract")[0]["criteria_with_result"] and not front["title"]:
        # Nothing was read from the file. There is no report to lay out, only how the reading ended.
        return out + reading_notes(read, front, deviations)

    # 1b. The answers in numbers, before any of them is printed.
    out += heading("The answers in numbers", "-")
    out += [("counts", defined_counts(read("conformance_counts")))]

    # 2. The front page, in the template's order.
    out += heading(front["title"] or f"[Company] Accessibility Conformance Report  {NOT_PRINTED}", "=")
    out += line(front["edition_text"] or f"[edition line]  {NOT_PRINTED}")
    if front["edition_printed_as"] == IN_A_SENTENCE:
        # The document prints no edition line. It names the edition inside a sentence, which is where this was read from.
        out += text("[no edition line. The edition is named in a sentence" + (f" on page {front['edition_page']}" if front["edition_page"] else "")
                    + (f": \"{front['edition_sentence']}\"]" if front["edition_sentence"] else "]"))
    out += line(f"(Based on VPAT® Version {front['template_version_text']})" if front["template_version_text"]
                else f"(Based on VPAT® Version ...)  {NOT_PRINTED}")
    out += line()
    for label, key in FRONT_PAGE:
        out += field(label, front[key], front["labels_found"])
        if key == "name_of_product_version":
            out += line(f"    [product version: {front['product_version'] or 'none recorded'}]")
    out += text(f"[who evaluated the product: {front['authorship'] or 'not worked out'}"
                + (f", {front['evaluator_name']}" if front["evaluator_name"] else "") + "]")

    # 2b. How the product was evaluated: what it was tested in, then what else is stated, kind by kind, then the sample.
    configurations = read("test_configurations")
    if configurations:
        out += heading("What the product was tested in", "-")
        sorts = {"user_agent": "user_agent_kind", "assistive_technology": "assistive_technology_category"}
        def part(c, label, key):
            if not c[key]:
                return f"{label}: {NOT_PRINTED}"
            marks = [m for m in (c[key + "_name"], c.get(sorts.get(key, ""))) if m]
            return f"{label}: {c[key]}" + (f" [{', '.join(marks)}]" if marks else "")
        out += table([[c["printed_text"] + f"\n[{c['relation']}]" + (f"\n[under: {c['group_text']}]" if c["group_text"] else "")
                       + ("" if c["found_in"] == EVALUATION_METHODS else f"\n[in {c['found_in']}" + (f", page {c['page']}]" if c["page"] else "]")),
                       "\n".join(part(c, label, key) for label, key in (("Environment", "environment"), ("User agent", "user_agent"),
                                                                        ("Assistive technology", "assistive_technology")))]
                      for c in configurations], [("As printed, and how the document relates it", 50), ("Parts", 63)])
    items = read("evaluation_items")
    out += heading("What the document states about its evaluation", "-")
    for row in read("evaluation_coverage"):
        if row["kind"] == "configuration":
            continue
        if row["kind"] not in ITEM_KINDS:
            # A count of something that is not an evaluation item: the sample statement, the views, the processes.
            out += line(f"{row['kind']}: {row['stated'] or '[not stated]'}")
            continue
        stated = [item_text(i) for i in items if i["kind"] == row["kind"]]
        if len(stated) > 1:
            # Each item is its own node, so each takes its own line.
            out += line(f"{row['kind']}: {len(stated)} stated") + [("line", f"  - {said}") for said in stated]
        else:
            out += line(f"{row['kind']}: " + (stated[0] if stated else "[not stated]"))
    sample = read("sample")
    if sample:
        out += heading("The sample", "-")
        if sample[0]["sample_statement"]:
            out += text(sample[0]["sample_statement"])
        out += table([[v["printed_text"] + (f"\n[under: {v['group_text']}]" if v["group_text"] else ""),
                       v["kind"] or "[not said]", (v["locator_text"] or "") + (f"\n[{v['digital_product']}]" if v["digital_product"] else "")]
                      for v in sample], [("View, as printed", 55), ("Kind", 14), ("Where it is", 40)])

    # 3. The standards the document lists, then rows that name no standard of the catalog.
    out += heading("Applicable Standards/Guidelines", "-")
    rows = [[s["standard"] + ("" if s["standing"] != OUTSIDE_TEMPLATE else "\n[not in the template the document names]"),
             s["included_text"] or "[blank]"] for s in read("format_standards")]
    rows += [[d["printed"], "[names no standard of the catalog]"] for d in deviations if d["kind"] == UNLISTED_STANDARD]
    out += table(rows, [("Standard/Guideline", 70), ("Included In Report", 43)]) if rows else line(NOT_PRINTED)

    # 4. The headings the document prints over its criteria rows.
    sections = read("format_sections")
    if sections:
        out += heading("Headings the document prints", "-")
        for s in sections:
            names = ", ".join(s["categories"]) or "no category of the catalog"
            out += line(f"{s['heading_text']}" + (f" (page {s['page']})" if s["page"] else "") + f"  ->  {names}")
            if s["notes"] or s["notes_label_found"]:
                out += line(f"    Notes: {s['notes'] or ''}")

    # 5. What the template asks for, in its order. A response row with no claim is unreported.
    in_template = set()   # the criteria the template prints a row for
    if template["template"]:
        category, section, folded = None, None, False
        cells = []
        for row in read("format_rows", template=template["template"]) + [None]:
            if row is None or row["category_id"] != category:
                if cells:
                    out += table(cells)
                    cells = []
                if folded:
                    out += [("unfold",)]
                    folded = False
                if row is None:
                    break
                category = row["category_id"]
                headed.add(category)
                if row["report_section"] != section:
                    section = row["report_section"]
                    out += heading(section, "=")
                out += heading(row["heading"], "-")
                # The layout decides what stands here. Nothing below counts rows to work it out.
                blocks, label = layout_blocks(layouts.get(category))
                out += blocks
                if label:
                    out += [("fold", label)]
                    folded = True
            in_template.add(row["criterion_id"])
            if row["group_name"]:
                # The row is a provision that only groups others, so a group category starts here.
                if cells:
                    out += table(cells)
                    cells = []
                out += [("group", row["group_name"], row["group_depth"])]
            if row["reported"]:
                cells.append(reported_row(row, mentions, referred))
                note, state = outside_row(row, covered, carried)
                if cells[-1].state == NOT_REPORTED and state:
                    # The row is printed and claims no level. The graph says what else speaks to its criterion.
                    cells[-1][1] = f"{cells[-1][1]} [{note}]".strip() if note else cells[-1][1]
                    cells[-1].state = state
            elif row["row_kind"] != "response":
                cells.append(Row([criteria_cell(row), row["instruction"] or "", ""]))
                cells[-1].state = TEMPLATE_TEXT
            else:
                cells.append(Row([criteria_cell(row), no_row(row, covered, carried), ""]))
                cells[-1].state = outside_row(row, covered, carried)[1] or NOT_REPORTED

    # 6. What the document reports beyond that template, against the real criteria.
    outside = read("format_outside", template=template["template"])
    if outside:
        out += heading("Reported outside the template" if template["template"] else "Claims, by category", "=")
        category, cells = None, []
        for row in outside + [None]:
            if row is None or (row["standard"], row["category"]) != category:
                if cells:
                    out += table(cells)
                    cells = []
                if row is None:
                    break
                category = (row["standard"], row["category"])
                out += heading(f"{row['standard']}: {row['category']}", "-")
            cells.append(reported_row(row, mentions, referred))

    # 6b. Results carried to criteria the template prints no row for, such as the EN 301 549 Clause 9 criteria.
    beyond = [carry for carry in carried.values() if carry["criterion_id"] not in in_template]
    if beyond:
        out += heading("Criteria outside the template's rows, answered through a WCAG row", "=")
        category, cells = None, []
        for carry in beyond + [None]:
            if carry is None or (carry["standard"], carry["category"]) != category:
                if cells:
                    out += table(cells, [("Criterion", 40), ("Answer taken from", 75)])
                    cells = []
                if carry is None:
                    break
                category = (carry["standard"], carry["category"])
                out += heading(f"{carry['standard']}: {carry['category']}", "-")
            name = carry["name"] if carry["name"] != carry["number"] else ""   # a criterion added from an 'Also applies to' line can have no name of its own
            cells.append([f"{carry['number']} {name or ''}".strip(), f"{carried_from(carry)} ({basis(carry['basis'])})"])

    # 6c. Claims withheld in a category the page prints no heading for. A category with a heading has the line under it.
    unseen = [row for row in read("format_conflicts") if row["category_id"] not in headed]
    if unseen:
        out += heading("WCAG answers the program did not pass on, in categories outside the template's rows", "=")
        for row in unseen:
            out += text(f"[{row['standard']}: {row['category']}. A note in the document says its WCAG answers also apply to this category. The document also says \"{row['quote']}\", "
                        f"so the program passes no WCAG answer here. {row['withheld']} answer{'s' if row['withheld'] != 1 else ''} would have passed.]")

    # 7. Rows that are no criterion of any standard.
    unmatched = sorted(read("format_unmatched"), key=lambda r: int(r["id"].split("|")[-2]))
    if unmatched:
        out += heading("Rows with no criterion of their own", "=")
        rows = []
        for r in unmatched:
            rows.append(Row([(r["criteria"] or "") + f"\n[{r['kind']}]" + (f"\n[under: {r['printed_under']}]" if r["printed_under"] else ""),
                             r["conformance"] or "[blank]", r["remarks"] or ""]))
            rows[-1].claims, rows[-1].state = r["claims"], "claimed" if r["claims"] else NOT_REPORTED
        out += table(rows)

    if front["legal_disclaimer"]:
        out += heading("Legal Disclaimer", "-") + text(front["legal_disclaimer"])

    # 8. How the reading went: the choices made, what was left out, and where the document departs from the template.
    # 9. The terms the page uses, each defined once.
    return out + reading_notes(read, front, deviations) + heading(GLOSSARY, "=") + [("glossary", glossary())]


GLOSSARY = "Terms used on this page"


def glossary():
    """The page's terms by group: [(group label, [(term, definition)])]. The schema holds every one of them.

    The row marks and the two kinds of words the notes use, for a basis and for a level printed in other words, are
    groups of their own. Their definitions are the ones the schema gives the marks and the labels.
    """
    out = [(group["label"], [(entry["term"], entry["definition"]) for entry in group["entries"]]) for group in terms.report_glossary()]
    out.append(("Marks on a row that gives no level", [(mark["label"], mark["definition"]) for mark in MARKS.values()]))
    out.append(("Words in a note that say where a reading comes from", [(f"({held['label']})", held["definition"]) for held in BASIS.values()]))
    out.append(("Words beside a badge for a level printed in other words", [(held["label"], held["definition"]) for held in FIT.values()]))
    return out


LEVEL_GROUP = "answers"   # the group of the schema's report counts that the five levels are printed in


def defined_counts(counts):
    """The counts, each with the label, the definition and the group the schema gives its id, in the page's order.

    The schema's report_counts hold a label and a plain definition for every count but the five levels. A level
    keeps the template's name and the template's own definition, and comes first in the group of answers.
    """
    known = {entry["id"]: entry for entry in terms.report_counts()}
    out = []
    for row in counts:
        entry = known.get(row["id"])
        if entry:
            out.append(dict(row, answer=entry["label"], definition=entry["definition"], group=entry["group"], level=False))
        else:
            out.append(dict(row, definition=f"The template's definition: {row['definition']}" if row["definition"] else "", group=LEVEL_GROUP, level=True))
    order = list(terms.report_count_groups())
    return sorted(out, key=lambda row: (order.index(row["group"]), not row["level"]))   # the sort keeps the query's order inside a group


def how_many(row):
    """A count as words. A null number is a count with no template to measure against."""
    if row["number"] is None:
        return "not known: no template to measure against"
    return f"{row['number']} {ONE_OF.get(row['counted'], row['counted']) if row['number'] == 1 else MANY.get(row['counted'], row['counted'])}"


def counts_groups(counts):
    """The counts by group: [(group label, group definition, rows)], in the schema's order."""
    groups = terms.report_count_groups()
    return [(held["label"], held["definition"], [row for row in counts if row["group"] == name]) for name, held in groups.items()]


def to_text(blocks):
    """The blocks as plain text."""
    out, folded = [], False
    for block in blocks:
        kind = block[0]
        if kind == "fold":
            out += ["", f"[{block[1]}, are not listed here]"]
        if kind in ("fold", "unfold"):
            folded = kind == "fold"
        elif folded:
            continue
        elif kind == "banner":
            out += ["=" * WIDTH] + to_text(block[1]).split("\n") + ["=" * WIDTH]
        elif kind == "heading":
            out += ["", block[1], block[2] * min(len(block[1]), WIDTH)]
        elif kind == "table":
            out += table_text(block[1], block[2])
        elif kind == "counts":
            for label, definition, rows in counts_groups(block[1]):
                out += ["", label, *wrap(definition, WIDTH)]
                out += table_text([[row["answer"], how_many(row), row["definition"]] for row in rows], [("Count", 40), ("How many", 14), ("What it means", 62)])
        elif kind == "glossary":
            for label, entries in block[1]:
                out += ["", label]
                for term, definition in entries:
                    out += wrap(f"{term}. {definition}", WIDTH)
        elif kind == "text":
            out += wrap(block[1], WIDTH)
        elif kind == "line":
            out.append(block[1])
        elif kind == "field":
            out += field_text(*block[1:])
        elif kind == "group":
            out += ["", "  " * block[2] + f">> {block[1]}"]
    return "\n".join(out)


def render(name):
    return to_text(build(name))


# ---------------------------------------------------------------------------------------------------------------------
# The page. Text the document prints is set plainly. What the program adds, which the text output puts in square
# brackets, is set apart as a note. A level is shown as a badge that carries its name, so colour is never the only sign.

NOTE = re.compile(r"\[([^\[\]]+)\]")
# What a row that claims no level is called. A blank row, template text where an answer is due and a row the document
# does not print are all not reported. The note in the cell says which.
NOT_REPORTED = "not_reported"
STATES = {state: mark["label"] for state, mark in MARKS.items()}

CSS = """
:root { --ink:#1A202C; --ink2:#2D3748; --line:#CBD5E0; --page:#eceef2; --card:#fff; --brand:#354A7A; --brand-dark:#2A3A62; --wash:#F4F6FB;
  --note-bg:#F3F0FA; --note-ink:#3F2F73; --note-line:#635098; }
* { box-sizing:border-box; }
body { margin:0; font:15px/1.5 Roboto, "Segoe UI", Arial, sans-serif; color:var(--ink); background:var(--page); }
a { color:var(--brand); }
a:focus-visible, button:focus-visible, input:focus-visible + span { outline:3px solid #1A202C; outline-offset:2px; }
.skip { position:absolute; left:-999px; } .skip:focus { left:8px; top:8px; background:#fff; padding:8px; z-index:9; }
header.top { background:var(--brand-dark); color:#fff; padding:20px 28px; }
header.top h1 { margin:0 0 6px; font-size:22px; font-weight:600; overflow-wrap:anywhere; }
header.top p { margin:2px 0; color:#fff; }
.status { display:inline-block; padding:2px 10px; border-radius:999px; background:#fff; color:var(--brand-dark); font-weight:700; font-size:13px; border:2px solid #fff; }
.status.gaps, .status.stopped { background:#FEF3C7; color:#5C3A00; }
.shell { display:grid; grid-template-columns:260px minmax(0,1fr); gap:24px; padding:24px 28px; align-items:start; }
nav.toc { position:sticky; top:12px; max-height:calc(100vh - 24px); overflow:auto; background:var(--card); border:1px solid var(--line); border-radius:8px; padding:12px 14px; font-size:13px; }
nav.toc h2 { font-size:13px; margin:0 0 6px; color:var(--brand); text-transform:uppercase; letter-spacing:.04em; }
nav.toc ol { list-style:none; margin:0; padding:0; } nav.toc li { margin:3px 0; } nav.toc li.sub { padding-left:14px; }
nav.toc a { text-decoration:none; color:var(--ink2); } nav.toc a:hover { text-decoration:underline; }
main > section, .legend, .filter { background:var(--card); border:1px solid var(--line); border-radius:8px; box-shadow:0 1px 2px rgba(0,0,0,.06); padding:16px 20px; margin:0 0 16px; }
h2 { font-size:19px; color:var(--brand); margin:0 0 10px; } h3 { font-size:16px; color:var(--brand); margin:18px 0 8px; }
h4.group { font-size:14px; margin:14px 0 6px; color:var(--ink2); border-left:4px solid var(--brand); padding-left:8px; }
p { margin:6px 0; overflow-wrap:anywhere; } p.indent { margin-left:24px; }
ul.items { margin:4px 0 8px 4px; padding-left:18px; }
.note { background:var(--note-bg); color:var(--note-ink); border-left:3px solid var(--note-line); padding:0 6px; border-radius:2px; font-size:13px; }
span.note { display:inline; } div.note { margin:4px 0; padding:3px 8px; }
.missing { background:#FDE8E8; color:#7F1D1D; border-left-color:#7F1D1D; font-weight:600; }
.legend { display:flex; gap:18px; flex-wrap:wrap; align-items:center; font-size:13px; }
.legend strong { color:var(--brand); }
dl.fields { display:grid; grid-template-columns:220px minmax(0,1fr); gap:6px 16px; margin:8px 0; }
dl.fields dt { font-weight:600; color:var(--ink2); } dl.fields dd { margin:0; white-space:pre-wrap; overflow-wrap:anywhere; }
.tiles { display:grid; grid-template-columns:repeat(auto-fit, minmax(150px,1fr)); gap:10px; margin:6px 0 12px; }
.tile { border:2px solid; border-radius:8px; padding:10px 12px; }
.tile .n { font-size:28px; font-weight:700; line-height:1.1; display:block; } .tile .l { font-size:13px; font-weight:600; }
table { border-collapse:collapse; width:100%; margin:6px 0 12px; table-layout:fixed; }
caption { text-align:left; font-size:13px; color:var(--ink2); padding-bottom:4px; }
th, td { border:1px solid var(--line); padding:6px 9px; vertical-align:top; text-align:left; overflow-wrap:anywhere; }
thead th { background:var(--wash); color:var(--brand-dark); font-size:13px; }
td .printed { white-space:pre-wrap; }
table.criteria th:nth-child(1) { width:30%; } table.criteria th:nth-child(2) { width:22%; }
table.counts { table-layout:auto; } table.counts th[scope=row] { font-weight:600; width:26%; } table.counts td:nth-child(2) { white-space:nowrap; width:12%; }
table.counts tr.gap th, table.counts tr.gap td { background:#FFF5F5; }
p.means { max-width:80ch; margin:2px 0 8px; }
tr.not_reported td { background:#FFF5F5; } tr.answered_by_heading_note td, tr.answered_in_report_text td, tr.claimed_through_another_row td { background:#FFFBEB; }
tr.left_out_by_standards_table td { background:#F1F5F9; } tr.no_level_asked td, tr.template_text_rows td { background:#F7F8FA; }
dl.terms { margin:6px 0 14px; } dl.terms dt { font-weight:700; color:var(--ink2); margin-top:8px; } dl.terms dd { margin:2px 0 0; max-width:85ch; }
.legend a { font-weight:600; }
.badge { display:inline-block; padding:1px 9px; border-radius:999px; border:1.5px solid; font-size:12.5px; font-weight:700; margin:0 4px 4px 0; }
.badge .comp { font-weight:500; }
.lv-supports { background:#E6F4EA; color:#14532D; border-color:#14532D; }
.lv-partially-supports { background:#FEF3C7; color:#5C3A00; border-color:#5C3A00; }
.lv-does-not-support { background:#FDE8E8; color:#7F1D1D; border-color:#7F1D1D; }
.lv-not-applicable { background:#E2E8F0; color:#1A202C; border-color:#2D3748; }
.lv-not-evaluated { background:#EDE9FE; color:#3F2F73; border-color:#3F2F73; }
.lv-not-reported { background:#FFF5F5; color:#7F1D1D; border-color:#7F1D1D; border-style:dashed; }
.tile .s { display:block; font-size:12px; font-weight:400; }
.st { background:#fff; color:#1A202C; border-color:#1A202C; border-style:dashed; }
.filter fieldset { border:0; margin:0; padding:0; display:flex; flex-wrap:wrap; gap:6px 14px; align-items:center; }
.filter legend { font-weight:700; color:var(--brand); padding:0; margin-right:10px; float:left; }
.filter label { font-size:13px; cursor:pointer; } .filter output { font-size:13px; font-weight:600; margin-left:auto; }
tr[hidden] { display:none; }
form.filter { position:sticky; top:0; z-index:2; }
details.fold { margin:10px 0 4px; } details.fold > summary { font-size:14px; font-weight:600; padding:6px 0; }
details summary { cursor:pointer; font-size:13px; color:var(--brand); } .page { font-size:12.5px; color:var(--ink2); margin-top:3px; }
@media (max-width:900px) { .shell { grid-template-columns:1fr; padding:12px; } nav.toc { position:static; max-height:none; } dl.fields { grid-template-columns:1fr; } }
@media print { nav.toc, .filter, .skip { display:none; } .shell { display:block; padding:0; } body { background:#fff; } }
"""

SCRIPT = """
const boxes = [...document.querySelectorAll('.filter input')], shown = document.getElementById('shown');
const rows = [...document.querySelectorAll('table.criteria tbody tr')];
function apply() {
  const want = boxes.filter(b => b.checked).map(b => b.value);
  let n = 0;
  for (const tr of rows) { const show = tr.dataset.is.split(' ').some(v => want.includes(v)); tr.hidden = !show; if (show) n++; }
  shown.textContent = n + ' of ' + rows.length + ' rows shown';
}
boxes.forEach(b => b.addEventListener('change', apply)); apply();
"""


def slug(said):
    return re.sub(r"[^a-z0-9]+", "-", (said or "").lower()).strip("-")


def esc(said):
    return html.escape(said or "", quote=True)


def noted(said):
    """Escaped text with each square-bracketed part set as a note. '[not in the document]' and the like are marked as missing."""
    def mark(found):
        inner = found.group(1)
        missing = inner in (NOT_PRINTED[1:-1], "blank", "no row printed", "not stated", "no row", "no remark") or inner.startswith("label printed")
        return f'<span class="note{" missing" if missing else ""}">{inner}</span>'
    return NOTE.sub(mark, esc(said))


def cell_html(said):
    """A cell: lines that are wholly a note become a note block, the rest is the document's text."""
    parts, printed = [], []
    def flush():
        if printed:
            parts.append(f'<div class="printed">{noted(chr(10).join(printed))}</div>')
            printed.clear()
    for part in (said or "").split("\n"):
        if part.startswith("[") and part.endswith("]"):
            flush()
            parts.append(f'<div class="note">{noted(part[1:-1])}</div>')
        elif part.strip():
            printed.append(part)
    flush()
    return "".join(parts)


ALSO = "Also applies to"


def criteria_html(said, page):
    """The Criteria cell with its number and name first. The lines the template prints under them fold away, and the page is given."""
    lines = [part for part in (said or "").split("\n") if not (part.startswith("[") and part.endswith("]"))]
    marks = [part for part in (said or "").split("\n") if part.startswith("[") and part.endswith("]")]
    whole = "\n".join(lines)
    cut = whole.find(ALSO)
    head, rest = (whole[:cut], whole[cut:]) if cut > 0 else (lines[0] if lines else "", "\n".join(lines[1:]))
    out = f'<strong class="printed">{esc(head.strip())}</strong>'
    if rest.strip():
        out += f'<details><summary>The rest of the cell</summary><div class="printed">{esc(rest.strip())}</div></details>'
    out += "".join(f'<div class="note">{noted(mark[1:-1])}</div>' for mark in marks)
    return out + (f'<div class="page">page {page}</div>' if page else "")


def badges(row):
    """The levels a row claims, as badges. A claim read from other words than the level's own says so."""
    out = []
    for claim in sorted(row.claims or [], key=lambda c: c["component"] or ""):
        component = f'<span class="comp">{esc(claim["component"])}: </span>' if claim["component"] else ""
        out.append(f'<span class="badge lv-{esc(claim["id"])}">{component}{esc(claim["level"])}</span>')
        if claim["fit"] != EXACT:
            out.append(f'<div class="note">read as {esc(claim["level"])} ({esc(FIT.get(claim["fit"], {}).get("label", claim["fit"]))})</div>')
    if row.state in MARKS:
        out.append(f'<span class="badge st" title="{esc(MARKS[row.state]["definition"])}">{esc(MARKS[row.state]["label"])}</span>')
    return "".join(out)


def table_html(rows, columns):
    criteria = any(isinstance(row, Row) and row.state for row in rows)
    out = [f'<table class="{"criteria" if criteria else "plain"}"><thead><tr>' + "".join(f'<th scope="col">{esc(name)}</th>' for name, _ in columns) + "</tr></thead><tbody>"]
    for row in rows:
        marks = ""
        if criteria:
            held = [claim["id"] for claim in getattr(row, "claims", None) or []] or [getattr(row, "state", None) or "claimed"]
            marks = f' class="{esc(getattr(row, "state", "") or "")}" data-is="{esc(" ".join(held))}"'
        cells = []
        for n, said in enumerate(row):
            body = cell_html(said)
            if criteria and n == 1:
                only = getattr(row, "claims", None) or []
                # The printed cell is left out when every claim prints its level's own words, so the badges already say it.
                same = only and all(claim["fit"] == EXACT for claim in only)
                body = badges(row) + ("" if same else body)
            if criteria and n == 0:
                body = criteria_html(said, getattr(row, "page", None))
            cells.append(f'<th scope="row" style="font-weight:400">{body}</th>' if criteria and n == 0 else f"<td>{body}</td>")
        out.append(f"<tr{marks}>" + "".join(cells) + "</tr>")
    return "".join(out) + "</tbody></table>"


def to_html(blocks):
    """The blocks as one page with its own styles and no outside files."""
    about = blocks[0][2]
    levels = [row for row in next((b[1] for b in blocks if b[0] == "counts"), []) if row["level"]]
    body, toc, open_section, fields, items, ids = [], [], False, [], [], {}

    def close_runs():
        if fields:
            body.append('<dl class="fields">' + "".join(fields) + "</dl>")
            fields.clear()
        if items:
            body.append('<ul class="items">' + "".join(items) + "</ul>")
            items.clear()

    for block in blocks[1:]:
        kind = block[0]
        if kind != "field" and not (kind == "line" and block[1].startswith(("  - ", "    ["))):
            close_runs()
        if kind == "heading":
            anchor = slug(block[1])[:60] or "section"
            ids[anchor] = ids.get(anchor, 0) + 1
            anchor += f"-{ids[anchor]}" if ids[anchor] > 1 else ""
            top = block[2] == "="
            if top:
                body.append(("</section>" if open_section else "") + f'<section aria-labelledby="{anchor}">')
                open_section = True
            elif not open_section:
                body.append("<section>")
                open_section = True
            body.append(f'<h{2 if top else 3} id="{anchor}">{noted(block[1])}</h{2 if top else 3}>')
            toc.append(f'<li class="{"" if top else "sub"}"><a href="#{anchor}">{esc(block[1])}</a></li>')
        elif kind == "counts":
            # The five levels are answers the document gives. 'Not reported' is no answer at all: the criteria the
            # template asks for that the document speaks to in no way. It gets a tile of its own, set apart by a broken border.
            missing = [row for row in block[1] if row["id"] == NOT_REPORTED and row["number"] is not None]
            tiles = [row for row in block[1] if row in levels] + missing
            body.append('<div class="tiles">' + "".join(
                f'<div class="tile lv-{slug(row["answer"])}"><span class="n">{row["number"]}</span><span class="l">{esc(row["answer"])}</span>'
                + ('<span class="s">criteria the document says nothing about</span>' if row in missing else '<span class="s">answers in the document</span>')
                + '</div>' for row in tiles) + "</div>")
            # Every count with what it means, under the heading of its group. The words come from the schema.
            for label, definition, rows in counts_groups(block[1]):
                body.append(f'<h4 class="group">{esc(label)}</h4><p class="means">{esc(definition)}</p>'
                            '<table class="counts"><thead><tr><th scope="col">Count</th><th scope="col">How many</th><th scope="col">What it means</th></tr></thead><tbody>'
                            + "".join(f'<tr class="{"gap" if row["id"] == NOT_REPORTED else ""}"><th scope="row">{esc(row["answer"])}</th><td>{esc(how_many(row))}</td><td>{esc(row["definition"])}</td></tr>'
                                      for row in rows) + "</tbody></table>")
        elif kind == "glossary":
            for label, entries in block[1]:
                body.append(f'<h3>{esc(label)}</h3><dl class="terms">' + "".join(f"<dt>{esc(term)}</dt><dd>{esc(definition)}</dd>" for term, definition in entries) + "</dl>")
        elif kind == "table":
            body.append(table_html(block[1], block[2]))
        elif kind == "fold":
            body.append(f'<details class="fold"><summary>{esc(block[1])}</summary>')
        elif kind == "unfold":
            body.append("</details>")
        elif kind == "text":
            whole = block[1].startswith("[") and block[1].endswith("]")
            gap = " missing" if block[1].startswith("[gap:") else ""
            body.append(f'<div class="note{gap}">{noted(block[1][1:-1])}</div>' if whole else f"<p>{noted(block[1])}</p>")
        elif kind == "line" and block[1].strip():
            said = block[1]
            if said.startswith("  - "):
                items.append(f"<li>{noted(said[4:])}</li>")
            elif said.startswith("    [") and fields:
                fields[-1] = fields[-1][:-5] + f'<div class="note">{noted(said.strip()[1:-1])}</div></dd>'
            elif said.startswith("    "):
                body.append(f'<p class="indent">{noted(said.strip())}</p>')
            else:
                body.append(f"<p>{noted(said)}</p>")
        elif kind == "field":
            _, label, value, found = block
            empty = "label printed, nothing after it" if found else NOT_PRINTED[1:-1]
            fields.append(f"<dt>{esc(label)}</dt><dd>" + (esc(value) if value else f'<span class="note missing">{empty}</span>') + "</dd>")
        elif kind == "group":
            body.append(f'<h4 class="group" style="margin-left:{block[2] * 16}px">{esc(block[1])}</h4>')
    close_runs()
    if open_section:
        body.append("</section>")

    status = about["status"]
    shade = "" if status == READ_IN_FULL else " gaps" if status == READ_WITH_GAPS else " stopped"
    banner = "".join(f"<p>{esc(b[1])}</p>" for b in blocks[0][1] if not b[1].startswith("Source:"))
    boxes = "".join(f'<label><input type="checkbox" value="{slug(row["answer"])}" checked> <span>{esc(row["answer"])}</span></label>' for row in levels)
    boxes += "".join(f'<label><input type="checkbox" value="{state}" checked> <span>{esc(said)}</span></label>' for state, said in STATES.items())
    has_rows = any(b[0] == "table" and any(isinstance(r, Row) and r.state for r in b[1]) for b in blocks)
    return f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>{esc(about["source"])} | ACR reading</title><style>{CSS}</style></head><body>
<a class="skip" href="#main">Skip to the report</a>
<header class="top"><h1>{esc(about["title"] or about["source"])}</h1>
<p>Source file: {esc(about["source"])} <span class="status{shade}">Status: {esc(status)}</span></p>{banner}</header>
<div class="shell"><nav class="toc" aria-label="Sections"><h2>Sections</h2><ol>{"".join(toc)}</ol></nav>
<main id="main">
<div class="legend"><strong>How to read this page</strong><span>Plain text is what the document prints.</span>
<span><span class="note">A purple note is what the program added.</span></span>
<span><span class="note missing">A red note marks something missing.</span></span>
<span><span class="badge lv-supports">A badge</span> is the template level an answer was read as.</span>
<span><span class="badge st">A broken border</span> marks a row that gives no level.</span>
{f'<a href="#{slug(GLOSSARY)}">Terms used on this page</a>' if any(b[0] == "glossary" for b in blocks) else ""}</div>
{f'<form class="filter"><fieldset><legend>Show criteria rows</legend>{boxes}<output id="shown" aria-live="polite"></output></fieldset></form>' if has_rows else ""}
{"".join(body)}
</main></div>{f"<script>{SCRIPT}</script>" if has_rows else ""}</body></html>"""


def render_html(name):
    return to_html(build(name))


def write_html(name):
    """Write one graph's page into html_reports and give back its path and what the page is about."""
    blocks = build(name)
    PAGES.mkdir(exist_ok=True)
    path = PAGES / (re.sub(r"[^A-Za-z0-9._-]+", "_", blocks[0][2]["source"] or name) + ".html")
    path.write_text(to_html(blocks), encoding="utf-8")
    return path, blocks[0][2]


if __name__ == "__main__":
    # With no name given, the Sage Reference graph is printed.
    given = [a for a in sys.argv[1:] if a != "--html"]
    name = given[0] if given else "d163476bd437fdca7990bf53fe69004c3808d10b1b4ffbcb2e7d02c98a84d6b2"
    if "--html" not in sys.argv:
        print(render(name))
    elif name == "all":
        written = [write_html(graph.stem) for graph in sorted((CORE / "rl_files").glob("*.rl"))]
        links = "".join(f'<tr><th scope="row" style="font-weight:400"><a href="{esc(path.name)}">{esc(about["source"])}</a></th>'
                        f'<td>{esc(about["title"])}</td><td>{esc(about["status"])}</td></tr>' for path, about in written)
        (PAGES / "index.html").write_text(
            f'<!doctype html><html lang="en"><head><meta charset="utf-8"><title>ACR readings</title><style>{CSS}</style></head><body>'
            f'<header class="top"><h1>ACR readings</h1><p>{len(written)} graphs in rl_files</p></header><main style="padding:24px 28px"><section>'
            f'<table><thead><tr><th scope="col">Source file</th><th scope="col">Title the document prints</th><th scope="col">Status</th></tr></thead>'
            f'<tbody>{links}</tbody></table></section></main></body></html>', encoding="utf-8")
        print(PAGES / "index.html")
    else:
        print(write_html(name)[0])
