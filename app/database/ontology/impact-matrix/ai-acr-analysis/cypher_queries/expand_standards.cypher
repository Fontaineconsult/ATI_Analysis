// Stage 02 input: each category of the measured template with the standards rows the document prints for its standard.
// A row holds its name as printed, its 'Included In Report' cell, the Yes or No stage 01 read from the cell, and the
// highest level the row names with neither. 'rows' is empty when the document
// lists none of the category's standards. 'standards' are the category's standards and 'listed' is every standard
// the document lists, as printed.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
MATCH (e)-[i:INCLUDES_CATEGORY]->(k:ConformanceCategory)
OPTIONAL MATCH (k)-[:CATEGORY_OF]->(s:Standard)<-[v:COVERS]-(r)
WITH r, k, i, s, v ORDER BY s.id
RETURN r.id AS report_id, k.id AS category_id, k.name AS category, k.level AS level, i.position AS position,
       [(k)-[:CATEGORY_OF]->(own:Standard) | own.name] AS standards,
       [(r)-[w:COVERS]->(any:Standard) | coalesce(w.printed_name, any.name)] AS listed,
       collect(CASE WHEN v IS NULL THEN null ELSE {standard_id: s.id, standard: s.name, printed_name: v.printed_name, included_text: v.included_text, highest_level_named: v.highest_level_named,
               level_a: v.level_a, level_aa: v.level_aa, level_aaa: v.level_aaa, included: v.included} END) AS rows
ORDER BY position
