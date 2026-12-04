// SF State 2025-2026 President's Summary Report: priorities and their plans.
// Approved by Daniel Fontaine on 2026-12-03.
//
// Twins of app functions, with their side effects reproduced:
//   remove_prioritized_indicator / add_prioritized_indicator -> the edge only
//   add_plan     -> unique_id, in_academic_year, furthers_yse; no completed_date
//   update_plan  -> is_campus_plan only, status unchanged, so no side effect
//
// The picks, three per area, each below Established:
//   Web  1.4-web, 1.6-web, 1.14-web. The mark on 1.11-web is removed (the box takes three).
//   Ins  1.1-ins, 4.3-ins, 6.5-ins. The marks on 6.8-ins and 5.13-ins are removed. Course
//        remediation (6.8-ins) is reported as a milestone.
//   Pro  4.6-pro, 5.9-pro, 1.4-pro. The mark on 1.11-pro is removed because 1.11-pro is
//        Established.
//
// Plans
//   - 1.6-web had no plan. Daniel Fontaine confirmed that no manual evaluation exists at
//     SF State, so the new plan says so.
//   - The Academic Technology documentation catalog plan gains a link to 4.3-ins, where its
//     status note already sits, and the campus-plan flag.
//   - The timely adoption plan gains the campus-plan flag.

// 1. Marks removed.
MATCH (w:WorkingGroupPlan)-[r:prioritizes_success_indicator]->(si:SuccessIndicator)
WHERE (w.plan_identifier = "2025-2026-sfsu-web" AND si.composite_key = "1.11-web")
   OR (w.plan_identifier = "2025-2026-sfsu-ins" AND si.composite_key IN ["6.8-ins", "5.13-ins"])
   OR (w.plan_identifier = "2025-2026-sfsu-pro" AND si.composite_key = "1.11-pro")
DELETE r;

// 2. Marks added.
UNWIND [
  {wgp: "2025-2026-sfsu-ins", si: "1.1-ins"},
  {wgp: "2025-2026-sfsu-ins", si: "6.5-ins"},
  {wgp: "2025-2026-sfsu-pro", si: "1.4-pro"}
] AS row
MATCH (w:WorkingGroupPlan {plan_identifier: row.wgp})
MATCH (si:SuccessIndicator {composite_key: row.si})
MERGE (w)-[:prioritizes_success_indicator]->(si);

// 3. The manual evaluation plan for 1.6-web.
MATCH (ay:AcademicYear {name: "2025-2026"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.6-web-sfsu"})
MERGE (p:Plan {description: "Write the procedure for manual accessibility evaluation of SF State websites, CMS templates, documents and third-party web applications. The procedure sets the evaluation schedule, the test methods, the evaluator and the reporting of results to content owners. No manual evaluation exists at SF State in 2025-2026. No owner is named yet. Done when the procedure is published and the first evaluation under the procedure is on record."})
ON CREATE SET p.unique_id = replace(randomUUID(), "-", ""),
              p.name = "SFSU: Write the manual accessibility evaluation procedure for SF State websites and documents",
              p.plan_status = "Not Started",
              p.is_campus_plan = true,
              p.is_key_plan = false,
              p.abandoned = false
MERGE (p)-[:in_academic_year]->(ay)
MERGE (p)-[:furthers_yse]->(y);

// 4. The documentation catalog plan reaches 4.3-ins.
MATCH (p:Plan {unique_id: "92ae431c87f747c4a0946ef396700ba9"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.3-ins-sfsu"})
SET p.is_campus_plan = true
MERGE (p)-[:furthers_yse]->(y);

// 5. The timely adoption plan shows as a campus plan.
MATCH (p:Plan {unique_id: "0246f977-1791-4d93-96d2-8e64df23a6c2"})
SET p.is_campus_plan = true;
