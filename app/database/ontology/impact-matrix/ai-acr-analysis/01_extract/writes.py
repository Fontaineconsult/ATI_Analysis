"""The write functions of stage 01. Each one does one action with fixed Cypher.

Every function takes the graph file and the report id first, then the values
the document prints. The model is given the functions without those first two
arguments, so it can only write to the report it is reading.

One call writes one thing: one front page field, one standards row, one
heading, one reported result. A function returns a sentence saying what it
wrote, or why it wrote nothing. The model reads that sentence.

A function never takes Cypher, a label or a property name from the model. The
statements are the constants in this file.

The graph holds a catalog of every criterion any VPAT template asks for. A row
is looked up in the whole catalog, never only in the template the document
names, so a criterion from another standard is recorded against the real
criterion. finish_reading then marks each claim with its standing against the
template the document names.
"""
import re
import sys
from pathlib import Path
from typing import Optional

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "neo4j"))

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from acr_graph import run  # noqa: E402
import decisions  # noqa: E402

STAGE = "01_extract"
NOT_EVALUATED = "not evaluated"
UNSET = "no_template_declared"   # a claim's standing until finish_reading measures it
REPORT = "MATCH (r:Report {id: $p.report_id, parse_status: 'parsing'}) "

# ---- statements -----------------------------------------------------------

SET_REPORT_TEXT = REPORT + "SET r += $p.props RETURN count(r) AS n"
SET_REPORT_DATE = REPORT + "SET r.report_date = date($p.iso_date) RETURN count(r) AS n"
ADD_LABEL = REPORT + """
    SET r.labels_found = CASE WHEN $p.label IN coalesce(r.labels_found, []) THEN r.labels_found
                              ELSE coalesce(r.labels_found, []) + [$p.label] END
    RETURN count(r) AS n"""
SET_VENDOR = REPORT + "MATCH (r)-[:ISSUED_BY]->(v:Vendor) SET v.name = $p.name RETURN count(v) AS n"
SET_PRODUCT_DESCRIPTION = REPORT + "MATCH (r)-[:DESCRIBES]->(d:Product) SET d.description = $p.text RETURN count(d) AS n"
SET_TEST_PROCESS = REPORT + """
    MERGE (t:TestProcess {id: $p.report_id + ':test-process'})
    MERGE (r)-[:DISCLOSES]->(t)
    SET t += $p.props RETURN count(t) AS n"""

# The catalog
STANDARDS = """
    MATCH (s:Standard) OPTIONAL MATCH (:Edition)-[l:LISTS_STANDARD]->(s)
    RETURN s.id AS id, s.name AS name, s.family AS family, s.version AS version, collect(DISTINCT l.row_name) AS row_names
    ORDER BY id"""
CATEGORIES = """
    MATCH (k:ConformanceCategory) OPTIONAL MATCH (:Edition)-[i:INCLUDES_CATEGORY]->(k)
    RETURN k.id AS id, k.name AS name, k.family AS family, k.level AS level, k.position AS position,
           collect(DISTINCT i.heading) AS headings
    ORDER BY position"""
EDITIONS = "MATCH (e:Edition) RETURN e.id AS id, e.code AS code, e.name AS name, e.template_version AS version ORDER BY id"
TEMPLATE_TERMS = "MATCH (t:ConformanceTerm {in_template: true}) RETURN t.name AS name"
TEMPLATE_TEXTS = """
    MATCH (e:Edition)-[i:INCLUDES_CRITERION]->(:Criterion {id: $p.criterion_id})
    RETURN e.id AS edition, e.template_version AS version, i.template_text AS text"""
FIND_CRITERIA = REPORT + """
    MATCH (k:ConformanceCategory)-[:HAS_CRITERION]->(c:Criterion {number: $p.number})
    OPTIONAL MATCH (c)-[:HAS_REPORTED_RESULT]->(x:ReportedResult)<-[:REPORTS]-(r)
    OPTIONAL MATCH (r)-[d:DECLARES_NOT_EVALUATED]->(c)
    RETURN c.id AS criterion_id, c.name AS name, k.id AS category_id, k.name AS category, k.family AS family,
           x.id AS result_id, d IS NOT NULL AS declared, coalesce(x.page, d.page) AS recorded_page"""

# Standards rows and headings
ADD_COVERS = REPORT + """
    MATCH (s:Standard {id: $p.standard_id})
    MERGE (r)-[c:COVERS]->(s) ON CREATE SET c.standing = $p.standing
    SET c += $p.props RETURN count(c) AS n"""
REPORT_LINES = REPORT + """
    RETURN r.edition_text AS edition, r.template_version_text AS version, COUNT { (r)-[:HAS_SECTION]->() } AS sections"""
FIND_SECTION = REPORT + """
    MATCH (r)-[:HAS_SECTION]->(s:PrintedSection {heading_text: $p.heading})
    OPTIONAL MATCH (s)-[:PRESENTS]->(k:ConformanceCategory)
    RETURN s.id AS id, s.position AS position, collect(k.id) AS categories ORDER BY position DESC"""
