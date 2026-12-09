// Rows the document prints that have no criterion of their own in the template.
MATCH (r:Report)-[:REPORTS]->(x:ReportedResult)
WHERE NOT (x)<-[:HAS_REPORTED_RESULT]-(:Criterion)
OPTIONAL MATCH (x)-[k:CLAIMS_CONFORMANCE]->(:ConformanceTerm)
OPTIONAL MATCH (d:Deviation)-[:ABOUT_RESULT]->(x) WHERE d.kind IN ['unmatched_row', 'repeated_criterion']
RETURN x.id AS id, d.kind AS kind, d.printed_text AS criteria, k.printed_text AS conformance,
       x.reported_text AS remarks, x.page AS page
