// ============================================================================
// Ingest: 2026-08-20 — CEETL public web pages referencing accessibility
// Source: full crawl of https://ceetl.sfsu.edu/ performed 2026-08-20.
//         ~52 unique internal pages. External hosts NOT followed
//         (facaffairs, instructionalcontinuity, affordablelearning,
//         www.sfsu.edu/accessibility, sfsu.instructure.com, sfsu.box.com).
//         Findings written up in claude_files/ceetl-web-scan-alignment.md.
//
// Purpose: put every CEETL page that references accessibility into the graph
//         so it can be reviewed page-by-page at the 2026-08-20 interview with
//         Anoshua Chaudhuri and Andrew Roderick.
//
// SCOPE CALL — what "all the pages" means here:
//   INCLUDED: every page whose BODY references accessibility, disability, UDL,
//     universal design, accommodation, neurodivergence, or captions.
//   EXCLUDED: pages whose only accessibility reference is the site-wide footer
//     link to www.sfsu.edu/accessibility and/or the standing nav link to the
//     Disability Solidarity page. That footer is on EVERY page of the site, so
//     including those would mean ingesting all ~52 pages while adding zero
//     signal. Named exclusions with nothing but chrome: /support-teaching-canvas,
//     /resources, /all-anti-oppressive-teaching-resources, /consultations,
//     /faculty-consultations-0, /our-team, /leadership, /wewednesdays, /aigrant,
//     /eli-review-update, /learn-about-custom-gpts, /Mini-Symposium,
//     /faculty-recognition, /ceetl-circles-newsletter, /volt, /volt-micro-course,
//     /micro-course-alternative-assessments, /eservice-learning,
//     /synchronous-online-teaching-micro-course,
//     /teaching-large-online-classes-micro-course, /reading-meaning-micro-course,
//     /ceetls-third-annual-ai-symposium, and the five non-disability solidarity
//     pages (AAPI, anti-racist, BLM, Latinx, Dalit/Caste).
//
// ROUTING — grounded in each target implementation's own description:
//   'JEDI Faculty Training' (Service, 6d71107d...) — its stored description is
//     VERBATIM the text published on /jedi-pie-institute-course, so that page is
//     this node's source document. The two JEDI-branded workshop events join it.
//   'CEETL Courses Containing Accessibility Guidance' (Guidance, 88eb8ffb...) —
//     "CEETL courses that focus on faculty development and instructional design...
//     should contain notes about accessible course design" — takes the three
//     course/program pages.
//   'Public CEETL Guidance Regarding Disability and Accessibility' (Guidance,
//     56faed88...) — "CEETL provides a central advocacy role for equity and this
//     includes disability" — takes the public guidance pages and the two
//     non-JEDI disability events (a public event announcement about disability is
//     CEETL advocacy content, which is what this node covers).
//
// ROUTING TO CONFIRM AT THE MEETING (flagged, not silently asserted):
//   - /event/discussion-circle-supporting-students-disabilities-0 was DPRC-led
//     (Nicole Redding), NOT a CEETL JEDI product. Filed under the advocacy
//     Guidance node rather than JEDI Faculty Training on purpose.
//   - /event/new-faculty-tlc-udl is TITLED for UDL but its published description
//     never mentions UDL. Included so the room can decide whether it counts.
//
// VISIBILITY: new pages created include_in_report = true, consistent with the
//   2026-08-20 decision on the athelp.sfsu.edu ingest. The pre-existing
//   Disability Solidarity page is flipped false -> true: it is the richest
//   accessibility page CEETL publishes and the grader could not see it.
//   NOT touched here (separate call, flagged in the scan doc): 'Jedi Pie 2',
//   'Designing for an Online Course', 'Renovate & Elevate in Canvas',
//   'SFSU Inclusion Pilot Project' remain include_in_report = false, and
//   'Support for Teaching with Canvas' remains true despite having NO
//   accessibility content.
//
// Idempotent: MERGE on Webpage.url (unique_index). unique_id follows the
//   neomodel UniqueIdProperty format (uuid4().hex, 32 chars, no dashes).
//   No semicolons inside string literals — the runner splits statements on ';'.
// ============================================================================


// ---------------------------------------------------------------------------
// 1. THE PAGES  (15 new Webpage nodes)
// ---------------------------------------------------------------------------

