// Every row of every criteria table, in order, with what the document reports for it.
MATCH (r:Report)-[:HAS_TABLE]->(t:CriteriaTable)-[:HAS_CRITERION]->(c:Criterion)
OPTIONAL MATCH (r)-[:REPORTS]->(x:ReportedResult)<-[:HAS_REPORTED_RESULT]-(c)
OPTIONAL MATCH (x)-[k:CLAIMS_CONFORMANCE]->(:ConformanceTerm)
OPTIONAL MATCH (r)-[n:DECLARES_NOT_EVALUATED]->(c)
OPTIONAL MATCH (r)-[:HAS_DEVIATION]->(d:Deviation {kind: 'criterion_cell_differs'})-[:ABOUT_CRITERION]->(c)
RETURN t.id AS table_id, c.position AS position, c.number AS number, c.template_text AS template_text,
       c.row_kind AS row_kind, c.instruction AS instruction, d.printed_text AS printed_cell,
       coalesce(k.printed_text, n.printed_text) AS conformance, coalesce(x.reported_text, n.reported_text) AS remarks,
       (x IS NOT NULL OR n IS NOT NULL) AS reported, coalesce(x.page, n.page) AS page
ORDER BY t.position, position
