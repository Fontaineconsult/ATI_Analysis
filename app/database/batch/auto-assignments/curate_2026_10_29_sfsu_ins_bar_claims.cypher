// curate_2026_10_29_sfsu_ins_bar_claims.cypher
//
// Date: 2026-10-29
// Why: campus_bar_coverage showed that 15 SF State instruction indicators (2025-2026) have a
// companion bar decomposed into requirements, and that no evidence link at SF State claims a
// single requirement. The coverage view therefore reported every requirement bare whatever the
// evidence held. This is the claim pass from maturity-status-reviewer Step 2c: each requirement
// on 1.2, 1.6, 4.1, 4.5, 4.11, 5.11, 5.14, 5.15, 6.2, 6.4, 6.5, 6.7, 6.8, 6.9 and 7.11-ins was
// read against the live links and given one verdict (Met, Met by a non-implementation record,
// Partial, Bare). Only Met verdicts become claims. Entries with no live links (1.6, 4.11, 5.15)
// got a rectify search first.
//
// Result: 7 requirement claims across 6 links (5 existing, 1 new), 16 new evidence links,
// 10 finding notes, 0 status changes in this file. Ratings on existing links are left for a
// later pass. 6.9-ins reads at Defined against the bar (currently Initiated); that change is
// left to the user and the admin-review workflow.
//
// Sections:
//   1. Requirement claims on existing links (satisfies, full replace, guarded so every handle
//      belongs to the indicator the entry tracks, as set_evidence_satisfies checks)
//   2. Rationale and control on claimed links that had none
//   3. New evidence links from the rectify search
//   4. Ten findings filed as Notes (include_in_report = false), one per entry
//
// Not done here, on purpose:
//   - Partial verdicts claim nothing. The coverage view has no partial state and would report
//     the requirement closed.
//   - Position and Budget answered by role holdings (6.8 Position, via Cristian Alvarado's
//     position description) are not claims; the review names them instead.
//   - No link removed or re-rated. The passes flagged several (Accessible Media Quick
//     Converter at strength 2 on 4.5, retired items still linked on 4.1, 5.11, 5.15, 6.2, 6.9).
//   - 1.6-ins: Timely Textbook Adoption was proposed as historical context only (reports from
//     2019-2020, practice lapsed). It answers no requirement in 2025-2026, so it is not linked.
//   - No status_is change.
//
// Idempotent: claims SET a full list; new links MERGE with ratings in ON CREATE SET.

// ---------------------------------------------------------------------------
// 1. Requirement claims on existing links
// ---------------------------------------------------------------------------

// 4.1-ins: LMS Promotional Materials -> guidance on using the LMS; training and support.
// Rests on the description and page titles; neither page's text has been captured.
MATCH (i:Guidance {unique_id: "c0ec9001f2d3448b927079c83d498c87"})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.1-ins-sfsu"})-[:tracks]->(si)
WITH r, si, ["evidence:4.1-ins:established:1", "evidence:4.1-ins:established:3"] AS hs
WHERE all(h IN hs WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: h}) })
SET r.satisfies = hs;

// 4.5-ins: Canvas-Bot -> access granted early enough to support remediation.
MATCH (i:Service {unique_id: "785750abc48c4bb0b287dc790a43d01e"})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.5-ins-sfsu"})-[:tracks]->(si)
WITH r, si, ["evidence:4.5-ins:established:2"] AS hs
WHERE all(h IN hs WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: h}) })
SET r.satisfies = hs;

// 6.7-ins: ATI points series -> evaluation results generated, tracked, used for remediation.
MATCH (i:Tracking {unique_id: "ee1bfeab13534189abc416257d6964bb"})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.7-ins-sfsu"})-[:tracks]->(si)
WITH r, si, ["evidence:6.7-ins:established:4"] AS hs
WHERE all(h IN hs WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: h}) })
SET r.satisfies = hs;

// 6.8-ins: ATI points series -> remediation prioritized, tracked and visible across programs.
MATCH (i:Tracking {unique_id: "ee1bfeab13534189abc416257d6964bb"})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.8-ins-sfsu"})-[:tracks]->(si)
WITH r, si, ["evidence:6.8-ins:established:4"] AS hs
WHERE all(h IN hs WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: h}) })
SET r.satisfies = hs;

