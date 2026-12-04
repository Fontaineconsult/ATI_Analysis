// =====================================================================================
// Ingest: "End of Year Web Working Group Check In", 2026-11-24
// Source: MeetingMinutes 745b507e465644f3a05035aee6457f3c (minutes_under_plan 2025-2026-sfsu-web)
// Prep: InterviewGuide 39081c71d69f4c01b43dfffd54fc403a
//       ("Interview: SFBRN web developers · Web Working Group discovery"), closed by resulted_in.
// Attendees: Daniel Fontaine, Ian Carlson (SFBRN enterprise CMS lead, SSU), Zach Oshri (CSUEB).
// Reporting year 2025-2026. Every node attaches to 2025-2026 YSEs only (user decision:
// no carry-forward to 2026-2027 in this batch).
//
// Identity mappings
//   "Sean"          -> Shawn Hicks (inactive, Director of Web and Mobile Applications)
//   "Montasha"      -> Mantasha Lakdawala (prose only)
//   "Jamie Russell" -> Jaime Russell (SSU, Senior Director of ERP Applications); prose only, as heard
//   "Nat"           -> Supakit Kiatrungrit, named by the user. NEW Person, SF State, contact.
//                      Title from the minutes ("lead for the mobile/custom-app team", Cloud Apps):
//                      as heard, verify. Load-bearing: answerable_by on the mobile app Query.
//   Krish, Lynn Li, Ryan: not in the graph, prose only. "Chris" (Sonoma) probably Christine
//   Hayes; not used on any edge. Gene, Nish, Leon, Rafael appear only in personnel remarks,
//   which are not ingested.
//
// Already in the graph, nothing written: the CSUEB LTI audit (Process "Canvas LTI vendors and
// P2P review status"; only the cost fields are new, Note 13), the CSUEB no-add-without-P2P rule
// (LTI Accessibility Review and Approval Gate), the UDL by Design course (curated 2026-11-24 as
// not in use; the user's statement is newer than the minutes), the library TAAP ticket rule and
// barrier route (11/12 ingest), SF State's BuyIT LTI gate with its retirement Concern and LTI
// inventory Recommendation (10/26 ingest).
//
// User decisions on the manifest
//   - Pre-release Pope Tech scan: create the Process with evidence links.
//   - Digital Accessibility Specialist hire Plan: not included.
//   - "Add accessibility module to Cascade web-editor training": stays Not Started; Note 5
//     is attached as a progress update (progress_documented_by).
//   - Plans keep is_campus_plan = false, as in the 11/12 ingest.
//
// Not ingested: the library TAAP backlog email (a single case), Zach's spring requisition
// timing, the Health Services product, AI editor tooling procurement, the Title II wording of
// the indicator text (Chancellor's Office text), the Level Access MCP tool (S5), personnel
// remarks (director search, management gaps, reporting lines), and logistics.
//
// Reported, not changed: Site Improve Training is live evidence for 5.5-web-ssu (Established)
// though SSU retired Siteimprove; the retired SSU Site Improve Reports still back 3.2-web-ssu;
// CSUEB has two near-duplicate instructional materials working group Plans.
//
// Prose follows app/database/ontology/writing-style.md.
// =====================================================================================

// ---------------------------------------------------------------- 1 person
MATCH (c:Campus {abbreviation: "sfsu"})
MERGE (p:Person {name: "Supakit Kiatrungrit"})
ON CREATE SET p.unique_id = replace(randomUUID(), "-", ""), p.active = true, p.can_approve_yse = false,
              p.non_committee_member_active = true, p.ati_involvement = "contact",
              p.title = "Mobile and Custom Applications Lead"
WITH p, c WHERE NOT (p)-[:works_at_campus]->()
MERGE (p)-[:works_at_campus]->(c);

// ---------------------------------------------------------------- 2 community membership
MATCH (ian:Person {unique_id: "04b51e65210b4ae2af8d350529f16844"})
MATCH (cop:CommunityOfPractice {unique_id: "7d2bf663dc10457781dcd27067d942cc"})
MERGE (ian)-[m:member_of_community]->(cop)
ON CREATE SET m.added_date = date("2026-11-24"), m.campuses = ["sfsu", "ssu", "csueb"],
              m.note = "Leads the SFBRN enterprise CMS team for all three campuses.";

