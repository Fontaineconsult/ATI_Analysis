// CSU East Bay 2025-2026 President's Summary Report: third-person voice and the
// Academic Technology attribution for Zach Oshri's work.
//
// Report text: twin of save_presidents_summary_text (plain SET on
// PresidentsSummaryReport / PriorityAreaSummary text properties; the function has no
// other side effects).
//   - executive_summary: rewritten to the approved shape (two overview sentences, two
//     successes from IM and Web, "However" before the concern); alternative media
//     sentence removed (its 7-9 -> 21 figure dates to 2026-08-31, not 2025-26).
//   - ins.milestones / ins.priorities: first person -> third person; milestone 1 no
//     longer claims 4.3-ins reached Established (the graph has Defined in 2024-25 and
//     2025-26).
//   - web.milestones 1, web.priorities, pro.priorities: "We" -> "SFBRN" (SFBRN carries
//     Web and Procurement for CSU East Bay).
// Graph records (user: "those items for 6.8 and 6.7 should be to AT and Zach"):
//   - 2025-2026 IM-6.7 / IM-6.8 admin_review_description: Online Campus -> Academic
//     Technology. "The Online Campus compliance page" stays: it names the source page.
//   - Instructional Materials Remediation Dashboard description: the Online Campus lead
//     -> Zach Oshri, the ATI Coordinator; Zach worked_on the dashboard.
//   - Accessible Course Materials Remediation Form: accountable_community Academic
//     Technology. Its description is the form's own text and is not edited.

// 1. Executive summary
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-csueb-psr"})
SET r.executive_summary = "In 2025-26, SFBRN took over web and procurement accessibility for CSU East Bay, while the campus kept responsibility for instructional materials. Most instructional materials and procurement indicators now have a documented process, while most web indicators are still at the Initiated level. Zach Oshri and the Academic Technology team built a remediation service that worked on 5,446 faculty files across 184 courses. On the web side, Zach also remediated every public PDF and Excel file on the CSU East Bay Cascade sites. However, with the Title II deadline set for April 26, 2027, the campus homepage still fails automated testing. Additionally, no campus website has had a manual evaluation. Next year the work is to put the remediated PDFs on the public sites, begin regular manual evaluation, and complete the first TAAPs for products that do not conform. Finishing the hire for the approved AT3 position will give the network the staff to implement this work.";

// 2. Instructional Materials
MATCH (s:PriorityAreaSummary {summary_identifier: "2025-2026-csueb-psr-ins"})
SET s.milestones_narrative = "1. Zach Oshri's alternative media caseload grew from fewer than ten students to 21 by August 2026. He also automated Verbit captioning on every new Canvas course.
2. Academic Technology runs a remediation service for course materials. Every department has a UDOIT scorecard that refreshes nightly. Student assistants remediate the Word, PowerPoint and PDF files that faculty send through one form. They also produce alternative media. In 2025-26 the service worked on 5,446 files across 184 courses.
3. Canvas integrations now pass an accessibility review before installation. The review turned away at least 12 tools that faculty requested in 2025-26. Respondus, Watermark and other paid tools were reviewed again at renewal.",
    s.priorities_narrative = "1. 1.6-ins: The adoption monitoring dashboard calculates the adoption rate, OER and library coverage, and projected savings. Each term Academic Technology will send a report to the Provost's office and the Affordable Learning Committee. Instructor reminders began in Fall 2026, so the reports will also show whether on-time adoption improves under 1.1-ins.
2. 5.16-ins: Academic Technology will publish the integration review procedure and keep a log of denied requests. Every request goes through canvas@csueastbay.edu and P2P. The 28 Canvas vendors without a CSUBuy review will move through P2P. That builds the review records 5.15-ins and 6.9-ins lack and supports 8.13-ins.
3. 4.5-ins: In Fall 2026 Zach Oshri built an automation that pulls each alternative media student's course content directly from Canvas. The next step is a written procedure, drafted with Accessibility Services, that documents the route and states when staff get access relative to the start of instruction. The Alternative Media and Disability Services communities of practice share this indicator.";

// 3. Web
MATCH (s:PriorityAreaSummary {summary_identifier: "2025-2026-csueb-psr-web"})
SET s.milestones_narrative = replace(s.milestones_narrative,
        "1. We published a public accessibility statement at",
        "1. SFBRN published a public accessibility statement for CSU East Bay at"),
    s.priorities_narrative = replace(s.priorities_narrative, "We will ", "SFBRN will ");

// 4. Procurement
MATCH (s:PriorityAreaSummary {summary_identifier: "2025-2026-csueb-psr-pro"})
SET s.priorities_narrative = replace(replace(replace(s.priorities_narrative,
        "We will ", "SFBRN will "),
        "ACR  Review", "ACR Review"),
        "the CSUEB P-card policy", "the CSU East Bay P-card policy");

// 5. IM-6.7 evidence summary
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.7-ins-csueb"})
SET y.admin_review_description = replace(y.admin_review_description,
        "UDOITOrchestrator, an Online Campus extension,",
        "UDOITOrchestrator, an Academic Technology extension,");

// 6. IM-6.8 evidence summary (the compliance page keeps its name)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.8-ins-csueb"})
SET y.admin_review_description = replace(replace(replace(replace(y.admin_review_description,
        "Online Campus remediates course content", "Academic Technology remediates course content"),
        "Online Campus student assistants", "Academic Technology student assistants"),
        "Online Campus works first", "Academic Technology works first"),
        "because Online Campus remediates courses", "because Academic Technology remediates courses");

// 7. Remediation Dashboard: description names Zach; Zach worked on it
MATCH (t {unique_id: "61a432eed0524761924555edcce79884"})
SET t.description = replace(t.description,
        "the Online Campus lead contacts that department",
        "Zach Oshri, the ATI Coordinator, contacts that department");

MATCH (p:Person {name: "Zach Oshri"}), (t {unique_id: "61a432eed0524761924555edcce79884"})
MERGE (p)-[w:worked_on]->(t)
ON CREATE SET w.role_handle = "role:accessibility-specialist", w.added_date = date();

// 8. Remediation Form: accountable to Academic Technology
MATCH (f {unique_id: "3d7a8864f9f94f66a7b84c9bd246536e"}),
      (c:CommunityOfPractice {unique_id: "072985b5c7a245f4af5a8aa72068d9e0"})
MERGE (f)-[:accountable_community]->(c);
