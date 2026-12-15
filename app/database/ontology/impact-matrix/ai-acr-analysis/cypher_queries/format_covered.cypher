// Each criterion a statement answers for, with the kind of statement, its basis and where the document makes it.
// 'heading_text' is the heading whose note makes the statement. It is null for a statement read from the standards
// table, which has 'category' and the cells it rests on in 'quote'. A heading's note comes first for a criterion both cover.
MATCH (t:SectionStatement)-[v:COVERS_CRITERION]->(c:Criterion)
OPTIONAL MATCH (s:PrintedSection)-[:HAS_STATEMENT]->(t)
OPTIONAL MATCH (t)-[:ABOUT_CATEGORY]->(k:ConformanceCategory)
RETURN c.id AS criterion_id, t.source AS source, s.heading_text AS heading_text, k.name AS category, t.kind AS kind, t.table_removed AS table_removed,
       coalesce(v.basis, t.basis) AS basis, t.quote AS quote,
       [(t)-[n:NAMES_PROVISION]->(g:Criterion) WHERE NOT n.excepted | g.number + ' ' + g.name] AS names
ORDER BY (s IS NULL) DESC, t.source, s.position DESC
