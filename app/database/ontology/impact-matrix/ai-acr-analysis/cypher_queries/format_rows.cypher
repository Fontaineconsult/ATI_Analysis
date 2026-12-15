// Every row one template asks for, in that template's order, with what the document reports for it.
// Parameter: $p.template, a Template id such as 'INT-2.5'.
MATCH (r:Report)
MATCH (e:Template {id: $p.template})-[ik:INCLUDES_CATEGORY]->(k:ConformanceCategory)-[:HAS_CRITERION]->(c:Criterion)<-[i:INCLUDES_CRITERION]-(e)
OPTIONAL MATCH (r)-[:REPORTS]->(x:ReportedResult)<-[h:HAS_REPORTED_RESULT]-(c)
OPTIONAL MATCH (r)-[n:DECLARES_NOT_EVALUATED]->(c)
OPTIONAL MATCH (r)-[:HAS_DEVIATION]->(d:Deviation {kind: 'criterion_cell_differs'})-[:ABOUT_CRITERION]->(c)
OPTIONAL MATCH (r)-[u:LEAVES_UNCLAIMED]->(c)
OPTIONAL MATCH (g:ConformanceCategory)-[:HEADED_BY]->(c)
OPTIONAL MATCH (g)-[:SUBCATEGORY_OF*]->(above:ConformanceCategory {kind: 'group'})
WITH r, e, ik, k, c, i, x, h, n, d, g, u, count(above) AS depth
RETURN g.name AS group_name, depth AS group_depth, c.provision_kind AS provision_kind, k.id AS category_id, ik.heading AS heading, ik.report_section AS report_section, ik.position AS category_position,
       i.position AS position, c.id AS criterion_id, c.number AS number, i.template_text AS template_text,
       i.row_kind AS row_kind, i.instruction AS instruction, d.printed_text AS printed_cell,
       coalesce(coalesce(x.conformance_text, head([(x)-[cc:CLAIMS_CONFORMANCE]->(:ConformanceTerm) | cc.printed_text])), n.printed_text) AS conformance, (n IS NOT NULL) AS not_evaluated, x.template_row AS template_row, [(x)-[cc:CLAIMS_CONFORMANCE]->(t:ConformanceTerm) | {level: t.name, id: t.id, component: cc.component, fit: cc.fit, printed: cc.printed_text}] AS claims, x.template_row_text AS template_row_text, coalesce(x.remarks_text, n.remarks_text) AS remarks,
       u.row AS unclaimed_row, CASE WHEN u IS NULL THEN null ELSE coalesce(u.outcome, 'not_reported') END AS outcome,
       (x IS NOT NULL OR n IS NOT NULL) AS reported, coalesce(h.placement, n.placement) AS placement, coalesce(x.page, n.page) AS page
ORDER BY category_position, position
