// The categories of one template, in its order, with the WCAG level of each when it is one.
// Parameter: $p.template, a Template id such as 'INT-2.5'.
MATCH (e:Template {id: $p.template})-[i:INCLUDES_CATEGORY]->(k:ConformanceCategory)
RETURN k.id AS category_id, k.name AS name, k.level AS level, i.position AS position
ORDER BY position
