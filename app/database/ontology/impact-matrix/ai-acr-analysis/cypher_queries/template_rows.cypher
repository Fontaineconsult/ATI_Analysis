// Every row of one template, with its category, its number and its kind of row.
// A heading row names a group inside its category. The criteria of that group are the rows numbered under it.
// Parameter: $p.template, a Template id such as 'INT-2.5'.
MATCH (e:Template {id: $p.template})-[i:INCLUDES_CRITERION]->(c:Criterion)<-[:HAS_CRITERION]-(k:ConformanceCategory)
RETURN k.id AS category_id, c.id AS criterion_id, c.number AS number, c.name AS name, i.row_kind AS row_kind, i.position AS position
ORDER BY category_id, position
