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
REPORT_TEXT = terms.value("SectionStatement.source", "report_text")
NOT_INCLUDED = terms.value("SectionStatement.kind", "not_included")
REFERS_ELSEWHERE = terms.value("SectionStatement.kind", "refers_elsewhere")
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
NO_LEVEL = "none"                                          # the model's answer when a sentence states no level. It is not stored.
SCOPE_SCHEMA = {
    "type": "object",
    "properties": {"sentences": {"type": "array", "items": {
        "type": "object",
        "properties": {"quote": {"type": "string"}, "categories": {"type": "array", "items": {"type": "string"}},
                       "kind": {"type": "string", "enum": STATEMENT_KINDS + [NO_STATEMENT]}, "table_removed": {"type": "boolean"},
                       "target_level": {"type": "string", "enum": WCAG_LEVELS + [NO_LEVEL]}, "reason": {"type": "string"}},
        "required": ["quote", "categories", "kind", "table_removed", "target_level", "reason"], "additionalProperties": False}}},
    "required": ["sentences"], "additionalProperties": False,
}
# A level a sentence names: 'Level AA', 'Level A and AA', 'WCAG 2.1 AA'. The level letters are read as capitals only.
LEVELS_IN_TEXT = re.compile(r"(?:(?i:levels?)\s+|\d\.\d,?\s+)((?:AAA|AA|A)\b(?:\s*(?:,|/|&|(?i:and|or))\s*(?:(?i:levels?)\s+)?(?:AAA|AA|A)\b)*)")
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
        if True in said:
            continue
        if not rows:
            # The document lists standards and none of this category's. The list names other standards, as a row can name other levels.
            if not category.get("listed") or not category.get("standards"):
                continue
            statement_id = f"{category['report_id']}|standards|{category['category_id']}"
            statements.append({"id": statement_id, "category_id": category["category_id"], "props": {
                "source": STANDARDS_TABLE, "kind": NOT_INCLUDED, "extent": WHOLE_GROUP, "table_removed": False, "basis": INFERRED, "made_by": PROGRAM,
                "reason": f"The document's list of standards names other standards and does not name {' or '.join(category['standards'])}.",
                "quote": "; ".join(" ".join(name.split()) for name in category["listed"])}})
            covers += [{"statement_id": statement_id, "criterion_id": c["criterion_id"], "basis": INFERRED}
                       for c in unanswered if c["category_id"] == category["category_id"]]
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


# ---- 4b. a sentence of the report outside its tables -----------------------

def _label(name):
    """A category's label and title: 'Chapter 4: Hardware' gives ('Chapter 4', 'Hardware'), 'Level AAA' gives ('Level AAA', '')."""
    label, _, title = name.partition(":")
    return label.strip(), re.sub(r"\(.*?\)", " ", title).strip()


def _prints(text, phrase):
    """True when the text prints the phrase as whole words: 'Level A' is not in 'Level AA', and 'Chapter 4' is not in 'Chapter 41'."""
    return bool(re.search(rf"(?<![A-Za-z0-9]){re.escape(phrase)}(?![A-Za-z0-9])", text, re.IGNORECASE))


def names_category(quote, category, categories):
    """How a sentence names a category of the template: 'resolved', 'inferred' or None.

    'resolved' when it prints the category's label, such as 'Chapter 4' or 'Level AAA', and no other category of
    the template has that label or the same number under another word. A template that holds Chapter 5 and Clause 5
    is one where a document may print either word for both, so the number alone does not say which is meant.
    'inferred' when it prints the category's title, such as 'Non-Web Documents', and no other category has
    that title.
    """
    label, title = _label(category["name"])
    number = label.split()[-1]
    others = [_label(k["name"]) for k in categories if k["category_id"] != category["category_id"]]
    if _prints(quote, label) and not any(l == label or (l.split()[-1] == number and number.isdigit()) for l, _ in others):
        return RESOLVED
    if title and _prints(" ".join(quote.split()), title) and not any(t.lower() == title.lower() for _, t in others):
        return INFERRED
    return None


