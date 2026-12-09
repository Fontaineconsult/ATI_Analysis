// The headings the document prints over its criteria rows, in document order, with the categories each one names.
MATCH (r:Report)-[:HAS_SECTION]->(s:PrintedSection)
OPTIONAL MATCH (s)-[:PRESENTS]->(k:ConformanceCategory)
RETURN s.position AS position, s.heading_text AS heading_text, s.page AS page, s.notes_label_found AS notes_label_found,
       s.notes AS notes, collect(k.name) AS categories
ORDER BY position
