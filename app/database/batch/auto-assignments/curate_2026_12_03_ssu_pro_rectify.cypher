// Sonoma State procurement rectify, 2025-2026. YSE mode over all 22 procurement entries.
// Date: 2026-12-03. Approved by Daniel Fontaine the same day.
//
// Why the pass ran: before the Sonoma State President's Summary Report procurement boxes are
// written, check that the SFBRN implementations shared by the three campuses are wired at
// Sonoma State the way they are at CSU East Bay and SF State.
//
// What the searches found (peer_evidence_for_indicator and yse_maturity_evidence on every
// procurement indicator, then search_implementations "SFBRN"):
//   - No SFBRN link is missing at Sonoma State. The four shared implementations sit on the
//     same indicators at all three campuses:
//       SFBRN Impact Matrix                              1.3, 1.4, 1.5, 1.8, 1.9, 4.6, 5.9
//       SFBRN CSUBuy IT Accessibility Review Procedure   1.3, 1.8, 1.9, 1.11, 4.6
//       SFBRN TAAP Authoring Process                     4.6
//       SFBRN Service Catalog Routing for Accessibility  1.10
//     SF State also wires the Impact Matrix to 4.1-pro, 4.2-pro and 6.2-pro. Those indicators
//     are removed from the CSU set and have no entry at Sonoma State.
//   - Every live Sonoma State procurement link is rated (strength and control).
//   - Everything the peers hold that Sonoma State does not is campus work: the CSUEB VPAT
//     Analysis Tool, About ICT Purchases - VPAT, the CSUEB LTI gate, the campus P-card
//     policies, SF State New Employee Orientation, and each campus's own Trackings.
//   - The Impact Matrix links were rated control = external at Sonoma State and internal at
//     CSU East Bay (7 links) and SF State (10 links).
//
// Sections
//   1. One sibling link: SSU Accessible Procurement Guidance to 1.10-pro.
//   2. Impact Matrix control at Sonoma State set to internal, to match the other two campuses.
//   3. A note on 4.6-pro: the Sonoma State procurement page still describes the EEAAP process.
//
// What this run deliberately did not do
//   - It did not change control on the Review Procedure, the TAAP Authoring Process or the
//     Service Catalog Routing links. Those are external at Sonoma State and CSU East Bay and
//     mostly unrated at SF State. Whether "internal" extends to them is an open question.
//   - It did not rate the unrated SF State links. That happens when SF State is finalized.
//   - It did not link the guidance to 1.4-pro, 1.8-pro, 5.2-pro or 5.10-pro. The page states
//     that a review happens and gives no level-of-review rule, no validation steps, no
//     training and no recurring communication.
//   - It did not remove the retired SSU Site Improve Reports link on 1.9-pro.

// 1. SSU Accessible Procurement Guidance -> 1.10-pro, Indirect.
//    Search 2 (sibling indicator): the guidance already evidences 1.3-pro and 4.6-pro.
//    CSU East Bay wires its equivalent page to 1.10-pro at strength 3 because that page names
//    two mailboxes. The Sonoma State page names one route for campus members and none for vendors.
MATCH (i:Guidance {title: "SSU Accessible Procurement Guidance"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.10-pro-ssu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1,
              e.control = "internal",
              e.rationale = "Sonoma State's Accessible Procurement page ends with a Contact section that tells campus members to submit an SFBRN Service Now ticket for questions about software and web service procurement. The Information for Vendors page lists a VPAT guide and the CSU manual evaluation method and names no contact. The pages tell campus members where to ask and give vendors no route.";

// 2. SFBRN Impact Matrix at Sonoma State: control external -> internal on the seven
//    2025-2026 procurement links. Daniel Fontaine's decision, 2026-12-03: the matrix is
//    internal at all three campuses. Strength and rationale are unchanged.
MATCH (i:Process {title: "SFBRN Impact Matrix"})-[e:is_evidence_for]->(y:YearSuccessEvidence)
WHERE y.year_identifier STARTS WITH "2025-2026-" AND y.year_identifier ENDS WITH "-pro-ssu"
  AND e.control = "external"
SET e.control = "internal";

// 3. Note on 2025-2026-4.6-pro-ssu. Twin of add_note (queries/documentation/create.py):
//    Note MERGEd on its unique name, created_by, and has_note from the evidence entry.
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.6-pro-ssu"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n:Note {name: "Note - 2025-2026-4.6-pro-ssu - 2026-12-03 procurement page describes EEAAP"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.content = "Sonoma State's Accessible Procurement page (accessibility.sonoma.edu/accessible-softwareweb-service-procurement, source text captured 2026-09-01) still describes Equally Effective Alternative Access Plans (EEAAPs) and a TPR process with a 14-day minimum. SFBRN replaced the EEAAP with the TAAP, and Sonoma State signed 21 TAAPs in the 2025-2026 cycle. The page does not mention the TAAP or the SFBRN IT Accessibility Review Procedure. The page is listed as documentation for SSU Accessible Procurement Guidance, which evidences this indicator. The plan to move procurement content to the SFBRN site and link the campus pages to that version covers the fix. Found during the procurement rectify pass on 2026-12-03.",
              n.date_created = date("2026-12-03"),
              n.include_in_report = true,
              n.depreciated = false
MERGE (n)-[:created_by]->(daniel)
MERGE (y)-[:has_note]->(n);
