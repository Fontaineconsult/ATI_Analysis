// What stage 02 added, one row per report: the connections it found, and how the criteria with no claim break down after them.
// A criterion has no claim when no row claims a level for it and it is not declared not evaluated.
// Each such criterion is counted once, in the first of these it fits: a heading's note answers for it, the standards
// table leaves its level or standard out of the report, a result is carried to it, or the document is silent on it.
// 'silent' is what is left: criteria the measured template asks for that the document speaks to in no way.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, coalesce(declared, matched) AS e
RETURN r.read_status AS status, e.id AS measured_template,
       COUNT { (r)-[:REPORTS]->(:ReportedResult)-[:NAMES_VIEW]->(:View) } AS results_naming_a_view,
       COUNT { (r)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(:SampleSet)-[:INCLUDES]->(v:View) WHERE EXISTS { (:ReportedResult)-[:NAMES_VIEW]->(v) } } AS views_named_in_a_result,
       COUNT { (r)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(:SampleSet)-[:INCLUDES]->(:View) } AS views_sampled,
       COUNT { (r)-[:REPORTS]->(:ReportedResult)-[:REFERS_TO]->(:Criterion) } AS references_to_criteria,
       COUNT { (r)-[:HAS_SECTION]->(:PrintedSection)-[:HAS_STATEMENT]->(:SectionStatement) } AS section_statements,
       COUNT { (r)-[:HAS_SCOPE_STATEMENT]->(:SectionStatement) } AS standards_table_statements,
       COUNT { (r)-[:HAS_READING_NOTE]->(:ReadingNote)-[:EXTENDS_TO_CATEGORY]->(:ConformanceCategory) } AS categories_coverage_extends_to,
       COUNT { (r)-[:HAS_READING_NOTE]->(:ReadingNote)<-[:LICENSED_BY]-(:CarriedClaim) } AS carried_claims,
       COUNT { (c:Criterion) WHERE EXISTS { (c)-[:HAS_CARRIED_CLAIM]->(:CarriedClaim) } } AS criteria_with_carried_claim,
       COUNT { (e)-[:INCLUDES_CRITERION {row_kind: 'response'}]->(c:Criterion)
               WHERE NOT EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm) } AND NOT EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) } } AS no_claim,
       COUNT { (e)-[:INCLUDES_CRITERION {row_kind: 'response'}]->(c:Criterion)
               WHERE NOT EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm) } AND NOT EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) }
                 AND EXISTS { (:PrintedSection)-[:HAS_STATEMENT]->(:SectionStatement)-[:COVERS_CRITERION]->(c) } } AS answered_by_heading_note,
       COUNT { (e)-[:INCLUDES_CRITERION {row_kind: 'response'}]->(c:Criterion)
               WHERE NOT EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm) } AND NOT EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) }
                 AND NOT EXISTS { (:PrintedSection)-[:HAS_STATEMENT]->(:SectionStatement)-[:COVERS_CRITERION]->(c) } AND EXISTS { (r)-[:HAS_SCOPE_STATEMENT]->(:SectionStatement)-[:COVERS_CRITERION]->(c) } } AS left_out_by_standards_table,
       COUNT { (e)-[:INCLUDES_CRITERION {row_kind: 'response'}]->(c:Criterion)
               WHERE NOT EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm) } AND NOT EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) }
                 AND NOT EXISTS { (:PrintedSection)-[:HAS_STATEMENT]->(:SectionStatement)-[:COVERS_CRITERION]->(c) } AND NOT EXISTS { (r)-[:HAS_SCOPE_STATEMENT]->(:SectionStatement)-[:COVERS_CRITERION]->(c) } AND EXISTS { (c)-[:HAS_CARRIED_CLAIM]->(:CarriedClaim) } } AS with_carried_claim,
       COUNT { (e)-[:INCLUDES_CRITERION {row_kind: 'response'}]->(c:Criterion)
               WHERE NOT EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm) } AND NOT EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) }
                 AND NOT EXISTS { (:PrintedSection)-[:HAS_STATEMENT]->(:SectionStatement)-[:COVERS_CRITERION]->(c) } AND NOT EXISTS { (r)-[:HAS_SCOPE_STATEMENT]->(:SectionStatement)-[:COVERS_CRITERION]->(c) } AND NOT EXISTS { (c)-[:HAS_CARRIED_CLAIM]->(:CarriedClaim) } } AS silent
