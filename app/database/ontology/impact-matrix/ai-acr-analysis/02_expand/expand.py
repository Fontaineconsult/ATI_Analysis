"""Stage 02: connect what stage 01 recorded.

    python expand.py path/to/acr.pdf

Stage 01 records the document one printed item at a time. This stage reads the
whole record and writes the connections between its items. It reads the graph
file, never the document.

This first pass makes the connections the document itself points at:

1. A remark names a view of the sample.
2. A remark points the reader to other criteria.
3. The note under a heading answers for every criterion of the heading.
4. The standards table says a level or a standard is not part of the report.
5. A coverage note says the results also document another standard, so each
   result is carried to the criteria its 'Also applies to' line names.

The third is a judgement, made by a model in one request. The others are text
matches made by code. Everything written carries a
'basis', so it is never taken for something the document states.

The stage can be run again. It first removes what it wrote before.
"""
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
CORE = HERE.parent
RL_FILES = CORE / "rl_files"
for folder in (CORE, HERE):
    if str(folder) not in sys.path:
        sys.path.insert(0, str(folder))

import acr_graph  # noqa: E402
import ai_controller  # noqa: E402
import prompts  # noqa: E402
import queries  # noqa: E402
import run_log  # noqa: E402
import terms  # noqa: E402
import expand_writes as writes  # noqa: E402

STAGE = "02_expand"
QUOTED = re.compile(r"[\"“”]([^\"“”]{2,160})[\"“”]")
NUMBER = r"(?:\d+\.\d+\.\d+(?:\.\d+)*|\d{3}\.\d+(?:\.\d+)*)"       # a criterion number: 1.4.3, 11.5.2.17, 502.3.1
RANGE = re.compile(rf"({NUMBER})\s+(?:through|to|thru)\s+({NUMBER})", re.IGNORECASE)
STATEMENT_KINDS = terms.values("SectionStatement.kind")   # the schema's list. The prompt is told the same list.
NO_STATEMENT = "none"                                      # the model's answer for a note that states nothing of the group. It is not stored.
RESOLVED = terms.value("SectionStatement.basis", "resolved")
INFERRED = terms.value("SectionStatement.basis", "inferred")
MODEL = terms.value("SectionStatement.made_by", "model")
PROGRAM = terms.value("SectionStatement.made_by", "program")
HEADING_NOTE = terms.value("SectionStatement.source", "heading_note")
STANDARDS_TABLE = terms.value("SectionStatement.source", "standards_table")
NOT_INCLUDED = terms.value("SectionStatement.kind", "not_included")
EXTENTS = terms.values("SectionStatement.extent")
WHOLE_GROUP = terms.value("SectionStatement.extent", "whole_group")
HEADING_ROW = terms.value("INCLUDES_CRITERION.row_kind", "heading")
RESPONSE_ROW = terms.value("INCLUDES_CRITERION.row_kind", "response")
WCAG_LEVELS = terms.values("COVERS.highest_level_named")   # lowest first
LEVELS = ("level_a", "level_aa", "level_aaa")              # the properties of a standards row that hold a level's Yes or No
READ_TO_THE_END = (terms.value("Report.read_status", "parsed"), terms.value("Report.read_status", "parsed_with_gaps"))
STATEMENTS_SCHEMA = {
    "type": "object",
    "properties": {"statements": {"type": "array", "items": {
        "type": "object",
        "properties": {"heading": {"type": "string"}, "kind": {"type": "string", "enum": STATEMENT_KINDS + [NO_STATEMENT]},
                       "extent": {"type": "string", "enum": EXTENTS}, "table_removed": {"type": "boolean"}, "quote": {"type": "string"}, "reason": {"type": "string"}},
        "required": ["heading", "kind", "extent", "table_removed", "quote", "reason"], "additionalProperties": False}}},
    "required": ["statements"], "additionalProperties": False,
}
UNITS_SCHEMA = {
    "type": "object",
    "properties": {"picks": {"type": "array", "items": {
        "type": "object",
        "properties": {"heading": {"type": "string"}, "units": {"type": "array", "items": {"type": "string"}},
                       "excepted": {"type": "array", "items": {"type": "string"}}, "reason": {"type": "string"}},
        "required": ["heading", "units", "excepted", "reason"], "additionalProperties": False}}},
    "required": ["picks"], "additionalProperties": False,
}
PRINTED_NUMBER = r"\d+(?:\.\d+)*"                             # any number a note prints: 5.2, 5.1.3.1, 402
PRINTED_RANGE = re.compile(rf"({PRINTED_NUMBER})\s*(?:through|to|thru|-|–)\s*({PRINTED_NUMBER})", re.IGNORECASE)
SMALL_WORDS = {"with", "from", "that", "this", "into", "than"}
FAMILIES = {"EN 301 549": "en-clause-", "Revised Section 508": "508-ch"}


