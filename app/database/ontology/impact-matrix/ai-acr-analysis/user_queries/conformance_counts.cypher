// How many of each answer the document gives, one row per answer.
// 'id' names the row. The schema holds a label and a plain definition for each id under extensions.custom.report_counts,
// and 'answer' repeats that label. For one of the five levels, 'definition' is the template's own definition of the level.
// 'counted' says what the number counts. A level is counted in claims: a row answered for each component claims a level for each.
// Every claim points at one of the template's five levels, whatever words the document prints, so the five rows are the same in every graph.
// The rows marked 'criteria' are measured against the template the document names, or the best fit when it names none.
// A criterion with no claim has a LEAVES_UNCLAIMED edge from the report, and the edge holds its outcome. Stage 02 sets
// the outcome, so this query applies no rule of its own. A heading's note comes first, then the standards table, then a
// sentence of the report outside its tables, then a result carried from another row. 'Not reported' is what is left: criteria the document speaks to in no way. An edge
// with no outcome yet, on a graph stage 02 has not run on, is counted as not reported.
// The row is blank, or holds the template's own text, or is not printed. The edge says which, in 'row'.
// A graph with no template to measure against gives null for each 'criteria' row but 'Marked not evaluated'. The number is not known. It is not zero.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH coalesce(declared, matched) AS e
RETURN 'criteria_asked' AS id, 'Criteria the template asks about' AS answer, null AS definition, 'criteria' AS counted,
       CASE WHEN e IS NULL THEN null ELSE COUNT { (e)-[:INCLUDES_CRITERION {row_kind: 'response'}]->(:Criterion) } END AS number
UNION ALL
MATCH (r:Report), (t:ConformanceTerm)
WITH t, COUNT { (r)-[:REPORTS]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(t) } AS number
WHERE t.in_template OR number > 0
RETURN t.id AS id, t.name AS answer, t.definition AS definition, 'claims' AS counted, number
UNION ALL
MATCH (r:Report)
RETURN 'levels_in_other_words' AS id, 'Levels printed in other words' AS answer, null AS definition, 'claims' AS counted,
       COUNT { (r)-[:REPORTS]->(:ReportedResult)-[k:CLAIMS_CONFORMANCE]->(:ConformanceTerm) WHERE k.fit = 'legacy' OR k.fit = 'reader' } AS number
UNION ALL
MATCH (r:Report)
RETURN 'template_text_rows' AS id, 'Template rows that take no level' AS answer, null AS definition, 'rows' AS counted,
       COUNT { (r)-[:REPORTS]->(x:ReportedResult) WHERE x.template_row IS NOT NULL } AS number
UNION ALL
MATCH (r:Report)
RETURN 'declared_not_evaluated' AS id, 'Marked not evaluated' AS answer, null AS definition, 'criteria' AS counted, COUNT { (r)-[:DECLARES_NOT_EVALUATED]->(:Criterion) } AS number
UNION ALL
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
RETURN 'answered_by_heading_note' AS id, 'Covered by a note under a heading' AS answer, null AS definition, 'criteria' AS counted,
       CASE WHEN e IS NULL THEN null ELSE COUNT { (r)-[u:LEAVES_UNCLAIMED]->(:Criterion) WHERE coalesce(u.outcome, 'not_reported') = 'answered_by_heading_note' } END AS number
UNION ALL
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
RETURN 'left_out_by_standards_table' AS id, 'Outside the standards the report lists' AS answer, null AS definition, 'criteria' AS counted,
       CASE WHEN e IS NULL THEN null ELSE COUNT { (r)-[u:LEAVES_UNCLAIMED]->(:Criterion) WHERE coalesce(u.outcome, 'not_reported') = 'left_out_by_standards_table' } END AS number
UNION ALL
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
RETURN 'answered_in_report_text' AS id, 'Covered by a sentence outside the tables' AS answer, null AS definition, 'criteria' AS counted,
       CASE WHEN e IS NULL THEN null ELSE COUNT { (r)-[u:LEAVES_UNCLAIMED]->(:Criterion) WHERE coalesce(u.outcome, 'not_reported') = 'answered_in_report_text' } END AS number
UNION ALL
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
RETURN 'claimed_through_another_row' AS id, 'Answered through a WCAG row' AS answer, null AS definition, 'criteria' AS counted,
       CASE WHEN e IS NULL THEN null ELSE COUNT { (r)-[u:LEAVES_UNCLAIMED]->(:Criterion) WHERE coalesce(u.outcome, 'not_reported') = 'claimed_through_another_row' } END AS number
UNION ALL
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
RETURN 'not_reported' AS id, 'Not reported' AS answer, null AS definition, 'criteria' AS counted,
       CASE WHEN e IS NULL THEN null ELSE COUNT { (r)-[u:LEAVES_UNCLAIMED]->(:Criterion) WHERE coalesce(u.outcome, 'not_reported') = 'not_reported' } END AS number
