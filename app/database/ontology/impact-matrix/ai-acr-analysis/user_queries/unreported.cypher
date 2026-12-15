// The criteria a template asks an answer for that the document makes no claim on, one row each.
// A criterion is listed when no row claims a level for it and it is not declared not evaluated.
// 'spoken_to_by' says how the document speaks to it outside a row: 'heading note', 'standards table' or 'carried claim'.
// 'category_printed_as' is how the document prints the criterion's category, a value of CategoryLayout.printed_as.
// 'spoken_to_by' is null for a criterion the document is silent on, which is what conformance_counts calls 'Not reported'.
// Measured against the template the document names, or the best fitting one when it names none. No rows when there is neither.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e, declared IS NOT NULL AS is_declared
MATCH (e)-[i:INCLUDES_CRITERION {row_kind: 'response'}]->(c:Criterion)<-[:HAS_CRITERION]-(k:ConformanceCategory)
WHERE NOT EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm) } AND NOT EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) }
RETURN e.id AS template, is_declared AS template_is_declared, r.read_status AS status,
       k.family AS standard, k.name AS category, c.number AS number, c.name AS criterion,
       EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult) } AS row_printed,
       head([(r)-[:HAS_CATEGORY_LAYOUT]->(l:CategoryLayout)-[:LAYOUT_OF]->(k) | l.printed_as]) AS category_printed_as,
       CASE WHEN EXISTS { (:PrintedSection)-[:HAS_STATEMENT]->(:SectionStatement)-[:COVERS_CRITERION]->(c) } THEN 'heading note'
            WHEN EXISTS { (r)-[:HAS_SCOPE_STATEMENT]->(:SectionStatement)-[:COVERS_CRITERION]->(c) } THEN 'standards table'
            WHEN EXISTS { (c)-[:HAS_CARRIED_CLAIM]->(:CarriedClaim) } THEN 'carried claim' END AS spoken_to_by
ORDER BY k.position, i.position