def _words(text):
    """Text with everything but letters and digits taken out."""
    return re.sub(r"[^a-z0-9]+", "", (text or "").lower())


def _around(text, start, end, reach=60):
    """The words around one place in a text, for a quote."""
    return " ".join(text[max(0, start - reach):end + reach].split())


# ---- 1. a remark names a view ----------------------------------------------

def view_mentions(results, views):
    """A view is named when the remark prints its name in quotation marks.

    The same name is 'resolved'. A quoted name that is the start of exactly one
    view's name, or the other way round, is 'inferred': "Download" for
    'Download Revel App'. A name with no quotation marks is not matched,
    because many views have everyday names such as 'Search' and 'Help'.
    """
    rows = []
    for result in results:
        for quoted in dict.fromkeys(QUOTED.findall(result["remarks_text"] or "")):
            key = _words(quoted)
            same = [v for v in views if _words(v["printed_text"]) == key]
            near = [v for v in views if len(key) >= 6 and (_words(v["printed_text"]).startswith(key) or key.startswith(_words(v["printed_text"])))
                    and len(_words(v["printed_text"])) >= 6]
            found = same[:1] or (near if len(near) == 1 else [])
            for view in found:
                rows.append({"result_id": result["result_id"], "view_id": view["view_id"], "quote": quoted.strip(),
                             "basis": RESOLVED if same else INFERRED})
    return rows


# ---- 2. a remark points to other criteria ----------------------------------

def _between(first, last, by_number):
    """The numbers from first to last that share all but their last part: '11.5.2.5 through 11.5.2.17'."""
    a, b = first.split("."), last.split(".")
    if a[:-1] != b[:-1] or not (a[-1].isdigit() and b[-1].isdigit()):
        return [n for n in (first, last) if n in by_number]
    return [n for n in (".".join(a[:-1] + [str(i)]) for i in range(int(a[-1]), int(b[-1]) + 1)) if n in by_number]


def references(results, criteria):
    """A remark points to a criterion when it prints the criterion's number outside quotation marks.

    A row that keeps the template's own pointer in its conformance cell, such as 'See 5.1.3 through 5.1.6', points
    to those criteria too.

    A number that two standards use is left out, because the remark does not say which is meant.
    """
    by_number = {}
    for criterion in criteria:
        by_number.setdefault(criterion["number"], []).append(criterion["criterion_id"])
    rows, seen = [], set()
    for result in results:
        text = QUOTED.sub(" ", " ".join(part for part in (result["remarks_text"], result.get("template_row_text")) if part))
        found = []
        for match in RANGE.finditer(text):
            found += [(n, _around(text, match.start(), match.end())) for n in _between(match.group(1), match.group(2), by_number)]
        found += [(m.group(0), _around(text, m.start(), m.end())) for m in re.finditer(NUMBER, text)]
        for number, quote in found:
            ids = by_number.get(number, [])
            key = (result["result_id"], ids[0] if ids else None)
            if len(ids) == 1 and ids[0] != result["criterion_id"] and key not in seen:
                seen.add(key)
                rows.append({"result_id": result["result_id"], "criterion_id": ids[0], "quote": quote, "basis": RESOLVED})
    return rows


# ---- 3. a heading's note answers for its criteria --------------------------

def _under(number, group):
    """True when a criterion's number is under a group's number: 5.1.3.1 is under 5.1, and 5.10 is not."""
    return number.startswith(group + ".")


