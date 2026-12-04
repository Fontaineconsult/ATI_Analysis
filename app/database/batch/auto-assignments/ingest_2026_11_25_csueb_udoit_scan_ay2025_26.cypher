// ingest_2026_11_25_csueb_udoit_scan_ay2025_26.cypher
//
// Source: CSUEB_UDOIT_Scan_AY2025-26(Summary).csv, UDOIT (Cidi Labs) admin data for all
// CSU East Bay Canvas sub-accounts, pulled 2026-11-25 after a second full rescan of every
// AY 2025-26 course. Three tables: by term, by college, and coverage against Canvas.
// No MeetingMinutes, so nothing is stamped ontology_ingested.
//
// Year: 2025-2026. Fall 2025, Spring 2026 and Summer 2026 are all AY 2025-26 terms.
//
// Target: the existing CSUEB Tracking "Instructional Materials Remediation Dashboard"
// (61a432ee), Online Campus's nightly UDOIT scorecard, owned by Zach Oshri. It already
// evidences 6.7-ins and 6.8-ins for 2025-2026 and had no Metrics. The Metric follows the
// SSU Canvas UDOIT Issue Counts pattern (ingest_2026_11_19_ssu_ctet_documents.cypher):
// one Metric on the Tracking via has_metric, measured_in_year, created_by.
//
// Arithmetic checks (run 2026-11-25): every term row and every college row sums to the
// Total row in all eleven count columns. The 83.7 average is the course-weighted mean of
// the term averages (83.71). Errors plus suggestions = 325,634 issues. Content fixed plus
// content resolved = 7,334. "Courses scanned" counts course sections per term, so a course
// taught in two terms counts twice.
//
// Coverage caveat: UDOIT shows 5,386 courses against 5,380 Canvas courses, because courses
// were added after the Canvas count. 4,646 of the Canvas courses had students.
//
// Deliberately not done: no new Tracking, no evidence edges (both exist), no owner or
// community change, no Document for the CSV: the CSV content lives in the Metric (user
// decision 2026-11-25). single_value is the average score; no cross-campus standard yet.

