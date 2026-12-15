// How the document prints each category of the template it is measured against, with what accounts for its missing rows.
// 'sections' are the headings the document prints for the category, each with its note and page.
// 'statements' are the statements about the whole category: a heading's note or the standards table. Empty when nothing
// accounts for the rows the document does not print. 'not_reported' is the number of the category's criteria the
// document speaks to in no way.
MATCH (r:Report)-[:HAS_CATEGORY_LAYOUT]->(l:CategoryLayout)-[:LAYOUT_OF]->(k:ConformanceCategory)
RETURN k.id AS category_id, k.name AS category, k.position AS position, l.printed_as AS printed_as,
       l.rows_asked AS rows_asked, l.rows_printed AS rows_printed,
       COUNT { (r)-[u:LEAVES_UNCLAIMED]->(:Criterion)<-[:HAS_CRITERION]-(k) WHERE coalesce(u.outcome, 'not_reported') = 'not_reported' } AS not_reported,
       [(l)-[:PRINTED_AS_SECTION]->(s:PrintedSection) | {position: s.position, heading_text: s.heading_text, notes: s.notes, page: s.page}] AS sections,
       [(l)-[a:ACCOUNTED_FOR_BY]->(t:SectionStatement) | {source: t.source, kind: t.kind, table_removed: t.table_removed, quote: t.quote,
                                                          basis: t.basis, withheld: head([(t)-[x:CONTRADICTS_COVERAGE_NOTE]->(:ReadingNote) | x.claims_withheld]), covers: COUNT { (t)-[:COVERS_CRITERION]->(:Criterion) }}] AS statements
ORDER BY position
