# Interview: SFSU Academic Technology and Faculty Development, Evidence Summary accuracy review
graph: c86645ebf546459c9435a2d74f7e037d
prepared 2026-11-16 · sfsu · Instructional Materials · reporting year 2025-2026 · meeting date TBD

## Purpose

Academic Technology (AT) and CEETL read the 2025-2026 Evidence Summaries and reported accuracy
problems they have not yet named. This meeting collects those problems claim by claim. The
evidence gets corrected after the meeting, through `/ontology-ingest` on the transcript. Nothing
changes in the room.

Each summary below is split into numbered claims, such as **8.13.c4** (indicator 8.13-ins,
claim 4). Every correction recorded against a claim number routes to one graph change at
ingest. A correction with no claim number has to be matched by hand.

Room: Andrew Roderick (AVP Academic Technology), Cristian Alvarado (ET Services Lead, Canvas
admin), Kevin Connor (Instructional Designer/Technologist II), Anoshua Chaudhuri (Senior
Director, CEETL). Invite as needed: Angie Petty (Instructional Designer, CEETL courses on 4.1,
5.14, 6.4, 8.12), Ash Klein (Info Tech Consultant, owns the CPaGE Canvas processes on 5.11, 6.4,
6.5, 7.5, 8.3), Julie Paulson (Director of Disability Studies, on 8.11).

## Before the meeting (Daniel)

- [ ] **Confirm which text the team read.** Find the date the summaries went out. The goal 8
  summaries were rewritten on 2026-10-29. If the team received them before that date, they read
  the earlier text, which survives in the comments of
  `app/database/batch/auto-assignments/curate_2026_10_29_sfsu_goal8_evidence_summaries_status.cypher`.
  A complaint about old text may already be fixed.
- [ ] **Fix the year boundary.** Several claims describe summer and fall 2026 work. The
  2026-10-29 rewrite counted summer 2026 DesignPLUS onboarding and excluded August 2026 work.
  Decide where 2025-2026 ends before the room argues it claim by claim.
- [ ] **Admin review state.** 7.3-ins and 7.5-ins have `administrative_review_complete=true`.
  Correcting either summary reopens a closed review. The other 21 entries are
  `ready_for_admin_review=true`.
- [ ] **Loose minutes node.** `SFSU Inst End of year check in` (361adb97017f458babf06ef4e9860f75)
  has no meeting date and is not ingested. The 10/26 check-in was ingested under a separate node
  (0ececcf791cd44a0a32aa5f108250b4d). Decide whether the first node is a duplicate.
- [ ] **Bring the 10/26 promises.** The documentation catalog, the DesignPLUS one-pager, the
  student-worker training model and the Verbit contract terms were all owed at the 10/26
  check-in. Each one changes a claim below if it has arrived.

## How to record a correction (the ingest contract)

Say the claim number and a code out loud, then the correct statement and its source. Example:
*"8.13 claim 4, FACT. The request form went live in September. Cristian will send the link."*

| Code | The room says | Ingest writes |
|---|---|---|
| OK | The claim stands | Nothing. The minutes record the confirmation. |
| FACT | The claim is wrong | An attributed Note on the YSE, and a summary rewrite that cites the Note |
| YEAR | True, but outside 2025-2026 | Remove the claim from the summary. A Note on the 2026-2027 YSE if the work continues. |
| WHO | Wrong person, owner or unit | Fix the `owned_by` or `implements` edge, and rewrite the summary |
| LINK | An implementation is wired to the wrong indicator, or is missing | Add or remove `is_evidence_for`, checked through `/implementation-rectify` |
| OVER | Testimony stated as a record | Reword the claim as attributed testimony. An `artifact_request` Query for the record. |
| MISS | Evidence the summary leaves out | A Note, or a new Document or implementation. An `artifact_request` Query if someone promises a document. |
| WORD | True, but unfit for a public report | A summary rewrite only |
| LEVEL | The room disputes the status level | A Note for admin review. Status does not move at ingest. |

Rules for the room.
- Ask the open question first. Let the team name its problems before reading any pre-check
  aloud. The pre-checks below are Daniel's reading of the graph, and reading them first steers
  the answer.
- A correction stated in the room is testimony. It becomes an attributed Note. A correction
  that should carry the report needs a document behind it, so ask "can you send that?" every
  time.
- Tag the speaker for each correction that comes from someone other than the claim's subject.
- Say the campus when talk moves to Sonoma, East Bay or SFBRN.
- Do not agree to a level in the room. Agree on the facts. The level follows at
  `/maturity-status-reviewer`.

## Opening (10 min)

1. Identity round. Full name, title, department, and community (Academic Technology or
   Faculty Development) for each person present.
2. Ask, and record every answer against a claim number:
   - "Which summaries did you find wrong, and which sentence in each?"
   - "Is any claim wrong in a way that recurs across summaries, such as a name, a number or a
     date?"
   - "Is anything missing that you expected to see?"
3. Walk the ledger below only for the indicators the team raised, then for the pre-checked
   claims the team did not raise.

## Patterns the graph already shows

Daniel's read of the graph against the summaries, for use after the team's own list. Each item
is a question until the room answers it.

- **Already fixed on 2026-11-16.** Batch
  `curate_2026_11_16_sfsu_ins_summary_contradictions.cypher` corrected seven summaries the
  graph contradicted. 4.1 and 7.5 now name the owners the graph holds. 5.11, 5.14 and 5.15 now
  list the implementations actually wired. 7.5 now gives the spring 2026 course count instead of
  a per-term figure. The fall 2026 claims in 5.13 and 6.8 are gone. If the team objected to any
  of these sentences, show them the corrected text first. The old text is in the batch file.
- **Out-of-year work still in.** The summer 2026 DesignPLUS pilot in 5.16, 6.5 and 7.3, and the
  summer 2026 PDF work in 5.13, wait on the year-boundary decision.
- **CPaGE and AT.** 6.4.c3 and 6.4.c7 call the CPaGE Canvas processes part of AT. The 8.3
  rewrite calls CPaGE the College of Professional and Global Education. The graph lists Ash
  Klein as owner and the Academic Technology community as accountable, with no department for
  Ash. Is CPaGE work part of AT?
