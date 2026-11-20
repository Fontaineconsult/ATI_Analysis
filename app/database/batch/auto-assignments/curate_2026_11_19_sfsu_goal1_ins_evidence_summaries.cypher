// curate_2026_11_19_sfsu_goal1_ins_evidence_summaries.cypher
//
// Date: 2026-11-19
//
// Why: /maturity-status-reviewer over SFSU 2025-2026 Goal 1 (1.1-ins, 1.2-ins, 1.6-ins),
// run after curate_2026_11_19_sfsu_goal1_ins_rectify_v2.cypher rated the evidence links.
// This file rewrites the three Evidence Summaries (admin_review_description), which the
// public report prints.
//
// What changed in the summaries and why:
//   - S08-249 is live again and unenforced (user, 2026-11-19). 1.1 no longer says the
//     process runs "without a current policy".
//   - "Academic Affairs forwards the Chancellor's Office memo each term" is removed from
//     1.1 and 1.2. Chris Farmer wrote that the step is not confirmed.
//   - "The Spring 2027 cycle is running on the same schedule" is removed from 1.1. The
//     Spring 2027 cycle belongs to the 2026-2027 entry.
//   - "The dataset behind it covers all 6,185 Fall 2026 sections and is on file" is
//     removed from 1.6. No record in the graph supports it.
//   - The 60 to 80 percent figure moves from 1.1 to 1.6 and is attributed to Chris
//     Farmer, November 2026. No report or Metric in the graph holds it.
//   - The review graded 1.6 at Initiated on one report in the year. The user kept
//     Defined, and the 1.6 summary names what holds Defined and what blocks Established.
//     The user does not hold the full Fall 2026 dataset.
//
// Deliberately not done: no status_is change, no Recommendation nodes, no satisfies
// changes. Each SET is guarded on the opening of the current text, so a summary edited
// since this file was written is left alone.

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.1-ins-sfsu"})
WHERE y.admin_review_description STARTS WITH "San Francisco State operates a timely adoption communication process each term that its own policy does not drive."
SET y.admin_review_description = "San Francisco State has a written timely adoption policy that no office enforces, but its bookstore runs an adoption process each term. Academic Senate Policy S08-249, adopted in 2008, has the Office of the Provost set adoption deadlines each year with enough lead time for the Disability Programs and Resource Center to obtain accessible copies. PolicyStat shows no revision since 2008. Follett, the company that operates the campus bookstore, reminds the deans of each deadline and sends them the sections still missing a selection. Follett staff also contact faculty directly until classes begin. The University Corporation's Bookstore Advisory Committee approved a recommendation in spring 2026 that writes this process down, and the Provost's Office has not adopted it. The Faculty Affairs Committee of the Academic Senate began revising S08-249 in September 2026.\n\nThe indicator is at Defined because the campus has a written policy and a draft procedure that matches the practice. It has not reached Established because the campus has adopted neither the recommendation nor a revised policy, and no position description assigns the coordination.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.2-ins-sfsu"})
WHERE y.admin_review_description STARTS WITH "San Francisco State pursues compliance with timely adoption through the bookstore's term messaging"
SET y.admin_review_description = "San Francisco State meets timely adoption through its bookstore operator rather than through campus staff assigned to the work. Follett, the company that operates the campus bookstore, reminds the deans before each adoption deadline and reports the sections still missing a selection. Follett staff also contact faculty directly until classes begin. Deans are expected to pass the reminders to department chairs, and the record does not show whether they do. Chris Farmer coordinates the campus side for the University Corporation, which holds the Follett contract, and in November 2026 he asked to hand the work off. The Associate Vice President for Academic Affairs Operations once sent the reminders for the Provost, and that position no longer exists. Follett's virtual office hours for faculty in November and December 2024 are the most recent adoption training on record.\n\nThe indicator is at Defined because Follett follows the same sequence each term and the Bookstore Advisory Committee's recommendation documents that sequence. It has not reached Established because no staff time is allocated to the work, the Provost's Office has not taken on the step the recommendation assigns it, and the campus does not enforce S08-249.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.6-ins-sfsu"})
WHERE y.admin_review_description STARTS WITH "San Francisco State receives adoption performance reports each term from its bookstore operator"
SET y.admin_review_description = "San Francisco State receives adoption performance reports from its bookstore operator, but the campus does not set what the reports contain or when they arrive. On July 30, 2026, Follett, the company that operates the campus bookstore, sent the deans a spreadsheet of Fall 2026 sections without a course material selection. The spreadsheet gives the share missing in each department and lists each section. Over 1,600 sections were still outstanding fewer than 30 days before classes began. Chris Farmer, who coordinates the campus side for the University Corporation, called it the first such report he had seen. He reported in November 2026 that Fall 2026 adoptions rose from 60 percent to 80 percent. The reports count missing selections and do not say whether the selected materials can be made accessible before instruction.\n\nThe indicator is at Defined because Follett's report follows the reporting step the Bookstore Advisory Committee's recommendation documents, and the report reaches a known set of recipients in the deans. It has not reached Established because only one term's report is on record, Follett sets the report's content and recipients, and no campus office has a named part in reading or acting on the reports.";