def level_named(quote):
    """The highest WCAG level a sentence names, or None. 'evaluated for WCAG 2.2 AA conformance' gives 'AA'."""
    named = [level for span in LEVELS_IN_TEXT.findall(quote) for level in re.findall(r"AAA|AA|A", span)]
    return max(named, key=WCAG_LEVELS.index) if named else None


def worth_asking(texts, categories):
    """True when some text prints a category's label or title, or names a WCAG level."""
    return any(level_named(t["text"]) or any(_prints(t["text"], _label(k["name"])[0]) or (_label(k["name"])[1] and _prints(" ".join(t["text"].split()), _label(k["name"])[1]))
                                             for k in categories) for t in texts)


def name_report_scope(texts, categories):
    """Ask the model, once, which sentences of the report's text speak to a whole category or state the level reported on."""
    listing = json.dumps([{"place": t["place"], "text": t["text"]} for t in texts], indent=2, ensure_ascii=False)
    names = json.dumps([k["name"] for k in categories], indent=2, ensure_ascii=False)
    return ai_controller.structured(prompts.load(HERE, "report_scope", texts=listing, categories=names), SCOPE_SCHEMA)


def report_scope(texts, sentences, categories):
    """Check what the model says the report's text states. Returns one row for each category a sentence reaches.

    A row is {'category_id', 'kind', 'table_removed', 'quote', 'reason', 'basis', 'by_level'}. 'by_level' is true for a
    category reached through a stated level. A sentence is kept only when its
    quote is in one of the texts. It reaches a category in one of two ways, and the program checks each against the
    words of the quote. It names the category, by its label or its title. Or it states a WCAG level, and the category
    is a higher level: the row is then 'not_included' and 'inferred'. A sentence that names a category comes first.
    """
    held = [_words(t["text"]) for t in texts]
    by_name = {k["name"]: k for k in categories}
    named, by_level = {}, {}
    for said in sentences:
        quote = (said["quote"] or "").strip()
        if not _words(quote) or not any(_words(quote) in text for text in held):
            continue
        if said["kind"] in STATEMENT_KINDS:
            for name in said["categories"]:
                category = by_name.get(name)
                basis = names_category(quote, category, categories) if category else None
                if basis:
                    named.setdefault(category["category_id"], {"category_id": category["category_id"], "kind": said["kind"], "table_removed": said["table_removed"],
                                                               "quote": quote, "reason": said["reason"].strip(), "basis": basis, "by_level": False})
        stated = level_named(quote)
        if stated and said["target_level"] == stated:
            for category in categories:
                if category["level"] and WCAG_LEVELS.index(category["level"]) > WCAG_LEVELS.index(stated):
                    by_level.setdefault(category["category_id"], {
                        "category_id": category["category_id"], "kind": NOT_INCLUDED, "table_removed": False, "quote": quote, "basis": INFERRED, "by_level": True,
                        "reason": f"The report says it was measured against Level {stated}, and {category['name']} is above that."})
    return list({**by_level, **named}.values())


def report_statements(db, run_id, report_id, texts, categories, unanswered, settled):
    """What the report's text outside its tables says about whole categories. Returns (statement rows, cover rows, account rows).

    The request is made only when some text prints a category's label, holds its title or names a WCAG level, since
    nothing else could pass the check. A level stated in a sentence is read only for a category the standards list
    settles nothing about: `settled` holds the ids of the categories it includes or leaves out.
    """
    texts = [t for t in texts if (t["text"] or "").strip()]
    if not texts or not categories or not worth_asking(texts, categories):
        return [], [], []
    answer = name_report_scope(texts, categories)
    run_log.call(db, run_id, 3, "report_scope.prompt", {"texts": len(texts)}, answer)
    statements, covers, accounts = [], [], []
    for row in report_scope(texts, answer["sentences"], categories):
        left = [c for c in unanswered if c["category_id"] == row["category_id"]]
        if row["by_level"] and (row["category_id"] in settled or not left):
            continue
        statement_id = f"{report_id}|text|{row['category_id']}"
        statements.append({"id": statement_id, "category_id": row["category_id"], "props": {
            "source": REPORT_TEXT, "kind": row["kind"], "extent": WHOLE_GROUP, "table_removed": row["table_removed"], "basis": row["basis"], "made_by": MODEL,
            "reason": row["reason"], "quote": row["quote"]}})
        covers += [{"statement_id": statement_id, "criterion_id": c["criterion_id"], "basis": row["basis"]} for c in left]
        accounts.append({"statement_id": statement_id, "category_id": row["category_id"]})
    return statements, covers, accounts