- **Summaries that disagree with each other.** Canvas Bot scans on accommodation request in 4.5,
  and accommodation-triggered review is not operating in 6.7. Follett sends adoption messages
  each term in 1.1 and 1.2, and nobody has sent reminders since COVID in 8.3.
- **6.2 implementers.** 6.2.c6 names Andrew Roderick and Daniel Fontaine. The graph links only
  Andrew to 6.2. Which record is wrong?
- **Testimony stated as fact.** "AT routes every LTI request through BuyIT" (5.16, 4.11). The
  8.13 rewrite already notes that no review record supports the claim.
- **Two summary generations.** The goal 4 to 7 summaries predate the 2026-10-29 claim check.
  They list implementations by count and close on "X implements" sentences. Goal 8 passed the
  check. Expect most corrections in goals 4 to 7.
- **Reporting exposure.** 7.5 still carries three retired guidance links. 5.11, 5.15, 5.16 and
  6.9 each carry the retired SF State Accessible Technology Procurement Process.

## Open questions to settle live (existing Query nodes)

- [ ] How will the DPRC inform AT that a course needs to be made accessible? (policy_decision,
  6.2-ins, 62029013177f475b942492a928ff658b)
- [ ] Will Academic Technology provide written documentation of its Canvas remediation process,
  standards and student-worker training? (artifact_request, 6.8-ins,
  846feb653ff34ca1a04f5c40137303c7)
- [ ] Will Academic Technology share the PDF remediation tool's code once development is
  finished? (artifact_request, 5.13-ins, 1da59536a1244732ad96f0d6391b76e5)
- [ ] Will SFBRN provide shared cloud (AWS) hosting for the CSUEB AI document remediation
  platform? (resource_request, 2025-2026-sfsu-ins, f9d8aa83-6316-4b82-9b5c-da4aa6c6e9a8)

## Artifacts that would turn testimony into records

Ask for each one when its claim comes up.
- [ ] Export of LTI tool requests reviewed through BuyIT in 2025-2026 → 4.11.c1, 5.16.c1, 8.3, 8.13
- [ ] Spring and summer 2026 UDOIT course scores, and the remediation spreadsheet → 6.8, 8.3, 8.13
- [ ] Kevin Connor's position description, remediation section → 5.13.c2, 6.8.c1
- [ ] AT documentation catalog URL → 4.3.c3, 7.5, 8.3
- [ ] DesignPLUS one-pager, and the pilot video URLs → 6.5, 7.3
- [ ] JEDI PIE Slice 2 completion count → 4.1.c2, 8.12
- [ ] August 2025 New Faculty Foundation agenda or presenter name → 8.11
- [ ] Verbit contract (date, term, signer, coverage) → 5.11, 8.13
- [ ] AT student-worker training model, including the Equidox training record → 8.14

## Claim ledger

Mark each claim with a code from the table above. A claim left unmarked counts as not reached.
It is not confirmed.

### Canvas content, remediation and evaluation (Academic Technology)

#### 4.3-ins, currently Defined (ready for admin review)

> Develop a process and document specific guidelines and procedures for creating accessible course content hosted in the campus LMS.

Evidence on hand: 5 live links, 2 retired, 4 of 5 notes in the report, 0 recommendations. Implementers in the graph: Kevin Connor, Daniel Fontaine, Angie Petty.

- [ ] **4.3.c1** Five implementations address accessible course content in Canvas, among them public accessibility guidance, AT's Canvas remediation process, the Accessible Media Quick Converter and CEETL courses.
  - *Check:* Five live links plus two retired guidance links. Are the five the right five?
- [ ] **4.3.c2** Canvas Studio now supports professional captioning through Verbit.
  - *Check:* Is Verbit captioning in scope for 4.3, which asks about content guidelines? It is wired to 5.11 and 8.13.
- [ ] **4.3.c3** AT is building an accessibility training portal, but nothing is public yet.
  - *Check:* Is this the documentation catalog? Published yet, and at what URL?
- [ ] **4.3.c4** AT is not initially collaborating with CEETL on training during the current organizational transition.
  - *Check:* Source and date of this claim? CEETL described an AT/CEETL handoff as a plan in August 2026. Is the claim still true, and does it belong in a public summary?
- Missing from the summary? ______

#### 5.13-ins, currently Defined (ready for admin review)

> Developed a process for creating, selecting, adopting, and remediating digital content: documents (word processor produced, spreadsheets, presentation software, PDF).

Evidence on hand: 2 live links, 1 retired, 3 of 5 notes in the report, 0 recommendations. Implementers in the graph: Kevin Connor, Daniel Fontaine.

- [ ] **5.13.c1** AT's Canvas remediation process addresses document accessibility on a rolling basis, starting with sections over 100 students.
- [ ] **5.13.c2** Kevin Connor runs day-to-day remediation (in his position description) with six student workers.
  - *Check:* Is the position description on file? Can AT send the relevant section? Confirm the count and the term.
- [ ] **5.13.c3** PDF work began in summer 2026 using a two-pass approach: Adobe Acrobat first, Equidox for anything Acrobat cannot handle.
  - *Check:* Summer 2026 sits at the edge of the reporting year. Did any PDF remediation run before the year closed?
- [ ] **5.13.c4** Cross-campus comparison with Sonoma confirmed the same process at different scale.
  - *Check:* Does this claim belong in an SF State summary?
- [ ] **5.13.c5** The Accessible Media Quick Converter provides SensusAccess conversion.
- [ ] **5.13.c6** Most flagged files are PDFs accumulated over years.
- [ ] **5.13.c7** Whiteboard images and math formulas have no remediation path.
- Missing from the summary? ______

#### 6.7-ins, currently Defined (ready for admin review)

> Developed a process to conduct regularly scheduled accessibility evaluations using automated tools and manual techniques to identify course content that requires remediation.

Evidence on hand: 2 live links, 0 retired, 2 of 5 notes in the report, 0 recommendations. Implementers in the graph: Cristian Alvarado, Daniel Fontaine.

