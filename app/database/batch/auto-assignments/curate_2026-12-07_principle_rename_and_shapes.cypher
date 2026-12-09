// curate_2026-12-07_principle_rename_and_shapes.cypher
//
// 1. Renames one principle written earlier the same day. The user found the handle
//    "principle:liability-without-intent-damages-with" unreadable on first reading.
//    New handle and name state the point directly. The texts and grounding edges stay.
//    principles_2026-12-07_cause_fault_routes.cypher was edited to the new handle and name
//    so that a re-run of that file does not recreate the old node.
//
// 2. Writes six shapes edges for the cause-and-fault principles, approved by the user on
//    2026-12-07. Twin of attach_shape (queries/principles/update.py), with the basis and
//    added_date properties the existing shapes edges carry.
//
// HELD BACK
//   - principle:route-follows-the-remedy -> field:Case.authority. The link is one step
//     removed from the principle, and the user did not approve it.
//   - principle:intent-decides-damages-not-liability shapes nothing. No ontology element
//     records intent.
//   - The ontology has no element for a grievance, an agency complaint or a suit, which is
//     the element principle:route-follows-the-remedy would shape.

MATCH (p:Principle {handle: "principle:liability-without-intent-damages-with"})
SET p.handle = "principle:intent-decides-damages-not-liability",
    p.name = "Intent decides damages, not liability";

MATCH (p:Principle {handle: "principle:claim-belongs-to-a-person"})
MATCH (d:UniversalDescriptor {descriptor_handle: "field:TAAP.affected_user_groups"})
MERGE (p)-[s:shapes]->(d)
ON CREATE SET s.added_date = date('2026-12-07'),
              s.basis = "A barrier is recorded against the people it affects, because the claim belongs to them";

MATCH (p:Principle {handle: "principle:two-theories-practice-or-person"})
MATCH (d:UniversalDescriptor {descriptor_handle: "node_type:Process"})
MERGE (p)-[s:shapes]->(d)
ON CREATE SET s.added_date = date('2026-12-07'),
              s.basis = "A repeatable practice is what the disparate impact theory tests";

MATCH (p:Principle {handle: "principle:two-theories-practice-or-person"})
MATCH (d:UniversalDescriptor {descriptor_handle: "node_type:Service"})
MERGE (p)-[s:shapes]->(d)
ON CREATE SET s.added_date = date('2026-12-07'),
              s.basis = "An accommodation service is what the failure to accommodate theory tests";

MATCH (p:Principle {handle: "principle:nonconformance-shifts-the-burden"})
MATCH (d:UniversalDescriptor {descriptor_handle: "field:TAAP.requirements_met"})
MERGE (p)-[s:shapes]->(d)
ON CREATE SET s.added_date = date('2026-12-07'),
              s.basis = "The checklist is the campus's record that an alternative gives equivalent access, which is the showing the campus must make";

MATCH (p:Principle {handle: "principle:disregarding-a-known-barrier-is-fault"})
MATCH (d:UniversalDescriptor {descriptor_handle: "field:TAAP.known_barriers"})
MERGE (p)-[s:shapes]->(d)
ON CREATE SET s.added_date = date('2026-12-07'),
              s.basis = "A recorded barrier establishes knowledge, and the plan around it is the recorded response";

MATCH (p:Principle {handle: "principle:disregarding-a-known-barrier-is-fault"})
MATCH (d:UniversalDescriptor {descriptor_handle: "node_type:Concern"})
MERGE (p)-[s:shapes]->(d)
ON CREATE SET s.added_date = date('2026-12-07'),
              s.basis = "A Concern is a known problem with no path to resolution, which is the state the principle warns about";
