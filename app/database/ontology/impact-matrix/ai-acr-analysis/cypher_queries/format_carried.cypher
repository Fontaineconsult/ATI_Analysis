// Each criterion claimed through results printed for other criteria: its standard and category, the criteria those
// results were printed for, the conformance they claim and the basis of the carry.
MATCH (kt:ConformanceCategory)-[:HAS_CRITERION]->(t:Criterion)-[:HAS_CARRIED_CLAIM]->(k:CarriedClaim)-[:CARRIES]->(x:ReportedResult),
      (k)-[:THROUGH]->(w:Criterion)
OPTIONAL MATCH (x)-[kc:CLAIMS_CONFORMANCE]->(:ConformanceTerm)
WITH kt, t, w, kc, k ORDER BY w.number
RETURN t.id AS criterion_id, kt.family AS standard, kt.name AS category, kt.position AS category_position, t.position AS position,
       t.number AS number, t.name AS name, collect(w.number) AS through, collect(coalesce(kc.printed_text, '[blank]')) AS conformance,
       head(collect(k.basis)) AS basis
ORDER BY category_position, position
