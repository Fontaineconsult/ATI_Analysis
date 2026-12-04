// Sonoma State 2025-2026 President's Summary Report: executive summary without names.
// Decision by Daniel Fontaine on 2026-12-03: the executive summary names no individuals.
// Twin of save_presidents_summary_text (queries/committees/update.py).
//
// Two sentences changed from psr_2026_12_03_ssu_executive_summary.cypher:
//   3. "where Tim Hensel's student team completed" -> "where a student team completed"
//   4. "Sara Marquez reviews Sonoma State purchases under one SFBRN procedure" ->
//      "Procurement reviews for Sonoma State run under one SFBRN procedure"
// The names stay in the milestones boxes, which credit the work. Sources are unchanged.
MATCH (:CampusPlan {plan_identifier: "2025-2026-ssu"})-[:has_presidents_summary]->(r:PresidentsSummaryReport)
SET r.executive_summary = "In 2025-26, SFBRN held responsibility for web and procurement accessibility at Sonoma State, while the campus kept responsibility for instructional materials. Most instructional materials and procurement indicators have a documented process, while most web indicators rest on developing practices with no written procedure. Instructional materials is the furthest along, with a committee that meets on a recurring schedule and a staffed remediation program in the Center for Teaching and Educational Technology (CTET), where a student team completed 37 Fall 2026 courses. Procurement reviews for Sonoma State run under one SFBRN procedure, in a review queue that the three campuses now share. However, with the Title II deadline set for April 26, 2027, the web program rests on automated scanning alone. No Sonoma State website has had a manual evaluation, and no process ensures that content owners act on scan results. Next year the work is to put the missing procedures in writing, starting with manual evaluation of websites and the ACR review for purchases. Finishing the hire for the approved AT3 position will give SFBRN the staff to write and run those procedures.";
