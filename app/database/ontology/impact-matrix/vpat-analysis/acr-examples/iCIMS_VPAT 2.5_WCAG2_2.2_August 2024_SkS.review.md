# ACR analysis: SkillSurvey Pre-Hire (Reference & Source) – Candidate and Reference workflows; SkillSurvey Post-Hire – Employee and Supervisor workflows

The rubric rates this ACR E1-, below face value, because of a report defect. The analyst confirms each call below before the rating goes into the review.

The extraction cannot settle one check, which the analyst decides.

- Does not cover every interface or platform being bought. The interfaces being bought were not given. The report covers SkillSurvey Pre-Hire (Reference & Source) – Candidate and Reference workflows, SkillSurvey Post-Hire – Employee and Supervisor workflows, 20 test units (pages) listed in the Scope of Evaluation table, Skillsurvey Header, Skillsurvey Footer, Skillsurvey Breadcrumb, Skillsurvey Language Selector, Skillsurvey Candidate Sidenavbar, Skillsurvey Candidate Header and Skillsurvey Candidate Footer.

## Expectations

What a complete ACR on the VPAT template holds. A blocking expectation holds the rating; the others are findings for the analyst.

- **Met, blocks. The extraction holds a WCAG Level A and AA conformance table.** The extraction holds 56 WCAG Level A and AA rows.
- **Met, blocks. Every required criterion in the document's text is in the extraction.** Every required criterion the document's text names is in the extraction.
- **Met, blocks. Every extraction call finished and every row was labelled.** All 3 calls finished.
- **Met, blocks. Every WCAG Level A and AA row carries a rating the rubric can read.** Every WCAG Level A and AA row is rated in a template term.
- **Met. The report names the WCAG version it was evaluated against.** The report names WCAG 2.2.
- **Met. The report is on a recognised VPAT edition.** The report is on the WCAG edition.
- **Met. The report rates every Level A and AA criterion of the WCAG version it names.** The report rates all 55 Level A and AA criteria of WCAG 2.2.
- **Met. A report that names Section 508 rates every provision of Chapters 3, 5 and 6.** The report does not name Section 508.
- **Met. Every row is a WCAG criterion or a Section 508 provision.** Every row is a known WCAG criterion or Section 508 provision.
- **Met. No criterion is rated twice with different ratings.** No criterion carries two different ratings.
- **Met. Every rating is one of the template's five terms.** Every rating is one of the five template terms.
- **Met. The conformance tables carry remarks.** 50 of 50 rated rows carry a remark.
- **Met. The document has a text layer to check the extraction against.** 13 of 13 pages carry text.

## Report checks

### Document checks

- **Passes. Reports WCAG 2.0 only (508 edition) for a web or mobile product.** The report covers WCAG 2.0, WCAG 2.1 and WCAG 2.2.
- **Fails. No month and year, no product version, or a different version.** The report names no product version.
- **Fails. Older than 24 months or the last major release.** The evaluation is 34 months old, past the limit of 24.
- **Passes. No evaluation methods named.** The report describes its evaluation methods.
  > A combination of automated and manual testing techniques was employed for the accessibility assessment. Manual assessment was performed using Chrome v.126.0 on Windows 11 and included exclusive use of the keyboard. Automated tools used included axe Auditor and the axe DevTools browser extension. Assistive technologies employed included NVDA v. 2024.1 (page 2)
- **Fails. Tested on one browser and one screen reader only.** The report names one assistive technology (NVDA v. 2024.1) and one browser (Chrome v.126.0).
- **Passes. "Not Evaluated" outside the AAA table, or "Not Applicable" without a reason.** Every Level A and AA row carries a rating, and every Not Applicable row gives a reason.
- **Analyst decides. Does not cover every interface or platform being bought.** The interfaces being bought were not given. The report covers SkillSurvey Pre-Hire (Reference & Source) – Candidate and Reference workflows, SkillSurvey Post-Hire – Employee and Supervisor workflows, 20 test units (pages) listed in the Scope of Evaluation table, Skillsurvey Header, Skillsurvey Footer, Skillsurvey Breadcrumb, Skillsurvey Language Selector, Skillsurvey Candidate Sidenavbar, Skillsurvey Candidate Header and Skillsurvey Candidate Footer.
- **Passes. Scope carve-outs in the notes that exclude part of the product.** The notes exclude no part of the product.

