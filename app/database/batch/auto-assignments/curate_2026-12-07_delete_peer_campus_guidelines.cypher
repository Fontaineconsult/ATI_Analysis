// curate_2026-12-07_delete_peer_campus_guidelines.cypher
//
// Deletes two Guideline nodes that record another campus's practice. A Guideline is a
// governance type, and neither item binds our campuses. The user chose deletion over a
// move to IntellectualSource on 2026-12-07 ("delete both").
//
// DELETED
//   Guideline 8e7cdb11115345389ebec113f09d2eb2
//     "CSU Bakersfield, Procurement of Accessible ICT training (2021)"
//     Held 5,305 characters of raw_text extracted from the training deck PDF. That text
//     leaves the graph with the node.
//   Guideline 126767fedccc4e2da89c0a002cc4f144
//     "CSU Channel Islands, IT Procurement Impact Assessment Scoring"
//
// EDGES THAT GO WITH THEM
//   principle:severity-from-task-impact -[derives_from, design_choice]-> Bakersfield
//     provision "Accessibility Risk Assessment, Impact"
//   principle:prioritization-by-impact  -[derives_from, design_choice]-> Bakersfield
//     provision "Accessibility Risk Assessment, Probability"
//   principle:prioritization-by-impact  -[derives_from, mandate]-> Channel Islands
//     provision "About Your Product Score"
//   Channel Islands -[is_sourced_from]-> Webpage
//     https://www.csuci.edu/office-departments/ati/sla/impact-assessment-scoring.html
//
// LEFT IN PLACE
//   The Channel Islands Webpage (1,490 characters of raw_text). Nothing points at it after
//   this file runs. The user decides whether it goes too.
//
// NOT REVERSIBLE by re-running anything. To restore, recreate the nodes from this header.

MATCH (g:Guideline {unique_id: "8e7cdb11115345389ebec113f09d2eb2"})
WHERE g.title = "CSU Bakersfield, Procurement of Accessible ICT training (2021)"
DETACH DELETE g;

MATCH (g:Guideline {unique_id: "126767fedccc4e2da89c0a002cc4f144"})
WHERE g.title = "CSU Channel Islands, IT Procurement Impact Assessment Scoring"
DETACH DELETE g;
