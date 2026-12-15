// Stage 02 input: the text the report prints outside its tables, one row for each place.
// 'notes' is the front-page Notes field. 'evaluation_methods' is the Evaluation Methods Used field.
// 'conformance_target' is each sentence stage 01 recorded as the document's conformance target.
MATCH (r:Report)
OPTIONAL MATCH (r)-[]->(m:EvaluationMethods)
WITH r, [{place: 'notes', text: r.notes}, {place: 'evaluation_methods', text: m.printed_text}]
        + [(r)-[:HAS_ITEM]->(i:EvaluationItem) WHERE i.kind = 'conformance_target' | {place: 'conformance_target', text: i.printed_text}] AS texts
UNWIND texts AS t
WITH t WHERE t.text IS NOT NULL AND trim(t.text) <> ''
RETURN DISTINCT t.place AS place, t.text AS text
