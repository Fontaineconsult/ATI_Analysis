// The front page of the report as recorded: the heading lines, the labelled fields and which labels were printed.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:ISSUED_BY]->(v:ProductOwner)
OPTIONAL MATCH (r)-[:DESCRIBES]->(p:ProductName)
OPTIONAL MATCH (r)-[:DISCLOSES]->(t:EvaluationMethods)
RETURN r.title AS title, r.edition_text AS edition_text, r.template_version_text AS template_version_text,
       r.name_of_product_version AS name_of_product_version, r.report_date_text AS report_date_text,
       p.description AS product_description, r.contact_information AS contact_information, r.notes AS notes,
       t.printed_text AS evaluation_methods, r.legal_disclaimer AS legal_disclaimer,
       r.labels_found AS labels_found, v.name AS vendor_name, p.name AS product_name
