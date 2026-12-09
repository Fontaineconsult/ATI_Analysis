// The product as the report names it, and each thing evaluated under that name, in the order the document names them.
// A digital product with no printed_text stands for the whole product: the document names no separate version.
MATCH (:Report)-[:DESCRIBES]->(n:ProductName)
OPTIONAL MATCH (n)-[:HAS_DIGITAL_PRODUCT]->(d:DigitalProduct)
RETURN n.name AS product_name, d.position AS position, d.printed_text AS printed_text, d.kind AS kind,
       COUNT { (d)-[:HAS_VIEW]->(:View) } AS views_placed
ORDER BY position