UNWIND [
  { url: 'https://ceetl.sfsu.edu/udl',
    name: 'Universal Design for Learning (UDL) Micro-Course',
    description: "CEETL's Universal Design for Learning micro-course. Covers identifying UDL principles, how UDL enhances inclusivity and anti-racist pedagogy, applying humanizing instructional practices, and implementing UDL across course outcomes, materials, engagement, assignments and assessments. Still open to SF State faculty in Canvas at ilearn.sfsu.edu/collab/course/view.php?id=2055. Completion stipends ended 2022-04-25 when CARES/HEERF funding concluded. NOT linked from CEETL site navigation - reachable only by direct URL or search engine." },

  { url: 'https://ceetl.sfsu.edu/jedi-pie-institute-course',
    name: 'Justice, Equity, Diversity and Inclusion (JEDI) PIE Institute',
    description: "The JEDI PIE Institute course page. States that 'special attention will be paid to accessibility and universal design for learning' alongside transparent teaching, microaggressions in teaching practices, equitable and inclusive assignments, and centering student voice. Approximately 25 hours. Developed and facilitated by Wei Ming Dariotis, Dawn-Elissa Fischer, Brigitte Davila and Rama Ali Kased. This page is the source of the JEDI Faculty Training node's stored description. NOT linked from site navigation." },

  { url: 'https://ceetl.sfsu.edu/equity-5-supporting-student-success',
    name: 'Equity 5: Supporting Student Success',
    description: "Equity Priority 5 faculty learning community - reducing failure rates and equity gaps in critical general education courses through faculty communities of practice and course redesign. Names 'Accessible, Equitable, Engaging Course Redesigns' as a key success area and universal design for learning as an inclusive pedagogy approach. Template courses and redesigns focus on accessibility, equity and student engagement. Participating departments include English, Communication Studies, Philosophy, Economics, History and Accounting." },

  { url: 'https://ceetl.sfsu.edu/bridging-canvas-0',
    name: 'Bridging Canvas',
    description: "A fully online, self-paced and asynchronous course run by CEETL's instructional design team to support faculty transitioning from iLearn to Canvas. Applies 'real-world practices for diversifying assessment and student collaborations through Universal Design for Learning (UDL)'. NOT linked from site navigation. Note - the instructional design team it names does not appear on CEETL's published staff roster." },

  { url: 'https://ceetl.sfsu.edu/video-communications-zoom',
    name: 'Video Communications - Zoom',
    description: "CEETL guidance on synchronous video teaching. Publishes 'Accessibility Best Practices for Using Zoom for Meetings and Classes' in both MS Word and PDF - the ONLY accessibility document CEETL hosts itself rather than linking out to. Also states that 'providing alternatives to having video on can also increase accessibility (i.e., disability concerns)' and directs students needing reasonable accommodations based on disability to meet with the DPRC." },

  { url: 'https://ceetl.sfsu.edu/mission-vision-and-core-values',
    name: 'CEETL Mission, Vision, and Core Values',
    description: "CEETL's mission, vision and core values. Names universal design for learning as an institutional core value - the University's mission and commitment to teaching, learning, equity and social justice 'can be supported through inclusive and anti-racist pedagogies and universal design for learning'." },

  { url: 'https://ceetl.sfsu.edu/courses-and-programs',
    name: 'CEETL Courses and Programs',
    description: "CEETL's full course and program catalog by term, from Fall 2024 through Spring 2026. Carries the standing accommodation statement 'CEETL welcomes persons with disabilities and will provide accommodations upon request' and describes JEDI teaching strategies as covering accessibility, universal design, social justice syllabi and centering student voice. Current offerings include Return of the JEDI PIE, Teaching Writing - Meeting the Moment, and Excellence in Online Pedagogies." },

  { url: 'https://ceetl.sfsu.edu/call-2026-ceetl-teaching-awards',
    name: 'Call for 2026 CEETL Teaching Awards',
    description: "The 2026 CEETL Exemplary Teaching Awards call. Award criteria include 'scaffolded, accessible instruction methods'. Carries the accommodation statement 'CEETL welcomes persons with disabilities and will provide reasonable accommodations upon request'. Cites Hsiao-Yun Chu for an inclusive approach to design education 'through culturally responsive pedagogy and Universal Design for Learning' and Zia Davidian for 'student-centered, accessible learning through the development of digital learning objects'." },

  { url: 'https://ceetl.sfsu.edu/learning-modes',
    name: 'Learning Modes',
    description: "CEETL guidance comparing synchronous, asynchronous, hybrid and in-person teaching modes. Notes that the asynchronous mode 'provides more time to process content and think through responses, which is especially useful for people with disabilities' and that students 'may be dealing with other cognitive, emotional or physical challenges that they do not want to disclose'." },

  { url: 'https://ceetl.sfsu.edu/teaching-generative-ai',
    name: 'Teaching with Generative AI',
    description: "CEETL's generative AI teaching guidance. Frames the center's stance - 'At CEETL, we approach AI and emerging technologies as tools that may be used to enhance teaching and scholarship, and to increase equity, accessibility, and engagement for students'. Accessibility appears as a framing value only, with no accessibility practice guidance on the page." },

  { url: 'https://ceetl.sfsu.edu/conversations-about-challenging-topics',
    name: 'Conversations About Challenging Moments',
    description: "CEETL resource collection for challenging classroom moments. Includes disability-relevant external resources - 'Working with students on the Autism Spectrum' and 'Supporting Neurodivergent Students in the College Classroom'. Both resources are external links rather than CEETL-authored material." },

  { url: 'https://ceetl.sfsu.edu/event/discussion-circle-supporting-students-disabilities-0',
    name: 'Discussion Circle: Supporting students with disabilities',
    description: "CEETL Discussion Circle held 2024-11-13, 3.30-5.00pm PT, online via Zoom, facilitated by Nicole Redding of the DPRC. A dialogue for faculty and staff about supporting learners with disabilities. The only DPRC-led CEETL event found in the 2023-2026 event archive. ROUTING TO CONFIRM - filed under CEETL's disability advocacy guidance rather than JEDI Faculty Training because it was DPRC-led, not a CEETL JEDI product." },

  { url: 'https://ceetl.sfsu.edu/event/new-faculty-tlc-udl',
    name: 'New Faculty TLC: UDL',
    description: "New Faculty Teaching and Learning Community session held 2023-10-30, 11.00am-12.00pm PT, facilitated by Dr. Kira Donnell, part of a 5-week Lecturer Faculty Teaching and Learning Community running 10/9-11/17. CAVEAT - the session is titled for UDL but its published description never mentions UDL, accessibility or disability. Included so the room can decide whether it counts as evidence." },

  { url: 'https://ceetl.sfsu.edu/event/jedi-workshop-planning-one-class-udl-why-what-how-approach',
    name: 'JEDI Workshop: Planning One Class with UDL - A Why-What-How Approach',
    description: "JEDI Workshop held 2026-04-20, 1.00-2.00pm PT, 60 minutes on Zoom. Applies Universal Design for Learning at the scale of a single class meeting rather than a whole course, on the premise that 'UDL can feel overwhelming at the scale of an entire course'. Covers Why (engagement), What (representation) and How (flexible demonstration of learning), and aims at a sustainable planning habit that scales across a semester. Facilitator not named on the page." },

  { url: 'https://ceetl.sfsu.edu/event/jedi-workshop-neurodivergence-classroom',
    name: 'JEDI Workshop on Neurodivergence in the Classroom',
    description: "JEDI Workshop held 2025-04-08, 10.30am-12.00pm PT, in person in LIB 242 with a hybrid Zoom option on request. Titled 'Recognizing and Supporting Neurodivergence in the Classroom'. Facilitated by Dr. Sacha Joseph-Matthews, VP and Chief Diversity, Equity and Inclusion Officer at CSU Stanislaus. Presented in conjunction with the CSU/SF State Black Success Initiative." }
] AS page
MERGE (w:Webpage {url: page.url})
  ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
                w.no_longer_exists = false,
                w.depreciated = false
  SET w.name = page.name,
      w.description = page.description,
      w.include_in_report = true;


