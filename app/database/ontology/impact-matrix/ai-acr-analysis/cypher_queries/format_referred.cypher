// For each result whose remark points to other criteria: what the document reports for each criterion it points to.
MATCH (:Report)-[:REPORTS]->(x:ReportedResult)<-[:HAS_REPORTED_RESULT]-(c:Criterion), (x)-[:REFERS_TO]->(t:Criterion)
OPTIONAL MATCH (t)-[:HAS_REPORTED_RESULT]->(y:ReportedResult)
OPTIONAL MATCH (y)-[k:CLAIMS_CONFORMANCE]->(:ConformanceTerm)
RETURN c.id AS criterion_id, t.number AS number, t.name AS name, y IS NOT NULL AS reported,
       coalesce(k.printed_text, y.template_row_text) AS conformance, y.remarks_text AS remarks
