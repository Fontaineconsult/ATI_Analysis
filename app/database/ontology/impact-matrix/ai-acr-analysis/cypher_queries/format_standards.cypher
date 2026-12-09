// The standards the document's Applicable Standards/Guidelines table lists, with what it prints for each and its standing.
MATCH (r:Report)-[c:COVERS]->(s:Standard)
RETURN s.name AS standard, c.included_text AS included_text, c.page AS page, c.standing AS standing
ORDER BY s.family DESC, s.version
