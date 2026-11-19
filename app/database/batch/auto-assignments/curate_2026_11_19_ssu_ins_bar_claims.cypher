// =====================================================================
// curate_2026_11_19_ssu_ins_bar_claims.cypher
// Date: 2026-11-19
//
// WHY: maturity review of all 31 SSU instruction entries for 2025-2026.
// No SSU evidence link had ever claimed a companion-bar requirement, and
// most links carried no strength, control or rationale. A bar with no claims
// makes the coverage view report every requirement bare, so the review ran
// the claim pass before grading (maturity-status-reviewer Step 2c), plus
// rectify searches on the four entries with no evidence (4.5, 4.11, 6.2, 8.13).
//
// DECISIONS (user, 2026-11-19):
//  - Fall 2026 evidence counts toward 2025-2026 (position description of
//    2026-09-02, Fall 2026 workflow, FA26 tracking counts). The 6.8 output
//    claim depends on it.
//  - The bookstore reporting process is external: a Barnes & Noble employee
//    runs it. Overrides the existing internal setting on 1.2 and 1.6.
//  - Remove two links: SSU Universal Access Services on 8.1 (page gone, no
//    owner) and the CTET Canvas series on 8.14 (faculty development is
//    deliberately not listed there, per the 2026-09-03 note).
//  - Rename the "Ladder" item to the CTET page heading.
//  - Hide two stale notes from the report.
//
// SECTIONS
//  1. Fill missing strength / control / rationale on existing links
//     (coalesce: never overwrites a value already set)
//  2. Bookstore control override on 1.1, 1.2, 1.6
//  3. New evidence links (MERGE, content ON CREATE only)
//  4. Bar claims (satisfies), guarded so every handle belongs to the
//     indicator the entry tracks; full-list replace like set_evidence_satisfies
//  5. Link removals
//  6. Rename the CTET Canvas series item
//  7. Hide stale notes
//
// NOT DONE, on purpose:
//  - No status_is change. Grades are recommendations; status moves only
//    through admin review.
//  - Evidence Summaries are not rewritten here. Several cite facts the
//    review contradicts; they are listed for the user separately.
//  - Steve Higginbotham's participant role stays role:it-manager. No
//    bookstore role exists in the Role vocabulary.
//  - 6.9 TAAP strength (Anatomy LT, Insights Discovery) left at 2; the user
//    did not select the downgrade.
//  - 4.3 CTET Accessibility Guidance left at strength 3, though the guide
//    cites UNR and WCAG 2.0. The fix is the page, not the rating.
//  - No Partial requirement is claimed. The coverage view has no partial
//    state and would report the requirement closed.
//  - Position and Budget requirements met by role holdings are not claimed
//    by any implementation.
// =====================================================================