# ---- 5. a coverage note carries results to other criteria ------------------

def _note_parts(text):
    """A coverage note cut at each standard's name: (the text before the first name, [(family, its part)])."""
    marks = sorted((m.start(), family) for family in FAMILIES for m in re.finditer(re.escape(family), text))
    parts = [(family, text[start:marks[at + 1][0] if at + 1 < len(marks) else len(text)]) for at, (start, family) in enumerate(marks)]
    return (text[:marks[0][0]] if marks else text), parts


def _note_names(part):
    """What one part of a coverage note names: (chapter or clause numbers, criterion numbers). A span of sections such as
    '10.1-10.4' names neither: its chapter is named beside it."""
    chapters = list(dict.fromkeys(re.findall(r"(?:Chapter|Clause)\s+(\d+)", part, flags=re.IGNORECASE)))
    plain = re.sub(r"\d+(?:\.\d+)+\s*[-–]\s*\d+(?:\.\d+)+", " ", part)
    return chapters, list(dict.fromkeys(re.findall(r"\d+(?:\.\d+)+", plain)))


def template_scope(template_notes, template=None):
    """What the catalog's own coverage notes name under each standard: {family: (chapter numbers, criterion numbers)}.

    With a template, only the notes that template prints are read.
    """
    out = {}
    for note in template_notes:
        if template and template not in (note["templates"] or []):
            continue
        for family, part in _note_parts(note["text"])[1]:
            chapters, numbers = _note_names(part)
            kept = out.setdefault(family, ([], []))
            kept[0].extend(c for c in chapters if c not in kept[0])
            kept[1].extend(n for n in numbers if n not in kept[1])
    return out


def coverage(notes, criteria, template_notes=(), template=None):
    """What each coverage note names: (category rows, criterion rows). Each row has a basis.

    The note is cut at each standard's name. Within a standard's part, 'Chapter 9' or 'Clause 9' names a category and
    a criterion number names a criterion. That is read from the note's own words and is resolved.

    Three notes leave something out, and the template's own coverage note supplies it. Those rows are inferred.
    A part that names a standard and nothing under it reaches what the templates' notes name under that standard.
    Chapters printed with no standard's name belong to the one standard whose template note names all of them.
    A note with no standard and no chapter, which is a first line printed alone, reaches what the measured
    template's own note names.
    """
    categories = {c["category_id"] for c in criteria}
    by_family = {(c["family"], c["number"]): c["criterion_id"] for c in criteria}
    standing, own = template_scope(template_notes), (template_scope(template_notes, template) if template else {})
    category_rows, criterion_rows = [], []

    def reach(note, family, chapters, numbers, quote, basis):
        found = 0
        for number in chapters:
            if FAMILIES[family] + number in categories:
                category_rows.append({"note_id": note["note_id"], "category_id": FAMILIES[family] + number, "quote": quote, "basis": basis})
                found += 1
        for number in numbers:
            if (family, number) in by_family:
                criterion_rows.append({"note_id": note["note_id"], "criterion_id": by_family[(family, number)], "quote": quote, "basis": basis})
                found += 1
        return found

    for note in notes:
        lead, parts = _note_parts(note["printed_text"])
        for family, part in parts:
            quote = " ".join(part.split())
            if not reach(note, family, *_note_names(part), quote, RESOLVED) and family in standing:
                reach(note, family, *standing[family], quote, INFERRED)
        chapters, numbers = _note_names(lead)
        quote = " ".join(lead.split())
        if chapters:
            meant = [family for family, (named, _) in standing.items() if set(chapters) <= set(named)]
            if len(meant) == 1:
                reach(note, meant[0], chapters, numbers, quote, INFERRED)
        elif not parts:
            for family, (named, criteria_named) in own.items():
                reach(note, family, named, criteria_named, quote, INFERRED)
    return category_rows, criterion_rows


