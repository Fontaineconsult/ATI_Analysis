// Each part of the document the reading left unrecorded, in the order declared: what, why, and who declared it.
// A kind that leaves a gap makes the report 'parsed_with_gaps'. Kind 'no_function' is content the schema has no place for.
MATCH (:Report)-[:HAS_OMISSION]->(o:Omission)
RETURN o.position AS position, o.kind AS kind, o.made_by AS made_by, o.what_text AS what, o.why_text AS why, o.page AS page
ORDER BY position
