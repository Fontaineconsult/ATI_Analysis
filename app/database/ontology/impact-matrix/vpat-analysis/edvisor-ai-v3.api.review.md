# ACR analysis: Edvisor.ai - Courses Platform (Instructor and Student)

The rubric rates this ACR E1-, below face value, because of a report defect. The analyst confirms each call below before the rating goes into the review.

The extraction cannot settle 2 checks, which the analyst decides.

- Older than 24 months or the last major release. The evaluation is less than a month old. The month of the last major release was not given, so the analyst checks it.
- Does not cover every interface or platform being bought. The interfaces being bought were not given. The report covers Edvisor.ai Courses Module (Instructor and Student roles) and web-based teaching and learning platform.

## Expectations

What a complete ACR on the VPAT template holds. A blocking expectation holds the rating; the others are findings for the analyst.

- **Met, blocks. The extraction holds a WCAG Level A and AA conformance table.** The extraction holds 56 WCAG Level A and AA rows.
- **Met, blocks. Every required criterion in the document's text is in the extraction.** Every required criterion the document's text names is in the extraction.
- **Met, blocks. Every extraction call finished and every row was labelled.** All 8 calls finished.
- **Met, blocks. Every WCAG Level A and AA row carries a rating the rubric can read.** Every WCAG Level A and AA row is rated in a template term.
- **Met. The report names the WCAG version it was evaluated against.** The report names WCAG 2.2.
- **Met. The report is on a recognised VPAT edition.** The report is on the INT edition.
- **Met. The report rates every Level A and AA criterion of the WCAG version it names.** The report rates all 55 Level A and AA criteria of WCAG 2.2.
- **Met. A report that names Section 508 rates every provision of Chapters 3, 5 and 6.** The report rates every provision of Section 508 Chapters 3, 5 and 6.
- **Met. Every row is a WCAG criterion or a Section 508 provision.** Every row is a known WCAG criterion or Section 508 provision.
- **Met. No criterion is rated twice with different ratings.** No criterion carries two different ratings.
- **Not met. Every rating is one of the template's five terms.** 1 row is rated outside the five terms, such as "Support". The rubric reads them as neither a support nor an admission.
  > Support (page 40) [602.2]
- **Met. The conformance tables carry remarks.** 86 of 86 rated rows carry a remark.
- **Met. The document has a text layer to check the extraction against.** 54 of 54 pages carry text.

## Report checks

### Document checks

- **Passes. Reports WCAG 2.0 only (508 edition) for a web or mobile product.** The report covers WCAG 2.0, WCAG 2.1, WCAG 2.2 and Revised Section 508.
- **Fails. No month and year, no product version, or a different version.** The report names no product version.
- **Analyst decides. Older than 24 months or the last major release.** The evaluation is less than a month old. The month of the last major release was not given, so the analyst checks it.
- **Passes. No evaluation methods named.** The report describes its evaluation methods.
  > Accessibility evaluation was conducted through manual inspection and assistive technology testing, including keyboard-only navigation and screen reader testing with NVDA/JAWS. Color contrast was verified using contrast analysis tools, and reflow behavior was assessed at 200 percent and 400 percent magnification on a 1280 by 1024 display. (page 3)
- **Passes. Tested on one browser and one screen reader only.** The report names NVDA and JAWS and no browser.
- **Passes. "Not Evaluated" outside the AAA table, or "Not Applicable" without a reason.** Every Level A and AA row carries a rating, and every Not Applicable row gives a reason.
- **Analyst decides. Does not cover every interface or platform being bought.** The interfaces being bought were not given. The report covers Edvisor.ai Courses Module (Instructor and Student roles) and web-based teaching and learning platform.
- **Fails. Scope carve-outs in the notes that exclude part of the product.** The notes exclude part of the product in 2 places.
  > Conformance determinations are specific to the Courses module evaluated under the Instructor and Student roles, using the course and account credentials provided for this engagement, and do not extend to features, modules or workflows outside the defined scope. (page 53)
  > Testing was conducted against "Intro to WCAG 2.2: The Accessibility Audit Course" (course code 3I7E4H), provided by the vendor as a representative sample of instructor-created course content. (page 4)

### Remarks checks

