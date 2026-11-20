# ACR analysis: ALEKS Student Module Platform February 2024

The rubric rates this ACR E1-, below face value, because of a report defect. The analyst confirms each call below before the rating goes into the review.

The extraction cannot settle one check, which the analyst decides.

- Does not cover every interface or platform being bought. The interfaces being bought were not given. The report covers ALEKS Student Module Platform (web), Student Registration Workflow, Student Account Home, Placement Assessment, Assignments, Gradebook, Sign up and Login and Logout Screens.

## Expectations

What a complete ACR on the VPAT template holds. A blocking expectation holds the rating; the others are findings for the analyst.

- **Met, blocks. The extraction holds a WCAG Level A and AA conformance table.** The extraction holds 50 WCAG Level A and AA rows.
- **Met, blocks. Every required criterion in the document's text is in the extraction.** Every required criterion the document's text names is in the extraction.
- **Met, blocks. Every extraction call finished and every row was labelled.** All 3 calls finished.
- **Met, blocks. Every WCAG Level A and AA row carries a rating the rubric can read.** Every WCAG Level A and AA row is rated in a template term; 35 rows rate several parts, and the worst part stands.
- **Met. The report names the WCAG version it was evaluated against.** The report names WCAG 2.1.
- **Met. The report is on a recognised VPAT edition.** The report is on the WCAG edition.
- **Met. The report rates every Level A and AA criterion of the WCAG version it names.** The report rates all 50 Level A and AA criteria of WCAG 2.1.
- **Met. A report that names Section 508 rates every provision of Chapters 3, 5 and 6.** The report does not name Section 508.
- **Met. Every row is a WCAG criterion or a Section 508 provision.** Every row is a known WCAG criterion or Section 508 provision.
- **Met. No criterion is rated twice with different ratings.** No criterion carries two different ratings.
- **Met. Every rating is one of the template's five terms.** Every rating is one of the five template terms.
- **Met. The conformance tables carry remarks.** 35 of 35 rated rows carry a remark.
- **Met. The document has a text layer to check the extraction against.** 14 of 14 pages carry text.

## Report checks

### Document checks

- **Passes. Reports WCAG 2.0 only (508 edition) for a web or mobile product.** The report covers WCAG 2.0 and WCAG 2.1.
- **Passes. No month and year, no product version, or a different version.** The report is dated 2024-03 for version February 2024.
- **Fails. Older than 24 months or the last major release.** The evaluation is 31 months old, past the limit of 24.
- **Passes. No evaluation methods named.** The report describes its evaluation methods.
  > Evaluation Methods Used: WCAG 2.1 Level AA (page 3)
- **Passes. Tested on one browser and one screen reader only.** The report names JAWS 2019, JAWS 2020, Color Contrast Analyzer and ARC Toolkit and Firefox 110 and Firefox 86 (64 bit).
- **Passes. "Not Evaluated" outside the AAA table, or "Not Applicable" without a reason.** Every Level A and AA row carries a rating, and every Not Applicable row gives a reason.
- **Analyst decides. Does not cover every interface or platform being bought.** The interfaces being bought were not given. The report covers ALEKS Student Module Platform (web), Student Registration Workflow, Student Account Home, Placement Assessment, Assignments, Gradebook, Sign up and Login and Logout Screens.
- **Fails. Scope carve-outs in the notes that exclude part of the product.** The notes exclude part of the product in 3 places.
  > There is a separate VPAT document for eBook content audit. (page 1)
  > Components excluded from this assessment are course product content, Quick Tables, the ALEKS platform instructor experience, Calendar, Message Center, instructor added resources, Terms of Use, and Privacy. (page 14)
  > The results reflect the platform when the student level accessibility setting is enabled (page 14)

### Remarks checks

- **Passes. "Partially Supports" or "Does Not Support" without remarks.** Every admission has a remark.
- **Fails. "Supports" on complex criteria without remarks that show the work.** 5 Supports rows on complex criteria give no example or method.
  > • All non-text content that is presented to the user has a text alternative that serves the equivalent purpose. (page 5) [1.1.1]
  > • Color alone should not be used to convey the information. (page 6) [1.4.1]
  > • All functionality is operable through keyboard interactions without requiring specific timings of keystrokes. (page 6) [2.1.1]
  > • Headings are defined on most of the tested pages to help users bypass repetitive buttons and access the main content. (page 6) [2.4.1]
  > • Logical movement through the focusable components using only the keyboard, in an order that follows a meaningful sequence. (page 6) [2.4.3]
- **Fails. A remark describes a failure under a "Supports" rating.** 5 remarks describe a result its rating does not match.
  > Content, structure, and relationships are defined as follows: • Headings are defined on all pages. • User interface component labels are associated with the fields they are labeling. • Headings are encoded with HTML heading tags. • Table markup is used for marking up data tables, including row and column headers and table captions/summaries where appropriate. • Data tables specify SUMMARY or CAPTION. Note: For Student Registration Workflow, the screen reader is reading the radio button "No, I have never used ALEKS before" options twice. This is the JAWS version behavior. (page 5) [1.3.1]
  > • Headings are defined on most of the tested pages to help users bypass repetitive buttons and access the main content. (page 6) [2.4.1]
  > • Labels or instructions are provided when content requires user input with few exceptions. • Most input elements are labeled with plain text labels or aria-labels. (page 7) [3.3.2]
  > • Elements in HTML content have complete start and end tags and are properly nested. However, in some exceptions page element Id is missing or is not unique. (page 7) [4.1.1]
  > • Visible Focus indicator is displayed in most of the interactive elements (page 9) [2.4.7]