// ---- 1. Fill missing strength / control / rationale on existing links ----
UNWIND [
  {uid:"db695b3e6fe84d19957d7c4c929152ce", yid:"2025-2026-1.1-ins-ssu", s:3, c:"internal", rat:"The Course Instructional Materials Adoption policy, recommended by the Academic Senate, requires instructors to notify the bookstore no later than one week before course registration. Department chairs select materials for sections with no instructor, and late-launched courses carry a one-week deadline."},
  {uid:"d3476faa88b44e588dd6b44004f05063", yid:"2025-2026-1.1-ins-ssu", s:2, c:null, rat:"Steve Higginbotham, the Barnes & Noble bookstore manager, compiles adoption data and sends the data to the deans, who pass it to faculty in their schools. The reports carry the policy's deadlines to faculty, but the campus holds no written procedure for the reporting."},
  {uid:"d3476faa88b44e588dd6b44004f05063", yid:"2025-2026-1.6-ins-ssu", s:null, c:null, rat:"Steve Higginbotham sends adoption spreadsheets to the deans every other month ahead of each ordering window, and the deans pass the spreadsheets to faculty. Each report counts orders submitted and outstanding. No report from a past term is stored where the campus can retrieve one."},
  {uid:"530dfa0eae8c4094b82d0134cb48afa4", yid:"2025-2026-4.1-ins-ssu", s:1, c:"internal", rat:"CTET publishes the SSU Canvas Course Design Template in Canvas Commons for faculty to import. The item has no description, and nobody has saved the Commons page, so a reviewer cannot check the template's accessibility features."},
  {uid:"d16bd34bec49433dab9f470f978f2d1e", yid:"2025-2026-4.1-ins-ssu", s:2, c:"internal", rat:"The Syllabus Policy requires syllabi in a format accessible to all students, with the content built into the university learning management system. It is the one written rule that directs faculty to Canvas. Its scheduled review date of March 2023 has passed."},
  {uid:"79700eeb5a5e452db9ac762fd49f6eab", yid:"2025-2026-4.1-ins-ssu", s:2, c:"internal", rat:"CTET offers Canvas support to faculty from 8 am to 5 pm, Monday to Friday, in person and through Zoom drop-in consultations and workshops."},
  {uid:"530dfa0eae8c4094b82d0134cb48afa4", yid:"2025-2026-4.3-ins-ssu", s:1, c:"internal", rat:"A 2024-2025 note says the template applies universal design principles to Canvas course structure and that CTET promotes the template at New Faculty Orientation. Nobody has saved the Commons page, so a reviewer cannot check what the template tells faculty."},
  {uid:"d16bd34bec49433dab9f470f978f2d1e", yid:"2025-2026-4.3-ins-ssu", s:2, c:"internal", rat:"The Syllabus Policy requires accessible syllabi built into the learning management system and recommends the Accessible Syllabus Template. The policy sends faculty who do not use the template to CTET or the Universal Access Hub. It covers the syllabus, not other course content."},
  {uid:"882113e416694f5896f77a93f2bd57f6", yid:"2025-2026-5.11-ins-ssu", s:1, c:"internal", rat:"APARC is the Academic Senate's planning and budget committee for academic programs. A 2024-2025 note says its subcommittee ATISS vets major educational technology before purchase, but no record of that vetting is on file."},
  {uid:"db695b3e6fe84d19957d7c4c929152ce", yid:"2025-2026-5.11-ins-ssu", s:1, c:"internal", rat:"The policy sets deadlines for reporting the materials students must buy and names timely conversion to accessible formats as a reason for the deadlines. The policy does not address audio or video. It excludes materials an instructor provides directly."},
  {uid:"4c300f6f4988413f977257187dade174", yid:"2025-2026-5.11-ins-ssu", s:1, c:"internal", rat:"The Course Modality policy requires that materials developed for all courses be accessible to students with disabilities. It names no process for meeting the requirement."},
  {uid:"d7dd9e13-a049-44b3-a4b2-f0b48c7c47c9", yid:"2025-2026-5.11-ins-ssu", s:2, c:"internal", rat:"CTET's student remediators correct machine captions in Panopto by watching each course video. No written procedure covers the correction. The work does not reach YouTube video or provide audio description."},
  {uid:"449f5160d08e4cb5983dff8708aa402e", yid:"2025-2026-5.12-ins-ssu", s:1, c:"internal", rat:"Disability Services for Students converts course materials into accessible formats when a registered student asks. The service is the only remediation path on record for course readers. It starts after a student registers an accommodation, and nothing in its description names readers."},
  {uid:"530dfa0eae8c4094b82d0134cb48afa4", yid:"2025-2026-5.13-ins-ssu", s:1, c:"internal", rat:"The template gives faculty an accessible starting structure for a Canvas course. It shapes course pages, not the Word files, presentations and PDFs this indicator covers."},
  {uid:"d16bd34bec49433dab9f470f978f2d1e", yid:"2025-2026-5.13-ins-ssu", s:2, c:"internal", rat:"The Syllabus Policy requires syllabi in a format accessible to all students and points faculty to the Accessible Syllabus Template. It covers one document every course produces, at the point an instructor writes the syllabus."},
  {uid:"6fd87a06-0341-49cb-bd17-a508489e0e13", yid:"2025-2026-5.13-ins-ssu", s:2, c:"internal", rat:"CTET's student remediators make course PDFs accessible in Equidox and Acrobat, checking reading order with read-aloud and spot checks in JAWS. The method covers PDFs only. Its only written form is the Canvas Remediation Manual."},
  {uid:"449f5160d08e4cb5983dff8708aa402e", yid:"2025-2026-5.15-ins-ssu", s:1, c:"internal", rat:"Disability Services for Students converts textbooks and course materials into accessible formats when a registered student requests a conversion and shows proof of purchase. The service answers remediation after adoption and does not review publisher content at selection."},
  {uid:"7f494374946644c181ce970a6fb11762", yid:"2025-2026-6.4-ins-ssu", s:1, c:"internal", rat:"CTET's guidance and the Faculty Accessibility Guide tell faculty which course materials must be accessible and how to fix documents, slides and video before posting. No step requires a review before a course goes live."},
  {uid:"c95d683baf15466a82335b5db607ca5e", yid:"2025-2026-6.4-ins-ssu", s:2, c:"internal", rat:"Faculty who finish CTET's Level 1 and Level 2 Canvas courses can submit an online course for QLT certification, and the QLT rubric includes accessibility criteria. SSU pays for the external review. Faculty enter the QLT path voluntarily."},
  {uid:"c95d683baf15466a82335b5db607ca5e", yid:"2025-2026-6.5-ins-ssu", s:2, c:"internal", rat:"CTET teaches accessibility in the first level of its Canvas course design series, and the QLT rubric applied at the third level carries accessibility criteria. The path covers only courses whose instructors enter QLT. No record shows an accessibility check before and after redesign."},
  {uid:"3c2b3f404fea4fd7b22bd5b90e8fd368", yid:"2025-2026-6.7-ins-ssu", s:1, c:"internal", rat:"The Accessible Content Partnership is the faculty-facing side of CTET course remediation, where CTET tells the instructor when work starts and ends. The partnership does not set the evaluation schedule or methods."},
  {uid:"5b1a33b0-1170-43d0-8f44-f9ac9dba3920", yid:"2025-2026-6.7-ins-ssu", s:2, c:"internal", rat:"CTET selects each term's courses by UDOIT score sorted against enrollment and records the UDOIT score before and after a student works the course. No written record describes the manual testing methods."},
  {uid:"3c2b3f404fea4fd7b22bd5b90e8fd368", yid:"2025-2026-6.8-ins-ssu", s:2, c:"internal", rat:"The Accessible Content Partnership is the program a faculty member joins, with notices when remediation starts and finishes. Over 100 faculty have taken part, according to the CTET page."},
  {uid:"449f5160d08e4cb5983dff8708aa402e", yid:"2025-2026-6.8-ins-ssu", s:1, c:"internal", rat:"Disability Services for Students remediates content for students with approved accommodations. The accommodation path runs alongside CTET course remediation."},
  {uid:"7f494374946644c181ce970a6fb11762", yid:"2025-2026-6.8-ins-ssu", s:1, c:"internal", rat:"The Faculty Accessibility Guide tells faculty who is responsible for remediation and where to get help. The guide is not the remediation process."},
  {uid:"5b1a33b0-1170-43d0-8f44-f9ac9dba3920", yid:"2025-2026-6.8-ins-ssu", s:3, c:"internal", rat:"CTET ranks courses each term by UDOIT score against enrollment, opens one ticket per course and remediates inside the live course without changing the instructor's content. Deans approve the list each term. Instructors may decline."},
  {uid:"52f6ef49-27c7-47d6-8719-5f8805b98107", yid:"2025-2026-6.8-ins-ssu", s:2, c:"internal", rat:"The student team does the remediation work, with two lead students building tickets and sending kickoff emails. The team shows staff time assigned to remediation, not how CTET prioritizes courses."},
  {uid:"27cb1f9402dd46b1bdd08fbb7ce0a69e", yid:"2025-2026-6.9-ins-ssu", s:null, c:null, rat:"A signed plan for a biology lab product pairs students so that a partner operates the product. Anatomy LT is not an LMS or LTI tool, and the plan records a non-equal alternative."},
  {uid:"1df6c5e3cb054aa288a8fa0c09fab100", yid:"2025-2026-6.9-ins-ssu", s:null, c:null, rat:"A signed plan for a business school questionnaire offers an accessible document version on request. The vendor provides no accessibility documentation. The product is not an LMS or LTI tool."},
  {uid:"f8e96ec87cb24b4cad8667483f7a5564", yid:"2025-2026-6.9-ins-ssu", s:null, c:null, rat:"SFBRN rates each ICT purchase's risk and requires a signed TAAP before approving a high-risk product. The procedure sets how SFBRN drafts, routes and files each plan."},
  {uid:"d16bd34bec49433dab9f470f978f2d1e", yid:"2025-2026-7.1-ins-ssu", s:2, c:"internal", rat:"The Syllabus Policy requires syllabi in a format accessible to all students, with the content built into the learning management system. The requirement covers the syllabus only."},
  {uid:"db695b3e6fe84d19957d7c4c929152ce", yid:"2025-2026-7.1-ins-ssu", s:1, c:"internal", rat:"The policy places selection of instructional materials with the instructor of record and sets adoption deadlines so that Disability Services can convert materials in time. It does not require faculty to select accessible materials."},
  {uid:"af074d804bbb4e09bfd1730843d82c01", yid:"2025-2026-7.1-ins-ssu", s:2, c:"internal", rat:"Section C of the Faculty Disability Policy asks faculty to work with campus staff so that electronic and all other instructional information is accessible. It requires faculty to respond promptly to approved accommodations. The policy writes the broad duty as 'should'."},
  {uid:"cbe53aaed6f546bbaa209a5b4316065f", yid:"2025-2026-7.11-ins-ssu", s:1, c:"internal", rat:"Disability Services for Students converts print library materials into accessible formats for registered students. The conversion responds to individual requests and is not a library practice. It covers part of the converting step only."},
  {uid:"530dfa0eae8c4094b82d0134cb48afa4", yid:"2025-2026-7.3-ins-ssu", s:1, c:"internal", rat:"CTET distributes the Canvas course template through Canvas Commons as an accessible starting structure for a course. The record names no one who has updated the template since its author left in April 2025."},
  {uid:"74e8d022ab6947459d4f020bac84be5f", yid:"2025-2026-7.3-ins-ssu", s:2, c:"internal", rat:"The Accessible Syllabus Template is the one accessible instructional document SSU distributes to every instructor. CTET revised the template in 2025 to match Syllabus Policy #2006-2. It is a starting document rather than a worked example, so it answers distribution and not creation of examples."},
  {uid:"7f494374946644c181ce970a6fb11762", yid:"2025-2026-7.3-ins-ssu", s:1, c:"internal", rat:"CTET's how-to pages tell faculty how to produce accessible Word, PDF, PowerPoint and captioned media. The pages describe the target format but show no before-and-after example."},
  {uid:"1cf80e736e604855856b3709ab1cedb9", yid:"2025-2026-7.5-ins-ssu", s:null, c:null, rat:"Every instructor receives the video at the start of the year. The video names the formatting, PDF, captioning and alt-text practices expected of faculty. It tells faculty what to do but does not teach the tools."},
  {uid:"449f5160d08e4cb5983dff8708aa402e", yid:"2025-2026-7.5-ins-ssu", s:1, c:"internal", rat:"Disability Services for Students converts materials for students with accommodations. The conversion is remediation done for faculty, not a resource faculty use to create content."},
  {uid:"74e8d022ab6947459d4f020bac84be5f", yid:"2025-2026-7.5-ins-ssu", s:2, c:"internal", rat:"Faculty build an accessible syllabus by typing over or pasting into the template, which keeps its accessible styling."},
  {uid:"c6bc5bce8b4441698e0c4b7ab4911504", yid:"2025-2026-7.5-ins-ssu", s:null, c:null, rat:"CTET teaches faculty to use UDOIT, TidyUP and Panopto in three to four sessions per strand each semester. CTET keeps no attendance or session record."},
  {uid:"1ed9e30eadaf486fbac585e57df43285", yid:"2025-2026-7.5-ins-ssu", s:1, c:null, rat:"Disability Services for Students licenses EquatIO so that mathematics faculty can write and check accessible equations in Canvas."},
  {uid:"1cf80e736e604855856b3709ab1cedb9", yid:"2025-2026-8.1-ins-ssu", s:null, c:null, rat:"Every instructor receives the video at the start of the year, and the video states six responsibilities for instructional materials. It is the one recurring campus-wide message, but no written plan schedules the video or names who sends it."},
  {uid:"7f494374946644c181ce970a6fb11762", yid:"2025-2026-8.1-ins-ssu", s:1, c:"internal", rat:"CTET's pages publish faculty responsibilities and where to get help. They are standing reference pages rather than a campaign."},
  {uid:"70208061c96c46f98ec7b4ee61baefce", yid:"2025-2026-8.11-ins-ssu", s:null, c:null, rat:"John Lynch includes a fifteen-minute accessibility discussion in his Canvas segment of New Faculty Orientation. Disability Services for Students and CTET run a separate hour on supporting students with disabilities. No attendance record exists for any orientation."},
  {uid:"c6bc5bce8b4441698e0c4b7ab4911504", yid:"2025-2026-8.12-ins-ssu", s:null, c:null, rat:"CTET runs four accessibility workshop strands each semester, on UDOIT, TidyUP, Panopto and the principles of accessibility, for about twelve sessions a term. No schedule page or attendance record is on file."},
  {uid:"407119b5316d45f69710530392f1a027", yid:"2025-2026-8.12-ins-ssu", s:3, c:"internal", rat:"CTET's three-level Canvas series teaches accessibility in Level 1 and applies the QLT rubric, which includes accessibility objectives, in Level 3. The CTET Online and Hybrid Teaching page lists the fall 2025 and January 2026 cohorts and the stipend paid at each level."},
  {uid:"c95d683baf15466a82335b5db607ca5e", yid:"2025-2026-8.12-ins-ssu", s:2, c:"internal", rat:"SSU pays the 750 dollar external review fee for faculty who submit a course for QLT certification. The QLT rubric includes accessibility objectives. CSU QLT reviewers conduct the certification review, not CTET."},
  {uid:"9eaa486ec37742ec845a7996bf486bd7", yid:"2025-2026-8.14-ins-ssu", s:null, c:null, rat:"Student assistants on the CTET remediation team carry most accessible instructional materials work at SSU. Tim Hensel trains the students against a checklist of competencies with set dates and enrolls them in outside accessibility coursework. The training covers the student team and no other staff."},
  {uid:"1cf80e736e604855856b3709ab1cedb9", yid:"2025-2026-8.3-ins-ssu", s:null, c:null, rat:"The start-of-year video tells all faculty to order textbooks on time and to format, caption and describe their materials. It covers adopting and creating in video form."},
  {uid:"d16bd34bec49433dab9f470f978f2d1e", yid:"2025-2026-8.3-ins-ssu", s:1, c:"internal", rat:"The Syllabus Policy requires an accessible syllabus. The policy sets the standard that training points to, but the policy is not training material."},
  {uid:"74e8d022ab6947459d4f020bac84be5f", yid:"2025-2026-8.3-ins-ssu", s:1, c:"internal", rat:"The template gives faculty an accessible syllabus to start from."},
  {uid:"c6bc5bce8b4441698e0c4b7ab4911504", yid:"2025-2026-8.3-ins-ssu", s:null, c:null, rat:"CTET teaches UDOIT, TidyUP, Principles of Accessibility and Panopto each semester in person and online. The workshops cover creating and remediating materials."},
  {uid:"9eaa486ec37742ec845a7996bf486bd7", yid:"2025-2026-8.3-ins-ssu", s:null, c:null, rat:"CTET student remediators complete checklist training against set competencies, which is the remediation side of this indicator."},
  {uid:"7e6f7331-e420-4a48-9196-dae2cea14047", yid:"2025-2026-8.3-ins-ssu", s:2, c:"internal", rat:"The CTET Manual is the written course student remediators follow for tagging, alt text, captions and tool choice. Four of its pages have no text, and only CTET staff can open the manual."},
  {uid:"66fad208a0684554b5d8c8f6d4ad2dc5", yid:"2025-2026-8.3-ins-ssu", s:null, c:null, rat:"John Lynch named the Instructional Materials Subcommittee as the process this indicator asks for. The subcommittee sets annual priorities and submits an Instructional Material Plan each year. No copy of that plan is on file."},
  {uid:"50e075e9146a47c7b75f9bec239e34ea", yid:"2025-2026-9.2-ins-ssu", s:1, c:"internal", rat:"The ATI pages describe a President's ATI Committee covering web, procurement and instructional materials. They do not describe how the committee reviews, revises or approves the instructional materials plan. Parts of the pages name people and tools no longer in place."},
  {uid:"66fad208a0684554b5d8c8f6d4ad2dc5", yid:"2025-2026-9.3-ins-ssu", s:null, c:null, rat:"The Instructional Materials Subcommittee carries out the annual plan, with CTET, Disability Services for Students and the bookstore as standing members. The subcommittee met once in fall 2024 and resumed recurring meetings in September 2026. No charter or plan is on file."}
] AS row
MATCH (i {unique_id: row.uid})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: row.yid})
SET r.strength = coalesce(r.strength, row.s),
    r.control = coalesce(r.control, row.c),
    r.rationale = coalesce(r.rationale, row.rat);


