// Stage 02 input: each result with its remark, the criterion it is for and the heading it is printed under.
MATCH (:Report)-[:REPORTS]->(x:ReportedResult)
OPTIONAL MATCH (c:Criterion)-[:HAS_REPORTED_RESULT]->(x)
OPTIONAL MATCH (x)-[:PRINTED_UNDER]->(s:PrintedSection)
RETURN x.id AS result_id, x.reported_text AS reported_text, x.page AS page, c.id AS criterion_id, c.number AS number,
       s.heading_text AS heading_text
ORDER BY x.page, result_id
