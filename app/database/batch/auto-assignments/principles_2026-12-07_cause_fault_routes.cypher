// principles_2026-12-07_cause_fault_routes.cypher
//
// Six Principle nodes on how a disability discrimination claim against a public university
// is established (cause), what intent changes (fault), and which route a person takes.
// Approved by the user on 2026-12-07 ("these are good, commit").
//
// TWIN OF
//   create_principle (queries/principles/create.py): handle, name, description_short,
//   description_full, unique_id. Grounding follows _set_derives_from
//   (queries/principles/update.py), one derives_from edge per principle and target, with
//   the edge properties existing principles carry: provision, quote, rationale,
//   grounding_kind, assessed_date.
//
// GROUNDING
//   Every quote is verbatim from Source Text the graph holds on the target or on a page the
//   target is sourced from. Whitespace is normalized where the text came from a PDF.
//   grounding_kind: mandate for statute and regulation text, binding_precedent for Supreme
//   Court and Ninth Circuit holdings, interpretation for agency preamble text and for a
//   Supreme Court description of circuit practice it did not adopt as its own holding.
//
// JUDGMENT CALLS
//   - Two sentences are the framework's own reading and the full text labels each one.
//     Principle 5: a recorded barrier with no recorded response is the evidence of
//     disregard. Principle 6: failed campus requests are the evidence that the campus knew.
//   - A.J.T. left open which intent standard governs damages. Principle 4's full text says
//     so. No contested_by edge is written, because that edge has only ever pointed at an
//     IntellectualSource.
//   - No shapes edges. Nobody has decided which ontology elements these principles shape.
//   - Principle 6 says nothing about cost, standing, or the CSU's own complaint procedure.
//     The graph holds no source for any of the three.

// ================================================================ 1

MERGE (p:Principle {handle: "principle:claim-belongs-to-a-person"})
ON CREATE SET p.unique_id = replace(randomUUID(), '-', ''),
  p.name = "A claim belongs to a person, not to a nonconformance",
  p.description_short = "The law gives its remedies to a person alleging disability discrimination. A WCAG failure is evidence for that claim, but no one holds a claim over the failure alone.",
  p.description_full = "Title II of the ADA and Section 504 give their remedies to a person. 42 U.S.C. 12133 gives them to any person alleging discrimination on the basis of disability, and 29 U.S.C. 794a gives them to any person aggrieved. A complaint to a federal agency comes from an individual who believes that they, or a specific class of individuals, suffered discrimination (28 CFR 35.170).\n\nA web page that fails WCAG 2.1 Level AA is therefore evidence, not a claim. The claim is that a person with a disability was excluded from a program, denied its benefits or subjected to discrimination. The Department of Justice wrote 28 CFR 35.205 for the same reason. Automated testing lets anyone find a nonconformance that affects no one, and the section keeps liability tied to the effect on a person's access.\n\nThe routes a person uses to raise the claim are set out in principle:route-follows-the-remedy.";

