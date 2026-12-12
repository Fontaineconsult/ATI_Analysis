"""Build the one stub graph from the ITI VPAT templates.

    python build_stub.py <templates folder> <out.rl>

The stub is the catalog: every standard, conformance category and criterion
that any template asks for, held once. Each template is a Template node, and its
INCLUDES edges say which categories and criteria it asks for and how it words
them. The stub also holds one empty report, attached to nothing. A graph file
for an ACR is a copy of the stub, and the report is assembled on it from what
the document prints.

Reads every .docx in the folder: the four editions (WCAG, Revised Section 508,
EN 301 549, International) at each template version.

Each WCAG criterion takes its description from wcag-2.2-criteria.json, which
read_wcag.py writes from the WCAG 2.2 Recommendation.

Section 508 and EN 301 549 are read in from the standards themselves.
read_508.py writes section-508-provisions.json from 36 CFR Part 1194, and
read_en_301_549.py writes one clauses file for each release from the ETSI PDF.
Every numbered provision of Section 508 Chapters 3 to 6 and EN 301 549 Clauses
4 to 13 is a Criterion, whether or not a template prints a row for it. Each
takes the standard's title, its text and a provision_kind read from that text.
A Section 508 section also takes the Access Board's account of it from the
preamble to the final rule, and each Section 508 chapter takes its scoping
provision. A provision that only groups others, such as 402 Closed Functionality, is
also a ConformanceCategory of kind 'group', under its chapter or clause, and
the criteria numbered under it have an IN_SUBCATEGORY edge to it.
Each standard's defined terms are DefinedTerm nodes, and a provision
whose text uses one has a USES_TERM edge to it. A Section 508 provision has a
CORRESPONDS_TO edge to each EN 301 549 clause on the same subject, read from
section-508-en-301-549-crosswalk.json. An EN 301 549 clause also takes its test from Annex C, and a SUPPORTS_STATEMENT
edge to each functional performance statement Annex B says it supports.
The text is the newest release's. Where an earlier release words a clause
differently, that wording is kept beside it. A number a template prints that
the standard does not hold stays in the catalog and is marked not_in_standard.

The 'Also applies to' lines of a WCAG row become ALSO_APPLIES_TO edges.
"""
import glob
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
VERSIONS = ["2.4", "2.4Rev", "2.5", "2.5Rev"]   # oldest first. A later template's wording wins on a catalog node.
COMPONENTS = {"Web": "web", "Electronic Docs": "electronic-docs", "Software": "software",
              "Closed": "closed", "Authoring Tool": "authoring-tool"}
COMPONENT_LINE = re.compile(r"^(%s):\s*(.*)$" % "|".join(COMPONENTS))
WCAG_ROW = re.compile(r"^(\d+\.\d+\.\d+)\s+(.*?)\s+\(Level (A{1,3})(?: ([^)]*))?\)$")
NUMBERED_ROW = re.compile(r"^(\d+(?:\.\d+)*)\s+(.*)$")
RANGE_ROW = re.compile(r"^\d+(?:\.\d+)* through \d+(?:\.\d+)*$")
HEADING = re.compile(r"^(Table|Chapter|Clause) (\d+):\s*(.*)$")
EN_RELEASE = re.compile(r"EN 301 549.*?V(\d+\.\d+\.\d+) \((\d{4}-\d{2})\)")
ALSO_LINE = re.compile(r"^(\d+(?:\.\d+)*(?:\s+and\s+\d+(?:\.\d+)*)*)\s*((?:\([^()]*\)?\s*)*)(?:[–-]\s*(.+))?$")
NO = ("does not apply", "not required")
PREFIX = {"WCAG": "wcag", "Revised Section 508": "508", "EN 301 549": "en"}
KIND = {"WCAG": "level", "Revised Section 508": "chapter", "EN 301 549": "clause"}
CHUNK = 400
# The standards read in: the family, the id prefix, the file of the newest release, the key its provisions are under,
# the Standard that file is the text of, and each earlier release as (Standard, file, property for a differing text).
READ_IN = [
    ("Revised Section 508", "508", "section-508-provisions.json", "provisions", "section-508", []),
    ("EN 301 549", "en", "en-301-549-v3.2.1-clauses.json", "clauses", "en-301-549-v3.2.1",
     [("en-301-549-v3.1.1", "en-301-549-v3.1.1-clauses.json", "provision_text_v3_1_1")]),
]
NOTE_LINE = re.compile(r"^(NOTE|EXAMPLE)( \d+)?:")


