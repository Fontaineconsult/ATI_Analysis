// What stage 02 added, one row per report: the connections it found, and how the criteria with no claim break down after them.
// A criterion with no claim has a LEAVES_UNCLAIMED edge, written by stage 01. Stage 02 sets the edge's outcome, and the
// last two columns count the edges. conformance_counts gives the number of each outcome.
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
       COUNT { (r)-[:LEAVES_UNCLAIMED]->(:Criterion) } AS no_claim,
       COUNT { (r)-[u:LEAVES_UNCLAIMED]->(:Criterion) WHERE coalesce(u.outcome, 'not_reported') = 'not_reported' } AS silent
