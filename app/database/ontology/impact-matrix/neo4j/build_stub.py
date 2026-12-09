"""Build a stub VPAT graph from an ITI template.

The stub holds the template skeleton (edition, standards, criteria tables,
criteria, components, conformance terms) and one empty report with a slot for
each standard and each table, with no values. It holds no results: those are
added to a copy of the stub when an ACR is read.

Usage: python build_stub.py <template.docx> <out.rl>

Handles all four editions: WCAG, Revised Section 508, EN 301 549 and
International. The edition is read from the template's own edition line.

Each WCAG criterion takes its description from wcag-2.2-criteria.json, which
read_wcag.py writes from the WCAG 2.2 Recommendation. Section 508 provisions
and EN 301 549 clauses get no description, because their standards have not
been read in.

Not read yet: the 'Also applies to' lines of a WCAG row as edges to the 508
provisions and EN clauses they name. The lines are kept in template_text.
"""
import json
import os
import re
import sys

from docx import Document
from docx.table import Table
from docx.text.paragraph import Paragraph

import acr_graph

HERE = os.path.dirname(os.path.abspath(__file__))
TERMS = ["Supports", "Partially Supports", "Does Not Support", "Not Applicable", "Not Evaluated"]
EDITIONS = {"WCAG Edition": "WCAG", "Revised Section 508 Edition": "508",
            "EN 301 549 Edition": "EU", "International Edition": "INT"}
COMPONENTS = {"Web": "web", "Electronic Docs": "electronic-docs", "Software": "software",
              "Closed": "closed", "Authoring Tool": "authoring-tool"}
COMPONENT_LINE = re.compile(r"^(%s):\s*(.*)$" % "|".join(COMPONENTS))
WCAG_ROW = re.compile(r"^(\d+\.\d+\.\d+)\s+(.*?)\s+\(Level (A{1,3})(?: ([^)]*))?\)$")
NUMBERED_ROW = re.compile(r"^(\d+(?:\.\d+)*)\s+(.*)$")
RANGE_ROW = re.compile(r"^\d+(?:\.\d+)* through \d+(?:\.\d+)*$")
TABLE_HEADING = re.compile(r"^(Table|Chapter|Clause) (\d+):")


def slug(text):
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")


def flat(text):
    return " ".join(text.split())


def cells_of(row):
    """The row's cells, with a merged cell counted once."""
    out = []
    for cell in row.cells:
        if not out or cell._tc is not out[-1]._tc:
            out.append(cell)
    return [cell.text.strip() for cell in out]


def standard_of(name):
    """The Standard node for one row of the Applicable Standards/Guidelines table."""
    match = re.match(r"^Web Content Accessibility Guidelines (\d\.\d)$", name)
    if match:
        return {"id": f"wcag-{match.group(1)}", "name": name, "family": "WCAG", "version": match.group(1), "has_levels": True}
    if name.startswith("Revised Section 508"):
        return {"id": "section-508", "name": name, "family": "Revised Section 508", "has_levels": False}
    if name.startswith("EN 301 549"):
        return {"id": "en-301-549", "name": name, "family": "EN 301 549", "has_levels": False}
    raise SystemExit(f"Unknown standard in the template: {name!r}")


def wcag_versions(tag, first_cell, listed):
    if "obsolete and removed" in first_cell:
        held = ["2.0", "2.1"]
    elif tag == "2.1 and 2.2":
        held = ["2.1", "2.2"]
    elif tag == "2.2 only":
        held = ["2.2"]
    else:
        held = ["2.0", "2.1", "2.2"]
    return [v for v in held if v in listed]


def row_kind(answer):
    """What the template asks of a row, from what it prints in the Conformance Level cell."""
    if answer.startswith("Heading cell"):
        return "heading"
    if answer.startswith("See "):
        return "reference"
    if answer.startswith("Advisory"):
        return "advisory"
    if answer.startswith("Reserved"):
        return "reserved"
    return "response"