def slug(text):
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")


def flat(text):
    return " ".join(text.split())


def order(number):
    """A number as a sort key: '11.5.2.3' after '11.5.2' and before '11.10'."""
    return [int(part) for part in re.findall(r"\d+", number.split(" through ")[0])]


def cells_of(row):
    """The row's cells, with a merged cell counted once."""
    out = []
    for cell in row.cells:
        if not out or cell._tc is not out[-1]._tc:
            out.append(cell)
    return [cell.text.strip() for cell in out]


def standards_of(row_name):
    """The Standard nodes one row of the Applicable Standards/Guidelines table names. An EN 301 549 row can name two releases."""
    match = re.match(r"^Web Content Accessibility Guidelines (\d\.\d)$", row_name)
    if match:
        return [{"id": f"wcag-{match.group(1)}", "name": row_name, "family": "WCAG", "version": match.group(1), "has_levels": True}]
    if row_name.startswith("Revised Section 508"):
        return [{"id": "section-508", "name": row_name, "family": "Revised Section 508", "has_levels": False}]
    if row_name.startswith("EN 301 549"):
        found = [{"id": f"en-301-549-v{m.group(1)}", "name": f"EN 301 549 V{m.group(1)} ({m.group(2)})", "family": "EN 301 549",
                  "version": f"V{m.group(1)} ({m.group(2)})", "has_levels": False} for m in EN_RELEASE.finditer(row_name)]
        if found:
            return found
    raise SystemExit(f"Unknown standard in a template: {row_name!r}")


def wcag_versions(tag, first_cell):
    if "obsolete and removed" in first_cell:
        return ["2.0", "2.1"]
    if tag == "2.1 and 2.2":
        return ["2.1", "2.2"]
    if tag == "2.2 only":
        return ["2.2"]
    if tag == "2.1 only":
        return ["2.1"]
    return ["2.0", "2.1", "2.2"]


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


def provision_kind(title, text):
    """What the standard's own text makes of a provision. The schema describes each value."""
    if not text:
        return "void" if title.strip().lower() == "void" else "group"
    if text.startswith("[Reserved]"):
        return "reserved"
    if "(informative)" in title.lower():
        return "informative"
    own = " ".join(line for line in text.split("\n") if not NOTE_LINE.match(line))
    if re.search(r"\bshall\b", own):
        return "requirement"
    if re.search(r"\bshould\b", own):
        return "recommendation"
    return "statement"


def held_file(name):
    with open(os.path.join(HERE, name), encoding="utf-8") as f:
        return json.load(f)


