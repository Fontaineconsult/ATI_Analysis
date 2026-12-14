// The front page of the report as recorded: the heading lines, the labelled fields and which labels were printed.
// Also how the edition is printed, the product version, who evaluated the product, and what the row check found.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:ISSUED_BY]->(v:ProductOwner)
OPTIONAL MATCH (r)-[:EVALUATED_BY]->(a:Evaluator)
OPTIONAL MATCH (r)-[:DESCRIBES]->(p:ProductName)
OPTIONAL MATCH (r)-[:DISCLOSES]->(t:EvaluationMethods)
RETURN r.title AS title, r.edition_text AS edition_text, r.template_version_text AS template_version_text,
       r.name_of_product_version AS name_of_product_version, r.report_date_text AS report_date_text,
       p.description AS product_description, r.contact_information AS contact_information, r.notes AS notes,
       t.printed_text AS evaluation_methods, r.legal_disclaimer AS legal_disclaimer,
       r.labels_found AS labels_found, v.name AS vendor_name, p.name AS product_name,
       r.edition_printed_as AS edition_printed_as, r.edition_sentence AS edition_sentence, r.edition_page AS edition_page,
       r.product_version AS product_version, r.authorship AS authorship, a.name AS evaluator_name,
       r.text_characters AS text_characters, r.text_sha256 AS text_sha256, r.page_count AS page_count,
       size(coalesce(r.rows_in_text, [])) AS rows_in_text, r.rows_in_text IS NOT NULL AS rows_checked,
       coalesce(r.finish_refusals, 0) AS finish_refusals, coalesce(r.rows_dismissed, []) AS rows_dismissed
