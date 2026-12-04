// SF State: the expanded Verbit captioning contract was signed.
// Reported by Daniel Fontaine on 2026-12-03. The signing date is not on record, so
// completed_date is the date of the report.
// Cypher twin of update_plan(plan_status="Completed", completed_year_name="2025-2026")
// in queries/implementation/update.py: stamps completed_date, links completed_in_year,
// and mirrors an Accomplishment the way create_single_accomplishment_from_plan does
// (name = plan name, description = completion notes + " (<plan uid>)", achieved_through,
// advances_yse per furthered YSE, in_academic_year). The plan furthers no goal.
MATCH (p:Plan {unique_id: "b46053654f3348df96681f1faa14fec1"})
MATCH (ay:AcademicYear {name: "2025-2026"})
SET p.plan_status = "Completed",
    p.completed_date = coalesce(p.completed_date, date("2026-12-03")),
    p.completion_notes = "The expanded Verbit captioning contract was signed. Daniel Fontaine reported the signing on 2026-12-03, and the signing date is not on record. The record does not yet confirm that Academic Technology holds admin access on the account."
MERGE (p)-[:completed_in_year]->(ay);

MATCH (p:Plan {unique_id: "b46053654f3348df96681f1faa14fec1"})
MATCH (ay:AcademicYear {name: "2025-2026"})
WHERE NOT (p)<-[:achieved_through]-(:Accomplishment)
CREATE (a:Accomplishment {
  unique_id: replace(randomUUID(), "-", ""),
  name: p.name,
  description: p.completion_notes + " (" + p.unique_id + ")"})
CREATE (a)-[:achieved_through]->(p)
CREATE (a)-[:in_academic_year]->(ay)
WITH a, p
MATCH (p)-[:furthers_yse]->(y:YearSuccessEvidence)
MERGE (a)-[:advances_yse]->(y);

// The 5.11-ins evidence summary still called the contract in progress. One sentence changes.
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.11-ins-sfsu"})
WHERE y.admin_review_description CONTAINS "The expanded Verbit contract is in progress."
SET y.admin_review_description = replace(y.admin_review_description,
      "The expanded Verbit contract is in progress.",
      "The expanded Verbit contract was signed by December 2026.");
