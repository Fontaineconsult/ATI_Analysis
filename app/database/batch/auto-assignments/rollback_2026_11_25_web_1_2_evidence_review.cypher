// rollback_2026_11_25_web_1_2_evidence_review.cypher
// Reverses curate_2026_11_25_web_1_2_evidence_review.cypher. The two YSEs had no summary text and
// status Not Started before that file ran, so there is no previous text to restore.
// To also reverse curate_2026_11_25_web_1_2_reinstate_2025_2026.cypher, run section 3.

// 1. Evidence, recommendation and note edges added by the review
MATCH (i:Service)-[e:is_evidence_for]->(y:YearSuccessEvidence)
WHERE y.year_identifier IN ["2025-2026-1.2-web-ssu", "2025-2026-1.2-web-csueb"]
  AND i.unique_id IN ["377dacb9fef54ee79f4d3f23892705c1", "56c7610ae5c14becb4bcac7969ea1f3d"]
DELETE e;
MATCH (y:YearSuccessEvidence)-[r:has_recommendation|has_note]->(x)
WHERE y.year_identifier IN ["2025-2026-1.2-web-ssu", "2025-2026-1.2-web-csueb", "2025-2026-1.2-web-sfsu"]
  AND x.unique_id IN ["c532022b9b224d118d2840cfa130be8c", "2271d7bf501d4bab87f61b999198b52e",
                      "3e62670fb81b42108747af0e61705805", "c23a5ccd70354c71947403cee37a4487",
                      "7cb1c49868254005a239f5c54d8f522b", "f2d61e4ec4b64f67abe44609eb1fd9ee",
                      "bcb300158bbe4ca98414cd32fd4379f6"]
DELETE r;

// 2. Status and summary
UNWIND ["2025-2026-1.2-web-ssu", "2025-2026-1.2-web-csueb"] AS yid
MATCH (y:YearSuccessEvidence {year_identifier: yid})-[old:status_is]->()
MATCH (ns:StatusLevel {status_level: "Not Started"})
DELETE old
MERGE (y)-[:status_is]->(ns)
REMOVE y.admin_review_description;

// 3. Reinstatement (stubs and year gate). Run only to undo the reinstate file as well.
// MATCH (y:YearSuccessEvidence) WHERE y.year_identifier IN ["2025-2026-1.2-web-ssu", "2025-2026-1.2-web-csueb"] DETACH DELETE y;
// MATCH (si:SuccessIndicator {composite_key: "1.2-web"}) SET si.introduced_in_year = "2026-2027";
