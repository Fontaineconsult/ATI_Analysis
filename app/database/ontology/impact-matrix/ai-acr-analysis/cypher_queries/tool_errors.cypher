// Each call of a tool loop that ended in an error and wrote nothing, in the order they happened.
// 'made_good' says whether a later call to the same function, for the same thing, wrote something.
MATCH (:Report)-[:HAS_RUN]->(x:Run)-[:HAS_TOOL_ERROR]->(e:ToolError)
RETURN x.stage AS stage, x.number AS run, e.sequence AS sequence, e.turn AS turn, e.function AS function,
       e.arguments AS arguments, e.error_text AS error, e.made_good AS made_good
ORDER BY x.started_at, sequence
