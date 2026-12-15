// Stage 02 input: the criteria the measured template asks an answer for that no row claims a level for and no
// declaration marks as not evaluated, with their category. The row is blank, holds the template's own text, or is not printed.
// The measured template is the declared one, or the best fit when none is declared.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
MATCH (e)-[:INCLUDES_CRITERION {row_kind: 'response'}]->(c:Criterion)<-[:HAS_CRITERION]-(k:ConformanceCategory)
WHERE NOT EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm) } AND NOT EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) }
RETURN e.id AS template, c.id AS criterion_id, c.number AS number, k.id AS category_id
