// The criteria tables of the template in document order, with the heading and notes the document prints for each.
MATCH (r:Report)-[h:HAS_TABLE]->(t:CriteriaTable)
RETURN t.id AS table_id, t.title AS title, t.report_section AS report_section, t.position AS position,
       h.heading_text AS heading_text, h.notes_label_found AS notes_label_found, h.notes AS notes, h.page AS page
ORDER BY position