ALSO_HEAD = re.compile(r"also\s+applies\s+to", re.IGNORECASE)
# One line under the head: its numbers, the parentheses after them, and what follows a dash. The catalog reads a template's line the same way.
ALSO_ITEM = re.compile(r"^(\d+(?:\.\d+)*(?:\s+and\s+\d+(?:\.\d+)*)*)\s*((?:\([^()]*\)?\s*)*)(?:[–-]\s*(.+))?$")
NOT_APPLYING = ("does not apply", "not required")
# In text with no line breaks to go by: a standard's name, or a number with the parentheses after it. '2017 Section 508' is the Revised Section 508.
ALSO_RUN = re.compile(r"(EN 301 549)|((?:Revised\s+|2017\s+)?Section 508)|(\d+(?:\.\d+)*)((?:\s*\([^()]*\))*)")
FROM_DOCUMENT = terms.value("CarriedClaim.lines_from", "document")
FROM_TEMPLATE = terms.value("CarriedClaim.lines_from", "template")


WEB = terms.value("Component.id", "web")
ELECTRONIC_DOCS = terms.value("Component.id", "electronic-docs")
SOFTWARE = terms.value("Component.id", "software")
CLOSED = terms.value("Component.id", "closed")
AUTHORING_TOOL = terms.value("Component.id", "authoring-tool")


def component_of(context):
    """The id of the template component a line's parentheses name, or None for one that names no component.

    '(Web)' is Web and '(Non-web document)' is Electronic Docs. '(Product Docs)' and '(Support Docs)' name the
    product's documentation, which is none of the five components.
    """
    text = (context or "").lower()
    if "non-web" in text:
        return ELECTRONIC_DOCS
    if "authoring" in text:
        return AUTHORING_TOOL
    if "closed" in text:
        return CLOSED
    if "software" in text:
        return SOFTWARE
    return WEB if text.strip() == "web" else None


def printed_also(cell):
    """The 'Also applies to' lines one criteria cell prints, as (family, number, applies, contexts). None when the cell prints no such head.

    A line counts under the standard whose name stands above it. A list mark in front of a line is dropped, and so is a lone 'o' used as one. A line
    that ends in 'Does not apply' or 'Not required' is kept with applies False.
    """
    head = ALSO_HEAD.search(cell or "")
    if not head:
        return None
    family, out = None, []
    for line in cell[head.end():].split("\n"):
        line = re.sub(r"^(?:o\s+|[^\w(]+)+", "", line.strip())   # a bullet, or the letter o that a PDF prints for a hollow one
        named = next((name for name in FAMILIES if line.startswith(name)), None)
        if named:
            family = named
            continue
        found = ALSO_ITEM.match(line) if family else None
        if found:
            after = (found.group(3) or "").strip().lower()
            for number in re.findall(r"\d+(?:\.\d+)*", found.group(1)):
                out.append((family, number, after not in NOT_APPLYING, [c.strip() for c in re.findall(r"\(([^()]+)\)?", found.group(2) or "")]))
    if out:
        return out
    # No line gave anything, so the lines are run together, as in 'Also applies to:2017 Section 508, 501 (Web)(Software).'
    family = None
    for found in ALSO_RUN.finditer(" ".join(cell[head.end():].split())):
        if found.group(1) or found.group(2):
            family = "EN 301 549" if found.group(1) else "Revised Section 508"
        elif family:
            out.append((family, found.group(3), True, [c.strip() for c in re.findall(r"\(([^()]+)\)", found.group(4) or "")]))
    return out


def document_links(cells, criteria):
    """The links the document's own 'Also applies to' lines give, in the shape of the catalog's links.

    A row with no line of its own takes the line its table's heading prints, if any.
    Returns None when no cell and no heading of the document prints such lines: the template's lines are then used. Otherwise
    (links, the printed lines that name no criterion of the catalog). A cell with no result_id is a row declared
    not evaluated.
    """
    by_number = {(c["family"], c["number"]): c for c in criteria}
    links, unknown, any_printed = [], [], False
    for cell in cells:
        lines = printed_also(cell["cell"])
        if lines is None:
            lines = printed_also(cell.get("heading"))   # a line in the table's heading stands for every row under it
        if lines is None:
            continue
        any_printed = True
        for family, number, applies, contexts in lines:
            target = by_number.get((family, number))
            if not target:
                unknown.append(f"{family} {number}")
            elif applies:
                links.append({"result_id": cell.get("result_id"), "through_id": cell["through_id"], "target_id": target["criterion_id"],
                              "category_id": target["category_id"], "editions": None, "lines_from": FROM_DOCUMENT,
                              "contexts": contexts, "components": cell.get("components") or []})
    return (links, sorted(set(unknown))) if any_printed else None