def read_row(cells, family, title, position, wcag, listed_wcag):
    lines = [flat(line) for line in cells[0].split("\n") if line.strip()]
    answer_lines = [flat(line) for line in cells[1].split("\n") if line.strip()]
    remark_lines = [flat(line) for line in cells[2].split("\n") if line.strip()]
    components = [COMPONENT_LINE.match(line).group(1) for line in answer_lines if COMPONENT_LINE.match(line)]
    answer = "\n".join(line for line in answer_lines if not COMPONENT_LINE.match(line))
    remark = "\n".join(line for line in remark_lines if not COMPONENT_LINE.match(line))
    row = {"template_text": "\n".join(lines), "position": position, "row_kind": row_kind(answer)}
    if family == "WCAG":
        match = WCAG_ROW.match(lines[0])
        if not match:
            raise SystemExit(f"Unreadable row in {title}: {cells[0]!r}")
        number, name, level, tag = match.groups()
        if number not in wcag:
            raise SystemExit(f"{number} is not in wcag-2.2-criteria.json")
        row.update(id=f"wcag:{number}", number=number, name=name, level=level,
                   wcag_versions=wcag_versions(tag, cells[0], listed_wcag))
        # The description is the standard's text, not the template's.
        if wcag[number].get("description"):
            row["description"] = wcag[number]["description"]
        if lines[1:]:
            row["template_note"] = "\n".join(lines[1:])
    else:
        prefix = "508" if family == "Revised Section 508" else "en"
        match = NUMBERED_ROW.match(lines[0])
        if RANGE_ROW.match(lines[0]) or not match:
            number, name = lines[0], lines[0]   # a row such as '10.1.1.1 through 10.4.1.3'
        else:
            number, name = match.groups()
        row.update(id=f"{prefix}:{number}", number=number, name=name)
        if lines[1:]:
            row["template_note"] = "\n".join(lines[1:])
    # What the template itself prints in the row is the template's, never a vendor's answer.
    if answer:
        row["instruction" if row["row_kind"] != "response" else "template_answer"] = answer
    if remark:
        row["template_remark"] = remark
    return row, components


def read_template(path):
    with open(os.path.join(HERE, "wcag-2.2-criteria.json"), encoding="utf-8") as f:
        wcag = json.load(f)["criteria"]
    doc = Document(path)
    paras = [p.text.strip() for p in doc.paragraphs]
    start = next(i for i, p in enumerate(paras) if p.endswith("Accessibility Conformance Report") and "[" in p)
    definitions = {}
    for p in paras[start:]:
        for term in TERMS:
            if p.startswith(term + ":"):
                definitions[term] = p[len(term) + 1:].strip()

    standards, tables, section, heading, on = [], [], None, None, False
    for element in doc.element.body.iterchildren():
        if element.tag.endswith("}p"):
            text = flat(Paragraph(element, doc).text)
            if text.endswith("Accessibility Conformance Report") and "[" in text:
                on = True
            elif on and re.match(r"^WCAG 2\.\w Report$", text):
                section, family = "WCAG Report", "WCAG"
            elif on and text in ("Revised Section 508 Report", "EN 301 549 Report"):
                section, family = text, text[:-len(" Report")]
            elif on and section and TABLE_HEADING.match(text):
                kind, n = TABLE_HEADING.match(text).groups()
                level = re.search(r"Level (A+)$", text).group(1) if kind == "Table" else None
                # The id goes by the report section. Older templates head the EN 301 549 tables 'Chapter', as the 508 ones are.
                table_id = {"WCAG": f"wcag-{(level or '').lower()}", "Revised Section 508": f"508-ch{n}",
                            "EN 301 549": f"en-clause-{n}"}[family]
                heading = {"id": table_id, "title": text, "report_section": section, "position": len(tables) + 1,
                           "family": family, "rows": [], "components": {}}
                if level:
                    heading["level"] = level
                tables.append(heading)   # a heading with no table under it, such as Clause 9, is still a table of the template
        elif element.tag.endswith("}tbl") and on:
            rows = Table(element, doc).rows
            first = cells_of(rows[0])
            if first[0].startswith("Standard/Guideline"):
                standards = [standard_of(flat(cells_of(row)[0])) for row in rows[1:]]
            elif first[0] == "Criteria" and heading is not None and not heading["rows"]:
                listed = [s["version"] for s in standards if s["family"] == "WCAG"]
                for position, row in enumerate(rows[1:], start=1):
                    criterion, components = read_row(cells_of(row), heading["family"], heading["title"], position, wcag, listed)
                    heading["rows"].append(criterion)
                    if components:
                        heading["components"][criterion["id"]] = components

    name = paras[start + 1]
    return {
        "edition": {"id": None, "code": EDITIONS[name], "name": name,
                    "template_version": re.search(r"Version\s+([\w.]+)\)", paras[start + 2]).group(1)},
        "terms": [{"id": slug(t), "name": t, "in_template": True, "definition": definitions[t],
                   **({"allowed_levels": ["AAA"]} if t == "Not Evaluated" else {})} for t in TERMS if t in definitions],
        "standards": standards,
        "tables": tables,
    }