def units(template_rows, categories):
    """The provisions a note under a heading can name, as (groups, criteria), each a list of {'criterion_id', 'number', 'name'}.

    A group is a heading row of the template with at least one row that takes an answer numbered under it. A
    criterion is a row that takes an answer. Both are the rows of the categories the heading presents.
    """
    rows = [row for row in template_rows if row["category_id"] in categories]
    unit = lambda row: {"criterion_id": row["criterion_id"], "number": row["number"], "name": row["name"]}  # noqa: E731
    criteria = [unit(row) for row in rows if row["row_kind"] == RESPONSE_ROW]
    heads = [unit(row) for row in rows if row["row_kind"] == HEADING_ROW and any(_under(c["number"], row["number"]) for c in criteria)]
    return heads, criteria


def _stem(word):
    """A word cut down so that 'tools' meets 'tool' and 'activation' meets 'activated'."""
    return word.rstrip("s")[:6]


def _holds_name(note, name):
    """True when the note holds every word of a provision's name, small words aside."""
    held = {_stem(word) for word in re.findall(r"[a-z]+", note.lower())}
    wanted = [word for word in re.findall(r"[a-z]+", name.lower()) if len(word) > 3 and word not in SMALL_WORDS]
    return bool(wanted) and all(_stem(word) in held for word in wanted)


def _printed(note, numbers):
    """The numbers among `numbers` that the note prints, alone or inside a range such as '5.2 through 5.9'."""
    found = {n.strip(".") for n in re.findall(PRINTED_NUMBER, note)}
    for match in PRINTED_RANGE.finditer(note):
        found.update(_between(match.group(1), match.group(2), numbers))
    return found & set(numbers)


def names_any(note, heads, criteria):
    """True when the note prints the number of a provision on offer or holds the words of its name."""
    numbers = [u["number"] for u in heads + criteria]
    return bool(_printed(note, numbers)) or any(_holds_name(note, u["name"]) for u in heads + criteria)


def named(note, picked, excepted, heads, criteria, whole=False):
    """Check the provisions the model says a note names. Returns (provision rows, {criterion id: basis}).

    With `whole`, the note speaks to its whole category. Every criterion is covered as 'resolved' but those under
    an excepted provision, and `picked` is not read.

    A statement answers for a criterion only when its words name a provision that contains the criterion. A pick is
    kept when the note prints the provision's number, or a number it is under, which is 'resolved'. It is also kept
    when the note holds the words of its name, which is 'inferred'. Any other pick is dropped: the note may imply the
    provision, and it does not name it. A kept group covers the criteria under it and a kept criterion covers itself,
    less the criteria under an excepted provision. An exception is checked the same way.
    """
    by_number = {u["number"]: u for u in heads + criteria}
    printed = _printed(note, by_number)

    def basis(number):
        unit = by_number.get(number)
        if not unit:
            return None
        if number in printed or any(_under(number, p) for p in printed):
            return RESOLVED
        return INFERRED if _holds_name(note, unit["name"]) else None

    def reach(number):
        return [c for c in criteria if c["number"] == number or _under(c["number"], number)]

    kept = {n: basis(n) for n in dict.fromkeys(x.strip() for x in picked) if basis(n)}
    out = {n: basis(n) for n in dict.fromkeys(x.strip() for x in excepted) if basis(n)}
    removed = {c["criterion_id"] for n in out for c in reach(n)}
    if whole:
        kept = {}
    covered = {c["criterion_id"]: RESOLVED for c in criteria if whole and c["criterion_id"] not in removed}
    for number, how in kept.items():
        for c in reach(number):
            if c["criterion_id"] not in removed and covered.get(c["criterion_id"]) != RESOLVED:
                covered[c["criterion_id"]] = how
    rows = ([{"criterion_id": by_number[n]["criterion_id"], "basis": how, "excepted": False} for n, how in kept.items()]
            + [{"criterion_id": by_number[n]["criterion_id"], "basis": how, "excepted": True} for n, how in out.items() if n not in kept])
    return rows, covered


def name_provisions(entries):
    """Ask the model, once, which provisions each note about part of a group names. Returns (the answer, {heading: pick}).

    An entry is {'heading', 'extent', 'note', 'quote', 'groups', 'criteria'}. The picks are not yet checked. named() checks them.
    """
    listing = json.dumps([{"heading": e["heading"], "extent": e["extent"], "note": e["note"], "quote": e["quote"],
                           "groups": [{"number": u["number"], "name": u["name"]} for u in e["groups"]],
                           "criteria": [{"number": u["number"], "name": u["name"]} for u in e["criteria"]]} for e in entries],
                         indent=2, ensure_ascii=False)
    answer = ai_controller.structured(prompts.load(HERE, "statement_provisions", statements=listing), UNITS_SCHEMA)
    return answer, {pick["heading"]: pick for pick in answer["picks"]}