ADD_SECTION = REPORT + "CREATE (r)-[:HAS_SECTION]->(s:PrintedSection {id: $p.id}) SET s += $p.props RETURN count(s) AS n"
ADD_PRESENTS = """
    MATCH (s:PrintedSection {id: $p.id}), (k:ConformanceCategory) WHERE k.id IN $p.categories
    MERGE (s)-[:PRESENTS]->(k) RETURN count(k) AS n"""

# Claims
ADD_RESULT = REPORT + """
    MATCH (c:Criterion {id: $p.criterion_id})
    CREATE (r)-[:REPORTS]->(x:ReportedResult {id: $p.result_id})
    SET x += $p.props
    CREATE (c)-[k:HAS_REPORTED_RESULT {standing: $p.standing}]->(x)
    SET k += $p.claim
    WITH x
    OPTIONAL MATCH (s:PrintedSection {id: $p.section_id})
    FOREACH (_ IN CASE WHEN s IS NULL THEN [] ELSE [1] END | CREATE (x)-[:PRINTED_UNDER]->(s))
    RETURN count(x) AS n"""
ADD_NOT_EVALUATED = REPORT + """
    MATCH (c:Criterion {id: $p.criterion_id})
    CREATE (r)-[d:DECLARES_NOT_EVALUATED {standing: $p.standing, printed_text: $p.printed_text}]->(c)
    SET d += $p.props RETURN count(d) AS n"""
COUNT_UNMATCHED = REPORT + "MATCH (r)-[:REPORTS]->(x:ReportedResult) WHERE x.id STARTS WITH $p.prefix RETURN count(x) AS n"
ADD_UNMATCHED_RESULT = REPORT + """
    CREATE (r)-[:REPORTS]->(x:ReportedResult {id: $p.result_id})
    SET x += $p.props
    WITH x
    OPTIONAL MATCH (s:PrintedSection {id: $p.section_id})
    FOREACH (_ IN CASE WHEN s IS NULL THEN [] ELSE [1] END | CREATE (x)-[:PRINTED_UNDER]->(s))
    RETURN count(x) AS n"""
FIND_TERM = "MATCH (t:ConformanceTerm) WHERE toLower(t.name) = toLower($p.text) RETURN t.name AS name, t.in_template AS in_template"
ADD_TERM = "CREATE (t:ConformanceTerm {id: 'other:' + toLower($p.text), name: $p.text, in_template: false}) RETURN count(t) AS n"
ADD_CLAIM = """
    MATCH (x:ReportedResult {id: $p.result_id})
    MATCH (t:ConformanceTerm) WHERE toLower(t.name) = toLower($p.text)
    MERGE (x)-[k:CLAIMS_CONFORMANCE]->(t) SET k.printed_text = $p.text RETURN count(k) AS n"""

# Deviations
ADD_DEVIATION = REPORT + """
    MERGE (d:Deviation {id: $p.id})
    MERGE (r)-[:HAS_DEVIATION]->(d)
    SET d += $p.props
    WITH d
    OPTIONAL MATCH (c:Criterion {id: $p.criterion_id})
    FOREACH (_ IN CASE WHEN c IS NULL THEN [] ELSE [1] END | MERGE (d)-[:ABOUT_CRITERION]->(c))
    WITH d
    OPTIONAL MATCH (x:ReportedResult {id: $p.result_id})
    FOREACH (_ IN CASE WHEN x IS NULL THEN [] ELSE [1] END | MERGE (d)-[:ABOUT_RESULT]->(x))
    RETURN count(d) AS n"""
ADD_CANDIDATES = """
    MATCH (d:Deviation {id: $p.id}), (c:Criterion) WHERE c.id IN $p.criteria
    MERGE (d)-[:CANDIDATE_CRITERION]->(c) RETURN count(c) AS n"""
COUNT_UP_DEVIATION = "MATCH (d:Deviation {id: $p.id}) SET d.count = coalesce(d.count, 0) + 1 RETURN d.count AS n"

# The end
LINK_DECLARED = REPORT + "MATCH (e:Edition {id: $p.edition_id}) MERGE (r)-[:DECLARES_EDITION]->(e) RETURN count(e) AS n"
LINK_MATCHED = REPORT + "MATCH (e:Edition {id: $p.edition_id}) MERGE (r)-[:MATCHES_EDITION]->(e) RETURN count(e) AS n"
CLAIMED = REPORT + """
    RETURN COUNT { (c:Criterion) WHERE EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult) }
                                    OR EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) } } AS n"""
FIT = REPORT + """
    MATCH (e:Edition)
    RETURN e.id AS id, e.code AS code, e.template_version AS version,
           COUNT { (e)-[:INCLUDES_CRITERION {row_kind: 'response'}]->(:Criterion) } AS asked,
           COUNT { (e)-[:INCLUDES_CRITERION {row_kind: 'response'}]->(c:Criterion)
                   WHERE EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult) }
                      OR EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) } } AS answered"""
