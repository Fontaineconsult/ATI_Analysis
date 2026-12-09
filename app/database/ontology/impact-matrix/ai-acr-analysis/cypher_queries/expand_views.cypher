// Stage 02 input: each view of the sample, in printed order.
MATCH (:Report)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(:SampleSet)-[i:INCLUDES]->(v:View)
RETURN v.id AS view_id, v.printed_text AS printed_text ORDER BY i.position