def section_statements(db, report_id, run_id, sections, unanswered, template_rows):
    """Ask the model what each heading's note says about its group. Returns (statement rows, cover rows, account rows, provision rows).

    An account row ties a statement about a whole group to each category its heading presents.

    An answer is kept only when its heading is one of the headings asked about
    and its quote is in that heading's note. A statement about a whole group covers
    every unclaimed criterion of its categories, less the provisions its note takes
    out. A statement about part of a group covers the criteria under the provisions
    its note names. A second request asks which those are, and named() checks each
    pick against the words of the note. A statement about part of a group is always
    sent. A statement about a whole group is sent only when its note prints a number
    or holds a name on offer, since no exception could be kept otherwise. With no
    provision named, a statement about part of a group is kept and covers no criterion.
    """
    asked = [s for s in sections if (s["notes"] or "").strip()]
    if not asked:
        return [], [], [], []
    listing = json.dumps([{"heading": s["heading_text"], "note": s["notes"], "rows_printed": s["rows_printed"]} for s in asked],
                         indent=2, ensure_ascii=False)
    answer = ai_controller.structured(prompts.load(HERE, "section_statements", sections=listing), STATEMENTS_SCHEMA)
    run_log.call(db, run_id, 1, "section_statements.prompt", {"headings": len(asked)}, answer)
    by_heading = {s["heading_text"]: s for s in asked}
    kept = []
    for said in answer["statements"]:
        section = by_heading.get(said["heading"])
        if not section or said["kind"] not in STATEMENT_KINDS or said["extent"] not in EXTENTS or _words(said["quote"]) not in _words(section["notes"]) or not _words(said["quote"]):
            continue
        kept.append((said, section))
    offered = {section["section_id"]: units(template_rows, section["categories"]) for said, section in kept}
    partial = [{"heading": section["heading_text"], "extent": said["extent"], "note": section["notes"], "quote": said["quote"],
                "groups": offered[section["section_id"]][0], "criteria": offered[section["section_id"]][1]}
               for said, section in kept
               if offered[section["section_id"]][1] and (said["extent"] != WHOLE_GROUP or names_any(section["notes"], *offered[section["section_id"]]))]
    picks = {}
    if partial:
        reply, picks = name_provisions(partial)
        run_log.call(db, run_id, 2, "statement_provisions.prompt", {"statements": len(partial)}, reply)
    unclaimed = {c["criterion_id"] for c in unanswered}
    statements, covers, accounts, provisions = [], [], [], []
    for said, section in kept:
        statement_id = section["section_id"] + "|statement"
        statements.append({"section_id": section["section_id"], "props": {
            "source": HEADING_NOTE, "kind": said["kind"], "extent": said["extent"], "table_removed": said["table_removed"], "quote": said["quote"].strip(), "reason": said["reason"].strip(),
            "basis": RESOLVED, "made_by": MODEL}})
        whole = said["extent"] == WHOLE_GROUP
        pick = picks.get(section["heading_text"])
        if whole and not pick:
            covers += [{"statement_id": statement_id, "criterion_id": c["criterion_id"], "basis": RESOLVED}
                       for c in unanswered if c["category_id"] in section["categories"]]
            accounts += [{"statement_id": statement_id, "category_id": category} for category in section["categories"]]
            continue
        if not pick:
            continue
        rows, covered = named(section["notes"], pick["units"], pick["excepted"], *offered[section["section_id"]], whole=whole)
        if whole:
            # The statement accounts for a category only when it leaves none of that category's unclaimed criteria out.
            accounts += [{"statement_id": statement_id, "category_id": category} for category in section["categories"]
                         if all(c["criterion_id"] in covered for c in unanswered if c["category_id"] == category)]
        provisions += [{"statement_id": statement_id, **row} for row in rows]
        covers += [{"statement_id": statement_id, "criterion_id": criterion, "basis": how} for criterion, how in covered.items() if criterion in unclaimed]
    return statements, covers, accounts, provisions


# ---- 4. the standards table leaves a level or a standard out ---------------