STANDING_OF_RESULTS = REPORT + """
    MATCH (r)-[:DECLARES_EDITION]->(e:Edition)
    MATCH (r)-[:REPORTS]->(:ReportedResult)<-[k:HAS_REPORTED_RESULT]-(c:Criterion)
    SET k.standing = CASE WHEN EXISTS { (e)-[:INCLUDES_CRITERION]->(c) } THEN 'in_declared_template' ELSE 'outside_declared_template' END
    RETURN count(k) AS n"""
STANDING_OF_NOT_EVALUATED = REPORT + """
    MATCH (r)-[:DECLARES_EDITION]->(e:Edition)
    MATCH (r)-[k:DECLARES_NOT_EVALUATED]->(c:Criterion)
    SET k.standing = CASE WHEN EXISTS { (e)-[:INCLUDES_CRITERION]->(c) } THEN 'in_declared_template' ELSE 'outside_declared_template' END
    RETURN count(k) AS n"""
STANDING_OF_STANDARDS = REPORT + """
    MATCH (r)-[:DECLARES_EDITION]->(e:Edition)
    MATCH (r)-[k:COVERS]->(s:Standard)
    SET k.standing = CASE WHEN EXISTS { (e)-[:LISTS_STANDARD]->(s) } THEN 'in_declared_template' ELSE 'outside_declared_template' END
    RETURN count(k) AS n"""
STANDINGS = REPORT + """
    OPTIONAL MATCH (r)-[:REPORTS]->(:ReportedResult)<-[k:HAS_REPORTED_RESULT]-(:Criterion)
    WITH r, collect(k.standing) AS results
    OPTIONAL MATCH (r)-[d:DECLARES_NOT_EVALUATED]->(:Criterion)
    WITH results, collect(d.standing) AS declared
    RETURN results + declared AS standings"""
UNREPORTED = REPORT + """
    MATCH (e:Edition {id: $p.edition_id})-[:INCLUDES_CRITERION {row_kind: 'response'}]->(c:Criterion)
    WHERE NOT EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult) } AND NOT EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) }
    RETURN count(c) AS n"""
FINISH = REPORT + "SET r.parse_status = 'parsed' RETURN count(r) AS n"


# ---- helpers ---------------------------------------------------------------

def _present(**values):
    """The values the document printed. Blank text is no value."""
    return {k: v.strip() if isinstance(v, str) else v for k, v in values.items()
            if v is not None and (not isinstance(v, str) or v.strip())}


def _key(text):
    """Text with spacing and capitals taken out, for telling a difference in wording from a difference in substance."""
    return "".join((text or "").split()).lower()


def _flat(text):
    return " ".join((text or "").split())


def _quoted(names):
    return ", ".join(f"'{name}'" for name in names)


def _already(number, found):
    where = f" on page {found['recorded_page']}" if found["recorded_page"] else ""
    return (f"Nothing written. A row for criterion {number} was already recorded{where}. "
            "If the document prints the criterion a second time, call record_unmatched_row for this row.")


def _deviation(db, report_id, kind, key, criterion_id=None, result_id=None, **props):
    run(db, ADD_DEVIATION, {"report_id": report_id, "id": f"{report_id}|deviation|{kind}|{key}",
                            "props": {"kind": kind, **_present(**props)},
                            "criterion_id": criterion_id, "result_id": result_id})
    return f"{report_id}|deviation|{kind}|{key}"


def _report_text(db, report_id, field, text, label=None):
    if label:
        run(db, ADD_LABEL, {"report_id": report_id, "label": label})
    if not (text or "").strip():
        return f"Nothing written for {field}: the text is blank." + (f" The label '{label}' is noted as printed." if label else "")
    run(db, SET_REPORT_TEXT, {"report_id": report_id, "props": {field: text.strip()}})
    return f"Recorded {field}."


def _claim(db, report_id, result_id, conformance_text, page):
    """Link a result to the conformance level it prints. Returns notes on departures from the template."""
    text = (conformance_text or "").strip()
    if not text:
        return " The conformance cell is blank, so no level is claimed."
    term = run(db, FIND_TERM, {"text": text})
    if not term:
        run(db, ADD_TERM, {"text": text})
    run(db, ADD_CLAIM, {"result_id": result_id, "text": text})
    if not term or not term[0]["in_template"]:
        _deviation(db, report_id, "term_outside_template", result_id, result_id=result_id, page=page, printed_text=text)
        levels = _quoted(row["name"] for row in run(db, TEMPLATE_TERMS))
        return (f" The conformance cell prints '{text}'. The template's levels are {levels}. "
                "The printed text is kept as it is and noted as a deviation (term_outside_template).")
    if term[0]["name"] != text:
        run(db, COUNT_UP_DEVIATION, {"id": _deviation(db, report_id, "term_wording", text, printed_text=text, expected_text=term[0]["name"])})
        return (f" The conformance cell prints '{text}'. The template writes this level '{term[0]['name']}'. "
                "The printed wording is kept and noted as a deviation (term_wording).")
    return ""