def parents(rows):
    """Each row's heading row: the row whose number is the longest leading part of its own."""
    held = {row["number"]: row["id"] for row in rows}
    out = []
    for row in rows:
        parts = row["number"].split(".")
        for size in range(len(parts) - 1, 0, -1):
            parent = ".".join(parts[:size])
            if parent in held and held[parent] != row["id"]:
                out.append({"child": row["id"], "parent": held[parent]})
                break
    return out


def build(template, db):
    t = read_template(template)
    t["edition"]["id"] = f"{t['edition']['code']}-{t['edition']['template_version']}"
    ids = [row["id"] for table in t["tables"] for row in table["rows"]]
    repeated = sorted({i for i in ids if ids.count(i) > 1})
    if repeated:
        raise SystemExit(f"Rows that share an id: {repeated}")
    with open(os.path.join(HERE, "schema.json"), encoding="utf-8") as f:
        constraints = acr_graph.set_schema(db, f.read())

    run = acr_graph.run
    run(db, "CREATE (e:Edition) SET e = $p", t["edition"])
    run(db, "UNWIND $p.rows AS row CREATE (s:Standard) SET s = row", {"rows": t["standards"]})
    run(db, "UNWIND $p.rows AS row CREATE (c:ConformanceTerm) SET c = row", {"rows": t["terms"]})
    run(db, "MATCH (e:Edition), (s:Standard) CREATE (e)-[:LISTS_STANDARD]->(s)")
    used = sorted({c for table in t["tables"] for cs in table["components"].values() for c in cs}, key=list(COMPONENTS).index)
    if used:
        run(db, "UNWIND $p.rows AS row CREATE (c:Component) SET c = row", {"rows": [{"id": COMPONENTS[c], "name": c} for c in used]})
    for table in t["tables"]:
        rows, components, family = table.pop("rows"), table.pop("components"), table.pop("family")
        run(db, """
            MATCH (e:Edition) CREATE (e)-[:INCLUDES_TABLE]->(t:CriteriaTable) SET t = $p.table
            WITH t MATCH (s:Standard {family: $p.family}) CREATE (t)-[:REPORTS_ON]->(s)""", {"table": table, "family": family})
        if rows:
            run(db, """
                MATCH (t:CriteriaTable {id: $p.table_id}) UNWIND $p.rows AS row
                CREATE (t)-[:HAS_CRITERION]->(c:Criterion) SET c = row""", {"table_id": table["id"], "rows": rows})
        links = parents(rows)
        if links:
            run(db, """
                UNWIND $p.rows AS row MATCH (c:Criterion {id: row.child}), (h:Criterion {id: row.parent})
                CREATE (c)-[:CHILD_OF]->(h)""", {"rows": links})
        split = [{"criterion": cid, "component": COMPONENTS[c]} for cid, cs in components.items() for c in cs]
        if split:
            run(db, """
                UNWIND $p.rows AS row MATCH (c:Criterion {id: row.criterion}), (k:Component {id: row.component})
                CREATE (c)-[:ANSWERED_PER {editions: [$p.edition]}]->(k)""", {"rows": split, "edition": t["edition"]["code"]})

    # The empty report: one slot per standard and table, and no values.
    run(db, """
        MATCH (e:Edition)
        CREATE (r:Report {id: 'stub', parse_status: 'stub'})-[:EXPECTS_EDITION]->(e)
        CREATE (r)-[:ISSUED_BY]->(v:Vendor {id: 'stub:vendor'})
        CREATE (r)-[:DESCRIBES]->(d:Product {id: 'stub:product'})
        CREATE (v)-[:PRODUCES]->(d)""")
    run(db, "MATCH (r:Report {id: 'stub'}), (s:Standard) CREATE (r)-[:COVERS]->(s)")
    run(db, "MATCH (r:Report {id: 'stub'}), (t:CriteriaTable) CREATE (r)-[:HAS_TABLE]->(t)")
    # No ReportedResult nodes. A result is created only when a row is found in a document,
    # so a criterion with no result is a criterion the document reports nothing for.
    run(db, ".checkpoint")
    counts = run(db, "MATCH (n) RETURN labels(n)[0] AS label, count(*) AS n ORDER BY label")
    return constraints, counts


if __name__ == "__main__":
    template, db = sys.argv[1], sys.argv[2]
    if os.path.exists(db):
        raise SystemExit(f"{db} exists. Remove it first.")
    constraints, counts = build(template, db)
    print(f"{db}: {constraints} constraints")
    for row in counts:
        print(f"  {row['label']}: {row['n']}")
