// curate_2026-12-07_injury_and_csu_route.cypher
//
// Three follow-through edits the user approved on 2026-12-07 ("continue").
//
// 1. principle:claim-belongs-to-a-person gains a paragraph on the injury a plaintiff must
//    show, and three derives_from edges (Kirola, Updike, TransUnion).
// 2. principle:route-follows-the-remedy gains the CSU's own reporting route in its campus
//    paragraph, and two derives_from edges to the CSU Procedures documents.
// 3. The two CSU Procedures Directives gain a "Path and forum." paragraph in description.
//
// SOURCES
//   Every quote is verbatim from Source Text in the graph. The CSU Procedures text was
//   pasted by the user on 2026-12-07.
//
// JUDGMENT CALLS
//   - The sentence on a student who has left the campus is the framework's reading of
//     Updike, whose plaintiff was a former detainee. The text labels it.
//   - The Interim CSU Nondiscrimination Policy node is left unchanged. Its description
//     already says the two Procedures documents set the complaint process.
//   - The Procedures name the "Systemwide Office for Civil Rights Programming & Services".
//     That is a CSU office. The paragraph on each Procedures node says so, because the name
//     is easy to confuse with the Department of Education's Office for Civil Rights.
//   - Each text edit uses replace() on an exact sentence and a guard, so a re-run changes
//     nothing. The read-back after execution confirms each replacement landed.

// ---------------------------------------------------------------- 1. injury

MATCH (p:Principle {handle: "principle:claim-belongs-to-a-person"})
WHERE NOT p.description_full CONTAINS "injury of their own"
SET p.description_full = replace(p.description_full,
  "\n\nThe routes a person uses to raise the claim are set out in principle:route-follows-the-remedy.",
  "\n\nThe person must also have an injury of their own. A plaintiff shows that injury by evidence that they met a barrier and either intend to return or were deterred from returning (Kirola v. City and County of San Francisco). An injunction needs a real and immediate threat that the injury will repeat (Updike v. Multnomah County). A statutory violation that harmed no one gives no standing (TransUnion LLC v. Ramirez). The framework reads Updike to mean that a student who has left the campus may still seek damages but may lack standing for an order. No source applies the rule to a former student.\n\nThe routes a person uses to raise the claim are set out in principle:route-follows-the-remedy.");

MATCH (p:Principle {handle: "principle:claim-belongs-to-a-person"})
MATCH (t:Case {title: "Kirola v. City and County of San Francisco (9th Cir. 2017)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Kirola v. City and County of San Francisco, No. 14-17521, Part III", r.grounding_kind = "binding_precedent", r.assessed_date = date('2026-12-07'),
    r.quote = "encountered an access barrier and either intended to return or was deterred from returning to the facility in question",
    r.rationale = "The Ninth Circuit held that a Title II plaintiff shows injury in fact by meeting a barrier and intending to return or being deterred. The plaintiff need not show that the whole program was closed to her, which is the merits standard.";

MATCH (p:Principle {handle: "principle:claim-belongs-to-a-person"})
MATCH (t:Case {title: "Updike v. Multnomah County (9th Cir. 2017)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Updike v. Multnomah County, No. 15-35254", r.grounding_kind = "binding_precedent", r.assessed_date = date('2026-12-07'),
    r.quote = "real and immediate threat of repeated injury",
    r.rationale = "The Ninth Circuit held that a Title II and Section 504 plaintiff needs a real and immediate threat of repeated injury to seek an injunction, and that a speculative recurrence does not meet the test.";

MATCH (p:Principle {handle: "principle:claim-belongs-to-a-person"})
MATCH (t:Case {title: "TransUnion LLC v. Ramirez (2021)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "TransUnion LLC v. Ramirez, No. 20-297, syllabus (a)", r.grounding_kind = "binding_precedent", r.assessed_date = date('2026-12-07'),
    r.quote = "An injury in law is not an injury in fact.",
    r.rationale = "The Supreme Court held that only a plaintiff concretely harmed by a statutory violation has standing to seek damages in federal court. The case arose under the Fair Credit Reporting Act and states the general rule.";

// ---------------------------------------------------------------- 2. CSU route

MATCH (p:Principle {handle: "principle:route-follows-the-remedy"})
WHERE NOT p.description_full CONTAINS "Title IX Coordinator/DHR Administrator"
SET p.description_full = replace(p.description_full,
  "(28 CFR 35.107). The campus decides the outcome, and the route gives no money.",
  "(28 CFR 35.107). At the CSU, any person may report a violation of the Nondiscrimination Policy to the campus Title IX Coordinator/DHR Administrator at any time. The CSU's Procedures set the investigation, and an addendum sets the appeal to the Civil Rights Appeals Unit. The campus decides the outcome, and the route gives no money.");

MATCH (p:Principle {handle: "principle:route-follows-the-remedy"})
MATCH (t:Directive {title: "Interim CSU Nondiscrimination Policy: Student Respondent Procedures (effective March 4, 2025)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Student Respondent Procedures, Making a Report", r.grounding_kind = "mandate", r.assessed_date = date('2026-12-07'),
    r.quote = "Reports may be made at any time, and individuals are encouraged to report an alleged violation of the Nondiscrimination Policy regardless of how much time has passed.",
    r.rationale = "The CSU's procedure for a complaint against a student names the campus Title IX Coordinator/DHR Administrator as the receiver, lets any person report, and sets no deadline.";

MATCH (p:Principle {handle: "principle:route-follows-the-remedy"})
MATCH (t:Directive {title: "Interim CSU Nondiscrimination Policy: Employee and Third-Party Respondent Procedures (effective March 4, 2025)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Employee and Third-Party Respondent Procedures, Making a Report", r.grounding_kind = "mandate", r.assessed_date = date('2026-12-07'),
    r.quote = "Any person may report an alleged violation of the Nondiscrimination Policy.",
    r.rationale = "The CSU's procedure for a complaint against an employee or a third party names the campus Title IX Coordinator/DHR Administrator as the receiver, lets any person report, and sets no deadline.";

// ---------------------------------------------------------------- 3. path and forum

MATCH (n:Directive {title: "Interim CSU Nondiscrimination Policy: Student Respondent Procedures (effective March 4, 2025)"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. Any person may report a violation of the Nondiscrimination Policy by a student to the campus Title IX Coordinator/DHR Administrator at any time. Addendum B sets the appeal to the Civil Rights Appeals Unit. The Systemwide Office for Civil Rights Programming & Services named in the text is a CSU office, not the U.S. Department of Education's Office for Civil Rights.";

MATCH (n:Directive {title: "Interim CSU Nondiscrimination Policy: Employee and Third-Party Respondent Procedures (effective March 4, 2025)"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. Any person may report a violation of the Nondiscrimination Policy by an employee or a third party to the campus Title IX Coordinator/DHR Administrator at any time. Addendum A sets the appeal to the Civil Rights Appeals Unit. The Systemwide Office for Civil Rights Programming & Services named in the text is a CSU office, not the U.S. Department of Education's Office for Civil Rights.";
