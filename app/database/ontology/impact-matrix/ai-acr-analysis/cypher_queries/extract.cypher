// What stage 01 added, one row per report: the front page, and the counts of what was recorded.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:ISSUED_BY]->(v:Vendor)
OPTIONAL MATCH (r)-[:DESCRIBES]->(p:Product)
OPTIONAL MATCH (r)-[:DISCLOSES]->(t:TestProcess)
RETURN r.parse_status AS status, r.title AS title, r.edition_text AS edition, r.template_version_text AS template_version,
       r.name_of_product_version AS name_of_product_version, r.report_date_text AS report_date_text,
       r.report_date AS report_date, r.contact_information AS contact_information, r.notes AS notes,
       r.labels_found AS labels_found, v.name AS vendor_name, p.description AS product_description,
       t.disclosed_text AS evaluation_methods,
       COUNT { (r)-[c:COVERS]->(:Standard) WHERE c.included_text IS NOT NULL } AS standards_rows,
       COUNT { (r)-[h:HAS_TABLE]->(:CriteriaTable) WHERE h.heading_text IS NOT NULL } AS tables_found,
       COUNT { (r)-[:REPORTS]->(:ReportedResult)<-[:HAS_REPORTED_RESULT]-(:Criterion) } AS criteria_with_result,
       COUNT { (r)-[:DECLARES_NOT_EVALUATED]->(:Criterion) } AS criteria_not_evaluated,
       COUNT { (r)-[:REPORTS]->(x:ReportedResult) WHERE NOT (x)<-[:HAS_REPORTED_RESULT]-(:Criterion) } AS unmatched_rows,
       COUNT { (r)-[:HAS_DEVIATION]->(:Deviation) } AS deviations
