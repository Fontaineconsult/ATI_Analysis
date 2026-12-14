// Each thing the document states about its evaluation, in document order: its kind, the text as printed,
// its version, how it was applied, the label it is printed under and where in the document it was found.
MATCH (:Report)-[:DISCLOSES]->(:EvaluationMethods)-[:HAS_ITEM]->(i:EvaluationItem)
RETURN i.position AS position, i.kind AS kind, i.printed_text AS printed_text, i.version_text AS version_text,
       i.applied_text AS applied_text, i.method_type AS method_type, i.methodology_name AS methodology_name,
       i.methodology_source_text AS methodology_source_text, i.methodology_source_kind AS methodology_source_kind,
       i.methodology_stages AS methodology_stages, i.group_text AS group_text, i.found_in AS found_in, i.page AS page
ORDER BY position
