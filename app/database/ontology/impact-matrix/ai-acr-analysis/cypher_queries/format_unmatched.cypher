// Rows the document prints that have no criterion of their own: in no standard, a repeat, or a number two standards share.
MATCH (r:Report)-[:REPORTS]->(x:ReportedResult)
WHERE NOT (x)<-[:HAS_REPORTED_RESULT]-(:Criterion)
OPTIONAL MATCH (x)-[k:CLAIMS_CONFORMANCE]->(:ConformanceTerm)
OPTIONAL MATCH (d:Deviation)-[:ABOUT_RESULT]->(x) WHERE d.kind IN ['unmatched_row', 'repeated_criterion', 'ambiguous_row']
OPTIONAL MATCH (x)-[:PRINTED_UNDER]->(s:PrintedSection)
RETURN x.id AS id, d.kind AS kind, d.printed_text AS criteria, k.printed_text AS conformance,
       x.reported_text AS remarks, x.page AS page, s.heading_text AS printed_under
