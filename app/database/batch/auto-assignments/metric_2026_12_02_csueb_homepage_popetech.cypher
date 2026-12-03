// CSU East Bay homepage Pope Tech WAVE result, recorded as a Metric on CSUEB Pope Tech Scan Metrics.
// Same shape as app/services/pope_tech_integration/emit_cypher.py statement(): MERGE on composite_key,
// unique_id in the app format, measured_in_year, has_metric with year inclusion props.
MATCH (t:Tracking {unique_id: '637ae857be124845b6ce9e14897bfc06'})
MATCH (ay:AcademicYear {name: '2025-2026'})
MERGE (m:Metric {composite_key: '2025-2026_popetech_csueb_homepage_2026-12-01'})
  ON CREATE SET
    m.unique_id = replace(randomUUID(), '-', ''),
    m.name = 'Pope Tech WAVE errors, homepage (csueb)',
    m.metric_type = 'tabular',
    m.description = 'Pope Tech WAVE scan of the CSU East Bay homepage, https://www.csueastbay.edu/, on 2026-12-01. The value is the WAVE error count on the page, contrast included: 17 errors. 13 are very low contrast. The other 4 are links to inaccessible PDFs: Viewbook of Colleges, Annual Security Report, Campus Safety Plan, Notice of Non-Discrimination and Retaliation Prohibition. The page has 121 alerts, which need human review and are not failures. The homepage does not pass automated testing. The stored JSON holds the error and alert types.',
    m.single_value = '17',
    m.value_dict = '{"schema": "popetech-page-scan/1", "org": {"slug": "california-state-university-east-bay", "campus": "csueb"}, "page": {"full_url": "https://www.csueastbay.edu/", "title": "California State University, East Bay | CSUEB", "website": "CSUEB (https://www.csueastbay.edu)", "website_public_id": "442f7fc2-76a7-4f69-8fc2-404b3e7fa0f7", "page_public_id": "9159e7b4-fd63-48b4-9ece-011550ee748f", "website_scan_id": "f7abb83b-d96a-4175-86f5-f5fae0a8d995", "page_scan_id": "b5987bb9-b13b-442d-9f8b-15f3bce46a01"}, "as_of": "2026-12-01", "source": {"tool": "pope-tech", "engine": "WAVE", "endpoint": "/organizations/california-state-university-east-bay/scans/{scan}/pages/{page_scan}", "retrieved_at": "2026-12-02"}, "passes_automated": false, "errors": {"incl_contrast": 17, "excl_contrast": 4, "contrast": 13, "types": [{"key": "very_low_contrast", "name": "Very low contrast", "count": 13, "category": "contrast"}, {"key": "link_to_pdf_with_errors", "name": "Link to PDF with errors", "count": 3, "category": "linked_documents", "documents": ["Viewbook of Colleges", "Annual Security Report", "Campus Safety Plan"]}, {"key": "link_to_untagged_pdf", "name": "Link to untagged PDF", "count": 1, "category": "linked_documents", "documents": ["Notice of Non-Discrimination and Retaliation Prohibition"]}]}, "alerts": {"total": 121, "types": [{"key": "redundant_link", "name": "Redundant link", "count": 97}, {"key": "a_nearby_image_has_the_same_alternative_text", "name": "A nearby image has the same alternative text", "count": 17}, {"key": "long_alternative_text", "name": "Long alternative text", "count": 4}, {"key": "youtube_video_not_found", "name": "YouTube video not found", "count": 2}, {"key": "suspicious_alternative_text", "name": "Suspicious alternative text", "count": 1}]}}',
    m.value_schema = 'popetech-page-scan/1',
    m.measured_on = date('2026-12-01'),
    m.include_in_report = true
MERGE (m)-[:measured_in_year]->(ay)
MERGE (t)-[r:has_metric]->(m)
  ON CREATE SET
    r.included_in_years = ['2025-2026'],
    r.excluded_from_years = [],
    r.added_date = date(),
    r.modified_date = date();
