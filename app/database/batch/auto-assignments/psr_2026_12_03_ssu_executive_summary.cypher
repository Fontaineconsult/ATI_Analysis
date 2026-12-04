// Sonoma State 2025-2026 President's Summary Report: executive summary.
// Approved by Daniel Fontaine on 2026-12-03. Written last, after every other box was saved.
// Twin of save_presidents_summary_text (queries/committees/update.py), which maps
// executive_summary to PresidentsSummaryReport.executive_summary.
//
// The summary describes the program in each area, at Daniel Fontaine's direction, and
// leaves single results to the boxes below it.
//
// Sources, sentence by sentence
//   1. Minutes of 2026-09-03 ("Where Sonoma sits under the new SFBRN structure") and
//      2026-06-26 (SFBRN's scope is web and procurement).
//   2. Status at a Glance: 22 of 31 instructional materials and 15 of 22 procurement
//      indicators at Defined; 26 of 38 web indicators at Initiated. "Developing practices"
//      is the Status Level rubric's description of Initiated.
//   3. Four instructional materials indicators at Established against one in procurement
//      and none in web. Plan "SSU: Reconstitute the recurring instructional materials
//      committee meetings" (Completed). Evidence summary on 6.8-ins (Tim Hensel's position
//      description, the student team). Metric "Fall 2026 courses remediated (ssu)": 37.
//   4. Metric on SSU Total CSUBuy ICT Reviews (Sara Marquez); SFBRN CSUBuy IT Accessibility
//      Review Procedure; Procurement Working Group minutes of 2026-09-16 and 2026-10-01.
//   5. Title II date from the report template. Saved web.testing box.
//   6. Daniel Fontaine confirmed on 2026-12-03 that no manual evaluation was done. The
//      second fact is the open Concern on 3.5-web, from the minutes of 2026-11-24.
//   7. Saved priorities boxes: 1.6-web and 1.11-pro.
//   8. Saved support_requested box, item 1.
MATCH (:CampusPlan {plan_identifier: "2025-2026-ssu"})-[:has_presidents_summary]->(r:PresidentsSummaryReport)
SET r.executive_summary = "In 2025-26, SFBRN held responsibility for web and procurement accessibility at Sonoma State, while the campus kept responsibility for instructional materials. Most instructional materials and procurement indicators have a documented process, while most web indicators rest on developing practices with no written procedure. Instructional materials is the furthest along, with a committee that meets on a recurring schedule and a staffed remediation program in the Center for Teaching and Educational Technology (CTET), where Tim Hensel's student team completed 37 Fall 2026 courses. Sara Marquez reviews Sonoma State purchases under one SFBRN procedure, in a review queue that the three campuses now share. However, with the Title II deadline set for April 26, 2027, the web program rests on automated scanning alone. No Sonoma State website has had a manual evaluation, and no process ensures that content owners act on scan results. Next year the work is to put the missing procedures in writing, starting with manual evaluation of websites and the ACR review for purchases. Finishing the hire for the approved AT3 position will give SFBRN the staff to write and run those procedures.";
