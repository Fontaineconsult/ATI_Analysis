"""The write functions of stage 01. Each one does one action with fixed Cypher.

Every function takes the graph file and the report id first, then the values
the document prints. The model is given the functions without those first two
arguments, so it can only write to the report it is reading.

One call writes one thing: one front page field, one standards row, one table
heading, one reported result. A function returns a sentence saying what it
wrote, or why it wrote nothing. The model reads that sentence.

A function never takes Cypher, a label or a property name from the model. The
statements are the constants in this file.
"""
import sys
from pathlib import Path
from typing import Literal, Optional

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "neo4j"))

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from acr_graph import run  # noqa: E402
import decisions  # noqa: E402

NOT_EVALUATED = "not evaluated"
EDITION_NAMES = ["WCAG Edition", "Revised Section 508 Edition", "EN 301 549 Edition", "International Edition"]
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
SET_STANDARD = REPORT + "MATCH (r)-[c:COVERS]->(s:Standard {name: $p.name}) SET c += $p.props RETURN count(c) AS n"
SET_TABLE = REPORT + "MATCH (r)-[h:HAS_TABLE]->(t:CriteriaTable {title: $p.heading}) SET h += $p.props RETURN count(h) AS n"
FIND_CRITERION = REPORT + """
    MATCH (r)-[:HAS_TABLE]->(:CriteriaTable)-[:HAS_CRITERION]->(c:Criterion {number: $p.number})
    OPTIONAL MATCH (r)-[:REPORTS]->(x:ReportedResult)<-[:HAS_REPORTED_RESULT]-(c)
    OPTIONAL MATCH (r)-[d:DECLARES_NOT_EVALUATED]->(c)
    RETURN c.id AS criterion_id, c.template_text AS template_text, x.id AS result_id, d IS NOT NULL AS declared,
           coalesce(x.page, d.page) AS recorded_page"""
ADD_RESULT = REPORT + """
    MATCH (c:Criterion {id: $p.criterion_id})
    MERGE (x:ReportedResult {id: $p.result_id})
    MERGE (r)-[:REPORTS]->(x)
    MERGE (c)-[:HAS_REPORTED_RESULT]->(x)
    SET x += $p.props RETURN count(x) AS n"""
COUNT_UNMATCHED = REPORT + "MATCH (r)-[:REPORTS]->(x:ReportedResult) WHERE x.id STARTS WITH $p.prefix RETURN count(x) AS n"
ADD_UNMATCHED_RESULT = REPORT + "CREATE (r)-[:REPORTS]->(x:ReportedResult {id: $p.result_id}) SET x += $p.props RETURN count(x) AS n"
ADD_NOT_EVALUATED = REPORT + """
    MATCH (c:Criterion {id: $p.criterion_id})
    MERGE (r)-[d:DECLARES_NOT_EVALUATED]->(c)
    SET d += $p.props RETURN count(d) AS n"""
FIND_TERM = "MATCH (t:ConformanceTerm) WHERE toLower(t.name) = toLower($p.text) RETURN t.name AS name, t.in_template AS in_template"
ADD_TERM = "CREATE (t:ConformanceTerm {id: 'other:' + toLower($p.text), name: $p.text, in_template: false}) RETURN count(t) AS n"
ADD_CLAIM = """
    MATCH (x:ReportedResult {id: $p.result_id})
    MATCH (t:ConformanceTerm) WHERE toLower(t.name) = toLower($p.text)
    MERGE (x)-[k:CLAIMS_CONFORMANCE]->(t) SET k.printed_text = $p.text RETURN count(k) AS n"""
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
COUNT_UP_DEVIATION = "MATCH (d:Deviation {id: $p.id}) SET d.count = coalesce(d.count, 0) + 1 RETURN d.count AS n"
FIND_EDITION = REPORT + """
    MATCH (r)-[:EXPECTS_EDITION]->(e:Edition)
    RETURN r.edition_text AS edition, r.template_version_text AS version, e.name AS e_edition,
           e.template_version AS e_version, e.code AS e_code"""
