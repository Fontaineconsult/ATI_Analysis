// Each turn of each model loop: how long it took, how much of that was graph writes, its calls and its token counts.
MATCH (:Report)-[:HAS_RUN]->(x:Run)-[:HAS_TURN]->(t:Turn)
RETURN x.stage AS stage, x.number AS run, t.sequence AS turn, t.seconds AS seconds, t.write_seconds AS write_seconds,
       t.tool_calls AS tool_calls, t.stop_reason AS stop_reason, t.input_tokens AS input_tokens,
       t.output_tokens AS output_tokens, t.cache_creation_input_tokens AS cache_creation_input_tokens,
       t.cache_read_input_tokens AS cache_read_input_tokens
ORDER BY x.started_at, turn