def carried(report_id, also, undone, category_rows, criterion_rows, template, answered, spoken):
    """The carried claims of a report. Returns (claims from results, claims from not-evaluated declarations, conflict rows, counts).

    A claim is carried for each printed result, or each not-evaluated declaration, and each criterion its 'Also applies
    to' line names, where a coverage note names that criterion or its category. A line the measured template does not
    print carries nothing. A link read from the document's own lines has lines_from set and is not held to the template.

    Two things stop a claim. The criterion has a row of its own that claims a level or is declared not evaluated: the
    document answered it directly, and its ids are in `answered`. Or a statement of the document says the criterion or
    its category is not applicable, not evaluated, out of the review or not part of the report: `spoken` maps each
    such criterion id and category id to the statement. The second is a disagreement between the statement and the
    coverage note. It gives a conflict row for the pair, with the number of claims withheld.

    A third thing stops a claim from a row that answers by component, such as 'Web: Supports'. The line's parentheses
    name what the target is about, such as '(Web)' or '(Authoring Tool)'. The claim carries only the answers for a
    component the line names, and none is written when the row answers for no such component. A row that gives one
    answer for the whole product is carried whole.
    """
    licensed = {row["category_id"]: row for row in reversed(category_rows)}
    named = {row["criterion_id"]: row for row in reversed(criterion_rows)}
    rows, declared, withheld = {}, {}, {}
    counts = {"stopped_by_own_row": set(), "stopped_by_a_statement": set(), "stopped_by_component": set()}
    # One pair can come from two lines, such as 11.1.4.2 for open and for closed software. Their parentheses are read together.
    pairs = {}
    for link in [dict(l, result_id=None) for l in undone] + list(also):
        pair = pairs.setdefault((link["target_id"], link["result_id"] or f"not-evaluated|{link['through_id']}", link.get("lines_from") or FROM_TEMPLATE), dict(link, contexts=[]))
        pair["contexts"] += link.get("contexts") or []
        pair["editions"] = list(dict.fromkeys((pair["editions"] or []) + (link["editions"] or [])))
    for (target_id, source, lines_from), link in pairs.items():
        extends = named.get(target_id) or licensed.get(link["category_id"])
        if not extends or (lines_from == FROM_TEMPLATE and template and template not in (link["editions"] or [])):
            continue
        note_id = extends["note_id"]
        claim_id = f"{report_id}|carried|{target_id}|{source}"
        if target_id in answered:
            counts["stopped_by_own_row"].add(claim_id)
            continue
        statement_id = spoken.get(target_id) or spoken.get(link["category_id"])
        if statement_id:
            counts["stopped_by_a_statement"].add(claim_id)
            withheld.setdefault((statement_id, note_id), set()).add(claim_id)
            continue
        # A row that answers by component carries only the answers for a component the line names.
        answers = list(dict.fromkeys(link.get("components") or []))
        components = None
        if answers and link["contexts"]:
            wanted = {component_of(context) for context in link["contexts"]}
            components = [label for label in answers if "-".join(label.lower().split()) in wanted]   # a label is matched by its component id
            if not components:
                counts["stopped_by_component"].add(claim_id)
                continue
        row = {"id": claim_id, "target_id": target_id, "result_id": link["result_id"], "through_id": link["through_id"], "note_id": note_id,
               "lines_from": lines_from, "components": components, "basis": extends.get("basis") or RESOLVED}
        (rows if link["result_id"] else declared)[claim_id] = row
    conflicts = [{"statement_id": statement_id, "note_id": note_id, "claims_withheld": len(claims)} for (statement_id, note_id), claims in withheld.items()]
    return list(rows.values()), list(declared.values()), conflicts, {name: len(claims) for name, claims in counts.items()}


