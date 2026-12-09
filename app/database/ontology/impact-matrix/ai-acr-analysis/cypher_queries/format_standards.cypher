// The Applicable Standards/Guidelines rows of the template, with what the document prints for each.
MATCH (r:Report)-[c:COVERS]->(s:Standard)
RETURN s.name AS standard, c.included_text AS included_text, c.page AS page
ORDER BY s.family DESC, s.version