def _declared(db, report_id):
    """The template the document names so far: (edition row or None, the lines it prints).

    The edition line names an edition when it holds exactly one edition's name.
    The version is the same when the two differ only in spacing or capitals.
    """
    lines = run(db, REPORT_LINES, {"report_id": report_id})[0]
    editions = run(db, EDITIONS)
    names = {e["name"] for e in editions if _key(e["name"]) in _key(lines["edition"])}
    found = [e for e in editions if len(names) == 1 and e["name"] in names and _key(e["version"]) == _key(lines["version"])]
    return (found[0] if found else None), lines


def _cell_check(db, report_id, found, criterion_text, page, result_id=None):
    """Compare the printed Criteria cell with the template's. The template is the one the document names, where it asks for the criterion."""
    printed = _flat(criterion_text)
    texts = run(db, TEMPLATE_TEXTS, {"criterion_id": found["criterion_id"]})
    if not printed or not texts:
        return ""
    declared, _ = _declared(db, report_id)
    own = [t for t in texts if declared and t["edition"] == declared["id"]]
    if own:
        expected, whose = own[0]["text"], f"The {declared['id']} template"
    elif any(_flat(t["text"]) == printed for t in texts):
        return ""
    else:
        newest = sorted(texts, key=lambda t: (t["version"], t["edition"]))[-1]
        expected, whose = newest["text"], f"No template prints the cell that way. The {newest['edition']} template"
    if printed == _flat(expected):
        return ""
    _deviation(db, report_id, "criterion_cell_differs", found["criterion_id"], criterion_id=found["criterion_id"],
               result_id=result_id, page=page, printed_text=criterion_text.strip(), expected_text=expected)
    return (f" The criteria cell prints '{printed}'. {whose} prints '{_flat(expected)}'. "
            "The difference is noted as a deviation (criterion_cell_differs).")


def _standards_named(db, name):
    """The catalog standards a printed standards row names, and whether it names them in a template's own words."""
    held = run(db, STANDARDS)
    key = _key(name)
    exact = [s for s in held if _key(s["name"]) == key or key in {_key(n) for n in s["row_names"]}]
    if exact:
        return exact, True
    text = name.lower()
    if "301 549" in text:
        releases = re.findall(r"\d+\.\d+\.\d+", text)
        return [s for s in held if s["family"] == "EN 301 549" and any(release in s["version"] for release in releases)], False
    if "wcag" in text or "web content accessibility guidelines" in text:
        versions = re.findall(r"\b\d\.\d\b", text)
        return [s for s in held if s["family"] == "WCAG" and s["version"] in versions], False
    if "508" in text:
        return [s for s in held if s["family"] == "Revised Section 508"], False
    return [], False


HEADING_NUMBER = re.compile(r"^\s*(?:table|chapter|clause|section)\s+(\d+)\s*[:.\-–]?\s*(.*)$", re.IGNORECASE)


def _numbered(heading):
    """A heading as (number, title key): 'Chapter 5: Software' gives ('5', 'software'). The number is None when it prints none."""
    match = HEADING_NUMBER.match(heading or "")
    return (match.group(1), _key(match.group(2))) if match else (None, _key(heading))


def _categories_named(db, heading):
    """The ids of the catalog categories a printed heading names. Empty when it names none."""
    held = run(db, CATEGORIES)
    key = _key(heading)
    exact = [k["id"] for k in held if key == _key(k["name"]) or key in {_key(h) for h in k["headings"]}]
    if exact:
        return exact
    number, title = _numbered(heading)
    if number and title:
        # The same number, and a title that is the template's or the start of it: 'Clause 9: Web' for 'Clause 9: Web (see WCAG 2.x section)'.
        same = [k["id"] for k in held if k["family"] != "WCAG" and any(
            n == number and (t == title or t.startswith(title) or title.startswith(t))
            for n, t in {_numbered(h) for h in k["headings"] + [k["name"]]} if t)]
        if same:
            return same
    if title and not number:
        same = [k["id"] for k in held if k["family"] != "WCAG" and title in {_numbered(h)[1] for h in k["headings"] + [k["name"]]}]
        if len(same) == 1:
            return same
    # A WCAG heading names its levels after the word 'Level', as in 'Success Criteria, Level A and AA'.
    after = re.split(r"\blevels?\b", heading or "", maxsplit=1, flags=re.IGNORECASE)
    if len(after) == 2:
        levels = set(re.findall(r"\b(AAA|AA|A)\b", after[1]))
        return [k["id"] for k in held if k["level"] in levels]
    return []


def _section(db, report_id, heading_text):
    """The recorded heading a row is printed under, as {'id', 'categories'}, or None."""
    heading = (heading_text or "").strip()
    found = run(db, FIND_SECTION, {"report_id": report_id, "heading": heading}) if heading else []
    return found[0] if found else None


def _settle(db, report_id, number, section, criterion_text):
    """The criterion a printed number names: (the criterion, every criterion with that number).

    A number alone does not settle it when two standards use it. Then the
    heading the row is printed under decides, and after that the criterion's
    name in the printed cell. The criterion is None when neither decides.
    """
    held = run(db, FIND_CRITERIA, {"report_id": report_id, "number": (number or "").strip().rstrip(".")})
    if len(held) <= 1:
        return (held[0] if held else None), held
    under = [c for c in held if section and c["category_id"] in section["categories"]]
    if len(under) == 1:
        return under[0], held
    named = [c for c in held if _key(c["name"]) in _key(criterion_text)]
    return (named[0] if len(named) == 1 else None), held