// 6.9-ins: SFBRN review procedure -> documented process for creating TAAPs from a template.
MATCH (i:Procedure {unique_id: "f8e96ec87cb24b4cad8667483f7a5564"})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.9-ins-sfsu"})-[:tracks]->(si)
WITH r, si, ["evidence:6.9-ins:established:3"] AS hs
WHERE all(h IN hs WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: h}) })
SET r.satisfies = hs;

// ---------------------------------------------------------------------------
// 2. Rationale and control on claimed links that had none
// ---------------------------------------------------------------------------

MATCH (:Guidance {unique_id: "c0ec9001f2d3448b927079c83d498c87"})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-4.1-ins-sfsu"})
WHERE r.rationale IS NULL
SET r.rationale = "CEETL's Support for Teaching with Canvas page and the Support and Training page on canvas.sfsu.edu give faculty general instructions for teaching in Canvas, the approved LMS. The pages are a standing support and training resource any instructor can open. They do not state accessibility expectations for course content.";

MATCH (:Service {unique_id: "785750abc48c4bb0b287dc790a43d01e"})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-4.5-ins-sfsu"})
WHERE r.rationale IS NULL
SET r.rationale = "DPRC's Canvas-Bot uses the Canvas API to download every file in a course where a student has a print accommodation. Student assistants run it every day and remediate files as instructors post them, so alt media staff reach new material without waiting for the instructor to send it. The tool serves direct accommodations only.";

MATCH (:Procedure {unique_id: "f8e96ec87cb24b4cad8667483f7a5564"})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-6.9-ins-sfsu"})
WHERE r.rationale IS NULL
SET r.rationale = "The IT Accessibility Review Procedure v1.0 sets when a product needs a TAAP, how reviewers build one from the SFBRN template with the department that supports the product, how the plan goes to the chair and dean for signature, and where the signed copy is filed for annual review. Publisher tools that faculty order through the bookstore do not pass through this review.";

// The same procedure is external on 7.11; SF State relies on SFBRN for this review.
MATCH (:Procedure {unique_id: "f8e96ec87cb24b4cad8667483f7a5564"})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-6.9-ins-sfsu"})
WHERE r.control IS NULL
SET r.control = "external";

// ---------------------------------------------------------------------------
// 3. New evidence links
// ---------------------------------------------------------------------------

