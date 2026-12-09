// Each view of the sample, in the order the document lists it: the entry as printed, what the document says it is,
// how and why it was chosen, and the version of the product it is placed in. A null is a thing the document does not say.
MATCH (:Report)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(s:SampleSet)-[i:INCLUDES]->(v:View)
OPTIONAL MATCH (d:DigitalProduct)-[:HAS_VIEW]->(v)
RETURN i.position AS position, v.printed_text AS printed_text, v.kind AS kind, v.group_text AS group_text,
       v.locator_text AS locator_text, i.selection AS selection, i.reasons AS reasons, d.printed_text AS digital_product,
       v.page AS page, s.printed_text AS sample_statement, s.random_selection_text AS random_selection
ORDER BY position
