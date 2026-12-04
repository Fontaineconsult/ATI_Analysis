// =====================================================================================
// CSU East Bay 2025-2026 instruction entries: documentation, relocations and evidence links.
// /implementation-rectify, YSE and corpus modes, run 2026-11-24 by Daniel Fontaine.
//
// WHY THIS PASS RAN
//   The CSU East Bay 2025-2026 instruction review ran four steps: a Source Text refresh of
//   every CSUEB page in the graph, a domain sweep of csueastbay.edu, a rectify search for
//   each of the 31 instruction indicators, and a maturity review of each. This file applies
//   the evidence and documentation proposals those reviews made. The reviews are read-only
//   working notes; this file is the record of what changed.
//
// WHAT THE SEARCHES FOUND
//   - Online Campus moved its faculty support pages from /online/ to /academictech/. The
//     Accessibility Compliance page and the Faculty Workshops page return 404 at the old
//     URLs. The Quality Assurance program page loads at both addresses.
//   - The CSUEB /ict/ pages now redirect to the SFBRN site. About ICT Purchases moved to
//     sfbrn.calstate.edu/about-technology-purchases, without the CSUEB overview.
//   - The sweep found the AY 25-26 course materials checklist (a PDF), the 2024 to 2026
//     Back to the Bay programs, the 2025 session archive, the Online Campus tools pages, the
//     Accessibility Services accommodations page for faculty and the Senate page of the
//     Affordable Learning Solutions subcommittee. None of them was in the graph.
//   - Many evidence links were unrated or had no control flag. Several were rated 3 where
//     their own rationale described partial coverage.
//   - Two reviews disagree about the Online Campus semester workshop schedules (Fall 2025,
//     Spring 2026). The 8.11 and 8.12 reviews call them Online Campus calendars that
//     belong to Accessibility Compliance. The 7.5 and 8.3 reviews cite them as Back to
//     the Bay material. Section 4 attaches the schedules to Accessibility Compliance, and
//     section 5 writes the 7.5 and 8.3 Back to the Bay rationales from the August 2025
//     program alone, which is the more conservative reading.
//   - The 4.11 review sets About ICT Purchases - VPAT to external, because SFBRN runs the
//     purchase review. The 5.14 and 5.16 reviews proposed internal links from the same item.
//     This file marks all three external, the more conservative claim.
//
// SECTIONS
//   1. New Webpages and one new Document.
//   2. Relocations: copy documentation edges to the new pages, flag the old pages.
//   3. Documentation attachments, with year curation.
//   4. Year re-curation of the Back to the Bay slides and sign-in sheet; workshop schedules
//      added to Accessibility Compliance.
//   5. New evidence links (60).
//   6. Re-rates and control flags on existing evidence links (57).
//   7. Bar claims (satisfies) where a review changed the list.
//   8. Retired-flag hygiene on three items whose retired is null.
//   9. Edge removal, for the user's veto: 24-25 CIC 47 off 8.14-ins.
//
// WHAT THIS FILE DELIBERATELY DOES NOT DO
//   - Touch status_is, ready_for_admin_review or admin_review_description. Status moves only
//     through admin review, and a separate file carries the summary edits.
//   - Write raw_text. The query layer stamps raw_text_captured, and raw Cypher would leave a
//     mirror with no capture date. /get-source-text fills the new pages.
//   - Create implementations. The sweep and the reviews proposed TidyUP, the drop-in
//     accessibility working sessions, the AY 25-26 checklist as its own Guidance, 25-26
//     CIC 53, student assistant remediation training and an orientation segment. Each needs
//     an owner and an artifact first, so they are reported, not written.
//   - Unwire retired implementations. These retired items still evidence 2025-2026 entries:
//     Policy on Timely Adoption (667e1005..., on 1.1 and 4.5), Accessible Remediation
//     (95d2eb59..., on 5.11 and 5.13), ICT Training Materials & Supplemental Documentation
//     (76cacaee..., on 5.13), VPAT Process (ced2a168..., on 5.16) and CSUEB Equal Access Plan
//     EAP (60d2aebb..., on 6.9). The grade already ignores a retired item, and removing a
//     link changes what the year claims, so the links stay.
//   - Attach github.com/oshrizak/equalify-iris-canvas or the ATI Analysis GitHub repo page.
//     The Iris repository was created on 2026-10-22, which is 2026-2027 work. The repo page
//     is excluded because of a repository exposure issue.
//   - Rewrite descriptions. The 4.1 review asked for a description on 22-23 CIC 6, and the
//     4.3 and 5.11 reviews found the Accessibility Compliance description still gives
//     April 24, 2026 where the live page says April 24, 2027. Both are left for a
//     description pass written from Source Text.
//   - Link PopeTech Web Accessibility Scanning to 4.11-ins. The review holds it until Zach
//     Oshri confirms faculty sites are in the scan list.
//   - Set retired on the other items whose retired is null (22-23 CIC 6, 21-22 CIC 44, 23-24
//     CIC 1, About ICT Purchases - VPAT, Accessible Course Materials Remediation Form,
//     Chancellor's Office Access to eResources, Administrative Review Process). No review
//     asked for it.
//
// VALIDATE FIRST
//   python -m app.database.cypher_runner.run_file app/database/batch/auto-assignments/curate_2026_11_24_csueb_ins_rectify.cypher
//   python -m app.database.cypher_runner.run_file app/database/batch/auto-assignments/curate_2026_11_24_csueb_ins_rectify.cypher --execute
// =====================================================================================


// --- 1. New Webpages and Documents ---------------------------------------------------
// Every URL below was checked against the graph on 2026-11-24, by url and by uri_path,
// and none was present. Each one is attached in section 2 or 3. The first three replace
// pages that moved.

