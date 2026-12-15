// The claims the document makes on criteria one template does not ask for, by category.
// Parameter: $p.template, a Template id, or null for every claim.
MATCH (r:Report)
MATCH (k:ConformanceCategory)-[:HAS_CRITERION]->(c:Criterion)
WHERE $p.template IS NULL OR NOT EXISTS { (:Template {id: $p.template})-[:INCLUDES_CRITERION]->(c) }
OPTIONAL MATCH (r)-[:REPORTS]->(x:ReportedResult)<-[h:HAS_REPORTED_RESULT]-(c)
OPTIONAL MATCH (r)-[n:DECLARES_NOT_EVALUATED]->(c)
WITH k, c, x, h, n WHERE x IS NOT NULL OR n IS NOT NULL
OPTIONAL MATCH (r:Report)-[:HAS_DEVIATION]->(d:Deviation {kind: 'criterion_cell_differs'})-[:ABOUT_CRITERION]->(c)
RETURN k.family AS standard, k.name AS category, k.position AS category_position, c.position AS position,
       c.id AS criterion_id, c.number AS number, c.name AS name, d.printed_text AS printed_cell,
       coalesce(coalesce(x.conformance_text, head([(x)-[cc:CLAIMS_CONFORMANCE]->(:ConformanceTerm) | cc.printed_text])), n.printed_text) AS conformance, (n IS NOT NULL) AS not_evaluated, x.template_row AS template_row, [(x)-[cc:CLAIMS_CONFORMANCE]->(t:ConformanceTerm) | {level: t.name, id: t.id, component: cc.component, fit: cc.fit, printed: cc.printed_text}] AS claims, x.template_row_text AS template_row_text, coalesce(x.remarks_text, n.remarks_text) AS remarks,
       coalesce(x.page, n.page) AS page, coalesce(h.standing, n.standing) AS standing, coalesce(h.placement, n.placement) AS placement
ORDER BY category_position, position
