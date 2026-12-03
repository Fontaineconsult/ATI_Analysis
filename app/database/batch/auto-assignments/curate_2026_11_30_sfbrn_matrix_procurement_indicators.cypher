// =====================================================================================
// curate_2026_11_30_sfbrn_matrix_procurement_indicators.cypher
// Date: 2026-11-30
//
// WHY
// Second pass on the SFBRN Impact Matrix (Process 7dfd71d849bf438eb81eff120b216ac4) after
// curate_2026_11_30_sfbrn_impact_matrix_rectify.cypher wired it to 1.4-pro. Daniel
// Fontaine asked whether the matrix applies to the other procurement indicators, confirmed
// that CSU East Bay still uses the CSUEB VPAT Analysis Tool, and asked to retire the old
// SF State processes.
//
// HOW THE CANDIDATES WERE FOUND
// yse_maturity_evidence on all 31 2025-2026 -pro indicators at sfsu, for the indicator
// text, then each indicator's subject searched in rubric-core.md (matrix version 3). A
// link is proposed only where a section of the rubric answers the indicator's object.
//
// SECTIONS
//   1. SFBRN Impact Matrix: 21 new 2025-2026 evidence links on nine indicators
//   2. CSUEB VPAT Analysis Tool: new 1.4-pro csueb link, and a rating on its 1.3-pro link
//   3. Old SF State processes: remove their 2026-2027 is_evidence_for links (39 edges)
//
// RATINGS IN SECTION 1
//   3 Full     1.3 (impact matrix), 4.1 (when a plan is needed), 4.2 (roles for a plan),
//              4.6 (when, roles and distribution)
//   2 Partial  1.5 (no competitive vs non-competitive split), 1.8 (no RFP check),
//              5.9 and 6.2 (vendor work runs through the contract and the requester)
//   1 Indirect 1.9 (prior reviews across three campuses, no MEA adoption process)
//   control: internal at csueb and sfsu, external at ssu, the precedent the CSUBuy
//   procedure links set. 4.1, 4.2 and 6.2 have 2025-2026 YSEs at sfsu only.
//
// REJECTED (searched, failed the subject test)
//   1.1  The rubric is not the ATI Procurement Plan.
//   1.6  The rubric never names the bid method, so it says nothing about non-competitive
//        procurements specifically.
//   1.7  The rubric starts at a requisition. A purchase card purchase has none.
//   1.10, 2.2  The rubric's contacts are for product users (the approval record and the
//        TAAP statement), not for vendors and requesters asking about a procurement.
//   1.11 The rubric names who acts at each step, but assigning authority is an
//        organizational act the rubric does not perform.
//   4.3  The rubric files TAAPs and does not count them. Trackings answer 4.3.
//   4.4  The rubric approves an accommodation purchase at intake. It does not check that
//        accommodations were provided.
//   5.x, 6.3, 5.10  No training or campus communication in the rubric.
//   8.x, 9.x  Counts and plan review. The rubric is neither.
//
// WHAT THIS RUN DOES NOT DO
// - Links are 2025-2026 only, as Daniel Fontaine chose for the matrix. The plan note of
//   2026-11-30 records that ATI reviewers do not yet apply the matrix to requisitions in
//   P2P, so these links evidence a documented process, not one in operation. A maturity
//   review reads them that way.
// - No satisfies handles. No companion bar element is claimed.
// - Section 3 removes only the 2026-2027 links of the three SF State processes Daniel
//   Fontaine named. 27 more retired implementations still carry 2026-2027 links; they are
//   reported, not touched. Links for 2025-2026 and earlier stay as history, which is what
//   retire_implementation does (it never touches is_evidence_for).
// - Section 3 leaves 18 sfsu 2026-2027 YSEs with no live evidence. That is an honest gap
//   for the next YSE pass, not a reason to keep a retired process wired.
// =====================================================================================


// ---- 1. SFBRN Impact Matrix: new 2025-2026 links -------------------------------------

