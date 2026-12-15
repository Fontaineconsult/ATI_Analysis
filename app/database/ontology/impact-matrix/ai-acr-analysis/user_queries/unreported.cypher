// The criteria a template asks an answer for that the document makes no claim on, one row each.
// Each is a LEAVES_UNCLAIMED edge. 'row' says what the document prints for the criterion's row, and 'outcome' says what
// else in the document speaks to it. Both are values of that edge in the schema. An outcome of 'not_reported', or none
// on a graph stage 02 has not run on, is a criterion the document is silent on.
// 'category_printed_as' is how the document prints the criterion's category, a value of CategoryLayout.printed_as.
// Measured against the template the document names, or the best fitting one when it names none. No rows when there is neither.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e, declared IS NOT NULL AS is_declared
MATCH (r)-[u:LEAVES_UNCLAIMED]->(c:Criterion)<-[:HAS_CRITERION]-(k:ConformanceCategory), (e)-[i:INCLUDES_CRITERION]->(c)
RETURN e.id AS template, is_declared AS template_is_declared, r.read_status AS status,
       k.family AS standard, k.name AS category, c.number AS number, c.name AS criterion,
       u.row AS row, coalesce(u.outcome, 'not_reported') AS outcome, u.basis AS basis,
       head([(r)-[:HAS_CATEGORY_LAYOUT]->(l:CategoryLayout)-[:LAYOUT_OF]->(k) | l.printed_as]) AS category_printed_as
ORDER BY k.position, i.position
