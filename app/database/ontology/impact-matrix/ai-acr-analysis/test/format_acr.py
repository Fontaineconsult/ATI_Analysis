"""Print one ACR graph as text, laid out like the VPAT template its document names.

    python format_acr.py <name of a file in rl_files, with or without .rl>

    from format_acr import render
    print(render("7f1672f6..."))

It first asks the graph which template the document names (format_template.cypher).
When the document names none, the best fitting template is used. It then prints
what that template asks for, in the template's order, and after that what the
document reports beyond it. Everything printed comes from the graph. Where the
document printed nothing, the text says so in square brackets.

What stage 02 added is printed in square brackets too, with its basis. A row
the document does not print is marked with the heading's note that answers for
it, or the results carried to it, before it is called unreported. A remark is
followed by the views it names and the criteria it points to.

The header says how the reading ended. Under it, a table counts the answers:
how many claims the document makes at each of the template's levels and how many criteria the
document does not report (user_queries/conformance_counts.cypher). A report that was not read to the end
prints its header and its reading notes and no layout. The reading notes at the
foot list the decisions, what the reading left out, the row check, the calls
that ended in an error and each run of each stage.
"""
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
ONE_OF = {"results": "result", "criteria": "criterion", "claims": "claim"}


def wrap(text, width):
    lines = []
    for part in (text or "").split("\n"):
        lines.extend(textwrap.wrap(part, width) or [""])
    return lines or [""]


def table(rows, columns=COLUMNS):
    """Rows of cells as a ruled text table with wrapped cells."""
    rule = "+" + "+".join("-" * (width + 2) for _, width in columns) + "+"
    out = [rule]
    for n, cells in enumerate([[name for name, _ in columns]] + rows):
        wrapped = [wrap(cell, width) for cell, (_, width) in zip(cells, columns)]
        for i in range(max(len(w) for w in wrapped)):
            out.append("| " + " | ".join((w[i] if i < len(w) else "").ljust(width) for w, (_, width) in zip(wrapped, columns)) + " |")
        out.append(rule.replace("-", "=") if n == 0 else rule)
    return out


def heading(text, mark):
    return ["", text, mark * min(len(text), WIDTH)]


def field(label, value, labels_found):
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


def carried_from(carry):
    """The results a carried claim rests on, as 'number: conformance' pairs in number order."""
    pairs = sorted(zip(carry["through"], carry["conformance"]), key=lambda pair: by_number(pair[0]))
    return "; ".join(f"{number}: {term}" for number, term in pairs)


LESS_THAN_FULL = ["partially-supports", "does-not-support"]   # the conformance terms that report an issue


def grouped(rows):
    """Rows by the criterion whose row they belong under, each group in number order."""
    out = {}
    for row in sorted(rows, key=lambda r: (r.get("family") or "", by_number(r["number"]))):
        out.setdefault(row["criterion_id"], []).append(row)
    return out


def remarks_cell(row, mentions, referred, issues):
    """The remarks as printed, then what stage 02 found in them, then what the rows they point to report."""
    found = mentions.get(row["criterion_id"], {})
    marks = [f"[names view: {view}]" for view in found.get("views", [])]
    for target in referred.get(row["criterion_id"], []):
        said = f"{target['conformance'] or '[blank]'}. {target['remarks'] or '[no remark]'}" if target["reported"] else "[no row]"
        marks.append(f"[points to {target['number']} {target['name']}: {said}]")
    behind = issues.get(row["criterion_id"], []) if row["remarks"] and not found.get("refers_to") else []
    if behind:
        # The remark names no row. Annex B of EN 301 549 says which requirements serve this user need.
        marks.append("[names no row. Results short of full support on the requirements EN 301 549 Annex B ties to this need:]")
        marks += [f"[{i['family']} {i['number']} {i['name']} ({i['relationship']}): {i['conformance']}. {i['remarks'] or '[no remark]'}]"
                  for i in behind]
    return "\n".join([row["remarks"] or ""] + marks).strip()


def conformance_cell(row):
    """The conformance cell as printed. A cell that keeps the template's own text for a row that takes no answer is marked."""
    if row.get("template_row"):
        return f"{row['template_row_text']}\n[the template's own text: {row['template_row']} row, no level claimed]"
    return row["conformance"] or "[blank]"


