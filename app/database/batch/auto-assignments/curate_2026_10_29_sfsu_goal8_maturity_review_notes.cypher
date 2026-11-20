// curate_2026_10_29_sfsu_goal8_maturity_review_notes.cypher
//
// Date: 2026-10-29
// Why: the maturity review of SF State's goal 8 instruction entries (2025-2026), redone after
// curate_2026_10_29_sfsu_goal8_ins_rectify.cypher added 13 evidence links. Daniel Fontaine
// asked for each recommendation to be filed as a Note on the entry it belongs to.
//
// What it writes: 18 Notes, three per entry across 8.1, 8.3, 8.11, 8.12, 8.13 and 8.14-ins,
// one per recommendation. Each note is attached by has_note to its YearSuccessEvidence and by
// created_by to Daniel Fontaine.
//
// Sections:
//   1. The notes, as one UNWIND list
//
// Not done here, on purpose:
//   - include_in_report = false on every note. These are routes to the next level, written for
//     the campus owners, not evidence. The report already renders Recommendation nodes, and a
//     report-visible note that says "write the process down" would read as a finding against
//     the campus. Flip the flag per note if one should show.
//   - No Recommendation nodes. Filing them is a separate offer in the review.
//   - No admin_review_note, no admin_review_description, no status_is change.
//
// Idempotent: MERGE on Note.name, which is unique-indexed. Content goes in ON CREATE SET.

