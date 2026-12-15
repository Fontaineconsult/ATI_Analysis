// What stage 01 added, one row per report: the front page, the template the document names and the one that fits best,
// and the counts of what was recorded. A criterion is claimed when a row claims a level for it or declares it not evaluated.
// 'unreported' counts the criteria with no row, and is measured against the declared template, or the best fit when none is declared.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:ISSUED_BY]->(v:ProductOwner)
OPTIONAL MATCH (r)-[:DESCRIBES]->(p:ProductName)
OPTIONAL MATCH (r)-[:DISCLOSES]->(t:EvaluationMethods)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, v, p, t, declared, matched, coalesce(declared, matched) AS measured
RETURN r.read_status AS status, r.title AS title, r.edition_text AS edition, r.edition_printed_as AS edition_printed_as,
       r.edition_page AS edition_page, r.template_version_text AS template_version,
       declared.id AS declared_template, matched.id AS matched_template,
       r.name_of_product_version AS name_of_product_version, r.product_version AS product_version, r.report_date_text AS report_date_text,
       r.report_date AS report_date, r.contact_information AS contact_information, r.notes AS notes,
       r.labels_found AS labels_found, r.authorship AS authorship, v.name AS vendor_name, p.description AS product_description,
       t.printed_text AS evaluation_methods,
       COUNT { (t)-[:TESTED_IN]->(:TestConfiguration) } AS test_configurations,
       COUNT { (t)-[:HAS_ITEM]->(:EvaluationItem) } AS evaluation_items,
       COUNT { (p)-[:HAS_DIGITAL_PRODUCT]->(:DigitalProduct) } AS digital_products,
       COUNT { (t)-[:EVALUATED]->(:SampleSet)-[:INCLUDES]->(:View) } AS views_sampled,
       COUNT { (r)-[:HAS_READING_NOTE]->(:ReadingNote) } AS reading_notes,
       COUNT { (r)-[:STATES_TERM]->(:ConformanceTerm) } AS terms_defined,
       COUNT { (r)-[:COVERS]->(:Standard) } AS standards_listed,
       COUNT { (r)-[:HAS_SECTION]->(:PrintedSection) } AS headings_found,
       COUNT { (r)-[:REPORTS]->(:ReportedResult)<-[:HAS_REPORTED_RESULT]-(:Criterion) } AS criteria_with_result,
       COUNT { (r)-[:DECLARES_NOT_EVALUATED]->(:Criterion) } AS criteria_not_evaluated,
       COUNT { (c:Criterion) WHERE EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm) }
                                OR EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) } } AS criteria_claimed,
       COUNT { (c:Criterion)-[:HAS_REPORTED_RESULT]->(x:ReportedResult)
               WHERE x.template_row IS NULL AND NOT EXISTS { (x)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm) } } AS criteria_with_row_and_no_answer,
       COUNT { (:Criterion)-[:HAS_REPORTED_RESULT]->(x:ReportedResult) WHERE x.template_row IS NOT NULL } AS rows_with_template_text,
       COUNT { (r)-[:REPORTS]->(:ReportedResult)<-[k:HAS_REPORTED_RESULT]-(:Criterion) WHERE k.standing = 'outside_declared_template' }
         + COUNT { (r)-[k:DECLARES_NOT_EVALUATED]->(:Criterion) WHERE k.standing = 'outside_declared_template' } AS claims_outside_declared_template,
       COUNT { (r)-[:REPORTS]->(:ReportedResult)<-[k:HAS_REPORTED_RESULT]-(:Criterion) WHERE k.placement = 'out_of_category' }
         + COUNT { (r)-[k:DECLARES_NOT_EVALUATED]->(:Criterion) WHERE k.placement = 'out_of_category' } AS claims_printed_out_of_category,
       COUNT { (measured)-[:INCLUDES_CRITERION {row_kind: 'response'}]->(c:Criterion)
               WHERE NOT EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult) } AND NOT EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) } } AS unreported,
       COUNT { (r)-[:REPORTS]->(x:ReportedResult) WHERE NOT (x)<-[:HAS_REPORTED_RESULT]-(:Criterion) } AS rows_with_no_criterion,
       COUNT { (r)-[:HAS_DEVIATION]->(:Deviation) } AS deviations,
       COUNT { (r)-[:HAS_OMISSION]->(:Omission) } AS omissions,
       size(coalesce(r.rows_in_text, [])) AS rows_in_text, coalesce(r.finish_refusals, 0) AS finish_refusals, r.rows_dismissed AS rows_dismissed