def no_row(row, covered, carried):
    """What stands in for a row the document does not print: a heading's note, carried results, or nothing."""
    note, carry = covered.get(row["criterion_id"]), carried.get(row["criterion_id"])
    if note:
        return f"[no row. The note under '{note['heading_text']}' answers for it: {note['kind']} ({note['basis']})]"
    if carry:
        return f"[no row. Carried ({carry['basis']}) from {carried_from(carry)}]"
    return "[unreported]"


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
        out += wrap(f"Decision ({d['stage']}, {d['about']}): {d['decided']}. {d['reason']}", WIDTH)

    omissions = read("omissions")
    out += heading("What the reading left out", "-")
    if not omissions:
        out.append("Nothing was declared as left out.")
    for o in omissions:
        gap = "leaves a gap" if o["kind"] in GAP_KINDS else "no function takes it, no gap"
        out += wrap(f"{o['position']}. [{o['kind']}, by the {o['made_by']}, {gap}]" + (f" page {o['page']}." if o["page"] else "")
                    + f" {o['what']}" + (f" Why: {o['why']}" if o["why"] else ""), WIDTH)

    out += heading("The row check", "-")
    if not front["rows_checked"]:
        out.append("The reading was made before the row check existed, or stage 01 has not run.")
    else:
        out += wrap(f"The text holds {front['rows_in_text']} criterion numbers that start a line with a title after them. "
                    f"finish_reading was refused {front['finish_refusals']} time{'s' if front['finish_refusals'] != 1 else ''} over rows not recorded."
                    + (f" The reader said these are not rows: {', '.join(front['rows_dismissed'])}." if front["rows_dismissed"] else ""), WIDTH)

    errors = read("tool_errors")
    out += heading("Calls that ended in an error", "-")
    if not errors:
        out.append("None recorded.")
    for e in errors:
        out += wrap(f"{e['stage']} run {e['run']}, turn {e['turn']}: {e['function']}. {e['error']} "
                    f"[{'made good by a later call' if e['made_good'] else 'not made good'}]", WIDTH)

    out += heading("Runs", "-")
    for r in read("runs"):
        more = [f"{r['calls']} calls" if r["calls"] is not None else "not finished"]
        if r["stop_reason"]:
            more.append(f"stopped on {r['stop_reason']}")
        if r["tool_errors"]:
            more.append(f"{r['tool_errors']} errors, {r['tool_errors_not_made_good']} not made good")
        if r["output_tokens"]:
            more.append(f"{r['output_tokens']} output tokens")
        out.append(f"{r['stage']} run {r['run']}: " + ", ".join(more) + (f" ({r['model']})" if r["model"] else ""))

    # A deviation kept once for each distinct wording carries the number of rows it stands for.
    counts = {}
    for d in deviations:
        counts[d["kind"]] = counts.get(d["kind"], 0) + (d["rows"] or 1)
    out += ["", "Deviations, by rows affected: " + (", ".join(f"{kind} {n}" for kind, n in sorted(counts.items())) or "none")]
    return out