- **Fails. Remarks hedge with "some", "most" or "generally".** 5 remarks hedge with some, most, generally or similar.
  > • Headings are defined on most of the tested pages to help users bypass repetitive buttons and access the main content. (page 6) [2.4.1]
  > • Labels or instructions are provided when content requires user input with few exceptions. • Most input elements are labeled with plain text labels or aria-labels. (page 7) [3.3.2]
  > • Elements in HTML content have complete start and end tags and are properly nested. However, in some exceptions page element Id is missing or is not unique. (page 7) [4.1.1]
  > Most of the UI elements in the Platform are coded in a way that has Name and Role values provided. Below are the exceptions: • The screen reader does not notify about the selected state of the buttons and dynamic changes on the page (page 8) [4.1.2]
  > • Visible Focus indicator is displayed in most of the interactive elements (page 9) [2.4.7]

## Qualifications

- **Age: out.** Evaluated 2024-03. 31 months old on 2026-10.
- **Author: lowered.** The report names no author.
  > Prepared by: Magic Software Inc. One Penn Plaza, 240 W 34th St 36th Floor, New York, NY 10119 (page 1)
- **Remarks: lowered.** 1 of 2 admissions is blank, restated, generic, hedged or repeated, and 5 Supports rows on complex criteria show no work.

## Leads

The report admits 2 failures. Each becomes a finding once the analyst places it on an essential function and rates its severity. The rating in the report does not set severity.

- **4.1.2 Name, Role, Value, Partially Supports.** Names "buttons" and "dynamic page changes". Affects users who are blind.
  > Most of the UI elements in the Platform are coded in a way that has Name and Role values provided. Below are the exceptions: • The screen reader does not notify about the selected state of the buttons and dynamic changes on the page (page 8)
- **1.4.10 Reflow, Partially Supports.** Names "all webpages except student registration flow and student account home". Affects users with low vision.
  > • Content can be presented without loss of information or functionality, and without requiring scrolling in two dimensions for: Vertical scrolling content at a width equivalent to 320 CSS pixels; Horizontal scrolling content at a height equivalent to 256 CSS pixels. For all the webpages (except the pages under student registration flow and student account home) the horizontal scroll bar appears for scrolling the page in the left and right direction. Page content is not reflowing when the page width is set to 320 CSS px. (page 9)

## SFBRN process flags

The SFBRN VPAT Review Process raises these. The matrix has no check for them, so they do not move the rating.

- The report uses VPAT 2.4. The SFBRN process rejects templates older than VPAT 2.5.
- The report uses conformance terms outside the template's five: "Web: Partially Supports" and "Web: Supports".
- The report rates 15 Level A and AA criteria Not Applicable. Check each against features the product has.

## What the extraction could not read

- Product version is given only as 'February 2024' in the name field; no version number is printed.
- Template is stated as VPAT Version 2.4 (WCAG Edition).
- No evaluator is named; 'Prepared by' names Magic Software Inc., but the report does not call it an outside evaluator, so relationship is unknown. Contact email is at mheducation.com and the disclaimer is from McGraw Hill.
- No separate evaluation date is given.
- Two scope lists with different browser versions (Firefox 110 on page 1 for the Student Registration Workflow; Firefox 86 on page 2 for the product); both recorded.
- Tools named (Color Contrast Analyzer, ARC Toolkit) are testing tools, not assistive technologies, but are listed since the report names them with the screen readers.
- Row 1.4.10 (id 38) and Table 2 rows beyond what was sent, plus AAA rows, were not provided or were handled by rule; first pass notes say 1.4.10 begins on page 9.
- Page 10 note says only WCAG 2.1 AA was audited, so AAA is not reported.
- Rating text 'Web: Supports' is printed with a 'Web:' prefix.
- Disclaimer on page 14 excludes instructor experience, Calendar, Message Center and course content, and disclaims interoperability with third-party LMSs.
- Row ids 1-3, 8, 11-14, 20-21, 23, 31-33, 48 and others were not sent and are not labelled.
- Two-pass extraction: claude-haiku-5-5 transcribed 78 rows; claude-sonnet-5-5 labelled 35; 43 Not Applicable, Not Evaluated or Level AAA rows were labelled by rule; 0 rows whose rating cell points to another section or marks a heading were left out; 0 EN 301 549 rows were left out, since the review does not use that standard.

## Rules applied

- Complex criteria for the bare-Supports check: 1.1.1, 1.2.2, 1.3.1, 1.4.1, 2.1.1, 2.2.2, 2.4.1, 2.4.3, 4.1.2.
- A remark repeated on 3 or more rated rows counts as repeated. Not Applicable and Level AAA rows do not count.
- A Supports remark on a complex criterion shows the work when it names where it was checked or the method. A blank, restated or generic remark does not.
- Remarks rate raised when every admission reads like a bug report, lowered when any admission is blank, restated, generic, hedged or repeated, and named otherwise.
- These rules are proposals for the pilot to calibrate. Matrix version 3, run on 2026-10, extraction by undefined.