// ---------------------------------------------------------------- 3 implementation
MERGE (i:Process {title: "Pre-Release Pope Tech Scan (SFBRN Web, Sonoma State)"})
ON CREATE SET i.unique_id = replace(randomUUID(), "-", ""), i.retired = false,
  i.description = "The SFBRN web team builds new features and changes for Sonoma State websites in a lower environment and scans each build with Pope Tech before release. A build ships once the scan is clean. Security and accessibility scans run again after launch.";

MATCH (i:Process {title: "Pre-Release Pope Tech Scan (SFBRN Web, Sonoma State)"})
MATCH (ian:Person {unique_id: "04b51e65210b4ae2af8d350529f16844"})
MERGE (i)-[:owned_by]->(ian)
MERGE (ian)-[w:worked_on {role_handle: "role:developer"}]->(i)
ON CREATE SET w.added_date = date("2026-11-24"), w.note = "Leads the web team that runs the pre-release scan (Web WG check-in 2026-11-24)";

MATCH (i:Process {title: "Pre-Release Pope Tech Scan (SFBRN Web, Sonoma State)"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-3.2-web-ssu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
  e.rationale = "Each change to a Sonoma State site is scanned with Pope Tech in a lower environment before release, as Ian Carlson described on 2026-11-24. No written procedure records the step.";

MATCH (i:Process {title: "Pre-Release Pope Tech Scan (SFBRN Web, Sonoma State)"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-2.1-web-ssu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
  e.rationale = "New Sonoma State features are scanned with Pope Tech in a lower environment and ship once the scan is clean, as Ian Carlson described on 2026-11-24. No written procedure records the step.";

// ---------------------------------------------------------------- 4 plans
MATCH (wgp:WorkingGroupPlan {plan_identifier: "2025-2026-csueb-web"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.11-web-csueb"})
MATCH (ay:AcademicYear {name: "2025-2026"})
MERGE (p:Plan {description: "Zach Oshri has remediated every public PDF and Excel file on the CSU East Bay Cascade sites. The SFBRN web team swaps the remediated files in for the originals through a Cascade batch upload, run as a sprint item that Zach Oshri requests through Ian Carlson or Lynn Li, the product owner. The web team wants a written swap procedure before the upload. This is complete when the remediated files are live in place of the originals."})
ON CREATE SET p.unique_id = replace(randomUUID(), "-", ""), p.is_key_plan = false, p.is_campus_plan = false, p.abandoned = false
SET p.name = "CSUEB: Replace the public PDFs on CSU East Bay sites with the remediated versions", p.plan_status = "In Progress"
MERGE (wgp)-[:includes_plan]->(p)
MERGE (p)-[:furthers_yse]->(y)
MERGE (p)-[:in_academic_year]->(ay);

MATCH (wgp:WorkingGroupPlan {plan_identifier: "2025-2026-sfsu-web"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-7.6-web-sfsu"})
MATCH (ay:AcademicYear {name: "2025-2026"})
MERGE (p:Plan {description: "Daniel Fontaine recruits five to ten people from San Francisco State, Sonoma State and CSU East Bay for the Web Working Group. The members include each campus's web content team and a director- or dean-level member, because plans stall without leadership support. This is complete when the members are named and the group's first meetings are on the calendar."})
ON CREATE SET p.unique_id = replace(randomUUID(), "-", ""), p.is_key_plan = false, p.is_campus_plan = false, p.abandoned = false
SET p.name = "SFBRN: Convene the Web Working Group with members from all three campuses", p.plan_status = "In Progress"
MERGE (wgp)-[:includes_plan]->(p)
MERGE (p)-[:furthers_yse]->(y)
MERGE (p)-[:in_academic_year]->(ay);

// ---------------------------------------------------------------- 5 queries
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
UNWIND [
  {wgp: "2025-2026-csueb-web", yse: "2025-2026-1.11-web-csueb", cat: "artifact_request", owes: ["00ce88c5d3a44fb5a59987f2e9022286"],
   q: "Will Zach Oshri send the file list and remediation records for the CSU East Bay public PDF project?",
   d: "Zach Oshri remediated every public PDF and Excel file on the CSU East Bay Cascade sites and agreed to email the supporting material. The file list and the remediation records would let the project stand as evidence."},
  {wgp: "2025-2026-ssu-web", yse: "2025-2026-5.5-web-ssu", cat: "artifact_request", owes: ["04b51e65210b4ae2af8d350529f16844"],
   q: "Will Ian Carlson share the Sonoma Canvas course that content editors complete before they get editing access?",
   d: "Ian Carlson described a Canvas course that Sonoma State editors complete before they get editing access. Enrolling needs a Sonoma login, which Daniel Fontaine does not have. An invitation or a copy of the course would let the course be recorded as evidence."},
  {wgp: "2025-2026-sfsu-web", yse: "2025-2026-5.5-web-sfsu", cat: "technical_clarification", owes: ["0279792e7b914bcd93b0f968b222ffc0"],
   q: "Does the new SF State site require the Marcomm editor training before it grants editing access, including for editors migrated from the old site?",
   d: "The graph records that Strategic Marketing and Communications requires the editor training before an editor gets access. Ian Carlson believes the launch of the new site moved existing editors across without a new training requirement. The answer decides whether the training gates access on the new site."},
  {wgp: "2025-2026-sfsu-web", yse: "2025-2026-7.6-web-sfsu", cat: "information_gap", owes: ["04b51e65210b4ae2af8d350529f16844", "00ce88c5d3a44fb5a59987f2e9022286"],
   q: "Which people at each campus should join the Web Working Group?",
   d: "Daniel Fontaine asked Ian Carlson and Zach Oshri to suggest members for a Web Working Group of five to ten people across the three campuses, including each campus's content team and a director- or dean-level member. Ian Carlson suggested Supakit Kiatrungrit, who leads the mobile and custom application team."}
] AS row
MATCH (wgp:WorkingGroupPlan {plan_identifier: row.wgp})
MATCH (y:YearSuccessEvidence {year_identifier: row.yse})
MERGE (q:Query {question: row.q})
ON CREATE SET q.unique_id = replace(randomUUID(), "-", ""), q.category = row.cat, q.status = "open",
  q.date_raised = date("2026-11-24"), q.detail = row.d
MERGE (q)-[:raised_under_plan]->(wgp)
MERGE (q)-[:addresses_evidence]->(y)
MERGE (q)-[:query_raised_by]->(daniel)
WITH q, row
UNWIND row.owes AS oid
MATCH (owner:Person {unique_id: oid})
MERGE (q)-[:answerable_by]->(owner);

// existing open Query: mobile app testing now has someone who owes the answer
MATCH (q:Query {unique_id: "956ea5c3b6b445959878c2c4b1e015f7"})
MATCH (p:Person {name: "Supakit Kiatrungrit"})
MERGE (q)-[:answerable_by]->(p);

// ---------------------------------------------------------------- 6 recommendations
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
UNWIND [
  {yse: "2025-2026-1.4-web-sfsu",
   r: "Inventory the web applications and third-party tools San Francisco State websites serve, and review each in P2P.",
   d: "San Francisco State holds one list of the web applications and third-party tools its websites serve. The list starts with public tools that need no sign-on and then adds tools behind single sign-on. Each tool on the list has an accessibility review on record in P2P. Tools that fail review are known early enough to announce a sunset, a pause or request-only access before the next term starts. Daniel Fontaine owes the first move."},
  {yse: "2025-2026-1.4-web-ssu",
   r: "Inventory the web applications and third-party tools Sonoma State websites serve, and review each in P2P.",
   d: "Sonoma State holds one list of the web applications and third-party tools its websites serve. The list starts with public tools that need no sign-on and then adds tools behind single sign-on. Each tool on the list has an accessibility review on record in P2P. Tools that fail review are known early enough to announce a sunset, a pause or request-only access before the next term starts. Daniel Fontaine owes the first move."},
  {yse: "2025-2026-1.4-web-csueb",
   r: "Inventory the web applications and third-party tools CSU East Bay websites serve, and review each in P2P.",
   d: "CSU East Bay holds one list of the web applications and third-party tools its websites serve. The list starts with public tools that need no sign-on and then adds tools behind single sign-on. Each tool on the list has an accessibility review on record in P2P. Tools that fail review are known early enough to announce a sunset, a pause or request-only access before the next term starts. Daniel Fontaine owes the first move."},
  {yse: "2025-2026-5.5-web-csueb",
   r: "Build an accessibility course that CSU East Bay content editors complete before they get editing access.",
   d: "CSU East Bay content editors complete an accessibility course before they get editing access, as Sonoma State's editors do. The course exists whether or not it blocks publishing, and it is kept current with the campus CMS. No owner was named. Zach Oshri offered an instructional materials course Zach built as a starting point."},
  {yse: "2025-2026-5.5-web-ssu",
   r: "Require Sonoma State content editors to retake the accessibility course on a fixed cycle.",
   d: "Sonoma State content editors retake the accessibility course on a fixed cycle, as employees retake Title IX training each year. Ian Carlson raised the idea as a near-term measure until CMS tooling prevents more editor errors. No owner was named."},
  {yse: "2025-2026-2.2-web-ssu",
   r: "Strip formatting from pasted content in the Sonoma State Drupal editor.",
   d: "The Sonoma State Drupal editor removes formatting from pasted content, so editors format text with the editor's own tools. Some SF State systems already work this way. The change sits with the SFBRN web team."},
  {yse: "2025-2026-3.5-web-sfsu",
   r: "Run one accessibility outreach campaign across the three campus websites.",
   d: "San Francisco State, Sonoma State and CSU East Bay run one outreach campaign to website content owners as a shared project. The campaign's training content sits in the ATI section of the SFBRN website instead of on three campus sites. Daniel Fontaine owes the first move."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.yse})
MERGE (y)-[:has_recommendation]->(r:Recommendation {recommendation: row.r})
ON CREATE SET r.unique_id = replace(randomUUID(), "-", ""), r.status = "open", r.date_created = date("2026-11-24"), r.detail = row.d
MERGE (r)-[:created_by]->(daniel);

// ---------------------------------------------------------------- 7 concerns
UNWIND [
  {yse: "2025-2026-1.4-web-ssu", by: "04b51e65210b4ae2af8d350529f16844",
   c: "Scans may miss sites under the campus domain that the web team does not run.",
   d: "Every site under the campus domain is in scope for security and accessibility scanning, including sites the web team does not run, such as the Green Music Center's WordPress site. Tracking of that scope broke down during the SFBRN launch, the change from Tenable to Qualys and the move to Pope Tech. No one has been named to rebuild the scope list."},
  {yse: "2025-2026-3.5-web-ssu", by: "04b51e65210b4ae2af8d350529f16844",
   c: "No process makes content editors act on Pope Tech findings.",
   d: "Pope Tech reports content issues to the content owners. No process checks that editors use Pope Tech or fix the issues it reports. An issue is fixed only if Ian Carlson happens to see the issue. Editors at the Drupal drop-in sessions say they have not been trained on Pope Tech and should not have to use the tool yet."},
  {yse: "2025-2026-2.9-web-sfsu", by: "a1d223af-c7aa-466b-bf54-47f0a199696d",
   c: "No one holds the authority for new web and mobile development at SF State.",
   d: "The 2.9-web evidence rests on the authority of the Director of Web and Mobile Applications. Shawn Hicks held that position and has left. According to Ian Carlson, the search for a new director has no qualified candidate yet. No one else has been assigned the authority."},
  {yse: "2025-2026-1.6-web-csueb", by: "00ce88c5d3a44fb5a59987f2e9022286",
   c: "CSU East Bay's Level Access contract has no renewal decision after the SFBRN reorganization.",
   d: "Level Access supplies CSU East Bay's manual accessibility consultations and its developer training courses. Level Access asked about renewal, and Zach Oshri had no answer to give. No one has been named to decide the renewal."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.yse})
MATCH (who:Person {unique_id: row.by})
MERGE (y)-[:has_concern]->(c:Concern {concern: row.c})
ON CREATE SET c.unique_id = replace(randomUUID(), "-", ""), c.status = "open", c.date_raised = date("2026-11-24"), c.detail = row.d
MERGE (c)-[:raised_by]->(who);

// ---------------------------------------------------------------- 8 notes (YSEs + minutes, optional implementation or plan)
MATCH (mm:MeetingMinutes {unique_id: "745b507e465644f3a05035aee6457f3c"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
UNWIND [
  {name: "ssu-pope-tech-replaced-siteimprove-nov-2026-yse:2025-2026-1.4-web-ssu-3c9e1a47",
   yses: ["2025-2026-1.4-web-ssu", "2025-2026-3.2-web-ssu"], impl: "69ecb8c385bd49a5a2cac6a4fea5573e", plan: null, rep: true,
   content: "Sonoma State replaced Siteimprove with Pope Tech for web scanning in 2025-2026. Jaime Russell's office set up Pope Tech, with a student assistant configuring the site groups and scans. Ian Carlson's team cleared some contrast findings on hero images, where users cannot see the background, by adjusting the colors until the checker passed. Pope Tech's onboarding had advised against that approach because it complicates theme management."},
  {name: "sfbrn-web-fix-responsibility-nov-2026-yse:2025-2026-3.1-web-ssu-7b2d4f90",
   yses: ["2025-2026-3.1-web-ssu", "2025-2026-3.1-web-sfsu", "2025-2026-3.1-web-csueb"], impl: "4cf87109182242358b116283dd2fb1b7", plan: null, rep: true,
   content: "The SFBRN web team fixes accessibility issues in deployed code on the websites of all three campuses. Issues in content an editor enters belong to the content owner. Pope Tech reports those issues to content owners directly, and the web team helps when asked. Accessibility issues outside content reach the web team as SFBRN tickets tagged accessible, and Ian Carlson can pull their history back to the start of SFBRN."},
  {name: "sfsu-new-site-post-launch-scanning-nov-2026-yse:2025-2026-2.1-web-sfsu-e41a8c63",
   yses: ["2025-2026-2.1-web-sfsu"], impl: "377dacb9fef54ee79f4d3f23892705c1", plan: null, rep: true,
   content: "Pope Tech scanning of the new SF State website happens mostly after launch. A third-party vendor built much of the site, and the handover to the SFBRN web team put going live ahead of other scope. The site is not yet in the pre-release scanning step that Sonoma State sites go through. Across SFBRN, security and accessibility scans run before production and again after launch."},
  {name: "csueb-pope-tech-editor-noise-nov-2026-yse:2025-2026-1.7-web-csueb-5f8b2c1d",
   yses: ["2025-2026-1.7-web-csueb"], impl: "56c7610ae5c14becb4bcac7969ea1f3d", plan: null, rep: true,
   content: "In 2025-2026 Zach Oshri cut what content editors see in CSU East Bay's Pope Tech instance. Exception rules hide template-level issues editors cannot change, such as the contrast of campus brand colors. Editors see the issues they can fix, such as heading levels, missing alt text and uncaptioned video. The CSU East Bay instance also scans PDFs."},
  {name: "csueb-cms-consolidation-undecided-nov-2026-yse:2025-2026-5.5-web-csueb-a93e6d72",
   yses: ["2025-2026-5.5-web-csueb"], impl: null, plan: "881e47de9f7c41c889cbb633c5cb8584", rep: true,
   content: "Moving CSU East Bay's websites from Cascade to Drupal is not decided. The move was part of Shawn Hicks's plan to put the three campuses on one web platform in place of three codebases. Cascade's next renewal, around July or August 2027, is the loose point for a decision, and exploratory work is expected in early 2027. Zach Oshri has stopped planning Cascade-specific editor training while the platform is undecided, so the accessibility module for Cascade web-editor training has not started."},
  {name: "csueb-front-door-outreach-nov-2026-yse:2025-2026-3.5-web-csueb-2c7f9b84",
   yses: ["2025-2026-3.5-web-csueb"], impl: null, plan: null, rep: true,
   content: "In 2025-2026 Zach Oshri found faculty using Cascade pages as a front door to content hosted outside Cascade that was not accessible. Zach Oshri asked those faculty to fix their pages, and most did. The outreach stopped in late 2026 because the SFBRN reorganization left the role of Zach Oshri in the outreach unclear. Outreach to content owners at the start of the year also stopped."},
  {name: "level-access-developer-courses-nov-2026-yse:2025-2026-5.4-web-csueb-8d1e3a59",
   yses: ["2025-2026-5.4-web-csueb", "2025-2026-5.4-web-ssu"], impl: null, plan: null, rep: true,
   content: "Before SFBRN, CSU East Bay held regular Level Access training sessions, including full accessibility courses for web developers. One course ran in the previous term, and its material was passed to the SFBRN web team. Ian Carlson called that material the best accessibility training Ian Carlson has seen, and does not know whether the SFBRN developers worked through the course material."},
  {name: "ssu-web-communication-nov-2026-yse:2025-2026-6.2-web-ssu-4e6a0b17",
   yses: ["2025-2026-6.2-web-ssu"], impl: null, plan: null, rep: true,
   content: "Sonoma State has no campaign telling the campus that web content must be accessible. Accessibility comes up at the web team's Drupal drop-in sessions and in a weekly mailing list on platform releases. Ad hoc messages go out when someone spots a problem, such as a flyer posted as an image instead of text. The move from Siteimprove to Pope Tech in 2025-2026 had its own announcements."},
  {name: "csueb-web-communication-nov-2026-yse:2025-2026-6.2-web-csueb-b7c2d940",
   yses: ["2025-2026-6.2-web-csueb"], impl: null, plan: null, rep: true,
   content: "CSU East Bay sent messages on how to use Pope Tech and what to do with its findings. Most Title II messages go out inside the instructional materials communications, which also cover web content on Cascade. Accessibility training runs all year as drop-in sessions. Faculty questions reach the right person, often Zach Oshri, by email."},
  {name: "web-app-inventory-gap-nov-2026-yse:2025-2026-1.4-web-ssu-6a0f3e28",
   yses: ["2025-2026-1.4-web-ssu", "2025-2026-1.4-web-sfsu", "2025-2026-1.4-web-csueb"], impl: null, plan: null, rep: true,
   content: "No registry lists the web applications that the websites of the three campuses serve. Custom and cloud applications sit with the Cloud Apps team, led by Supakit Kiatrungrit. Vendor web tools often sit with business applications, and ERP integrations carry web endpoints of their own. Ian Carlson knows many of these tools informally because web requests pass through the web team. One example is a NASA grant site built in React that runs on the university domain under its own team. Nobody has cataloged these tools, because the work looked too scattered to finish."},
  {name: "ian-carlson-cms-role-nov-2026-yse:2025-2026-2.9-web-ssu-d5b8e1c2",
   yses: ["2025-2026-2.9-web-ssu"], impl: null, plan: null, rep: true,
   content: "Ian Carlson leads the SFBRN enterprise CMS team for San Francisco State, Sonoma State and CSU East Bay, and fills the same role at Sonoma State. The team gives technical support when ATI staff or content owners ask. ATI reporting and outreach to content owners are not the team's job. Decisions within the enterprise CMS team's scope go to Ian Carlson."},
  {name: "csueb-im-working-group-model-nov-2026-yse:2025-2026-9.3-ins-csueb-1f9c7a36",
   yses: ["2025-2026-9.3-ins-csueb"], impl: null, plan: null, rep: false,
   content: "Zach Oshri has not held a first meeting of the CSU East Bay instructional materials working group. Zach Oshri is concerned that a group made only of accessibility champions would have nothing to learn from each other. Daniel Fontaine pointed to Sonoma State's group as the model among the three campuses, since the group exists to record the work and to bring the relevant areas into one room on a schedule. The recommended group is five to ten people from the library, the bookstore, Online Campus, the LMS administrator and leadership. It meets quarterly on a calendar set in advance, and its agenda for the year is the indicators below Established."},
  {name: "lti-audit-cost-fields-nov-2026-yse:2025-2026-6.9-ins-csueb-9e3b6d05",
   yses: ["2025-2026-6.9-ins-csueb"], impl: "8fa315a3edae4d989f4cdc56e1e7f209", plan: null, rep: true,
   content: "The audit also records, for each tool, whether the vendor supplied an ACR or VPAT and who pays for the tool: the institution, a department or students. Chairs and deans asked for the cost view at the start of the term, after a free tool began charging one summer without notice. Zach Oshri built the list from the Canvas API, using a usage report that separates tools in use from tools registered and idle. Zach Oshri asked every vendor for a HECVAT, VPAT or ACR and put each tool through P2P, requesting supplier setup where no supplier record existed. The audit took about a month."},
  {name: "ssu-editor-access-course-nov-2026-yse:2025-2026-5.5-web-ssu-c2a4f81e",
   yses: ["2025-2026-5.5-web-ssu"], impl: null, plan: null, rep: true,
   content: "Sonoma State content editors complete a Canvas course on accessibility basics before they get editing access. The course predates Ian Carlson and has been updated since. Ian Carlson understands the course was set up to meet an ATI year-end requirement that everyone take ATI training. Enrolling needs a Sonoma login."}
] AS row
MERGE (n:Note {name: row.name})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""), n.content = row.content,
  n.date_created = date("2026-11-24"), n.include_in_report = row.rep, n.depreciated = false
MERGE (mm)-[:has_note]->(n)
MERGE (n)-[:created_by]->(daniel)
WITH n, row
CALL (n, row) {
  UNWIND row.yses AS yid
  MATCH (y:YearSuccessEvidence {year_identifier: yid})
  MERGE (y)-[:has_note]->(n)
}
CALL (n, row) {
  WITH n, row WHERE row.impl IS NOT NULL
  MATCH (i {unique_id: row.impl})
  MERGE (i)-[d:is_documented_by]->(n)
  ON CREATE SET d.added_date = date("2026-11-24"), d.modified_date = date("2026-11-24"),
                d.included_in_years = [], d.excluded_from_years = ["2025-2026"]
}
CALL (n, row) {
  WITH n, row WHERE row.plan IS NOT NULL
  MATCH (p:Plan {unique_id: row.plan})
  MERGE (p)-[:progress_documented_by]->(n)
};

// ---------------------------------------------------------------- 9 stamp + guide closure
MATCH (mm:MeetingMinutes {unique_id: "745b507e465644f3a05035aee6457f3c"})
MATCH (g:InterviewGuide {unique_id: "39081c71d69f4c01b43dfffd54fc403a"})
MERGE (g)-[:resulted_in]->(mm)
SET mm.ontology_ingested = true, mm.ontology_ingest_date = date("2026-11-24"),
  mm.ontology_ingest_note = "1 person created (Supakit Kiatrungrit, SF State contact, answerable on the mobile app testing Query), 1 community membership (Ian Carlson, Web & Mobile Development, all three campuses), 1 implementation (Pre-Release Pope Tech Scan, SSU, evidence for 3.2 and 2.1-web-ssu), 2 plans (CSUEB public PDF swap, SFBRN Web Working Group), 4 queries (CSUEB PDF records, SSU editor course, SF State editor training gate, Web WG members), 1 existing query given an owner (mobile app testing), 7 recommendations (web app inventory at each campus, CSUEB editor course, SSU retake cycle, SSU paste stripping, three-campus outreach), 4 concerns (SSU scan scope, SSU Pope Tech follow-through, SF State 2.9 authority, CSUEB Level Access renewal), 14 notes (5 documenting an implementation, 1 a progress update on the Cascade training plan). No open query settled. LTI audit, UDL course, library TAAP rule and SF State LTI gate already recorded. Library TAAP backlog, requisition timing, AI tooling procurement and personnel remarks not ingested.";
