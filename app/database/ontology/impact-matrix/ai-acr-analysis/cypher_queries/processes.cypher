// Each complete process the document names, with its steps in order. No rows means the document names no process.
MATCH (:Report)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(:SampleSet)-[:INCLUDES_PROCESS]->(x:Process)
OPTIONAL MATCH (x)-[h:HAS_STEP]->(v:View)
RETURN x.position AS process_position, x.printed_text AS process, x.basis AS basis, h.position AS step, v.printed_text AS view,
       h.action_text AS action_text, h.branch_text AS branch_text
ORDER BY process_position, step