UNWIND [
  {k: "1.3", s: 3, r: "The Exposure rating in the SFBRN review matrix is the impact matrix this indicator names. The user count and six optional answers map to a low, medium or high Exposure level, and floor facts such as required use or a prior complaint raise the level."},
  {k: "1.5", s: 2, r: "The SFBRN review matrix is the Section 508 evaluation process for every requisition the ATI reviewer receives. The matrix does not separate competitive from non-competitive bid procurements, which this indicator requires."},
  {k: "1.8", s: 2, r: "The SFBRN review matrix validates an ACR through fourteen report checks and the analyst's spot check of the essential functions, and rates the evidence on a Veracity scale. The matrix checks a vendor roadmap only at TAAP review and sets no check for RFP responses."},
  {k: "1.9", s: 1, r: "The SFBRN review matrix starts each review from any earlier review or TAAP for the same product at CSU East Bay, SF State or Sonoma State, and files each TAAP in the systemwide repository. The matrix sets no process for a campus adopting a systemwide agreement such as a Master Enabling Agreement."},
  {k: "4.1", s: 3, r: "The SFBRN review matrix states when alternate access is required: Severity S2 at medium or high Exposure, and S3 at every Exposure level. A requirement for alternate access sends the review to the TAAP step."},
  {k: "4.2", s: 3, r: "The SFBRN review matrix assigns a role to each part of a TAAP. The SFBRN Procurement team drafts the plan with the person in the requester's department who will support the product. The department chair or manager, the dean or division vice president and the ADA compliance officer sign the plan, and the ATI reviewer files the plan and reviews it at its term."},
  {k: "4.6", s: 3, r: "The SFBRN review matrix covers the three parts this indicator asks for. The risk grade states when a TAAP is required, and the TAAP step names who drafts, signs, files and reviews the plan. The distribution strategy is the TAAP accessibility statement, posted wherever the product is in use, and the filing of each TAAP in the campus, regional and systemwide repositories."},
  {k: "5.9", s: 2, r: "The SFBRN review matrix works with the vendor through the contract. At medium and high Exposure the contract carries a vendor roadmap with milestones, and the ATI review team holds the vendor to those milestones until renewal. The matrix sends requests for an ACR to the vendor through the requester."},
  {k: "6.2", s: 2, r: "The SFBRN review matrix works with the vendor through the contract. At medium and high Exposure the contract carries a vendor roadmap with milestones, and the ATI review team holds the vendor to those milestones until renewal. The matrix sends requests for an ACR to the vendor through the requester."}
] AS row
UNWIND ["csueb", "sfsu", "ssu"] AS campus
MATCH (i:Process {unique_id: "7dfd71d849bf438eb81eff120b216ac4"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-" + row.k + "-pro-" + campus})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = row.s,
              e.control = CASE campus WHEN "ssu" THEN "external" ELSE "internal" END,
              e.rationale = CASE campus WHEN "ssu"
                  THEN row.r + " Sonoma State relies on the shared SFBRN review for this process."
                  ELSE row.r END;


// ---- 2. CSUEB VPAT Analysis Tool -----------------------------------------------------
// Still in use at CSU East Bay (Daniel Fontaine, 2026-11-30). Owner Jonathan Hale,
// community Procurement, both already set.

MATCH (i:Service {unique_id: "aa78228de0774508979ded52101a14bb"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.4-pro-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 3, e.control = "internal",
              e.rationale = "The CSUEB VPAT Analysis Tool rates a requested product's accessibility impact Low, Medium or High across five dimensions, and the rating sets how much review the request receives.";

MATCH (i:Service {unique_id: "aa78228de0774508979ded52101a14bb"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-1.3-pro-csueb"})
WHERE e.strength IS NULL
SET e.strength = 3, e.control = "internal",
    e.rationale = "The CSUEB VPAT Analysis Tool is the impact matrix CSU East Bay applies. Forty-two criteria in five dimensions rate a request's accessibility impact Low, Medium or High.";


// ---- 3. Old SF State processes: remove 2026-2027 links -------------------------------
// All three were retired on 2026-07-21, before the 2026-2027 year. Their 2026-2027 links
// came over in the academic-year rollover and claim evidence for a year the processes
// did not run. Expected: 13 + 23 + 3 = 39 edges.
//   37b93281-299e-4fb4-a8ba-74f879b1eef8  SF State Accessible Technology Procurement Process
//   ae9174e9-b142-4dd3-b824-be5cdda775b2  SF State Web Accessibility Process
//   99416f6ed5004c98877368e0de5603cf      Scheduled Web Monitoring Process

MATCH (o:Process)-[e:is_evidence_for]->(y:YearSuccessEvidence)
WHERE o.unique_id IN ["37b93281-299e-4fb4-a8ba-74f879b1eef8",
                      "ae9174e9-b142-4dd3-b824-be5cdda775b2",
                      "99416f6ed5004c98877368e0de5603cf"]
  AND o.retired = true
  AND y.year_identifier STARTS WITH "2026-2027-"
DELETE e;
