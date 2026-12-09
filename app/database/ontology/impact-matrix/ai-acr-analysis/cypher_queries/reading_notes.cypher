// Each note that tells the reader how to read the report, in document order, and the template note it copies, if any.
MATCH (:Report)-[:HAS_READING_NOTE]->(n:ReadingNote)
OPTIONAL MATCH (n)-[:FOLLOWS_NOTE]->(t:TemplateNote)
RETURN n.position AS position, n.kind AS kind, n.heading_text AS heading_text, n.printed_text AS printed_text, n.page AS page,
       t.id AS template_note, t.text AS template_text
ORDER BY position
