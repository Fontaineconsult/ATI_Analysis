// Stage 02 input: every criterion of the catalog with its number, standard family and category.
MATCH (k:ConformanceCategory)-[:HAS_CRITERION]->(c:Criterion)
RETURN c.id AS criterion_id, c.number AS number, k.id AS category_id, k.family AS family
