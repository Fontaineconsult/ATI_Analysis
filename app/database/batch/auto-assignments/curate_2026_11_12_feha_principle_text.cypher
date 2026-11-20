// Curation 2026-11-12: write FEHA into the text of two principles, and ground the
// employee side of the parallel-duties principle.
//
// Follows curate_2026_11_12_feha_grounding.cypher. That file grounded
// principle:audience-determines-governing-duty in FEHA, but the principle's text still named
// Title I alone for employees and applicants. principle:parallel-duties-conformance-and-
// accommodation spoke only of Title II and students, so FEHA could not ground it until the
// text made the employee claim.
//
// Every quote below was checked word for word against stored source text: 12940 on the
// FEHA leginfo Webpage, 42 U.S.C. 12112 on the Cornell Webpage of the Title I Law node.
// Idempotent: SET writes the same text on a re-run, and the edges are MERGEd.


// --- 1. Audience principle: name FEHA beside Title I ----------------------------------
MATCH (p:Principle {handle: "principle:audience-determines-governing-duty"})
SET p.description_short = "Who uses a system decides which law governs its accessibility. Title II and Section 504 govern it for students and the public. Title I, FEHA and Section 504 govern it for employees and applicants.",
    p.description_full = "The 2024 Title II rule covers the web content and mobile apps a public entity provides. It does not govern employment. Under 28 CFR 35.140, Title I and the EEOC's regulation at 29 CFR Part 1630 govern employment by a public entity that Title I covers, and DOJ says in the rule's preamble that complying with subpart H does not relieve a public entity of those Title I obligations.\n\nTitle I's duty runs to each person. The employer makes a reasonable accommodation for a known limitation, finds it through an interactive process, and may refuse only on a showing of undue hardship. EO 1111 runs one interactive process for students and a separate one for employees and applicants.\n\nCalifornia adds a duty of its own. The Fair Employment and Housing Act covers any employer regularly employing five or more persons, the state included, so it binds the CSU alongside Title I (Gov. Code 12926(d)). It requires reasonable accommodation for the known disability of an applicant or employee, absent undue hardship (12940(m)(1)). A failure to engage in a timely, good faith interactive process is a separate unlawful practice (12940(n)). FEHA reaches more people than Title I, because it requires a limitation of a major life activity, not a substantial limitation (12926.1).\n\nMany campus systems serve both groups. Faculty teach in the learning management system, and every employee uses the HR platforms. Before a campus can say which duty applies to a system it buys or fixes, it has to know who uses the system.";


// --- 2. Parallel-duties principle: add the employee side ----------------------------
MATCH (p:Principle {handle: "principle:parallel-duties-conformance-and-accommodation"})
SET p.description_full = "Title II now imposes two duties at the same time. The 2024 rule requires web content and mobile apps to conform to WCAG 2.1 Level AA by a fixed date, whether or not anyone has asked. The effective communication duty in 28 CFR 35.160 and Section 504's auxiliary aids requirement at 34 CFR 104.44(d) still apply to each person who needs a different format, including for content the rule excepts. DOJ says in the rule's preamble that public entities must meet all of Title II's existing requirements both before and after their compliance date.\n\nEmployees and applicants hold the same pair of duties under employment law. Title I and FEHA require reasonable accommodation for the known disability of each applicant or employee, and neither names a technical standard (42 U.S.C. 12112(b)(5)(A); Gov. Code 12940(m)(1)). A system that conforms still leaves each accommodation request to answer. FEHA makes a failure to engage in the interactive process a violation of its own (12940(n)).\n\nCSU policy gives the individual duty a procedure. EO 1111 requires the CSU to conduct an interactive process with each student with a disability to identify reasonable accommodations, and a separate one with employees and applicants.\n\nA campus that conforms has reduced how often it must accommodate, but it has not removed the duty. A campus that accommodates one person has not made the content conform for the next.";


// --- 3. Ground the employee side --------------------------------------------------------
MATCH (p:Principle {handle: "principle:parallel-duties-conformance-and-accommodation"})
MATCH (l:Law {unique_id: "7e7884884e0d49f385ea1dfefbcedd10"})
MERGE (p)-[g:derives_from]->(l)
ON CREATE SET g.assessed_date = date("2026-11-12"),
              g.grounding_kind = "mandate",
              g.provision = "Cal. Gov. Code 12940(m)(1), 12940(n)",
              g.quote = "to fail to engage in a timely, good faith, interactive process with the employee or applicant to determine effective reasonable accommodations, if any, in response to a request for reasonable accommodation",
              g.rationale = "Section 12940(m)(1) requires reasonable accommodation for the known disability of an applicant or employee, absent undue hardship, and FEHA names no technical standard that would satisfy the duty. Section 12940(n) makes a failure to engage in a timely, good faith interactive process in response to a request a separate unlawful practice. A conformant system therefore leaves each employee's request to answer through that process.";

MATCH (p:Principle {handle: "principle:parallel-duties-conformance-and-accommodation"})
MATCH (l:Law {title: "Americans with Disabilities Act Title I (42 U.S.C. 12111-12117)"})
MERGE (p)-[g:derives_from]->(l)
ON CREATE SET g.assessed_date = date("2026-11-12"),
              g.grounding_kind = "mandate",
              g.provision = "42 U.S.C. 12112(b)(5)(A)",
              g.quote = "not making reasonable accommodations to the known physical or mental limitations of an otherwise qualified individual with a disability who is an applicant or employee",
              g.rationale = "Section 12112(b)(5)(A) counts a failure to accommodate the known limitations of a qualified applicant or employee as discrimination, unless the employer shows undue hardship. Title I sets no technical standard, so the duty runs to each person whatever the system's conformance.";
