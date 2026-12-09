// What the note under each printed heading says about all its criteria at once, and how many criteria it answers for.
MATCH (:Report)-[:HAS_SECTION]->(s:PrintedSection)-[:HAS_STATEMENT]->(t:SectionStatement)
RETURN s.position AS position, s.heading_text AS heading_text, t.kind AS kind, t.quote AS quote, t.reason AS reason,
       t.basis AS basis, t.made_by AS made_by, COUNT { (t)-[:COVERS_CRITERION]->(:Criterion) } AS criteria_covered
ORDER BY position