- [ ] **6.7.c1** AT scanned spring 2026 Canvas courses with UDOIT and raised average accessibility scores from about 71% to the 80s by summer.
- [ ] **6.7.c2** Batch UDOIT scans run each term, fixing missing alt text, wrong heading levels, insufficient color contrast, and decorative text styled as headings.
  - *Check:* Every term since when? Which terms ran in 2025-2026?
- [ ] **6.7.c3** DPRC's Canvas Bot runs daily scans for courses where a student has requested accommodation, giving alt media staff immediate access to flagged files.
  - *Check:* DPRC's tool, in an AT summary. 4.5 says Canvas Bot scans on accommodation request. The last sentence says accommodation-triggered review is not operating. Which is true?
- [ ] **6.7.c4** Cristian Alvarado and Daniel Fontaine implement, and Kevin Connor with six student workers staff the remediation the evaluations trigger.
- [ ] **6.7.c5** No manual evaluation method exists.
  - *Check:* Do AT staff or student workers check anything by hand that UDOIT misses?
- [ ] **6.7.c6** No written scan schedule is on record.
  - *Check:* Has a schedule been written since?
- [ ] **6.7.c7** SF State's longstanding accommodation-triggered course review, where enrollment by a student with an accommodation triggers an accessibility review, is not currently operating.
- Missing from the summary? ______

#### 6.8-ins, currently Defined (ready for admin review)

> Develop a process to prioritize and remediate inaccessible course content.

Evidence on hand: 3 live links, 0 retired, 8 of 10 notes in the report, 0 recommendations. Implementers in the graph: Cristian Alvarado, Kevin Connor, Daniel Fontaine.

- [ ] **6.8.c1** Kevin Connor runs day-to-day Canvas remediation with the work in his position description.
- [ ] **6.8.c2** Six student workers help, three doing most of the work at the help desk between customers.
  - *Check:* Confirm.
- [ ] **6.8.c3** AT inherited Canvas remediation in spring 2026 and runs batch UDOIT scans, random student-designer assignment, mail-merge faculty notifications, and rescans on completion.
- [ ] **6.8.c4** The spreadsheet of record feeds per-department reports for chairs and deans.
  - *Check:* The 10/29 check found this overstated. Do the reports go to chairs and deans routinely, or only on request?
- [ ] **6.8.c5** Spring 2026 covered about 4,000 courses and summer 862.
  - *Check:* Confirm both numbers. Is there an export?
- [ ] **6.8.c6** Post-remediation UDOIT scores trend in the mid-to-high 80s.
- [ ] **6.8.c7** PDF remediation has run on test courses only.
  - *Check:* Still true?
- [ ] **6.8.c8** The Accessible Media Quick Converter handles format conversion.
- [ ] **6.8.c9** AT is pursuing the CSUEB AI document remediation platform at the SFBRN level rather than hosting it at SF State alone.
  - *Check:* Open Query: Will SFBRN host the platform on AWS? Any update?
- [ ] **6.8.c10** Whiteboard images and math formulas have no remediation path.
- [ ] **6.8.c11** A plan to maintain a shared ATI materials repository is on hold.
- Missing from the summary? ______

#### 6.4-ins, currently Defined (ready for admin review)

> Developed a process to facilitate the review and remediation of the accessibility of online courses before posting.

Evidence on hand: 4 live links, 0 retired, 3 of 4 notes in the report, 0 recommendations. Implementers in the graph: Kevin Connor, Ash Klein, Daniel Fontaine, Angie Petty.

- [ ] **6.4.c1** AT and CEETL run multiple concurrent faculty development courses in the LMS across semesters, among them Excellence in Online Pedagogies, Renovate and Elevate in Canvas, and Universal Design for Learning.
- [ ] **6.4.c2** Each course has run for multiple semesters with AT and CEETL facilitators.
  - *Check:* Which terms in 2025-2026? Enrollment or completion counts?
- [ ] **6.4.c3** AT's internal CPaGE processes target 85% accessibility on course shells using the built-in Canvas checker, with student assistants checking tags.
  - *Check:* CPaGE is the College of Professional and Global Education, and Ash Klein owns the process. Is it an AT process? The 8.3 rewrite names CPaGE correctly.
- [ ] **6.4.c4** AT does not push QLT or Quality Matters; Andrew Roderick sees UDL 3.0 as a stronger pedagogical basis.
  - *Check:* Quote or paraphrase? Andrew to confirm the wording for a public report.
- [ ] **6.4.c5** DPRC no longer has resources to support course accessibility reviews.
  - *Check:* Whose claim, and when? It is a DPRC fact in an AT summary.
- [ ] **6.4.c6** Kevin Connor, Ash Klein, Daniel Fontaine, and Angie Petty implement.
  - *Check:* Right names?
- [ ] **6.4.c7** CPaGE practices operate within AT and are not campus-wide.
- [ ] **6.4.c8** A plan to verify accessibility information in AT/CEETL courses is on hold.
- Missing from the summary? ______

#### 5.11-ins, currently Defined (ready for admin review)

> Developed a process for creating, selecting, adopting, and remediating audio and video assets.

Evidence on hand: 5 live links, 3 retired, 2 of 4 notes in the report, 0 recommendations. Implementers in the graph: Kevin Connor, Alex Cherian, Ash Klein, Daniel Fontaine, Cristian Alvarado.

- [ ] **5.11.c1** Four active implementations address audio and video accessibility: Canvas Studio professional captioning through Verbit (deployed this year), JEDI PIE, the Accessible Media Quick Converter, and CPaGE processes.
- [ ] **5.11.c2** Cristian Alvarado operates the Verbit integration and handles one-off caption requests.
  - *Check:* The Verbit service lists two owners, Cristian and Dalice Stogden (DPRC). Which one is right, or do both hold a part?
- [ ] **5.11.c3** Kevin Connor, Alex Cherian, Ash Klein, and Daniel Fontaine also implement.
  - *Check:* Alex Cherian runs BATV captioning in the Library. Does his work belong on this instructional indicator?
- [ ] **5.11.c4** CPaGE targets 85% accessibility on course shells using the built-in Canvas checker, and student assistants check tags and auto-tag PDFs.
- [ ] **5.11.c5** DPRC has referred two faculty whose captioning needs it could not meet.
  - *Check:* Testimony. When, and is there a record?
