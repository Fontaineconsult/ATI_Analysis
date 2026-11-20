// Curate: wire Academic Technology's 2025-2026 practices to 2025-2026-8.13-ins-sfsu
// Approved 2026-10-26, Daniel Fontaine, after the status re-check that followed the
// ATAC 2026-09-08 ingest. Both items ran in 2025-2026 and integrate accessibility into
// academic technology activities; only CEETL courses were wired before. Missing wiring,
// not missing practice. The status move to Defined runs separately through set_yse_status.

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.13-ins-sfsu"})
UNWIND [
  {t: "SFSU AT Canvas Remediation", r: "Academic Technology runs accessibility remediation of published Canvas courses as part of its LMS administration, with the work assigned in the Canvas admin's position description and recorded in a tracking spreadsheet."},
  {t: "DesignPLUS Rollout (Academic Technology)", r: "Academic Technology selected and piloted a Canvas design tool with an accessibility checker built into the design flow, so accessibility is part of the course design support it offers."}
] AS row
MATCH (i {title: row.t})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal", e.rationale = row.r, e.satisfies = [];
