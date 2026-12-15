// Not read by the page. The page prints only what the document says or points to, and the document says none of this.
// Kept for a cross-check of a report against the standards, which is to be built as its own output.
// For each functional performance row the document reports: the results that claim less than full support on the
// requirements that serve that user need. The document does not say this. It is worked out from the standards.
// A Section 508 criterion of Chapter 3 reaches its EN 301 549 statement through CORRESPONDS_TO. A requirement serves
// a statement through SUPPORTS_STATEMENT (EN 301 549 Annex B). A WCAG criterion is reached through its Clause 9
// requirement, which carries the same number after '9.'.
// Parameter: $p.terms, the ids of the conformance terms that count as less than full support.
MATCH (:Report)-[:REPORTS]->(:ReportedResult)<-[:HAS_REPORTED_RESULT]-(f:Criterion)
OPTIONAL MATCH (f)-[:CORRESPONDS_TO]->(e:Criterion)
WITH f, coalesce(e, f) AS s
MATCH (req:Criterion)-[sup:SUPPORTS_STATEMENT]->(s)
OPTIONAL MATCH (w:Criterion)-[:ALSO_APPLIES_TO]->(req) WHERE req.number = '9.' + w.number
WITH f, sup, [req, w] AS reached
UNWIND reached AS t
WITH f, sup, t WHERE t IS NOT NULL
MATCH (kt:ConformanceCategory)-[:HAS_CRITERION]->(t)-[:HAS_REPORTED_RESULT]->(y:ReportedResult)-[k:CLAIMS_CONFORMANCE]->(term:ConformanceTerm)
WHERE term.id IN $p.terms
RETURN f.id AS criterion_id, t.id AS issue_id, kt.family AS family, t.number AS number, t.name AS name,
       min(sup.relationship) AS relationship,
       CASE WHEN k.component IS NULL THEN k.printed_text ELSE k.component + ': ' + k.printed_text END AS conformance, y.remarks_text AS remarks