def _placement(section, found):
    """Whether the row sits under a heading for the criterion's own category, as (the property, a note for the reply)."""
    if not section or not section["categories"]:
        return {}, ""
    if found["category_id"] in section["categories"]:
        return {"placement": "in_category"}, ""
    return {"placement": "out_of_category"}, (f" The criterion belongs to '{found['category']}' ({found['family']}), which is not the "
                                             "heading it is printed under. It is recorded against the real criterion and marked as printed out of its category.")


def _no_heading(heading_text, section):
    if (heading_text or "").strip() and not section:
        return (f" No heading '{heading_text.strip()}' has been recorded, so the row is linked to no heading. "
                "Call record_criteria_heading for a heading before its rows.")
    return ""


def _unmatched_result(db, report_id, section, reported_text, page):
    prefix = f"{report_id}|unmatched|"
    n = run(db, COUNT_UNMATCHED, {"report_id": report_id, "prefix": prefix})[0]["n"] + 1
    result_id = f"{prefix}{n}|all"
    run(db, ADD_UNMATCHED_RESULT, {"report_id": report_id, "result_id": result_id, "section_id": section["id"] if section else None,
                                   "props": _present(reported_text=reported_text, page=page)})
    return result_id, n


def _ambiguous(db, report_id, number, held, section, criterion_text, conformance_text, reported_text, page):
    """Keep a row whose number two standards use, where nothing settles which one it is."""
    result_id, n = _unmatched_result(db, report_id, section, reported_text, page)
    printed = (criterion_text or "").strip() or number
    deviation = _deviation(db, report_id, "ambiguous_row", str(n), result_id=result_id, page=page, printed_text=printed)
    run(db, ADD_CANDIDATES, {"id": deviation, "criteria": [c["criterion_id"] for c in held]})
    where = "; ".join(f"{c['family']}, {c['category']}: {c['name']}" for c in held)
    return (f"Recorded the row with no criterion of its own. The number '{number}' is used by more than one standard ({where}), and "
            "neither the heading the row is printed under nor the name in its cell settles which is meant. The row is kept and noted "
            "as a deviation (ambiguous_row) with those criteria as candidates." + _claim(db, report_id, result_id, conformance_text, page))


# ---- front page ------------------------------------------------------------

def record_title(db, report_id, printed_text: str) -> str:
    """Record the report's title line.

    Args:
        printed_text: The title as printed.
    """
    return _report_text(db, report_id, "title", printed_text)


def record_edition(db, report_id, printed_text: str) -> str:
    """Record the template edition the document names.

    Args:
        printed_text: The edition as printed, such as "WCAG Edition".
    """
    return _report_text(db, report_id, "edition_text", printed_text)


def record_template_version(db, report_id, printed_text: str) -> str:
    """Record the VPAT template version the document names.

    Args:
        printed_text: The version as printed after the word "Version", such as "2.5Rev".
    """
    return _report_text(db, report_id, "template_version_text", printed_text)


def record_name_of_product_version(db, report_id, printed_text: str) -> str:
    """Record the text after the "Name of Product/Version" label.

    Args:
        printed_text: The text after the label. Pass an empty string when the label is printed with nothing after it.
    """
    return _report_text(db, report_id, "name_of_product_version", printed_text, "Name of Product/Version")


def record_report_date(db, report_id, printed_text: str, iso_date: Optional[str] = None) -> str:
    """Record the text after the "Report Date" label.

    Args:
        printed_text: The date exactly as printed. Pass an empty string when the label is printed with nothing after it.
        iso_date: The same date as YYYY-MM-DD. Give it only when the printed text states a day, a month and a year.
    """
    said = _report_text(db, report_id, "report_date_text", printed_text, "Report Date")
    if iso_date and (printed_text or "").strip():
        run(db, SET_REPORT_DATE, {"report_id": report_id, "iso_date": iso_date})
        said += f" Recorded the date {iso_date}."
    return said


def record_contact_information(db, report_id, printed_text: str) -> str:
    """Record the text after the "Contact Information" label.

    Args:
        printed_text: The text after the label. Pass an empty string when the label is printed with nothing after it.
    """
    return _report_text(db, report_id, "contact_information", printed_text, "Contact Information")


def record_notes(db, report_id, printed_text: str) -> str:
    """Record the text after the front page "Notes" label. Not for the notes under a criteria table.

    Args:
        printed_text: The text after the label. Pass an empty string when the label is printed with nothing after it.
    """
    return _report_text(db, report_id, "notes", printed_text, "Notes")


def record_legal_disclaimer(db, report_id, printed_text: str) -> str:
    """Record the legal disclaimer.

    Args:
        printed_text: The disclaimer as printed.
    """
    return _report_text(db, report_id, "legal_disclaimer", printed_text)