### Remarks checks

- **Passes. "Partially Supports" or "Does Not Support" without remarks.** Every admission has a remark.
- **Fails. "Supports" on complex criteria without remarks that show the work.** 7 Supports rows on complex criteria give no example or method.
  > Non-text content has text alternatives or a text alternate that serves an equivalent purpose. (page 6) [1.1.1]
  > Color is not used as the only method to convey information, indicate an action, prompt a response, or distinguish visual elements. (page 6) [1.4.1]
  > Functionality is available using only the keyboard (unless that functionality cannot be accomplished in any known way using a keyboard), If shortcut keys and accesskeys are present, they do not conflict with existing browser and screen reader shortcuts, and functionality based on custom gestures is available when a screen reader is turned on. (page 7) [2.1.1]
  > Moving, blinking, scrolling, or auto-updating information can be paused, stopped, hidden, or otherwise controlled by the user. (page 7) [2.2.2]
  > A method is provided to skip navigation and other page elements that are repeated across web pages. (page 7) [2.4.1]
  (2 more in the review record)
- **Passes. A remark describes a failure under a "Supports" rating.** No remark contradicts its rating.
- **Fails. Remarks hedge with "some", "most" or "generally".** 4 remarks hedge with some, most, generally or similar.
  > Most information, structure, and relationships conveyed through presentation can be programmatically determined or are available in text. The following exception exist: • A block of text is marked up as a heading but is not a heading, so the structure of the content is misrepresented to assistive technologies and people who are blind and/or use a screen reader. This occurs on the following page: Reference - Source Thank You and Opt-In Page. (page 6) [1.3.1]
  > For most form controls/input fields requiring user input, labels, instructions, and/or error messages are provided to identify the controls/input fields in the form so that users know what input data is expected. The following exception exist: • The label of an element is not persistent (always visible on the page), so the element's purpose may be difficult to discover. This occurs on the following page: Reference - Source Thank You and Opt-In Page. • The label for a form field is missing, so the field's purpose is not clear. This occurs on the following page(s): Candidate - Add Reference; Skillsurvey Language Selector. (page 9) [3.3.2]
  > The purpose of most input fields that collect an individual's personal data are programmatically defined based on the WCAG list of Input Purposes for User Interface Components. The following exception exist: • The programmatic purpose provided for an input element (like a text input field) is not accurate, so information automatically suggested by the browser or assistive technology to fill in the input will be incorrect. This occurs on the following page: Candidate - Verify My Information; Reference - Create Profile Page. (page 10) [1.3.5]
  > In most cases when additional content is triggered by pointer hover or keyboard focus, that additional content can be dismissed and hovered over, and the content persists until the user dismisses it. The following exception exist: • Content that appears on mouse hover or keyboard focus (such as tooltips, drop-down menus, or popups) is not dismissible, so it obscures all or part of the original content on the page. This occurs on the following page: Candidate Feedback Report. (page 11) [1.4.13]

## Qualifications

- **Age: out.** Evaluated 2023-12. 34 months old on 2026-10.
- **Author: raised.** A named outside firm wrote it: Deque Systems Inc..
  > This report was created by Deque Systems Inc. following the completion of an accessibility evaluation conducted from December 2023 to July 2024, including the validation of issues. (page 2)
- **Remarks: lowered.** 4 of 4 admissions are blank, restated, generic, hedged or repeated, and 7 Supports rows on complex criteria show no work.

## Leads

The report admits 4 failures. Each becomes a finding once the analyst places it on an essential function and rates its severity. The rating in the report does not set severity.

- **1.3.1 Info and Relationships, Partially Supports.** Names "Reference - Source Thank You and Opt-In Page". Affects users who are blind.
  > Most information, structure, and relationships conveyed through presentation can be programmatically determined or are available in text. The following exception exist: • A block of text is marked up as a heading but is not a heading, so the structure of the content is misrepresented to assistive technologies and people who are blind and/or use a screen reader. This occurs on the following page: Reference - Source Thank You and Opt-In Page. (page 6)
