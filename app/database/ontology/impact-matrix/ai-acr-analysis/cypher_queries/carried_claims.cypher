// Each criterion claimed through a row printed for another criterion: the criterion, the one the row was printed for,
// the levels that row claims, and the coverage note that licenses the carry. 'not_evaluated' is true for a claim
// carried from a row the document declares not evaluated, which has no levels.
MATCH (t:Criterion)-[:HAS_CARRIED_CLAIM]->(k:CarriedClaim)-[:THROUGH]->(w:Criterion), (k)-[:LICENSED_BY]->(n:ReadingNote)
OPTIONAL MATCH (k)-[:CARRIES]->(x:ReportedResult)
MATCH (kt:ConformanceCategory)-[:HAS_CRITERION]->(t)
RETURN kt.family AS standard, kt.name AS category, t.number AS number, t.name AS criterion, w.number AS through,
       [(x)-[cc:CLAIMS_CONFORMANCE]->(term:ConformanceTerm) | coalesce(cc.component + ': ', '') + term.name] AS conformance, k.not_evaluated AS not_evaluated, k.lines_from AS lines_from, k.components AS components, k.basis AS basis, n.heading_text AS licensed_by,
       EXISTS { (t)-[:HAS_REPORTED_RESULT]->(:ReportedResult) } AS has_own_row
ORDER BY standard, number, through
