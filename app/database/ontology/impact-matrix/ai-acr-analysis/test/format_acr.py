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
    if template["status"] != "parsed":
        out.append("The document has not been read in full. A gap below is not yet an absence.")
    out.append("=" * WIDTH)

    # 2. The front page, in the template's order.
    out += heading(front["title"] or f"[Company] Accessibility Conformance Report  {NOT_PRINTED}", "=")
    out.append(front["edition_text"] or f"[edition line]  {NOT_PRINTED}")
    out.append(f"(Based on VPAT® Version {front['template_version_text']})" if front["template_version_text"]
               else f"(Based on VPAT® Version ...)  {NOT_PRINTED}")
    out.append("")
    for label, key in FRONT_PAGE:
        out += field(label, front[key], front["labels_found"])

    # 2b. How the product was evaluated: the tested combinations, then what else is stated, kind by kind.
    configurations = read("test_configurations")
    if configurations:
        out += heading("Tested combinations", "-")
        out += table([[c["printed_text"] + (f"\n[under: {c['group_text']}]" if c["group_text"] else ""),
                       "\n".join(f"{label}: {c[key] or NOT_PRINTED}" + (f" [{c[key + '_name']}]" if c[key + "_name"] else "")
                                 for label, key in (("Environment", "environment"), ("User agent", "user_agent"),
                                                    ("Assistive technology", "assistive_technology")))]
                      for c in configurations], [("As printed", 50), ("Parts", 63)])
    items = read("evaluation_items")
    out += heading("What the document states about its evaluation", "-")
    for row in read("evaluation_coverage"):
        if row["kind"] == "configuration":
            continue
        of_kind = [i for i in items if i["kind"] == row["kind"]]
        stated = [i["printed_text"] + (f" ({i['applied_text']})" if i["applied_text"] else "")
                  + ("" if i["found_in"] == EVALUATION_METHODS else f" [in {i['found_in']}]") for i in of_kind]
        if len(stated) > 1:
            # Each item is its own node, so each takes its own line.
            out += [f"{row['kind']}: {len(stated)} stated"] + [f"  - {text}" for text in stated]
        else:
            out.append(f"{row['kind']}: " + (stated[0] if stated else "[not stated]"))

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

    # 8. How the reading went: the choices made and where the document departs from the template.
    out += heading("Reading notes", "=")
    for d in read("decisions"):
        out += wrap(f"Decision ({d['stage']}, {d['about']}): {d['decided']}. {d['reason']}", WIDTH)
    # A deviation kept once for each distinct wording carries the number of rows it stands for.
    counts = {}
    for d in deviations:
        counts[d["kind"]] = counts.get(d["kind"], 0) + (d["rows"] or 1)
    out.append("Deviations, by rows affected: " + (", ".join(f"{kind} {n}" for kind, n in sorted(counts.items())) or "none"))
    return "\n".join(out)


if __name__ == "__main__":
    print(render("056dbfe61e64a3e340959f482e3606a2ce333f7ac2f68efb6ad326eea54a3e07"))
    print(render(sys.argv[1]))
