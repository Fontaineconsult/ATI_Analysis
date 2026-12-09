// Each place the document departs from the template, by kind.
MATCH (r:Report)-[:HAS_DEVIATION]->(d:Deviation)
OPTIONAL MATCH (d)-[:ABOUT_CRITERION]->(c:Criterion)
RETURN d.kind AS kind, c.number AS criterion, d.page AS page, d.count AS rows,
       d.printed_text AS printed, d.expected_text AS template
ORDER BY kind, criterion