def standards_statements(categories, unanswered):
    """What the standards table says about each category of the measured template. Returns (statement rows, standard rows, cover rows).

    A category is a WCAG level, a Section 508 chapter or an EN 301 549 clause. Its rows are the standards rows the
    document prints for its standard. A WCAG row answers for each level and any other row answers for its standard.

    The category is part of the report when any of its rows prints Yes. It is 'not_included' and 'resolved' when no
    row prints Yes and one prints No. A level is 'not_included' and 'inferred' when no row names it and a row names
    another level, as in 'Level A (Yes) Level AA (Yes)'. The same holds when the rows print no Yes or No and name a
    level lower than the category's, as in 'WCAG 2.2, Level AA': a row that names a level reports on that level and
    those below it. Nothing is concluded when the rows state nothing, or when the document lists none of the
    category's standards.
    """
    statements, standards, covers = [], [], []
    for category in categories:
        rows = [row for row in category["rows"] if row]
        key = f"level_{category['level'].lower()}" if category["level"] else "included"
        said = [row[key] for row in rows]
        if not rows or True in said:
            continue
        if False in said:
            basis = RESOLVED
            reason = f"The standards table prints No for {category['category'] if category['level'] else 'the standard'}, and no row prints Yes for it."
        elif category["level"] and any(row[level] is not None for row in rows for level in LEVELS):
            basis, reason = INFERRED, f"The standards table names other levels and does not name {category['category']}."
        elif category["level"] and (named := [row["highest_level_named"] for row in rows if row.get("highest_level_named")]):
            highest = max(named, key=WCAG_LEVELS.index)
            if WCAG_LEVELS.index(category["level"]) <= WCAG_LEVELS.index(highest):
                continue   # the rows name this level or a higher one, so the category is part of the report
            basis, reason = INFERRED, f"The standards list names Level {highest} and does not name {category['category']}."
        else:
            continue
        statement_id = f"{category['report_id']}|standards|{category['category_id']}"
        statements.append({"id": statement_id, "category_id": category["category_id"], "props": {
            "source": STANDARDS_TABLE, "kind": NOT_INCLUDED, "extent": WHOLE_GROUP, "table_removed": False, "basis": basis, "made_by": PROGRAM, "reason": reason,
            "quote": "; ".join(f"{row['standard']}: {' '.join((row['included_text'] or row.get('printed_name') or '').split())}" for row in rows)}})
        standards += [{"statement_id": statement_id, "standard_id": row["standard_id"]} for row in rows]
        covers += [{"statement_id": statement_id, "criterion_id": c["criterion_id"], "basis": basis}
                   for c in unanswered if c["category_id"] == category["category_id"]]
    return statements, standards, covers


# ---- 5. a coverage note carries results to other criteria ------------------

def coverage(notes, criteria):
    """What each coverage note names: (category rows, criterion rows).

    The note is cut at each standard's name. Within a standard's part, 'Chapter 9'
    or 'Clause 9' names a category and a criterion number names a criterion. A
    span of sections such as '10.1-10.4' names neither: its chapter is named
    beside it.
    """
    categories = {c["category_id"] for c in criteria}
    by_family = {(c["family"], c["number"]): c["criterion_id"] for c in criteria}
    category_rows, criterion_rows = [], []
    for note in notes:
        text = note["printed_text"]
        marks = sorted((m.start(), family) for family in FAMILIES for m in re.finditer(re.escape(family), text))
        for at, (start, family) in enumerate(marks):
            part = text[start:marks[at + 1][0] if at + 1 < len(marks) else len(text)]
            quote = " ".join(part.split())
            for number in dict.fromkeys(re.findall(r"(?:Chapter|Clause)\s+(\d+)", part, flags=re.IGNORECASE)):
                if FAMILIES[family] + number in categories:
                    category_rows.append({"note_id": note["note_id"], "category_id": FAMILIES[family] + number, "quote": quote})
            plain = re.sub(r"\d+(?:\.\d+)+\s*[-–]\s*\d+(?:\.\d+)+", " ", part)
            for number in dict.fromkeys(re.findall(r"\d+(?:\.\d+)+", plain)):
                if (family, number) in by_family:
                    criterion_rows.append({"note_id": note["note_id"], "criterion_id": by_family[(family, number)], "quote": quote})
    return category_rows, criterion_rows


