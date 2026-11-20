// Curation 2026-11-12: ground principle:audience-determines-governing-duty in FEHA.
//
// Follows curate_2026_11_12_feha_governance.cypher, which created the Law node and its
// three leginfo Webpages. Source text for 12926, 12926.1 and 12940 was pasted on
// 2026-11-12, and the quote below was checked word for word against the 12940 text.
//
// One derives_from edge per principle and governance node, the pattern every existing
// grounding follows, so the edge covers 12940(m)(1), 12940(n) and 12926(d) together.
//
// Not grounded here: principle:parallel-duties-conformance-and-accommodation. Its text
// speaks of Title II and student accommodation, so FEHA would ground a claim the
// principle does not yet make. That needs a principle edit first.
//
// Also adds 12926(u) (undue hardship) to the Law node's relevant_sections.
// Idempotent: the edge is MERGEd, and the SET writes the same value on a re-run.


// --- 1. Grounding ----------------------------------------------------------------------
MATCH (p:Principle {handle: "principle:audience-determines-governing-duty"})
MATCH (l:Law {unique_id: "7e7884884e0d49f385ea1dfefbcedd10"})
MERGE (p)-[g:derives_from]->(l)
ON CREATE SET g.assessed_date = date("2026-11-12"),
              g.grounding_kind = "mandate",
              g.provision = "Cal. Gov. Code 12940(m)(1), 12940(n); 12926(d)",
              g.quote = "For an employer or other entity covered by this part to fail to make reasonable accommodation for the known physical or mental disability of an applicant or employee",
              g.rationale = "Section 12940(m)(1) makes it an unlawful employment practice to fail to make reasonable accommodation for the known disability of an applicant or employee, unless the employer shows undue hardship. Section 12940(n) makes a failure to engage in a timely, good faith, interactive process a separate unlawful practice. Section 12926(d) defines an employer as any person regularly employing five or more persons, and the state is included, so FEHA binds the CSU alongside Title I. Section 12926.1 states that California law provides protections independent of the ADA, and it requires only a limitation of a major life activity, not a substantial limitation.";


// --- 2. Law node: add undue hardship to relevant_sections --------------------------------
MATCH (l:Law {unique_id: "7e7884884e0d49f385ea1dfefbcedd10"})
SET l.relevant_sections = "Gov. Code 12926(d) (employer), 12926(f) (essential functions), 12926(p) (reasonable accommodation), 12926(u) (undue hardship); 12926.1 (relationship to the ADA, limitation standard); 12940(a) (discrimination), 12940(k) (prevention), 12940(m) (reasonable accommodation, retaliation for requesting it), 12940(n) (interactive process)";