LINK_EDITION = REPORT + "MATCH (r)-[:EXPECTS_EDITION]->(e:Edition) MERGE (r)-[:USES_EDITION]->(e) RETURN count(e) AS n"
TEMPLATE_TERMS = "MATCH (t:ConformanceTerm {in_template: true}) RETURN t.name AS name"
TEMPLATE_STANDARDS = REPORT + "MATCH (r)-[:COVERS]->(s:Standard) RETURN s.name AS name ORDER BY s.id"
TEMPLATE_TABLES = REPORT + "MATCH (r)-[:HAS_TABLE]->(t:CriteriaTable) RETURN t.title AS name ORDER BY t.position"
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


def _names(db, statement, report_id=None):
    """What the skeleton holds, as a quoted list for a reply."""
    return ", ".join(f"'{row['name']}'" for row in run(db, statement, {"report_id": report_id}))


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
        return (f" The conformance cell prints '{text}'. The template's levels are {_names(db, TEMPLATE_TERMS)}. "
                "The printed text is kept as it is and noted as a deviation (term_outside_template).")
    if term[0]["name"] != text:
        run(db, COUNT_UP_DEVIATION, {"id": _deviation(db, report_id, "term_wording", text, printed_text=text, expected_text=term[0]["name"])})
        return (f" The conformance cell prints '{text}'. The template writes this level '{term[0]['name']}'. "
                "The printed wording is kept and noted as a deviation (term_wording).")
    return ""


def _cell_check(db, report_id, found, criterion_text, page, result_id=None):
    if _flat(criterion_text) and found["template_text"] and _flat(criterion_text) != _flat(found["template_text"]):
        _deviation(db, report_id, "criterion_cell_differs", found["criterion_id"], criterion_id=found["criterion_id"],
                   result_id=result_id, page=page, printed_text=criterion_text.strip(), expected_text=found["template_text"])
        return (f" The criteria cell prints '{_flat(criterion_text)}'. The template prints '{_flat(found['template_text'])}'. "
                "The difference is noted as a deviation (criterion_cell_differs).")
    return ""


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


# ---- standards and tables --------------------------------------------------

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
    done = run(db, SET_STANDARD, {"report_id": report_id, "name": name, "props": _present(included_text=included_text, page=page)})
    if done and done[0]["n"]:
        return f"Recorded the row for {name}."
    _deviation(db, report_id, "unexpected_standard", name, page=page, printed_text=f"{name} | {included_text or ''}".strip(" |"))
    return (f"The document's standards row is '{name}'. The template's rows are {_names(db, TEMPLATE_STANDARDS, report_id)}. "
            "None has that exact name, so the row is noted as a deviation (unexpected_standard) and no slot is filled.")


def record_criteria_table(db, report_id, heading_text: str, page: Optional[int] = None,
                          notes_label_printed: bool = False, notes: Optional[str] = None) -> str:
    """Record one criteria table: its heading and the notes printed under the heading.

    Args:
        heading_text: The table heading as printed, such as "Table 1: Success Criteria, Level A".
        page: The page the heading is printed on.
        notes_label_printed: True when a "Notes" label follows the heading, with or without text after it.
        notes: The text after that "Notes" label, when there is any.
    """
    heading = (heading_text or "").strip()
    if not heading:
        return "Nothing written: the heading is blank."
    props = {**_present(heading_text=heading, page=page, notes=notes), "notes_label_found": bool(notes_label_printed)}
    done = run(db, SET_TABLE, {"report_id": report_id, "heading": heading, "props": props})
    if done and done[0]["n"]:
        return f"Recorded the table '{heading}'."
    _deviation(db, report_id, "unexpected_table", heading, page=page, printed_text=heading)
    return (f"The document's table heading is '{heading}'. The template's tables are {_names(db, TEMPLATE_TABLES, report_id)}. "
            "None has that exact heading, so the heading is noted as a deviation (unexpected_table) and no slot is filled.")


# ---- criteria rows ---------------------------------------------------------