def read_in(c):
    """Lay the standards' own provisions over the catalog: add the ones no template prints, and give each its title, text and kind."""
    c["from_standard"], c["not_in_standard"], c["supports"] = [], [], []
    c["defined"], c["uses"] = [], []
    for family, prefix, name, key, standard, earlier in READ_IN:
        newest = held_file(name)
        provisions = newest[key]
        defined = [{"id": f"term:{prefix}:{slug(term)}", "term": term, "definition": text, "family": family, "standard": standard}
                   for term, text in newest.get("definitions", {}).items()]
        c["defined"] += defined
        for chapter, row in newest.get("scoping", {}).items():
            category = c["categories"][f"508-ch{chapter}"]
            category["scoping_provision"], category["scoping_text"] = row["provision"], row["text"]
            if row.get("rulemaking_discussion"):
                category["rulemaking_discussion"] = row["rulemaking_discussion"]
        c["standards"][standard]["source"] = newest["source"]
        before = []
        for earlier_standard, earlier_name, prop in earlier:
            held = held_file(earlier_name)
            c["standards"][earlier_standard]["source"] = held["source"]
            before.append((held[key], prop))
        for number, row in provisions.items():
            if family == "EN 301 549" and "." not in number:
                continue   # a whole clause, such as 11 Software, is the category
            cid = f"{prefix}:{number}"
            home = f"508-ch{row['chapter']}" if family == "Revised Section 508" else f"en-clause-{row['clause']}"
            if home not in c["categories"]:
                raise SystemExit(f"No category for {cid}")
            criterion = c["criteria"].get(cid)
            if criterion is None:
                criterion = c["criteria"][cid] = {"id": cid, "number": number, "name": row["title"]}
                c["home"][cid] = home
                c["from_standard"].append(cid)
            elif c["home"][cid] != home:
                raise SystemExit(f"{cid} is in {c['home'][cid]} in the templates and in {home} in the standard")
            elif criterion["name"] == number:
                criterion["name"] = row["title"]   # named by an 'Also applies to' line only, so it had no name
            criterion["standard_title"] = row["title"]
            criterion["provision_kind"] = provision_kind(row["title"], row.get("text"))
            if row.get("text"):
                criterion["provision_text"] = row["text"]
            for prop in ("conformance_test", "rulemaking_discussion"):
                if row.get(prop):
                    criterion[prop] = row[prop]
            for statement, relationship in row.get("supports", {}).items():
                c["supports"].append({"source": cid, "target": f"{prefix}:{statement}", "relationship": relationship})
            for held, prop in before:
                if number in held and held[number].get("text") and held[number]["text"] != row.get("text"):
                    criterion[prop] = held[number]["text"]
        # A provision uses a term when its text holds the term's words, whole, in any case, singular or plural.
        for term in defined:
            words = re.sub(r"\s*\([^)]*\)", "", term["term"])   # 'Assistive Technology (AT)' is matched as 'assistive technology'
            pattern = re.compile(r"\b" + re.escape(words).replace(r"\ ", r"\s+") + r"(s|es)?\b", re.I)
            c["uses"] += [{"source": cid, "target": term["id"]} for cid, criterion in c["criteria"].items()
                          if cid.startswith(prefix + ":") and pattern.search(criterion.get("provision_text", ""))]
        for cid, criterion in c["criteria"].items():
            if cid.startswith(prefix + ":") and "provision_kind" not in criterion:
                criterion["provision_kind"] = "range" if RANGE_ROW.match(criterion["number"]) else "not_in_standard"
                if criterion["provision_kind"] == "not_in_standard":
                    c["not_in_standard"].append(cid)


def read_row(cells, family, heading, position, wcag):
    """One row of a template: the criterion it is for, and what this template prints in the row."""
    lines = [flat(line) for line in cells[0].split("\n") if line.strip()]
    answer_lines = [flat(line) for line in cells[1].split("\n") if line.strip()]
    remark_lines = [flat(line) for line in cells[2].split("\n") if line.strip()]
    components = [COMPONENTS[COMPONENT_LINE.match(line).group(1)] for line in answer_lines if COMPONENT_LINE.match(line)]
    answer = "\n".join(line for line in answer_lines if not COMPONENT_LINE.match(line))
    remark = "\n".join(line for line in remark_lines if not COMPONENT_LINE.match(line))
    printed = {"template_text": "\n".join(lines), "position": position, "row_kind": row_kind(answer)}
    if family == "WCAG":
        match = WCAG_ROW.match(lines[0])
        if not match:
            raise SystemExit(f"Unreadable row in {heading}: {cells[0]!r}")
        number, name, level, tag = match.groups()
        if number not in wcag:
            raise SystemExit(f"{number} is not in wcag-2.2-criteria.json")
        criterion = {"id": f"wcag:{number}", "number": number, "name": name, "level": level,
                     "wcag_versions": wcag_versions(tag, cells[0])}
        # The description is the standard's text, not the template's.
        if wcag[number].get("description"):
            criterion["description"] = wcag[number]["description"]
        if wcag[number].get("notes"):
            criterion["notes"] = wcag[number]["notes"]
    else:
        match = NUMBERED_ROW.match(lines[0])
        if RANGE_ROW.match(lines[0]) or not match:
            number, name = lines[0], lines[0]   # a row such as '10.1.1.1 through 10.4.1.3'
        else:
            number, name = match.groups()
        criterion = {"id": f"{PREFIX[family]}:{number}", "number": number, "name": name}
    if lines[1:]:
        printed["template_note"] = "\n".join(lines[1:])
    # What the template itself prints in the row is the template's, never a vendor's answer.
    if answer:
        printed["instruction" if printed["row_kind"] != "response" else "template_answer"] = answer
    if remark:
        printed["template_remark"] = remark
    if components:
        printed["components"] = components
    return criterion, printed


