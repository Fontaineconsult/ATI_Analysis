// CSU East Bay 2025-2026 President's Summary Report: rewrite of every box against
// app/database/ontology/writing-style.md as amended 2026-12-03 ("Say what a document
// does", "Use the noun, not the indirect question"), and the executive summary in the
// program-level, no-names form of the executive-summary skill.
// Approved by Daniel Fontaine on 2026-12-03, with these decisions:
//   - CSU East Bay, not SFBRN, published the accessibility statement.
//   - Manual evaluation by Accessibility Services or Level Access is old information with
//     no documentation. The two notes behind the claim are depreciated and the two
//     evidence summaries that repeated the claim are rewritten. Statuses are unchanged.
//   - Pope Tech scans are scheduled. The schedule is the scan configuration in Pope Tech.
//   - The count of declined Canvas tools is left out of the report.
//   - Instructional Materials priority marks move to the three indicators in the box.
//   - Support Requested gains the SFBRN web requests, framed from the CSU East Bay record.
// Twin of save_presidents_summary_text (queries/committees/update.py) for the box text.
// Plan.description is a plain SET, as update_plan writes it while the status is unchanged.
//
// Sources: report_text_for_report, report_inputs_* and every Plan on the year's evidence,
// read 2026-12-03. Zach Oshri's written report input (Message "RE: CSUEB ATI President's
// Summary Report input"). Minutes of 2026-08-19 (TAAP signing step), 2026-08-31 (alternative
// media caseload, AT3 position), 2026-10-28 (Impact Matrix walkthrough), 2026-11-24 (web
// check-in: Level Access renewal, web working group, CMS undecided). Metrics of 2026-12-01,
// 2026-10-12 and 2026-11-30. Evidence summaries for 7.6-web, 1.6-web, 1.8-pro, 1.9-pro, 5.9-pro.

// 1. Executive summary and Support Requested.
MATCH (:CampusPlan {plan_identifier: "2025-2026-csueb"})-[:has_presidents_summary]->(r:PresidentsSummaryReport)
SET r.executive_summary = "In 2025-26, SFBRN took over web and procurement accessibility for CSU East Bay, while the campus kept responsibility for instructional materials. Most instructional materials and procurement indicators have a documented process, while most web indicators rest on developing practices with no written procedure. Instructional materials is the furthest along, with a remediation service in Academic Technology where student assistants worked on 5,446 faculty files across 184 courses. Procurement reviews for CSU East Bay run under one SFBRN procedure, in a review queue that the three campuses now share. However, with the Title II deadline set for April 26, 2027, the web program rests on automated scanning, which the campus homepage does not pass. No campus website had a manual evaluation in 2025-26, and the remediated PDFs are not yet on the public sites. Next year SFBRN and the campus will write the missing procedures, starting with manual evaluation of websites and the ACR review for purchases. Finishing the hire for the approved AT3 position will give SFBRN the staff to write and run those procedures.",
    r.support_requested_narrative = "1. Staffing for web and procurement. SFBRN has budget approval for an Accessibility Specialist (AT3) who will work on web and procurement accessibility for the three campuses. The position is not yet posted. Support for the hiring process is requested, so that the specialist is in place before the Title II deadline of April 26, 2027.\n2. Web leadership. The SFBRN web director position has been vacant since the previous director left. CSU East Bay has no web accessibility subcommittee, and SFBRN cannot form a web working group for the three campuses until a director is in place. Support for filling the position is requested.\n3. A decision on the Level Access contract. CSU East Bay holds a contract with Level Access for accessibility consultation and developer training. Level Access has asked about renewal, and no one has been named to decide. A decision on the renewal is requested before SFBRN writes the manual evaluation procedure (1.6-web).";

