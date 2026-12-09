// ingest_2026-12-07_csu_nondiscrimination_and_injury_sources.cypher
//
// Two groups of governance sources. Sources only: no Principle, derives_from or informs.
//
// A. The current CSU Nondiscrimination Policy and its two Procedures documents.
//    The user supplied the three PolicyStat addresses on 2026-12-07.
//    PolicyStat builds these pages with script, so no text could be fetched to disk.
//    The Webpage nodes carry no raw_text. The user will paste each page into the Source
//    Text box in the app.
//    Read in the browser on 2026-12-07: each page's title, Status (Active), Effective date
//    (3/4/2025), PolicyStat ID and table of contents. The filing rules were NOT read, so
//    the descriptions state only the sections each document contains.
//
// B. Three cases on the injury a plaintiff must show (Article III standing).
//    Kirola and Updike are Ninth Circuit Title II decisions. TransUnion is the Supreme
//    Court's general rule and arose under the Fair Credit Reporting Act, which the
//    description says. Each ruling was checked against the opinion text.
//    Title III standing cases stay out, by the user's decision earlier the same day.
//
// RECON
//   None of these nodes or addresses existed before this file ran.
//   Existing anchor, matched by title:
//     Directive "CSU Nondiscrimination Policy (version effective August 1, 2024, superseded)"
//
// JUDGMENT CALLS
//   - supersedes carries no quote. The basis is the PolicyStat status of each version
//     (Old, effective 8/1/2024 against Active, effective 3/4/2025), not a sentence in
//     either text.
//   - Supreme Court and Ninth Circuit decisions carry authority = binding.

// ---------------------------------------------------------------- A. CSU policy

MERGE (p:Directive {title: "Interim CSU Nondiscrimination Policy (effective March 4, 2025)"})
ON CREATE SET p.unique_id = replace(randomUUID(), '-', ''),
              p.source_institution = "California State University, Office of the Chancellor",
              p.effective_date = date('2025-03-04'),
              p.description = "The current systemwide CSU policy on discrimination, harassment and retaliation based on a protected status. PolicyStat ID 17647883, coded EO 1095, status Active. Its sections cover the prohibited conduct and the policy's applicability, implementation, the applicable complaint procedures, definitions, academic freedom and the duty to report. Two separate Procedures documents set the complaint process."