def carried(report_id, also, category_rows, criterion_rows, template):
    """One carried claim for each printed result and each criterion its 'Also applies to' line names, where a coverage note
    names that criterion or its category. A line the measured template does not print carries nothing."""
    licensed = {row["category_id"]: row["note_id"] for row in reversed(category_rows)}
    named = {row["criterion_id"]: row["note_id"] for row in reversed(criterion_rows)}
    rows = {}   # two templates can word one 'Also applies to' line differently, which gives two links for one pair
    for link in also:
        note_id = named.get(link["target_id"]) or licensed.get(link["category_id"])
        if note_id and (not template or template in (link["editions"] or [])):
            claim_id = f"{report_id}|carried|{link['target_id']}|{link['result_id']}"
            rows[claim_id] = {"id": claim_id, "target_id": link["target_id"], "result_id": link["result_id"],
                              "through_id": link["through_id"], "note_id": note_id}
    return list(rows.values())


# ---- the stage -------------------------------------------------------------

def expand_graph(graph_hash):
    """Run the stage on rl_files/<hash>.rl. Returns the number of each connection written."""
    db = RL_FILES / f"{graph_hash}.rl"
    report = writes.report(db)
    if report["status"] not in READ_TO_THE_END:
        raise RuntimeError(f"The report's status is '{report['status']}'. Stage 02 needs a report stage 01 has read to the end.")
    read = lambda name: queries.read(graph_hash, name)  # noqa: E731
    run_id = run_log.start(db, report["id"], STAGE)
    writes.clear(db)

    results, views, criteria = read("expand_results"), read("expand_views"), read("expand_criteria")
    out = {"hash": graph_hash, "run": run_id}
    out["results_naming_a_view"] = writes.write(db, writes.NAMES_VIEW, view_mentions(results, views))
    out["references_to_criteria"] = writes.write(db, writes.REFERS_TO, references(results, criteria))

    unanswered = read("expand_unanswered")
    template = unanswered[0]["template"] if unanswered else None
    template_rows = queries.read(graph_hash, "template_rows", template=template) if template else []
    statements, covers, accounts, provisions = section_statements(db, report["id"], run_id, read("expand_sections"), unanswered, template_rows)
    out["section_statements"] = writes.write(db, writes.STATEMENT, statements)
    out["provisions_named_by_a_statement"] = writes.write(db, writes.NAMES_PROVISION, provisions)
    out["criteria_covered_by_a_statement"] = writes.write(db, writes.COVERS, covers)

    statements, standards, covers = standards_statements(read("expand_standards"), unanswered)
    out["standards_table_statements"] = writes.write(db, writes.SCOPE_STATEMENT, statements)
    writes.write(db, writes.RESTS_ON, standards)
    out["criteria_left_out_by_the_standards_table"] = writes.write(db, writes.COVERS, covers)
    # Each statement about a whole group accounts for the rows its category does not print.
    accounts += [{"statement_id": s["id"], "category_id": s["category_id"]} for s in statements]
    out["categories_accounted_for"] = writes.write(db, writes.ACCOUNTS, accounts)

    category_rows, criterion_rows = coverage(read("expand_coverage_notes"), criteria)
    out["categories_coverage_extends_to"] = writes.write(db, writes.EXTENDS_TO_CATEGORY, category_rows)
    out["criteria_coverage_names"] = writes.write(db, writes.EXTENDS_TO_CRITERION, criterion_rows)
    out["carried_claims"] = writes.write(db, writes.CARRIED, carried(report["id"], read("expand_also_applies"), category_rows, criterion_rows, template))

    # Last, because it reads the statements and the carried claims written above.
    out["unclaimed_criteria"] = writes.outcomes(db)

    run_log.finish(db, run_id)
    acr_graph.checkpoint(db)
    return out


def expand(acr_path):
    """Run the stage on one ACR that has been through stage 01."""
    sha256 = hashlib.sha256(Path(acr_path).resolve().read_bytes()).hexdigest()
    if not (RL_FILES / f"{sha256}.rl").exists():
        raise FileNotFoundError(f"No graph file for {Path(acr_path).name}. Run stages 00 and 01 on it first.")
    return expand_graph(sha256)


if __name__ == "__main__":
    print(json.dumps(expand(sys.argv[1]), indent=2))