// ---- 2. Bookstore control override (user decision: external) ----
MATCH (i {unique_id: "d3476faa88b44e588dd6b44004f05063"})-[r:is_evidence_for]->(y:YearSuccessEvidence)
WHERE y.year_identifier IN ["2025-2026-1.1-ins-ssu", "2025-2026-1.2-ins-ssu", "2025-2026-1.6-ins-ssu"]
SET r.control = "external";


// ---- 3. New evidence links ----
UNWIND [
  {uid:"70208061c96c46f98ec7b4ee61baefce", yid:"2025-2026-1.2-ins-ssu", s:2, c:"internal", rat:"New Faculty Orientation covers the textbook ordering deadline and how to make course materials accessible in Canvas. It reaches new faculty once a year, so it answers part of the training this indicator asks for."},
  {uid:"407119b5316d45f69710530392f1a027", yid:"2025-2026-4.1-ins-ssu", s:2, c:"internal", rat:"Level 1 of the CTET Canvas series, Canvas Design Foundations, teaches course layout, assessments and accessibility in Canvas. The CTET page lists fall 2025 sessions with a 300 dollar stipend for completion."},
  {uid:"c6bc5bce8b4441698e0c4b7ab4911504", yid:"2025-2026-4.1-ins-ssu", s:2, c:"internal", rat:"CTET runs UDOIT, TidyUP, Principles of Accessibility and Panopto workshops about three to four times each per semester."},
  {uid:"70208061c96c46f98ec7b4ee61baefce", yid:"2025-2026-4.1-ins-ssu", s:2, c:"internal", rat:"John Lynch runs the Canvas segment of New Faculty Orientation, including a discussion of accessibility in Canvas."},
  {uid:"3c2b3f404fea4fd7b22bd5b90e8fd368", yid:"2025-2026-4.1-ins-ssu", s:1, c:"internal", rat:"The Accessible Content Partnership remediates faculty content in Canvas, which supports faculty posting materials there."},
  {uid:"407119b5316d45f69710530392f1a027", yid:"2025-2026-4.3-ins-ssu", s:2, c:"internal", rat:"Level 1 of the CTET Canvas series, Canvas Design Foundations, teaches faculty to build accessible Canvas courses. The CTET page lists fall 2025 sessions."},
  {uid:"74e8d022ab6947459d4f020bac84be5f", yid:"2025-2026-4.3-ins-ssu", s:2, c:"internal", rat:"The Accessible Syllabus Template is a Word document with written instructions for keeping accessible styling when faculty paste in earlier content. CTET aligned the template to the 2025 revision of the Syllabus Policy."},
  {uid:"c6bc5bce8b4441698e0c4b7ab4911504", yid:"2025-2026-4.3-ins-ssu", s:2, c:"internal", rat:"The UDOIT and TidyUP workshops teach faculty to find and fix accessibility problems in their own Canvas courses."},
  {uid:"5b1a33b0-1170-43d0-8f44-f9ac9dba3920", yid:"2025-2026-4.5-ins-ssu", s:1, c:"internal", rat:"CTET adds each student remediator to a course in a Canvas Designer role without gradebook access, explains the role in the opening email to the instructor and removes the role when the work closes. The indicator names accommodation staff, not remediation staff, so the arrangement bears on the indicator indirectly."},
  {uid:"449f5160d08e4cb5983dff8708aa402e", yid:"2025-2026-4.5-ins-ssu", s:1, c:"internal", rat:"Disability Services for Students produces alternate formats of course materials for registered students, and its staff are the alternate media staff the indicator names. Its published pages describe how a student requests the service, not how staff reach materials in Canvas or other platforms."},
  {uid:"db695b3e6fe84d19957d7c4c929152ce", yid:"2025-2026-4.5-ins-ssu", s:1, c:"internal", rat:"The policy requires instructors to report required materials before course registration and names timely conversion to accessible formats as a reason for the deadline. The deadline gives alternate media staff lead time on purchased materials. The policy does not address access inside Canvas or other platforms."},
  {uid:"f8e96ec87cb24b4cad8667483f7a5564", yid:"2025-2026-4.11-ins-ssu", s:1, c:"external", rat:"SFBRN reviews software and web services that SSU faculty request through CSUBuy, including publisher tools that connect to Canvas, before purchase. The review reaches web applications faculty adopt from vendors, not sites faculty build and maintain themselves."},
  {uid:"920ca455e3f3432990c5709e2c4638ce", yid:"2025-2026-5.11-ins-ssu", s:2, c:"internal", rat:"The SSU Captioning Guidelines require WCAG 2.1 AA captions on all time-based media faculty and staff produce for coursework. The guidelines require manual review of automated captions before anyone shares the media. They still name YuJa, which the campus dropped in summer 2025."},
  {uid:"1cf80e736e604855856b3709ab1cedb9", yid:"2025-2026-5.11-ins-ssu", s:1, c:"internal", rat:"The video sent to all faculty each year names captioning as one of six faculty responsibilities for instructional materials. The video sets no timeline."},
  {uid:"449f5160d08e4cb5983dff8708aa402e", yid:"2025-2026-5.11-ins-ssu", s:1, c:"internal", rat:"Disability Services for Students captions course video when a student accommodation requires captions and holds the campus's two Verbit licenses."},
  {uid:"db695b3e6fe84d19957d7c4c929152ce", yid:"2025-2026-5.12-ins-ssu", s:1, c:"internal", rat:"The policy's deadlines apply to materials students are expected to buy, which includes readers sold through the University Store. The policy names timely conversion to accessible formats as a reason for the deadline and sets no accessibility step for the reader itself."},
  {uid:"74e8d022ab6947459d4f020bac84be5f", yid:"2025-2026-5.13-ins-ssu", s:2, c:"internal", rat:"The Accessible Syllabus Template is a Word document faculty download to build an accessible syllabus, aligned to the 2025 revision of the Syllabus Policy."},
  {uid:"7f494374946644c181ce970a6fb11762", yid:"2025-2026-5.13-ins-ssu", s:2, c:"internal", rat:"The Faculty Accessibility Guide and the Documents and Multimedia page tell faculty how to make syllabi, PDFs, Word files and PowerPoint presentations accessible."},
  {uid:"5b1a33b0-1170-43d0-8f44-f9ac9dba3920", yid:"2025-2026-5.13-ins-ssu", s:2, c:"internal", rat:"CTET picks Canvas courses by UDOIT score and enrollment and assigns each course to a student remediator, who fixes the course documents in the live course."},
  {uid:"f8e96ec87cb24b4cad8667483f7a5564", yid:"2025-2026-5.15-ins-ssu", s:2, c:"external", rat:"Faculty requests to connect textbook publisher apps to Canvas go through this accessibility review before approval. SFBRN checks the publisher's conformance report against WCAG 2.1 A and AA and requires an alternative access plan for high-risk products. Textbooks sold through the bookstore do not pass through the review."},
  {uid:"db695b3e6fe84d19957d7c4c929152ce", yid:"2025-2026-5.15-ins-ssu", s:2, c:"internal", rat:"The policy requires instructors to notify the bookstore of required materials one week before course registration, so that Disability Services can produce accessible formats in time. The policy sets the timing of publisher content selection but requires no accessibility check of the material chosen."},
  {uid:"db695b3e6fe84d19957d7c4c929152ce", yid:"2025-2026-6.2-ins-ssu", s:1, c:"internal", rat:"The policy governs when instructors select required course materials, and its stated goal is timely conversion to accessible formats. It does not require anyone to verify that the selected material is accessible."},
  {uid:"f8e96ec87cb24b4cad8667483f7a5564", yid:"2025-2026-6.2-ins-ssu", s:1, c:"external", rat:"When a course material is software bought through CSUBuy, SFBRN checks the product's conformance report against WCAG 2.1 A and AA before purchase. Textbooks and faculty-authored materials do not pass through the review."},
  {uid:"7f494374946644c181ce970a6fb11762", yid:"2025-2026-6.2-ins-ssu", s:1, c:"internal", rat:"The Faculty Accessibility Guide makes each faculty member responsible for the accessibility of content they create and tools they select, and points to OpenStax accessible textbooks. The guide is advice, not a required check."},
  {uid:"3c2b3f404fea4fd7b22bd5b90e8fd368", yid:"2025-2026-6.4-ins-ssu", s:2, c:"internal", rat:"CTET reviews and remediates online courses each term under an opt-out model. Deans approve the course list, and CTET takes fully online asynchronous courses in order of enrollment. Participation does not require a review before a course is posted."},
  {uid:"4fd94a3fba664d6b83100487b9a13708", yid:"2025-2026-6.4-ins-ssu", s:1, c:"internal", rat:"The tracking records each Canvas course CTET's student team completes, with the UDOIT score at start and finish. It shows remediation volume, not whether CTET reviewed a course before students could see the course."},
  {uid:"407119b5316d45f69710530392f1a027", yid:"2025-2026-6.5-ins-ssu", s:2, c:"internal", rat:"The three-level CTET series is the redesign path faculty take. Level 1 teaches accessibility in Canvas course design, and Level 3 applies the QLT rubric to the faculty member's own course."},
  {uid:"7e6f7331-e420-4a48-9196-dae2cea14047", yid:"2025-2026-6.8-ins-ssu", s:1, c:"internal", rat:"The manual is the written training the student remediators follow, covering the tools and the remediation steps. Its ticket page names Halo, which conflicts with the written ServiceNow workflow."},
  {uid:"6fd87a06-0341-49cb-bd17-a508489e0e13", yid:"2025-2026-6.8-ins-ssu", s:1, c:"internal", rat:"CTET's PDF workflow in Equidox and Acrobat is one of the content-type methods inside course remediation."},
  {uid:"d7dd9e13-a049-44b3-a4b2-f0b48c7c47c9", yid:"2025-2026-6.8-ins-ssu", s:1, c:"internal", rat:"CTET's Panopto caption correction is one of the content-type methods inside course remediation."},
  {uid:"c665c9fb582b4cd0af1b8f753960a301", yid:"2025-2026-6.9-ins-ssu", s:2, c:"external", rat:"SFBRN writes SSU's TAAPs on a modified Chancellor's Office template, and the SSU blank template is on file. SSU relies on SFBRN to author the plans."},
  {uid:"7f494374946644c181ce970a6fb11762", yid:"2025-2026-7.5-ins-ssu", s:3, c:"internal", rat:"CTET publishes the Faculty Accessibility Guide and step-by-step pages for making Word, PDF, PowerPoint and video accessible, and points faculty to @One self-paced courses. Faculty use these pages to create accessible content themselves."},
  {uid:"407119b5316d45f69710530392f1a027", yid:"2025-2026-7.5-ins-ssu", s:2, c:"internal", rat:"Level 1 of CTET's paid Canvas course design sequence teaches accessible content creation, and a self-paced version exists."},
  {uid:"530dfa0eae8c4094b82d0134cb48afa4", yid:"2025-2026-7.5-ins-ssu", s:1, c:"internal", rat:"CTET's Canvas template gives faculty an accessible course structure to build in. The item has no description yet."},
  {uid:"50e075e9146a47c7b75f9bec239e34ea", yid:"2025-2026-8.1-ins-ssu", s:2, c:"internal", rat:"SSU publishes a faculty page listing six responsibilities, from timely book orders to captioning, and describes the ATI committee as the President's committee. The page still names departed staff and retired tools."},
  {uid:"70208061c96c46f98ec7b4ee61baefce", yid:"2025-2026-8.1-ins-ssu", s:2, c:"internal", rat:"Every new instructor hears CTET's accessibility segment and the Disability Services compliance presentation at orientation each year, along with the textbook ordering deadlines."},
  {uid:"407119b5316d45f69710530392f1a027", yid:"2025-2026-8.3-ins-ssu", s:2, c:"internal", rat:"CTET's paid Level 1 course teaches accessible content creation in facilitated and self-paced versions."},
  {uid:"70208061c96c46f98ec7b4ee61baefce", yid:"2025-2026-8.3-ins-ssu", s:2, c:"internal", rat:"New faculty learn Canvas accessibility and the textbook ordering deadlines at orientation, which covers creating and adopting."},
  {uid:"7f494374946644c181ce970a6fb11762", yid:"2025-2026-8.3-ins-ssu", s:2, c:"internal", rat:"CTET's written how-to pages and @One self-paced courses are the self-serve way faculty learn to create and remediate documents and media."},
  {uid:"5b1a33b0-1170-43d0-8f44-f9ac9dba3920", yid:"2025-2026-8.13-ins-ssu", s:2, c:"internal", rat:"CTET selects Canvas courses by UDOIT score, opens a ServiceNow ticket for each and remediates the courses on an opt-out basis that deans approve each term. The process covers Canvas operations. No record covers how CTET reviews a new tool before the tool enters Canvas."},
  {uid:"f8e96ec87cb24b4cad8667483f7a5564", yid:"2025-2026-8.13-ins-ssu", s:1, c:"external", rat:"SSU sends instructional technology purchases through the SFBRN review, which checks the product's conformance report against WCAG 2.1 A and AA before approval. No record shows an academic technology product that went through the review in 2025-2026."},
  {uid:"7f494374946644c181ce970a6fb11762", yid:"2025-2026-8.13-ins-ssu", s:1, c:"internal", rat:"CTET publishes accessibility guidance for Canvas and related platforms. The guidance tells faculty how to use academic technology accessibly but describes no process."}
] AS row
MATCH (i {unique_id: row.uid})
MATCH (y:YearSuccessEvidence {year_identifier: row.yid})
MERGE (i)-[r:is_evidence_for]->(y)
ON CREATE SET r.strength = row.s, r.control = row.c, r.rationale = row.rat;


