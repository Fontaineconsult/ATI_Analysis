"""Absence and quality checks over a filled ACR graph.

Every check reads the graph and returns the rows that fail it. An empty result
means the check passed. Absence checks only mean something on a report whose
parse_status is 'parsed', so each one asks for that.

Usage: python acr_checks.py <acr.rl>
"""
import sys

import acr_graph

PARSED = "MATCH (r:Report {parse_status: 'parsed'}) "

CHECKS = [
    # What the document does not hold
    ("absence", "front-page label not printed", PARSED + """
        UNWIND ['Name of Product/Version', 'Report Date', 'Product Description', 'Contact Information', 'Notes', 'Evaluation Methods Used'] AS label
        WITH r, label WHERE NOT label IN coalesce(r.labels_found, [])
        RETURN label"""),
    ("absence", "front-page label printed with nothing after it", PARSED + """
        MATCH (r)-[:DESCRIBES]->(d:Product)
        OPTIONAL MATCH (r)-[:DISCLOSES]->(p:TestProcess)
        UNWIND [['Name of Product/Version', r.name_of_product_version], ['Report Date', r.report_date_text],
                ['Product Description', d.description], ['Contact Information', r.contact_information],
                ['Notes', r.notes], ['Evaluation Methods Used', p.disclosed_text]] AS pair
        WITH r, pair WHERE pair[0] IN coalesce(r.labels_found, []) AND pair[1] IS NULL
        RETURN pair[0] AS label"""),
    ("absence", "title, edition line, template version or legal disclaimer not printed", PARSED + """
        UNWIND [['title', r.title], ['edition line', r.edition_text], ['template version', r.template_version_text],
                ['legal disclaimer', r.legal_disclaimer]] AS pair
        WITH pair WHERE pair[1] IS NULL RETURN pair[0] AS missing"""),
    ("absence", "report date printed but not a full date", PARSED + """
        WITH r WHERE r.report_date_text IS NOT NULL AND r.report_date IS NULL
        RETURN r.report_date_text AS printed"""),
    ("absence", "standard with no row in the Applicable Standards table", PARSED + """
        MATCH (r)-[c:COVERS]->(s:Standard) WHERE c.page IS NULL RETURN s.name AS standard"""),
    ("absence", "standards row that does not state yes or no for a level", PARSED + """
        MATCH (r)-[c:COVERS]->(s:Standard {has_levels: true}) WHERE c.page IS NOT NULL
        UNWIND [['A', c.level_a], ['AA', c.level_aa], ['AAA', c.level_aaa]] AS pair
        WITH s, c, pair WHERE pair[1] IS NULL
        RETURN s.name AS standard, pair[0] AS level, c.included_text AS printed"""),
    ("absence", "criteria table whose heading was not found", PARSED + """
        MATCH (r)-[h:HAS_TABLE]->(t:CriteriaTable) WHERE h.page IS NULL RETURN t.title AS table"""),
    ("absence", "criteria table with no notes", PARSED + """
        MATCH (r)-[h:HAS_TABLE]->(t:CriteriaTable) WHERE h.page IS NOT NULL AND h.notes IS NULL
        RETURN t.title AS table, h.notes_label_found AS notes_label_printed ORDER BY t.position"""),
    ("absence", "results reported with no test process disclosed", PARSED + """
        MATCH (r)-[:REPORTS]->(x:ReportedResult) WHERE NOT (r)-[:DISCLOSES]->(:TestProcess)
        WITH count(x) AS n WHERE n > 0 RETURN n AS results_with_no_disclosed_process"""),
    ("absence", "criterion the document says nothing about", PARSED + """
        MATCH (r)-[:HAS_TABLE]->(t:CriteriaTable)-[:HAS_CRITERION]->(c:Criterion {row_kind: 'response'})
        WHERE NOT (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult) AND NOT (r)-[:DECLARES_NOT_EVALUATED]->(c)
        RETURN t.title AS table, c.number AS criterion, c.name AS name ORDER BY t.position, c.position"""),
    ("absence", "criteria with no result because the document declares them not evaluated, by table", PARSED + """
        MATCH (r)-[d:DECLARES_NOT_EVALUATED]->(c:Criterion)<-[:HAS_CRITERION]-(t:CriteriaTable)
        WITH t, count(c) AS criteria, count(d.reported_text) AS with_a_reason ORDER BY t.position
        RETURN t.title AS table, criteria, with_a_reason"""),
    ("absence", "result that claims no conformance level", PARSED + """
        MATCH (r)-[:REPORTS]->(x:ReportedResult) WHERE NOT (x)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm)
        OPTIONAL MATCH (c:Criterion)-[:HAS_REPORTED_RESULT]->(x)
        RETURN c.number AS criterion, x.id AS result, x.page AS page ORDER BY page"""),
    ("absence", "results with no reported text, by table and claimed conformance", PARSED + """
        MATCH (r)-[:HAS_TABLE]->(t:CriteriaTable)-[:HAS_CRITERION]->(:Criterion)-[:HAS_REPORTED_RESULT]->(x:ReportedResult)
        WHERE x.reported_text IS NULL
        OPTIONAL MATCH (x)-[:CLAIMS_CONFORMANCE]->(term:ConformanceTerm)
        RETURN t.title AS table, term.name AS conformance, count(x) AS rows ORDER BY table, conformance"""),
    ("absence", "product name or version not yet split from the printed field", PARSED + """
        MATCH (r)-[:DESCRIBES]->(d:Product)
        UNWIND [['product name', d.name], ['product version', r.product_version]] AS pair
        WITH r, pair WHERE pair[1] IS NULL
        RETURN pair[0] AS missing, r.name_of_product_version AS printed_field"""),

    # Where the document departs from the template: every Deviation node
    ("deviation", "departures from the template", PARSED + """
        MATCH (r)-[:HAS_DEVIATION]->(d:Deviation)
        OPTIONAL MATCH (d)-[:ABOUT_CRITERION]->(c:Criterion)
        WITH d, c ORDER BY d.kind, d.page, c.number
        RETURN d.kind AS kind, c.number AS criterion, d.page AS page, d.count AS rows,
               d.printed_text AS printed, d.expected_text AS template"""),

    # Whether what it holds is sound
    ("quality", "'Not Evaluated' outside the Level AAA table", PARSED + """
        MATCH (t:ConformanceTerm {id: 'not-evaluated'})
        MATCH (r)-[d:DECLARES_NOT_EVALUATED]->(c:Criterion) WHERE NOT c.level IN t.allowed_levels
        RETURN c.number AS criterion, c.level AS level, d.page AS page"""),
    ("quality", "'Partially Supports' or 'Does Not Support' with no reported text", PARSED + """
        MATCH (r)-[:REPORTS]->(x:ReportedResult)-[:CLAIMS_CONFORMANCE]->(t:ConformanceTerm)
        WHERE t.id IN ['partially-supports', 'does-not-support'] AND x.reported_text IS NULL
        MATCH (c:Criterion)-[:HAS_REPORTED_RESULT]->(x)
        RETURN c.number AS criterion, t.name AS conformance, x.page AS page"""),
    ("quality", "'Not Applicable' with no reason", PARSED + """
        MATCH (r)-[:REPORTS]->(x:ReportedResult)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm {id: 'not-applicable'})
        WHERE x.reported_text IS NULL
        MATCH (c:Criterion)-[:HAS_REPORTED_RESULT]->(x) RETURN c.number AS criterion, x.page AS page"""),
    ("quality", "answer departs from the one the template prints", PARSED + """
        MATCH (r)-[:REPORTS]->(x:ReportedResult)<-[:HAS_REPORTED_RESULT]-(c:Criterion) WHERE c.template_answer IS NOT NULL
        OPTIONAL MATCH (x)-[k:CLAIMS_CONFORMANCE]->(t:ConformanceTerm)
        WITH r, x, c, t, k WHERE t IS NULL OR t.name <> c.template_answer
        OPTIONAL MATCH (r)-[cov:COVERS]->(s:Standard) WHERE s.version IN c.wcag_versions AND (cov.level_a OR cov.level_aa)
        RETURN c.number AS criterion, c.template_answer AS template_answer, k.printed_text AS printed,
               c.template_note AS template_note, collect(s.name) AS standards_claimed_that_hold_it"""),
    ("quality", "level marked 'No' in the standards table but its rows are evaluated", PARSED + """
        MATCH (r)-[cov:COVERS]->(s:Standard)
        UNWIND [['A', cov.level_a], ['AA', cov.level_aa], ['AAA', cov.level_aaa]] AS pair
        WITH r, pair WHERE pair[1] = false
        WITH r, collect(DISTINCT pair[0]) AS levels
        MATCH (r)-[:REPORTS]->(x:ReportedResult)<-[:HAS_REPORTED_RESULT]-(c:Criterion) WHERE c.level IN levels
        MATCH (x)-[:CLAIMS_CONFORMANCE]->(t:ConformanceTerm)
        RETURN c.level AS level, t.name AS conformance, count(x) AS rows"""),
    ("quality", "level marked 'Yes' in the standards table but criteria have no claimed level", PARSED + """
        MATCH (r)-[cov:COVERS]->(s:Standard)
        UNWIND [['A', cov.level_a], ['AA', cov.level_aa], ['AAA', cov.level_aaa]] AS pair
        WITH r, pair WHERE pair[1] = true
        WITH r, collect(DISTINCT pair[0]) AS levels
        MATCH (r)-[:HAS_TABLE]->(:CriteriaTable)-[:HAS_CRITERION]->(c:Criterion {row_kind: 'response'}) WHERE c.level IN levels
        OPTIONAL MATCH (c)-[:HAS_REPORTED_RESULT]->(x:ReportedResult)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm)
        OPTIONAL MATCH (r)-[d:DECLARES_NOT_EVALUATED]->(c)
        WITH c, x, d WHERE x IS NULL
        RETURN c.number AS criterion, c.level AS level,
               CASE WHEN d IS NULL THEN 'no claimed level' ELSE 'declared not evaluated' END AS why"""),
]


def run_checks(db):
    return [(group, title, acr_graph.run(db, statement)) for group, title, statement in CHECKS]


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    db = sys.argv[1]
    report = acr_graph.run(db, "MATCH (r:Report) RETURN r.id AS id, r.parse_status AS status, r.source_file AS file")
    print(f"{db}: {report}")
    group_seen = None
    for group, title, rows in run_checks(db):
        if group != group_seen:
            print(f"\n== {group}")
            group_seen = group
        print(f"[{'ok' if not rows else len(rows)}] {title}")
        for row in rows:
            print("      " + " | ".join(f"{k}: {v}" for k, v in row.items()))
