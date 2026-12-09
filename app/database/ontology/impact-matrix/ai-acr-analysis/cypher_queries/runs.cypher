// Each run of each stage on the report: when, which model, how many calls, why it stopped and what it said.
MATCH (r:Report)-[:HAS_RUN]->(x:Run)
RETURN x.stage AS stage, x.number AS run, x.started_at AS started_at, x.finished_at AS finished_at,
       x.model AS model, x.call_count AS calls, x.stop_reason AS stop_reason, x.said AS said
ORDER BY started_at
