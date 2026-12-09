// ingest_2026-12-07_title_ii_remedy_sources.cypher
//
// Governance sources on the remedies available under ADA Title II and Section 504.
// Sources only. The batch writes no Principle, no derives_from edge and no informs edge.
//
// SOURCE
//   Web search of 2026-12-07, run after the graph's own governance nodes were read.
//   Each ruling and section below was checked against the page or PDF named as its source.
//
// RECON FINDINGS
//   None of these nodes or URLs existed before this file ran.
//   Existing anchors matched by unique_id:
//     Law       b296b0affc934512a3b829351d1512b7  Americans with Disabilities Act of 1990
//     Directive 99d4a68d95e7413eac49fb5c8083bf2a  ED Section 504 Regulation (34 CFR Part 104)
//
// JUDGMENT CALLS (approved manifest, 2026-12-07)
//   - Supreme Court decisions carry authority = binding. The descriptor for binding lists
//     Ninth Circuit, California Supreme Court and OCR findings against a CSU campus. The
//     user confirmed that Supreme Court decisions qualify.
//   - Dropped at the gate: Chapman v. Pier 1 Imports, Langer v. Kiser and Acheson Hotels
//     v. Laufer (Title III cases, outside the ATI), and the pending complaint in National
//     Federation of the Blind v. Department of Justice (no ruling).
//   - Barnes, Lane and Georgia were read from the Reporter's syllabus. The source pages
//     below are the syllabus pages.
//   - Cummings and A.J.T. were read from pages the fetch truncated. The holdings recorded
//     come from text that was read in full.
//   - 34 CFR 100.7 is attached to the ED Section 504 Directive because 34 CFR 104.61
//     applies the Title VI procedures to Section 504.
//   - The CSU Nondiscrimination Policy PDF is the version dated 2024-08-01, which the CSU
//     marks as superseded. The description says so. The filing rules sit in separate
//     Procedures documents that this file does not add.
//   - Government Code 11139 was read on FindLaw (current to 2026-01-01). The page shows no
//     amendment credit, so the node carries no effective_date.
//
// SOURCE TEXT
//   This file writes no raw_text. /get-source-text captures it afterwards.

// ---------------------------------------------------------------- Laws

MERGE (l:Law {title: "Rehabilitation Act of 1973, Section 505 (29 U.S.C. 794a)"})
ON CREATE SET l.unique_id = replace(randomUUID(), '-', ''),
              l.legislative_authority = "United States Congress",
              l.effective_date = date('1978-11-06'),
              l.relevant_sections = "29 U.S.C. 794a(a)(2), 794a(b)",
              l.description = "The remedies section of the Rehabilitation Act. Subsection (a)(2) gives any person aggrieved by a recipient of federal assistance under Section 504 the remedies, procedures and rights of Title VI of the Civil Rights Act of 1964. Subsection (b) lets a court award the prevailing party a reasonable attorney's fee. ADA Title II adopts these remedies through 42 U.S.C. 12133."