MERGE (w:Webpage {url: "https://www.csueastbay.edu/academictech/accessibility/index.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Accessibility and Compliance (Online Campus)",
              w.description = "Online Campus page telling faculty that active course content in Canvas must conform to WCAG 2.1 AA by April 24, 2027. It gives the rollout timeline from the Fall 2025 kickoff to Spring 2027 verification, links the AY 2025-26 course materials checklist and the workshop schedule, and offers a recommended syllabus accessibility statement. It replaced the /online/ page on the same subject, which returns 404.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://www.csueastbay.edu/academictech/training-and-certification/workshops.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Faculty Workshops (Online Campus)",
              w.description = "Online Campus workshop schedule for October and November 2026, including the Accessibility Compliance Update on October 22 and Canvas Help and Accessibility Working Sessions on October 29 and November 2. It names the three eLearning Specialists who hold course design consultations. It replaced the /online/ workshops page, which returns 404.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://www.sfbrn.calstate.edu/about-technology-purchases"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "About Technology Purchases (SFBRN)",
              w.description = "SFBRN page on the accessibility review of technology purchases. The CSU East Bay About ICT Purchases page now redirects to the SFBRN site, and this page holds its detailed content without the CSU East Bay overview or the Pre-Acquisition Questionnaire line.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

// A downloadable file is a Document on uri_path. file_path and storage_key stay unset,
// because they belong to uploads. The flags match the existing Document defaults.
MERGE (d:Document {uri_path: "https://www.csueastbay.edu/online/files/checklist/csueb-accessibility-checklist-AY25-26.pdf"})
ON CREATE SET d.unique_id = replace(randomUUID(), "-", ""),
              d.name = "AY 25-26 Course Materials Accessibility Checklist (Online Campus)",
              d.description = "Online Campus checklist for faculty for the 2025-26 year. It sets five priorities, gives checks for each kind of course material and a six-step UDOIT setup, and ends with a check to run before publishing. It sends third-party tools to the ICT review and names the dashboard and the UDOIT course report for tracking progress. The file carries no date and gives April 24, 2027 as the federal deadline.",
              d.include_in_report = true, d.depreciated = false,
              d.is_administrative_review_documentation = false,
              d.is_milestone_and_measures_documentation = false;

MERGE (w:Webpage {url: "https://www.csueastbay.edu/academictech/accessibility/digital-accessibility-archive/2025.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Digital Accessibility Archive 2025 (Online Campus)",
              w.description = "Panopto recordings of the Online Campus accessibility sessions held in 2025, including How to use UDOIT and TidyUP in August, an Accessibility Compliance Update in November and a Verbit webinar on Title II.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://www.csueastbay.edu/academictech/training-and-certification/quality-matters/index.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Online & Hybrid Course Quality Assurance Program (Online Campus, academictech)",
              w.description = "Online Campus page for its Quality Matters program, which has run since Spring 2015 and has certified more than 200 courses. It also covers the Quality Learning and Teaching path. The /online/ copy of the program page still loads.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://www.csueastbay.edu/academictech/training-and-certification/index.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Training and Certification (Online Campus)",
              w.description = "Online Campus page for the Quality Matters certification path and the Course Quality Transformation Grants, which pay faculty to redesign courses. It lists the certified courses.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://www.csueastbay.edu/academictech/training-and-certification/quality-matters/course-development-timeline.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Development Timeline for New Course (Online Campus)",
              w.description = "Online Campus timeline for building a new online or hybrid course. Four weeks before launch, it tells faculty to run UDOIT, TidyUP and a manual accessibility review. The page is undated.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://www.csueastbay.edu/academictech/faculty-support/tools-applications/index.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "External Tools & Applications (Online Campus)",
              w.description = "Online Campus page on Canvas tools. It tells faculty to email canvas@csueastbay.edu about a tool that is not listed, and says Online Campus will evaluate the tool for compatibility, security and accessibility. The page is undated.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://www.csueastbay.edu/academictech/faculty-support/tools-applications/learning-technologies-and-services-guide.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Learning Technologies and Services Guide (Online Campus)",
              w.description = "Online Campus guide to each supported teaching tool, with the vendor's accessibility statement or VPAT for Respondus, Turnitin, Panopto, Zoom, Edpuzzle, Kahoot, CourseArc and Articulate. Its accessibility section covers Acrobat, the Microsoft checker, UDOIT, TidyUP and the course materials checklist.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://www.csueastbay.edu/accessibility/faculty-resources/accommodations.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Accommodations (Accessibility Services faculty resources)",
              w.description = "Accessibility Services page for faculty. It tells faculty that a student starts accessible media with a form from Information Technology Solutions, which does the conversion, and asks faculty to meet the textbook adoption deadlines. It also covers accessible testing.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://www.csueastbay.edu/facultydevelopment/back-to-the-bay/back-to-the-bay-2026.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Back to the Bay 2026",
              w.description = "Program for Back to the Bay on August 13, 2026. Accessibility sessions: Accessibility in Your Canvas Course (Zach Oshri), Teaching Students to Make their Work Accessible (Dale Ireland), and Accessibility Services: Ask Us Anything.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://www.csueastbay.edu/facultydevelopment/back-to-the-bay/back-to-the-bay-2025.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Back to the Bay 2025",
              w.description = "Program for Back to the Bay on August 14, 2025, sponsored by Academic Affairs, the Office of Faculty Development and the Online Campus. Accessibility sessions: Meeting New ADA Accessibility Requirement (Roger Wen), Enhancing Course Accessibility with UDOIT and TidyUP, and Drop-In Accessibility Working Sessions I and II. The program says UDOIT has replaced Ally in all Canvas courses.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://www.csueastbay.edu/facultydevelopment/back-to-the-bay/back-to-the-bay-2024.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Back to the Bay 2024",
              w.description = "Program for Back to the Bay on August 15, 2024, with a UDL 101 session, an Ally session and Accessibility Services: Ask Us Anything.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://www.csueastbay.edu/senate/committees/cic/learning-solutions.html"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Affordable Learning Solutions Subcommittee of CIC (Academic Senate)",
              w.description = "Academic Senate page for the Affordable Learning Solutions subcommittee of the Committee on Instruction and Curriculum. Its members include Accessibility Services, the bookstore and the Online Campus. The page posts agendas and minutes for five meetings from November 18, 2025 to April 24, 2026.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

// The two Follett articles back the new 1.2-ins link from ScreenSteps Faculty Guides
// (section 5). If that link is vetoed, delete these two pages and their section 3
// attachments with it.
MERGE (w:Webpage {url: "https://csueastbay.screenstepslive.com/a/2063269-follett-textbook-selection"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Follett Textbook Selection (ScreenSteps)",
              w.description = "Canvas for Faculty guide that shows faculty how to select textbooks in Follett Discover. Online Campus updated the guide on June 9, 2026.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;

MERGE (w:Webpage {url: "https://csueastbay.screenstepslive.com/a/1733450-how-to-access-the-follett-discover-tool-in-canvas"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "How to Access the Follett Discover Tool in Canvas (ScreenSteps)",
              w.description = "Canvas for Faculty guide that shows faculty how to open Follett Discover from inside a Canvas course to submit a textbook adoption.",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false;


// --- 2. Relocations ------------------------------------------------------------------
// Each moved page gets a twin edge to its new address from every implementation the old
// page documents. The edges come from the graph, not from a list typed here. On
// 2026-11-24 those were Accessibility Compliance for Digital Teaching & Learning
// (71f8b7e0...) for the first two pages and About ICT Purchases - VPAT (86d96d17...) for
// the third. The old page stays attached, flagged no_longer_exists, so past years keep
// their record.

// Accessibility Compliance page: copy the year lists as they are (2025-2026 today).
MATCH (i)-[r:is_documented_by]->(old:Webpage {url: "https://www.csueastbay.edu/online/faculty-support-services/accessibility-compliance-for-digital-teaching-learning.html"})
MATCH (new:Webpage {url: "https://www.csueastbay.edu/academictech/accessibility/index.html"})
MERGE (i)-[r2:is_documented_by]->(new)
ON CREATE SET r2.added_date = date("2026-11-24"), r2.modified_date = date("2026-11-24"),
              r2.included_in_years = coalesce(r.included_in_years, []),
              r2.excluded_from_years = coalesce(r.excluded_from_years, []);

// Workshops page: the new page lists October and November 2026 sessions only, so it is
// included from 2026-2027 rather than copying the old 2025-2026 list.
MATCH (i)-[r:is_documented_by]->(old:Webpage {url: "https://www.csueastbay.edu/online/training-and-certification/workshops.html"})
MATCH (new:Webpage {url: "https://www.csueastbay.edu/academictech/training-and-certification/workshops.html"})
MERGE (i)-[r2:is_documented_by]->(new)
ON CREATE SET r2.added_date = date("2026-11-24"), r2.modified_date = date("2026-11-24"),
              r2.included_in_years = ["2026-2027"],
              r2.excluded_from_years = coalesce(r.excluded_from_years, []);

// About ICT Purchases: copy the year lists as they are (2024-2025 to 2026-2027 today).
MATCH (i)-[r:is_documented_by]->(old:Webpage {url: "https://www.csueastbay.edu/ict/about-ict-purchases/index.html"})
MATCH (new:Webpage {url: "https://www.sfbrn.calstate.edu/about-technology-purchases"})
MERGE (i)-[r2:is_documented_by]->(new)
ON CREATE SET r2.added_date = date("2026-11-24"), r2.modified_date = date("2026-11-24"),
              r2.included_in_years = coalesce(r.included_in_years, []),
              r2.excluded_from_years = coalesce(r.excluded_from_years, []);

// The two /online/ pages return 404. The /ict/ page redirects to the SFBRN site.
MATCH (w:Webpage)
WHERE w.url IN ["https://www.csueastbay.edu/online/faculty-support-services/accessibility-compliance-for-digital-teaching-learning.html",
                "https://www.csueastbay.edu/online/training-and-certification/workshops.html",
                "https://www.csueastbay.edu/ict/about-ict-purchases/index.html"]
SET w.no_longer_exists = true;


// --- 3. Documentation attachments ----------------------------------------------------
// Year curation: 2025-2026 where the practice ran during the year, 2026-2027 for the
// August 2026 program, 2024-2025 for the August 2024 program. The tools pages and the
// accommodations page are undated captures from November 2026; the lead review placed
// them in 2025-2026 as standing practice. The course development timeline is also
// undated, and the 6.5 review asks for its date before anyone cites it for 2025-26, so
// it is included from 2026-2027 only. Each attachment appears once, though several
// reviews proposed it.

// Accessibility Compliance for Digital Teaching & Learning: the AY 25-26 checklist
// (4.3, 5.12, 5.13, 6.2, 6.7, 6.8, 7.3, 7.5, 8.13) and the 2025 session archive (4.3,
// 8.12, 8.3).
MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})
MATCH (d:Document {uri_path: "https://www.csueastbay.edu/online/files/checklist/csueb-accessibility-checklist-AY25-26.pdf"})
MERGE (i)-[r:is_documented_by]->(d)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})
MATCH (w:Webpage {url: "https://www.csueastbay.edu/academictech/accessibility/digital-accessibility-archive/2025.html"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

// UDOIT Course Accessibility Scanning & Bulk Remediation: the checklist sets the
// per-term UDOIT run faculty do (6.7).
MATCH (i:Process {unique_id: "f3528420ca4e4fa58690aed414fc8607"})
MATCH (d:Document {uri_path: "https://www.csueastbay.edu/online/files/checklist/csueb-accessibility-checklist-AY25-26.pdf"})
MERGE (i)-[r:is_documented_by]->(d)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

// ScreenSteps Faculty Guides: the Learning Technologies and Services Guide (4.1, 4.3,
// 7.5, 8.3) and the two Follett articles (1.2).
MATCH (i:Guidance {unique_id: "5bdfb2fe90d0419cb1359ff2de48edae"})
MATCH (w:Webpage {url: "https://www.csueastbay.edu/academictech/faculty-support/tools-applications/learning-technologies-and-services-guide.html"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

MATCH (i:Guidance {unique_id: "5bdfb2fe90d0419cb1359ff2de48edae"})
MATCH (w:Webpage {url: "https://csueastbay.screenstepslive.com/a/2063269-follett-textbook-selection"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

MATCH (i:Guidance {unique_id: "5bdfb2fe90d0419cb1359ff2de48edae"})
MATCH (w:Webpage {url: "https://csueastbay.screenstepslive.com/a/1733450-how-to-access-the-follett-discover-tool-in-canvas"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

// LTI Accessibility Review and Approval Gate had no 2025-2026 documentation. The tools
// page carries its public intake line (4.11, 5.14, 6.9, 8.13). The services guide lists
// each tool's accessibility statement (5.16, 6.9, 8.13). The Canvas LTI P2P Review
// workbook, already in the graph, holds the 2026 per-vendor review dates (5.14, 5.15).
MATCH (i:Process {unique_id: "7f88a439-2b4c-4fe2-8816-0ce896418a7d"})
MATCH (w:Webpage {url: "https://www.csueastbay.edu/academictech/faculty-support/tools-applications/index.html"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

MATCH (i:Process {unique_id: "7f88a439-2b4c-4fe2-8816-0ce896418a7d"})
MATCH (w:Webpage {url: "https://www.csueastbay.edu/academictech/faculty-support/tools-applications/learning-technologies-and-services-guide.html"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

MATCH (i:Process {unique_id: "7f88a439-2b4c-4fe2-8816-0ce896418a7d"})
MATCH (d:Document {unique_id: "0739e1982e904c6fb4ea795535238c05"})
MERGE (i)-[r:is_documented_by]->(d)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

// Accessible Media Production: the faculty accommodations page (4.5, 6.8).
MATCH (i:Service {unique_id: "68c788ad-e912-47d2-b558-492a936b4958"})
MATCH (w:Webpage {url: "https://www.csueastbay.edu/accessibility/faculty-resources/accommodations.html"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

// Affordable Learning Committee (CSUEB): the Senate subcommittee page, with 2025-26
// agendas and minutes (1.1).
MATCH (i:Process {unique_id: "f3f85749560a4843b6871d4e00a5e611"})
MATCH (w:Webpage {url: "https://www.csueastbay.edu/senate/committees/cic/learning-solutions.html"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

// Online & Hybrid Course Quality Assurance Program: the /academictech/ program page
// (6.4, 6.5, 7.3, 8.12), the Training and Certification page (6.5) and the course
// development timeline (4.3, 6.4, 6.5; 2026-2027, see the note at the top of section 3).
MATCH (i:Process {unique_id: "cafc6490ea5d490694b56b814da4b06a"})
MATCH (w:Webpage {url: "https://www.csueastbay.edu/academictech/training-and-certification/quality-matters/index.html"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

MATCH (i:Process {unique_id: "cafc6490ea5d490694b56b814da4b06a"})
MATCH (w:Webpage {url: "https://www.csueastbay.edu/academictech/training-and-certification/index.html"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

MATCH (i:Process {unique_id: "cafc6490ea5d490694b56b814da4b06a"})
MATCH (w:Webpage {url: "https://www.csueastbay.edu/academictech/training-and-certification/quality-matters/course-development-timeline.html"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2026-2027"], r.excluded_from_years = [];

// Annual Back to the Bay Workshops: one program page per year (4.1, 7.5, 8.1, 8.11,
// 8.12, 8.3).
MATCH (i:Guidance {unique_id: "b94c1cd15fff4659a2ae6bbcecca54e5"})
MATCH (w:Webpage {url: "https://www.csueastbay.edu/facultydevelopment/back-to-the-bay/back-to-the-bay-2025.html"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

MATCH (i:Guidance {unique_id: "b94c1cd15fff4659a2ae6bbcecca54e5"})
MATCH (w:Webpage {url: "https://www.csueastbay.edu/facultydevelopment/back-to-the-bay/back-to-the-bay-2024.html"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2024-2025"], r.excluded_from_years = [];

MATCH (i:Guidance {unique_id: "b94c1cd15fff4659a2ae6bbcecca54e5"})
MATCH (w:Webpage {url: "https://www.csueastbay.edu/facultydevelopment/back-to-the-bay/back-to-the-bay-2026.html"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-24"), r.modified_date = date("2026-11-24"),
              r.included_in_years = ["2026-2027"], r.excluded_from_years = [];


// --- 4. Year re-curation of existing documentation edges -----------------------------
// The slides "Accessibility In your Canvas Course 2" and their sign-in sheet match Zach
// Oshri's session at Back to the Bay on August 13, 2026, which falls in 2026-2027. The
// statement moves both from 2025-2026 to 2026-2027 on the Back to the Bay edge. The
// guard makes a re-run a no-op.
MATCH (i:Guidance {unique_id: "b94c1cd15fff4659a2ae6bbcecca54e5"})-[r:is_documented_by]->(d:Document)
WHERE d.unique_id IN ["ec77427177ac4020acd50268dbf45b24", "e44f250c9e994660834b2a46d928b0b0"]
  AND ("2025-2026" IN r.included_in_years OR NOT "2026-2027" IN r.included_in_years)
SET r.included_in_years = [yr IN r.included_in_years WHERE yr <> "2025-2026"]
                          + CASE WHEN "2026-2027" IN r.included_in_years THEN [] ELSE ["2026-2027"] END,
    r.modified_date = date("2026-11-24");

// The Fall 2025 and Spring 2026 workshop schedules are Online Campus semester calendars
// (8.11 and 8.12 reviews). This statement attaches them to Accessibility Compliance for
// Digital Teaching & Learning with the years they hold on the Back to the Bay edge. The
// Back to the Bay edge stays in place: removing it is a separate decision, and the
// schedules list Back to the Bay sessions too.
MATCH (b:Guidance {unique_id: "b94c1cd15fff4659a2ae6bbcecca54e5"})-[r:is_documented_by]->(d:Document)
WHERE d.unique_id IN ["6c951a7b44ef4d5bb21bb653922617c6", "62fd7431e78347c7a7be670edea9abfb"]
MATCH (c:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})
MERGE (c)-[r2:is_documented_by]->(d)
ON CREATE SET r2.added_date = date("2026-11-24"), r2.modified_date = date("2026-11-24"),
              r2.included_in_years = coalesce(r.included_in_years, []),
              r2.excluded_from_years = coalesce(r.excluded_from_years, []);


// --- 5. New evidence links -------------------------------------------------------------
// Each link carries strength, control and rationale in one statement, so no link renders
// as an unqualified claim. Rationales come from the review files, edited to name the
// actor and to drop graph vocabulary. None of these 60 pairs had an edge on 2026-11-24.

// 1.1-ins
MATCH (i:Guidance {unique_id: "8550dd14-54a2-4e5f-8a34-185867067b24"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.1-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "Accessibility Services publishes the adoption deadlines set under the directive, mid-March for summer and fall and mid-October for winter and spring. It tells faculty that remediating a textbook takes four to six weeks.";

// 1.2-ins
MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.2-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "Academic Affairs Directive 2018-01 writes down the adoption practice. The Provost sets due dates with Accessibility Services and the bookstore, faculty hired after the date use the department's adopted text, and chairs handle exceptions. The record does not show the practice enforced.";

MATCH (i:Guidance {unique_id: "5bdfb2fe90d0419cb1359ff2de48edae"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.2-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The Canvas for Faculty manual shows faculty how to select textbooks in Follett Discover from inside Canvas. It is guidance on completing an adoption, not training on the deadline.";

// 4.1-ins
MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.1-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "The Online Campus page tells faculty that active course content in Canvas must conform to WCAG 2.1 AA. It sets the readiness timeline, offers the AY 2025-26 course materials checklist and links the workshop schedule.";

MATCH (i:Guidance {unique_id: "b11aeb9293af4f8eb8d0ed1b1dc8f329"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.1-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The Online Campus adds a university template to every Canvas course each term, and the template carries the accommodations statement. Cheryl Saelee described the template in September 2026, and no copy is on file.";

MATCH (i:Process {unique_id: "cafc6490ea5d490694b56b814da4b06a"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.1-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The Online Campus pairs faculty with eLearning Specialists to build online and hybrid Canvas courses to the Quality Matters rubric. It reaches only courses that enter the program.";

// 4.11-ins
MATCH (i:Guidance {unique_id: "b84b0f46b2f64332b67abd5014efe725"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.11-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The ATI web pages give anyone who builds a site a quick-start checklist and testing methods for WCAG 2.1 AA. A faculty member maintaining a site could use the checklist, but nothing directs faculty to it and nobody reviews the result.";

// 4.5-ins
MATCH (i:Process {unique_id: "f3528420ca4e4fa58690aed414fc8607"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.5-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Online Campus adds its student remediators to live Canvas courses in a designer role, which is the course access the indicator asks for. No record shows alternate media staff use that access.";

// 5.11-ins
MATCH (i:Guidance {unique_id: "f6df870190d64e2089f6c985c46f5d1d"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.11-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "The ATI captioning page requires accurate captions on all instructional video, transcripts for audio-only content and corrected auto captions, and asks vendors to deliver purchased media captioned. It sets captioning priorities and names Accessibility Services or Online Campus as the route for course media. It does not cover audio description or turnaround.";

MATCH (i:Guidance {unique_id: "5bdfb2fe90d0419cb1359ff2de48edae"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.11-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "The Online Campus guide \"Connect Panopto / Verbit for Auto Captioning\" tells faculty how to caption new videos by folder default and how to order captions for an existing video, with turnaround of up to about 72 hours. This was the faculty captioning route during 2025-2026.";

// 5.12-ins
MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.12-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Directive 2018-01, filed with this policy, requires faculty to submit \"textbooks, course readers, and other course materials\" to the bookstore by the adoption deadline, so readers reach remediation in time. It says nothing about building readers accessibly.";

MATCH (i:Guidance {unique_id: "4d43f6f74e0f4d29bd351db948a6d9fa"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.12-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The ATI Instructional Materials page lists course readers among the materials that must be accessible. The faculty page tells instructors to post reading lists early and to contact Online Campus or Accessibility Services for remediation.";

MATCH (i:Service {unique_id: "68c788ad-e912-47d2-b558-492a936b4958"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.12-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The Accessible Media team converts non-textbook course materials, including items uploaded to Canvas or linked in the syllabus, for students approved for the accommodation. A reader an instructor posts falls under that service.";

MATCH (i:Service {unique_id: "3d7a8864f9f94f66a7b84c9bd246536e"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.12-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Online Campus remediates PDFs, Word files and PowerPoints in Canvas on a faculty request. A reader posted as a PDF can go through the form, but the form does not name readers.";

// 5.13-ins
MATCH (i:Service {unique_id: "3d7a8864f9f94f66a7b84c9bd246536e"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.13-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "Faculty use the Online Campus form to ask for remediation of scanned PDFs, Word files and PowerPoints in their Canvas courses. It is the intake for the remediation side and does not cover creation or selection.";

MATCH (i:Process {unique_id: "f3528420ca4e4fa58690aed414fc8607"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.13-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "Online Campus student assistants pull the files UDOIT flags out of a course, remediate them in ABBYY, Acrobat, Word and PowerPoint, and push them back, or remediate in the live course. This is the remediation workflow behind the request form.";

MATCH (i:Guidance {unique_id: "5bdfb2fe90d0419cb1359ff2de48edae"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.13-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "Online Campus publishes step-by-step guides for checking PDF accessibility, setting reading order and running OCR in Acrobat, and for fixing Google Docs with Grackle. Faculty use the guides to create and fix their own documents.";

MATCH (i:Guidance {unique_id: "4d43f6f74e0f4d29bd351db948a6d9fa"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.13-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The ATI faculty page tells instructors not to upload scanned PDFs that are not OCRed or tagged, and to contact Online Campus or Accessibility Services for remediation. That is general direction, not a document process.";

MATCH (i:Tracking {unique_id: "61a432eed0524761924555edcce79884"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.13-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The dashboard scores each department's courses nightly from UDOIT reports, and Zach Oshri contacts departments that trend badly. The scores cover course content broadly, not documents alone.";

// 5.14-ins. About ICT Purchases - VPAT is external here and on 4.11 and 5.16 (see header).
MATCH (i:Guidance {unique_id: "86d96d17d43d44cd84c0c637265abd23"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.14-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "external",
              e.rationale = "The ATI procurement page tells requesters to submit every technology product for accessibility review before adoption, free and trial software included. SFBRN runs the review. The page states the requirement and records no review.";

MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.14-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The Online Campus compliance page tells faculty to take third-party tools through the ICT accessibility review when they adopt or renew a tool. It tells faculty to provide an accessible alternative when a resource cannot be remediated, and it records neither step.";

MATCH (i:Procedure {unique_id: "f8e96ec87cb24b4cad8667483f7a5564"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.14-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "external",
              e.rationale = "SFBRN reviewers check the conformance report of a tool that reaches CSUBuy, as they did for StudyStash in March 2026 before its June install in Canvas. A free tool reaches the review only when someone files a requisition.";

MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.14-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "CIC 47 tells instructors to submit third-party platforms for ICT review each year, three months before use, and makes instructors and departments build an equitable alternative when a platform is inaccessible. The record does not show that the full Academic Senate approved the policy.";

// 5.15-ins
MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.15-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "CIC 47 tells faculty to prefer accessible textbooks, check each year that their publishers meet Title II, and submit scanned materials for remediation by the adoption deadline. It assigns the work to instructors and departments and sets no review step at adoption. The record does not show that the full Academic Senate approved the policy.";

MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.15-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The Online Campus compliance page tells faculty to take publisher platforms through the ICT accessibility review when they adopt or renew them. The page offers one sentence of guidance and records no review.";

MATCH (i:Guidance {unique_id: "8550dd14-54a2-4e5f-8a34-185867067b24"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.15-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Accessibility Services sets textbook adoption deadlines of mid-March and mid-October because remediating a textbook takes four to six weeks. The deadlines plan conversion for students with accommodations, not review of the publisher content.";

MATCH (i:Service {unique_id: "68c788ad-e912-47d2-b558-492a936b4958"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.15-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The Accessible Media team converts a student's textbooks into accessible formats after Disability Services approves the accommodation and the student shows proof of purchase. It remediates publisher content after adoption and reviews nothing at selection.";

MATCH (i:Procedure {unique_id: "f8e96ec87cb24b4cad8667483f7a5564"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.15-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "external",
              e.rationale = "SFBRN reviews the conformance report of publisher software that reaches CSUBuy. The October 2026 inventory records no requisition for the publisher courseware in Canvas, so most publisher content never reaches the review.";

// 5.16-ins
MATCH (i:Procedure {unique_id: "f8e96ec87cb24b4cad8667483f7a5564"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.16-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "external",
              e.rationale = "SFBRN reviewers check each requisitioned tool's conformance report, license renewals included, as they did for Padlet in May 2026 and Respondus in June 2026. A tool that costs the campus nothing reaches the review only through a $0 requisition, and the October 2026 inventory shows most free tools have none.";

MATCH (i:Guidance {unique_id: "86d96d17d43d44cd84c0c637265abd23"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.16-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "external",
              e.rationale = "The ATI procurement page tells requesters to submit every technology product for accessibility review, free and trial software included. SFBRN runs the review. The page states the requirement and records no review.";

MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.16-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The Online Campus compliance page tells faculty to take third-party tools through the ICT accessibility review when they adopt or renew a tool. It is guidance and records no review.";

MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.16-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "CIC 47 tells instructors to submit third-party platforms such as ALEKS and SPSS for ICT review every year and to search each year for accessible replacements. The record does not show that the full Academic Senate approved the policy.";

// 6.2-ins
MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.2-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "CIC 47 tells instructors to select third-party materials that are already accessible, check their own materials with accessibility checkers, and take third-party platforms through the ICT review each year. It assigns the duty to instructors and departments, and no one verifies materials at adoption. The record does not show that the full Academic Senate approved the policy.";

MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.2-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The Online Campus compliance page and its AY 2025-26 course materials checklist show faculty how to check documents, media and Canvas pages, and send faculty to the ICT review for third-party tools. The page guides authoring and verifies nothing.";

MATCH (i:Guidance {unique_id: "5bdfb2fe90d0419cb1359ff2de48edae"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.2-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The Online Campus guide library gives faculty step-by-step instructions for authoring accessible materials, including the Acrobat accessibility check, PDF reading order and Grackle Docs. The guides support authoring and require nothing.";

MATCH (i:Process {unique_id: "cafc6490ea5d490694b56b814da4b06a"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.2-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Online Campus pairs each faculty member in the program with an eLearning Specialist to build the course to the Quality Matters rubric, which includes accessibility, and pays for the work from its base budget. Faculty join voluntarily, and five courses were certified in 2024-25.";

MATCH (i:Procedure {unique_id: "f8e96ec87cb24b4cad8667483f7a5564"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.2-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "external",
              e.rationale = "SFBRN reviews the conformance report of course software bought through CSUBuy before purchase. Textbooks and faculty-authored materials do not pass through the review.";

// 6.4-ins
MATCH (i:Process {unique_id: "cafc6490ea5d490694b56b814da4b06a"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.4-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "eLearning Specialists peer review each course in the program against the Quality Matters rubric, which includes accessibility, before the course goes to official review. Faculty join voluntarily, and the record does not say how the review checks accessibility in 2025-26.";

MATCH (i:Tracking {unique_id: "61a432eed0524761924555edcce79884"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.4-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The dashboard scores each department's Canvas courses from nightly UDOIT reports, and the ATI Coordinator contacts departments that score poorly. The outreach reaches courses after posting.";

MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.4-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "CIC 47 tells instructors to remediate materials before the first day of instruction and to make materials added mid-term accessible before students use them. It assigns the work to instructors and sets no review step. The record does not show that the full Academic Senate approved the policy.";

MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.4-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The AY 2025-26 course materials checklist on the Online Campus compliance page gives faculty a check to run before they publish course content. Faculty run the check themselves, and nothing records that they ran it.";

// 6.7-ins
MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.7-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "The Online Campus page sets the evaluation calendar for the readiness program, with a content audit baseline in Fall 2025 and course-level scans in Spring 2026. Its AY 2025-26 checklist tells faculty to run UDOIT before each term and to check keyboard access and captions by hand. Online Campus plans manual verification of every section for Spring 2027.";

MATCH (i:Guidance {unique_id: "5bdfb2fe90d0419cb1359ff2de48edae"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.7-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The \"Using UDOIT to Check Accessibility\" guide shows faculty how to scan their own course. It documents the automated method and sets no schedule.";

// 6.8-ins
MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.8-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "The Online Campus page sets the order of course remediation. High-enrollment and prerequisite courses form the first wave in Spring 2026, and remaining sections follow in Fall 2026. The page links the live dashboard that tracks progress by college, department and course, but it does not rank courses by the severity of their barriers.";

MATCH (i:Service {unique_id: "68c788ad-e912-47d2-b558-492a936b4958"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.8-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Accessibility Services confirms a student's eligibility for accessible materials, and the Accessible Media team then converts that student's course materials. It is the accommodation path that runs alongside course remediation, one student at a time.";

// 6.9-ins
MATCH (i:Process {unique_id: "7f88a439-2b4c-4fe2-8816-0ce896418a7d"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.9-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "The Online Campus lead reviews the conformance report for each Canvas integration a faculty member requests, and an integration that fails does not go into Canvas. A plan for an LTI tool would begin at the gate, but the gate denies failing tools and has produced no plan.";

// 7.11-ins
MATCH (i:Procedure {unique_id: "f8e96ec87cb24b4cad8667483f7a5564"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-7.11-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "external",
              e.rationale = "SFBRN reviewers check the accessibility of products bought through CSUBuy, and Kristin Hart reported in September 2026 that the library's licensed content goes through that review. The procedure covers acquiring licensed content only, and the library relies on a review it does not run.";

// 7.3-ins
MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-7.3-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Online Campus publishes the AY 2025-26 course materials checklist and a recommended syllabus accessibility statement that faculty may adapt. Faculty reuse both as model material, but neither is an example of an accessible document.";

MATCH (i:Process {unique_id: "cafc6490ea5d490694b56b814da4b06a"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-7.3-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Online Campus maintains a master university Canvas template and syllabus templates built to the Quality Matters standards, and accessibility is one of the program's standards. Faculty build from the templates as worked examples, but no source shows how anyone checks their accessibility.";

// 7.5-ins. The Back to the Bay rationale rests on the August 2025 program only. The
// review also cited the Fall 2025 and Spring 2026 Online Campus schedules, which the 8.11
// and 8.12 reviews place under Accessibility Compliance (see header).
MATCH (i:Guidance {unique_id: "5bdfb2fe90d0419cb1359ff2de48edae"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-7.5-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "Online Campus publishes step-by-step guides faculty follow to build and check accessible Canvas content and documents, covering UDOIT, Acrobat checks, reading order, OCR and Grackle Docs. The guides are a direct resource for faculty, but nothing records how Online Campus keeps them current.";

MATCH (i:Guidance {unique_id: "b94c1cd15fff4659a2ae6bbcecca54e5"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-7.5-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "Back to the Bay on August 14, 2025 ran a UDOIT and TidyUP session and two drop-in working sessions where faculty fixed their own courses. Faculty choose which sessions to attend.";

MATCH (i:Guidance {unique_id: "b11aeb9293af4f8eb8d0ed1b1dc8f329"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-7.5-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Cheryl Saelee reported in September 2026 that Online Campus adds this template to every Canvas course each term and that it includes the accommodations statement for students with disabilities. Her email is the only record, so the link stays indirect until the screenshot she offered is on file.";

MATCH (i:Guidance {unique_id: "8550dd14-54a2-4e5f-8a34-185867067b24"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-7.5-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Accessibility Services tells faculty the textbook adoption deadlines, the limits of automatic captioning and how to request captioning, and offers sample syllabus statements. The guidance helps faculty prepare accessible courses, but its subject is accommodation timing more than content creation.";

// 8.1-ins
MATCH (i:Guidance {unique_id: "b94c1cd15fff4659a2ae6bbcecca54e5"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.1-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Academic Affairs sponsors Back to the Bay, and the August 14, 2025 program carried Roger Wen's session for the whole campus on the new ADA accessibility requirement. The session spread knowledge of accessibility responsibilities, but no executive delivered it and no campaign plan connects it to other messages.";

// 8.12-ins
MATCH (i:Guidance {unique_id: "b94c1cd15fff4659a2ae6bbcecca54e5"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.12-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "Back to the Bay is Faculty Development's annual event, co-sponsored by Online Campus, and its August 14, 2025 program carried four accessibility sessions alongside an Accessibility Services forum. It shows accessibility inside Faculty Development's own programming, but faculty choose their sessions and no attendance record exists for 2025.";

// 8.13-ins
MATCH (i:Tracking {unique_id: "61a432eed0524761924555edcce79884"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.13-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "Online Campus pulls UDOIT reports into a department scorecard every night and contacts departments that trend worse. Accessibility data now directs part of academic technology's outreach to departments.";

MATCH (i:Guidance {unique_id: "5bdfb2fe90d0419cb1359ff2de48edae"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.13-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Online Campus's help library carries accessibility how-tos for UDOIT, Adobe Acrobat, Grackle and Panopto-Verbit captioning next to its other tool guides. It puts accessibility instructions into academic technology support, though accessibility is not a section of the library.";

// 8.3-ins. The Back to the Bay rationale rests on the August 2025 program only, for the
// reason given above 7.5-ins.
MATCH (i:Guidance {unique_id: "b94c1cd15fff4659a2ae6bbcecca54e5"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
              e.rationale = "Back to the Bay on August 14, 2025 ran UDOIT and TidyUP training and two drop-in working sessions, the live counterpart to the written guides. Attendance is optional and counted by headcount only.";

MATCH (i:Guidance {unique_id: "8550dd14-54a2-4e5f-8a34-185867067b24"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Accessibility Services sets textbook adoption deadlines on the stated basis that remediating a textbook takes four to six weeks. The guidance is the only training material on record for the adopting step, but it is a deadline page rather than training.";

MATCH (i:Process {unique_id: "cafc6490ea5d490694b56b814da4b06a"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-csueb"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
              e.rationale = "Faculty in the program take Quality Matters or Quality Learning & Teaching workshops and work with an eLearning Specialist, and accessibility is one of the program's standards. The course development timeline tells faculty to run UDOIT, TidyUP and a manual review four weeks before launch, but no source shows how the workshops teach accessibility.";


// --- 6. Re-rates and control flags on existing links ---------------------------------
// Each statement MATCHes an edge that existed on 2026-11-24. Where the review kept the
// current rationale, only strength and control change. Two statements append a sentence
// to the current rationale, guarded so a re-run does not append it twice.

// 1.1-ins
MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-1.1-ins-csueb"})
SET e.control = "internal";

MATCH (i:Process {unique_id: "0a11fa46959a44429c32105d0fa3de7e"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-1.1-ins-csueb"})
SET e.strength = 1, e.control = "internal",
    e.rationale = "Zach Oshri's survey names who submits adoptions in each department. It supports the documented process and is not the process.";

MATCH (i:Process {unique_id: "7fef8b4080ee49b5a43eac7f7bdd7a46"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-1.1-ins-csueb"})
SET e.strength = 1, e.control = "internal",
    e.rationale = "The platform reports which sections lack an adoption and sends reminders. It entered testing in summer 2026 and does not document the process.";

MATCH (i:Process {unique_id: "f3f85749560a4843b6871d4e00a5e611"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-1.1-ins-csueb"})
SET e.strength = 1, e.control = "internal",
    e.rationale = "The Affordable Learning Solutions subcommittee of CIC maintains the adoption policy and met five times in 2025-26. It oversees the process and is not the process.";

// 1.2-ins
MATCH (i:Process {unique_id: "7fef8b4080ee49b5a43eac7f7bdd7a46"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-1.2-ins-csueb"})
SET e.strength = 2, e.control = "internal";

MATCH (i:Process {unique_id: "0a11fa46959a44429c32105d0fa3de7e"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-1.2-ins-csueb"})
SET e.control = "internal";

// 1.6-ins
MATCH (i:Process {unique_id: "7fef8b4080ee49b5a43eac7f7bdd7a46"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-1.6-ins-csueb"})
SET e.strength = 1, e.control = "internal";

// 4.1-ins. 21-22 CIC 44 and 23-24 CIC 1 have no description or page. The review rates
// them 1 pending the policy text and would drop them if none turns up.
MATCH (i:InternalPolicy {unique_id: "efa1d07bae0c4d2293472e1bb82a037c"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.1-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "The syllabus policy requires instructors to post the course syllabus in Canvas at the start of the semester. The university loads common syllabus elements, including the Accessibility Services statement, into every course shell each term.";

MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.1-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "CIC 47 tells instructors to use Canvas and to design their Canvas courses to the current WCAG standard. The record holds committee approvals and no Senate approval date.";

MATCH (i:InternalPolicy {unique_id: "cd4c3454271b4cfea377b3209bbd6bcc"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.1-ins-csueb"})
SET e.strength = 1, e.control = "internal";

MATCH (i:InternalPolicy {unique_id: "1ed2d00726df48d09ee41ecfb27f864c"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.1-ins-csueb"})
SET e.strength = 1, e.control = "internal";

MATCH (i:Guidance {unique_id: "b94c1cd15fff4659a2ae6bbcecca54e5"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.1-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "Back to the Bay on August 14, 2025 ran an Online Campus session on UDOIT, TidyUP and other accessibility checkers in Canvas, plus two drop-in working sessions on making Canvas course materials accessible. Faculty choose which sessions to attend.";

// 4.11-ins
MATCH (i:Guidance {unique_id: "86d96d17d43d44cd84c0c637265abd23"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.11-ins-csueb"})
SET e.strength = 1, e.control = "external",
    e.rationale = "SFBRN runs the purchase review, and the CSU East Bay page now redirects to the SFBRN site. A faculty-maintained site reaches the review only when the site involves a purchase.";

MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.11-ins-csueb"})
SET e.strength = 1, e.control = "internal",
    e.rationale = "The policy sets the accessibility standard for course materials. It creates no review of faculty-maintained sites, so it helps without addressing the indicator.";

MATCH (i:Process {unique_id: "7f88a439-2b4c-4fe2-8816-0ce896418a7d"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.11-ins-csueb"})
SET e.strength = 1, e.control = "internal",
    e.rationale = "Online Campus reviews the vendor tools faculty request for Canvas. Faculty do not build or maintain those tools.";

// 4.3-ins
MATCH (i:Guidance {unique_id: "8550dd14-54a2-4e5f-8a34-185867067b24"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.3-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "Accessibility Services sets the term calendar faculty work to, including textbook deadlines and captioning requests. Its online-course section covers captions, extended exam time and third-party sites, but it does not give steps for building accessible Canvas content.";

MATCH (i:Guidance {unique_id: "b94c1cd15fff4659a2ae6bbcecca54e5"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.3-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "Back to the Bay on August 14, 2025 taught faculty to run UDOIT, TidyUP and other accessibility checkers in Canvas, and ran two drop-in sessions for fixing course materials. Attendance is voluntary.";

// 4.5-ins
MATCH (i:Process {unique_id: "20b9ea3904b74d4abc7028eaa8f1f64f"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.5-ins-csueb"})
SET e.strength = 2, e.control = "internal";

// 5.11-ins
MATCH (i:Process {unique_id: "9329b070-13bd-4f42-97cf-71f1ccc04b6a"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-5.11-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "The Online Campus service turns on Verbit captioning for every new course shell, which covers creation. It does not remediate existing media or govern selection, and no record shows it running before July 2026.";

MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-5.11-ins-csueb"})
SET e.control = "internal";

// 5.12-ins
MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-5.12-ins-csueb"})
SET e.strength = 1, e.control = "internal",
    e.rationale = "Online Campus's page tells faculty to prioritize remediation of syllabi, readings and media. It never names course readers, so it helps only as the general standard.";

// 5.13-ins
MATCH (i:Process {unique_id: "ed35a02d17454d769537feb28f196751"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-5.13-ins-csueb"})
SET e.strength = 1, e.control = "internal",
    e.rationale = "Zach Oshri piloted Reflow on his own machine during 2025-2026, and no faculty could use it. It shows the remediation route Online Campus is building, not one that ran.";

MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-5.13-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "Online Campus's page links the AY 2025-26 course materials checklist and the Microsoft 365 and Adobe accessibility instructions, which tell faculty how to create accessible documents.";

// 5.14-ins
MATCH (i:Process {unique_id: "7f88a439-2b4c-4fe2-8816-0ce896418a7d"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-5.14-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "Online Campus reviews the conformance report of each Canvas integration faculty request, and an integration that fails does not enter Canvas. StudyStash, an AI learning tool, passed review in March 2026 before its June install. Tools faculty adopt outside Canvas do not pass through the gate.";

// 5.15-ins
MATCH (i:Process {unique_id: "7f88a439-2b4c-4fe2-8816-0ce896418a7d"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-5.15-ins-csueb"})
SET e.strength = 1, e.control = "internal",
    e.rationale = "Online Campus reviews the publisher platforms faculty request for Canvas and records each review as an ICT questionnaire in P2P. The publisher courseware already installed in Canvas has no review record, and Inclusive Access through Follett does not pass through the gate.";

// 5.16-ins
MATCH (i:Process {unique_id: "7f88a439-2b4c-4fe2-8816-0ce896418a7d"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-5.16-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "Online Campus reviews the conformance report of each tool faculty request, with SFBRN procurement, and a tool that fails does not enter Canvas. The gate covers selecting and adopting, not creating or remediating tools. Nimbus Learning went live in Canvas in January 2026, six months before its review opened.";

// 6.2-ins
MATCH (i:Process {unique_id: "7f88a439-2b4c-4fe2-8816-0ce896418a7d"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.2-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "The gate requires an accessibility review of each Canvas integration faculty request before adoption, which covers procuring course tools. Textbooks and documents have no equivalent check.";

MATCH (i:Procedure {unique_id: "c665c9fb582b4cd0af1b8f753960a301"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.2-ins-csueb"})
SET e.strength = 1, e.control = "external",
    e.rationale = "SFBRN writes the alternative access plan when a campus buys a product with known barriers. No CSU East Bay plan is on record for 2025-26.";

// 6.4-ins
MATCH (i:Service {unique_id: "3d7a8864f9f94f66a7b84c9bd246536e"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.4-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "Faculty request remediation of PDFs, Word files and PowerPoints in their Canvas courses, and student assistants do the work. Faculty opt in, so the form supports remediation and requires no review before posting.";

// 6.5-ins
MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.5-ins-csueb"})
SET e.strength = 1, e.control = "internal";

MATCH (i:Guidance {unique_id: "4d43f6f74e0f4d29bd351db948a6d9fa"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.5-ins-csueb"})
SET e.strength = 1, e.control = "internal";

// 6.7-ins. The dashboard keeps its rationale with one sentence added.
MATCH (i:Tracking {unique_id: "61a432eed0524761924555edcce79884"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.7-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = CASE WHEN e.rationale CONTAINS "The dashboard includes no manual evaluation." THEN e.rationale
                       ELSE e.rationale + " The dashboard includes no manual evaluation." END;

MATCH (i:Process {unique_id: "f3528420ca4e4fa58690aed414fc8607"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.7-ins-csueb"})
SET e.strength = 2, e.control = "internal";

// 6.8-ins. UDOIT keeps its rationale with one sentence added.
MATCH (i:Service {unique_id: "3d7a8864f9f94f66a7b84c9bd246536e"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.8-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "Faculty name the course and the help they need, and the student team remediates PDF, Word and PowerPoint files. The form is the request route and sets no priority order.";

MATCH (i:Process {unique_id: "f3528420ca4e4fa58690aed414fc8607"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.8-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = CASE WHEN e.rationale CONTAINS "The service does not decide which courses come first." THEN e.rationale
                       ELSE e.rationale + " The service does not decide which courses come first." END;

MATCH (i:Tracking {unique_id: "61a432eed0524761924555edcce79884"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.8-ins-csueb"})
SET e.strength = 2, e.control = "internal";

MATCH (i:Process {unique_id: "ed35a02d17454d769537feb28f196751"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.8-ins-csueb"})
SET e.strength = 1, e.control = "internal",
    e.rationale = "Reflow is an AI-assisted remediation route for PDFs in Canvas. In July 2026 it ran only on a local machine, so in 2025-26 it was a pilot, not a channel faculty could use.";

// 6.9-ins
MATCH (i:Procedure {unique_id: "c665c9fb582b4cd0af1b8f753960a301"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.9-ins-csueb"})
SET e.strength = 1, e.control = "external";

MATCH (i:Procedure {unique_id: "f8e96ec87cb24b4cad8667483f7a5564"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.9-ins-csueb"})
SET e.strength = 1, e.control = "external";

MATCH (i:Process {unique_id: "8fa315a3edae4d989f4cdc56e1e7f209"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-6.9-ins-csueb"})
SET e.strength = 1, e.control = "internal",
    e.rationale = "Zach Oshri matched every Canvas integration to its vendor's CSUBuy review status on October 16, 2026. That is 2026-27 work, and for 2025-26 it serves only as a record that 28 of 44 vendors never reached review. It records no plans.";

// 7.1-ins
MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-7.1-ins-csueb"})
SET e.strength = 3, e.control = "internal",
    e.rationale = "The policy makes faculty responsible for creating accessible materials and requires instructors to select third-party materials that are already accessible. Those two clauses cover both halves of the indicator. The memo records approval by CIC and FAC, and no record shows the President's approval.";

MATCH (i:InternalPolicy {unique_id: "a5926f875c6f4229ab704446b6bab7b0"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-7.1-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "The 2007-08 Senate policy requires all course materials to be accessible to the highest degree possible. The policy text on record does not name faculty as the responsible party, and its only online copy no longer exists. CIC 47 says it replaces CIC 8.";

// 7.11-ins
MATCH (i:Service {unique_id: "ed23b08291d54f53a8ff051e29803b70"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-7.11-ins-csueb"})
SET e.strength = 1, e.control = "external";

// 7.3-ins
MATCH (i:Guidance {unique_id: "4d43f6f74e0f4d29bd351db948a6d9fa"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-7.3-ins-csueb"})
SET e.strength = 1, e.control = "internal";

// 7.5-ins
MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-7.5-ins-csueb"})
SET e.strength = 2, e.control = "internal";

MATCH (i:Guidance {unique_id: "4d43f6f74e0f4d29bd351db948a6d9fa"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-7.5-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "The ATI pages list video and text tutorials for building accessible PDF, Word, PowerPoint, Excel and Outlook files, and they point faculty to the CSU accessible document course. The tutorials are third-party, so the pages direct faculty to resources rather than supplying the campus's own.";

// 8.1-ins
MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.1-ins-csueb"})
SET e.strength = 1, e.control = "internal";

// 8.11-ins
MATCH (i:Guidance {unique_id: "b94c1cd15fff4659a2ae6bbcecca54e5"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.11-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "Back to the Bay falls in the same week as New Faculty Orientation and runs accessibility sessions every August, but it is a separate event open to all faculty and staff, and faculty choose their sessions. It reaches new faculty without being the orientation itself.";

// 8.12-ins
MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.12-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "Online Campus publishes the faculty workshop calendar and the session archive from this page, and Faculty Development's Resources page sends faculty to the page. It is the standing route from faculty development into accessibility training, though it records no attendance.";

// 8.13-ins. Three links gain a control flag and keep their strength and rationale.
MATCH (i:Process {unique_id: "f3528420ca4e4fa58690aed414fc8607"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.13-ins-csueb"})
SET e.control = "internal";

MATCH (i:Process {unique_id: "9329b070-13bd-4f42-97cf-71f1ccc04b6a"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.13-ins-csueb"})
SET e.control = "internal";

MATCH (i:Process {unique_id: "7f88a439-2b4c-4fe2-8816-0ce896418a7d"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.13-ins-csueb"})
SET e.control = "internal";

MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.13-ins-csueb"})
SET e.strength = 2, e.control = "internal",
    e.rationale = "Online Campus publishes the WCAG requirement, the phased course readiness timeline and the AY 2025-26 course materials checklist that its academic technology services work to. It states the program in writing, but it is not itself a procedure.";

// 8.3-ins. ScreenSteps was rated 0, which contradicts a rationale that calls the guides
// the written form of the training.
MATCH (i:Guidance {unique_id: "5bdfb2fe90d0419cb1359ff2de48edae"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-csueb"})
SET e.strength = 2, e.control = "internal";

MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-csueb"})
SET e.strength = 2, e.control = "internal";

MATCH (i:Guidance {unique_id: "4d43f6f74e0f4d29bd351db948a6d9fa"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-csueb"})
SET e.strength = 1, e.control = "internal",
    e.rationale = "The ATI pages list third-party video and text tutorials for accessible PDF, Word, PowerPoint, Excel and Outlook files. They add a self-paced format, but the campus did not write the tutorials.";

// 9.2-ins
MATCH (i:Process {unique_id: "e8eb9491ce4c4221b55ccbfdf481ee42"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-9.2-ins-csueb"})
SET e.strength = 1, e.control = "external",
    e.rationale = "SFBRN staff run an annual review that checks each East Bay indicator's evidence before the report goes to the Chancellor's Office. That review approves report content, not the instructional materials plan, and no East Bay committee takes part. No East Bay instructional materials indicator had completed the review for 2025-26.";


// --- 7. Bar claims (satisfies) -------------------------------------------------------
// Full-replacement lists, as set_evidence_satisfies writes them. The WHERE guard writes
// only when every handle belongs to the indicator the entry tracks. Lists the reviews
// left unchanged get no statement, and a new link with an empty list needs none.

// 4.1-ins: the compliance page states the WCAG 2.1 AA expectation for course content
// (requirement 2). The link is new in section 5.
MATCH (i:Guidance {unique_id: "71f8b7e0653149e1b1ccc7d3411fc9c6"})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-4.1-ins-csueb"})-[:tracks]->(si)
WITH r, si, ["evidence:4.1-ins:established:2"] AS hs
WHERE all(h IN hs WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: h}) })
SET r.satisfies = hs;

// 5.11-ins: the captioning guidance sets requirements at creation and selection
// (requirement 1). The link is new in section 5.
MATCH (i:Guidance {unique_id: "f6df870190d64e2089f6c985c46f5d1d"})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-5.11-ins-csueb"})-[:tracks]->(si)
WITH r, si, ["evidence:5.11-ins:established:1"] AS hs
WHERE all(h IN hs WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: h}) })
SET r.satisfies = hs;

// 1.2-ins: the review states an empty list for Textbook Adoption Internal Tracking, which
// holds department contacts only and meets requirement 5 in part. The current value is
// unset, so the write records the review's decision without dropping a claim.
MATCH (i:Process {unique_id: "0a11fa46959a44429c32105d0fa3de7e"})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-1.2-ins-csueb"})-[:tracks]->(si)
WITH r, si, [] AS hs
WHERE all(h IN hs WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: h}) })
SET r.satisfies = hs;


// --- 8. Retired-flag hygiene ---------------------------------------------------------
// The app reads retired = null inconsistently, and these three items are live. The
// guard leaves any value someone has already set.
MATCH (i:Tracking {unique_id: "61a432eed0524761924555edcce79884"})
WHERE i.retired IS NULL
SET i.retired = false;

MATCH (i:Procedure {unique_id: "c665c9fb582b4cd0af1b8f753960a301"})
WHERE i.retired IS NULL
SET i.retired = false;

MATCH (i:InternalPolicy {unique_id: "a5926f875c6f4229ab704446b6bab7b0"})
WHERE i.retired IS NULL
SET i.retired = false;


// --- 9. Edge removal (FOR THE USER'S VETO) -------------------------------------------
// 24-25 CIC 47 governs textbook adoption and course materials and says nothing about
// professional development for employees with remediation duties. The 8.14 review rates
// the link 0, and the link's own rationale calls it peripheral. It is unrated today.
// Delete this statement to keep the link.
MATCH (i:InternalPolicy {unique_id: "410a57b968544b37a8c3ca2441f7925b"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.14-ins-csueb"})
DELETE e;
