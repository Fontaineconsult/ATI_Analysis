// Each combination the document says the product was tested in, in document order, split into its parts.
// A part the document does not print for a combination is null. A part with no name is a product outside the schema's list.
// 'relation' says whether the document tested in the combination, lists the part alone, recommends it or designs for it.
MATCH (:Report)-[:DISCLOSES]->(:EvaluationMethods)-[:TESTED_IN]->(c:TestConfiguration)
OPTIONAL MATCH (c)-[:RUNS_ON]->(e:Environment)
OPTIONAL MATCH (c)-[:USES_USER_AGENT]->(u:UserAgent)
OPTIONAL MATCH (c)-[:USES_ASSISTIVE_TECHNOLOGY]->(a:AssistiveTechnology)
RETURN c.position AS position, c.printed_text AS printed_text, c.group_text AS group_text, c.found_in AS found_in, c.page AS page,
       e.printed_text AS environment, e.name AS environment_name, e.version_text AS environment_version,
       c.relation AS relation,
       u.printed_text AS user_agent, u.name AS user_agent_name, u.kind AS user_agent_kind, u.version_text AS user_agent_version,
       a.printed_text AS assistive_technology, a.name AS assistive_technology_name, a.category AS assistive_technology_category,
       a.version_text AS assistive_technology_version
ORDER BY position
