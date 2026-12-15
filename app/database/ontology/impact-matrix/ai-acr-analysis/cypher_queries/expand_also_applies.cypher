// Stage 02 input: each printed result on a criterion whose 'Also applies to' line names another criterion and says it applies.
// 'editions' are the templates that print that line. 'contexts' are the parentheses the line prints after the number.
// 'components' are the labels the row answers under, such as 'Web'. Empty when the row gives one answer for the whole product.
MATCH (:Report)-[:REPORTS]->(x:ReportedResult)<-[:HAS_REPORTED_RESULT]-(w:Criterion)-[a:ALSO_APPLIES_TO]->(t:Criterion)<-[:HAS_CRITERION]-(k:ConformanceCategory)
WHERE a.applies
RETURN x.id AS result_id, w.id AS through_id, t.id AS target_id, k.id AS category_id, a.editions AS editions, a.contexts AS contexts,
       [(x)-[cc:CLAIMS_CONFORMANCE]->(:ConformanceTerm) WHERE cc.component IS NOT NULL | cc.component] AS components
