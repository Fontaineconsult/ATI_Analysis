// Each criterion a heading's note answers for, with the heading, the kind of statement and its basis.
MATCH (:Report)-[:HAS_SECTION]->(s:PrintedSection)-[:HAS_STATEMENT]->(t:SectionStatement)-[:COVERS_CRITERION]->(c:Criterion)
RETURN c.id AS criterion_id, s.heading_text AS heading_text, t.kind AS kind, t.basis AS basis
ORDER BY s.position