def also_applies(note):
    """The 'Also applies to' lines of one WCAG row, as (family, number, contexts, applies, note)."""
    family, out = None, []
    for line in (note or "").split("\n"):
        if line.startswith("EN 301 549"):
            family = "EN 301 549"
        elif line.startswith("Revised Section 508"):
            family = "Revised Section 508"
        elif family and ALSO_LINE.match(line):
            numbers, contexts, after = ALSO_LINE.match(line).groups()
            after = (after or "").strip() or None
            applies = not (after and after.lower() in NO)
            for number in re.findall(r"\d+(?:\.\d+)*", numbers):
                out.append((family, number, [c.strip() for c in re.findall(r"\(([^()]+)\)?", contexts or "")],
                            applies, after if applies else None))
    return out


def read_template(path, wcag):
    """One template: its edition, terms, standards rows, and categories with their rows."""
    doc = Document(path)
    paras = [p.text.strip() for p in doc.paragraphs]
    start = next(i for i, p in enumerate(paras) if p.endswith("Accessibility Conformance Report") and "[" in p)
    definitions = {}
    for p in paras[start:]:
        for term in TERMS:
            if p.startswith(term + ":"):
                definitions[term] = p[len(term) + 1:].strip()

    standards, categories, section, family, heading, on = [], [], None, None, None, False
    notes, open_notes = [], False   # the paragraphs between a report heading and its first category heading
    for element in doc.element.body.iterchildren():
        if element.tag.endswith("}p"):
            text = flat(Paragraph(element, doc).text)
            if text.endswith("Accessibility Conformance Report") and "[" in text:
                on = True
            elif on and re.match(r"^WCAG 2\.\w Report$", text):
                section, family, open_notes = text, "WCAG", True
            elif on and text in ("Revised Section 508 Report", "EN 301 549 Report"):
                section, family, open_notes = text, text[:-len(" Report")], True
            elif on and section and HEADING.match(text):
                open_notes = False
                word, n, title = HEADING.match(text).groups()
                level = re.search(r"Level (A+)$", text).group(1) if word == "Table" else None
                # The category goes by the report section. Older templates head the EN 301 549 clauses 'Chapter', as 508 does.
                heading = {"id": {"WCAG": f"wcag-{(level or '').lower()}", "Revised Section 508": f"508-ch{n}",
                                  "EN 301 549": f"en-clause-{n}"}[family],
                           "family": family, "kind": KIND[family], "level": level, "number": int(n), "title": title,
                           "heading": text, "report_section": section, "rows": []}
                categories.append(heading)   # a heading with no rows under it, such as Clause 9, is still a category of the template
            elif on and open_notes and text and text != "Notes:":
                # 'Note: ...' is a note of its own. Any other paragraph and the list under it make up one coverage note.
                if text.startswith("Note:") or not notes or notes[-1]["heading"] != section or notes[-1]["kind"] != "coverage":
                    notes.append({"heading": section, "kind": "scope" if text.startswith("Note:") else "coverage", "text": text})
                else:
                    notes[-1]["text"] += "\n" + text
        elif element.tag.endswith("}tbl") and on:
            open_notes = False
            rows = Table(element, doc).rows
            first = cells_of(rows[0])
            if first[0].startswith("Standard/Guideline"):
                standards = [flat(cells_of(row)[0]) for row in rows[1:]]
            elif first[0] == "Criteria" and heading is not None and not heading["rows"]:
                heading["rows"] = [read_row(cells_of(row), heading["family"], heading["heading"], position, wcag)
                                   for position, row in enumerate(rows[1:], start=1)]

    name = paras[start + 1]
    version = re.search(r"Version\s+([\w.]+)\)", paras[start + 2]).group(1)
    return {"edition": {"id": f"{EDITIONS[name]}-{version}", "code": EDITIONS[name], "name": name, "template_version": version},
            "terms": definitions, "standards": standards, "categories": categories, "notes": notes}