- [ ] **5.11.c6** The expanded Verbit contract is in progress.
  - *Check:* Contract status? Signed date, term, signer. Did faculty access start inside 2025-2026?
- [ ] **5.11.c7** The service covers captions only.
- [ ] **5.11.c8** No audio description capability exists.
- Missing from the summary? ______

### Tools, LTIs and selection (Academic Technology)

#### 4.11-ins, currently Initiated (ready for admin review)

> Developed a process to review the accessibility of faculty-maintained websites or web applications, whether hosted on the campus domain or elsewhere

Evidence on hand: 2 live links, 0 retired, 1 of 1 notes in the report, 0 recommendations. Implementers in the graph: Cristian Alvarado, Andrew Roderick.

- [ ] **4.11.c1** AT manages accessibility for faculty web applications used in instruction and assesses compliance at procurement.
  - *Check:* Testimony. The BuyIT gate has no review record on file (see 8.13). Can AT export one?
- [ ] **4.11.c2** Third-party tools that faculty select outside AT's support still require review, and some publisher tools bundled with textbook packages bypass that review entirely.
  - *Check:* Which publisher tools, and how many courses use them?
- [ ] **4.11.c3** The campus is examining options but has no documented process.
  - *Check:* The indicator also covers faculty-maintained websites. Does anyone review those?
- Missing from the summary? ______

#### 5.14-ins, currently Initiated (ready for admin review)

> Developed a process for creating, adopting, implementing, and remediating emerging instructional technologies.

Evidence on hand: 3 live links, 0 retired, 1 of 2 notes in the report, 0 recommendations. Implementers in the graph: Angie Petty.

- [ ] **5.14.c1** CEETL's Excellence in Online Pedagogies course covers emerging technology accessibility, adapting the Quality Matters Bridge to Quality guide.
- [ ] **5.14.c2** Angie Petty implements.
  - *Check:* Is Angie the right name, or does AT own this indicator?
- [ ] **5.14.c3** Two procurement controls also apply to new tools.
- [ ] **5.14.c4** Cristian Alvarado reported that Academic Technology sends each Canvas LTI request through a BuyIT accessibility review, and no review record supports the report.
- [ ] **5.14.c5** The SFBRN CSUBuy IT Accessibility Review Procedure sets the queue rules for procurement accessibility reviews.
- Missing from the summary? ______

#### 5.15-ins, currently Initiated (ready for admin review)

> Developed a process for creating, selecting, adopting, and remediating publisher created content.

Evidence on hand: 5 live links, 1 retired, 4 of 6 notes in the report, 0 recommendations. Implementers in the graph: Daniel Fontaine.

- [ ] **5.15.c1** The SF State Accessible Technology Procurement Process is retired.
- [ ] **5.15.c2** Five current practices apply to publisher content.
- [ ] **5.15.c3** Academic Technology reviews Canvas LTI requests in BuyIT.
- [ ] **5.15.c4** The SFBRN CSUBuy IT Accessibility Review Procedure governs procurement reviews.
- [ ] **5.15.c5** Policy S08-249 requires faculty to adopt textbooks in time for DPRC to convert them.
- [ ] **5.15.c6** CEETL's courses tell faculty to check publisher materials with the Canvas accessibility checker.
- [ ] **5.15.c7** Pearson Revel has a TAAP on file.
- [ ] **5.15.c8** Daniel Fontaine implements.
- [ ] **5.15.c9** Faculty request publisher tools through the bookstore, which bypasses procurement.
- [ ] **5.15.c10** AT moved LTI installs into BuyIT over several years, but BuyIT's retirement removes that control.
  - *Check:* Retirement date? Has a replacement been named?
- [ ] **5.15.c11** A plan for AT and DPRC to extend BuyIT to publisher tools was abandoned.
- [ ] **5.15.c12** Procurement reviews a basic VPAT at acquisition.
  - *Check:* Who in procurement, and is there a record?
- [ ] **5.15.c13** DPRC remediation remains accommodation-only.
- Missing from the summary? ______

#### 5.16-ins, currently Defined (ready for admin review)

> Developed a process for creating, selecting, adopting, and remediating learning and engagement tools.

Evidence on hand: 2 live links, 1 retired, 2 of 3 notes in the report, 1 recommendations. Implementers in the graph: Andrew Roderick, Mantasha Lakdawala, Daniel Fontaine, Cristian Alvarado.

- [ ] **5.16.c1** AT routes every LTI request through BuyIT for accessibility review, operated by Andrew Roderick, Mantasha Lakdawala, Cristian Alvarado, and Daniel Fontaine.
  - *Check:* Testimony (Cristian, October 2026). Can AT export a list of LTI reviews from 2025-2026? What is Mantasha's role in LTI review? Not on any other record for this indicator.
- [ ] **5.16.c2** The BuyIT/TAAP process includes a checkbox for course-related purchases that triggers a more detailed review.
  - *Check:* Does the checkbox exist on the current BuyIT form? Screenshot?
- [ ] **5.16.c3** DesignPLUS was piloted over summer 2026 with 12 faculty who each redesigned at least one fall course.
  - *Check:* Summer 2026 pilot. Did it start before the year closed?
- [ ] **5.16.c4** Pilot faculty recorded showcase videos published on the DesignPLUS webpage.
- [ ] **5.16.c5** AT is running a longitudinal evaluation with faculty sponsor Chris Bettinger comparing DesignPLUS and non-DesignPLUS courses.
  - *Check:* Evaluation status and any interim result?
- [ ] **5.16.c6** DesignPLUS includes an accessibility checker that flags issues inside the design flow.
- [ ] **5.16.c7** The CSU is considering DesignPLUS for its standard licensed tool package.
  - *Check:* Source? Who at the Chancellor's Office?
- [ ] **5.16.c8** BuyIT is the only step that puts an LTI request in front of accessibility review, and no replacement has been named for its retirement.
- Missing from the summary? ______

#### 6.2-ins, currently Initiated (ready for admin review)

> Developed a process for selecting, authoring, and procuring accessible course materials.

