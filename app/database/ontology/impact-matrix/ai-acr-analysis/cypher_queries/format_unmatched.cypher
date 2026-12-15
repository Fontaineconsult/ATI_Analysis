// Rows the document prints that have no criterion of their own: in no standard, a repeat, or a number two standards share.
MATCH (r:Report)-[:REPORTS]->(x:ReportedResult)
WHERE NOT (x)<-[:HAS_REPORTED_RESULT]-(:Criterion)
OPTIONAL MATCH (d:Deviation)-[:ABOUT_RESULT]->(x) WHERE d.kind IN ['unmatched_row', 'repeated_criterion', 'ambiguous_row']
OPTIONAL MATCH (x)-[:PRINTED_UNDER]->(s:PrintedSection)
RETURN x.id AS id, d.kind AS kind, d.printed_text AS criteria, coalesce(x.conformance_text, head([(x)-[cc:CLAIMS_CONFORMANCE]->(:ConformanceTerm) | cc.printed_text])) AS conformance,
       x.remarks_text AS remarks, [(x)-[cc:CLAIMS_CONFORMANCE]->(t:ConformanceTerm) | {level: t.name, id: t.id, component: cc.component, fit: cc.fit, printed: cc.printed_text}] AS claims, x.page AS page, s.heading_text AS printed_under