// ---------------------------------------------------------------------------
// 2. VISIBILITY FIX — the richest accessibility page CEETL publishes was
//    invisible to the report.
// ---------------------------------------------------------------------------

MATCH (w:Webpage {url:'https://ceetl.sfsu.edu/disability-solidarity-statement-and-resources'})
SET w.include_in_report = true;


// ---------------------------------------------------------------------------
// 3. ATTACH — public disability/accessibility advocacy guidance
// ---------------------------------------------------------------------------

MATCH (g {unique_id:'56faed88ca424e00b8e2d0fad7b538dd'})
MATCH (w:Webpage)
WHERE w.url IN [
  'https://ceetl.sfsu.edu/video-communications-zoom',
  'https://ceetl.sfsu.edu/mission-vision-and-core-values',
  'https://ceetl.sfsu.edu/courses-and-programs',
  'https://ceetl.sfsu.edu/call-2026-ceetl-teaching-awards',
  'https://ceetl.sfsu.edu/learning-modes',
  'https://ceetl.sfsu.edu/teaching-generative-ai',
  'https://ceetl.sfsu.edu/conversations-about-challenging-topics',
  'https://ceetl.sfsu.edu/event/discussion-circle-supporting-students-disabilities-0',
  'https://ceetl.sfsu.edu/event/new-faculty-tlc-udl'
]
MERGE (g)-[:is_documented_by]->(w);


// ---------------------------------------------------------------------------
// 4. ATTACH — CEETL courses containing accessibility guidance
// ---------------------------------------------------------------------------

MATCH (g {unique_id:'88eb8ffba0224bf3a48e21d02dea2af9'})
MATCH (w:Webpage)
WHERE w.url IN [
  'https://ceetl.sfsu.edu/udl',
  'https://ceetl.sfsu.edu/bridging-canvas-0',
  'https://ceetl.sfsu.edu/equity-5-supporting-student-success'
]
MERGE (g)-[:is_documented_by]->(w);


// ---------------------------------------------------------------------------
// 5. ATTACH — JEDI Faculty Training (its own source page + the JEDI workshops)
// ---------------------------------------------------------------------------

MATCH (s {unique_id:'6d71107d0f0d410199999a222dcb2528'})
MATCH (w:Webpage)
WHERE w.url IN [
  'https://ceetl.sfsu.edu/jedi-pie-institute-course',
  'https://ceetl.sfsu.edu/event/jedi-workshop-planning-one-class-udl-why-what-how-approach',
  'https://ceetl.sfsu.edu/event/jedi-workshop-neurodivergence-classroom'
]
MERGE (s)-[:is_documented_by]->(w);