def category_name(category):
    if category["family"] == "WCAG":
        return f"Level {category['level']}"
    word = "Chapter" if category["family"] == "Revised Section 508" else "Clause"
    return f"{word} {category['number']}: {category['title']}"


def catalog(folder):
    """Every template in the folder, merged: each standard, category and criterion once, and what each edition prints."""
    with open(os.path.join(HERE, "wcag-2.2-criteria.json"), encoding="utf-8") as f:
        wcag = json.load(f)["criteria"]
    templates = [read_template(path, wcag) for path in sorted(glob.glob(os.path.join(folder, "*.docx")))]
    templates.sort(key=lambda t: (VERSIONS.index(t["edition"]["template_version"]), list(EDITIONS.values()).index(t["edition"]["code"])))
    ids = [t["edition"]["id"] for t in templates]
    if len(set(ids)) != len(ids):
        raise SystemExit(f"Two templates are the same edition and version: {sorted(i for i in ids if ids.count(i) > 1)}")

    c = {"editions": [], "standards": {}, "lists": [], "categories": {}, "in_category": [], "criteria": {}, "home": {},
         "in_criterion": [], "also": {}, "terms": {}, "defines": [], "notes": {}, "in_note": []}
    for t in templates:                      # oldest first, so a later template's wording replaces an earlier one's on a node
        edition = t["edition"]["id"]
        c["editions"].append(t["edition"])
        c["terms"].update(t["terms"])
        c["defines"] += [{"edition": edition, "term": slug(term), "text": text} for term, text in t["terms"].items()]
        for position, note in enumerate(t["notes"], start=1):   # a note worded the same in two templates is one node
            held = c["notes"].setdefault((note["heading"], note["kind"], note["text"]),
                                         {"id": f"note:{note['kind']}:{len(c['notes']) + 1}", **note})
            c["in_note"].append({"edition": edition, "note": held["id"], "position": position})
        for row_name in t["standards"]:
            for standard in standards_of(row_name):
                c["standards"][standard["id"]] = standard
                c["lists"].append({"edition": edition, "standard": standard["id"], "row_name": row_name})
        for position, category in enumerate(t["categories"], start=1):
            held = c["categories"].setdefault(category["id"], {"id": category["id"], "kind": category["kind"], "family": category["family"]})
            held["name"] = category_name(category)
            if category["level"]:
                held["level"] = category["level"]
            c["in_category"].append({"edition": edition, "category": category["id"],
                                     "props": {"heading": category["heading"], "report_section": category["report_section"], "position": position}})
            for criterion, printed in category["rows"]:
                before = c["criteria"].get(criterion["id"])
                if before and before["name"] != criterion["name"]:
                    raise SystemExit(f"{criterion['id']} has two names: {before['name']!r} and {criterion['name']!r}")
                if c["home"].setdefault(criterion["id"], category["id"]) != category["id"]:
                    raise SystemExit(f"{criterion['id']} is in two categories")
                if before and "wcag_versions" in before:
                    criterion["wcag_versions"] = sorted(set(before["wcag_versions"]) | set(criterion["wcag_versions"]))
                c["criteria"][criterion["id"]] = criterion
                c["in_criterion"].append({"edition": edition, "criterion": criterion["id"], "props": printed})
                if category["family"] == "WCAG":
                    for family, number, contexts, applies, note in also_applies(printed.get("template_note")):
                        key = (criterion["id"], f"{PREFIX[family]}:{number}", tuple(contexts), applies, note)
                        c["also"].setdefault(key, []).append(edition)

    # A clause an 'Also applies to' line names that no template prints as a row goes in the catalog under its own category.
    c["added"] = []
    for (source, target, _, _, _) in c["also"]:
        if target not in c["criteria"]:
            family, number = ("Revised Section 508", target[4:]) if target.startswith("508:") else ("EN 301 549", target[3:])
            first = int(number.split(".")[0])
            home = f"508-ch{first // 100}" if family == "Revised Section 508" else f"en-clause-{first}"
            if home not in c["categories"]:
                raise SystemExit(f"No category for {target}, named by {source}")
            # An EN 301 549 clause of this kind restates the WCAG criterion, so it takes its name. A Section 508
            # provision named this way covers many criteria, and the templates print no name for it.
            name = c["criteria"][source]["name"] if family == "EN 301 549" else number
            c["criteria"][target] = {"id": target, "number": number, "name": name}
            c["home"][target] = home
            c["added"].append(target)

    c["standards"]["wcag-2.2"]["source"] = held_file("wcag-2.2-criteria.json")["source"]
    read_in(c)
    c["corresponds"] = []
    for pair in held_file("section-508-en-301-549-crosswalk.json")["pairs"]:
        source, target = f"508:{pair['section_508']}", f"en:{pair['en_301_549']}"
        for cid in (source, target):
            if cid not in c["criteria"]:
                raise SystemExit(f"The crosswalk names {cid}, which the catalog does not hold")
        c["corresponds"].append({"source": source, "target": target,
                                 "props": {k: pair[k] for k in ("closeness", "basis", "note") if k in pair}})

    for category_id in c["categories"]:
        rows = sorted((cid for cid, home in c["home"].items() if home == category_id), key=lambda cid: order(c["criteria"][cid]["number"]))
        for position, cid in enumerate(rows, start=1):
            c["criteria"][cid]["position"] = position
    families = list(PREFIX)
    ordered = sorted(c["categories"].values(), key=lambda k: (families.index(k["family"]), order(k["id"]), k["id"]))
    for position, category in enumerate(ordered, start=1):
        category["position"] = position
    groups, c["under"], c["headed"], c["members"] = subcategories(c)
    by_number = sorted(groups.items(), key=lambda item: (families.index(item[1]["family"]), order(c["criteria"][item[0]]["number"])))
    for position, (_, group) in enumerate(by_number, start=len(ordered) + 1):
        group["position"] = position
    c["groups"] = [group for _, group in by_number]
    return c


