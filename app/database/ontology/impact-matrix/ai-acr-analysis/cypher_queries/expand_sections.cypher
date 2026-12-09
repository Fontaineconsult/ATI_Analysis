// Stage 02 input: each printed heading with its note, the categories it presents and the number of rows printed under it.
MATCH (r:Report)-[:HAS_SECTION]->(s:PrintedSection)
OPTIONAL MATCH (s)-[:PRESENTS]->(k:ConformanceCategory)
WITH r, s, collect(k.id) AS categories
RETURN s.id AS section_id, s.position AS position, s.heading_text AS heading_text, s.notes AS notes, categories,
       COUNT { (:ReportedResult)-[:PRINTED_UNDER]->(s) } AS rows_printed
ORDER BY position