- **Passes. "Partially Supports" or "Does Not Support" without remarks.** Every admission has a remark.
- **Fails. "Supports" on complex criteria without remarks that show the work.** 3 Supports rows on complex criteria give no example or method.
  > Issues involving heading hierarchy, table relationships, navigation semantics, and programmatic label associations were remediated and verified during final revalidation. Information, structure, and relationships are programmatically determinable within the evaluated scope. (page 7) [1.3.1]
  > No issues were identified for this criterion during the audit within the evaluated scope. (page 11) [2.2.2]
  > No issues were identified for this criterion during the audit within the evaluated scope. (page 12) [2.4.1]
- **Fails. A remark describes a failure under a "Supports" rating.** 2 remarks describe a result its rating does not match.
  > The product does not interfere with the system focus cursor or restrict its movement in ways that would prevent assistive technology from tracking focus, outside of the modal containment issues documented under 502.3.12. (page 38) [502.3.13]
  > A volume and playback control is available within the media player. No separate audio description track control was identified in the evaluated scope. No audio description defect was recorded. (page 39) [503.4.2]
- **Passes. Remarks hedge with "some", "most" or "generally".** No remark hedges.

## Qualifications

- **Age: raised.** Evaluated 2026-10. Less than a month old.
- **Author: raised.** A named outside firm wrote it: WCAG Designs.
  > This Accessibility Conformance Report documents an independent accessibility evaluation of the Edvisor.ai Courses Module conducted by WCAG Designs (Sana Kapasi). (page 3)
- **Remarks: lowered.** 3 Supports rows on complex criteria show no work, and 15 rated rows repeat the same remark, such as "No issues were identified for this criterion during the audit within the evaluated scope".

## Leads

The report admits no failure. The analyst places no lead.

## SFBRN process flags

The SFBRN VPAT Review Process raises these. The matrix has no check for them, so they do not move the rating.

- The report uses conformance terms outside the template's five: "Support".
- The report rates every applicable Level A and AA criterion Supports. A clean report is the case the spot check exists for.
- The report names no browser. The SFBRN heading checks look for named browsers and operating systems.

## What the extraction could not read

- Product version not stated; only a product name and report date (10/07/2026) given, read as 2026-10 (day/month order ambiguous).
- Report states 'Evaluation was performed against... EN 301 549' but the standards table marks EN 301 549 as No; EN 301 549 not recorded in standards_reported. Table lists WCAG 2.0 and 2.1 as included as well.
- Browsers are not named in the methods text.
- Evaluation date is given as October 7, 2026, same as the report date, so left null.
- Testing was done on a single vendor-provided sample course, described as representative.
- Report states 'Remediation and revalidation results are reflected in the conformance determinations'; initial audit found 161 defects.
- Row 175 rating printed as 'Support', outside the five template terms; row 1.1.1 remark ends with a stray quotation mark.
- Row ids 1, 32, 33, 56-86, 96-149, 168, 171, 172, 174, 176 were not sent for labeling (rule-labelled or omitted); Chapter 4 rows not sent. Rows 170 and 164 describe gaps/issues under Supports ratings.
- Front matter omits the Terms definitions and pages 41-52 EN 301 549 tables not transcribed.
- No design-intent claims quoted; disclaimer states conformance is a 'continuous commitment'.
- Two-pass extraction: claude-haiku-5-5 transcribed 179 rows; claude-sonnet-5-5 labelled 86; 93 Not Applicable, Not Evaluated or Level AAA rows were labelled by rule; 4 rows whose rating cell points to another section or marks a heading were left out; 0 EN 301 549 rows were left out, since the review does not use that standard.

## Rules applied

- Complex criteria for the bare-Supports check: 1.1.1, 1.2.2, 1.3.1, 1.4.1, 2.1.1, 2.2.2, 2.4.1, 2.4.3, 4.1.2.
- A remark repeated on 3 or more rated rows counts as repeated. Not Applicable and Level AAA rows do not count.
- A Supports remark on a complex criterion shows the work when it names where it was checked or the method. A blank, restated or generic remark does not.
- Remarks rate raised when every admission reads like a bug report, lowered when any admission is blank, restated, generic, hedged or repeated, and named otherwise.
- These rules are proposals for the pilot to calibrate. Matrix version 3, run on 2026-10, extraction by undefined.
