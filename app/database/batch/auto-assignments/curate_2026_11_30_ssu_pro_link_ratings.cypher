// =====================================================================================
// curate_2026_11_30_ssu_pro_link_ratings.cypher
// Date: 2026-11-30
//
// WHY
// Daniel Fontaine asked that every evidence link carry a strength, a control setting and a
// rationale saying how the implementation answers the indicator. This file rates the
// unrated links on the Sonoma State 2025-2026 procurement entries before the CSU report
// is filled. No status changes. Existing TAAP ratings on 4.6 and 8.10 are kept.
// =====================================================================================

UNWIND [
  {y: "1.10", i: "4cf87109182242358b116283dd2fb1b7", s: 2, c: "external",
   r: "Sonoma State's Accessible Procurement page sends requesters to a ServiceNow ticket, which the SFBRN service catalog routes to the shared review team. The catalog answers the campus member half of the indicator. Vendors do not use the catalog, and no named contact is published for them."},
  {y: "1.3", i: "f8e96ec87cb24b4cad8667483f7a5564", s: 2, c: "external",
   r: "The IT Accessibility Review Procedure v1.0 (July 2026) tells reviewers to rate a product high risk for more than 25 users, required use or public access, which is a written impact criterion. The draft SFBRN review matrix that would replace it is still in testing."},
  {y: "1.3", i: "1e36c9aaae434f2594aef65c2c3e4cd9", s: 1, c: "internal",
   r: "Sonoma State's guidance tells requesters which kinds of technology fall under Section 508 review. The guidance sets no criteria for the impact of a purchase."},
  {y: "1.7", i: "44eec1db67d0477fb2035b7446e06e45", s: 2, c: "internal",
   r: "The Procurement forms, policies and procedures page links the ProCard Handbook for cardholders and approving officials. Sonoma State staff report that the handbook lists IT hardware and software as prohibited and sends all IT purchases through Procurement. The handbook text itself is not captured in the graph."},
  {y: "1.8", i: "f8e96ec87cb24b4cad8667483f7a5564", s: 2, c: "external",
   r: "The procedure has the reviewer evaluate the vendor's VPAT against WCAG 2.1 A and AA and request one when it is missing. The procedure covers ACRs only, not roadmaps, demonstrations or RFP responses."},
  {y: "1.9", i: "f8e96ec87cb24b4cad8667483f7a5564", s: 1, c: "external",
   r: "The procedure has the reviewer check whether another campus has already reviewed the product. The procedure sets no step for a campus adoption of a systemwide agreement such as a Master Enabling Agreement."},
  {y: "4.6", i: "f8e96ec87cb24b4cad8667483f7a5564", s: 2, c: "external",
   r: "The procedure says a product used by more than 25 people, or required for work or coursework, typically needs a TAAP, and walks the reviewer through drafting, signing and filing the plan. The procedure sets no distribution strategy for a finished plan."},
  {y: "4.6", i: "c665c9fb582b4cd0af1b8f753960a301", s: 2, c: "external",
   r: "SFBRN writes each campus's TAAPs on a modified Chancellor's Office template, which fixes what every plan contains. SFBRN authors TAAPs ad hoc, with no written TAAP procedure."},
  {y: "4.6", i: "1e36c9aaae434f2594aef65c2c3e4cd9", s: 1, c: "internal",
   r: "Sonoma State's guidance tells requesters that a product with accessibility barriers may need an alternate access plan. The guidance does not set when a plan is required or who writes it."},
  {y: "8.10", i: "62fd7e326f9d4e4ea57af2805e7bde1a", s: 3, c: "external",
   r: "The SSU Total SFBRN TAAPs tracker holds the 2025-2026 count as a Metric, 21 signed TAAPs from July 2025 to December 2026, drawn from the TAAP records in the graph. Each counted TAAP has a signed copy that can be submitted."},
  {y: "9.1", i: "e8eb9491ce4c4221b55ccbfdf481ee42", s: 1, c: "internal",
   r: "Designated reviewers check each success indicator in the ATI database before the report goes to the Chancellor's Office. The review checks evidence, not an ATI Procurement Plan."},
  {y: "9.1", i: "50e075e9146a47c7b75f9bec239e34ea", s: 2, c: "internal",
   r: "Sonoma State's ATI page says the President's ATI Committee meets monthly and covers procurement, and the campus reports that the Executive Sponsor approves an annual ATI plan each September. The record holds no procurement plan approved for 2025-2026."},
  {y: "9.2", i: "e8eb9491ce4c4221b55ccbfdf481ee42", s: 1, c: "internal",
   r: "The administrative review checks each procurement success indicator before submission. The procurement subcommittee does not use the review to revise or coordinate an annual procurement plan."}
] AS x
MATCH (i {unique_id: x.i})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-" + x.y + "-pro-ssu"})
SET r.strength = x.s, r.control = x.c, r.rationale = x.r;

// TAAP links already carry strength and control; add a rationale.
MATCH (t:TAAP)-[r:is_evidence_for]->(y:YearSuccessEvidence)
WHERE y.year_identifier IN ["2025-2026-4.6-pro-ssu", "2025-2026-8.10-pro-ssu"] AND r.rationale IS NULL
SET r.rationale = CASE y.year_identifier
  WHEN "2025-2026-8.10-pro-ssu" THEN "A signed Sonoma State TAAP for " + coalesce(t.title, t.name) + ", one of the plans the 8.10 count is made of."
  ELSE "A Sonoma State TAAP for " + coalesce(t.title, t.name) + " written on the SFBRN template, which shows the alternate access process in use. A single plan does not set when a plan is required or how plans are distributed." END;

// Correction after reading the guidance's captured text: it assigns EEAAP roles.
MATCH (i {unique_id: "1e36c9aaae434f2594aef65c2c3e4cd9"})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-4.6-pro-ssu"})
SET r.strength = 2,
    r.rationale = "Sonoma State's Accessible Procurement page says an EEAAP is needed when software or services pose accessibility barriers, that the Accessibility Services Analyst usually drafts the plan with the requester, and that the requester, the analyst and IT Leadership sign it. The page sets no distribution strategy for a finished plan.";
