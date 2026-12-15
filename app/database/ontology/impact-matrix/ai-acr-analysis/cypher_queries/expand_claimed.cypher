// Stage 02 input: each criterion the document answers in a row of its own, by a claimed level or a not-evaluated declaration.
MATCH (r:Report)
MATCH (c:Criterion)
WHERE EXISTS { (r)-[:REPORTS]->(:ReportedResult)<-[:HAS_REPORTED_RESULT]-(c) }
  AND EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm) }
   OR EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) }
RETURN c.id AS criterion_id
