// What the document states about its evaluation, one row for each thing WCAG-EM 2.0 lists, with how many the document states.
// A count of 0 on a parsed report is a thing the document does not state.
MATCH (r:Report)
UNWIND ['evaluator', 'commissioner', 'evaluation_date', 'methodology', 'scope', 'conformance_target', 'additional_requirement',
        'user_involvement', 'technology', 'tool', 'method', 'other'] AS kind
RETURN kind, COUNT { (r)-[:DISCLOSES]->(:EvaluationMethods)-[:HAS_ITEM]->(i:EvaluationItem) WHERE i.kind = kind } AS stated
UNION ALL
MATCH (r:Report)
RETURN 'configuration' AS kind, COUNT { (r)-[:DISCLOSES]->(:EvaluationMethods)-[:TESTED_IN]->(:TestConfiguration) } AS stated
UNION ALL
MATCH (r:Report)
RETURN 'sample_statement' AS kind, COUNT { (r)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(s:SampleSet) WHERE s.printed_text IS NOT NULL } AS stated
UNION ALL
MATCH (r:Report)
RETURN 'view' AS kind, COUNT { (r)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(:SampleSet)-[:INCLUDES]->(:View) } AS stated
UNION ALL
MATCH (r:Report)
RETURN 'view_with_kind' AS kind, COUNT { (r)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(:SampleSet)-[:INCLUDES]->(v:View) WHERE v.kind IS NOT NULL } AS stated
UNION ALL
MATCH (r:Report)
RETURN 'random_selection' AS kind, COUNT { (r)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(s:SampleSet) WHERE s.random_selection_text IS NOT NULL }
       + COUNT { (r)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(:SampleSet)-[i:INCLUDES]->(:View) WHERE i.selection = 'random' } AS stated
UNION ALL
MATCH (r:Report)
RETURN 'process' AS kind, COUNT { (r)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(:SampleSet)-[:INCLUDES_PROCESS]->(x:Process) WHERE x.basis IS NULL } AS stated