UNWIND [
  // 4.1-ins
  {uid: "5f4e7f0c4c2e479e94f6ebd21c57dcc0", y: "2025-2026-4.1-ins-sfsu", s: 2, c: "internal",
   h: ["evidence:4.1-ins:established:3"],
   r: "Academic Technology's help articles show faculty how to scan a Canvas course with UDOIT, fix the issues with UFIXIT, and caption video in Canvas Studio. They are the support resources for posting accessible material to the LMS. They explain how to make content accessible but do not set an expectation that faculty must."},
  {uid: "35047370-8694-40a6-8e99-f145e46dbd6b", y: "2025-2026-4.1-ins-sfsu", s: 1, c: "internal", h: [],
   r: "DesignPLUS gives faculty Canvas page templates with accessibility checks built in, which the companion guide lists as templates or starter course shells with accessibility features enabled. It supports accessible posting in Canvas but does not promote LMS use itself, so the link is indirect."},

  // 4.11-ins (had no live links)
  {uid: "60736d81f2ba4b1aadc8b500e34241ac", y: "2025-2026-4.11-ins-sfsu", s: 2, c: "internal", h: [],
   r: "Academic Technology installs no LTI tool in Canvas without a completed BuyIT review, which checks the tool for accessibility. That covers web applications faculty add to their courses through Canvas. It does not reach faculty-maintained websites or tools faculty use outside Canvas."},
  {uid: "f8e96ec87cb24b4cad8667483f7a5564", y: "2025-2026-4.11-ins-sfsu", s: 1, c: "external", h: [],
   r: "SFBRN reviews the VPAT of any web application SF State purchases and requires a TAAP for high-risk products. A faculty-selected tool gets this review only when someone procures it, and publisher tools bundled with textbooks can skip it. The link records SF State's reliance on a procurement review it does not run."},

  // 5.14-ins
  {uid: "60736d81f2ba4b1aadc8b500e34241ac", y: "2025-2026-5.14-ins-sfsu", s: 2, c: "internal", h: [],
   r: "Academic Technology installs no Canvas LTI tool without a completed BuyIT review that includes accessibility. The gate reviews new instructional tools before students use them in Canvas. It does not reach tools faculty adopt outside Canvas, and BuyIT's retirement removes the gate."},
  {uid: "f8e96ec87cb24b4cad8667483f7a5564", y: "2025-2026-5.14-ins-sfsu", s: 1, c: "external", h: [],
   r: "SFBRN reviews the vendor's VPAT against WCAG 2.1 A/AA for ICT bought through CSUBuy and requires a signed TAAP before approving a high-risk product. The procedure reaches an emerging tool only when someone buys it, so free tools bypass the review."},

  // 5.15-ins (its only listed item is retired)
  {uid: "1cbaf024-4788-447c-a456-fa9853b96e35", y: "2025-2026-5.15-ins-sfsu", s: 2, c: "internal", h: [],
   r: "Academic Senate policy S08-249 requires faculty to order books in time for DPRC to convert textbooks, course readers and e-reserves to accessible formats. The policy also has DPRC meet chairs to decide which materials meet accessibility criteria. DPRC converts as an accommodation, so the policy plans access per student rather than for all students."},
  {uid: "e0facd591a984b079c52fa357173f7b0", y: "2025-2026-5.15-ins-sfsu", s: 2, c: "external", h: [],
   r: "SFBRN wrote a signed TAAP for Pearson Revel in the Lam Family College of Business, effective 2025-10-08. The TAAP records barriers for screen reader and keyboard users and names the instructor who provides alternative assignments. It is one publisher product, not a campus practice."},
  {uid: "f8e96ec87cb24b4cad8667483f7a5564", y: "2025-2026-5.15-ins-sfsu", s: 1, c: "external", h: [],
   r: "SFBRN reviews the vendor's VPAT for ICT bought through CSUBuy. Publisher content reaches this review only when someone buys it through procurement, and bookstore orders bypass it."},
  {uid: "60736d81f2ba4b1aadc8b500e34241ac", y: "2025-2026-5.15-ins-sfsu", s: 1, c: "internal", h: [],
   r: "Academic Technology installs no Canvas LTI tool, publisher tools included, without a BuyIT review. Andrew Roderick reports that BuyIT's retirement removes the control and that bookstore requests bypass procurement."},
  {uid: "88eb8ffba0224bf3a48e21d02dea2af9", y: "2025-2026-5.15-ins-sfsu", s: 1, c: "internal", h: [],
   r: "The Designing for an Online Course page tells faculty to review the accessibility of publisher materials with the Canvas Accessibility Checker. It is guidance only and verifies nothing."},

  // 6.2-ins
  {uid: "f8e96ec87cb24b4cad8667483f7a5564", y: "2025-2026-6.2-ins-sfsu", s: 1, c: "external", h: [],
   r: "SFBRN reviews the VPAT of ICT bought through CSUBuy against WCAG 2.1 A/AA and requires a TAAP for high-risk products. This covers the procuring verb for purchased tools only."},
  {uid: "1cbaf024-4788-447c-a456-fa9853b96e35", y: "2025-2026-6.2-ins-sfsu", s: 1, c: "internal", h: [],
   r: "S08-249 has DPRC meet department chairs to decide which course materials meet accessibility criteria and requires timely orders for conversion. The policy touches selection but verifies nothing at adoption."},
  {uid: "35047370-8694-40a6-8e99-f145e46dbd6b", y: "2025-2026-6.2-ins-sfsu", s: 1, c: "internal", h: [],
   r: "DesignPLUS builds accessibility into Canvas templates and flags problems as faculty enter content. The rollout is a multi-year pilot, so it addresses the authoring verb for adopting faculty only."},

  // 6.4-ins
  {uid: "fbbe88c1c4c74af6b6ae441ae351b513", y: "2025-2026-6.4-ins-sfsu", s: 2, c: "internal", h: [],
   r: "Academic Technology scans published Canvas courses with UDOIT and repairs them, emailing each instructor first with resources to do the work themselves. Kevin Connor runs the work, and Cristian Alvarado's position description assigns the program. The review happens after posting, so the process covers review and remediation but not the timing this indicator asks for."},
  {uid: "ee1bfeab13534189abc416257d6964bb", y: "2025-2026-6.4-ins-sfsu", s: 1, c: "internal", h: [],
   r: "Academic Technology records each published course's accessibility deficit weekly from UDOIT scores. The series measures remediation progress on posted courses and does not record review before posting."}
] AS l
MATCH (i {unique_id: l.uid})
WHERE any(lab IN labels(i) WHERE lab IN ["Process", "Service", "Project", "Guidance", "InternalPolicy", "Tracking", "Procedure", "TAAP"])
MATCH (y:YearSuccessEvidence {year_identifier: l.y})-[:tracks]->(si)
WHERE all(h IN l.h WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: h}) })
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = l.s, e.control = l.c, e.rationale = l.r, e.satisfies = l.h;

