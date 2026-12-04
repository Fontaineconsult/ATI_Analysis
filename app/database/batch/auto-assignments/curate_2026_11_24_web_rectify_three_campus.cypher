// =====================================================================================
// Web, 2025-2026, all three campuses: implementation rectify pass. 2026-11-24, Daniel Fontaine.
//
// Why: the three campuses' web statuses did not line up, several Established ratings rested on
// retired evidence (SF State Web Accessibility Process, SSU Site Improve Reports) or on
// Siteimprove, which Sonoma State replaced with Pope Tech, and 57 live evidence links carried
// no strength. The user asked for alignment across campuses and for grading toward the lower
// levels, because little web work was done this year.
//
// Recon: campus_bar_coverage (web) for each campus, yse_maturity_evidence on all 116 YSEs,
// corpus_source_text_status and implementations_for_campus per campus. 123 live documentation
// URLs behind web evidence were requested twice each: 106 returned 200 and 17 returned 403.
//   - The SSU 403s are Cloudflare blocking a script user agent. The pages return 200 to a
//     browser, so they are live and untouched.
//   - www.sfsu.edu/accessibility sits behind a Cloudflare challenge. The user reports the
//     statement now lives at /accessibility-statement-san-francisco-state-university: section 4.
//   - Box and SharePoint links redirect to sign-in. Private, not dead. Untouched.
//   - 13 legacy pages on access.sfsu.edu, marcomm.sfsu.edu, qaservices.sfsu.edu and
//     csyou.calstate.edu now return a blanket redirect to a department home page or a
//     "CSYou is now CSU Connect" notice. The content they held is gone: section 1.
//
// Sections
//   1. no_longer_exists on 13 dead pages. raw_text is kept as the record of what they said.
//   2. Strength, control and rationale on 68 evidence links (unrated links rated; a few rated
//      links come down). Previous values are in each statement's guard.
//   3. Status changes on 43 YSEs. Mirrors assign_status_to_yse in queries/evidence/update.py:
//      remove every status_is edge, connect the new StatusLevel. Approved by the user as part of
//      this pass; the skill does not move statuses on its own. Includes 8 raises the user kept
//      so the campuses line up (1.19 CSUEB, 5.5 SFSU, and 1.6, 1.9, 2.6, 3.5, 5.4 at SSU).
//   4. The SF State accessibility statement moved. Old Webpage flagged no_longer_exists, new
//      Webpage linked from Drupal Footer Accessibility Page. Its Source Text is written after
//      this file runs, through neo4j-cli with the text as a parameter, per /get-source-text.
//   5. Retire 7 implementations with no active documentation (user instruction). Retiring is
//      node-level, so their 2026-2027 links stop counting as well. Not retired, though they
//      carry no documentation: 8 TAAPs (their record is the TAAP, not a webpage), 3 Pope Tech
//      scan Trackings (their record is the Metrics), and Pre-Release Pope Tech Scan (created
//      today on the user's decision, from the 2026-11-24 meeting).
//
// Grading rule used for section 3
//   Not Started  no live evidence and no attested practice this year.
//   Initiated    an ad hoc or undocumented practice, or self-paced material with no delivery record.
//   Defined      a consistent practice with live documentation: a recurring workshop, a required
//                course, a published statement with a reporting route, a scan that runs on a cycle.
//   Established  none this year. No campus has the written assignment, budget and communicated
//                procedure the rubric asks for on any web indicator.
//
// Deliberately not done
//   - No retired implementation re-rated or unlinked; the registry already excludes them.
//   - No new evidence links. Peer search found no unwired live implementation that passes the
//     subject test; SFBRN Pope Tech Web Monitoring describes all three campuses but SSU and CSUEB
//     carry their own Pope Tech trackings.
//   - 2.6 CSUEB, 5.6 CSUEB and 5.5 SFSU stay above their peers: each has a documented recurring
//     or required practice the other campuses lack.
//   - 6.2, 6.3, 6.5, 6.7, 6.8, 1.12, 1.15, 5.14 and 7.6 statuses are unchanged.
// =====================================================================================