def record_product_description(db, report_id, printed_text: str) -> str:
    """Record the text after the "Product Description" label.

    Args:
        printed_text: The text after the label. Pass an empty string when the label is printed with nothing after it.
    """
    run(db, ADD_LABEL, {"report_id": report_id, "label": "Product Description"})
    if not (printed_text or "").strip():
        return "Nothing written for the product description: the text is blank. The label is noted as printed."
    run(db, SET_PRODUCT_DESCRIPTION, {"report_id": report_id, "text": printed_text.strip()})
    return "Recorded the product description."


def record_evaluation_methods(db, report_id, printed_text: str, page: Optional[int] = None) -> str:
    """Record the text after the "Evaluation Methods Used" label. This is the testing the vendor says produced the results.

    Args:
        printed_text: The text after the label. Pass an empty string when the label is printed with nothing after it.
        page: The page it is printed on.
    """
    run(db, ADD_LABEL, {"report_id": report_id, "label": "Evaluation Methods Used"})
    if not (printed_text or "").strip():
        return "Nothing written for the evaluation methods: the text is blank. The label is noted as printed."
    run(db, SET_TEST_PROCESS, {"report_id": report_id, "props": _present(disclosed_text=printed_text, page=page)})
    return "Recorded the evaluation methods."


def record_vendor_name(db, report_id, name: str) -> str:
    """Record the name of the vendor that issued the report.

    Args:
        name: The vendor's name as printed.
    """
    if not (name or "").strip():
        return "Nothing written for the vendor name: the text is blank."
    run(db, SET_VENDOR, {"report_id": report_id, "name": name.strip()})
    return "Recorded the vendor name."


# ---- standards and headings ------------------------------------------------

def record_standard(db, report_id, standard_name: str, included_text: Optional[str] = None, page: Optional[int] = None) -> str:
    """Record one row of the applicable standards table.

    Args:
        standard_name: The standard as printed, such as "Web Content Accessibility Guidelines 2.2".
        included_text: What the row's second column prints, word for word.
        page: The page the row is printed on.
    """
    name = (standard_name or "").strip()
    if not name:
        return "Nothing written: the standard name is blank."
    standards, exact = _standards_named(db, name)
    if not standards:
        _deviation(db, report_id, "unlisted_standard", name, page=page, printed_text=f"{name} | {included_text or ''}".strip(" |"))
        held = _quoted(s["name"] for s in run(db, STANDARDS))
        return (f"The document's standards row is '{name}'. The catalog holds {held}. The row names none of them, so it is kept "
                "and noted as a deviation (unlisted_standard).")
    for standard in standards:
        run(db, ADD_COVERS, {"report_id": report_id, "standard_id": standard["id"], "standing": UNSET,
                             "props": _present(included_text=included_text, page=page)})
    said = f"Recorded the row for {_quoted(s['name'] for s in standards)}."
    if not exact:
        said += f" The document words the row '{name}', which no template prints that way. It was read as that standard."
    return said


def record_criteria_heading(db, report_id, heading_text: str, page: Optional[int] = None,
                            notes_label_printed: bool = False, notes: Optional[str] = None) -> str:
    """Record one heading the document prints over a group of criteria rows, and the notes printed under it.

    Call it before the rows under the heading. The rows may be set out as a table, a list or prose.

    Args:
        heading_text: The heading as printed, such as "Table 1: Success Criteria, Level A" or "Chapter 5: Software".
        page: The page the heading is printed on.
        notes_label_printed: True when a "Notes" label follows the heading, with or without text after it.
        notes: The text after that "Notes" label, when there is any.
    """
    heading = (heading_text or "").strip()
    if not heading:
        return "Nothing written: the heading is blank."
    if _section(db, report_id, heading):
        return f"Nothing written. The heading '{heading}' is already recorded. Pass the same heading_text with each row under it."
    n = run(db, REPORT_LINES, {"report_id": report_id})[0]["sections"] + 1
    section_id = f"{report_id}|section|{n}"
    props = {**_present(heading_text=heading, page=page, notes=notes), "position": n, "notes_label_found": bool(notes_label_printed)}
    run(db, ADD_SECTION, {"report_id": report_id, "id": section_id, "props": props})
    categories = _categories_named(db, heading)
    if not categories:
        return (f"Recorded the heading '{heading}'. It names no conformance category of the catalog. Rows under it are still "
                "looked up by their number across every standard.")
    run(db, ADD_PRESENTS, {"id": section_id, "categories": categories})
    held = {k["id"]: f"{k['name']} ({k['family']})" for k in run(db, CATEGORIES)}
    return f"Recorded the heading '{heading}'. It names {_quoted(held[c] for c in categories)}."


# ---- criteria rows ---------------------------------------------------------