// ---------------------------------------------------------------------------
// 4. Findings as small notes, one per entry, not in the report
// ---------------------------------------------------------------------------

UNWIND [
  {y: "2025-2026-1.2-ins-sfsu",
   c: "Bar claim pass (2026-10-29, D. Fontaine): the report for this entry shows RS11-285 where S08-249, the timely textbook adoption policy, is expected. Check which policy is listed."},
  {y: "2025-2026-4.1-ins-sfsu",
   c: "Bar claim pass (2026-10-29, D. Fontaine): LMS Promotional Materials is claimed for guidance on using Canvas and for training and support. The claim rests on the description and page titles, because neither page's content has been saved. Capture both pages and confirm the claim. Retired items are still listed on this entry."},
  {y: "2025-2026-4.5-ins-sfsu",
   c: "Bar claim pass (2026-10-29, D. Fontaine): the Evidence Summary says the position descriptions of Ray Choudhury and Dalice Mariah Stogden cover this work. Neither position description is on record. Put them on file or revise the summary."},
  {y: "2025-2026-5.15-ins-sfsu",
   c: "Bar claim pass (2026-10-29, D. Fontaine): publisher tools that faculty order through the bookstore bypass both the SFBRN review and the Canvas LTI review. That gap belongs to procurement and should be raised on the procurement entries. The only item listed before this pass is retired."},
  {y: "2025-2026-6.2-ins-sfsu",
   c: "Bar claim pass (2026-10-29, D. Fontaine): retired items are still listed on this entry. Remove them once their replacements are listed."},
  {y: "2025-2026-6.5-ins-sfsu",
   c: "Bar claim pass (2026-10-29, D. Fontaine): the DesignPLUS Faculty Onboarding Series is listed only for 2026-2027. If sessions ran in 2025-2026, list it here as well."},
  {y: "2025-2026-6.7-ins-sfsu",
   c: "Bar claim pass (2026-10-29, D. Fontaine): the ATI points series is claimed for evaluation results tracked and used for remediation. The weekly records cover fall 2026. Confirm that tracking ran during 2025-2026 before this entry relies on the claim."},
  {y: "2025-2026-6.8-ins-sfsu",
   c: "Bar claim pass (2026-10-29, D. Fontaine): the ATI points series is claimed for remediation prioritized and tracked across programs. The weekly records cover fall 2026. Confirm that tracking ran during 2025-2026 before this entry relies on the claim."},
  {y: "2025-2026-6.9-ins-sfsu",
   c: "Bar claim pass (2026-10-29, D. Fontaine): the SFBRN IT Accessibility Review Procedure meets the bar element for a documented process that builds TAAPs from a template. The evidence supports Defined, with medium confidence. Publisher tools ordered through the bookstore skip the review, which argues for holding at Initiated. Retired items are still listed on this entry."},
  {y: "2025-2026-7.11-ins-sfsu",
   c: "Bar claim pass (2026-10-29, D. Fontaine): none of the recommendations from the 2026-08-11 review has moved. Check them at the next review."}
] AS r
MATCH (y:YearSuccessEvidence {year_identifier: r.y})
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n:Note {name: "sfsu-bar-claims-finding-oct-2026-yse:" + r.y})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.content = r.c,
              n.date_created = date("2026-10-29"),
              n.depreciated = false,
              n.include_in_report = false
MERGE (y)-[:has_note]->(n)
MERGE (n)-[:created_by]->(p);