def render(name):
    graph = name[:-3] if name.endswith(".rl") else name
    read = lambda query, **params: queries.read(graph, query, **params)  # noqa: E731

    # 1. Which template is this? The one the document names, or the best fit when it names none. The layout follows from it.
    template = read("format_template")[0]
    version = VERSIONS.get(template["version"], {})
    front = read("format_front_page")[0]
    deviations = read("deviations")
    # What stage 02 added, by criterion. All three are empty on a report stage 02 has not run on.
    covered = {row["criterion_id"]: row for row in read("format_covered")}
    carried = {row["criterion_id"]: row for row in read("format_carried")}
    mentions = {row["criterion_id"]: row for row in read("format_mentions")}
    referred = grouped(read("format_referred"))
    issues = grouped(read("format_statement_issues", terms=LESS_THAN_FULL))

    out = ["=" * WIDTH]
    if template["declared_template"]:
        out.append(f"Template the document names: {template['edition_name']}, VPAT version {template['version']}"
                   + (f" ({version['released']})" if version else ""))
    else:
        out.append(f"The document names no template of the catalog. It prints: edition '{template['printed_edition'] or NOT_PRINTED}', "
                   f"version '{template['printed_version'] or NOT_PRINTED}'")
        out.append(f"Laid out on the best fitting template: {template['template']}" if template["template"]
                   else "No template fits, so the claims are listed by category.")
    out.append(f"Source: {template['source_file']}    Status: {template['status']}")
    out += wrap(HOW_IT_ENDED.get(template["status"], f"Status '{template['status']}'."), WIDTH)
    size = [f"{front['page_count']} pages" if front["page_count"] else None,
            f"{front['text_characters']} characters of text" if front["text_characters"] is not None else None,
            f"text hash {front['text_sha256'][:12]}" if front["text_sha256"] else None]
    if any(size):
        out.append("File: " + ", ".join(part for part in size if part))
    out.append("=" * WIDTH)
    if template["status"] not in READ_TO_THE_END and not read("extract")[0]["criteria_with_result"] and not front["title"]:
        # Nothing was read from the file. There is no report to lay out, only how the reading ended.
        return "\n".join(out + reading_notes(read, front, deviations))

    # 1b. The answers in numbers, before any of them is printed.
    out += heading("The answers in numbers", "-")
    out += table([[row["answer"], f"{row['number']} {ONE_OF.get(row['counted'], row['counted']) if row['number'] == 1 else row['counted']}"] for row in read("conformance_counts")],
                 [("Answer", 60), ("How many", 20)])
    out += wrap("A level is counted in claims. A row the document answers for each component claims a level for each. "
                "Every claim is counted under one of the template's five levels, whatever words the document prints. "
                "The rows counted in criteria are measured against the template named in the header.", WIDTH)

    # 2. The front page, in the template's order.
    out += heading(front["title"] or f"[Company] Accessibility Conformance Report  {NOT_PRINTED}", "=")
    out.append(front["edition_text"] or f"[edition line]  {NOT_PRINTED}")
    if front["edition_printed_as"] == IN_A_SENTENCE:
        # The document prints no edition line. It names the edition inside a sentence, which is where this was read from.
        out += wrap("[no edition line. The edition is named in a sentence" + (f" on page {front['edition_page']}" if front["edition_page"] else "")
                    + (f": \"{front['edition_sentence']}\"]" if front["edition_sentence"] else "]"), WIDTH)
    out.append(f"(Based on VPAT® Version {front['template_version_text']})" if front["template_version_text"]
               else f"(Based on VPAT® Version ...)  {NOT_PRINTED}")
    out.append("")
    for label, key in FRONT_PAGE:
        out += field(label, front[key], front["labels_found"])
        if key == "name_of_product_version":
            out.append(f"    [product version: {front['product_version'] or 'none recorded'}]")
    out += wrap(f"[who evaluated the product: {front['authorship'] or 'not worked out'}"
                + (f", {front['evaluator_name']}" if front["evaluator_name"] else "") + "]", WIDTH)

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
            out.append(f"{row['kind']}: {row['stated'] or '[not stated]'}")
            continue
        stated = [item_text(i) for i in items if i["kind"] == row["kind"]]
        if len(stated) > 1:
            # Each item is its own node, so each takes its own line.
            out += [f"{row['kind']}: {len(stated)} stated"] + [f"  - {text}" for text in stated]
        else:
            out.append(f"{row['kind']}: " + (stated[0] if stated else "[not stated]"))
    sample = read("sample")
    if sample:
        out += heading("The sample", "-")
        if sample[0]["sample_statement"]:
            out += wrap(sample[0]["sample_statement"], WIDTH)
        out += table([[v["printed_text"] + (f"\n[under: {v['group_text']}]" if v["group_text"] else ""),
                       v["kind"] or "[not said]", (v["locator_text"] or "") + (f"\n[{v['digital_product']}]" if v["digital_product"] else "")]
                      for v in sample], [("View, as printed", 55), ("Kind", 14), ("Where it is", 40)])

    # 3. The standards the document lists, then rows that name no standard of the catalog.
    out += heading("Applicable Standards/Guidelines", "-")
    rows = [[s["standard"] + ("" if s["standing"] != OUTSIDE_TEMPLATE else "\n[not in the template the document names]"),
             s["included_text"] or "[blank]"] for s in read("format_standards")]
    rows += [[d["printed"], "[names no standard of the catalog]"] for d in deviations if d["kind"] == UNLISTED_STANDARD]
    out += table(rows, [("Standard/Guideline", 70), ("Included In Report", 43)]) if rows else [NOT_PRINTED]

    # 4. The headings the document prints over its criteria rows.
    sections = read("format_sections")
    if sections:
        out += heading("Headings the document prints", "-")
        for s in sections:
            names = ", ".join(s["categories"]) or "no category of the catalog"
            out.append(f"{s['heading_text']}" + (f" (page {s['page']})" if s["page"] else "") + f"  ->  {names}")
            if s["notes"] or s["notes_label_found"]:
                out.append(f"    Notes: {s['notes'] or ''}")

    # 5. What the template asks for, in its order. A response row with no claim is unreported.
    in_template = set()   # the criteria the template prints a row for
    if template["template"]:
        category, section = None, None
        cells = []
        for row in read("format_rows", template=template["template"]) + [None]:
            if row is None or row["category_id"] != category:
                if cells:
                    out += table(cells)
                    cells = []
                if row is None:
                    break
                category = row["category_id"]
                if row["report_section"] != section:
                    section = row["report_section"]
                    out += heading(section, "=")
                out += heading(row["heading"], "-")
            in_template.add(row["criterion_id"])
            if row["group_name"]:
                # The row is a provision that only groups others, so a group category starts here.
                if cells:
                    out += table(cells)
                    cells = []
                out += ["", "  " * row["group_depth"] + f">> {row['group_name']}"]
            if row["reported"]:
                cells.append([criteria_cell(row), conformance_cell(row), remarks_cell(row, mentions, referred, issues)])
            elif row["row_kind"] != "response":
                cells.append([criteria_cell(row), row["instruction"] or "", ""])
            else:
                cells.append([criteria_cell(row), no_row(row, covered, carried), ""])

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
            cells.append([criteria_cell(row), conformance_cell(row), remarks_cell(row, mentions, referred, issues)])

    # 6b. Results carried to criteria the template prints no row for, such as the EN 301 549 Clause 9 criteria.
    beyond = [carry for carry in carried.values() if carry["criterion_id"] not in in_template]
    if beyond:
        out += heading("Carried to criteria the template prints no row for", "=")
        category, cells = None, []
        for carry in beyond + [None]:
            if carry is None or (carry["standard"], carry["category"]) != category:
                if cells:
                    out += table(cells, [("Criterion", 40), ("Carried from", 75)])
                    cells = []
                if carry is None:
                    break
                category = (carry["standard"], carry["category"])
                out += heading(f"{carry['standard']}: {carry['category']}", "-")
            name = carry["name"] if carry["name"] != carry["number"] else ""   # a criterion added from an 'Also applies to' line can have no name of its own
            cells.append([f"{carry['number']} {name or ''}".strip(), f"{carried_from(carry)} ({carry['basis']})"])

    # 7. Rows that are no criterion of any standard.
    unmatched = sorted(read("format_unmatched"), key=lambda r: int(r["id"].split("|")[-2]))
    if unmatched:
        out += heading("Rows with no criterion of their own", "=")
        out += table([[(r["criteria"] or "") + f"\n[{r['kind']}]" + (f"\n[under: {r['printed_under']}]" if r["printed_under"] else ""),
                       r["conformance"] or "[blank]", r["remarks"] or ""] for r in unmatched])

    if front["legal_disclaimer"]:
        out += heading("Legal Disclaimer", "-") + wrap(front["legal_disclaimer"], WIDTH)

    # 8. How the reading went: the choices made, what was left out, and where the document departs from the template.
    return "\n".join(out + reading_notes(read, front, deviations))


if __name__ == "__main__":
    # With no name given, the Sage Reference graph is printed.
    print(render(sys.argv[1] if len(sys.argv) > 1 else "d163476bd437fdca7990bf53fe69004c3808d10b1b4ffbcb2e7d02c98a84d6b2"))
