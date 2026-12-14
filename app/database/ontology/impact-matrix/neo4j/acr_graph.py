"""The only write path into an ACR graph.

Each function runs one fixed statement with parameters, through the `relate-db`
package, which runs the database inside this process.
A caller, whether a rule-based reader or a model, chooses which function to call
and with what values. It never writes Cypher.

Rule the functions keep: a property is written only when the caller passes a
value for it. A value of None or an empty string is dropped before the statement
runs, so nothing is defaulted and nothing is stored blank. A missing property on
a report whose read_status is 'parsed' then means the document did not hold it.

Every report-side function refuses a report that is not in read_status
'parsing', and raises when its statement matched nothing.
"""
import atexit
import datetime
import json
import os
import shutil

import relate

FRONT_PAGE_FIELDS = {
    "title", "edition_text", "template_version_text", "name_of_product_version",
    "report_date_text", "report_date", "contact_information", "notes",
    "legal_disclaimer",
}
SOURCE_FIELDS = {"source_file", "source_sha256", "page_count", "parser", "text_sha256", "text_characters"}
RESULT_FIELDS = {"page", "remarks_text"}
DEVIATION_FIELDS = {"printed_text", "expected_text", "page", "count"}
# The schema beside this file is where the kinds of deviation are defined.
with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "schema.json"), encoding="utf-8") as _schema:
    DEVIATION_KINDS = set(json.load(_schema)["nodes"]["Deviation"]["properties"]["kind"]["one_of"])
NOT_EVALUATED = "not evaluated"  # the template term that reports no result


class GraphError(RuntimeError):
    pass


_OPEN = {}   # database path -> (connection, the preview features it was opened with)


def _key(db):
    return os.path.abspath(str(db))


def connection(db, preview=None):
    """The one open connection to a graph file. It is opened on first use and kept until close().

    A graph file takes one writer, and nothing else can read it while that writer
    is open. So every read and write in the process goes through this connection.
    """
    key = _key(db)
    held = _OPEN.get(key)
    if held and (preview is None or preview == held[1]):
        return held[0]
    if held:
        held[0].close()
    _OPEN[key] = (relate.connect(key, preview=preview), preview)
    return _OPEN[key][0]


def close(db=None):
    """Close the connection to one graph file, or to every file when none is named. Closing writes the file out."""
    for key in [_key(db)] if db is not None else list(_OPEN):
        held = _OPEN.pop(key, None)
        if held:
            held[0].close()


atexit.register(close)


def checkpoint(db):
    """Write what the connection holds out to the graph file."""
    connection(db).flush()


def clone(source, target):
    """Copy a graph file. A graph file is one file, so a copy of it, once written out and closed, is a whole graph."""
    close(source)
    shutil.copyfile(str(source), str(target))


def _plain(value):
    """A returned value as the plain value JSON would hold: a date or a time as its ISO text."""
    if isinstance(value, dict):
        return {key: _plain(item) for key, item in value.items()}
    if isinstance(value, (list, tuple)):
        return [_plain(item) for item in value]
    if isinstance(value, (datetime.date, datetime.time)):
        return value.isoformat()
    if isinstance(value, relate.Temporal):
        return value.text   # a zoned datetime, which the package returns as its own type
    return value


def run(db, statement, params=None, preview=None):
    """Run one statement and return its rows as a list of dicts. The parameters are bound as $p."""
    try:
        cursor = connection(db, preview).execute(statement, {"p": params} if params is not None else None)
        return [_plain(row.data()) for row in cursor]
    except relate.Error as error:
        raise GraphError(f"{error}\nstatement: {statement}") from error


def read(db, statement, params=None):
    """Run one statement that may not change the graph, and return its rows.

    With no connection open, the file is opened read-only for this one statement. While the process holds the
    writer, the statement runs on it inside a transaction that is rolled back, so a write in it is undone.
    """
    bound = {"p": params} if params is not None else None
    held = _OPEN.get(_key(db))
    try:
        if not held:
            reader = relate.connect(_key(db), read_only=True)
            try:
                return [_plain(row.data()) for row in reader.execute(statement, bound)]
            finally:
                reader.close()
        writer = held[0]
        writer.autocommit = False
        try:
            return [_plain(row.data()) for row in writer.execute(statement, bound)]
        finally:
            writer.rollback()
            writer.autocommit = True
    except relate.Error as error:
        raise GraphError(f"{error}\nstatement: {statement}") from error


