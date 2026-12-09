// Each conformance term the catalog or the document holds: the template's definition, the document's, and how many results use it.
// A null 'printed_definition' on a term with results is a term the document uses and does not define.
MATCH (r:Report), (t:ConformanceTerm)
OPTIONAL MATCH (r)-[s:STATES_TERM]->(t)
RETURN t.name AS term, t.in_template AS in_template, t.definition AS template_definition, s.printed_text AS printed_definition,
       s.page AS page, COUNT { (r)-[:REPORTS]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(t) } AS results
ORDER BY in_template DESC, term