Evidence on hand: 6 live links, 1 retired, 3 of 5 notes in the report, 0 recommendations. Implementers in the graph: Andrew Roderick.

- [ ] **6.2.c1** The campus course syllabus policy references DPRC but does not link to accessibility information.
  - *Check:* Still true for the current syllabus policy?
- [ ] **6.2.c2** The campus course review and approval process refers to accessibility requirements but does not include a link to the course accessibility checklist on the page itself.
  - *Check:* Which process and page? URL?
- [ ] **6.2.c3** JEDI PIE addresses accessible course materials as part of its disability justice certificate.
- [ ] **6.2.c4** No formal route exists for DPRC to notify AT that a course needs remediation; requests arrive by email.
- [ ] **6.2.c5** Cristian Alvarado and Christina Passmore are working out the details of a notification process, including filtering which DPRC accommodation types are relevant to digital materials.
  - *Check:* Open Query: How will the DPRC inform AT that a course needs to be made accessible? Settle it live.
- [ ] **6.2.c6** Andrew Roderick and Daniel Fontaine implement.
  - *Check:* The graph lists only Andrew as implementer.
- [ ] **6.2.c7** One implementation (Public Instructions and Checklists about Digital Course Accessibility) is retired.
- [ ] **6.2.c8** A plan to include accessibility information in the course approval process is on hold.
  - *Check:* Still on hold?
- Missing from the summary? ______

#### 6.9-ins, currently Initiated (ready for admin review)

> Develop Equally Effective Alternate Access Plans (EEAAPs) that address how the campus will ensure equal access for individuals with disabilities to LMS container and integrations (learning tools interoperability [LTI]) stored within the university approved LMS and other platforms.

Evidence on hand: 2 live links, 1 retired, 1 of 3 notes in the report, 0 recommendations. Implementers in the graph: Daniel Fontaine, Cristian Alvarado.

- [ ] **6.9.c1** One TAAP exists (Pearson Revel).
  - *Check:* Pearson Revel is the only TAAP on file. Any LMS or LTI plan since?
- [ ] **6.9.c2** The SFBRN CSUBuy IT Accessibility Review Procedure operates with documented cross-campus queue rules, a 30-day pickup SLA for unassigned reviews, reviewer triage heuristics, standard communication templates, and a rule of three for unresponsive requesters.
  - *Check:* This sentence describes the SFBRN procedure, not SF State AT. Keep it here?
- [ ] **6.9.c3** People are directed to BuyIT for LTI accessibility review, but no campus policy requires publisher tools to go through BuyIT.
- [ ] **6.9.c4** Faculty request publisher tools through the bookstore, which bypasses the review entirely.
- [ ] **6.9.c5** The retired SF State Accessible Technology Procurement Process has no active replacement.
- [ ] **6.9.c6** No Equally Effective Alternate Access Plan exists for the LMS or its integrations.
  - *Check:* Still true?
- [ ] **6.9.c7** A plan for campus-wide TAAP implementation including ITS, DPRC, HR, and Colleges is not started.
- [ ] **6.9.c8** A plan for clearer EEAAP instructions for LTI is on hold.
- Missing from the summary? ______

### Resources for faculty (CEETL and Academic Technology)

#### 4.1-ins, currently Defined (ready for admin review)

> Develop a process to promote the posting of instructional materials to the university approved LMS and other platforms.

Evidence on hand: 5 live links, 1 retired, 3 of 4 notes in the report, 5 recommendations. Implementers in the graph: Kevin Connor, Angie Petty, Daniel Fontaine, Anoshua Chaudhuri.

- [ ] **4.1.c1** LMS Promotional Materials and the JEDI PIE certificate series address posting instructional materials to Canvas.
  - *Check:* LMS Promotional Materials has no owner in the graph. Who maintains those pages?
- [ ] **4.1.c2** About 50 faculty have completed Slice 2 of JEDI PIE, which carries UDL 3.0 content sourced from ATI websites across the CSU system.
  - *Check:* Testimony (Chaudhuri, August 2026). Is there a completion count on file?
- [ ] **4.1.c3** Public guidance about using the LMS exists in several places.
- [ ] **4.1.c4** No internal process document governs the activity.
- [ ] **4.1.c5** Cristian Alvarado owns Academic Technology's public guidance on Canvas course accessibility.
- [ ] **4.1.c6** Andrew Roderick owns the DesignPLUS rollout, and Anoshua Chaudhuri owns JEDI PIE.
- [ ] **4.1.c7** The record names no owner for LMS Promotional Materials.
  - *Check:* LMS Promotional Materials has no owner in the graph. Who maintains those pages?
- Missing from the summary? ______

#### 6.5-ins, currently Defined (ready for admin review)

> Developed a process for faculty and instructional staff to incorporate accessibility at the time of course redesign.

Evidence on hand: 7 live links, 0 retired, 8 of 12 notes in the report, 4 recommendations. Implementers in the graph: Andrew Roderick, Ash Klein, Anoshua Chaudhuri.

- [ ] **6.5.c1** Seven implementations address accessibility at course redesign, among them JEDI Teaching Square, the Accessible Syllabus Tool, JEDI PIE, AT's internal CPaGE processes, and DesignPLUS.
- [ ] **6.5.c2** DesignPLUS was piloted over summer 2026 with 12 faculty who each redesigned at least one fall course.
  - *Check:* Summer 2026. Did the pilot start before the year closed?
- [ ] **6.5.c3** Pilot faculty recorded showcase videos published on the DesignPLUS webpage.
- [ ] **6.5.c4** AT treats DesignPLUS as an emergent, roughly three-year capacity project rather than core practice.
- [ ] **6.5.c5** Andrew Roderick committed to producing a one-pager documenting DesignPLUS's accessibility value, but no documentation has been delivered.
  - *Check:* Delivered since 2026-10-26? If yes, the claim is out of date.
- [ ] **6.5.c6** AT is running a longitudinal evaluation with faculty sponsor Chris Bettinger comparing DesignPLUS and non-DesignPLUS courses.
- [ ] **6.5.c7** The JEDI Teaching Square is co-led by Julie Paulson through a CSU Stanislaus grant focused on neurodivergence and course-redesign accessibility.
  - *Check:* The Teaching Square starts fall 2026 per the 8.12 rewrite. Does it count for 2025-2026?