MERGE (w:Webpage {url: "https://www.law.cornell.edu/uscode/text/29/794a"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "29 U.S. Code § 794a - Remedies and attorney fees",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (l)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

MERGE (l:Law {title: "Civil Rights Remedies Equalization (42 U.S.C. 2000d-7)"})
ON CREATE SET l.unique_id = replace(randomUUID(), '-', ''),
              l.legislative_authority = "United States Congress",
              l.effective_date = date('1986-10-21'),
              l.relevant_sections = "42 U.S.C. 2000d-7(a)",
              l.description = "A State is not immune under the Eleventh Amendment from suit in federal court for a violation of Section 504 of the Rehabilitation Act or of the other statutes that bar discrimination by recipients of federal financial assistance. Remedies at law and in equity are available against the State to the same extent as against any other public or private entity."
MERGE (w:Webpage {url: "https://www.law.cornell.edu/uscode/text/42/2000d-7"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "42 U.S. Code § 2000d-7 - Civil rights remedies equalization",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (l)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

MERGE (l:Law {title: "California Government Code Section 11139"})
ON CREATE SET l.unique_id = replace(randomUUID(), '-', ''),
              l.legislative_authority = "California State Legislature",
              l.relevant_sections = "Gov. Code 11139",
              l.description = "The enforcement section of Article 9.5 (Government Code 11135 to 11139). A person may enforce the article and its regulations by a civil action for equitable relief, independent of any other rights and remedies. The article's prohibitions are in addition to any other prohibitions and sanctions imposed by law."
MERGE (w:Webpage {url: "https://codes.findlaw.com/ca/government-code/gov-sect-11139/"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "California Government Code Section 11139 (FindLaw)",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (l)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

// ---------------------------------------------------------------- Pages on existing nodes

MATCH (l:Law {unique_id: "b296b0affc934512a3b829351d1512b7"})
MERGE (w:Webpage {url: "https://www.law.cornell.edu/uscode/text/42/12202"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "42 U.S. Code § 12202 - State immunity",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (l)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

MATCH (d:Directive {unique_id: "99d4a68d95e7413eac49fb5c8083bf2a"})
MERGE (w:Webpage {url: "https://www.law.cornell.edu/cfr/text/34/100.7"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "34 CFR § 100.7 - Conduct of investigations",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (d)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

// ---------------------------------------------------------------- Cases

MERGE (c:Case {title: "Barnes v. Gorman (2002)"})
ON CREATE SET c.unique_id = replace(randomUUID(), '-', ''),
              c.authority = "binding",
              c.legislative_authority = "Supreme Court of the United States",
              c.effective_date = date('2002-06-17'),
              c.description = "A Supreme Court decision on the damages a private plaintiff can recover under Section 202 of the ADA (Title II) and Section 504 of the Rehabilitation Act. No. 01-682.",
              c.ruling = "The Court held that a private suit under Title II of the ADA or Section 504 cannot recover punitive damages. Both sections are enforceable through private causes of action, and the remedies match those available in a private action under Title VI of the Civil Rights Act of 1964."
MERGE (w:Webpage {url: "https://www.law.cornell.edu/supct/html/01-682.ZS.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "Barnes v. Gorman, No. 01-682, syllabus (Cornell LII)",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (c)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

MERGE (c:Case {title: "Tennessee v. Lane (2004)"})
ON CREATE SET c.unique_id = replace(randomUUID(), '-', ''),
              c.authority = "binding",
              c.legislative_authority = "Supreme Court of the United States",
              c.effective_date = date('2004-05-17'),
              c.description = "A Supreme Court decision on whether Title II of the ADA validly removes a State's Eleventh Amendment immunity from private suits. No. 02-1667.",
              c.ruling = "The Court held that Title II is a valid exercise of Congress's power under Section 5 of the Fourteenth Amendment as applied to the class of cases implicating the fundamental right of access to the courts. The holding reaches no other class of cases."
MERGE (w:Webpage {url: "https://www.law.cornell.edu/supct/html/02-1667.ZS.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "Tennessee v. Lane, No. 02-1667, syllabus (Cornell LII)",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (c)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

MERGE (c:Case {title: "United States v. Georgia (2006)"})
ON CREATE SET c.unique_id = replace(randomUUID(), '-', ''),
              c.authority = "binding",
              c.legislative_authority = "Supreme Court of the United States",
              c.effective_date = date('2006-01-10'),
              c.description = "A Supreme Court decision on when Title II of the ADA removes a State's immunity from a private damages suit. No. 04-1203.",
              c.ruling = "The Court held that Title II validly abrogates state sovereign immunity for conduct that actually violates the Fourteenth Amendment. For other conduct, lower courts decide claim by claim which conduct violated Title II, how far that conduct also violated the Fourteenth Amendment, and whether the abrogation is valid for conduct that violated Title II alone."
MERGE (w:Webpage {url: "https://www.law.cornell.edu/supct/html/04-1203.ZS.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "United States v. Georgia, No. 04-1203, syllabus (Cornell LII)",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (c)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

MERGE (c:Case {title: "Sharkey v. O'Neal (9th Cir. 2015)"})
ON CREATE SET c.unique_id = replace(randomUUID(), '-', ''),
              c.authority = "binding",
              c.legislative_authority = "U.S. Court of Appeals for the Ninth Circuit",
              c.effective_date = date('2015-02-10'),
              c.description = "A Ninth Circuit decision on the filing deadline for a claim under Title II of the ADA in California. Title II sets no limitations period of its own. No. 11-15619.",
              c.ruling = "The Ninth Circuit held that California Government Code 11135 is the state-law claim most analogous to a Title II claim. District courts borrow the three-year limitations period that applies to claims under section 11135."
MERGE (w:Webpage {url: "https://caselaw.findlaw.com/court/us-9th-circuit/1691956.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "Sharkey v. O'Neal, No. 11-15619 (9th Cir. 2015) (FindLaw)",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (c)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

MERGE (c:Case {title: "Cummings v. Premier Rehab Keller, P.L.L.C. (2022)"})
ON CREATE SET c.unique_id = replace(randomUUID(), '-', ''),
              c.authority = "binding",
              c.legislative_authority = "Supreme Court of the United States",
              c.effective_date = date('2022-04-28'),
              c.description = "A Supreme Court decision on whether a private plaintiff can recover emotional distress damages under the Rehabilitation Act and the Affordable Care Act. No. 20-219.",
              c.ruling = "The Court held that emotional distress damages are not recoverable in a private action to enforce the Rehabilitation Act of 1973 or the Affordable Care Act. Payan v. Los Angeles Community College District (9th Cir. 2026) applies the same limit to Title II of the ADA."
MERGE (w:Webpage {url: "https://www.law.cornell.edu/supremecourt/text/20-219"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "Cummings v. Premier Rehab Keller, P.L.L.C., No. 20-219 (Cornell LII)",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (c)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

MERGE (c:Case {title: "Kohn v. State Bar of California (9th Cir. 2024)"})
ON CREATE SET c.unique_id = replace(randomUUID(), '-', ''),
              c.authority = "binding",
              c.legislative_authority = "U.S. Court of Appeals for the Ninth Circuit",
              c.effective_date = date('2024-10-21'),
              c.description = "A Ninth Circuit panel decision, on remand from the en banc court, on whether Title II of the ADA removes the Eleventh Amendment immunity of an arm of the State of California. A bar applicant sued the State Bar over denied testing accommodations. No. 20-17316.",
              c.ruling = "The panel held that United States v. Georgia abrogated Phiffer v. Columbia River Correctional Institute, which had treated Title II as removing state immunity as a whole. Courts now decide claim by claim whether Title II validly abrogates state sovereign immunity for the class of conduct at issue. The panel vacated the dismissal of the Title II claims and remanded."
MERGE (d:Document {hash: "8ce3c95881861343811d27236d57cd9ceeec8779"})
ON CREATE SET d.unique_id = replace(randomUUID(), '-', ''),
              d.name = "Kohn v. State Bar of California opinion (No. 20-17316)",
              d.uri_path = "https://cdn.ca9.uscourts.gov/datastore/opinions/2024/10/21/20-17316.pdf",
              d.include_in_report = true,
              d.is_administrative_review_documentation = false,
              d.is_milestone_and_measures_documentation = false
MERGE (c)-[r:is_sourced_from]->(d)
ON CREATE SET r.added_date = date('2026-12-07');

MERGE (c:Case {title: "A.J.T. v. Osseo Area Schools (2025)"})
ON CREATE SET c.unique_id = replace(randomUUID(), '-', ''),
              c.authority = "binding",
              c.legislative_authority = "Supreme Court of the United States",
              c.effective_date = date('2025-06-12'),
              c.description = "A Supreme Court decision on the standard of proof for education-related claims under Title II of the ADA and Section 504 of the Rehabilitation Act. No. 24-249.",
              c.ruling = "The Court held that schoolchildren bringing ADA and Rehabilitation Act claims need not make a heightened showing of bad faith or gross misjudgment. Those claims are subject to the same standards that apply in other disability discrimination contexts. The Court did not decide which intent standard governs a claim for compensatory damages."
MERGE (w:Webpage {url: "https://www.law.cornell.edu/supremecourt/text/24-249"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "A.J.T. v. Osseo Area Schools, No. 24-249 (Cornell LII)",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (c)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

// ---------------------------------------------------------------- CSU policy

MERGE (p:Directive {title: "CSU Nondiscrimination Policy (version effective August 1, 2024, superseded)"})
ON CREATE SET p.unique_id = replace(randomUUID(), '-', ''),
              p.source_institution = "California State University, Office of the Chancellor",
              p.effective_date = date('2024-08-01'),
              p.description = "The systemwide CSU policy that prohibits discrimination, harassment and retaliation on the basis of a protected status, and lists Disability (physical and mental) among the protected statuses. PolicyStat ID 16328404, coded EO 1095. The CSU marks this version as superseded. Separate Procedures documents, one for complaints against students and one for complaints against employees and third parties, set the complaint process."
MERGE (d:Document {hash: "54cb27bb7022f6660e7735121ab541cea7bfeb26"})
ON CREATE SET d.unique_id = replace(randomUUID(), '-', ''),
              d.name = "CSU Nondiscrimination Policy, superseded version dated 08-01-2024 (PDF)",
              d.uri_path = "https://www.calstate.edu/csu-system/administration/systemwide-human-resources/civil-rights/titleix/Documents/Superseded-Policy-Nondiscrimination-Dated-08-01-2024.pdf",
              d.include_in_report = true,
              d.is_administrative_review_documentation = false,
              d.is_milestone_and_measures_documentation = false
MERGE (p)-[r:is_sourced_from]->(d)
ON CREATE SET r.added_date = date('2026-12-07');
