// =====================================================================================
// curate_2026_12_01_csueb_4_3_ins_defined.cypher
// Date: 2026-12-01
//
// WHY
// Daniel Fontaine lowered 2025-2026-4.3-ins-csueb from Established to Defined while
// filling the CSU report. The Established grade rested on two things: the ScreenSteps
// faculty guides and the position description of Zach Oshri, the ATI Coordinator. The
// guides are public and printable. No copy of the position description is on file, so
// the Position element has no artifact a reviewer can upload. Testimony and a role
// record never hold a grade at Established.
//
// The status change is guarded to the recorded level and carries a Note. The summary
// keeps the practice description and rewrites the closing reason.
// =====================================================================================

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.3-ins-csueb"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (2025-2026-4.3-ins-csueb, 2026-12-01)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-12-01"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined (Daniel Fontaine, 2026-12-01). The ScreenSteps faculty guides document the procedures. The Established grade also rested on the position description of Zach Oshri, the ATI Coordinator, and no copy of that position description is on file. Without it, no artifact shows that the work is formally assigned."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.3-ins-csueb"})
SET y.admin_review_description = "CSU East Bay runs one documented practice for making Canvas course content accessible. 24-25 CIC 47 tells instructors to design their courses to current WCAG standards. The Committee on Instruction and Curriculum and the Faculty Affairs Committee approved CIC 47 in 2025, and no presidential approval is on record. Online Campus turns that requirement into a two-year readiness program with dated phases. The program gives faculty a course materials checklist for 2025-26 and a workshop series each term. Faculty follow the ScreenSteps guide library, Online Campus's step-by-step instructions, to run UDOIT, the Canvas accessibility checker, and fix the errors UDOIT finds. When faculty cannot fix their own content, an Online Campus student assistant remediates the content in the live course or returns remediated files. During 2025-26 faculty turned on Verbit captioning for their course video by following an Online Campus guide. Since summer 2026 a nightly Online Campus service turns captioning on for every new Canvas course shell. Accessibility Services publishes the term deadlines faculty work to. The Office of Faculty Development teaches the same material at Back to the Bay each August.\n\nAn evidence review on October 27, 2026 recorded that running the program is part of the position description of Zach Oshri, the ATI Coordinator. No copy of that position description is on file, and no position description on file assigns program tasks to the other staff who contribute. The status for 2025-2026 is Defined because faculty follow one documented set of guidelines and procedures, but no position description on file assigns the work.";