def present(values, allowed):
    """Keep the allowed keys that hold a value. Blank text counts as no value."""
    unknown = set(values) - allowed
    if unknown:
        raise GraphError(f"Not a field this function writes: {sorted(unknown)}")
    kept = {}
    for key, value in values.items():
        if isinstance(value, str):
            value = value.strip()
        if value is None or value == "" or value == []:
            continue
        kept[key] = value
    return kept


def _matched(rows, what):
    count = rows[0]["n"] if rows else 0
    if not count:
        raise GraphError(f"Nothing matched: {what}")
    return count


# Skeleton

def set_schema(db, schema_text):
    """Store the ontology document and turn it into constraints."""
    run(db, "CALL db.ontology.set($p.doc)", {"doc": schema_text}, preview="ontology")
    return run(db, "CALL db.ontology.apply() YIELD constraintsCreated RETURN constraintsCreated AS n", preview="ontology")[0]["n"]


# Report

def begin_report(db, report_id, source):
    """Claim the stub's empty report for one document and give it and its vendor and product real ids."""
    props = present(source, SOURCE_FIELDS)
    n = _matched(run(db, """
        MATCH (r:Report {id: 'stub', read_status: 'stub'})
        SET r.id = $p.report_id, r.read_status = 'parsing', r += $p.props
        RETURN count(r) AS n""", {"report_id": report_id, "props": props}), "a report in read_status 'stub'")
    run(db, """
        MATCH (r:Report {id: $p.report_id})-[:ISSUED_BY]->(v:ProductOwner), (r)-[:DESCRIBES]->(d:ProductName)
        SET v.id = $p.report_id + ':vendor', d.id = $p.report_id + ':product'""", {"report_id": report_id})
    return n


def end_reading(db, report_id, status):
    """Move a report out of 'parsing' to the status that says how its reading ended."""
    return _matched(run(db, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})
        SET r.read_status = $p.status RETURN count(r) AS n""", {"report_id": report_id, "status": status}),
        f"report {report_id} in 'parsing'")


def set_front_page(db, report_id, labels_found, fields):
    """Write the front-page fields the document prints, and which labels it prints."""
    props = present(fields, FRONT_PAGE_FIELDS)
    report_date = props.pop("report_date", None)
    return _matched(run(db, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})
        SET r += $p.props, r.labels_found = $p.labels_found
        FOREACH (d IN CASE WHEN $p.report_date IS NULL THEN [] ELSE [$p.report_date] END | SET r.report_date = date(d))
        RETURN count(r) AS n""",
        {"report_id": report_id, "props": props, "labels_found": list(labels_found), "report_date": report_date}),
        f"report {report_id}")


def record_deviations(db, report_id, items):
    """Call out each place the document departs from the template, as a Deviation node.

    Each item is a dict with 'kind' (one of DEVIATION_KINDS), 'key' (what tells
    it apart from others of its kind) and any of 'printed_text', 'expected_text',
    'page', 'count', 'criterion_id', 'result_id'. Nothing non-standard is kept
    as an odd property on a standard node: it is written here.
    """
    rows = []
    for item in items:
        if item["kind"] not in DEVIATION_KINDS:
            raise GraphError(f"Not a deviation kind: {item['kind']}")
        props = present({k: item.get(k) for k in DEVIATION_FIELDS}, DEVIATION_FIELDS)
        props["kind"] = item["kind"]
        rows.append({"id": f"{report_id}|deviation|{item['kind']}|{item['key']}", "props": props,
                     "criterion_id": item.get("criterion_id"), "result_id": item.get("result_id")})
    if not rows:
        return 0
    run(db, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})
        UNWIND $p.rows AS row
        MERGE (d:Deviation {id: row.id})
        MERGE (r)-[:HAS_DEVIATION]->(d)
        SET d += row.props
        WITH d, row
        OPTIONAL MATCH (c:Criterion {id: row.criterion_id})
        FOREACH (_ IN CASE WHEN c IS NULL THEN [] ELSE [1] END | MERGE (d)-[:ABOUT_CRITERION]->(c))
        WITH d, row
        OPTIONAL MATCH (x:ReportedResult {id: row.result_id})
        FOREACH (_ IN CASE WHEN x IS NULL THEN [] ELSE [1] END | MERGE (d)-[:ABOUT_RESULT]->(x))""",
        {"report_id": report_id, "rows": rows})
    return len(rows)


def set_vendor_name(db, report_id, name):
    """Name the vendor from the report title."""
    props = present({"name": name}, {"name"})
    return _matched(run(db, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})-[:ISSUED_BY]->(v:ProductOwner)
        SET v += $p.props RETURN count(v) AS n""", {"report_id": report_id, "props": props}), "the report's vendor")


