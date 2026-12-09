// curate_2026-12-07_legal_nodes_path_and_forum.cypher
//
// Appends a "Path and forum." paragraph to the description of each legal node that gives
// a person a route to raise a disability discrimination claim. The paragraph states where
// the complaint or suit goes. User instruction, 2026-12-07.
//
// WHAT CHANGES
//   description only, by appending. No other property and no edge changes. The guard
//   (NOT description CONTAINS 'Path and forum.') makes a re-run a no-op. To reverse the
//   change, cut the description at the string "\n\nPath and forum." on each node.
//
// SOURCES
//   Every sentence was checked against Source Text the graph holds on the node or on a
//   page the node is sourced from. Provisions are cited inline.
//
// JUDGMENT CALLS
//   - "Office for Civil Rights" is named at the user's direction. 28 CFR 35.190(b)(2)
//     names the Department of Education and 34 CFR 104.3(e) names the Assistant Secretary
//     for Civil Rights. Neither regulation uses the words "Office for Civil Rights" for
//     the office that receives complaints.
//   - Left unchanged, with reasons:
//       Civil Rights Remedies Equalization (42 U.S.C. 2000d-7): the description already
//         states the forum.
//       Section 508 of the Rehabilitation Act: its complaint (29 U.S.C. 794d(f)) runs only
//         against a federal department or agency.
//       FEHA, Unruh Civil Rights Act, Government Code 11135, EEOC Title I Regulation: the
//         stored text holds no complaint or forum provision.
//       CSU Nondiscrimination Policy (superseded): the description already says the
//         complaint process sits in separate Procedures documents.

MATCH (n:Law {unique_id: "e668e2199b7e4927b548c179e4bf4b27"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. Section 12133 gives any person alleging discrimination the remedies of 29 U.S.C. 794a. The person may file a complaint with a federal agency under 28 CFR 35.170, or sue in a federal or state court under 42 U.S.C. 12202.";

MATCH (n:Directive {unique_id: "28513850e4794975925f7538fdc096ac"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. A person may use the grievance procedure that a public entity with 50 or more employees must publish (35.107). A person may file a complaint within 180 days with the designated federal agency, with any agency that funds the entity, or with the Department of Justice (35.170). The designated agency for higher education is the Department of Education (35.190(b)(2)), which receives complaints through its Office for Civil Rights. The complainant may file a private suit at any time, whatever the agency finds (35.172(d)), in a federal or state court (35.178).";

MATCH (n:Law {unique_id: "17825dbe87af4c01baa232ab390136b1"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. Section 504 sets no complaint route of its own. 29 U.S.C. 794a gives an aggrieved person the remedies of Title VI of the Civil Rights Act. The funding agency's regulation sets the complaint procedure, which for the Department of Education is 34 CFR 100.7. A person may sue a State in federal court under 42 U.S.C. 2000d-7.";

MATCH (n:Law {title: "Rehabilitation Act of 1973, Section 505 (29 U.S.C. 794a)"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. The section names no agency and no court. A person files an agency complaint under the funding agency's regulation, which for the Department of Education is 34 CFR 100.7. A person may sue a State in federal court under 42 U.S.C. 2000d-7.";

MATCH (n:Directive {unique_id: "99d4a68d95e7413eac49fb5c8083bf2a"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. A recipient with fifteen or more employees designates a coordinator and adopts a grievance procedure (104.7). Any person may file a written complaint with the Department of Education's Office for Civil Rights within 180 days of the discrimination (104.61, applying 34 CFR 100.7(b)). The regulation defines the Assistant Secretary as the Assistant Secretary for Civil Rights (104.3(e)).";

MATCH (n:Directive {unique_id: "0c7e5ddf7e8e4e989ed1c6a91e753369"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. A recipient with fifteen or more employees designates a coordinator and adopts a grievance procedure (84.7). Complaints to the Department of Health and Human Services follow the Title VI procedures at 45 CFR 80.6 to 80.10 (84.98).";

MATCH (n:Law {unique_id: "b296b0affc934512a3b829351d1512b7"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. Section 12202 opens a federal or state court of competent jurisdiction to an action against a State for a violation of the ADA. For Title II, courts test claim by claim whether that section validly removes the State's immunity (United States v. Georgia, Kohn v. State Bar of California).";

MATCH (n:Law {title: "California Government Code Section 11139"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. The section names no court and sets no agency complaint procedure.";

MATCH (n:Law {unique_id: "9c157a65c4b34ae7804c8c6fbda8e476"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. Section 12117 gives the Equal Employment Opportunity Commission, the Attorney General and any person alleging employment discrimination the powers, remedies and procedures of Title VII of the Civil Rights Act (42 U.S.C. 2000e-4, 2000e-5, 2000e-6, 2000e-8 and 2000e-9).";

MATCH (n:Directive {unique_id: "ae34235450c4443b8b4298540b677903"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. Applicants, employees, students, volunteers, contractors, vendors and other members of the public file discrimination complaints through CSU Executive Orders 1096 and 1097 Revised and their successors. Each campus posts a written procedure for a student to appeal a denied modification or accommodation.";

MATCH (n:Directive {unique_id: "e6f402d1454048baa0774281e82e64d7"})
WHERE NOT coalesce(n.description, "") CONTAINS "Path and forum."
SET n.description = n.description + "\n\nPath and forum. A student first raises a complaint informally with the campus SSD Coordinator or SSD Director, who arranges a meeting within 10 working days. A student must start a grievance under the Campus SSD Grievance Procedure within six months of the incident. The student carries the burden of proof at every stage.";
