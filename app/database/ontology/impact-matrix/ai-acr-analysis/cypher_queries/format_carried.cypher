// Each criterion claimed through rows printed for other criteria: its standard and category, the criteria those
// rows were printed for, the conformance they claim and the basis of the carry. A claim carried from a row the
// document declares not evaluated has no result, and its conformance reads 'Not Evaluated'.
MATCH (kt:ConformanceCategory)-[:HAS_CRITERION]->(t:Criterion)-[:HAS_CARRIED_CLAIM]->(k:CarriedClaim)-[:THROUGH]->(w:Criterion)
OPTIONAL MATCH (k)-[:CARRIES]->(x:ReportedResult)
WITH kt, t, w, k, CASE WHEN x IS NULL THEN 'Not Evaluated'
                       ELSE coalesce(x.conformance_text, head([(x)-[cc:CLAIMS_CONFORMANCE]->(:ConformanceTerm) | cc.printed_text])) END AS cell ORDER BY w.number
RETURN t.id AS criterion_id, kt.family AS standard, kt.name AS category, kt.position AS category_position, t.position AS position,
       t.number AS number, t.name AS name, collect(w.number) AS through, collect(coalesce(cell, '[blank]')) AS conformance,
       head(collect(k.basis)) AS basis
ORDER BY category_position, position