def set_product(db, report_id, fields):
    """Write the product fields the document prints: 'name' and 'description'."""
    props = present(fields, {"name", "description"})
    return _matched(run(db, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})-[:DESCRIBES]->(d:ProductName)
        SET d += $p.props RETURN count(d) AS n""", {"report_id": report_id, "props": props}), "the report's product")


def link_edition(db, report_id):
    """Link the report to the edition it names, when both printed lines match one.

    When the document names an edition or version the skeleton was not built
    from, no link is made and a 'template_mismatch' deviation says so.
    Returns 1 when linked, else 0.
    """
    rows = run(db, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})
        MATCH (e:Template) WHERE e.name = r.edition_text AND e.template_version = r.template_version_text
        MERGE (r)-[:USES_EDITION]->(e) RETURN count(e) AS n""", {"report_id": report_id})
    if rows and rows[0]["n"]:
        return 1
    seen = run(db, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})-[:EXPECTS_EDITION]->(e:Template)
        RETURN r.edition_text AS edition, r.template_version_text AS version, e.name AS e_edition, e.template_version AS e_version""",
        {"report_id": report_id})
    if seen and (seen[0]["edition"] or seen[0]["version"]):
        s = seen[0]
        record_deviations(db, report_id, [{
            "kind": "template_mismatch", "key": "edition",
            "printed_text": f"{s['edition'] or '(no edition line)'}, VPAT version {s['version'] or '(none printed)'}",
            "expected_text": f"{s['e_edition']}, VPAT version {s['e_version']}"}])
    return 0


def record_standard(db, report_id, standard_name, page, included_text, flags):
    """Fill the Applicable Standards slot for one standard.

    A row for a standard the skeleton has no slot for becomes an
    'unexpected_standard' deviation. Returns 1 when a slot was filled, else 0.
    """
    props = present({"page": page, "included_text": included_text, **flags},
                    {"page", "included_text", "level_a", "level_aa", "level_aaa", "included"})
    rows = run(db, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})-[c:COVERS]->(s:Standard {name: $p.name})
        SET c += $p.props RETURN count(c) AS n""", {"report_id": report_id, "name": standard_name, "props": props})
    if rows and rows[0]["n"]:
        return 1
    record_deviations(db, report_id, [{"kind": "unexpected_standard", "key": standard_name, "page": page,
                                       "printed_text": f"{standard_name} | {included_text or ''}".strip(" |")}])
    return 0


def record_table(db, report_id, heading_text, page, notes_label_found, notes):
    """Fill the slot for one criteria table.

    A heading the skeleton has no table for becomes an 'unexpected_table'
    deviation. Returns 1 when a slot was filled, else 0.
    """
    props = present({"page": page, "heading_text": heading_text, "notes": notes}, {"page", "heading_text", "notes"})
    props["notes_label_found"] = bool(notes_label_found)
    rows = run(db, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})-[h:HAS_TABLE]->(t:CriteriaTable {title: $p.heading})
        SET h += $p.props RETURN count(h) AS n""", {"report_id": report_id, "heading": heading_text, "props": props})
    if rows and rows[0]["n"]:
        return 1
    record_deviations(db, report_id, [{"kind": "unexpected_table", "key": heading_text, "page": page, "printed_text": heading_text}])
    return 0


def disclose_test_process(db, report_id, disclosed_text, page=None):
    """Record the testing the document says produced its results. Writes nothing when it discloses none."""
    props = present({"disclosed_text": disclosed_text, "page": page}, {"disclosed_text", "page"})
    if "disclosed_text" not in props:
        return 0
    return _matched(run(db, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})
        MERGE (t:TestProcess {id: $p.report_id + ':test-process'})
        MERGE (r)-[:DISCLOSES]->(t)
        SET t += $p.props RETURN count(t) AS n""", {"report_id": report_id, "props": props}), f"report {report_id}")