- **3.3.2 Labels or Instructions, Partially Supports.** Names "Reference - Source Thank You and Opt-In Page", "Candidate - Add Reference" and "Skillsurvey Language Selector". Affects users who are blind and with language, cognitive or learning disabilities.
  > For most form controls/input fields requiring user input, labels, instructions, and/or error messages are provided to identify the controls/input fields in the form so that users know what input data is expected. The following exception exist: • The label of an element is not persistent (always visible on the page), so the element's purpose may be difficult to discover. This occurs on the following page: Reference - Source Thank You and Opt-In Page. • The label for a form field is missing, so the field's purpose is not clear. This occurs on the following page(s): Candidate - Add Reference; Skillsurvey Language Selector. (page 9)
- **1.3.5 Identify Input Purpose, Partially Supports.** Names "Candidate - Verify My Information" and "Reference - Create Profile Page". Affects users with limited use of their hands and with language, cognitive or learning disabilities.
  > The purpose of most input fields that collect an individual's personal data are programmatically defined based on the WCAG list of Input Purposes for User Interface Components. The following exception exist: • The programmatic purpose provided for an input element (like a text input field) is not accurate, so information automatically suggested by the browser or assistive technology to fill in the input will be incorrect. This occurs on the following page: Candidate - Verify My Information; Reference - Create Profile Page. (page 10)
- **1.4.13 Content on Hover or Focus, Partially Supports.** Names "Candidate Feedback Report". Affects users with low vision.
  > In most cases when additional content is triggered by pointer hover or keyboard focus, that additional content can be dismissed and hovered over, and the content persists until the user dismisses it. The following exception exist: • Content that appears on mouse hover or keyboard focus (such as tooltips, drop-down menus, or popups) is not dismissible, so it obscures all or part of the original content on the page. This occurs on the following page: Candidate Feedback Report. (page 11)

## What the extraction could not read

- No product version is stated; only product names and workflows are given.
- Report date is August 7, 2024; evaluation ran December 2023 to July 2024, so evaluation_date records the start month (2023-12).
- Methods section names Chrome v.126.0 on Windows 11, keyboard-only use, NVDA v. 2024.1; the NVDA sentence may be cut off after 'NVDA v. 2024.1' (other assistive technologies may follow). No other screen reader is named.
- Table 1 continues on page 9; the first-pass note says rows from 3.3.1 onward are outside the transcription, yet rows 3.3.1 onward appear in the row list, so the transcription is inconsistent. Row ids 1-3, 14, 32, 33 are not sent (rated by rule, Not Applicable/Not Evaluated, or AAA).
- Table 1 Notes line was blank and not transcribed; page 5-6 and 9-12 contents (conformance terms, table headings) not transcribed.
- Remarks for 1.3.1 (id 4), 3.3.2 (id 28), 1.3.5 (id 35) and 1.4.13 (id 42) contain bullet lists flattened into one line; 'The following exception exist' is printed as is.
- Rows 4, 28, 35 and 42 are rated Partially Supports and each remark opens with a hedge ('Most', 'In most cases') before the named exception.
- Table 3 (Level AAA) has no rows; its note reads Not Applicable.
- Level qualifiers (such as 2.1 and 2.2 only) were dropped from the level field by the first pass, so which WCAG version each criterion belongs to is not recorded.
- Report is by Deque Systems, but contact is an iCIMS employee; iCIMS presents the report with its own legal disclaimer.
- Two-pass extraction: claude-haiku-5-5 transcribed 56 rows; claude-sonnet-5-5 labelled 50; 6 Not Applicable, Not Evaluated or Level AAA rows were labelled by rule; 0 rows whose rating cell points to another section or marks a heading were left out; 0 EN 301 549 rows were left out, since the review does not use that standard.

## Rules applied

- Complex criteria for the bare-Supports check: 1.1.1, 1.2.2, 1.3.1, 1.4.1, 2.1.1, 2.2.2, 2.4.1, 2.4.3, 4.1.2.
- A remark repeated on 3 or more rated rows counts as repeated. Not Applicable and Level AAA rows do not count.
- A Supports remark on a complex criterion shows the work when it names where it was checked or the method. A blank, restated or generic remark does not.
- Remarks rate raised when every admission reads like a bug report, lowered when any admission is blank, restated, generic, hedged or repeated, and named otherwise.
- These rules are proposals for the pilot to calibrate. Matrix version 3, run on 2026-10, extraction by undefined.
