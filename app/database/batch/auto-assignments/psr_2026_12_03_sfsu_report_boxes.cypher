// SF State 2025-2026 President's Summary Report: first save of the milestones, testing,
// priorities and Support Requested boxes.
// Approved by Daniel Fontaine on 2026-12-03. The Executive Summary is written last and is
// not in this file.
// Twin of save_presidents_summary_text (queries/committees/update.py), with the side
// effects of get_or_create_presidents_summary and get_or_create_priority_area_summary
// (queries/committees/create.py) reproduced: the report and the three area summaries are
// created on first use with a generated unique_id, the report status "draft", and the
// edges has_presidents_summary, has_priority_area_summary and summarizes.
//
// Sources
//   ins   Canvas ATI points Metric of 2026-12-03; evidence summaries on 1.1, 1.2, 1.6,
//         5.11, 6.7, 6.8 and 7.5-ins; the Verbit plan completed 2026-12-03; the JEDI PIE 2.0
//         Accomplishment; minutes of 2026-08-03, 2026-09-08 and 2026-10-26; the timely
//         adoption, documentation catalog and DesignPLUS plans.
//   web   Pope Tech Metric of 2026-10-12; the ticket type and CCC resources Accomplishments;
//         minutes of 2026-10-01 and 2026-11-24; the Pope Tech and manual evaluation plans.
//   pro   BuyIT, CSUBuy and TAAP Metrics of 2026-11-30; minutes of 2026-10-01 and 2026-10-28;
//         the TAAP, Impact Matrix and Guidance page plans.
//   support  minutes of 2026-10-01 and 2026-11-24; the open Recommendations on 1.1-ins and
//         1.2-ins; the open Concern on 2.9-web.
//
// Decisions by Daniel Fontaine on this text
//   - The sentence hedging the CSUBuy review count is left out.
//   - The site launch is not an ATI milestone and is left out of web.milestones.
//   - A fourth support request, on a retirement date for BuyIT, is held back for a decision.

// 1. The report.
MATCH (cp:CampusPlan {plan_identifier: "2025-2026-sfsu"})
MERGE (r:PresidentsSummaryReport {report_identifier: "2025-2026-sfsu-psr"})
ON CREATE SET r.unique_id = replace(randomUUID(), "-", ""), r.status = "draft"
MERGE (cp)-[:has_presidents_summary]->(r)
SET r.support_requested_narrative = "1. Staffing for web and procurement. SFBRN has budget approval for an Accessibility Specialist (AT3) who will work on web and procurement accessibility for the three campuses. The position is not yet posted. Support for the hiring process is requested, so that the specialist is in place before the Title II deadline of April 26, 2027.\n2. Web leadership. The SFBRN web director position has been vacant since the previous director left. The web working group cannot be rebuilt until a director is in place. Support for filling the position is requested.\n3. An owner for timely adoption. The Associate Vice President position that ran timely adoption no longer exists, and the University Corporation coordinates the work without an assignment. A named position in Academic Affairs is requested, along with the Provost's Office's approval of the process the Bookstore Advisory Committee adopted.";