// ---------------------------------------------------------------- 1 dead pages
UNWIND [
  "ad1dff249c684980bc21135a8b95daa0",
  "ff6a2010bedf4c9db27376dddac43ae9",
  "c27a82a6016a4d808297c6cdef95ba85",
  "f80808ea-6a72-4cc1-8164-8dd0b2f6a2bd",
  "6542ab92bd9a43ebb04fda736703552b",
  "482e503716b741a9b95cd11ccb326f4a",
  "bdd4ec567ee44efa88b668bc7c263f16",
  "6c8b2c81f9f64a49a9b0a6d89f231371",
  "e9468638c4694df09d549a02c5613497",
  "be3b3db0b6b340adbbfd93b2a4ae44b9",
  "41ba8739061549ed81558221ea4d5005",
  "06a7963e1adc4a9bb3e63f1075cbbdd1",
  "e2e826a87d5741318593a603fb1462bd"
] AS uid
MATCH (w {unique_id: uid})
WHERE (w:Webpage OR w:Document) AND coalesce(w.no_longer_exists, false) = false
SET w.no_longer_exists = true;
// ---------------------------------------------------------------- 2 link ratings
UNWIND [
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-1.15-web-sfsu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-1.15-web-ssu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-1.6-web-ssu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-1.7-web-sfsu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-1.7-web-ssu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-1.9-web-sfsu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-1.9-web-ssu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-3.2-web-sfsu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-3.2-web-ssu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-5.4-web-ssu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-5.5-web-ssu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-5.6-web-ssu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-5.7-web-sfsu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-5.7-web-ssu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength None, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-1.6-web-sfsu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength 3, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-5.5-web-sfsu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength 3, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-5.4-web-sfsu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength 2, control None"},
  {i: "bb285cf1f5194447aae117bd4c9b8eca", y: "2025-2026-5.6-web-sfsu", s: 1, c: "external", r: "Pope Tech training videos for general users, provided by SFBRN. They show editors how to read scan results and do not set out a campus process for this indicator.", was: "strength 1, control None"},
  {i: "e23850a7cdf64997b74c9f033aa4db4d", y: "2025-2026-1.15-web-sfsu", s: 1, c: "internal", r: "Content standards for the old Drupal sites. The only documentation page now redirects to a department home page, so the standards cannot be shown to apply to the new site.", was: "strength None, control None"},
  {i: "e23850a7cdf64997b74c9f033aa4db4d", y: "2025-2026-1.9-web-sfsu", s: 1, c: "internal", r: "Content standards for the old Drupal sites. The only documentation page now redirects to a department home page, so the standards cannot be shown to apply to the new site.", was: "strength None, control None"},
  {i: "e23850a7cdf64997b74c9f033aa4db4d", y: "2025-2026-3.1-web-sfsu", s: 1, c: "internal", r: "Content standards for the old Drupal sites. The only documentation page now redirects to a department home page, so the standards cannot be shown to apply to the new site.", was: "strength None, control None"},
  {i: "e23850a7cdf64997b74c9f033aa4db4d", y: "2025-2026-6.2-web-sfsu", s: 1, c: "internal", r: "Content standards for the old Drupal sites. The only documentation page now redirects to a department home page, so the standards cannot be shown to apply to the new site.", was: "strength None, control None"},
  {i: "e23850a7cdf64997b74c9f033aa4db4d", y: "2025-2026-6.7-web-sfsu", s: 1, c: "internal", r: "Content standards for the old Drupal sites. The only documentation page now redirects to a department home page, so the standards cannot be shown to apply to the new site.", was: "strength None, control None"},
  {i: "e23850a7cdf64997b74c9f033aa4db4d", y: "2025-2026-6.8-web-sfsu", s: 1, c: "internal", r: "Content standards for the old Drupal sites. The only documentation page now redirects to a department home page, so the standards cannot be shown to apply to the new site.", was: "strength None, control None"},
  {i: "93bbbf1b-194b-4b63-bc5e-9f0529b83e1b", y: "2025-2026-1.9-web-sfsu", s: 1, c: "internal", r: "Public pages on the old DPRC site describing the web accessibility process. Both pages now redirect to the DPRC home page.", was: "strength None, control None"},
  {i: "93bbbf1b-194b-4b63-bc5e-9f0529b83e1b", y: "2025-2026-6.7-web-sfsu", s: 1, c: "internal", r: "Public pages on the old DPRC site describing the web accessibility process. Both pages now redirect to the DPRC home page.", was: "strength None, control None"},
  {i: "93bbbf1b-194b-4b63-bc5e-9f0529b83e1b", y: "2025-2026-6.8-web-sfsu", s: 1, c: "internal", r: "Public pages on the old DPRC site describing the web accessibility process. Both pages now redirect to the DPRC home page.", was: "strength None, control None"},
  {i: "8bf2c1bc-f4ca-485f-8caa-a5d3749f1627", y: "2025-2026-1.11-web-sfsu", s: 1, c: "internal", r: "Guidance on manual evaluations from the old DPRC site. Its evaluation summary template no longer resolves, and the Web Accessibility Coordinator position is unfilled.", was: "strength None, control None"},
  {i: "8bf2c1bc-f4ca-485f-8caa-a5d3749f1627", y: "2025-2026-1.12-web-sfsu", s: 1, c: "internal", r: "Guidance on manual evaluations from the old DPRC site. Its evaluation summary template no longer resolves, and the Web Accessibility Coordinator position is unfilled.", was: "strength None, control None"},
  {i: "8bf2c1bc-f4ca-485f-8caa-a5d3749f1627", y: "2025-2026-5.4-web-sfsu", s: 1, c: "internal", r: "Guidance on manual evaluations from the old DPRC site. It is not developer training, and its template no longer resolves.", was: "strength 2, control None"},
  {i: "0718e3b9533c4813af3f6e84ff614cec", y: "2025-2026-5.2-web-sfsu", s: 1, c: "internal", r: "Marketing and Communications content guidance that mentions accessibility. The web guidelines page now redirects to the department home page.", was: "strength None, control None"},
  {i: "0718e3b9533c4813af3f6e84ff614cec", y: "2025-2026-5.5-web-sfsu", s: 1, c: "internal", r: "Marketing and Communications content guidance that mentions accessibility. The web guidelines page now redirects to the department home page.", was: "strength None, control None"},
  {i: "0718e3b9533c4813af3f6e84ff614cec", y: "2025-2026-5.4-web-sfsu", s: 1, c: "internal", r: "Content guidance that mentions accessibility. It is not training for developers or designers.", was: "strength 2, control None"},
  {i: "14729111f7c94b12a25994bf4f1fd940", y: "2025-2026-5.13-web-sfsu", s: 1, c: "internal", r: "Guidance on accessible marketing materials. It is reference material, with no training process behind it.", was: "strength None, control None"},
  {i: "facf8507-369b-489d-b0ef-331c9d56bfe0", y: "2025-2026-3.1-web-sfsu", s: 1, c: "internal", r: "Guidance on monitoring tools with no documentation attached. It does not assign authority for updates and maintenance.", was: "strength None, control None"},
  {i: "7173e9db9e144380bca10acfc645ea9e", y: "2025-2026-6.7-web-sfsu", s: 1, c: "internal", r: "The accessibility statement linked from the site footer gives a contact route. It is not a process that tells web maintainers who to contact.", was: "strength None, control None"},
  {i: "7173e9db9e144380bca10acfc645ea9e", y: "2025-2026-1.19-web-sfsu", s: 2, c: "internal", r: "The site footer links SF State's accessibility statement and its feedback route. Whether every new site carries the statement after the November 2026 launch is unverified.", was: "strength 3, control internal"},
  {i: "4cf87109182242358b116283dd2fb1b7", y: "2025-2026-6.7-web-sfsu", s: 2, c: "external", r: "SFBRN ticket types route accessibility requests to the team that handles them. Maintainers have a place to ask, run by SFBRN.", was: "strength None, control None"},
  {i: "4cf87109182242358b116283dd2fb1b7", y: "2025-2026-6.8-web-sfsu", s: 2, c: "external", r: "SFBRN ticket types route accessibility requests to the team that handles them. Maintainers have a place to ask, run by SFBRN.", was: "strength None, control None"},
  {i: "377dacb9fef54ee79f4d3f23892705c1", y: "2025-2026-1.14-web-sfsu", s: 1, c: "external", r: "SFBRN runs the scans and gives content owners view-only accounts. No step sends results to content owners; they must look for them.", was: "strength None, control internal"},
  {i: "b84b0f46b2f64332b67abd5014efe725", y: "2025-2026-1.15-web-csueb", s: 1, c: "internal", r: "CSU East Bay's published web accessibility guidance. It is reference material for editors and developers, not a process that makes them familiar with evaluation or coding requirements.", was: "strength None, control None"},
  {i: "b84b0f46b2f64332b67abd5014efe725", y: "2025-2026-1.9-web-csueb", s: 1, c: "internal", r: "CSU East Bay's published web accessibility guidance. It is reference material for editors and developers, not a process that makes them familiar with evaluation or coding requirements.", was: "strength None, control None"},
  {i: "b84b0f46b2f64332b67abd5014efe725", y: "2025-2026-2.2-web-csueb", s: 1, c: "internal", r: "CSU East Bay's published web accessibility guidance. It is reference material for editors and developers, not a process that makes them familiar with evaluation or coding requirements.", was: "strength None, control None"},
  {i: "77c3cc2b8b414006ab988243af0719cc", y: "2025-2026-1.15-web-csueb", s: 1, c: "internal", r: "An overview of the ATI. It does not describe the evaluation process for digital content.", was: "strength None, control None"},
  {i: "71f8b7e0653149e1b1ccc7d3411fc9c6", y: "2025-2026-2.5-web-csueb", s: 1, c: "internal", r: "A teaching and learning accessibility page. It addresses this indicator only in passing.", was: "strength None, control None"},
  {i: "71f8b7e0653149e1b1ccc7d3411fc9c6", y: "2025-2026-5.4-web-csueb", s: 1, c: "internal", r: "A teaching and learning accessibility page. It addresses this indicator only in passing.", was: "strength None, control None"},
  {i: "71f8b7e0653149e1b1ccc7d3411fc9c6", y: "2025-2026-5.5-web-csueb", s: 1, c: "internal", r: "A teaching and learning accessibility page. It addresses this indicator only in passing.", was: "strength None, control None"},
  {i: "71f8b7e0653149e1b1ccc7d3411fc9c6", y: "2025-2026-5.6-web-csueb", s: 2, c: "internal", r: "The page lists the Online Campus document accessibility workshops offered each term.", was: "strength None, control None"},
  {i: "71f8b7e0653149e1b1ccc7d3411fc9c6", y: "2025-2026-6.8-web-csueb", s: 2, c: "internal", r: "The page names who to contact for help with digital content accessibility.", was: "strength 3, control None"},
  {i: "410a57b968544b37a8c3ca2441f7925b", y: "2025-2026-6.2-web-csueb", s: 1, c: "internal", r: "An instructional materials policy. It is not a campus communication about web accessibility, and its approval by the President is unconfirmed.", was: "strength None, control None"},
  {i: "f6df870190d64e2089f6c985c46f5d1d", y: "2025-2026-1.12-web-csueb", s: 1, c: "internal", r: "Captioning guidance and priorities. It does not set out manual evaluation of multimedia.", was: "strength None, control None"},
  {i: "f6df870190d64e2089f6c985c46f5d1d", y: "2025-2026-2.6-web-csueb", s: 2, c: "internal", r: "The guidance sets captioning priorities for video and audio before publication.", was: "strength None, control None"},
  {i: "5bdfb2fe90d0419cb1359ff2de48edae", y: "2025-2026-5.7-web-csueb", s: 1, c: "internal", r: "Self-paced faculty guides that cover Panopto and Verbit captioning. They record no training delivered to video publishers.", was: "strength None, control None"},
  {i: "586a759b47fc4e44895178a78d3af332", y: "2025-2026-6.4-web-sfsu", s: 1, c: "internal", r: "New employee orientation material. Web accessibility content in it is not shown.", was: "strength None, control None"},
  {i: "524d5b0402e1472382b61517574e1c50", y: "2025-2026-6.3-web-sfsu", s: 1, c: "internal", r: "CEETL's new faculty orientation. No one owns web accessibility content in it, per the open Recommendation.", was: "strength None, control internal"},
  {i: "e8eb9491ce4c4221b55ccbfdf481ee42", y: "2025-2026-7.5-web-sfsu", s: 1, c: "internal", r: "The review system in the ATI knowledge graph. It is not a Steering Committee or subcommittee process for the Web Accessibility Plan.", was: "strength None, control None"},
  {i: "e8eb9491ce4c4221b55ccbfdf481ee42", y: "2025-2026-7.6-web-sfsu", s: 1, c: "internal", r: "The review system in the ATI knowledge graph. It is not a Steering Committee or subcommittee process for the Web Accessibility Plan.", was: "strength None, control None"},
  {i: "50e075e9146a47c7b75f9bec239e34ea", y: "2025-2026-7.5-web-ssu", s: 1, c: "internal", r: "An overview of the SSU ATI committee. It does not describe the committee reviewing the Web Accessibility Plan.", was: "strength None, control None"},
  {i: "920ca455e3f3432990c5709e2c4638ce", y: "2025-2026-1.12-web-ssu", s: 1, c: "internal", r: "Captioning guidelines. They do not set out manual evaluation of multimedia.", was: "strength None, control None"},
  {i: "920ca455e3f3432990c5709e2c4638ce", y: "2025-2026-2.6-web-ssu", s: 2, c: "internal", r: "Captioning guidelines that apply to video and audio before publication.", was: "strength None, control None"},
  {i: "df55ea6aeaac4ea794a14650f4ae969b", y: "2025-2026-6.7-web-ssu", s: 2, c: "internal", r: "Sonoma State's accessibility pages and FAQ tell maintainers where to get help.", was: "strength None, control None"},
  {i: "99060a9a0f7547079cd213438db6e012", y: "2025-2026-5.5-web-ssu", s: 1, c: "internal", r: "Training for Siteimprove, which Sonoma State replaced with Pope Tech in 2025-2026.", was: "strength None, control None"},
  {i: "b62018e284ce4a648b22440461f0ad43", y: "2025-2026-2.5-web-ssu", s: 1, c: "internal", r: "A division of work built on Siteimprove, which Sonoma State replaced with Pope Tech in 2025-2026. No documentation is attached.", was: "strength None, control None"},
  {i: "b62018e284ce4a648b22440461f0ad43", y: "2025-2026-3.6-web-ssu", s: 1, c: "internal", r: "A division of work built on Siteimprove, which Sonoma State replaced with Pope Tech in 2025-2026. No documentation is attached.", was: "strength None, control None"},
  {i: "b62018e284ce4a648b22440461f0ad43", y: "2025-2026-5.6-web-ssu", s: 1, c: "internal", r: "A division of work built on Siteimprove, which Sonoma State replaced with Pope Tech in 2025-2026. No documentation is attached.", was: "strength None, control None"},
  {i: "5b11486ae84d44dc9dfb6d351cbd0458", y: "2025-2026-1.6-web-sfsu", s: 1, c: "internal", r: "A manual evaluation procedure with no documentation attached. The Web Accessibility Coordinator who ran it has left, and the position is unfilled.", was: "strength 3, control None"},
  {i: "56c7610ae5c14becb4bcac7969ea1f3d", y: "2025-2026-1.4-web-csueb", s: 2, c: "internal", r: "Pope Tech scans CSU East Bay's public websites on a recurring cycle. No written schedule or contact procedure is on file, as at the other two campuses.", was: "strength 3, control None"},
  {i: "62818e2d4cf24a719a5ecf3f0b9a33e4", y: "2025-2026-5.5-web-sfsu", s: 2, c: "internal", r: "The required editor training covers accessibility in Drupal. Whether the requirement holds on the new site for migrated editors is an open Query, and the brand guidelines page now redirects.", was: "strength 3, control internal"}
] AS row
MATCH (i {unique_id: row.i})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: row.y})
SET e.strength = row.s, e.control = row.c, e.rationale = row.r;
// ---------------------------------------------------------------- 3 status changes
UNWIND [
  {y: "2025-2026-1.1-web-sfsu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-1.1-web-ssu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-1.2-web-sfsu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-1.4-web-sfsu", from: "Established", to: "Defined"},
  {y: "2025-2026-1.4-web-ssu", from: "Established", to: "Defined"},
  {y: "2025-2026-1.4-web-csueb", from: "Established", to: "Defined"},
  {y: "2025-2026-1.6-web-ssu", from: "Not Started", to: "Initiated"},
  {y: "2025-2026-1.7-web-ssu", from: "Established", to: "Initiated"},
  {y: "2025-2026-1.9-web-ssu", from: "Not Started", to: "Initiated"},
  {y: "2025-2026-1.11-web-ssu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-1.14-web-sfsu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-1.14-web-csueb", from: "Defined", to: "Initiated"},
  {y: "2025-2026-1.19-web-sfsu", from: "Established", to: "Defined"},
  {y: "2025-2026-1.19-web-csueb", from: "Initiated", to: "Defined"},
  {y: "2025-2026-2.1-web-ssu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-2.2-web-ssu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-2.5-web-sfsu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-2.6-web-ssu", from: "Not Started", to: "Initiated"},
  {y: "2025-2026-2.9-web-sfsu", from: "Established", to: "Initiated"},
  {y: "2025-2026-2.9-web-ssu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-3.1-web-ssu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-3.2-web-ssu", from: "Established", to: "Initiated"},
  {y: "2025-2026-3.5-web-ssu", from: "Not Started", to: "Initiated"},
  {y: "2025-2026-3.6-web-sfsu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-3.9-web-sfsu", from: "Established", to: "Not Started"},
  {y: "2025-2026-3.10-web-sfsu", from: "Established", to: "Not Started"},
  {y: "2025-2026-5.1-web-ssu", from: "Established", to: "Initiated"},
  {y: "2025-2026-5.2-web-sfsu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-5.4-web-sfsu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-5.4-web-ssu", from: "Not Started", to: "Initiated"},
  {y: "2025-2026-5.4-web-csueb", from: "Defined", to: "Initiated"},
  {y: "2025-2026-5.5-web-sfsu", from: "Initiated", to: "Defined"},
  {y: "2025-2026-5.5-web-ssu", from: "Established", to: "Initiated"},
  {y: "2025-2026-5.5-web-csueb", from: "Defined", to: "Initiated"},
  {y: "2025-2026-5.6-web-sfsu", from: "Established", to: "Initiated"},
  {y: "2025-2026-5.7-web-csueb", from: "Defined", to: "Initiated"},
  {y: "2025-2026-5.12-web-sfsu", from: "Defined", to: "Not Started"},
  {y: "2025-2026-5.13-web-sfsu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-6.1-web-sfsu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-6.4-web-sfsu", from: "Defined", to: "Initiated"},
  {y: "2025-2026-7.1-web-sfsu", from: "Established", to: "Not Started"},
  {y: "2025-2026-7.2-web-sfsu", from: "Established", to: "Not Started"},
  {y: "2025-2026-7.5-web-sfsu", from: "Established", to: "Initiated"}
] AS r
MATCH (y:YearSuccessEvidence {year_identifier: r.y})-[old:status_is]->(cur:StatusLevel {status_level: r.from})
MATCH (new:StatusLevel {status_level: r.to})
DELETE old
MERGE (y)-[:status_is]->(new);
// ---------------------------------------------------------------- 4 SF State accessibility statement moved
MATCH (old:Webpage {unique_id: "5265025bd6eb46c8910f8d91b383c8c3"})
WHERE coalesce(old.no_longer_exists, false) = false
SET old.no_longer_exists = true;
MATCH (i:Guidance {unique_id: "7173e9db9e144380bca10acfc645ea9e"})
MERGE (w:Webpage {url: "https://www.sfsu.edu/accessibility-statement-san-francisco-state-university"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""), w.name = "Accessibility Statement (sfsu.edu, 2026)",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false
MERGE (i)-[d:is_documented_by]->(w)
ON CREATE SET d.added_date = date("2026-11-24"), d.modified_date = date("2026-11-24"),
              d.included_in_years = ["2025-2026", "2026-2027"], d.excluded_from_years = [];
// ---------------------------------------------------------------- 5 retire implementations with no active documentation
UNWIND [
  {i: "e23850a7cdf64997b74c9f033aa4db4d", n: "Retired in the 2026-11-24 web rectify pass. Its only documentation page, on qaservices.sfsu.edu, redirects to a department home page."},
  {i: "facf8507-369b-489d-b0ef-331c9d56bfe0", n: "Retired in the 2026-11-24 web rectify pass. No documentation is attached."},
  {i: "5b11486ae84d44dc9dfb6d351cbd0458", n: "Retired in the 2026-11-24 web rectify pass. No documentation is attached, and the Web Accessibility Coordinator who ran the procedure has left."},
  {i: "8bf2c1bc-f4ca-485f-8caa-a5d3749f1627", n: "Retired in the 2026-11-24 web rectify pass. Its evaluation summary template on access.sfsu.edu no longer resolves."},
  {i: "93bbbf1b-194b-4b63-bc5e-9f0529b83e1b", n: "Retired in the 2026-11-24 web rectify pass. Both of its pages on access.sfsu.edu now redirect to the DPRC home page."},
  {i: "b62018e284ce4a648b22440461f0ad43", n: "Retired in the 2026-11-24 web rectify pass. No documentation is attached, and the procedure divides Siteimprove work. Sonoma State replaced Siteimprove with Pope Tech in 2025-2026."},
  {i: "99060a9a0f7547079cd213438db6e012", n: "Retired in the 2026-11-24 web rectify pass. The training covers Siteimprove, which Sonoma State replaced with Pope Tech in 2025-2026."}
] AS row
MATCH (i {unique_id: row.i})
WHERE coalesce(i.retired, false) = false
SET i.retired = true, i.retired_date = date("2026-11-24"), i.retired_note = row.n;
