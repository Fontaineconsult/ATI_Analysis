// Each result whose remark points the reader to other criteria, with the criteria it points to.
MATCH (:Report)-[:REPORTS]->(x:ReportedResult)-[k:REFERS_TO]->(t:Criterion)
OPTIONAL MATCH (c:Criterion)-[:HAS_REPORTED_RESULT]->(x)
WITH c, x, t, k ORDER BY t.number
RETURN c.number AS number, c.name AS criterion, collect(t.number) AS refers_to, head(collect(k.basis)) AS basis, x.page AS page
ORDER BY page, number