// 2. Web.
MATCH (a:PriorityAreaSummary {summary_identifier: "2025-2026-csueb-psr-web"})
SET a.milestones_narrative = "1. CSU East Bay published a public accessibility statement at csueastbay.edu/ati/accessibility-statement.html. The statement sets WCAG 2.1 Level AA as the target and links the barrier report form, Accessibility Services and the complaint routes. 1.19-web rose from Not Started to Defined.\n2. SFBRN added three digital accessibility ticket types and a Digital Accessibility routing category to the service catalog, and tested the routing.\n3. Zach Oshri remediated every public PDF and Excel file on the CSU East Bay Cascade sites. The SFBRN web team will replace the originals with the remediated files once the team has a written swap procedure.\n4. SFBRN runs scheduled Pope Tech scans of the CSU East Bay public sites. 1.4-web rose from Initiated to Defined.",
    a.testing_statement = "The homepage, csueastbay.edu, does not pass automated testing. Pope Tech (WAVE) found 17 errors on December 1, 2026. 13 are very low contrast and 4 are links to inaccessible PDFs.\nNo data exists for website templates or high-traffic pages.\nAcross all campus sites, 47,845 of the 55,794 errors Pope Tech found on October 12, 2026 are links to inaccessible PDFs.\nNo manual evaluation took place in 2025-26.\nThe SFBRN web team will replace the original PDFs with the remediated versions once the team has a written swap procedure. Writing the manual evaluation procedure is a priority for next year (1.6-web).",
    a.priorities_narrative = "1. 1.2-web: SFBRN will build one list of the web applications and third-party tools the CSU East Bay sites serve, starting with public tools that need no sign-on. SFBRN will review each tool for accessibility in P2P, the purchasing system. A tool that fails the review moves to retirement, a pause or access by request, announced before the next term starts.\n2. 1.6-web: SFBRN will write the procedure for manual accessibility evaluation of campus websites, page templates and web applications. The procedure sets the evaluation schedule, the test methods and the reporting of results to content owners. The procedure depends on a decision about renewing the Level Access contract.\n3. 5.5-web: SFBRN will build an accessibility course that content editors complete before they get editing access. Zach Oshri's instructional materials course is the starting point.";

// 3. Procurement.
MATCH (a:PriorityAreaSummary {summary_identifier: "2025-2026-csueb-psr-pro"})
SET a.milestones_narrative = "1. CSU East Bay ICT purchases now go through CSUBuy under the SFBRN IT Accessibility Review Procedure. In 2025-26 the campus completed 144 IT Request purchases out of 197 submitted. Margaret Price and Jonathan Hale completed 249 accessibility reviews. The count treats every ICT review in CSUBuy as an accessibility review, because SFBRN cannot yet pull an exact figure.\n2. SFBRN drafted an Impact Matrix that sets the level of Section 508 review for each purchase and renewal. The procurement working group walked through the draft with the CSU East Bay reviewers on October 28.\n3. 1.8-pro, 1.9-pro and 5.9-pro rose from Not Started to Defined. SFBRN reviewers check each vendor's conformance report, reuse reviews from the other SFBRN campuses, and ask each vendor for a current report. Academic Technology reviews each Canvas integration before installation.",
    a.priorities_narrative = "1. 4.6-pro: SFBRN will finish the TAAP authoring workflow and write the TAAP procedure. The workflow adds Accessibility Services to the signing step, with earlier consultation on request. CSU East Bay completed no TAAPs in the 2025-26 cycle.\n2. 1.11-pro: SFBRN will publish the official ACR Review Procedure. The procedure applies the SFBRN Impact Matrix to each ACR. The matrix gives every reviewer one rule for turning a product's exposure and the severity of its barriers into a decision to approve, approve with a TAAP, or deny.\n3. 1.7-pro: SFBRN will review the CSU East Bay P-card policy now that P-card purchasing is centralized in SFBRN. The revised policy will set the conditions under which a P-card purchase of ICT needs an accessibility review, and cardholder training will include the review step.";

// 4. Instructional Materials.
MATCH (a:PriorityAreaSummary {summary_identifier: "2025-2026-csueb-psr-ins"})
SET a.milestones_narrative = "1. Zach Oshri's alternative media caseload grew from fewer than ten students to 21 by August 2026. Zach Oshri also built a nightly service that turns on Verbit captioning for every new Canvas course.\n2. Academic Technology runs a remediation service for course materials. Every department has a scorecard from UDOIT, the Canvas accessibility checker, that refreshes nightly. Student assistants remediate the Word, PowerPoint and PDF files that faculty send through one form. The student assistants also produce alternative media. In 2025-26 the service worked on 5,446 files across 184 courses.\n3. Academic Technology reviews each Canvas integration for accessibility before installation, and reviews paid tools such as Respondus and Watermark again at renewal.",
    a.priorities_narrative = "1. 1.6-ins: Each term Academic Technology will send an adoption report to the Provost's office and the Affordable Learning Committee. The adoption monitoring dashboard already calculates the adoption rate, OER and library coverage, and projected savings. Instructor reminders began in Fall 2026, so the reports will also show whether on-time adoption improves under 1.1-ins.\n2. 5.16-ins: Academic Technology will publish the integration review procedure and keep a log of denied requests. Every request goes through canvas@csueastbay.edu and P2P, the purchasing system. Academic Technology will also move the 28 Canvas vendors without a CSUBuy review through P2P. Those reviews supply the records 5.15-ins and 6.9-ins lack and support 8.13-ins.\n3. 4.5-ins: In Fall 2026 Zach Oshri built an automation that pulls each alternative media student's course content directly from Canvas. Next, Academic Technology and Accessibility Services will write the procedure for that route. The procedure sets the point at which staff get course access relative to the start of instruction. The Alternative Media and Disability Services communities of practice share this indicator.";