MERGE (w:Webpage {url: "https://calstate.policystat.com/policy/17647883/latest/"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "Interim CSU Nondiscrimination Policy (PolicyStat 17647883)",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (p)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

MATCH (new:Directive {title: "Interim CSU Nondiscrimination Policy (effective March 4, 2025)"})
MATCH (old:Directive {title: "CSU Nondiscrimination Policy (version effective August 1, 2024, superseded)"})
MERGE (new)-[s:supersedes]->(old)
ON CREATE SET s.added_date = date('2026-12-07'), s.scope = "full",
              s.note = "PolicyStat lists the version effective 8/1/2024 (ID 16328404) with status Old and the version effective 3/4/2025 (ID 17647883) with status Active. Both carry the code EO 1095.";

MERGE (p:Directive {title: "Interim CSU Nondiscrimination Policy: Student Respondent Procedures (effective March 4, 2025)"})
ON CREATE SET p.unique_id = replace(randomUUID(), '-', ''),
              p.source_institution = "California State University, Office of the Chancellor",
              p.effective_date = date('2025-03-04'),
              p.description = "The CSU procedures for a report or complaint under the Interim CSU Nondiscrimination Policy against a student. PolicyStat ID 17650729, status Active. Its sections cover making a report, the university's response to a report, supportive measures, complaints, alternative resolution, investigation under the formal complaint resolution process, hearings, and appeal to the Civil Rights Appeals Unit."
MERGE (w:Webpage {url: "https://calstate.policystat.com/policy/17650729/latest/"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "Interim CSU Nondiscrimination Policy, Student Respondent Procedures (PolicyStat 17650729)",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (p)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

MERGE (p:Directive {title: "Interim CSU Nondiscrimination Policy: Employee and Third-Party Respondent Procedures (effective March 4, 2025)"})
ON CREATE SET p.unique_id = replace(randomUUID(), '-', ''),
              p.source_institution = "California State University, Office of the Chancellor",
              p.effective_date = date('2025-03-04'),
              p.description = "The CSU procedures for a report or complaint under the Interim CSU Nondiscrimination Policy against an employee or a third party. PolicyStat ID 17650990, status Active. Its sections cover making a report, the university's response to a report, supportive measures, complaints, alternative resolution, investigation under the formal complaint resolution process, and appeal to the Civil Rights Appeals Unit."
MERGE (w:Webpage {url: "https://calstate.policystat.com/policy/17650990/latest/"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "Interim CSU Nondiscrimination Policy, Employee and Third-Party Respondent Procedures (PolicyStat 17650990)",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (p)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');

// ---------------------------------------------------------------- B. Injury cases

MERGE (c:Case {title: "Kirola v. City and County of San Francisco (9th Cir. 2017)"})
ON CREATE SET c.unique_id = replace(randomUUID(), '-', ''),
              c.authority = "binding",
              c.legislative_authority = "U.S. Court of Appeals for the Ninth Circuit",
              c.effective_date = date('2017-06-22'),
              c.description = "A Ninth Circuit decision in a class action under Title II of the ADA over access to San Francisco's sidewalks, pools, libraries and parks. It states the injury a Title II plaintiff must show to have Article III standing. No. 14-17521.",
              c.ruling = "The panel held that a Title II plaintiff shows injury in fact by evidence that she encountered an access barrier and either intended to return or was deterred from returning. She need not show that she was deprived of meaningful access to a program in its entirety, which is the standard for relief on the merits. The certified class had standing to challenge facilities the named plaintiff did not visit."
MERGE (d:Document {hash: "8e96e0fe2e41a9fa7f0084f66488dae28ea23dd2"})
ON CREATE SET d.unique_id = replace(randomUUID(), '-', ''),
              d.name = "Kirola v. City and County of San Francisco opinion (No. 14-17521)",
              d.uri_path = "https://cdn.ca9.uscourts.gov/datastore/opinions/2017/06/22/14-17521.pdf",
              d.include_in_report = true,
              d.is_administrative_review_documentation = false,
              d.is_milestone_and_measures_documentation = false
MERGE (c)-[r:is_sourced_from]->(d)
ON CREATE SET r.added_date = date('2026-12-07');

MERGE (c:Case {title: "Updike v. Multnomah County (9th Cir. 2017)"})
ON CREATE SET c.unique_id = replace(randomUUID(), '-', ''),
              c.authority = "binding",
              c.legislative_authority = "U.S. Court of Appeals for the Ninth Circuit",
              c.effective_date = date('2017-08-31'),
              c.description = "A Ninth Circuit decision under Title II of the ADA and Section 504 of the Rehabilitation Act. A deaf man alleged that the State of Oregon and Multnomah County gave him no sign language interpreter at his arraignment or in pretrial detention. It states what a plaintiff must show to seek an injunction. No. 15-35254.",
              c.ruling = "The panel held that standing to seek injunctive relief requires a real and immediate threat of repeated injury. The plaintiff lacked standing for an injunction against the State and the County because any recurrence of the injury was speculative. The panel affirmed in part, reversed in part and remanded."
MERGE (d:Document {hash: "9c1541a3f86b166dfc528b541242f239c9b3c096"})
ON CREATE SET d.unique_id = replace(randomUUID(), '-', ''),
              d.name = "Updike v. Multnomah County opinion (No. 15-35254)",
              d.uri_path = "https://cdn.ca9.uscourts.gov/datastore/opinions/2017/08/31/15-35254.pdf",
              d.include_in_report = true,
              d.is_administrative_review_documentation = false,
              d.is_milestone_and_measures_documentation = false
MERGE (c)-[r:is_sourced_from]->(d)
ON CREATE SET r.added_date = date('2026-12-07');

MERGE (c:Case {title: "TransUnion LLC v. Ramirez (2021)"})
ON CREATE SET c.unique_id = replace(randomUUID(), '-', ''),
              c.authority = "binding",
              c.legislative_authority = "Supreme Court of the United States",
              c.effective_date = date('2021-06-25'),
              c.description = "A Supreme Court decision on the injury a plaintiff must show to sue for damages in federal court over a statutory violation. The case arose under the Fair Credit Reporting Act, not a disability statute, and states the general rule of Article III standing. No. 20-297.",
              c.ruling = "The Court held that only plaintiffs concretely harmed by a defendant's statutory violation have Article III standing to seek damages against that private defendant in federal court. An injury in law is not an injury in fact."
MERGE (w:Webpage {url: "https://www.law.cornell.edu/supremecourt/text/20-297"})
ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
              w.name = "TransUnion LLC v. Ramirez, No. 20-297 (Cornell LII)",
              w.include_in_report = true, w.no_longer_exists = false, w.depreciated = false
MERGE (c)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date('2026-12-07');
