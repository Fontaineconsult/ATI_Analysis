// Each criterion claimed through a result printed for another criterion: the criterion, the one the result was printed for,
// the conformance that result claims, and the coverage note that licenses the carry.
MATCH (t:Criterion)-[:HAS_CARRIED_CLAIM]->(k:CarriedClaim)-[:CARRIES]->(x:ReportedResult), (k)-[:THROUGH]->(w:Criterion), (k)-[:LICENSED_BY]->(n:ReadingNote)
MATCH (kt:ConformanceCategory)-[:HAS_CRITERION]->(t)
OPTIONAL MATCH (x)-[:CLAIMS_CONFORMANCE]->(term:ConformanceTerm)
RETURN kt.family AS standard, kt.name AS category, t.number AS number, t.name AS criterion, w.number AS through,
       term.name AS conformance, k.basis AS basis, n.heading_text AS licensed_by,
       EXISTS { (t)-[:HAS_REPORTED_RESULT]->(:ReportedResult) } AS has_own_row
ORDER BY standard, number, through
