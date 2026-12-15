// Each statement about a whole category that disagrees with the coverage note, with the number of carried claims it withholds.
// The page prints one line for each category whose heading it does not print, such as EN 301 549 Clause 9 in a template
// that has no rows for it.
MATCH (t:SectionStatement)-[x:CONTRADICTS_COVERAGE_NOTE]->(:ReadingNote)
OPTIONAL MATCH (t)-[:ABOUT_CATEGORY]->(a:ConformanceCategory)
OPTIONAL MATCH (:PrintedSection)-[:HAS_STATEMENT]->(t)<-[:ACCOUNTED_FOR_BY]-(:CategoryLayout)-[:LAYOUT_OF]->(b:ConformanceCategory)
WITH t, x, coalesce(a, b) AS k WHERE k IS NOT NULL
RETURN k.id AS category_id, k.family AS standard, k.name AS category, k.position AS position, t.source AS source, t.quote AS quote,
       x.claims_withheld AS withheld
ORDER BY position
