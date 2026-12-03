// =====================================================================================
// curate_2026_11_30_pro_final_status.cypher
// Date: 2026-11-30
//
// WHY
// Final 2025-2026 procurement status pass at csueb, sfsu and ssu, requested by Daniel
// Fontaine. The 2025-2026 reporting cycle runs 2025-07-01 to 2026-12-31, so the SFBRN IT
// Accessibility Review Procedure v1.0 (2026-07-13), the SFBRN review matrix v3
// (2026-11-30) and fall 2026 working group practice all count. Retired SF State items and
// dead pages count as absent; only BuyIT items hold for SF State. The SFBRN review matrix
// is a draft and counts toward Defined only. SFBRN has no written TAAP procedure. The review graded all 75 entries against the generic Status
// Level rubric and recommends a change on 32. The other 43 hold, including
// today's decisions on 1.1-sfsu, 4.6, 8.8, 8.9 and 8.10.
//
// The maturity-status-reviewer skill never changes status on its own judgment. Each change
// here runs only on Daniel Fontaine's approval of this file. Each statement is guarded to
// the recorded level it was graded from, so a status someone changed since then is left
// alone. Each change carries a Note (include_in_report = false) with the reason.
//
// The last statement corrects the 8.10-pro-ssu "held at Established" Note written earlier
// today, which gave 6 TAAPs under the June 30 year end.
//
// RUN ORDER
// 0. curate_2026_11_30_sfsu_old_procurement_retire.cypher
// 1. refresh_taap_metrics for the 2025-07-01 to 2026-12-31 window
// 2. this file
// 3. curate_2026_11_30_pro_evidence_summaries.cypher (the summaries name these levels)
// =====================================================================================


