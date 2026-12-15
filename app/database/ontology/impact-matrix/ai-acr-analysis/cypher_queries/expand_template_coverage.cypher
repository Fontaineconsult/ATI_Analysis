// Stage 02 input: each coverage note the catalog's templates print, with the templates that print it.
MATCH (n:TemplateNote {kind: 'coverage'})
RETURN n.text AS text, [(t:Template)-[:INCLUDES_NOTE]->(n) | t.id] AS templates