- [ ] **6.5.c8** CEETL funds about 8 additional participants to reach a cohort of 20.
  - *Check:* Confirm the number and the budget source.
- [ ] **6.5.c9** The Accessible Syllabus Tool is supported but not promoted.
  - *Check:* The tool has no owner in the graph. Who supports it?
- [ ] **6.5.c10** CPaGE practices operate within one unit.
- [ ] **6.5.c11** No pre- or post-redesign metrics exist.
- [ ] **6.5.c12** The budget element of this indicator is unmet.
  - *Check:* Is any budget allocated to accessibility at redesign?
- Missing from the summary? ______

#### 7.1-ins, currently Initiated (ready for admin review)

> Campus has formally documented (through Policy or Resolution) faculty responsibility for selecting and authoring accessible instructional materials.

Evidence on hand: 3 live links, 0 retired, 1 of 1 notes in the report, 1 recommendations. Implementers in the graph: Andrew Roderick.

- [ ] **7.1.c1** Three implementations touch this indicator: the Affordable Instructional Materials Initiative, the campus course syllabus policies, and the SF State Academic Continuity Plan.
- [ ] **7.1.c2** The syllabus policy references DPRC but does not address faculty responsibility for selecting or authoring accessible materials.
- [ ] **7.1.c3** Faculty receive encouragement through the website, orientation, new course proposals, and the AIM program.
  - *Check:* Source for each of the four channels? Orientation and new course proposals in particular.
- [ ] **7.1.c4** Andrew Roderick implements.
- [ ] **7.1.c5** No formal policy, resolution, or procedure documents faculty responsibility for accessible instructional materials.
- [ ] **7.1.c6** A plan for a senate policy rooted in the Title II update was abandoned.
  - *Check:* Who decided, and when?
- [ ] **7.1.c7** No one in Academic Affairs has been assigned ownership.
  - *Check:* Still true?
- Missing from the summary? ______

#### 7.3-ins, currently Initiated (admin review complete, edits reopen it)

> Developed a process to create, distribute, and update examples of accessible instructional materials.

Evidence on hand: 5 live links, 0 retired, 1 of 1 notes in the report, 4 recommendations. Implementers in the graph: Cristian Alvarado, Kevin Connor, Daniel Fontaine.

- [ ] **7.3.c1** Five implementations provide tools and guidance adjacent to this indicator: the Accessible Media Quick Converter, the Accessible Syllabus Tool, CEETL courses, the DesignPLUS rollout, and public Canvas accessibility guidance.
- [ ] **7.3.c2** None contains what the indicator asks for: actual examples of accessible instructional materials.
- [ ] **7.3.c3** No process exists to create, distribute, or update such examples.
- [ ] **7.3.c4** The Accessible Syllabus Tool is supported but not promoted.
- [ ] **7.3.c5** AT treats DesignPLUS as an emergent, roughly three-year project with no written documentation.
- [ ] **7.3.c6** The DesignPLUS pilot with 12 faculty produced showcase videos of redesigned courses.
  - *Check:* Are the pilot videos examples of accessible materials? If yes, the claim that nothing contains examples is wrong. URL?
- [ ] **7.3.c7** The SFBRN ATI website is proposed to host examples in a future phase.
- [ ] **7.3.c8** A plan for CEETL to publish course-redesign accessibility guidance to YouTube is not started.
- [ ] **7.3.c9** Cristian Alvarado, Daniel Fontaine, and Kevin Connor implement.
  - *Check:* Right names?
- Missing from the summary? ______

#### 7.5-ins, currently Defined (admin review complete, edits reopen it)

> Developed a process and provide resources for faculty and instructional staff to create accessible instructional content.

Evidence on hand: 9 live links, 3 retired, 2 of 3 notes in the report, 5 recommendations. Implementers in the graph: Anoshua Chaudhuri, Andrew Roderick, Daniel Fontaine, Ash Klein, Cristian Alvarado.

- [ ] **7.5.c1** Eight active implementations provide resources for creating accessible instructional content: JEDI PIE, New Faculty Foundation orientation, AT's Canvas remediation process, CEETL courses, the Accessible Syllabus Tool, the Accessible Media Quick Converter, public Canvas accessibility guidance, and CPaGE processes.
- [ ] **7.5.c2** CPaGE maintains four job aids and targets 85% accessibility on course shells.
- [ ] **7.5.c3** AT remediated about 4,000 Canvas courses in spring 2026.
- [ ] **7.5.c4** Cristian Alvarado reported UDOIT scores in the mid-to-high 80s after remediation.
- [ ] **7.5.c5** Kevin Connor runs day-to-day remediation with six student workers.
- [ ] **7.5.c6** Andrew Roderick, Anoshua Chaudhuri, Ash Klein, Cristian Alvarado, and Daniel Fontaine implement.
- [ ] **7.5.c7** Seven of the eight implementations have a named owner, and the Accessible Syllabus Tool has none.
- [ ] **7.5.c8** Three retired guidance implementations are still linked as evidence.
  - *Check:* Reporting exposure. Three retired links still evidence 7.5. Unwire them?
- [ ] **7.5.c9** SF State's accessibility page is planned as the central hub, and AT is building a faculty-facing documentation catalog (in progress, Andrew Roderick owns).
- [ ] **7.5.c10** No single documented pathway ties the resources together for a faculty member.
- [ ] **7.5.c11** No output evidence or metrics exist.
  - *Check:* The SFSU Canvas ATI Points tracking holds remediation metrics but is not wired to 7.5. Should it be?
- Missing from the summary? ______

### Goal 8 communication and training (summaries rewritten 2026-10-29)

#### 8.1-ins, currently Initiated (ready for admin review)

> Develop a formal communication campaign with executive support to increase knowledge of accessibility issues and responsibilities.

Evidence on hand: 7 live links, 1 retired, 3 of 6 notes in the report, 0 recommendations. Implementers in the graph: Kevin Connor, Andrew Roderick, Anoshua Chaudhuri, Daniel Fontaine.