// ---------------------------------------------------------------- metric
MATCH (t:Tracking {unique_id: "61a432eed0524761924555edcce79884"})
MATCH (ay:AcademicYear {name: "2025-2026"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (m:Metric {composite_key: "2025-2026_canvas_udoit_scan_csueb_2026-11-25"})
ON CREATE SET m.unique_id = replace(randomUUID(), "-", ""),
  m.name = "Canvas UDOIT scan, AY 2025-26 (csueb)",
  m.metric_type = "tabular",
  m.measured_on = date("2026-11-25"),
  m.single_value = "83.7",
  m.include_in_report = true,
  m.file_path = "",
  m.description = "UDOIT scanned 5,386 CSU East Bay Canvas course sections across Fall 2025, Spring 2026 and Summer 2026, with an average UDOIT score of 83.7 percent. The scan found 127,370 errors and 198,264 suggestions, and 1,444 course sections had no errors. UDOIT records 4,987 content items fixed, 2,347 resolved, and 1,674 of 169,292 files reviewed. The source does not say who did the fixing. The average score rose from 81.6 percent in Fall 2025 to 84.2 percent in Spring 2026 and 91.5 percent in Summer 2026. Summer had 517 course sections, so its score does not compare directly with the regular terms. College averages run from 79.8 percent in the College of Science to 90.5 percent in Continuing and International Education. The counts come from a second full UDOIT rescan, pulled 2026-11-25.",
  m.value_dict = '{"schema": "canvas-udoit-scan-summary/1", "campus": "csueb", "academic_year": "2025-2026", "terms": ["FA25", "SP26", "SU26"], "as_of": "2026-11-25", "source": "UDOIT (Cidi Labs) admin data, all Canvas sub-accounts, after a second full rescan of every AY 2025-26 course", "courses": 5386, "students": 127223, "errors": 127370, "suggestions": 198264, "issues_total": 325634, "content_scanned": 577688, "content_fixed": 4987, "content_resolved": 2347, "issues_fixed_or_resolved": 7334, "total_files": 169292, "files_reviewed": 1674, "file_issues": 165925, "courses_zero_errors": 1444, "avg_score": 83.7, "by_term": [{"term": "FA25", "courses": 2465, "students": 58942, "errors": 45726, "suggestions": 70611, "content_scanned": 280161, "content_fixed": 787, "content_resolved": 606, "files_scanned": 84628, "files_reviewed": 369, "file_issues": 82287, "courses_zero_errors": 433, "avg_score": 81.6}, {"term": "SP26", "courses": 2404, "students": 57341, "errors": 73167, "suggestions": 115078, "content_scanned": 265475, "content_fixed": 4174, "content_resolved": 1738, "files_scanned": 76547, "files_reviewed": 1195, "file_issues": 75566, "courses_zero_errors": 689, "avg_score": 84.2}, {"term": "SU26", "courses": 517, "students": 10940, "errors": 8477, "suggestions": 12575, "content_scanned": 32052, "content_fixed": 26, "content_resolved": 3, "files_scanned": 8117, "files_reviewed": 110, "file_issues": 8072, "courses_zero_errors": 322, "avg_score": 91.5}], "by_college": [{"college": "All University", "courses": 25, "students": 625, "errors": 543, "suggestions": 661, "content_scanned": 2596, "content_fixed": 6, "content_resolved": 5, "files_scanned": 478, "files_reviewed": 0, "file_issues": 445, "courses_zero_errors": 7, "avg_score": 87.7}, {"college": "College of Letters, Arts and Social Sciences", "courses": 1346, "students": 34759, "errors": 41119, "suggestions": 69250, "content_scanned": 178664, "content_fixed": 677, "content_resolved": 339, "files_scanned": 42116, "files_reviewed": 278, "file_issues": 43944, "courses_zero_errors": 246, "avg_score": 80.9}, {"college": "College of Business and Economics", "courses": 390, "students": 15270, "errors": 15704, "suggestions": 18814, "content_scanned": 65064, "content_fixed": 1080, "content_resolved": 341, "files_scanned": 19866, "files_reviewed": 259, "file_issues": 14748, "courses_zero_errors": 70, "avg_score": 81.0}, {"college": "College of Education", "courses": 677, "students": 11613, "errors": 18576, "suggestions": 29490, "content_scanned": 75642, "content_fixed": 61, "content_resolved": 80, "files_scanned": 21234, "files_reviewed": 40, "file_issues": 21643, "courses_zero_errors": 199, "avg_score": 84.9}, {"college": "College of Science", "courses": 1498, "students": 32679, "errors": 30810, "suggestions": 46499, "content_scanned": 152967, "content_fixed": 2885, "content_resolved": 1405, "files_scanned": 59691, "files_reviewed": 919, "file_issues": 63367, "courses_zero_errors": 173, "avg_score": 79.8}, {"college": "Division of Continuing and International Education", "courses": 1450, "students": 32277, "errors": 20618, "suggestions": 33550, "content_scanned": 102755, "content_fixed": 278, "content_resolved": 177, "files_scanned": 25907, "files_reviewed": 178, "file_issues": 21778, "courses_zero_errors": 749, "avg_score": 90.5}], "coverage": {"canvas_courses": 5380, "canvas_courses_with_students": 4646, "udoit_courses": 5386, "note": "UDOIT can exceed the Canvas count where courses were added after the Canvas API pull on 2026-11-25."}}'
MERGE (m)-[:measured_in_year]->(ay)
MERGE (m)-[:created_by]->(daniel)
MERGE (t)-[r:has_metric]->(m)
ON CREATE SET r.included_in_years = ["2025-2026"], r.excluded_from_years = [],
  r.added_date = date("2026-11-25"), r.modified_date = date("2026-11-25");
