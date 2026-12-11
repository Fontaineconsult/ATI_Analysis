// The template the report is laid out on: the one the document names, or the best fit when it names none.
MATCH (r:Report)
OPTIONAL MATCH (r)-[:DECLARES_TEMPLATE]->(declared:Template)
OPTIONAL MATCH (r)-[:MATCHES_TEMPLATE]->(matched:Template)
WITH r, declared, matched, coalesce(declared, matched) AS e
RETURN e.id AS template, e.code AS edition, e.name AS edition_name, e.template_version AS version,
       declared.id AS declared_template, matched.id AS matched_template,
       r.edition_text AS printed_edition, r.template_version_text AS printed_version,
       r.read_status AS status, r.source_file AS source_file
