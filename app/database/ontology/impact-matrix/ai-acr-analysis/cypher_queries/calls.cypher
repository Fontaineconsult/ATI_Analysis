// Every call of every run, in order: the function or prompt, the values passed and the answer.
MATCH (r:Report)-[:HAS_RUN]->(x:Run)-[:HAS_CALL]->(c:Call)
RETURN x.stage AS stage, x.number AS run, c.sequence AS sequence, c.function AS function,
       c.arguments AS arguments, c.reply AS reply, c.at AS at
ORDER BY x.started_at, sequence