def spoken_to(statement_rows, cover_rows, account_rows):
    """Each category and criterion a statement says is not part of what the report answers, as {id: statement id}.

    A statement that the answers are given elsewhere is left out: it agrees with a coverage note. The first statement
    written for an id is kept, so a heading's note comes before the standards table and the report's text.
    """
    kind = {row.get("id") or row["section_id"] + "|statement": row["props"]["kind"] for row in statement_rows}
    out = {}
    for row in account_rows:
        if kind.get(row["statement_id"]) not in (None, REFERS_ELSEWHERE):
            out.setdefault(row["category_id"], row["statement_id"])
    for row in cover_rows:
        if kind.get(row["statement_id"]) not in (None, REFERS_ELSEWHERE):
            out.setdefault(row["criterion_id"], row["statement_id"])
    return out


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
    every, covering = list(statements), list(covers)   # every statement and cover row of the run, for the carried claims
    out["section_statements"] = writes.write(db, writes.STATEMENT, statements)
    out["provisions_named_by_a_statement"] = writes.write(db, writes.NAMES_PROVISION, provisions)
    out["criteria_covered_by_a_statement"] = writes.write(db, writes.COVERS, covers)

    listed = read("expand_standards")
    statements, standards, covers = standards_statements(listed, unanswered)
    out["standards_table_statements"] = writes.write(db, writes.SCOPE_STATEMENT, statements)
    writes.write(db, writes.RESTS_ON, standards)
    out["criteria_left_out_by_the_standards_table"] = writes.write(db, writes.COVERS, covers)
    every, covering = every + statements, covering + covers
    # Each statement about a whole group accounts for the rows its category does not print.
    accounts += [{"statement_id": s["id"], "category_id": s["category_id"]} for s in statements]

    # The categories the standards list settles: it leaves them out, or a row prints Yes for them or names their level.
    settled = {s["category_id"] for s in statements} | {k["category_id"] for k in listed if any(
        row and (row[f"level_{k['level'].lower()}" if k["level"] else "included"] or row.get("highest_level_named")) for row in k["rows"])}
    categories = [{"category_id": k["category_id"], "name": k["category"], "level": k["level"]} for k in listed]
    statements, covers, more = report_statements(db, run_id, report["id"], read("expand_report_text"), categories, unanswered, settled)
    out["report_text_statements"] = writes.write(db, writes.SCOPE_STATEMENT, statements)
    out["criteria_answered_in_report_text"] = writes.write(db, writes.COVERS, covers)
    every, covering = every + statements, covering + covers
    accounts += more
    out["categories_accounted_for"] = writes.write(db, writes.ACCOUNTS, accounts)

    category_rows, criterion_rows = coverage(read("expand_coverage_notes"), criteria, read("expand_template_coverage"), template)
    out["categories_coverage_extends_to"] = writes.write(db, writes.EXTENDS_TO_CATEGORY, category_rows)
    out["criteria_coverage_names"] = writes.write(db, writes.EXTENDS_TO_CRITERION, criterion_rows)
    # The document's own 'Also applies to' lines come first. The template's lines are read only when it prints none.
    own = document_links(read("expand_cells") + read("expand_not_evaluated_cells"), criteria)
    if own:
        also, undone = [l for l in own[0] if l["result_id"]], [l for l in own[0] if not l["result_id"]]
        out["also_applies_lines_naming_no_criterion"] = own[1]
    else:
        also, undone = read("expand_also_applies"), read("expand_not_evaluated_also")
    out["also_applies_lines_from"] = FROM_DOCUMENT if own else FROM_TEMPLATE
    claims, declared, conflicts, stopped = carried(report["id"], also, undone, category_rows, criterion_rows,
                                                  template, {c["criterion_id"] for c in read("expand_claimed")}, spoken_to(every, covering, accounts))
    out["carried_claims"] = writes.write(db, writes.CARRIED, claims) + writes.write(db, writes.CARRIED_NOT_EVALUATED, declared)
    out["carried_claims_not_evaluated"] = len(declared)
    out["carried_claims_stopped"] = stopped
    out["statements_that_contradict_a_coverage_note"] = writes.write(db, writes.CONFLICT, conflicts)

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
