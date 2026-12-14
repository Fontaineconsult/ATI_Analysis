// What stage 00 added: the report, its source file and its product, and the size of the catalog it sits on. One row per report.
// 'claims' is 0 after stage 00: every criterion of the catalog starts unclaimed.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DESCRIBES]->(p:ProductName)
RETURN r.id AS hash, r.source_sha256 AS source_sha256, r.read_status AS status,
       r.source_file AS source_file, r.page_count AS page_count,
       r.text_characters AS text_characters, r.text_sha256 AS text_sha256,
       p IS NOT NULL AS has_product, p.name AS product_name,
       COUNT { (:Template) } AS templates, COUNT { (:Standard) } AS standards,
       COUNT { (:ConformanceCategory) } AS categories, COUNT { (:Criterion) } AS criteria,
       COUNT { (:Criterion)-[:HAS_REPORTED_RESULT]->(:ReportedResult) } + COUNT { (r)-[:DECLARES_NOT_EVALUATED]->(:Criterion) } AS claims
