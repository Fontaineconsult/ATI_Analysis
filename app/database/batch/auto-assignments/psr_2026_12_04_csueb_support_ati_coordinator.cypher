// CSU East Bay 2025-2026 President's Summary Report: Support Requested, new item 4.
// Decision by Daniel Fontaine on 2026-12-04: the report raises the undefined scope of the
// ATI Coordinator role. Source: his statement, recorded as the Concern in
// curate_2026_12_04_csueb_ati_coordinator_role_concern.cypher. No individual is named.
// Twin of save_presidents_summary_text (queries/committees/update.py). The item is
// appended once; a re-run changes nothing.
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-csueb-psr"})
WHERE NOT r.support_requested_narrative CONTAINS "Scope of the ATI Coordinator role."
SET r.support_requested_narrative = r.support_requested_narrative + "\n4. Scope of the ATI Coordinator role. CSU East Bay has an ATI Coordinator position in Academic Technology. The role usually covers all three priority areas, two of which SFBRN now holds. The coordinator still works on the campus websites without an assignment that defines that work. A decision on the coordinator's responsibilities for web and procurement is requested.";
