// =====================================================================================
// CSU East Bay 2025-2026 instruction: status level changes from the 2026-11-24 review.
// Approved by Daniel Fontaine on 2026-11-24. Mirrors assign_status_to_yse in
// app/database/queries/evidence/update.py: remove every status_is edge, connect the new
// StatusLevel. That function has no other side effects.
//
// Previous levels, for rollback:
//   1.1 Established   4.1 Established   5.11 Established   5.15 Defined
//   6.8 Established   7.1 Managed       8.3 Established    8.12 Established
//   8.13 Established  9.2 Defined       9.3 Initiated
// The guard on the current level makes a re-run a no-op once the change is in.
// =====================================================================================

UNWIND [
  {y: "2025-2026-1.1-ins-csueb",  from: "Established", to: "Defined"},
  {y: "2025-2026-4.1-ins-csueb",  from: "Established", to: "Defined"},
  {y: "2025-2026-5.11-ins-csueb", from: "Established", to: "Defined"},
  {y: "2025-2026-5.15-ins-csueb", from: "Defined",     to: "Initiated"},
  {y: "2025-2026-6.8-ins-csueb",  from: "Established", to: "Defined"},
  {y: "2025-2026-7.1-ins-csueb",  from: "Managed",     to: "Defined"},
  {y: "2025-2026-8.3-ins-csueb",  from: "Established", to: "Defined"},
  {y: "2025-2026-8.12-ins-csueb", from: "Established", to: "Defined"},
  {y: "2025-2026-8.13-ins-csueb", from: "Established", to: "Defined"},
  {y: "2025-2026-9.2-ins-csueb",  from: "Defined",     to: "Not Started"},
  {y: "2025-2026-9.3-ins-csueb",  from: "Initiated",   to: "Not Started"}
] AS r
MATCH (y:YearSuccessEvidence {year_identifier: r.y})-[old:status_is]->(cur:StatusLevel {status_level: r.from})
MATCH (new:StatusLevel {status_level: r.to})
DELETE old
MERGE (y)-[:status_is]->(new);
