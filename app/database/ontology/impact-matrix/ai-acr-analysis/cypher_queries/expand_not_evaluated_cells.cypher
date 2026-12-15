// Stage 02 input: the criteria cell the document prints in each row it declares not evaluated, with the criterion the row is for.
MATCH (:Report)-[e:DECLARES_NOT_EVALUATED]->(w:Criterion)
RETURN w.id AS through_id, e.criteria_cell_text AS cell, e.heading_text AS heading
