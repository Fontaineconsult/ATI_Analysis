// How many of each answer the document gives, one row per answer.
// 'counted' says what the number counts. A level is counted in claims: a row answered for each component claims a level for each.
// Every claim points at one of the template's five levels, whatever words the document prints, so the five rows are the same in every graph.
// The rows marked 'criteria' are measured against the template the document names, or the best fit when it names none.
// A criterion with no claim has a LEAVES_UNCLAIMED edge from the report, and the edge holds its outcome. Stage 02 sets
// the outcome, so this query applies no rule of its own. A heading's note comes first, then the standards table, then a
// sentence of the report outside its tables, then a result carried from another row. 'Not reported' is what is left: criteria the document speaks to in no way. An edge
// with no outcome yet, on a graph stage 02 has not run on, is counted as not reported.
// The row is blank, or holds the template's own text, or is not printed. The edge says which, in 'row'.
// A graph with no template to measure against gives null for each 'criteria' row but 'Declared not evaluated'. The number is not known. It is not zero.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH coalesce(declared, matched) AS e
RETURN 'Criteria the template asks an answer for' AS answer, 'criteria' AS counted,
       CASE WHEN e IS NULL THEN null ELSE COUNT { (e)-[:INCLUDES_CRITERION {row_kind: 'response'}]->(:Criterion) } END AS number
UNION ALL
MATCH (r:Report), (t:ConformanceTerm)
WITH t, COUNT { (r)-[:REPORTS]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(t) } AS number
WHERE t.in_template OR number > 0
RETURN t.name AS answer, 'claims' AS counted, number
UNION ALL
MATCH (r:Report)
RETURN 'Of those, read from words the template does not use' AS answer, 'claims' AS counted,
       COUNT { (r)-[:REPORTS]->(:ReportedResult)-[k:CLAIMS_CONFORMANCE]->(:ConformanceTerm) WHERE k.fit = 'legacy' OR k.fit = 'reader' } AS number
UNION ALL
MATCH (r:Report)
RETURN 'Rows that keep the text of a template row that takes no answer' AS answer, 'results' AS counted,
       COUNT { (r)-[:REPORTS]->(x:ReportedResult) WHERE x.template_row IS NOT NULL } AS number
UNION ALL
MATCH (r:Report)
RETURN 'Declared not evaluated' AS answer, 'criteria' AS counted, COUNT { (r)-[:DECLARES_NOT_EVALUATED]->(:Criterion) } AS number
UNION ALL
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
RETURN 'No answer in a row, answered by the note under a heading' AS answer, 'criteria' AS counted,
       CASE WHEN e IS NULL THEN null ELSE COUNT { (r)-[u:LEAVES_UNCLAIMED]->(:Criterion) WHERE coalesce(u.outcome, 'not_reported') = 'answered_by_heading_note' } END AS number
UNION ALL
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
RETURN 'No answer in a row, left out of the report by the standards table' AS answer, 'criteria' AS counted,
       CASE WHEN e IS NULL THEN null ELSE COUNT { (r)-[u:LEAVES_UNCLAIMED]->(:Criterion) WHERE coalesce(u.outcome, 'not_reported') = 'left_out_by_standards_table' } END AS number
UNION ALL
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
RETURN 'No answer in a row, answered in the text of the report' AS answer, 'criteria' AS counted,
       CASE WHEN e IS NULL THEN null ELSE COUNT { (r)-[u:LEAVES_UNCLAIMED]->(:Criterion) WHERE coalesce(u.outcome, 'not_reported') = 'answered_in_report_text' } END AS number
UNION ALL
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
RETURN 'No answer in a row, claimed through another row' AS answer, 'criteria' AS counted,
       CASE WHEN e IS NULL THEN null ELSE COUNT { (r)-[u:LEAVES_UNCLAIMED]->(:Criterion) WHERE coalesce(u.outcome, 'not_reported') = 'claimed_through_another_row' } END AS number
UNION ALL
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
RETURN 'Not reported' AS answer, 'criteria' AS counted,
       CASE WHEN e IS NULL THEN null ELSE COUNT { (r)-[u:LEAVES_UNCLAIMED]->(:Criterion) WHERE coalesce(u.outcome, 'not_reported') = 'not_reported' } END AS number