def subcategories(c):
    """A category for each provision that only groups others, under its chapter or clause, with the criteria numbered under it."""
    parent = {row["child"]: row["parent"] for row in parents(c["criteria"])}
    groups = {cid: {"id": f"{cid.split(':')[0]}-{row['number']}", "kind": "group", "name": f"{row['number']} {row['name']}",
                    "family": c["categories"][c["home"][cid]]["family"]}
              for cid, row in c["criteria"].items() if row.get("provision_kind") == "group"}

    def group_above(cid):
        while cid in parent:
            cid = parent[cid]
            if cid in groups:
                return cid
        return None

    under = [{"child": group["id"], "parent": groups[group_above(cid)]["id"] if group_above(cid) else c["home"][cid]}
             for cid, group in groups.items()]
    headed = [{"category": group["id"], "criterion": cid} for cid, group in groups.items()]
    members = [{"criterion": cid, "category": groups[group_above(cid)]["id"]} for cid in c["criteria"] if group_above(cid)]
    return groups, under, headed, members


def parents(criteria):
    """Each criterion's heading: the criterion of the same standard whose number is the longest leading part of its own."""
    held = {(cid.split(":")[0], row["number"]): cid for cid, row in criteria.items()}
    out = []
    for cid, row in criteria.items():
        parts = row["number"].split(".")
        for size in range(len(parts) - 1, 0, -1):
            parent = held.get((cid.split(":")[0], ".".join(parts[:size])))
            if parent and parent != cid:
                out.append({"child": cid, "parent": parent})
                break
    return out