- [ ] **8.1.c1** SF State has no campus communication campaign on accessibility, and the record holds no executive message on the subject.
- [ ] **8.1.c2** The messages that exist come from the offices doing the work.
- [ ] **8.1.c3** In spring 2026 Academic Technology emailed each instructor before remediating that instructor's Canvas course, one mail merge per batch of courses.
- [ ] **8.1.c4** Academic Technology also compiles department reports from its remediation spreadsheet.
- [ ] **8.1.c5** Cristian Alvarado used those reports when deans and chairs asked why their courses were changing.
  - *Check:* Confirm.
- [ ] **8.1.c6** CEETL presents accessibility to faculty as a matter of student equity, which Anoshua Chaudhuri reported in August 2026 persuades faculty more than a compliance requirement.
- [ ] **8.1.c7** Andrew Roderick reported that in spring 2026 most faculty met the Title II deadline as one more unexplained mandate.
  - *Check:* Andrew to confirm the wording for a public report.
- [ ] **8.1.c8** The indicator is graded Initiated because each office messages its own audience on its own schedule.
- [ ] **8.1.c9** No one owns accessibility messaging for the campus, and no record shows a message from the President, the Provost or another executive.
- Missing from the summary? ______

#### 8.3-ins, currently Defined (ready for admin review)

> Develop a process including various training materials, both in content and modality, for creating, selecting, adopting, and remediating instructional materials.

Evidence on hand: 10 live links, 1 retired, 3 of 8 notes in the report, 4 recommendations. Implementers in the graph: Anoshua Chaudhuri, Andrew Roderick.

- [ ] **8.3.c1** SF State trains faculty to create and remediate accessible course materials, but selection and adoption have no working process.
- [ ] **8.3.c2** In spring 2026 Academic Technology remediated about 4,000 published Canvas courses with UDOIT and UFIXIT.
- [ ] **8.3.c3** Cristian Alvarado reported that the average course score rose from about 71% to the 80s by summer.
  - *Check:* Testimony. AT began weekly score recording in August 2026. Any spring export?
- [ ] **8.3.c4** Academic Technology's help pages teach faculty to scan a course with UDOIT, repair issues with UFIXIT and caption Canvas Studio video.
- [ ] **8.3.c5** The online pedagogy courses CEETL and Academic Technology run tell faculty to build accessible content and to check publisher materials with the Canvas accessibility checker.
- [ ] **8.3.c6** Renovate & Elevate in Canvas includes a short video, Why Replace a PDF?
- [ ] **8.3.c7** The College of Professional and Global Education keeps job aids that walk its student assistants through checking Canvas pages and remediating files.
- [ ] **8.3.c8** S08-249 is the only selection and adoption control.
- [ ] **8.3.c9** The policy requires faculty to order textbooks in time for DPRC to convert them.
- [ ] **8.3.c10** Nobody has sent faculty adoption reminders since COVID.
  - *Check:* Conflicts with 1.1 and 1.2, which say Follett sends deadline messages each term. Which is right?
- [ ] **8.3.c11** A Bookstore Advisory Committee subcommittee began rebuilding the adoption process in April 2026.
- [ ] **8.3.c12** Cristian Alvarado reported that Academic Technology sends every LTI tool request through a BuyIT accessibility review, but no review record supports the report.
  - *Check:* Can AT supply a review record?
- [ ] **8.3.c13** The indicator is graded Defined because faculty can find consistent training on creating and remediating materials in several modalities.
- [ ] **8.3.c14** No single process document takes a faculty member from selecting a material through remediating the material.
- [ ] **8.3.c15** Academic Technology's documentation catalog and promised tutorials were not public as of October 2026.
  - *Check:* Published since?
- Missing from the summary? ______

#### 8.11-ins, currently Defined (ready for admin review)

> Campus has integrated accessibility into faculty orientations.

Evidence on hand: 1 live links, 1 retired, 1 of 6 notes in the report, 6 recommendations. Implementers in the graph: Julie Paulson, Andrew Roderick, Christina Darleen Passmore, Anoshua Chaudhuri.

- [ ] **8.11.c1** SF State's New Faculty Foundation orientation includes Universal Design and digital accessibility sessions, but the only agenda on record is from August 2026, just after the reporting year.
- [ ] **8.11.c2** Anoshua Chaudhuri, Senior Director of CEETL, reported in August 2026 that every new faculty member attends a Universal Design session at the orientation.
  - *Check:* Is attendance required? Any attendance record?
- [ ] **8.11.c3** She said an outside presenter led the August 2025 session and has since left the university.
  - *Check:* Name of the August 2025 presenter? Any 2025 agenda?
- [ ] **8.11.c4** No 2025 agenda, presenter name or attendance record is on file.
- [ ] **8.11.c5** The August 2026 agenda lists three accessibility items.
- [ ] **8.11.c6** Julie Paulson, Director of Disability Studies, led a session on Universal Design for Learning 3.0.
- [ ] **8.11.c7** Andrew Roderick's Academic Technology team covered online accessibility in Canvas.
- [ ] **8.11.c8** A DPRC senior disability specialist hosted a half-hour visit to the DPRC office without a formal presentation.
- [ ] **8.11.c9** The indicator is graded Defined because CEETL reports the orientation as an annual practice and the 2026 agenda documents its accessibility content.
- [ ] **8.11.c10** The 2025 orientation is on record only through Chaudhuri's account.
- Missing from the summary? ______

#### 8.12-ins, currently Defined (ready for admin review)

> Developed a process that integrates accessibility information into faculty development.

Evidence on hand: 7 live links, 0 retired, 9 of 15 notes in the report, 5 recommendations. Implementers in the graph: Angie Petty, Anoshua Chaudhuri.

- [ ] **8.12.c1** SF State's faculty development covers accessibility mainly through Universal Design for Learning in CEETL's equity programs, with less on digital accessibility.
- [ ] **8.12.c2** CEETL's JEDI PIE certificate treats disability justice as a core subject, and its second online course carries a module on Universal Design for Learning 3.0.
- [ ] **8.12.c3** Anoshua Chaudhuri, Senior Director of CEETL, reported in August 2026 that about 50 faculty have completed that module.
  - *Check:* Completion count on file?
