// =====================================================================================
// CSU East Bay: an open question on 24-25 CIC 47, and the UDL by Design course.
// Follow-on to curate_2026_11_24_csueb_ins_rectify.cypher, run 2026-11-24 by Daniel Fontaine.
//
// 1. Query. The Senate Policies & Documents page does not list 24-25 CIC 47, and the
//    graph holds no record that the full Senate or the President approved it. Daniel
//    Fontaine does not know either. The Query is raised under the 2025-2026 CSU East Bay
//    instruction plan and addresses 1.1 and 7.1, the two entries where CIC 47 is rated 3.
//    No one is named to answer it, because the graph does not say who keeps the Senate
//    record.
//
// 2. Project. Daniel Fontaine supplied a Canvas export of "UDL by Design: CSUEB Faculty
//    Certification" (Canvas course 62569 on csueb.instructure.com, course code UDL-CERT)
//    and reported that the course is not in use. It is recorded as a Project with the
//    export as its Document and a Note on its status.
//    Deliberately not done:
//      No is_evidence_for link. A course nobody takes is not practice in any year, so it
//      cannot evidence an indicator. Because campus membership in the graph comes from
//      evidence links, the Project will not appear in the CSU East Bay inventory until
//      the course runs.
//      No owner and no accountable community. The course names Online Campus as the
//      office that awards the tiers, but no person is named as its author or owner.
//
// Prose follows app/database/ontology/writing-style.md.
// =====================================================================================

// ---------------------------------------------------------------- 1 query
MATCH (wgp:WorkingGroupPlan {plan_identifier: "2025-2026-csueb-ins"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (q:Query {question: "Did the Academic Senate and the President approve 24-25 CIC 47, the Policy on Accessibility in Textbooks and Instructional Materials?"})
ON CREATE SET q.unique_id = replace(randomUUID(), "-", ""),
  q.category = "information_gap",
  q.status = "open",
  q.date_raised = date("2026-11-24"),
  q.detail = "The CIC 47 document records approval by the Committee on Instruction and Curriculum and the Faculty Affairs Committee in 2025. The Senate Policies & Documents page lists policies with their presidential approval dates, such as 25-26 CIC 53, approved 6/23/26. That page does not list CIC 47. The 2025-2026 summaries for 1.1 and 7.1 describe CIC 47 as approved by the two committees, with no presidential approval on record. The answer decides whether CIC 47 counts as campus policy."
MERGE (q)-[:raised_under_plan]->(wgp)
MERGE (q)-[:query_raised_by]->(daniel);

MATCH (q:Query {question: "Did the Academic Senate and the President approve 24-25 CIC 47, the Policy on Accessibility in Textbooks and Instructional Materials?"})
MATCH (y:YearSuccessEvidence) WHERE y.year_identifier IN ["2025-2026-1.1-ins-csueb", "2025-2026-7.1-ins-csueb"]
MERGE (q)-[:addresses_evidence]->(y);

// ---------------------------------------------------------------- 2 project
MERGE (p:Project {title: "UDL by Design: CSUEB Faculty Certification"})
ON CREATE SET p.unique_id = replace(randomUUID(), "-", ""),
  p.retired = false,
  p.description = "A self-paced Canvas course that certifies CSU East Bay faculty in Universal Design for Learning and accessible course design. It has four tiers. Basics takes about two hours and covers Title II, the CSUEB course template, and a UDOIT and TidyUP check of the instructor's own course. Intermediate covers the three UDL principles in modules 3 to 6, with versions for eleven discipline groups. It requires at least 80% of the instructor's own course content to pass UDOIT with no errors. Advanced adds a flexible assessment redesign and a course materials audit, and requires the redesigned course to pass UDOIT with no errors. Campus Lead asks for two workshops a year and mentoring of two colleagues. Online Campus reviews the Intermediate and Advanced portfolios in two windows each year and issues the badges. The course is built and is not in use.";

MERGE (d:Document {name: "UDL by Design: CSUEB Faculty Certification (Canvas export)"})
ON CREATE SET d.unique_id = replace(randomUUID(), "-", ""),
  d.description = "Canvas export (.imscc) of the UDL by Design faculty certification course, Canvas course 62569 on the CSU East Bay Canvas site. It holds 239 pages across a Start Here module and modules 1 to 9, with knowledge checks, portfolio assignments, the CSUEB course template and captioned videos with transcripts.",
  d.uri_path = "https://csueb.instructure.com/courses/62569",
  d.file_path = "",
  d.depreciated = false,
  d.include_in_report = false,
  d.is_administrative_review_documentation = false,
  d.is_milestone_and_measures_documentation = false;

MATCH (p:Project {title: "UDL by Design: CSUEB Faculty Certification"})
MATCH (d:Document {name: "UDL by Design: CSUEB Faculty Certification (Canvas export)"})
MERGE (p)-[r:is_documented_by]->(d)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
  r.included_in_years = [], r.excluded_from_years = [];

MATCH (p:Project {title: "UDL by Design: CSUEB Faculty Certification"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n:Note {name: "udl-by-design-csueb-not-in-use-nov-2026"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
  n.content = "Daniel Fontaine supplied the Canvas export of this course on 2026-11-24 and reported that the course is not in use. It is recorded so the work can be tracked. It evidences no indicator until faculty take it.",
  n.date_created = date("2026-11-24"),
  n.depreciated = false,
  n.include_in_report = false
MERGE (p)-[nr:is_documented_by]->(n)
ON CREATE SET nr.added_date = date("2026-11-24"), nr.modified_date = date("2026-11-24"),
  nr.included_in_years = [], nr.excluded_from_years = []
MERGE (n)-[:created_by]->(daniel);
