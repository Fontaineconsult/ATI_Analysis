// Every claim the document makes, with where it stands against the template the document names.
// A claim is a reported result, or a row that declares the criterion not evaluated.
MATCH (r:Report)
MATCH (k:ConformanceCategory)-[:HAS_CRITERION]->(c:Criterion)
OPTIONAL MATCH (r)-[:REPORTS]->(x:ReportedResult)<-[h:HAS_REPORTED_RESULT]-(c)
OPTIONAL MATCH (r)-[n:DECLARES_NOT_EVALUATED]->(c)
WITH k, c, x, h, n WHERE x IS NOT NULL OR n IS NOT NULL
OPTIONAL MATCH (x)-[:PRINTED_UNDER]->(s:PrintedSection)
RETURN coalesce(h.standing, n.standing) AS standing, coalesce(h.placement, n.placement) AS placement,
       k.family AS standard, k.name AS category, c.number AS number, c.name AS criterion,
       n IS NOT NULL AS declared_not_evaluated, coalesce(s.heading_text, n.heading_text) AS printed_under,
       coalesce(x.page, n.page) AS page
ORDER BY standing, k.position, c.position
