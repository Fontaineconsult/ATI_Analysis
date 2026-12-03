// CSU East Bay 2025-2026 President's Summary Report: Web and Procurement priorities text.
// Twin of save_presidents_summary_text (areas.<wg>.priorities -> priorities_narrative).
// The area summaries were created by psr_2026_12_02_csueb_priorities_milestones.cypher.
UNWIND [
  {wg: 'web',
   text: '1. 1.2-web: We will build one list of the web applications and third-party tools the CSU East Bay sites serve, starting with public tools that need no sign-on. Each tool gets an accessibility review in P2P. Tools that fail review get a sunset, a pause or request-only access announced before the next term.\n2. 1.6-web: We will write the procedure for manual evaluation of campus sites. It names the pages and templates evaluated, how often they are evaluated, the methods and tools used, and who does the work. It depends on a decision about the Level Access contract, which supplies the campus manual consultations.\n3. 5.5-web: We will build an accessibility course that content editors complete before they get Cascade editing access. Zach Oshri\'s instructional materials course is the starting point.'},
  {wg: 'pro',
   text: '1. 4.6-pro: We will finish the TAAP authoring workflow. Accessibility Services joins the signing step and can be consulted earlier on request. CSU East Bay completed no TAAPs in the 2025-26 cycle.\n2. 1.11-pro: We will publish the official VPAT Review Procedure. It names who reviews and who approves, and it adds a path for urgent requests.\n3. 1.7-pro: We will review the CSUEB P-card policy now that P-card purchasing is centralized in SFBRN. The revised policy will state when a P-card purchase of ICT needs an accessibility review and how cardholders are trained on that step.'}
] AS row
MATCH (:PresidentsSummaryReport {report_identifier: '2025-2026-csueb-psr'})-[:has_priority_area_summary]->(a:PriorityAreaSummary {summary_identifier: '2025-2026-csueb-psr-' + row.wg})
SET a.priorities_narrative = row.text;
