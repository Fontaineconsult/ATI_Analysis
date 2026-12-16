// What stage 02 found in each result's remark: the views of the sample it names, each with the basis of the match, and the criteria it points to.
MATCH (:Report)-[:REPORTS]->(x:ReportedResult)<-[:HAS_REPORTED_RESULT]-(c:Criterion)
OPTIONAL MATCH (x)-[v:NAMES_VIEW]->(view:View)
WITH c, x, [held IN collect(DISTINCT {name: view.printed_text, basis: v.basis}) WHERE held.name IS NOT NULL] AS views
OPTIONAL MATCH (x)-[:REFERS_TO]->(t:Criterion)
WITH c, views, t ORDER BY t.number
WITH c, views, collect(t.number) AS refers_to
WHERE size(views) > 0 OR size(refers_to) > 0
RETURN c.id AS criterion_id, views, refers_to
