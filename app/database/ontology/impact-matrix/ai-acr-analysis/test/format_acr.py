"""Print one ACR graph as text, laid out like the VPAT template it was read on.

    python format_acr.py <name of a file in rl_files, with or without .rl>

    from format_acr import render
    print(render("7f1672f6..."))

It first asks the graph which template the report is on (format_template.cypher),
then picks the layout for that edition and version and fills it from the other
format_*.cypher queries. Everything printed comes from the graph. Where the
document printed nothing, the text says so in square brackets.
"""
import sys
import textwrap
from pathlib import Path

CORE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(CORE))

import queries  # noqa: E402

WIDTH = 118
COLUMNS = [("Criteria", 40), ("Conformance Level", 24), ("Remarks and Explanations", 48)]

# What changes with the template version.
VERSIONS = {
    "2.4": {"released": "February 2020"},
    "2.4Rev": {"released": "March 2022"},
    "2.5": {"released": "November 2023"},
    "2.5Rev": {"released": "April 2025"},
}
# What changes with the edition: the heading over each group of tables, in the order the template prints them.
EDITIONS = {
    "WCAG": {"WCAG Report": "WCAG 2.x Report"},
    "508": {"WCAG Report": "WCAG 2.0 Report", "Revised Section 508 Report": "Revised Section 508 Report"},
    "EU": {"WCAG Report": "WCAG 2.x Report", "EN 301 549 Report": "EN 301 549 Report"},
    "INT": {"WCAG Report": "WCAG 2.x Report", "Revised Section 508 Report": "Revised Section 508 Report",
            "EN 301 549 Report": "EN 301 549 Report"},
}
FRONT_PAGE = [("Name of Product/Version", "name_of_product_version"), ("Report Date", "report_date_text"),
              ("Product Description", "product_description"), ("Contact Information", "contact_information"),
              ("Notes", "notes"), ("Evaluation Methods Used", "evaluation_methods")]
NOT_PRINTED = "[not in the document]"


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


def render(name):
    graph = name[:-3] if name.endswith(".rl") else name
    read = lambda query: queries.read(graph, query)  # noqa: E731

    # 1. Which template is this? The layout follows from the answer.
    template = read("format_template")[0]
    version = VERSIONS.get(template["version"], {})
    sections = EDITIONS[template["edition"]]
    front = read("format_front_page")[0]
    deviations = read("deviations")

    out = []
    out += ["=" * WIDTH,
            f"Template: {template['edition_name']}, VPAT version {template['version']}"
            + (f" ({version['released']})" if version else ""),
            f"Source: {template['source_file']}    Status: {template['status']}"]
    if not template["document_names_this_template"]:
        out.append(f"The document names: edition '{template['printed_edition'] or NOT_PRINTED}', "
                   f"version '{template['printed_version'] or NOT_PRINTED}'")
    if template["status"] != "parsed":
        out.append("The document has not been read in full. A gap below is not yet an absence.")
    out.append("=" * WIDTH)

    # 2. The front page, in the template's order.
    out += heading(front["title"] or f"[Company] Accessibility Conformance Report  {NOT_PRINTED}", "=")
    out.append(front["edition_text"] or f"{template['edition_name']}  {NOT_PRINTED}")
    out.append(f"(Based on VPAT® Version {front['template_version_text']})" if front["template_version_text"]
               else f"(Based on VPAT® Version {template['version']})  {NOT_PRINTED}")
    out.append("")
    for label, key in FRONT_PAGE:
        out += field(label, front[key], front["labels_found"])

    # 3. Applicable standards: the template's rows, then rows only the document has.
    out += heading("Applicable Standards/Guidelines", "-")
    rows = [[s["standard"], s["included_text"] or NOT_PRINTED] for s in read("format_standards")]
    rows += [[d["printed"], "[row not in the template]"] for d in deviations if d["kind"] == "unexpected_standard"]
    out += table(rows, [("Standard/Guideline", 70), ("Included In Report", 43)])

    # 4. The criteria tables, grouped under the edition's section headings.
    by_table = {}
    for row in read("format_rows"):
        by_table.setdefault(row["table_id"], []).append(row)
    section = None
    for t in read("format_tables"):
        if t["report_section"] != section:
            section = t["report_section"]
            out += heading(sections.get(section, section), "=")
        out += heading(t["heading_text"] or t["title"], "-")
        if not t["heading_text"]:
            out.append("[heading not in the document]")
        if t["notes"] or t["notes_label_found"]:
            out.append(f"Notes: {t['notes'] or ''}")
        cells = []
        for row in by_table.get(t["table_id"], []):
            criteria = row["printed_cell"] or row["template_text"]
            if row["reported"]:
                cells.append([criteria, row["conformance"] or "[blank]", row["remarks"] or ""])
            elif row["row_kind"] != "response":
                cells.append([criteria, row["instruction"] or "", ""])
            else:
                cells.append([criteria, NOT_PRINTED, ""])
        if cells:
            out += table(cells)

    # 5. What the document holds that the template has no place for.
    extra_tables = [d["printed"] for d in deviations if d["kind"] == "unexpected_table"]
    unmatched = sorted(read("format_unmatched"), key=lambda r: int(r["id"].split("|")[-2]))
    if extra_tables or unmatched:
        out += heading("In the document, with no place in this template", "=")
        for title in extra_tables:
            out.append(f"Table heading: {title}")
        if unmatched:
            out += table([[r["criteria"] or "", r["conformance"] or "[blank]", r["remarks"] or ""] for r in unmatched])

    if front["legal_disclaimer"]:
        out += heading("Legal Disclaimer", "-") + wrap(front["legal_disclaimer"], WIDTH)

    # 6. How the reading went: the choices made and where the document departs from the template.
    out += heading("Reading notes", "=")
    for d in read("decisions"):
        out += wrap(f"Decision ({d['stage']}, {d['about']}): {d['decided']}. {d['reason']}", WIDTH)
    counts = {}
    for d in deviations:
        counts[d["kind"]] = counts.get(d["kind"], 0) + 1
    out.append("Deviations: " + (", ".join(f"{kind} {n}" for kind, n in sorted(counts.items())) or "none"))
    return "\n".join(out)


if __name__ == "__main__":
    print(render("3900f12beadb93f649f0599f5ed13164a135173dd6bcd3c262520d800de4b384"))
    print(render(sys.argv[1]))