UNWIND [
  // 8.1-ins
  {y: "2025-2026-8.1-ins-sfsu", n: 1,
   c: "Maturity review recommendation 1 of 3 (2026-10-29, D. Fontaine): collect the accessibility messages leadership has already sent and record them as a schedule. Ask whether the President, Provost or CIO wrote to the campus about the April 2026 Title II deadline. Record the sender, audience and timing of each message, including Academic Technology's notice emails to instructors and its per-department reports to chairs and deans. A recorded schedule is the common practice Defined requires."},
  {y: "2025-2026-8.1-ins-sfsu", n: 2,
   c: "Maturity review recommendation 2 of 3 (2026-10-29, D. Fontaine): name who owns the communication campaign. Each item listed on this indicator has an owner for its own purpose, and nobody answers for accessibility messaging."},
  {y: "2025-2026-8.1-ins-sfsu", n: 3,
   c: "Maturity review recommendation 3 of 3 (2026-10-29, D. Fontaine): take the SF State Academic Continuity Plan, the Administrative Review Process and the Inclusion Pilot Project off this indicator. None of them is communication, and none has a rating or a written reason."},

  // 8.3-ins
  {y: "2025-2026-8.3-ins-sfsu", n: 1,
   c: "Maturity review recommendation 1 of 3 (2026-10-29, D. Fontaine): publish the Academic Technology documentation catalog as the one process document covering creating, selecting, adopting and remediating. Selecting and adopting evidence covers tools and timing, not how faculty judge whether a textbook or publisher material is accessible, so the catalog should say how. A. Roderick's six-to-eight-week estimate from 2026-08-20 has passed, and C. Alvarado reported on 2026-10-26 that nothing is public yet. Ask for a delivery date."},
  {y: "2025-2026-8.3-ins-sfsu", n: 2,
   c: "Maturity review recommendation 2 of 3 (2026-10-29, D. Fontaine): bring the CEETL and Academic Technology guidance together. CEETL's courses should link to the Academic Technology catalog once it is published. This continues the open recommendation to merge the two."},
  {y: "2025-2026-8.3-ins-sfsu", n: 3,
   c: "Maturity review recommendation 3 of 3 (2026-10-29, D. Fontaine): ship the online tutorials and videos Academic Technology announced at ATAC on 2026-09-08. One video already exists, Why Replace a PDF? in Renovate & Elevate in Canvas, so the modality recommendation is partly addressed rather than open."},

  // 8.11-ins
  {y: "2025-2026-8.11-ins-sfsu", n: 1,
   c: "Maturity review recommendation 1 of 3 (2026-10-29, D. Fontaine): obtain the 2024 and 2025 New Faculty Foundation agendas. A. Chaudhuri committed to sending them on 2026-08-20 and they are not on file. Three years of agendas show a standard practice."},
  {y: "2025-2026-8.11-ins-sfsu", n: 2,
   c: "Maturity review recommendation 2 of 3 (2026-10-29, D. Fontaine): collect New Faculty Foundation attendance records. The claim that every new faculty member attends needs a record behind it."},
  {y: "2025-2026-8.11-ins-sfsu", n: 3,
   c: "Maturity review recommendation 3 of 3 (2026-10-29, D. Fontaine): decide what DPRC presents at New Faculty Foundation, and name who makes that decision. DPRC gave no formal presentation in 2026."},

  // 8.12-ins
  {y: "2025-2026-8.12-ins-sfsu", n: 1,
   c: "Maturity review recommendation 1 of 3 (2026-10-29, D. Fontaine): write down how Academic Technology and CEETL divide faculty development work, and link JEDI PIE to it. The decision exists, with Academic Technology handling course-shell accessibility and CEETL handling course design. The plan to document it has not started."},
  {y: "2025-2026-8.12-ins-sfsu", n: 2,
   c: "Maturity review recommendation 2 of 3 (2026-10-29, D. Fontaine): turn the participation numbers into records. The figure of about 50 faculty completing the Universal Design 3.0 module was stated in a meeting. Record the fall UDL Teaching Square's participant count against its target of 20."},
  {y: "2025-2026-8.12-ins-sfsu", n: 3,
   c: "Maturity review recommendation 3 of 3 (2026-10-29, D. Fontaine): name the staff time behind accessibility in faculty development. Teaching Square stipends are funded, 12 by a grant the co-leads hold with CSU Stanislaus and about 8 by CEETL. No CEETL position description on record names the work."},

  // 8.13-ins
  {y: "2025-2026-8.13-ins-sfsu", n: 1,
   c: "Maturity review recommendation 1 of 3 (2026-10-29, D. Fontaine): write process documents for the Canvas LTI review, the Canvas remediation workflow and caption requests, and store them where the campus can find them. Attach the tracking spreadsheet the remediation work reports from. Update the remediation description, which still says the work will begin in spring 2026. Caption requests arrive with no form today. This is the one gap between Defined and Established on this indicator."},
  {y: "2025-2026-8.13-ins-sfsu", n: 2,
   c: "Maturity review recommendation 2 of 3 (2026-10-29, D. Fontaine): decide what replaces BuyIT for the Canvas LTI accessibility review before BuyIT retires. A. Roderick said on 2026-10-26 that the retirement removes the control, and publisher tools ordered through the bookstore already bypass it."},
  {y: "2025-2026-8.13-ins-sfsu", n: 3,
   c: "Maturity review recommendation 3 of 3 (2026-10-29, D. Fontaine): put the remediation staffing on record. C. Alvarado reported that Kevin Connor's position description includes Canvas remediation, and that position description should be on file. Record who runs DesignPLUS and how its license is funded."},

  // 8.14-ins
  {y: "2025-2026-8.14-ins-sfsu", n: 1,
   c: "Maturity review recommendation 1 of 3 (2026-10-29, D. Fontaine): write down the training route for new remediation staff. Say which courses a new student worker or designer takes, in what order, and who signs off. The SFBRN Equidox training, the California Community Colleges Accessibility Center courses and the CSU WebAIM training are the pieces already in hand."},
  {y: "2025-2026-8.14-ins-sfsu", n: 2,
   c: "Maturity review recommendation 2 of 3 (2026-10-29, D. Fontaine): record who on the Academic Technology remediation team has completed each course."},
  {y: "2025-2026-8.14-ins-sfsu", n: 3,
   c: "Maturity review recommendation 3 of 3 (2026-10-29, D. Fontaine): record the funding decision and decide whether to restart the on-hold plan to include ATI training in onboarding for instructional designers. Every course in hand is free, so missing funding does not block Defined."}
] AS r
MATCH (y:YearSuccessEvidence {year_identifier: r.y})
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n:Note {name: "sfsu-maturity-review-rec" + toString(r.n) + "-oct-2026-yse:" + r.y})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.content = r.c,
              n.date_created = date("2026-10-29"),
              n.depreciated = false,
              n.include_in_report = false
MERGE (y)-[:has_note]->(n)
MERGE (n)-[:created_by]->(p);