def build(folder, db):
    c = catalog(folder)
    with open(os.path.join(HERE, "schema.json"), encoding="utf-8") as f:
        constraints = acr_graph.set_schema(db, f.read())
    run = acr_graph.run

    def each(statement, rows, **more):
        for at in range(0, len(rows), CHUNK):
            run(db, statement, {"rows": rows[at:at + CHUNK], **more})

    each("UNWIND $p.rows AS row CREATE (e:Template) SET e = row", c["editions"])
    each("UNWIND $p.rows AS row CREATE (s:Standard) SET s = row", list(c["standards"].values()))
    each("UNWIND $p.rows AS row CREATE (t:ConformanceTerm) SET t = row",
         [{"id": slug(t), "name": t, "in_template": True, "family": "template", "definition": c["terms"][t],
           **({"allowed_levels": ["AAA"]} if t == "Not Evaluated" else {})} for t in TERMS if t in c["terms"]])
    each("""UNWIND $p.rows AS row MATCH (e:Template {id: row.edition}), (t:ConformanceTerm {id: row.term})
            CREATE (e)-[:DEFINES_TERM {template_text: row.text}]->(t)""", c["defines"])
    each("UNWIND $p.rows AS row CREATE (n:TemplateNote) SET n = row", list(c["notes"].values()))
    each("""UNWIND $p.rows AS row MATCH (e:Template {id: row.edition}), (n:TemplateNote {id: row.note})
            CREATE (e)-[:INCLUDES_NOTE {position: row.position}]->(n)""", c["in_note"])
    each("UNWIND $p.rows AS row CREATE (k:Component) SET k = row", [{"id": i, "name": n} for n, i in COMPONENTS.items()])
    each("""UNWIND $p.rows AS row MATCH (e:Template {id: row.edition}), (s:Standard {id: row.standard})
            CREATE (e)-[:LISTS_STANDARD {row_name: row.row_name}]->(s)""", c["lists"])
    each("UNWIND $p.rows AS row CREATE (k:ConformanceCategory) SET k = row", list(c["categories"].values()))
    each("UNWIND $p.rows AS row CREATE (k:ConformanceCategory) SET k = row", c["groups"])
    run(db, "MATCH (k:ConformanceCategory), (s:Standard) WHERE s.family = k.family CREATE (k)-[:CATEGORY_OF]->(s)")
    each("""UNWIND $p.rows AS row MATCH (k:ConformanceCategory {id: row.child}), (p:ConformanceCategory {id: row.parent})
            CREATE (k)-[:SUBCATEGORY_OF]->(p)""", c["under"])
    each("""UNWIND $p.rows AS row MATCH (e:Template {id: row.edition}), (k:ConformanceCategory {id: row.category})
            CREATE (e)-[i:INCLUDES_CATEGORY]->(k) SET i = row.props""", c["in_category"])
    each("""UNWIND $p.rows AS row MATCH (k:ConformanceCategory {id: row.home})
            CREATE (k)-[:HAS_CRITERION]->(c:Criterion) SET c = row.props""",
         [{"home": c["home"][cid], "props": props} for cid, props in c["criteria"].items()])
    each("""UNWIND $p.rows AS row MATCH (e:Template {id: row.edition}), (c:Criterion {id: row.criterion})
            CREATE (e)-[i:INCLUDES_CRITERION]->(c) SET i = row.props""", c["in_criterion"])
    each("""UNWIND $p.rows AS row MATCH (c:Criterion {id: row.child}), (h:Criterion {id: row.parent})
            CREATE (c)-[:CHILD_OF]->(h)""", parents(c["criteria"]))
    each("""UNWIND $p.rows AS row MATCH (k:ConformanceCategory {id: row.category}), (c:Criterion {id: row.criterion})
            CREATE (k)-[:HEADED_BY]->(c)""", c["headed"])
    each("""UNWIND $p.rows AS row MATCH (c:Criterion {id: row.criterion}), (k:ConformanceCategory {id: row.category})
            CREATE (c)-[:IN_SUBCATEGORY]->(k)""", c["members"])
    each("""UNWIND $p.rows AS row MATCH (c:Criterion {id: row.source}), (t:Criterion {id: row.target})
            CREATE (c)-[:SUPPORTS_STATEMENT {relationship: row.relationship}]->(t)""", c["supports"])
    each("""UNWIND $p.rows AS row MATCH (c:Criterion {id: row.source}), (t:Criterion {id: row.target})
            CREATE (c)-[k:CORRESPONDS_TO]->(t) SET k = row.props""", c["corresponds"])
    each("""UNWIND $p.rows AS row MATCH (s:Standard {id: row.standard})
            CREATE (t:DefinedTerm {id: row.id, term: row.term, definition: row.definition, family: row.family})-[:DEFINED_IN]->(s)""",
         c["defined"])
    each("""UNWIND $p.rows AS row MATCH (c:Criterion {id: row.source}), (t:DefinedTerm {id: row.target})
            CREATE (c)-[:USES_TERM]->(t)""", c["uses"])
    each("""UNWIND $p.rows AS row MATCH (c:Criterion {id: row.source}), (t:Criterion {id: row.target})
            CREATE (c)-[a:ALSO_APPLIES_TO]->(t) SET a = row.props""",
         [{"source": source, "target": target,
           "props": {"contexts": list(contexts), "applies": applies, "editions": editions, **({"note": note} if note else {})}}
          for (source, target, contexts, applies, note), editions in c["also"].items()])

    # The empty report. It is attached to nothing in the catalog: every criterion starts unclaimed.
    run(db, """
        CREATE (r:Report {id: 'stub', read_status: 'stub'})
        CREATE (r)-[:ISSUED_BY]->(v:ProductOwner {id: 'stub:vendor'})
        CREATE (r)-[:DESCRIBES]->(d:ProductName {id: 'stub:product'})
        CREATE (v)-[:PRODUCES]->(d)""")
    acr_graph.checkpoint(db)
    counts = run(db, "MATCH (n) RETURN labels(n)[0] AS label, count(*) AS n ORDER BY label")
    edges = run(db, "MATCH ()-[r]->() RETURN type(r) AS type, count(*) AS n ORDER BY type")
    return constraints, counts, edges, c


if __name__ == "__main__":
    folder, db = sys.argv[1], sys.argv[2]
    if os.path.exists(db):
        raise SystemExit(f"{db} exists. Remove it first.")
    constraints, counts, edges, c = build(folder, db)
    print(f"{db}: {constraints} constraints, {len(c['editions'])} templates")
    for row in counts + edges:
        print(f"  {row.get('label') or row.get('type')}: {row['n']}")
    print(f"  criteria no template prints as a row: {len(c['added']) + len(c['from_standard'])}, "
          f"of which {len(c['from_standard'])} come from the standards alone")
    print(f"  numbers a template prints that the standard does not hold: {sorted(c['not_in_standard'])}")
    kinds = acr_graph.run(db, "MATCH (c:Criterion) WHERE c.provision_kind IS NOT NULL RETURN c.provision_kind AS kind, count(*) AS n ORDER BY n DESC")
    print("  provision kinds: " + ", ".join(f"{row['kind']} {row['n']}" for row in kinds))