MATCH (p:Principle {handle: "principle:claim-belongs-to-a-person"})
MATCH (t:Law {unique_id: "e668e2199b7e4927b548c179e4bf4b27"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "42 U.S.C. 12133", r.grounding_kind = "mandate", r.assessed_date = date('2026-12-07'),
    r.quote = "to any person alleging discrimination on the basis of disability",
    r.rationale = "Section 12133 gives the Title II remedies to a person who alleges discrimination. It gives nothing to a person who alleges only that content fails a standard.";

MATCH (p:Principle {handle: "principle:claim-belongs-to-a-person"})
MATCH (t:Law {title: "Rehabilitation Act of 1973, Section 505 (29 U.S.C. 794a)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "29 U.S.C. 794a(a)(2)", r.grounding_kind = "mandate", r.assessed_date = date('2026-12-07'),
    r.quote = "shall be available to any person aggrieved by any act or failure to act by any recipient of Federal assistance",
    r.rationale = "Section 794a gives the Section 504 remedies to a person aggrieved by what a recipient did or failed to do.";

MATCH (p:Principle {handle: "principle:claim-belongs-to-a-person"})
MATCH (t:Directive {unique_id: "28513850e4794975925f7538fdc096ac"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "28 CFR 35.170(a)", r.grounding_kind = "mandate", r.assessed_date = date('2026-12-07'),
    r.quote = "An individual who believes that he or she or a specific class of individuals has been subjected to discrimination on the basis of disability by a public entity may, by himself or herself or by an authorized representative, file a complaint under this part.",
    r.rationale = "The agency complaint also starts from a person or a class of people subjected to discrimination.";

MATCH (p:Principle {handle: "principle:claim-belongs-to-a-person"})
MATCH (t:Directive {unique_id: "63c25f78f69b4bc0b0db52da6df7fec4"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "89 FR 31320, section-by-section analysis of 28 CFR 35.205", r.grounding_kind = "interpretation", r.assessed_date = date('2026-12-07'),
    r.quote = "even where that individual has not experienced any impact on access and the nonconformance would not affect others' access",
    r.rationale = "The Department of Justice explained that automated testing lets any individual find a nonconformance that affects no one, and wrote 35.205 so that liability follows the effect on access.";

// ================================================================ 2

MERGE (p:Principle {handle: "principle:two-theories-practice-or-person"})
ON CREATE SET p.unique_id = replace(randomUUID(), '-', ''),
  p.name = "A claim rests on one of two theories, a practice or a person",
  p.description_short = "A barrier built into a practice that affects every user with a disability is a disparate impact claim. A failure to adjust for one person is a failure to accommodate claim. Each stands without the other.",
  p.description_full = "The Ninth Circuit recognizes two theories of liability under Title II and Section 504. A disparate impact claim alleges that a facially neutral policy or practice denies people with disabilities meaningful access to a public service. A failure to accommodate claim alleges that the institution did not make a reasonable modification for one person. A plaintiff states the second claim without alleging the first.\n\nPayan v. Los Angeles Community College District (9th Cir. 2021) treated two campus practices as disparate impact. The college ran its student portal on a program that did not work with screen readers. It also chose course materials from third parties and checked their accessibility only when someone complained. Both practices affected every blind student, so the court did not treat them as failures to accommodate two individuals.\n\nFor the ATI the two theories match the two duties in principle:parallel-duties-conformance-and-accommodation. A procurement or publishing practice that lets inaccessible technology through is exposed to the first theory however well the campus accommodates individuals. An accommodation process that fails one student is exposed to the second however well the campus's technology conforms.";

MATCH (p:Principle {handle: "principle:two-theories-practice-or-person"})
MATCH (t:Case {unique_id: "36cc1ca0c2414eb3a5abfa2c7ad4e3ef"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Payan v. LACCD, No. 19-56111, Parts III and IV", r.grounding_kind = "binding_precedent", r.assessed_date = date('2026-12-07'),
    r.quote = "A plaintiff need not allege either disparate treatment or disparate impact in order to state a reasonable accommodation claim.",
    r.rationale = "The court held that disparate impact and failure to accommodate are distinct theories, and that systemic barriers in a campus website and in the selection of course materials belong under disparate impact. It described the materials practice as evaluating accessibility on an ad hoc, complaint-driven basis.";

// ================================================================ 3

MERGE (p:Principle {handle: "principle:nonconformance-shifts-the-burden"})
ON CREATE SET p.unique_id = replace(randomUUID(), '-', ''),
  p.name = "Nonconformance puts the burden of proof on the institution",
  p.description_short = "Once content fails WCAG 2.1 AA, the institution must prove the failure leaves access substantially equivalent. The same burden applies to undue burden and fundamental alteration.",
  p.description_full = "From the compliance date, 28 CFR 35.200 requires web content and mobile apps to meet WCAG 2.1 Level AA. Content that falls short still complies only where the public entity can demonstrate that the shortfall has minimal impact on access (28 CFR 35.205). The entity must show that people with disabilities can reach the same information, complete the same interactions and transactions, and take part in the same programs with substantially equivalent timeliness, privacy, independence and ease of use.\n\nThe Department of Justice placed that burden on the public entity and called the showing a high hurdle. The same allocation governs the other two limits. A public entity that claims undue burden or fundamental alteration has the burden of proving the claim (28 CFR 35.164).\n\nA campus therefore cannot answer a documented nonconformance with silence. It answers with conformance, with a record showing that access is substantially equivalent, or with a written determination under principle:bounded-duty-burden-limits. principle:deference-earned-through-documented-process says what that record must contain.";

MATCH (p:Principle {handle: "principle:nonconformance-shifts-the-burden"})
MATCH (t:Directive {unique_id: "28513850e4794975925f7538fdc096ac"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "28 CFR 35.205, 35.164", r.grounding_kind = "mandate", r.assessed_date = date('2026-12-07'),
    r.quote = "a public entity has the burden of proving that compliance with this subpart would result in such alteration or burdens",
    r.rationale = "Section 35.164 gives the public entity the burden of proving undue burden or fundamental alteration. Section 35.205 deems a nonconforming entity compliant only where the entity can demonstrate minimal impact on access.";

MATCH (p:Principle {handle: "principle:nonconformance-shifts-the-burden"})
MATCH (t:Directive {unique_id: "63c25f78f69b4bc0b0db52da6df7fec4"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "89 FR 31320, section-by-section analysis of 28 CFR 35.205", r.grounding_kind = "interpretation", r.assessed_date = date('2026-12-07'),
    r.quote = "the burden of demonstrating applicability of § 35.205 is on the public entity",
    r.rationale = "The Department of Justice stated that the public entity carries the burden under 35.205, that the showing is likely to be a high hurdle to clear, and that full conformance is the only definitive way to avoid relying on the section.";

// ================================================================ 4

MERGE (p:Principle {handle: "principle:intent-decides-damages-not-liability"})
ON CREATE SET p.unique_id = replace(randomUUID(), '-', ''),
  p.name = "Intent decides damages, not liability",
  p.description_short = "A plaintiff can prove a violation and win an order to fix the barrier without proving intent. Money damages require intentional discrimination.",
  p.description_full = "A plaintiff proves a violation of Title II or Section 504 without proving that anyone meant to discriminate. The Supreme Court described that as the general approach of the courts of appeals in A.J.T. v. Osseo Area Schools (2025), and the Ninth Circuit held in Payan v. Los Angeles Community College District (2021) that a private plaintiff can enforce a disparate impact claim. A court can order the barrier fixed on that showing alone.\n\nCompensatory damages need more. Courts of appeals generally require intentional discrimination, and the Ninth Circuit accepts deliberate indifference as proof of intent. A.J.T. did not decide which intent standard governs damages, so that question remains open at the Supreme Court.\n\nGood faith therefore does not defend against an order. A campus that did not know about a barrier, or that meant well, can still be ordered to remove it. What intent changes is the remedy, which principle:disregarding-a-known-barrier-is-fault takes up.";

MATCH (p:Principle {handle: "principle:intent-decides-damages-not-liability"})
MATCH (t:Case {title: "A.J.T. v. Osseo Area Schools (2025)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "A.J.T. v. Osseo Area Schools, No. 24-249, Part II.A", r.grounding_kind = "interpretation", r.assessed_date = date('2026-12-07'),
    r.quote = "permits plaintiffs to establish a statutory violation and obtain injunctive relief under the ADA and Rehabilitation Act without proving intent to discriminate",
    r.rationale = "The Court described the general approach of the courts of appeals. No intent is needed for a violation or an injunction, and compensatory damages need intentional discrimination. The Court did not decide which intent standard governs damages.";

MATCH (p:Principle {handle: "principle:intent-decides-damages-not-liability"})
MATCH (t:Case {unique_id: "36cc1ca0c2414eb3a5abfa2c7ad4e3ef"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Payan v. LACCD, No. 19-56111, Part III", r.grounding_kind = "binding_precedent", r.assessed_date = date('2026-12-07'),
    r.quote = "disparate impact disability discrimination claims remain enforceable through a private right of action",
    r.rationale = "The Ninth Circuit held that a private plaintiff can enforce a disparate impact claim under Title II and Section 504, which is a claim that needs no proof of intent.";

// ================================================================ 5

MERGE (p:Principle {handle: "principle:disregarding-a-known-barrier-is-fault"})
ON CREATE SET p.unique_id = replace(randomUUID(), '-', ''),
  p.name = "Disregarding a known barrier is the fault that damages require",
  p.description_short = "Deliberate indifference satisfies the intent requirement. An institution shows it by disregarding a strong likelihood that its action violates a person's rights. A recorded barrier with no recorded response is the evidence.",
  p.description_full = "Deliberate indifference is the fault that opens an institution to money damages. The Supreme Court described the standard in A.J.T. v. Osseo Area Schools (2025) as requiring only a showing that the defendant disregarded a strong likelihood that the challenged action would violate federally protected rights. In Payan v. Los Angeles Community College District (9th Cir. 2026) a jury found intentional violations on nine allegations, among them inaccessible websites, library resources, classroom software and textbooks.\n\nThe law limits the award. A plaintiff cannot recover punitive damages (Barnes v. Gorman) or emotional distress damages (Cummings v. Premier Rehab Keller, applied to Title II in Payan 2026). A plaintiff can recover for lost educational opportunities, and the Ninth Circuit reinstated a jury award of 218,500 dollars to one student on that basis.\n\nThe framework reads the standard this way, and no source states it in these words. A recorded barrier with no recorded response is the evidence of disregard. A campus that knows a product blocks a task and records neither a remediation plan nor an alternative has shown both the knowledge and the inaction. The same reading gives three other principles their legal weight. principle:residual-risk-stated-and-owned requires a named officer to accept what remains. principle:notice-as-part-of-access requires the campus to tell affected people about a known barrier. principle:time-bound-alternative-when-not-conformant requires a dated alternative. Each one produces the record that a known barrier was not disregarded.";

MATCH (p:Principle {handle: "principle:disregarding-a-known-barrier-is-fault"})
MATCH (t:Case {title: "A.J.T. v. Osseo Area Schools (2025)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "A.J.T. v. Osseo Area Schools, No. 24-249, syllabus (a)", r.grounding_kind = "interpretation", r.assessed_date = date('2026-12-07'),
    r.quote = "a standard requiring only a showing that the defendant disregarded a strong likelihood that the challenged action would violate federally protected rights",
    r.rationale = "The syllabus states what deliberate indifference requires, as most circuits apply it. The Court did not adopt it as the governing standard for damages.";

MATCH (p:Principle {handle: "principle:disregarding-a-known-barrier-is-fault"})
MATCH (t:Case {unique_id: "d82997ae08354fe1b30385221415d4b4"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Payan v. LACCD, No. 24-1809", r.grounding_kind = "binding_precedent", r.assessed_date = date('2026-12-07'),
    r.quote = "We agree that plaintiffs may seek compensatory damages for lost educational opportunities under Title II of the ADA.",
    r.rationale = "The Ninth Circuit requires deliberate indifference for damages under Title II, bars emotional distress damages after Cummings, and allows compensatory damages for lost educational opportunities. It ordered the jury's award reinstated.";

MATCH (p:Principle {handle: "principle:disregarding-a-known-barrier-is-fault"})
MATCH (t:Case {title: "Barnes v. Gorman (2002)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Barnes v. Gorman, No. 01-682, syllabus", r.grounding_kind = "binding_precedent", r.assessed_date = date('2026-12-07'),
    r.quote = "Punitive damages may not be awarded in private suits brought under §202 of the ADA and §504 of the Rehabilitation Act.",
    r.rationale = "The holding removes punitive damages from any award under Title II or Section 504.";

MATCH (p:Principle {handle: "principle:disregarding-a-known-barrier-is-fault"})
MATCH (t:Case {title: "Cummings v. Premier Rehab Keller, P.L.L.C. (2022)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Cummings v. Premier Rehab Keller, No. 20-219, syllabus", r.grounding_kind = "binding_precedent", r.assessed_date = date('2026-12-07'),
    r.quote = "Emotional distress damages are not recoverable in a private action to enforce either the Rehabilitation Act of 1973 or the Affordable Care Act.",
    r.rationale = "The holding removes emotional distress damages from an award under Section 504. Payan (9th Cir. 2026) applies the same limit to Title II.";

// ================================================================ 6

MERGE (p:Principle {handle: "principle:route-follows-the-remedy"})
ON CREATE SET p.unique_id = replace(randomUUID(), '-', ''),
  p.name = "The route follows the remedy sought",
  p.description_short = "A person chooses a route by the result they want. A campus grievance fixes one barrier, an agency complaint changes campus practice, and a suit brings a binding order or money. None waits on another.",
  p.description_full = "A person with a claim has four routes, and none waits on another.\n\nThe campus grievance fits a person who wants the barrier fixed now. A public entity with 50 or more employees must publish a grievance procedure and designate an employee to coordinate compliance (28 CFR 35.107). The campus decides the outcome, and the route gives no money.\n\nThe agency complaint fits a person who wants campus practice changed without carrying the case. The person files within 180 days with the U.S. Department of Education's Office for Civil Rights, with any federal agency that funds the campus, or with the Department of Justice (28 CFR 35.170, 35.190, 34 CFR 100.7). A complaint can speak for a specific class of people. The agency investigates, negotiates a compliance agreement the Attorney General can enforce, and may include compensatory damages in its findings. The agency decides whether and how far to act, and the Department of Justice has said it cannot guarantee a specific amount of enforcement.\n\nThe federal suit fits a person who wants a binding order, money, or both. The complainant may sue at any time, whatever the agency finds (28 CFR 35.172(d)), in a federal or state court under Title II and in a federal court under Section 504. The filing deadline in California is three years (Sharkey v. O'Neal). An order needs no proof of intent, money needs deliberate indifference, and the court may award the prevailing party attorney's fees. Section 504 is the firmer claim for money against the CSU, because a State that takes federal funds is not immune from a Section 504 suit (42 U.S.C. 2000d-7). Courts test the same question for Title II claim by claim (United States v. Georgia, Kohn v. State Bar of California).\n\nThe California action fits a person who wants an order under state law. Government Code 11139 allows a civil action for equitable relief, independent of any other remedy, so a plaintiff can plead it beside the federal claims. It gives no money, and the section names no court.\n\nA person can combine the routes. The Payan plaintiffs asked the campus for accommodations first and then sued under Title II and Section 504. The framework reads that sequence as the ordinary pattern for a damages claim, because failed campus requests are the evidence that the campus knew of the barrier. No source states that reading.";

MATCH (p:Principle {handle: "principle:route-follows-the-remedy"})
MATCH (t:Directive {unique_id: "28513850e4794975925f7538fdc096ac"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "28 CFR 35.107, 35.170, 35.172, 35.173, 35.175, 35.178, 35.190(b)(2)", r.grounding_kind = "mandate", r.assessed_date = date('2026-12-07'),
    r.quote = "At any time, the complainant may file a private suit pursuant to section 203 of the Act, 42 U.S.C. 12133, whether or not the designated agency finds a violation.",
    r.rationale = "Subpart A requires the published grievance procedure and the designated employee. Subpart F sets the agency complaint, its 180-day deadline, the Letter of Findings, the compliance agreement, the private suit at any time, attorney's fees and the court. Subpart G designates the Department of Education for higher education.";

MATCH (p:Principle {handle: "principle:route-follows-the-remedy"})
MATCH (t:Directive {unique_id: "99d4a68d95e7413eac49fb5c8083bf2a"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "34 CFR 104.7, 104.61, 100.7(b)", r.grounding_kind = "mandate", r.assessed_date = date('2026-12-07'),
    r.quote = "A complaint must be filed not later than 180 days from the date of the alleged discrimination",
    r.rationale = "The Section 504 regulation requires a campus grievance procedure and applies the Title VI complaint procedure, under which any person may file a written complaint with the Department of Education within 180 days.";

MATCH (p:Principle {handle: "principle:route-follows-the-remedy"})
MATCH (t:Case {title: "Sharkey v. O'Neal (9th Cir. 2015)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Sharkey v. O'Neal, No. 11-15619", r.grounding_kind = "binding_precedent", r.assessed_date = date('2026-12-07'),
    r.quote = "District courts must borrow the three-year limitations period applicable to claims under California Government Code § 11135",
    r.rationale = "The holding sets the three-year filing deadline for a Title II suit in California.";

MATCH (p:Principle {handle: "principle:route-follows-the-remedy"})
MATCH (t:Law {title: "California Government Code Section 11139"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Gov. Code 11139", r.grounding_kind = "mandate", r.assessed_date = date('2026-12-07'),
    r.quote = "may be enforced by a civil action for equitable relief, which shall be independent of any other rights and remedies",
    r.rationale = "The section gives the California route, limits it to equitable relief and makes it independent of the federal remedies.";

MATCH (p:Principle {handle: "principle:route-follows-the-remedy"})
MATCH (t:Law {title: "Civil Rights Remedies Equalization (42 U.S.C. 2000d-7)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "42 U.S.C. 2000d-7(a)(1)", r.grounding_kind = "mandate", r.assessed_date = date('2026-12-07'),
    r.quote = "A State shall not be immune under the Eleventh Amendment of the Constitution of the United States from suit in Federal court for a violation of section 504 of the Rehabilitation Act of 1973",
    r.rationale = "The section opens federal court to a Section 504 suit against a State, which makes Section 504 the firmer claim for money against the CSU.";

MATCH (p:Principle {handle: "principle:route-follows-the-remedy"})
MATCH (t:Case {title: "Kohn v. State Bar of California (9th Cir. 2024)"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Kohn v. State Bar of California, No. 20-17316", r.grounding_kind = "binding_precedent", r.assessed_date = date('2026-12-07'),
    r.quote = "requires courts to analyze on a claim-by-claim basis whether Title II validly abrogates state sovereign immunity as to the specific class of conduct at issue",
    r.rationale = "The Ninth Circuit applies United States v. Georgia and tests claim by claim whether a Title II suit can proceed against an arm of the State.";

MATCH (p:Principle {handle: "principle:route-follows-the-remedy"})
MATCH (t:Case {unique_id: "079dede815c54b1a82e3802110ac307c"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "United States v. Georgia, No. 04-1203, syllabus", r.grounding_kind = "binding_precedent", r.assessed_date = date('2026-12-07'),
    r.quote = "Title II validly abrogates state sovereign immunity",
    r.rationale = "The Court held that Title II removes state immunity for conduct that actually violates the Fourteenth Amendment and sent other conduct to a claim-by-claim test.";

MATCH (p:Principle {handle: "principle:route-follows-the-remedy"})
MATCH (t:Directive {unique_id: "63c25f78f69b4bc0b0db52da6df7fec4"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "89 FR 31320, footnote 246", r.grounding_kind = "interpretation", r.assessed_date = date('2026-12-07'),
    r.quote = "the Department is unable to guarantee that it will conduct a specific amount of enforcement under subpart H of this part on a particular schedule",
    r.rationale = "The Department of Justice stated the limit of the agency route. The agency, not the complainant, decides whether and when to act.";

MATCH (p:Principle {handle: "principle:route-follows-the-remedy"})
MATCH (t:Case {unique_id: "d82997ae08354fe1b30385221415d4b4"})
MERGE (p)-[r:derives_from]->(t)
SET r.provision = "Payan v. LACCD, No. 24-1809, Part I", r.grounding_kind = "binding_precedent", r.assessed_date = date('2026-12-07'),
    r.quote = "in March 2017, the plaintiffs sued LACCD under Title II of the ADA, 42 U.S.C. § 12132, and Section 504 of the Rehabilitation Act",
    r.rationale = "The plaintiffs registered for campus accommodations, met barriers despite them, and then sued under both statutes. The case shows the routes combined and the time a suit takes, from a 2017 filing to a 2026 ruling on damages.";