def record_reported_result(db, report_id, number: str, criterion_text: str, conformance_text: Optional[str] = None,
                           reported_text: Optional[str] = None, page: Optional[int] = None,
                           heading_text: Optional[str] = None) -> str:
    """Record the result one criteria row reports for one criterion. One call writes one result.

    Args:
        number: The criterion number the row prints, such as "1.4.3" or "302.1".
        criterion_text: The whole criteria cell as printed.
        conformance_text: The conformance level cell as printed.
        reported_text: The remarks and explanations cell as printed. Leave it out when the cell is empty.
        page: The page the row starts on.
        heading_text: The heading the row is printed under, exactly as passed to record_criteria_heading.
    """
    if (conformance_text or "").strip().lower() == NOT_EVALUATED:
        return "Nothing written. This row says the criterion was not evaluated. Call record_not_evaluated for it."
    section = _section(db, report_id, heading_text)
    found, held = _settle(db, report_id, number, section, criterion_text)
    if not held:
        return f"Nothing written. No standard in the catalog holds a criterion numbered '{number}'. Call record_unmatched_row for this row."
    if not found:
        return (_ambiguous(db, report_id, number, held, section, criterion_text, conformance_text, reported_text, page)
                + _no_heading(heading_text, section))
    if found["result_id"] or found["declared"]:
        return _already(number, found)
    result_id = f"{report_id}|{found['criterion_id']}|all"
    claim, placed = _placement(section, found)
    run(db, ADD_RESULT, {"report_id": report_id, "criterion_id": found["criterion_id"], "result_id": result_id, "standing": UNSET,
                         "claim": claim, "section_id": section["id"] if section else None,
                         "props": _present(reported_text=reported_text, page=page)})
    return (f"Recorded the result for {number} ({found['family']}: {found['name']})." + placed
            + _claim(db, report_id, result_id, conformance_text, page)
            + _cell_check(db, report_id, found, criterion_text, page, result_id) + _no_heading(heading_text, section))


def record_not_evaluated(db, report_id, number: str, criterion_text: str, conformance_text: str,
                         reported_text: Optional[str] = None, page: Optional[int] = None,
                         heading_text: Optional[str] = None) -> str:
    """Record that one criteria row says the criterion was not evaluated. Such a row reports no result.

    Args:
        number: The criterion number the row prints, such as "1.4.3".
        criterion_text: The whole criteria cell as printed.
        conformance_text: The conformance level cell as printed. It must say "Not Evaluated".
        reported_text: The remarks and explanations cell as printed. Leave it out when the cell is empty.
        page: The page the row starts on.
        heading_text: The heading the row is printed under, exactly as passed to record_criteria_heading.
    """
    text = (conformance_text or "").strip()
    if text.lower() != NOT_EVALUATED:
        return f"Nothing written. '{text}' does not say 'Not Evaluated'. Call record_reported_result for this row."
    section = _section(db, report_id, heading_text)
    found, held = _settle(db, report_id, number, section, criterion_text)
    if not held:
        return f"Nothing written. No standard in the catalog holds a criterion numbered '{number}'. Call record_unmatched_row for this row."
    if not found:
        return (_ambiguous(db, report_id, number, held, section, criterion_text, conformance_text, reported_text, page)
                + _no_heading(heading_text, section))
    if found["result_id"] or found["declared"]:
        return _already(number, found)
    claim, placed = _placement(section, found)
    run(db, ADD_NOT_EVALUATED, {"report_id": report_id, "criterion_id": found["criterion_id"], "standing": UNSET, "printed_text": text,
                                "props": {**claim, **_present(reported_text=reported_text, page=page,
                                                              heading_text=heading_text if section else None)}})
    said = f"Recorded that {number} ({found['family']}: {found['name']}) is declared not evaluated." + placed
    if text != "Not Evaluated":
        run(db, COUNT_UP_DEVIATION, {"id": _deviation(db, report_id, "term_wording", text, printed_text=text, expected_text="Not Evaluated")})
        said += (f" The conformance cell prints '{text}'. The template writes this level 'Not Evaluated'. "
                 "The printed wording is kept and noted as a deviation (term_wording).")
    return said + _cell_check(db, report_id, found, criterion_text, page) + _no_heading(heading_text, section)


def record_unmatched_row(db, report_id, criterion_text: str, conformance_text: Optional[str] = None,
                         reported_text: Optional[str] = None, page: Optional[int] = None, number: Optional[str] = None,
                         heading_text: Optional[str] = None) -> str:
    """Record one criteria row that has no criterion of its own in any standard.

    Use it for a row with no criterion number, a row whose number no standard holds, and a row that
    repeats a criterion already recorded. Call it only after record_reported_result or record_not_evaluated
    says to, or when the row prints no number.

    Args:
        criterion_text: The whole criteria cell as printed.
        conformance_text: The conformance level cell as printed.
        reported_text: The remarks and explanations cell as printed. Leave it out when the cell is empty.
        page: The page the row starts on.
        number: The criterion number the row prints, when it prints one.
        heading_text: The heading the row is printed under, exactly as passed to record_criteria_heading.
    """
    section = _section(db, report_id, heading_text)
    found, held = _settle(db, report_id, number, section, criterion_text) if (number or "").strip() else (None, [])
    if found and not (found["result_id"] or found["declared"]):
        return (f"Nothing written. The catalog holds criterion {number} ({found['family']}: {found['name']}) and nothing is "
                "recorded for it yet. Call record_reported_result or record_not_evaluated for this row.")
    result_id, n = _unmatched_result(db, report_id, section, reported_text, page)
    printed = (criterion_text or "").strip() or (number or "").strip() or "(blank Criteria cell)"
    if found:
        _deviation(db, report_id, "repeated_criterion", f"{found['criterion_id']}|{n}", criterion_id=found["criterion_id"],
                   result_id=result_id, page=page, printed_text=printed)
        said = (f"Recorded the row. Criterion {number} already has a row, so this one is kept as a second row with no criterion "
                "of its own and noted as a deviation (repeated_criterion).")
    else:
        _deviation(db, report_id, "unmatched_row", str(n), result_id=result_id, page=page, printed_text=printed)
        said = (f"Recorded the row. No standard in the catalog holds a criterion for '{_flat(printed)[:120]}', so the row is kept "
                "with no criterion of its own and noted as a deviation (unmatched_row).")
    return said + _claim(db, report_id, result_id, conformance_text, page) + _no_heading(heading_text, section)


