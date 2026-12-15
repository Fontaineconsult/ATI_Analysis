// The criteria a template asks an answer for that the document makes no claim on.
// Measured against the template the document names, or the best fitting one when it names none. No rows when there is neither.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e, declared IS NOT NULL AS is_declared
MATCH (e)-[i:INCLUDES_CRITERION {row_kind: 'response'}]->(c:Criterion)<-[:HAS_CRITERION]-(k:ConformanceCategory)
WHERE NOT EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult) } AND NOT EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) }
RETURN e.id AS template, is_declared AS template_is_declared, r.read_status AS status,
       k.family AS standard, k.name AS category, c.number AS number, c.name AS criterion
ORDER BY k.position, i.position
