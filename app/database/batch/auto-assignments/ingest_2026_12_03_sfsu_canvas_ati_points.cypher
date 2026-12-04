// SF State Canvas ATI points: the snapshot received on 2026-12-03.
// Decision by Daniel Fontaine on 2026-12-03: add the figures to the Tracking
// "SFSU Canvas ATI Points (UDOIT)". The Tracking holds one Metric per snapshot.
// Twin of add_metric (queries/documentation/create.py) plus the has_metric edge that
// assign_documentation_to_implementation writes. Same shape as the 2026-10-23 Metric in
// ingest_2026_10_26_sfsu_ins_end_of_year_checkin.cypher.
//
// Source: a screenshot of the Academic Technology spreadsheet (chris2.png), supplied by
// Daniel Fontaine on 2026-12-03. The sheet does not date its summary box. The summary
// (463,596 remaining) is later than the last weekly row (2026-11-27, 542,286), so
// measured_on is the date the screenshot was received.
MATCH (t:Tracking {unique_id: "ee1bfeab13534189abc416257d6964bb"})
MATCH (ay:AcademicYear {name: "2025-2026"})
MERGE (m:Metric {composite_key: "2025-2026_canvas_ati_points_sfsu_2026-12-03"})
ON CREATE SET m.unique_id = replace(randomUUID(), "-", ""),
  m.name = "Canvas ATI points remaining (sfsu)",
  m.metric_type = "tabular",
  m.measured_on = date("2026-12-03"),
  m.single_value = "463596",
  m.include_in_report = true,
  m.description = "ATI points remaining across 2,463 fall 2026 SF State Canvas courses, from a screenshot of the Academic Technology sheet received on 2026-12-03. The summary shows 463,596 points remaining of 2,222,709 starting points, with 1,759,113 removed (79.1%). The average UDOIT score rose from 74.4% to 86.4%. The weekly table ends on 2026-11-27 at 542,286 points remaining, so the summary is later than the last weekly row. The sheet does not date the summary. The week ending 2026-11-27 removed 657,719 points, the largest weekly drop in the series. The sheet now gives 2,222,709 as the starting total and in the first five weekly rows. The 2026-10-23 snapshot recorded 2,217,494 as the starting total and 2,223,422 in those rows.",
  m.value_dict = '{"schema": "canvas-ati-points/1", "campus": "sfsu", "term": "FA26", "as_of": "2026-12-03", "source": "Academic Technology spreadsheet, screenshot supplied 2026-12-03 by D. Fontaine", "formula": "ATI points = (# of students in class) * (100 - UDOIT score)", "courses": 2463, "starting_points": 2222709, "points_removed": 1759113, "points_remaining": 463596, "percent_completed": 79.1, "starting_avg_score": 74.4, "current_avg_score": 86.4, "weekly_points_remaining": [{"date": "2026-08-28", "points": 2222709, "removed": 0}, {"date": "2026-09-04", "points": 2222709, "removed": 0}, {"date": "2026-09-11", "points": 2222709, "removed": 0}, {"date": "2026-09-18", "points": 2222709, "removed": 0}, {"date": "2026-09-25", "points": 2222709, "removed": 0}, {"date": "2026-10-02", "points": 2198874, "removed": 23835}, {"date": "2026-10-09", "points": 2009183, "removed": 189691}, {"date": "2026-10-16", "points": 1879468, "removed": 129715}, {"date": "2026-10-23", "points": 1741003, "removed": 138465}, {"date": "2026-10-30", "points": 1551122, "removed": 189881}, {"date": "2026-11-06", "points": 1441683, "removed": 109439}, {"date": "2026-11-13", "points": 1392067, "removed": 49616}, {"date": "2026-11-20", "points": 1200005, "removed": 192062}, {"date": "2026-11-27", "points": 542286, "removed": 657719}]}'
MERGE (m)-[:measured_in_year]->(ay)
MERGE (t)-[r:has_metric]->(m)
ON CREATE SET r.included_in_years = ["2025-2026"], r.excluded_from_years = [],
  r.added_date = date("2026-12-03"), r.modified_date = date("2026-12-03");
