// curate_2026_11_19_sfsu_1_2_ins_adoption_tracking.cypher
//
// Date: 2026-11-19
//
// Why: the maturity review of 2025-2026-1.2-ins-sfsu found its bar requirement
// evidence:1.2-ins:established:9 ("Technology or tracking mechanisms are used to monitor
// adoption status and identify risks early") met by Follett's adoption reporting. The
// Tracking "SFSU Textbook Adoption Metrics" holds that reporting, and the link to 1.6
// was its only evidence link. Missing wiring, not missing practice. Approved by the user.
//
// Sections:
//   1. New link: SFSU Textbook Adoption Metrics -> 1.2-ins, rated, claiming :9 only.
//
// Deliberately not done: no other claims on this link. The Tracking does not deliver
// staff time, training, roles or consistent use across terms. MERGE with ON CREATE, so a
// re-run changes nothing. The WHERE guard writes only when the handle belongs to the
// indicator the YSE tracks.

MATCH (i:Tracking {unique_id: "e0124592137d46b2a2d7ec4a14655578"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.2-ins-sfsu"})-[:tracks]->(si)
WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: "evidence:1.2-ins:established:9"}) }
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "external",
    e.satisfies = ["evidence:1.2-ins:established:9"],
    e.rationale = "Follett tracks adoption status in Follett Discover and sent the deans a spreadsheet on July 30, 2026 listing each Fall 2026 section without a selection, with the share missing by department. That is the technology and tracking part of the process 1.2-ins asks for. Follett runs the tracking, and the record holds one term of it.";