def record_results(db, report_id, rows):
    """Add one reported result for each criteria row of the document.

    Each row is a dict with 'table' (the heading it sits under), 'number' (the
    criterion number, or None), 'criterion_text' (the Criteria cell as printed),
    'conformance_text', 'remarks_text' and 'page'.

    A row whose table and number match a criterion of the skeleton becomes a
    result, and the criterion gets a HAS_REPORTED_RESULT edge to it. A criterion
    no row matches gets no result. A result holds only its page and reported
    text: the criterion is read through the edge, and the conformance level is
    the CLAIMS_CONFORMANCE edge.

    A row that says the criterion was not evaluated reports no result. It
    creates no ReportedResult: the report gets a DECLARES_NOT_EVALUATED edge to
    the criterion.

    Everything non-standard is called out as a Deviation: a row that matches no
    criterion, a criterion printed twice, a Criteria cell worded differently
    from the template, a conformance level outside the template's five, and a
    level written differently from the template.
    Returns (reported, unmatched, declared_not_evaluated, deviations).
    """
    def norm(text):
        return "\n".join(" ".join(line.split()) for line in (text or "").split("\n") if line.strip())

    seen, matched, extra, declared, deviations = {}, [], [], [], []
    for row in rows:
        key = (row.get("table"), row.get("number"))
        printed = (row.get("conformance_text") or "").strip()
        item = {"table": row.get("table"), "number": row.get("number"), "key": key,
                "props": present({k: row.get(k) for k in RESULT_FIELDS}, RESULT_FIELDS),
                "conformance": printed or None, "criterion_text": norm(row.get("criterion_text")),
                "page": row.get("page"), "repeat": bool(row.get("number")) and key in seen}
        if not row.get("number") or key in seen:
            extra.append(item)
        elif printed.lower() == NOT_EVALUATED:
            seen[key] = item
            item["edge"] = present({"printed_text": printed, "page": row.get("page"), "remarks_text": row.get("remarks_text")},
                                   {"printed_text", "page", "remarks_text"})
            declared.append(item)
        else:
            seen[key] = item
            matched.append(item)

    def place(items, statement, field):
        """Run a statement over rows that carry a table and number, and note the criterion each one matched."""
        if not items:
            return 0
        done = run(db, statement, {"report_id": report_id,
                                   "rows": [{"table": i["table"], "number": i["number"], "props": i[field]} for i in items]})
        for d in done:
            item = items[d["i"]]
            item["criterion_id"], item["result_id"] = d["criterion_id"], d.get("result_id")
            if item["criterion_text"] and d["expected"] and item["criterion_text"] != d["expected"]:
                deviations.append({"kind": "criterion_cell_differs", "key": d["criterion_id"], "criterion_id": d["criterion_id"],
                                   "result_id": d.get("result_id"), "page": item["page"],
                                   "printed_text": item["criterion_text"], "expected_text": d["expected"]})
        # A row whose number the skeleton does not hold under that table is kept with the unmatched rows.
        extra.extend(i for i in items if "criterion_id" not in i)
        return len(done)

    declared_n = place(declared, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})
        UNWIND range(0, size($p.rows) - 1) AS i
        WITH r, i, $p.rows[i] AS row
        MATCH (r)-[:HAS_TABLE]->(:CriteriaTable {title: row.table})-[:HAS_CRITERION]->(c:Criterion {number: row.number})
        MERGE (r)-[d:DECLARES_NOT_EVALUATED]->(c)
        SET d += row.props
        RETURN i, c.id AS criterion_id, c.template_text AS expected""", "edge")
    reported_n = place(matched, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})
        UNWIND range(0, size($p.rows) - 1) AS i
        WITH r, i, $p.rows[i] AS row
        MATCH (r)-[:HAS_TABLE]->(:CriteriaTable {title: row.table})-[:HAS_CRITERION]->(c:Criterion {number: row.number})
        MERGE (x:ReportedResult {id: $p.report_id + '|' + c.id + '|all'})
        MERGE (r)-[:REPORTS]->(x)
        MERGE (c)-[:HAS_REPORTED_RESULT]->(x)
        SET x += row.props
        RETURN i, c.id AS criterion_id, c.template_text AS expected, x.id AS result_id""", "props")

    # Rows with no criterion of their own: results no criterion points at, each with a deviation that says why.
    for n, item in enumerate(extra, start=1):
        item["result_id"] = f"{report_id}|unmatched|{n}|all"
        first = seen.get(item["key"]) if item["repeat"] else None
        if first and first.get("criterion_id"):
            deviations.append({"kind": "repeated_criterion", "key": f"{first['criterion_id']}|{n}", "page": item["page"],
                               "criterion_id": first["criterion_id"], "result_id": item["result_id"],
                               "printed_text": item["criterion_text"] or item["number"]})
        else:
            deviations.append({"kind": "unmatched_row", "key": str(n), "page": item["page"], "result_id": item["result_id"],
                               "printed_text": item["criterion_text"] or "(blank Criteria cell)"})
    if extra:
        run(db, """
            MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})
            UNWIND $p.rows AS row
            CREATE (r)-[:REPORTS]->(x:ReportedResult {id: row.id})
            SET x += row.props""", {"report_id": report_id, "rows": [{"id": e["result_id"], "props": e["props"]} for e in extra]})

    # The conformance level lives on the CLAIMS_CONFORMANCE edge only. A printed level the template
    # does not define gets its own term, so the edge still exists, and a deviation calls it out.
    template_terms = {t["name"].lower(): t["name"] for t in run(db, "MATCH (t:ConformanceTerm {in_template: true}) RETURN t.name AS name")}
    claims = [{"id": i["result_id"], "text": i["conformance"], "page": i["page"]}
              for i in matched + extra if i.get("result_id") and i["conformance"]]
    wording = {}
    for claim in claims + [{"text": d["edge"]["printed_text"]} for d in declared if "criterion_id" in d]:
        expected = template_terms.get(claim["text"].lower())
        if expected is None:
            deviations.append({"kind": "term_outside_template", "key": claim["id"], "result_id": claim["id"],
                               "page": claim["page"], "printed_text": claim["text"]})
        elif expected != claim["text"]:
            entry = wording.setdefault(claim["text"], {"kind": "term_wording", "key": claim["text"], "printed_text": claim["text"],
                                                       "expected_text": expected, "count": 0})
            entry["count"] += 1
    deviations.extend(wording.values())
    if claims:
        run(db, """
            UNWIND $p.rows AS row
            WITH DISTINCT toLower(row.text) AS key, row.text AS text
            WHERE NOT EXISTS { MATCH (t:ConformanceTerm) WHERE toLower(t.name) = key }
            WITH key, collect(text)[0] AS text
            CREATE (:ConformanceTerm {id: 'other:' + key, name: text, in_template: false})""", {"rows": claims})
        run(db, """
            UNWIND $p.rows AS row
            MATCH (x:ReportedResult {id: row.id})
            MATCH (t:ConformanceTerm) WHERE toLower(t.name) = toLower(row.text)
            MERGE (x)-[k:CLAIMS_CONFORMANCE]->(t) SET k.printed_text = row.text""", {"rows": claims})

    record_deviations(db, report_id, deviations)
    return reported_n, len(extra), declared_n, len(deviations)


def finish_report(db, report_id):
    """Mark the document as read in full. From here a missing property is an absence."""
    return _matched(run(db, """
        MATCH (r:Report {id: $p.report_id, read_status: 'parsing'})
        SET r.read_status = 'parsed' RETURN count(r) AS n""", {"report_id": report_id}), f"report {report_id} in 'parsing'")
