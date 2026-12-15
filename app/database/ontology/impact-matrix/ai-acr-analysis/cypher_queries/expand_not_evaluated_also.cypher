// Stage 02 input: each criterion the document declares not evaluated whose 'Also applies to' line names another criterion and says it applies.
// 'editions' are the templates that print that line.
MATCH (:Report)-[:DECLARES_NOT_EVALUATED]->(w:Criterion)-[a:ALSO_APPLIES_TO]->(t:Criterion)<-[:HAS_CRITERION]-(k:ConformanceCategory)
WHERE a.applies
RETURN w.id AS through_id, t.id AS target_id, k.id AS category_id, a.editions AS editions