def record_reported_result(db, report_id, number: str, criterion_text: str, conformance_text: Optional[str] = None,
                           reported_text: Optional[str] = None, page: Optional[int] = None) -> str:
    """Record the result one criteria row reports for one criterion. One call writes one result.

    Args:
        number: The criterion number the row prints, such as "1.4.3".
        criterion_text: The whole criteria cell as printed.
        conformance_text: The conformance level cell as printed.
        reported_text: The remarks and explanations cell as printed. Leave it out when the cell is empty.
        page: The page the row starts on.
    """
    if (conformance_text or "").strip().lower() == NOT_EVALUATED:
        return "Nothing written. This row says the criterion was not evaluated. Call record_not_evaluated for it."
    found = run(db, FIND_CRITERION, {"report_id": report_id, "number": (number or "").strip()})
    if not found:
        return f"Nothing written. The template holds no criterion numbered '{number}'. Call record_unmatched_row for this row."
    found = found[0]
    if found["result_id"] or found["declared"]:
        return _already(number, found)
    result_id = f"{report_id}|{found['criterion_id']}|all"
    run(db, ADD_RESULT, {"report_id": report_id, "criterion_id": found["criterion_id"], "result_id": result_id,
                         "props": _present(reported_text=reported_text, page=page)})
    return (f"Recorded the result for {number}." + _claim(db, report_id, result_id, conformance_text, page)
            + _cell_check(db, report_id, found, criterion_text, page, result_id))


def record_not_evaluated(db, report_id, number: str, criterion_text: str, conformance_text: str,
                         reported_text: Optional[str] = None, page: Optional[int] = None) -> str:
    """Record that one criteria row says the criterion was not evaluated. Such a row reports no result.

    Args:
        number: The criterion number the row prints, such as "1.4.3".
        criterion_text: The whole criteria cell as printed.
        conformance_text: The conformance level cell as printed. It must say "Not Evaluated".
        reported_text: The remarks and explanations cell as printed. Leave it out when the cell is empty.
        page: The page the row starts on.
    """
    text = (conformance_text or "").strip()
    if text.lower() != NOT_EVALUATED:
        return f"Nothing written. '{text}' does not say 'Not Evaluated'. Call record_reported_result for this row."
    found = run(db, FIND_CRITERION, {"report_id": report_id, "number": (number or "").strip()})
    if not found:
        return f"Nothing written. The template holds no criterion numbered '{number}'. Call record_unmatched_row for this row."
    found = found[0]
    if found["result_id"] or found["declared"]:
        return _already(number, found)
    run(db, ADD_NOT_EVALUATED, {"report_id": report_id, "criterion_id": found["criterion_id"],
                                "props": _present(printed_text=text, reported_text=reported_text, page=page)})
    said = f"Recorded that {number} is declared not evaluated."
    if text != "Not Evaluated":
        run(db, COUNT_UP_DEVIATION, {"id": _deviation(db, report_id, "term_wording", text, printed_text=text, expected_text="Not Evaluated")})
        said += (f" The conformance cell prints '{text}'. The template writes this level 'Not Evaluated'. "
                 "The printed wording is kept and noted as a deviation (term_wording).")
    return said + _cell_check(db, report_id, found, criterion_text, page)


def record_unmatched_row(db, report_id, criterion_text: str, conformance_text: Optional[str] = None,
                         reported_text: Optional[str] = None, page: Optional[int] = None, number: Optional[str] = None) -> str:
    """Record one criteria row that has no criterion of its own in the template.

    Use it for a row with no criterion number, a row whose number the template does not hold, and a row that
    repeats a criterion already recorded. Call it only after record_reported_result or record_not_evaluated
    says to, or when the row prints no number.

    Args:
        criterion_text: The whole criteria cell as printed.
        conformance_text: The conformance level cell as printed.
        reported_text: The remarks and explanations cell as printed. Leave it out when the cell is empty.
        page: The page the row starts on.
        number: The criterion number the row prints, when it prints one.
    """
    prefix = f"{report_id}|unmatched|"
    n = run(db, COUNT_UNMATCHED, {"report_id": report_id, "prefix": prefix})[0]["n"] + 1
    result_id = f"{prefix}{n}|all"
    run(db, ADD_UNMATCHED_RESULT, {"report_id": report_id, "result_id": result_id, "props": _present(reported_text=reported_text, page=page)})
    found = run(db, FIND_CRITERION, {"report_id": report_id, "number": (number or "").strip()}) if (number or "").strip() else []
    printed = (criterion_text or "").strip() or (number or "").strip() or "(blank Criteria cell)"
    if found:
        _deviation(db, report_id, "repeated_criterion", f"{found[0]['criterion_id']}|{n}", criterion_id=found[0]["criterion_id"],
                   result_id=result_id, page=page, printed_text=printed)
        said = (f"Recorded the row. Criterion {number} already has a row, so this one is kept as a second row with no criterion "
                "of its own and noted as a deviation (repeated_criterion).")
    else:
        _deviation(db, report_id, "unmatched_row", str(n), result_id=result_id, page=page, printed_text=printed)
        said = (f"Recorded the row. The template holds no criterion for '{_flat(printed)[:120]}', so the row is kept with no "
                "criterion of its own and noted as a deviation (unmatched_row).")
    return said + _claim(db, report_id, result_id, conformance_text, page)