// 2. The three area summaries.
UNWIND [
  {wg: "ins",
   milestones: "1. Academic Technology took on Canvas course remediation in spring 2026. In Fall 2026 the team removed 79.1 percent of the ATI points, a measure of accessibility deficit weighted by enrollment, across 2,463 courses. The average UDOIT score rose from 74.4 percent to 86.4 percent. 6.7-ins and 6.8-ins rose from Not Started to Defined.\n2. The campus began rebuilding its timely adoption process. The Bookstore Advisory Committee approved a written adoption process in spring 2026. On July 30, 2026, Follett sent the deans a report of the Fall 2026 sections with no course material selection. Chris Farmer reported that Fall 2026 adoptions rose from 60 percent to 80 percent. 1.1-ins, 1.2-ins and 1.6-ins rose from Not Started to Defined.\n3. SF State signed an expanded Verbit captioning contract. Academic Technology captions Canvas Studio video through Verbit.\n4. Academic Technology licensed DesignPLUS, a Canvas course design tool with an accessibility checker, and piloted it with 12 faculty.\n5. CEETL launched the JEDI PIE 2.0 Certificate Program, which includes a module on Universal Design for Learning and accessible course materials. More than 50 faculty completed each of the first two parts. Fifteen faculty took part in the Fall 2026 Teaching Square.",
   priorities: "1. 1.1-ins: The campus will see through the timely adoption work begun in 2025-26. The Academic Senate will finish revising Policy S08-249, which dates from 2008. The Provost's Office will approve the process the Bookstore Advisory Committee adopted in spring 2026. The campus will collect adoption figures from Follett each term and report them to campus administration.\n2. 4.3-ins: Academic Technology will publish its accessibility documentation catalog for faculty. The catalog covers remediation of existing course materials and authoring of accessible new materials. The catalog was not public as of October 26, 2026.\n3. 6.5-ins: Academic Technology will publish self-service DesignPLUS onboarding materials before the spring 2027 semester. Academic Technology will also complete its evaluation of DesignPLUS.",
   testing: null},
  {wg: "web",
   milestones: "1. SFBRN added three digital accessibility ticket types and a Digital Accessibility routing category to the service catalog, and tested the routing.\n2. SFBRN publishes Pope Tech and Equidox guidance for content editors on the SFBRN ATI website, with the CCC training resources and WebAIM. 5.5-web rose from Initiated to Defined.\n3. SFBRN ran scheduled Pope Tech scans of the previous SF State sites. The October 12, 2026 scan covered 125 of 290 sites and 21,960 pages. 1.4-web rose from Initiated to Defined.",
   priorities: "1. 1.4-web: SFBRN will configure Pope Tech to scan the new SF State website. SFBRN will rebuild the scan groups for the new URL structure and record a first scan of the homepage.\n2. 1.6-web: SFBRN will write the procedure for manual accessibility evaluation of campus websites, CMS templates, documents and third-party web applications. The procedure sets the evaluation schedule, the test methods and the reporting of results to content owners.\n3. 1.14-web: SFBRN will assign each Pope Tech scan group to a named content owner. No step sends scan results to content owners today.",
   testing: "No automated test result exists for the homepage, sfsu.edu. SF State launched a new website in November 2026. Pope Tech (WAVE) is not yet configured to scan the new site.\nNo data exists for website templates or high-traffic pages.\nThe last scan on record covers the previous sites. On October 12, 2026, Pope Tech found 66,049 errors across 21,960 pages. 54,881 are very low contrast and 4,376 are links to PDFs with errors or no tags.\nNo manual evaluation exists.\nConfiguring Pope Tech for the new site (1.4-web) and writing a manual evaluation procedure (1.6-web) are priorities for next year."},
  {wg: "pro",
   milestones: "1. SF State ICT purchases go through BuyIT and CSUBuy. In 2025-26 the campus closed 1,617 BuyIT IT Review requests and completed 69 IT Request purchases in CSUBuy out of 96 submitted. Mantasha Lakdawala completed 70 accessibility reviews in CSUBuy.\n2. SF State signed 2 TAAPs in the 2025-26 reporting cycle.\n3. SFBRN drafted an Impact Matrix that sets the level of Section 508 review for each purchase and renewal. The procurement working group walked through the draft on October 28.\n4. Reviewers at the three SFBRN campuses now share one review queue in CSUBuy. SF State requests still pass through BuyIT first, so reviewers at the other campuses cannot yet pick them up.",
   priorities: "1. 4.6-pro: SFBRN will finish the TAAP authoring workflow and write the TAAP procedure.\n2. 1.4-pro: SFBRN will publish the official SFBRN Impact Matrix. The matrix gives every reviewer one rule for turning a product's exposure and the severity of its barriers into a decision to approve, approve with a TAAP, or deny.\n3. 5.9-pro: SFBRN will publish one accessible procurement Guidance page on the SFBRN ATI website. The page gives purchase requesters the steps of the accessibility review in CSUBuy and gives vendors the list of required documentation. The SF State procurement pages will link to the SFBRN page.",
   testing: null}
] AS row
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-sfsu-psr"})
MATCH (w:WorkingGroupPlan {plan_identifier: "2025-2026-sfsu-" + row.wg})
MERGE (a:PriorityAreaSummary {summary_identifier: "2025-2026-sfsu-psr-" + row.wg})
ON CREATE SET a.unique_id = replace(randomUUID(), "-", "")
MERGE (r)-[:has_priority_area_summary]->(a)
MERGE (a)-[:summarizes]->(w)
SET a.milestones_narrative = row.milestones,
    a.priorities_narrative = row.priorities
FOREACH (_ IN CASE WHEN row.testing IS NULL THEN [] ELSE [1] END |
  SET a.testing_statement = row.testing);