// ---- 4. Bar claims (full-list replace, guarded) ----
UNWIND [
  {uid:"d3476faa88b44e588dd6b44004f05063", yid:"2025-2026-1.2-ins-ssu", hs:["evidence:1.2-ins:established:6", "evidence:1.2-ins:established:9", "evidence:1.2-ins:established:11"]},
  {uid:"d3476faa88b44e588dd6b44004f05063", yid:"2025-2026-1.6-ins-ssu", hs:["evidence:1.6-ins:established:1", "evidence:1.6-ins:established:3"]},
  {uid:"d16bd34bec49433dab9f470f978f2d1e", yid:"2025-2026-4.1-ins-ssu", hs:["evidence:4.1-ins:established:1"]},
  {uid:"79700eeb5a5e452db9ac762fd49f6eab", yid:"2025-2026-4.1-ins-ssu", hs:["evidence:4.1-ins:established:3"]},
  {uid:"407119b5316d45f69710530392f1a027", yid:"2025-2026-4.1-ins-ssu", hs:["evidence:4.1-ins:established:1", "evidence:4.1-ins:established:3"]},
  {uid:"c6bc5bce8b4441698e0c4b7ab4911504", yid:"2025-2026-4.1-ins-ssu", hs:["evidence:4.1-ins:established:3"]},
  {uid:"f8e96ec87cb24b4cad8667483f7a5564", yid:"2025-2026-5.14-ins-ssu", hs:["evidence:5.14-ins:established:1", "evidence:5.14-ins:established:2"]},
  {uid:"4fd94a3fba664d6b83100487b9a13708", yid:"2025-2026-6.8-ins-ssu", hs:["evidence:6.8-ins:established:4"]},
  {uid:"f8e96ec87cb24b4cad8667483f7a5564", yid:"2025-2026-6.9-ins-ssu", hs:["evidence:6.9-ins:established:3"]},
  {uid:"c665c9fb582b4cd0af1b8f753960a301", yid:"2025-2026-6.9-ins-ssu", hs:["evidence:6.9-ins:established:3"]}
] AS row
MATCH (i {unique_id: row.uid})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: row.yid})-[:tracks]->(si:SuccessIndicator)
WITH r, si, row.hs AS hs
WHERE all(h IN hs WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: h}) })
SET r.satisfies = hs;


// ---- 5. Link removals ----
MATCH (i {unique_id: "89caaf201abe4f87b17d7d0f8a6083ea"})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-8.1-ins-ssu"})
DELETE r;

MATCH (i {unique_id: "407119b5316d45f69710530392f1a027"})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-8.14-ins-ssu"})
DELETE r;


// ---- 6. Rename the CTET Canvas series item ----
// John Lynch called "Ladder" a transcription artifact on 2026-09-03.
// "Enhanced Development with Canvas" is the CTET page heading.
MATCH (i {unique_id: "407119b5316d45f69710530392f1a027"})
WHERE i.title = "CTET Canvas Professional Development Ladder (Levels 1-3)"
SET i.title = "Enhanced Development with Canvas (Levels 1-3)";


// ---- 7. Hide stale notes from the report ----
// 0a2a7f80: "SSU has adopted ALLY"; the minutes record the move from Ally to UDOIT.
// 429b877c: "manual still carries no documentation node"; the manual now has one.
MATCH (n:Note)
WHERE n.unique_id IN ["0a2a7f8016d844f1a49e205a02b7ab2b", "429b877cf1254d92abd2d1cbfe0f45ed"]
SET n.include_in_report = false;
