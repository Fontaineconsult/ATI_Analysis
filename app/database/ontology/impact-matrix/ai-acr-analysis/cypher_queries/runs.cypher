// Each run of each stage on the report: when, which model, how many calls, why it stopped, what it said and its token counts.
MATCH (r:Report)-[:HAS_RUN]->(x:Run)
RETURN x.stage AS stage, x.number AS run, x.started_at AS started_at, x.finished_at AS finished_at,
       x.model AS model, x.call_count AS calls, x.stop_reason AS stop_reason, x.said AS said,
       x.tool_error_count AS tool_errors, x.tool_errors_not_made_good AS tool_errors_not_made_good,
       x.input_tokens AS input_tokens, x.output_tokens AS output_tokens,
       x.cache_creation_input_tokens AS cache_creation_input_tokens, x.cache_read_input_tokens AS cache_read_input_tokens
ORDER BY started_at
