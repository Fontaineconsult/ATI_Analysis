// Each criterion claimed through results printed for other criteria: its standard and category, the criteria those
// results were printed for, the conformance they claim and the basis of the carry.
MATCH (kt:ConformanceCategory)-[:HAS_CRITERION]->(t:Criterion)-[:HAS_CARRIED_CLAIM]->(k:CarriedClaim)-[:CARRIES]->(x:ReportedResult),
      (k)-[:THROUGH]->(w:Criterion)
WITH kt, t, w, k, coalesce(x.conformance_text, head([(x)-[cc:CLAIMS_CONFORMANCE]->(:ConformanceTerm) | cc.printed_text])) AS cell ORDER BY w.number
RETURN t.id AS criterion_id, kt.family AS standard, kt.name AS category, kt.position AS category_position, t.position AS position,
       t.number AS number, t.name AS name, collect(w.number) AS through, collect(coalesce(cell, '[blank]')) AS conformance,
       head(collect(k.basis)) AS basis
ORDER BY category_position, position
