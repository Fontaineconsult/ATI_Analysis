// How the document prints each category of the template it is measured against, one row per category.
// 'printed_as' is a value of CategoryLayout.printed_as in the schema: a table, a heading with no rows, or nothing.
// 'accounted_for_by' says what speaks to the whole category:
// 'heading note', 'standards table', both, or null. A category with missing rows and null there is a gap.
// 'reason' is the kind of each statement, and 'table_removed' says a note states the table was removed.
// No rows for a graph with no template to measure against.
MATCH (r:Report)-[:HAS_CATEGORY_LAYOUT]->(l:CategoryLayout)-[:LAYOUT_OF]->(k:ConformanceCategory)
WITH l, k, [(l)-[:ACCOUNTED_FOR_BY]->(t:SectionStatement) | t] AS statements
RETURN k.family AS standard, k.name AS category, l.printed_as AS printed_as, l.rows_asked AS rows_asked, l.rows_printed AS rows_printed,
       [t IN statements | replace(t.source, '_', ' ')] AS accounted_for_by, [t IN statements | t.kind] AS reason,
       any(t IN statements WHERE t.table_removed) AS table_removed,
       [(l)-[:PRINTED_AS_SECTION]->(s:PrintedSection) | s.notes] AS notes
ORDER BY k.position