// 2025-2026-1.3-pro-sfsu: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.3-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-1.3-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). Now in-window: procedure v1.0 (July 2026, written risk criteria) and matrix v3 (Nov 2026). Both document impact criteria, but the matrix plan is still In Progress and November testing found gaps, so the matrix is not yet the standard practice. Bar Budget and Output bare; Position met by the analyst position. Old SF State process retired (absent)."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-1.6-pro-sfsu: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.6-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-1.6-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). Only evidence items are dead pages ('Public Tar Guidance') and the retired SF State process. Practice (BuyIT then CSUBuy) runs. The July 2026 procedure is not linked to this entry and does not cover BuyIT."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-1.10-pro-sfsu: Managed -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.10-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Managed"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-1.10-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Managed to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). No measures, so not Managed. In-window: vendor contact access@sfsu.edu, SFBRN service catalog (captured Aug 2026). September 2026 testimony: requesters have no resource explaining the TAAP. Guidance page plan In Progress. Note '1.10 review' says lowered to Defined, contradicting recorded Managed. The Vendor Accessibility Requirements page (access@sfsu.edu) now redirects away and counts as absent; the SFBRN service catalog is the remaining route."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-1.11-pro-sfsu: Managed -> Established (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.11-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Managed"})
MATCH (sl:StatusLevel {status_level: "Established"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Established (2025-2026-1.11-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Managed to Established in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). Daniel's procurement-team role is in his position description; Mantasha holds the Accessible Procurement Analyst position with a PD document on file. No measures, so not Managed."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-1.3-pro-csueb: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.3-pro-csueb"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-1.3-pro-csueb, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). VPAT Analysis Tool claims established:3 and runs daily; October testimony (now in-window) says reviewers attach the analysis to the requisition, which addresses Output. But the tool is unmaintained, its rules were never written down until the matrix reworked them, the matrix is not yet adopted, and bar Position and Budget are bare."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-1.9-pro-csueb: Initiated -> Defined (low)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.9-pro-csueb"})-[s:status_is]->(:StatusLevel {status_level: "Initiated"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-1.9-pro-csueb, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Initiated to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). In-window: September 2026 cross-campus prior-review practice, matrix v3 starting from earlier reviews or TAAPs, and guidance to check the CSU Contract Store for a systemwide contract or CO VPAT. Common informal practice, no MEA procedure. Low confidence for the same reason as SF State."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-1.3-pro-ssu: Managed -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.3-pro-ssu"})-[s:status_is]->(:StatusLevel {status_level: "Managed"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-1.3-pro-ssu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Managed to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). No Metric for Managed (bar: share of purchases rated for risk). Procedure v1.0 and matrix v3 now in-window give written criteria; matrix not yet adopted. Bar Position and Budget bare."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-1.7-pro-ssu: Managed -> Established (low)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.7-pro-ssu"})-[s:status_is]->(:StatusLevel {status_level: "Managed"})
MATCH (sl:StatusLevel {status_level: "Established"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Established (2025-2026-1.7-pro-ssu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Managed to Established in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). No Metric for Managed. Campus statement: ProCard handbook prohibits IT hardware and software; all IT purchases go through Procurement. Handbook text not captured. P-card centralized in SFBRN October 2026, policies due for review."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-1.11-pro-ssu: Managed -> Established (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.11-pro-ssu"})-[s:status_is]->(:StatusLevel {status_level: "Managed"})
MATCH (sl:StatusLevel {status_level: "Established"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Established (2025-2026-1.11-pro-ssu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Managed to Established in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). No Metric for Managed. Contract Manager assigns ICT requisitions to buyers; Barnett implements; Sara reviews. No PD-flagged role at SSU; the analyst named in 2024-2025 appears to have left."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-5.2-pro-sfsu: Managed -> Initiated (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.2-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Managed"})
MATCH (sl:StatusLevel {status_level: "Initiated"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Initiated (2025-2026-5.2-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Managed to Initiated in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). All three linked items (Public TAR (BuyIT) Guidance, Procurement Trainings, Buyer Training) are retired and count as absent. The only report-included note (Buyer III report) concerns buyer training, not requesters, and has no materials. The completed plan about P-card materials cannot raise a grade. No Metrics, so Managed has nothing under it. BuyIT's IT review (1,617 requests, tracker) shows requesters meet a review step, which is ad hoc exposure rather than training."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-5.3-pro-sfsu: Initiated -> Not Started (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.3-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Initiated"})
MATCH (sl:StatusLevel {status_level: "Not Started"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Not Started (2025-2026-5.3-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Initiated to Not Started in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). Report-included note 'No Formal Training to Technology Staff' (Daniel Fontaine, Dec 2024) states there is no formal training and the knowledge stays with DPRC. Both linked items are retired. No plan targets technology staff training. Nothing reaches the 'ad hoc practice' bar for Initiated, so the lower level holds."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-5.4-pro-sfsu: Defined -> Initiated (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.4-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Defined"})
MATCH (sl:StatusLevel {status_level: "Initiated"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Initiated (2025-2026-5.4-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Defined to Initiated in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). The only live evidence is testimony: 'Buyer III report' (recorded by Daniel Fontaine, Dec 2024) says TAR information is in buyer training but there are no materials. 'Buyer Training' is retired. The deprecated note 'Training is in place for all p-card holders' is excluded. Defined needs a consistent practice with draft documentation; nothing documents the training content."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-5.5-pro-sfsu: Managed -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.5-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Managed"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-5.5-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Managed to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). Live 'Purchase Card Training Resources' carries the 'PCard Training Handbook' (description: BuyIT process labeled; accessible procurement required for P-card) and the Financial Services PCard page; neither has saved text. That is written training content stating the requirement (Defined). No record of delivery, owner or completion, and no Metrics, so Managed and Established both fail. The completed plan cannot raise a grade."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-5.6-pro-sfsu: Not Started -> Initiated (low)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.6-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Not Started"})
MATCH (sl:StatusLevel {status_level: "Initiated"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Initiated (2025-2026-5.6-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Not Started to Initiated in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). Note '5.6 pro is not implemented' (Dec 2024): no process or funds. In the window, the SFBRN working group gives reviewers ad hoc training (rubric walkthrough 10/28, joint TAAP as training 10/14); Mantasha Lakdawala attended 10/1 and 10/14 but not 10/28. Ad hoc development now exists, with no campus process or funds. Raised to Initiated."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-5.9-pro-csueb: Initiated -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.9-pro-csueb"})-[s:status_is]->(:StatusLevel {status_level: "Initiated"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-5.9-pro-csueb, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Initiated to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). Year window now runs to 2026-12-31, so the SFBRN Impact Matrix v3 (strength 2) and the SFBRN CSUBuy IT Accessibility Review Procedure v1.0 (2026-07-13, not linked to 5.9 but a live SFBRN record) count. Together with Jonathan Hale's ACR-request templates and the rule-of-three SLA (fall 2026 minutes), the assess half of the indicator is a written common practice across the three campuses. The improve half is on paper only: the matrix put roadmap terms in contracts on 2026-11-30, the 10/14 minutes say roadmap tracking was undesigned, and no reviewer had ever requested a vendor demonstration. Established needs that standard practice in operation and communicated; it is a month old at cycle end. Defined across all three campuses. CSUEB adds the LTI gate (vendor documentation before Canvas, Expert TA engagement, twelve denials). Raised from Initiated."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-5.4-pro-ssu: Defined -> Initiated (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.4-pro-ssu"})-[s:status_is]->(:StatusLevel {status_level: "Defined"})
MATCH (sl:StatusLevel {status_level: "Initiated"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Initiated (2025-2026-5.4-pro-ssu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Defined to Initiated in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). No implementations, no documentation. Note planned buyer training for the late-2024 CSUBuy rollout; nothing continuing in 2025-2026 and no materials. Defined needs a consistent practice with draft documentation. Down to Initiated, matching the earlier pass."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-5.5-pro-ssu: Defined -> Initiated (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.5-pro-ssu"})-[s:status_is]->(:StatusLevel {status_level: "Defined"})
MATCH (sl:StatusLevel {status_level: "Initiated"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Initiated (2025-2026-5.5-pro-ssu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Defined to Initiated in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). No implementations. Note: department procard holders cannot buy IT hardware or software unless Procurement reviews and approves, so no training was developed. A routing control substitutes for training, but the indicator asks for training. No documentation. Down to Initiated."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-5.6-pro-ssu: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.6-pro-ssu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-5.6-pro-ssu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). No implementations. One note: PD budget allocated per year; buyer PD goals in performance evaluations; examples from Oct 2023 to Apr 2024, mostly contract negotiation and licensing, one CAPED conference. Budget and evaluation process point to a consistent informal practice, but nothing in 2025-2026, no ATI-specific PD, no documentation. Established fails on documentation and in-year evidence. In-window SFBRN working group training (Sara Marquez at the 10/28 rubric walkthrough) adds ad hoc accessibility development but no campus plan. Holds the Defined recommendation."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-5.10-pro-ssu: Defined -> Initiated (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.10-pro-ssu"})-[s:status_is]->(:StatusLevel {status_level: "Defined"})
MATCH (sl:StatusLevel {status_level: "Initiated"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Initiated (2025-2026-5.10-pro-ssu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Defined to Initiated in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). No implementations. One note: ICT procurement awareness covered during CSUBuy training and rollout (late 2024). A one-time event before the year with no executive sponsor. The SFBRN guidance page plan cannot raise a grade. Down to Initiated."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-2.2-pro-sfsu: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-2.2-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-2.2-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). Only linked evidence is the retired VPAT/ACR Guidance for Vendors. In-window, the SFBRN 'About Technology Purchases' page tells requesters how to get a VPAT but names no contact, and it is listed only on CSU East Bay entries. The 9/16 meeting found no resource to point confused requesters to and planned an Accessible Procurement Guidance page; nothing shows it published. Named reviewers in the purchasing workflow support a common but informal practice. Year window per Daniel's 2026-11-30 correction: 2025-07-01 to 2026-12-31. Counts from CSUBuy and BuyIT cover July 2025 to June 2026 and will be re-pulled."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-4.1-pro-sfsu: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.1-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-4.1-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). The SFBRN review matrix is a draft (Daniel Fontaine, 2026-11-30) and counts toward Defined only. SFBRN has no written TAAP procedure; TAAPs are ad hoc."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-4.2-pro-sfsu: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.2-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-4.2-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). The draft matrix assigns TAAP roles, but TAAP authoring is ad hoc with no written procedure (Daniel Fontaine, 2026-11-30)."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-4.3-pro-sfsu: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.3-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-4.3-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). TAAPs are counted from imported plan records, but filing is ad hoc with no written procedure (Daniel Fontaine, 2026-11-30)."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-4.4-pro-sfsu: Defined -> Initiated (low)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.4-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Defined"})
MATCH (sl:StatusLevel {status_level: "Initiated"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Initiated (2025-2026-4.4-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Defined to Initiated in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). No implementations. The ADA coordinator signs each SF State TAAP, an ad hoc touchpoint with the accommodation side. The only practice note ('DPRC is consulted', emails in Box) is from 2024-09-28, before the window. In-window, the Oct 2026 note says no process checks that a TAAP's alternative is in place and working, and the group treats that verification as undesigned. The matrix v3 schedules a TAAP review at its term but that review re-rates the product, not whether accommodations were delivered. Year window per Daniel's 2026-11-30 correction: 2025-07-01 to 2026-12-31. Counts from CSUBuy and BuyIT cover July 2025 to June 2026 and will be re-pulled."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-6.2-pro-sfsu: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.2-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-6.2-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). In-window now: matrix v3 has the contract carry CSU accessibility terms and, at medium and high Exposure, a vendor roadmap with milestones, reviewed at the first milestone; procedure v1.0 has reviewers request a VPAT from the vendor through the requester; the missing-ACR template and three-outreach SLA were agreed in Oct 2026. But the indicator asks for an established collaborative practice, and the record shows no vendor roadmap in any contract yet, no vendor demonstration ever requested (10/14), and roadmap tracking left undesigned as of 10/14. The roadmap rule is one month old. Year window per Daniel's 2026-11-30 correction: 2025-07-01 to 2026-12-31. Counts from CSUBuy and BuyIT cover July 2025 to June 2026 and will be re-pulled."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-6.3-pro-sfsu: Established -> Not Started (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.3-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Not Started"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Not Started (2025-2026-6.3-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Not Started in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). The only remaining communication was the access.sfsu.edu EEAAP page, which now redirects to the DPRC home page. Old SF State pages count as absent; only BuyIT items hold (Daniel Fontaine, 2026-11-30). Nothing promotes accessible purchasing to the campus."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-9.1-pro-sfsu: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.1-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-9.1-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). The Administrative Review Process is a working review step with named owners. The indicator asks for a Steering Committee to review and approve the ATI Procurement Plan. In the window the committee is still being assembled (plan In Progress), the Steering group is data-only, and Daniel set 1.1-pro-sfsu to Defined because the Procurement Plan is not yet published. The 7/2 1:1 records Amanda and Daniel agreeing to run committee meetings, not a committee approving a plan. Year window per Daniel's 2026-11-30 correction: 2025-07-01 to 2026-12-31. Counts from CSUBuy and BuyIT cover July 2025 to June 2026 and will be re-pulled."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-9.2-pro-sfsu: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.2-pro-sfsu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-9.2-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). In-window now: the Procurement Working Group formed in Sept 2026, meets about twice a month, and coordinates implementation (SLAs, rubric, templates). That is a working subcommittee. The indicator ties it to the Annual Procurement Plan, which is not published (1.1-pro-sfsu Defined). Administrative Review Process is a report-review step; the ATI Charter is retired. Year window per Daniel's 2026-11-30 correction: 2025-07-01 to 2026-12-31. Counts from CSUBuy and BuyIT cover July 2025 to June 2026 and will be re-pulled."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-9.1-pro-csueb: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.1-pro-csueb"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-9.1-pro-csueb, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). Same basis as sfsu 9.1. CSUEB's March 2026 notes say plan review needs revisiting once the network transition settles and a process is established, which is adverse in-window testimony. The prior summary's Gene Lim approver claim is not in the evidence pulled and is left out. Year window per Daniel's 2026-11-30 correction: 2025-07-01 to 2026-12-31. Counts from CSUBuy and BuyIT cover July 2025 to June 2026 and will be re-pulled."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-9.2-pro-csueb: Established -> Defined (med)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.2-pro-csueb"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-9.2-pro-csueb, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). Same basis as sfsu 9.2. CSU East Bay reviewers Margaret Price and Jonathan Hale attend the working group. CSUEB's March 2026 note says plan review needs revisiting once the network transition settles. Year window per Daniel's 2026-11-30 correction: 2025-07-01 to 2026-12-31. Counts from CSUBuy and BuyIT cover July 2025 to June 2026 and will be re-pulled."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-9.1-pro-ssu: Established -> Defined (low)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.1-pro-ssu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-9.1-pro-ssu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). SSU has a standing ATI Committee per its web page (flagged stale in a Nov 2026 doc-fix note; Amanda left the 10/14 meeting to join Sonoma State's ATI meeting, which shows the meeting runs in the window) and a March 2026 note describing an annual September plan cycle with the executive sponsor. No procurement plan approval is in the record for the window, and the only linked annual plan is the IM plan for 2023-24. Notes alone do not raise the grade. Year window per Daniel's 2026-11-30 correction: 2025-07-01 to 2026-12-31. Counts from CSUBuy and BuyIT cover July 2025 to June 2026 and will be re-pulled."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// 2025-2026-9.2-pro-ssu: Established -> Defined (low)
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.2-pro-ssu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-9.2-pro-ssu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined in the final 2025-2026 procurement pass (reporting cycle 2025-07-01 to 2026-12-31). Same SFBRN basis as sfsu 9.2; Sara Marquez attends the working group. The SSU note describing the procurement working group's fall planning ends 'annual plan for IM', so it reads as copied from the IM entry and is not relied on. Year window per Daniel's 2026-11-30 correction: 2025-07-01 to 2026-12-31. Counts from CSUBuy and BuyIT cover July 2025 to June 2026 and will be re-pulled."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// Correct the earlier 8.10-pro-ssu Note to the 2025-07-01 to 2026-12-31 window
MATCH (n:Note {name: "Status held at Established (2025-2026-8.10-pro-ssu, 2026-11-30)"})
SET n.content = "The status holds at Established. The graph holds 21 signed Sonoma State TAAPs for the 2025-2026 reporting cycle (2025-07-01 to 2026-12-31), each with a signed copy. The count is recorded on the campus tracker. Managed needs a recurring report and measures of success, and no monthly report exists yet.";
