// =====================================================================================
// curate_2026_11_30_csueb_pro_goal4_9_link_ratings.cypher
// Date: 2026-11-30
//
// WHY
// Daniel Fontaine asked that every evidence link carry a strength, a control setting and a
// rationale that says how the implementation answers the indicator. This file rates the
// unrated links on the CSU East Bay 2025-2026 procurement entries in goals 4 to 9, read
// against each indicator's text. No status changes here.
//
// Two existing strength 3 ratings on 4.6 drop to 2. The SFBRN review procedure sets no
// distribution strategy, and SFBRN authors TAAPs ad hoc with no written procedure.
// =====================================================================================

UNWIND [
  {y: "4.6", i: "f8e96ec87cb24b4cad8667483f7a5564", s: 2, c: "external",
   r: "The procedure says a product used by more than 25 people, or required for work or coursework, typically needs a TAAP. The procedure walks the reviewer through drafting the plan with the requesting department, collecting the chair and dean signatures and filing the signed plan. The procedure sets no distribution strategy for a finished plan."},
  {y: "4.6", i: "c665c9fb582b4cd0af1b8f753960a301", s: 2, c: "external",
   r: "SFBRN writes each campus's TAAPs on a modified Chancellor's Office template, which fixes what every plan contains. SFBRN authors TAAPs ad hoc, with no written TAAP procedure, and CSU East Bay has no signed TAAP in the 2025-2026 cycle."},
  {y: "5.2", i: "86d96d17d43d44cd84c0c637265abd23", s: 1, c: "internal",
   r: "The guidance tells requesters to submit every technology acquisition for review with the vendor's conformance report. The guidance is instructions on a web page, not training for requesters or administrative support staff."},
  {y: "5.10", i: "86d96d17d43d44cd84c0c637265abd23", s: 1, c: "internal",
   r: "The guidance tells the campus to submit every technology acquisition for review. A standing web page is not an ongoing campus communication, and no executive office sponsors the message."},
  {y: "5.5", i: "86aa1e4ecbad4f778af673e2a5163913", s: 1, c: "internal",
   r: "Staff report that the P-card Policy keeps technology off the purchase card. A prohibition is not training for card holders, and no copy of the policy is on file."},
  {y: "5.9", i: "7f88a439-2b4c-4fe2-8816-0ce896418a7d", s: 2, c: "internal",
   r: "The Online Campus asks the vendor for conformance documentation before an integration enters Canvas, and Zach Oshri worked with the Expert TA vendor during its review. The gate covers Canvas integrations only, not all ICT purchases, and holds no vendor to a remediation roadmap."},
  {y: "8.8", i: "a5130b342c9d4984b1004414632fb303", s: 3, c: "external",
   r: "The tracking holds the CSUBuy count of CSU East Bay ICT purchases as a Metric, 144 completed of 197 IT Requests from July 2025 to June 2026. The count is the total the indicator asks for. The count covers the fiscal year, not the full reporting cycle."},
  {y: "8.10", i: "c455eb663d2d49f1ac9e41a97d12fbf7", s: 3, c: "external",
   r: "The tracking holds the yearly count of CSU East Bay TAAPs as a Metric. The count for the 2025-2026 cycle is zero."},
  {y: "9.1", i: "e8eb9491ce4c4221b55ccbfdf481ee42", s: 1, c: "internal",
   r: "Designated reviewers check each success indicator in the ATI database before the report goes to the Chancellor's Office. The review checks evidence, not an ATI Procurement Plan, and no steering committee approves a plan through it."},
  {y: "9.2", i: "e8eb9491ce4c4221b55ccbfdf481ee42", s: 1, c: "internal",
   r: "The administrative review checks each procurement success indicator before submission. The procurement subcommittee does not use the review to revise or coordinate an annual procurement plan."}
] AS x
MATCH (i {unique_id: x.i})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-" + x.y + "-pro-csueb"})
SET r.strength = x.s, r.control = x.c, r.rationale = x.r;

// 8.9: the count is the right measure but cannot separate accessibility reviews.
MATCH (i:Tracking)-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.9-pro-csueb"})
WHERE i.title = "CSUEB Total CSUBuy ICT Reviews"
SET r.strength = 2, r.control = "external",
    r.rationale = "The tracking holds the CSUBuy count of requisitions Margaret Price and Jonathan Hale approved, 249 from July 2025 to June 2026, as a Metric. CSUBuy does not record which approval step a reviewer completed, so the count can include approvals other than accessibility reviews.";
