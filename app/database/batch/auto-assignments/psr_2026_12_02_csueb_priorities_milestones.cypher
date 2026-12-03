// CSU East Bay 2025-2026 President's Summary Report: priorities, plans and milestones.
// Approved 2026-12-02.
//
// Twins of app functions, with their side effects reproduced:
//   add_plan                  -> unique_id, in_academic_year, furthers_yse, completed_date only when Completed (none here)
//   add_prioritized_indicator / remove_prioritized_indicator -> the edge only
//   get_or_create_priority_area_summary -> unique_id, has_priority_area_summary, summarizes
//   save_presidents_summary_text        -> milestones_narrative on the area summary
// Instructional Materials priorities and text are left unchanged.

// 1. Accessibility statement (1.19-web): the Accessibility Services link is now on the page.
MATCH (p:Plan {unique_id: '56d53fd0156f441b8a655ef28ada2d00'})<-[:achieved_through]-(a:Accomplishment {unique_id: '3f26d142c28a4e8da2d93ae7c0a2da4e'})
SET p.completion_notes = 'The accessibility statement at https://www.csueastbay.edu/ati/accessibility-statement.html is published and links Accessibility Services.',
    a.description = 'The accessibility statement at https://www.csueastbay.edu/ati/accessibility-statement.html is published and links Accessibility Services. (56d53fd0156f441b8a655ef28ada2d00)';

// 2. Web priorities: 1.2-web, 1.6-web, 5.5-web.
MATCH (w:WorkingGroupPlan {plan_identifier: '2025-2026-csueb-web'})-[r:prioritizes_success_indicator]->(si:SuccessIndicator)
WHERE si.composite_key IN ['1.4-web', '1.11-web', '1.14-web']
DELETE r;

MATCH (w:WorkingGroupPlan {plan_identifier: '2025-2026-csueb-web'})
MATCH (si:SuccessIndicator) WHERE si.composite_key IN ['1.2-web', '1.6-web', '5.5-web']
MERGE (w)-[:prioritizes_success_indicator]->(si);

// 3. Procurement priorities: 4.6-pro, 1.11-pro, 1.7-pro.
MATCH (w:WorkingGroupPlan {plan_identifier: '2025-2026-csueb-pro'})-[r:prioritizes_success_indicator]->(:SuccessIndicator {composite_key: '5.9-pro'})
DELETE r;

MATCH (w:WorkingGroupPlan {plan_identifier: '2025-2026-csueb-pro'})
MATCH (si:SuccessIndicator {composite_key: '1.7-pro'})
MERGE (w)-[:prioritizes_success_indicator]->(si);

// 4. Plans for the priorities.
UNWIND [
  {yse: '2025-2026-1.2-web-csueb',
   name: 'CSUEB: Inventory the web applications and third-party tools CSU East Bay sites serve',
   description: 'CSU East Bay holds one list of the web applications and third-party tools its websites serve. The list starts with public tools that need no sign-on and then adds tools behind single sign-on. Each tool on the list gets an accessibility review in P2P. Tools that fail review get a sunset, a pause or request-only access announced before the next term starts. Daniel Fontaine owns the first step. Done when the list exists and every tool on it has a P2P review on record.'},
  {yse: '2025-2026-1.6-web-csueb',
   name: 'CSUEB: Write the manual accessibility evaluation procedure for CSU East Bay websites',
   description: 'Write the procedure for manual accessibility evaluation of CSU East Bay websites and applications. It names the pages and templates evaluated, how often they are evaluated, the methods and tools used, who conducts the evaluation, and where findings go for remediation. Level Access supplies the campus manual consultations, and nobody has been named to decide its renewal, so the procedure depends on that decision. Done when the procedure is written, stored where site owners can reach it, and has been run once.'},
  {yse: '2025-2026-5.5-web-csueb',
   name: 'CSUEB: Build an accessibility course content editors complete before they get editing access',
   description: 'CSU East Bay content editors complete an accessibility course before they get Cascade editing access, as Sonoma State editors do. The course is kept current with the campus CMS. Zach Oshri offered the instructional materials course he built as a starting point. No owner is named yet. Done when the course is published and completing it is a step in granting editing access.'},
  {yse: '2025-2026-1.7-pro-csueb',
   name: 'SFBRN: Review the CSU East Bay P-card policy for centralized purchasing',
   description: 'P-card purchasing is centralized in SFBRN, but CSU East Bay still evidences its P-card indicators with the CSUEB P-card Policy. Review the policy so it covers centralized purchasing, states when a P-card purchase of ICT needs an accessibility review, and says how cardholders are trained on that step. No reviewer or date is named yet. Done when the revised policy is published and cardholder training covers the accessibility review.'}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.yse})
MATCH (ay:AcademicYear {name: '2025-2026'})
MERGE (p:Plan {description: row.description})
ON CREATE SET p.unique_id = replace(randomUUID(), '-', ''),
              p.name = row.name,
              p.plan_status = 'Not Started',
              p.is_campus_plan = true,
              p.is_key_plan = false,
              p.abandoned = false
MERGE (p)-[:in_academic_year]->(ay)
MERGE (p)-[:furthers_yse]->(y);

// 5. The VPAT Review Procedure plan also furthers 1.11-pro.
MATCH (p:Plan {unique_id: 'bc58694847514ea2a18a751e201b3938'})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-1.11-pro-csueb'})
MERGE (p)-[:furthers_yse]->(y);

// 6. Milestones text for Web and Procurement.
UNWIND [
  {wg: 'web',
   text: '1. We published a public accessibility statement at csueastbay.edu/ati/accessibility-statement.html. It sets WCAG 2.1 Level AA as the target and links the barrier report form, Accessibility Services and the complaint routes. 1.19-web rose from Not Started to Defined.\n2. SFBRN added three digital accessibility ticket types and a Digital Accessibility routing category to the service catalog, and tested the routing.\n3. Zach Oshri remediated every public PDF and Excel file on the CSU East Bay Cascade sites. The SFBRN web team will put the remediated files in place of the originals once the swap procedure is written.\n4. SFBRN runs scheduled Pope Tech scans of the CSU East Bay public sites. 1.4-web rose from Initiated to Defined.'},
  {wg: 'pro',
   text: '1. CSU East Bay ICT purchases now go through CSUBuy under the SFBRN IT Accessibility Review Procedure. In 2025-26 the campus completed 144 IT Request purchases out of 197 submitted. Margaret Price and Jonathan Hale approved 249 requisitions. CSUBuy does not record which of those approvals were accessibility reviews.\n2. SFBRN drafted an Impact Matrix that sets the level of Section 508 review for each purchase and renewal. The CSU East Bay reviewers worked through it with the procurement working group on October 28.\n3. 1.8-pro, 1.9-pro and 5.9-pro rose from Not Started to Defined. The SFBRN review procedure and the Online Campus review of Canvas integrations now cover conformance claims, adoptions shared across campuses, and work with vendors.'}
] AS row
MATCH (r:PresidentsSummaryReport {report_identifier: '2025-2026-csueb-psr'})
MATCH (w:WorkingGroupPlan {plan_identifier: '2025-2026-csueb-' + row.wg})
MERGE (a:PriorityAreaSummary {summary_identifier: '2025-2026-csueb-psr-' + row.wg})
ON CREATE SET a.unique_id = replace(randomUUID(), '-', '')
SET a.milestones_narrative = row.text
MERGE (r)-[:has_priority_area_summary]->(a)
MERGE (a)-[:summarizes]->(w);
