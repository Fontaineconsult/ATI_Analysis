// ingest_2026_11_16_sfsu_ins_final_evidence_review.cypher
//
// Source: MeetingMinutes "Instructional Materials Final Evidence Review"
//         unique_id 02e7e635246b40999b1748d7fd9a9895, meeting_date 2026-11-16,
//         minutes_under_plan -> 2025-2026-sfsu-ins. Prepped by InterviewGuide
//         "SFSU Academic Technology and Faculty Development, Evidence Summary accuracy
//         review" (resulted_in already wired).
// Ingested by: Daniel Fontaine. Manifest approved 2026-11-16 with corrections.
//
// Identity resolutions:
//   "Ray Chaudhuri" -> Ray Choudhury (7533ac7d...), Accessible Technologist, SFSU.
//   "Dallas Maria Stockton" -> Dalice Mariah Stogden (35f42979...), Accessible
//   Technologist II, SFSU. Both are real and already in the graph: the minutes
//   misspelled them, so the "possible hallucination" flag is resolved with no write.
//   DPRC director is Christina Darleen Passmore. Daniel Fontaine does not lead the DPRC.
//   "Angie Betty/Petty" -> Angie Petty (3c31eeee...), inactive, left about 18 months ago.
//
// Already fixed live in the meeting (no write): LMS Promotional Materials co-owned by
// Academic Technology and Faculty Development, its dead Canvas support page flagged
// no_longer_exists; JEDI PIE II renamed.
//
// Judgment calls (user decisions applied):
//   Angie Petty removed from the 2025-2026 reporting year: her three implements edges
//   (5.14, 6.4, 8.12-ins-sfsu) deleted and her name removed from the 5.14-ins-sfsu
//   Evidence Summary. Earlier-year implements edges are historical and kept. The SFSU
//   ATI Committee Charter page raw_text names her and is quoted source text, not edited.
//   5.14-ins-sfsu has no other implementer and now reads as unowned.
//   Ash Klein: CPaGE department already set; added to the Academic Technology CoP.
//   No Note on 4.1-ins-sfsu: the dead Canvas page is already flagged no_longer_exists,
//   so a Note would restate the flag. The Note from the first run is deleted below.
//   Down-routed: DesignPLUS one-pager (existing 6.5 Recommendation covers it), AT/CEETL
//   content separation (curation task), system walkthrough, hosting, deadlines, access.

// ---------------------------------------------------------------- attendance
MATCH (mm:MeetingMinutes {unique_id: "02e7e635246b40999b1748d7fd9a9895"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (daniel)-[:participated_in]->(mm);

// ---------------------------------------------------------------- Angie Petty out of 2025-2026
MATCH (angie:Person {unique_id: "3c31eeee-6893-4c65-b438-028962b60cb9"})-[r:implements]->(y:YearSuccessEvidence)
WHERE y.year_identifier IN ["2025-2026-5.14-ins-sfsu", "2025-2026-6.4-ins-sfsu", "2025-2026-8.12-ins-sfsu"]
DELETE r;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.14-ins-sfsu"})
WHERE y.admin_review_description CONTAINS "Angie Petty implements. "
SET y.admin_review_description = replace(y.admin_review_description, "Angie Petty implements. ", "");

// ---------------------------------------------------------------- Ash Klein community
MATCH (ash:Person {unique_id: "75b7e10186fc48b4a820ee09908c337e"})
MATCH (cop:CommunityOfPractice {unique_id: "072985b5c7a245f4af5a8aa72068d9e0"})
MERGE (ash)-[m:member_of_community]->(cop)
ON CREATE SET m.added_date = date("2026-11-16"),
              m.note = "CPaGE Info Tech Consultant. Owns the CPaGE Canvas accessibility processes and job aids.";

// ---------------------------------------------------------------- remove the 4.1 note from the first run
MATCH (n:Note {name: "canvas-support-page-lost-nov-2026-yse:2025-2026-4.1-ins-sfsu-6a1d9e52"})
DETACH DELETE n;

// ---------------------------------------------------------------- notes (YSE + minutes + implementation)
UNWIND [
  {name: "jedi-pie-ii-rebuild-nov-2026-yse:2025-2026-8.12-ins-sfsu-b07c3f18", yse: "2025-2026-8.12-ins-sfsu", impl: "6d71107d0f0d410199999a222dcb2528",
   content: "Anoshua Chaudhuri reported that the original JEDI PIE, hosted in iLearn, is no longer supported and exists nowhere. JEDI PIE II is a rebuild."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.yse})
MATCH (mm:MeetingMinutes {unique_id: "02e7e635246b40999b1748d7fd9a9895"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MATCH (i {unique_id: row.impl})
MERGE (n:Note {name: row.name})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""), n.content = row.content, n.date_created = date("2026-11-16"), n.include_in_report = false, n.depreciated = false
MERGE (y)-[:has_note]->(n)
MERGE (mm)-[:has_note]->(n)
MERGE (n)-[:created_by]->(daniel)
MERGE (i)-[d:is_documented_by]->(n)
ON CREATE SET d.added_date = date("2026-11-16"), d.modified_date = date("2026-11-16"),
              d.included_in_years = [], d.excluded_from_years = ["2025-2026"];

// ---------------------------------------------------------------- stamp
MATCH (mm:MeetingMinutes {unique_id: "02e7e635246b40999b1748d7fd9a9895"})
SET mm.ontology_ingested = true, mm.ontology_ingest_date = date("2026-11-16"),
  mm.ontology_ingest_note = "1 participant added (Daniel Fontaine), Angie Petty removed from 2025-2026 (3 implements edges deleted, name removed from the 5.14-ins-sfsu Evidence Summary), Ash Klein added to the Academic Technology CoP, 1 note on an implementation (JEDI PIE II rebuild); no note on 4.1 because the dead page is already flagged, 0 of 4 open SFSU ins queries settled. Ray Choudhury and Dalice Mariah Stogden confirmed real (names misspelled in the minutes).";