# ---- the end ---------------------------------------------------------------

def _matched(db, report_id, version_text):
    """The template whose response rows best fit the criteria the document claims: (edition row, reason). None when nothing is claimed."""
    claimed = run(db, CLAIMED, {"report_id": report_id})[0]["n"]
    if not claimed:
        return None, "The document claims no criterion, so no template can be fitted to it."
    fits = run(db, FIT, {"report_id": report_id})
    same_version = [f for f in fits if _key(f["version"]) == _key(version_text)]
    if same_version:
        pool, among = same_version, f"the templates of version {same_version[0]['version']}, which the document prints"
    else:
        pool, among = fits, "every template, because the document prints no version the catalog holds"
    for f in pool:
        f["score"] = f["answered"] / (f["asked"] + claimed - f["answered"])
    best = sorted(pool, key=lambda f: (f["score"], f["version"], f["id"]))[-1]
    return best, (f"Of {among}, {best['id']} fits best. The document claims {claimed} criteria. That template asks for "
                  f"{best['asked']} answers, and the document gives {best['answered']} of them.")


def finish_reading(db, report_id) -> str:
    """Say that the whole document has been read and recorded. Call it once, last.

    From then on, anything not recorded counts as something the document does not print.
    Do not call it if any part of the document could not be read.
    """
    declared, lines = _declared(db, report_id)
    printed = f"edition '{lines['edition'] or '(none recorded)'}', version '{lines['version'] or '(none recorded)'}'"
    said = "The report is marked as read in full."
    if declared:
        run(db, LINK_DECLARED, {"report_id": report_id, "edition_id": declared["id"]})
        reason = f"The document prints {printed}, which names the {declared['id']} template."
        if lines["edition"] != declared["name"] or lines["version"] != declared["version"]:
            _deviation(db, report_id, "edition_line_wording", "edition",
                       printed_text=f"{lines['edition']}, VPAT version {lines['version']}",
                       expected_text=f"{declared['name']}, VPAT version {declared['version']}")
            reason += " The template words it differently, and that is noted as a deviation (edition_line_wording)."
    else:
        reason = (f"The document prints {printed}. An edition line and a version that together name one template of the catalog "
                  "are needed, so no template is declared.")
    said += " " + reason
    decisions.record(db, report_id, STAGE, "declared_edition", decided=declared["id"] if declared else "none", reason=reason,
                     made_by="program", printed_text=" | ".join(t for t in (lines["edition"], lines["version"]) if t))

    best, why = _matched(db, report_id, lines["version"])
    if best:
        run(db, LINK_MATCHED, {"report_id": report_id, "edition_id": best["id"]})
    decisions.record(db, report_id, STAGE, "matched_edition", decided=best["id"] if best else "none", reason=why, made_by="program")
    said += " " + why

    # Each claim's standing is measured against the template the document names. With none named, it stays as written.
    for statement in (STANDING_OF_RESULTS, STANDING_OF_NOT_EVALUATED, STANDING_OF_STANDARDS):
        run(db, statement, {"report_id": report_id})
    standings = run(db, STANDINGS, {"report_id": report_id})[0]["standings"]
    if declared:
        inside, outside = standings.count("in_declared_template"), standings.count("outside_declared_template")
        said += f" Criteria claimed: {len(standings)}, {inside} asked for by the declared template, {outside} outside it."
    measured = declared or best
    if measured:
        unreported = run(db, UNREPORTED, {"report_id": report_id, "edition_id": measured["id"]})[0]["n"]
        said += (f" Measured against the {'declared' if declared else 'best fitting'} template {measured['id']}, "
                 f"{unreported} criteria it asks an answer for have no claim and count as unreported.")
    run(db, FINISH, {"report_id": report_id})
    return said


FUNCTIONS = [
    record_title, record_edition, record_template_version, record_name_of_product_version, record_report_date,
    record_contact_information, record_notes, record_legal_disclaimer, record_product_description,
    record_evaluation_methods, record_vendor_name, record_standard, record_criteria_heading,
    record_reported_result, record_not_evaluated, record_unmatched_row, finish_reading,
]
