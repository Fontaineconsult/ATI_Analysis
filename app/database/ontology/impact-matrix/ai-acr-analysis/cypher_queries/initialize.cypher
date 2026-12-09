// What stage 00 added: the report, the skeleton it was built on, its product, and the size of the skeleton. One row per report.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:EXPECTS_EDITION]->(e:Edition)
OPTIONAL MATCH (r)-[:DESCRIBES]->(p:Product)
OPTIONAL MATCH (r)-[:HAS_TABLE]->(t:CriteriaTable)
OPTIONAL MATCH (t)-[:HAS_CRITERION]->(c:Criterion)
RETURN r.id AS hash, r.source_sha256 AS source_sha256, r.parse_status AS status,
       r.source_file AS source_file, r.page_count AS page_count,
       e.id AS skeleton_edition,
       p IS NOT NULL AS has_product, p.name AS product_name,
       count(DISTINCT t) AS criteria_tables, count(DISTINCT c) AS criteria
