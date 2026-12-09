// Each choice a stage made about how to read the document, with its reason.
MATCH (r:Report)-[:HAS_DECISION]->(d:Decision)
RETURN d.stage AS stage, d.about AS about, d.decided AS decided, d.made_by AS made_by,
       d.printed_text AS printed, d.reason AS reason
ORDER BY stage, about
