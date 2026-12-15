// Where the document disagrees with itself about what its results cover, one row for each pair.
// The coverage note says the report's results also document a category. A statement of the document says that
// category is not applicable, not evaluated, out of the review or not part of the report. Stage 02 carries no claim
// there. 'claims_withheld' is the number the coverage note would have given.
MATCH (t:SectionStatement)-[x:CONTRADICTS_COVERAGE_NOTE]->(n:ReadingNote)
OPTIONAL MATCH (s:PrintedSection)-[:HAS_STATEMENT]->(t)
OPTIONAL MATCH (t)-[:ABOUT_CATEGORY]->(k:ConformanceCategory)
RETURN t.source AS statement_source, coalesce(s.heading_text, k.name) AS statement_about, t.kind AS statement_kind, t.quote AS statement_says,
       n.printed_text AS coverage_note_says, x.claims_withheld AS claims_withheld
ORDER BY s.position, k.position
