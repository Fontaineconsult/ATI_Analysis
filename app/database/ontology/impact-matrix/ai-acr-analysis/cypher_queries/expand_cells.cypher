// Stage 02 input: the criteria cell the document prints in each row that has a result, with the criterion the row is for.
// 'heading' is the heading the row is printed under, which can hold an 'Also applies to' line for the whole table.
// 'components' are the labels the row answers under, such as 'Web'. Empty when the row gives one answer for the whole product.
MATCH (:Report)-[:REPORTS]->(x:ReportedResult)<-[:HAS_REPORTED_RESULT]-(w:Criterion)
RETURN x.id AS result_id, w.id AS through_id, x.criteria_cell_text AS cell,
       head([(x)-[:PRINTED_UNDER]->(s:PrintedSection) | s.heading_text]) AS heading,
       [(x)-[cc:CLAIMS_CONFORMANCE]->(:ConformanceTerm) WHERE cc.component IS NOT NULL | cc.component] AS components