// 5. Instructional Materials priority marks follow the box.
MATCH (w:WorkingGroupPlan {plan_identifier: "2025-2026-csueb-ins"})-[r:prioritizes_success_indicator]->(si:SuccessIndicator)
WHERE si.composite_key IN ["1.1-ins", "4.11-ins", "5.14-ins", "6.2-ins", "6.4-ins", "6.7-ins", "9.3-ins"]
DELETE r;

MATCH (w:WorkingGroupPlan {plan_identifier: "2025-2026-csueb-ins"})
MATCH (si:SuccessIndicator) WHERE si.composite_key IN ["1.6-ins", "5.16-ins", "4.5-ins"]
MERGE (w)-[:prioritizes_success_indicator]->(si);

// 6. Depreciate the two carried-over notes that claim manual evaluation.
MATCH (n:Note)
WHERE n.unique_id IN ["de12ab43d8334adf97b82de99cede232", "2d0f1fec9bc34d52bb9d104d172d9158"]
SET n.depreciated = true,
    n.depreciated_date = date("2026-12-03");

// 7. The two 2025-2026 evidence summaries that repeated the claim. Statuses unchanged.
UNWIND [
  {yse: "2025-2026-1.6-web-csueb",
   d: "No manual evaluation of a CSU East Bay website or application is on record for 2025-2026. Level Access has asked about renewing its contract with the campus, and no one has been named to decide. The campus plan marks the indicator a priority and holds a plan to write the manual evaluation procedure. The status for 2025-2026 is Initiated because the campus plan holds a plan for the procedure, but no procedure exists and no evaluation is on record."},
  {yse: "2025-2026-1.1-web-csueb",
   d: "No one at CSU East Bay holds a written assignment for evaluating campus websites. Web Services runs the Cascade sites, and the shared SFBRN IT organization runs the Pope Tech scans. The status for 2025-2026 is Initiated because the two teams divide the evaluation by custom, and no charter or position description assigns the evaluation process."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.yse})
SET y.admin_review_description = row.d;

// 8. Four plan descriptions that used the same constructions.
MATCH (p:Plan {unique_id: "a2158d1f6e394a3899faf02bf28a9771"})
SET p.description = "Write the procedure for manual accessibility evaluation of CSU East Bay websites, page templates and web applications. The procedure sets the evaluation schedule, the test methods, the evaluator and the routing of findings to remediation. Level Access has asked about renewing its contract with the campus and nobody has been named to decide, so the procedure depends on that decision. Done when the procedure is written, stored where site owners can reach it, and has been run once.";

MATCH (p:Plan {unique_id: "4b635987af244e3a837e2dc858952376"})
SET p.description = "P-card purchasing is centralized in SFBRN, but CSU East Bay still evidences its P-card indicators with the CSUEB P-card Policy. Review the policy so it covers centralized purchasing, sets the conditions under which a P-card purchase of ICT needs an accessibility review, and puts the review step in cardholder training. No reviewer or date is named yet. Done when the revised policy is published and cardholder training covers the accessibility review.";

MATCH (p:Plan {unique_id: "84018876988949518301336184e40aa7"})
SET p.description = replace(p.description,
      "Write and publish one Guidance page for the three SFBRN campuses that tells purchase requesters how the accessibility review works in CSUBuy, tells vendors what documentation the CSU asks for, and names the laws and CSU policy behind the review.",
      "Write and publish one Guidance page for the three SFBRN campuses. The page gives purchase requesters the steps of the accessibility review in CSUBuy, gives vendors the list of required documentation, and cites the laws and CSU policy behind the review.");

MATCH (p:Plan {unique_id: "55718bcd71e14cd28a8396ef6c597415"})
SET p.description = replace(p.description,
      "CSU East Bay content editors complete an accessibility course before they get Cascade editing access, as Sonoma State editors do.",
      "CSU East Bay content editors complete an accessibility course before they get editing access.");
