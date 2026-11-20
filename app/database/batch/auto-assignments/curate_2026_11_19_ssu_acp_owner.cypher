// curate_2026_11_19_ssu_acp_owner.cypher
//
// Why: the 2026-11-19 SSU CTET document ingest found the Accessible Content Partnership
// (ACP) Service with no owned_by and no accountable_community. The user named John Lynch,
// CTET director, as owner and Academic Technology as the accountable community "for now".
// John Lynch is a member of Academic Technology, which is signal 1
// (principle:closest-to-capacity, since CTET runs the remediation behind the ACP).
//
// Deliberately not done: no change to the ACP's evidence links or description. The guard
// leaves any community someone sets before this runs in place.

MATCH (i:Service {unique_id: "3c2b3f404fea4fd7b22bd5b90e8fd368"})
MATCH (john:Person {unique_id: "5f41e9f05b434253b839ffd4a0129c3c"})
MERGE (i)-[:owned_by]->(john);

MATCH (i:Service {unique_id: "3c2b3f404fea4fd7b22bd5b90e8fd368"})
MATCH (c:CommunityOfPractice {name: "Academic Technology"})
WHERE NOT (i)-[:accountable_community]->()
MERGE (i)-[:accountable_community]->(c);