# ---- the end ---------------------------------------------------------------

def finish_reading(db, report_id) -> str:
    """Say that the whole document has been read and recorded. Call it once, last.

    From then on, anything not recorded counts as something the document does not print.
    Do not call it if any part of the document could not be read.
    """
    seen = run(db, FIND_EDITION, {"report_id": report_id})[0]
    printed = f"edition '{seen['edition'] or '(none recorded)'}', version '{seen['version'] or '(none recorded)'}'"
    skeleton = f"edition '{seen['e_edition']}', version '{seen['e_version']}'"
    chosen = decisions.find(db, report_id, "00_initialize", "edition")
    # The same template can be named in other words. It is the same edition when the printed line holds the
    # template's edition name. It is also the same when stage 00 read the document as that edition and the
    # printed line does not hold another edition's name. It is the same version when the two differ only in
    # spacing or capitals.
    names_another = any(_key(name) in _key(seen["edition"]) for name in EDITION_NAMES if name != seen["e_edition"])
    same_edition = bool(seen["edition"]) and (_key(seen["e_edition"]) in _key(seen["edition"]) or (
        not names_another and bool(chosen and chosen["decided"] == seen["e_code"])))
    same_version = bool(seen["version"]) and _key(seen["version"]) == _key(seen["e_version"])
    said = "The report is marked as read in full."
    if not (seen["edition"] or seen["version"]):
        said += f" No edition or version was recorded from the document. The skeleton was built from {skeleton}."
    elif same_edition and same_version:
        run(db, LINK_EDITION, {"report_id": report_id})
        if seen["edition"] == seen["e_edition"] and seen["version"] == seen["e_version"]:
            said += f" The document names {printed}, which is the template the skeleton was built from."
        else:
            _deviation(db, report_id, "edition_line_wording", "edition",
                       printed_text=f"{seen['edition']}, VPAT version {seen['version']}",
                       expected_text=f"{seen['e_edition']}, VPAT version {seen['e_version']}")
            said += (f" The document names {printed}. The template writes it {skeleton}. It is the same template in different "
                     "words, so the report is linked to it and the wording is noted as a deviation (edition_line_wording).")
    else:
        _deviation(db, report_id, "template_mismatch", "edition",
                   printed_text=f"{seen['edition'] or '(no edition line)'}, VPAT version {seen['version'] or '(none printed)'}",
                   expected_text=f"{seen['e_edition']}, VPAT version {seen['e_version']}")
        differs = " and ".join(what for what, same in (("edition", same_edition), ("version", same_version)) if not same)
        said += (f" The document names {printed}. The skeleton was built from {skeleton}. The {differs} is not the same, "
                 "and that is noted as a deviation (template_mismatch).")
        why = decisions.find(db, report_id, "00_initialize", "skeleton")
        if why:
            said += f" Stage 00 chose this skeleton for this reason: {why['reason']}"
    run(db, FINISH, {"report_id": report_id})
    return said


FUNCTIONS = [
    record_title, record_edition, record_template_version, record_name_of_product_version, record_report_date,
    record_contact_information, record_notes, record_legal_disclaimer, record_product_description,
    record_evaluation_methods, record_vendor_name, record_standard, record_criteria_table,
    record_reported_result, record_not_evaluated, record_unmatched_row, finish_reading,
]
