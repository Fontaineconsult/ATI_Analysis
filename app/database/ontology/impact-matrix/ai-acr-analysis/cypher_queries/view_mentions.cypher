// Each result whose remark names a view of the sample: the criterion, the view, the words that name it and how sure the link is.
MATCH (:Report)-[:REPORTS]->(x:ReportedResult)-[k:NAMES_VIEW]->(v:View)
OPTIONAL MATCH (c:Criterion)-[:HAS_REPORTED_RESULT]->(x)
RETURN c.number AS number, c.name AS criterion, v.printed_text AS view, k.quote AS quote, k.basis AS basis, x.page AS page
ORDER BY page, number
