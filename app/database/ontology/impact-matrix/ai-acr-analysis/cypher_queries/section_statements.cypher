// What the document says about all the criteria of a category at once, and how many criteria each statement answers for.
// A statement comes from the note under a printed heading or from the standards table. 'heading_text' is null for the second.
MATCH (t:SectionStatement)
OPTIONAL MATCH (s:PrintedSection)-[:HAS_STATEMENT]->(t)
OPTIONAL MATCH (t)-[:ABOUT_CATEGORY]->(k:ConformanceCategory)
RETURN t.source AS source, s.position AS position, s.heading_text AS heading_text, k.name AS category, t.kind AS kind, t.table_removed AS table_removed, t.extent AS extent,
       t.quote AS quote, t.reason AS reason, t.basis AS basis, t.made_by AS made_by,
       [(t)-[n:NAMES_PROVISION]->(g:Criterion) WHERE NOT n.excepted | g.number + ' ' + g.name + ' (' + n.basis + ')'] AS names,
       [(t)-[n:NAMES_PROVISION]->(g:Criterion) WHERE n.excepted | g.number + ' ' + g.name] AS excepts,
       COUNT { (t)-[:COVERS_CRITERION]->(:Criterion) } AS criteria_covered
ORDER BY source, position, k.position
