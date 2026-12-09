// The template the report is laid out on: the skeleton's edition and version, and what the document itself names.
MATCH (r:Report)-[:EXPECTS_EDITION]->(e:Edition)
OPTIONAL MATCH (r)-[u:USES_EDITION]->(:Edition)
RETURN e.code AS edition, e.name AS edition_name, e.template_version AS version,
       r.edition_text AS printed_edition, r.template_version_text AS printed_version,
       u IS NOT NULL AS document_names_this_template, r.parse_status AS status, r.source_file AS source_file
