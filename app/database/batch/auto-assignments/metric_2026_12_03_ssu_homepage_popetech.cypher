// Sonoma State homepage Pope Tech WAVE result, recorded as a Metric on SSU Pope Tech Scan Metrics.
// Same shape as metric_2026_12_02_csueb_homepage_popetech.cypher and
// app/services/pope_tech_integration/emit_cypher.py statement(): MERGE on composite_key,
// unique_id in the app format, measured_in_year, has_metric with year inclusion props.
// Source: ptq raw GET /organizations/sonoma-state-university/scans/784283a0-f018-4519-87e4-9466b63fcea5/pages,
// the website scan of www.sonoma.edu that ran 2026-12-01, retrieved 2026-12-03.
MATCH (t:Tracking {unique_id: '69ecb8c385bd49a5a2cac6a4fea5573e'})
MATCH (ay:AcademicYear {name: '2025-2026'})
MERGE (m:Metric {composite_key: '2025-2026_popetech_ssu_homepage_2026-12-01'})
  ON CREATE SET
    m.unique_id = replace(randomUUID(), '-', ''),
    m.name = 'Pope Tech WAVE errors, homepage (ssu)',
    m.metric_type = 'tabular',
    m.description = 'Pope Tech WAVE scan of the Sonoma State homepage, https://www.sonoma.edu/, on 2026-12-01. The value is the WAVE error count on the page, contrast included: 0 errors. The page has 14 alerts, which need human review and are not failures: 4 redundant links, 4 possible headings, 3 redundant title text, 2 noscript elements and 1 HTML5 video or audio. The homepage passes automated testing. The same scan covered 68 pages of www.sonoma.edu and found 6 errors on other pages: 3 links to untagged PDFs and 3 very low contrast. The stored JSON holds the alert types.',
    m.single_value = '0',
    m.value_dict = '{"schema": "popetech-page-scan/1", "org": {"slug": "sonoma-state-university", "campus": "ssu"}, "page": {"full_url": "https://www.sonoma.edu/", "title": "Sonoma State University at Sonoma State University", "website": "www.sonoma.edu (https://www.sonoma.edu)", "website_public_id": "cbda8681-b467-46b4-a141-62e93fcc7878", "page_public_id": "e34f8eca-4700-4a1b-b9ed-3bfc3d343027", "website_scan_id": "784283a0-f018-4519-87e4-9466b63fcea5", "page_scan_id": "e224c231-680e-46e6-ae5a-758120d07d0b"}, "as_of": "2026-12-01", "source": {"tool": "pope-tech", "engine": "WAVE", "endpoint": "/organizations/sonoma-state-university/scans/{scan}/pages", "retrieved_at": "2026-12-03"}, "passes_automated": true, "errors": {"incl_contrast": 0, "excl_contrast": 0, "contrast": 0, "types": []}, "alerts": {"total": 14, "types": [{"key": "redundant_link", "name": "Redundant link", "count": 4}, {"key": "possible_heading", "name": "Possible heading", "count": 4}, {"key": "redundant_title_text", "name": "Redundant title text", "count": 3}, {"key": "noscript_element", "name": "Noscript element", "count": 2}, {"key": "html5_video_or_audio", "name": "HTML5 video or audio", "count": 1}]}, "website_scan": {"pages_scanned": 68, "errors": 6, "types": [{"key": "link_to_untagged_pdf", "name": "Link to untagged PDF", "count": 3, "pages": 2}, {"key": "very_low_contrast", "name": "Very low contrast", "count": 3, "pages": 1}]}}',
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
