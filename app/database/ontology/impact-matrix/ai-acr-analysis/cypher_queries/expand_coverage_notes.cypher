// Stage 02 input: each coverage note of the report, and the categories of the catalog by standard family.
MATCH (:Report)-[:HAS_READING_NOTE]->(n:ReadingNote {kind: 'coverage'})
RETURN n.id AS note_id, n.printed_text AS printed_text ORDER BY n.position