- [ ] **8.12.c4** She said the courses include digital accessibility material curated from CSU ATI websites.
- [ ] **8.12.c5** On April 20, 2026, CEETL ran a JEDI workshop on planning one class session with Universal Design for Learning.
  - *Check:* Attendance count?
- [ ] **8.12.c6** In summer 2026 Academic Technology began onboarding 12 pilot faculty to DesignPLUS face to face, and the onboarding covers the DesignPLUS accessibility tools.
- [ ] **8.12.c7** No participation record, attendance list or course content snapshot is on file.
- [ ] **8.12.c8** The indicator is graded Defined because CEETL and Academic Technology deliver accessibility content through several standing offerings.
- [ ] **8.12.c9** No document describes how CEETL and Academic Technology divide the work.
  - *Check:* Has one been written?
- [ ] **8.12.c10** In August 2026 CEETL described handing digital accessibility to Academic Technology as a plan.
- [ ] **8.12.c11** The Teaching Square that would carry that material starts in fall 2026, after the reporting year.
- Missing from the summary? ______

#### 8.13-ins, currently Defined (ready for admin review)

> Developed a process that integrates accessibility information into academic technology activities.

Evidence on hand: 8 live links, 0 retired, 2 of 5 notes in the report, 0 recommendations. Implementers in the graph: Andrew Roderick, Cristian Alvarado.

- [ ] **8.13.c1** Academic Technology at SF State runs professional captioning and campus-wide course remediation in Canvas.
- [ ] **8.13.c2** In spring 2026 Academic Technology remediated about 4,000 published Canvas courses with UDOIT and UFIXIT.
- [ ] **8.13.c3** Cristian Alvarado reported that the average course score rose from about 71% to the 80s by summer.
- [ ] **8.13.c4** Faculty request Verbit captions for Canvas Studio video at no charge.
  - *Check:* Confirm, and who pays the Verbit contract?
- [ ] **8.13.c5** Cristian Alvarado handles caption requests for other video, which arrive by email with no request form.
  - *Check:* Still true?
- [ ] **8.13.c6** Neither route produces audio description.
- [ ] **8.13.c7** Academic Technology's support pages show faculty how to check a course with UDOIT and repair what UDOIT flags.
- [ ] **8.13.c8** In summer 2026 Academic Technology began onboarding 12 pilot faculty to DesignPLUS face to face, and the onboarding covers the DesignPLUS accessibility tools.
- [ ] **8.13.c9** Cristian Alvarado also reported in October 2026 that Academic Technology installs no LTI tool without a BuyIT review of security and accessibility.
- [ ] **8.13.c10** No review record, tool inventory or written procedure supports that report.
  - *Check:* Can AT export the LTI tool list with review dates?
- [ ] **8.13.c11** Publisher tools reach faculty through the bookstore, outside procurement, and BuyIT is being retired.
- [ ] **8.13.c12** The indicator is graded Defined because captioning and remediation run as standing services, but Academic Technology has documented none of its processes.
  - *Check:* AT's public help pages exist (Public Guidance About Canvas Course Accessibility). Does the claim mean internal procedures only? Reword if so.
- [ ] **8.13.c13** Academic Technology began recording course scores weekly in August 2026, so the spring results rest on reported averages.
  - *Check:* Confirm the start date.
- Missing from the summary? ______

#### 8.14-ins, currently Initiated (ready for admin review)

> Developed a process to provide ongoing professional development for employees with ATI accessible instructional materials responsibilities.

Evidence on hand: 3 live links, 0 retired, 1 of 4 notes in the report, 2 recommendations. Implementers in the graph: none.

- [ ] **8.14.c1** SF State has no set training route for the staff who remediate instructional materials.
- [ ] **8.14.c2** Cristian Alvarado reported in August 2026 that Academic Technology set up Equidox training for its student remediation workers that summer.
  - *Check:* Who trained, how many students, and is there a record?
- [ ] **8.14.c3** SFBRN supplies the Equidox accounts, with onboarding and one-on-one consultation.
- [ ] **8.14.c4** In June 2026 the SF State working group agreed to train staff with existing courses from the California Community Colleges Accessibility Center and the AIM Hub rather than write new courses.
- [ ] **8.14.c5** No record shows which staff completed those courses or the CSU's WebAIM training on accessible documents.
- [ ] **8.14.c6** Andrew Roderick agreed in August 2026 to share Academic Technology's student assistant training model.
  - *Check:* Delivered? If yes, this closes the training-model gap.
- [ ] **8.14.c7** The model is not yet on record.
- [ ] **8.14.c8** The indicator is graded Initiated because training follows each new tool rather than a written plan.
- [ ] **8.14.c9** Academic Technology has not documented how it trains a new student worker, and no record lists who completed which course.
- Missing from the summary? ______


## Out of scope for this room

Other units own these entries. Raise them only if the team does.
- 1.1, 1.2, 1.5, 1.6 and 2.4-ins: timely adoption, Bookstore and Academic Affairs. Andrew is an
  implementer on 1.1, 1.2 and 1.6. Ask only about the 8.3 adoption-reminder conflict.
- 4.5 and 5.12-ins: DPRC alternate media.
- 7.11-ins: the Library.
- 9.1, 9.2 and 9.3-ins: committee and plan governance.

## Recap aloud (never skip)

Read back into the recording:
1. Each correction by claim number and code.
2. Each artifact promised, with its owner and a date.
3. Each Query settled, with the answer.
4. The claims the room did not reach. Those stay as written until someone answers them.

## After the meeting

1. Save the transcript to `app/database/ontology/raw_transcripts/`.
2. Run `/ontology-ingest`. The ledger codes are the routing. The manifest reports, per claim,
   what the room said and which graph change follows.
3. Rewrite each corrected Evidence Summary in a batch file that keeps the old text in its
   comments for rollback, following the 2026-10-29 pattern.
4. Close this guide with `--resulted-in <minutes-uid>`.
5. Run `/maturity-status-reviewer` on every entry whose evidence changed. Status moves only
   through admin review.
