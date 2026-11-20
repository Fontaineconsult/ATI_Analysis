# ACR analysis: H5P.com

The rubric rates this ACR E1-, below face value, because of a report defect. The analyst confirms each call below before the rating goes into the review.

The extraction cannot settle 2 checks, which the analyst decides.

- Older than 24 months or the last major release. The evaluation is 18 months old. The month of the last major release was not given, so the analyst checks it.
- Does not cover every interface or platform being bought. The interfaces being bought were not given. The report covers H5P.com content created using the default content types.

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
- **Met. The conformance tables carry remarks.** 49 of 49 rated rows carry a remark.
- **Met. The document has a text layer to check the extraction against.** 10 of 10 pages carry text.

## Report checks

### Document checks

- **Passes. Reports WCAG 2.0 only (508 edition) for a web or mobile product.** The report covers WCAG 2.0, WCAG 2.1 and WCAG 2.2.
- **Fails. No month and year, no product version, or a different version.** The report names no product version.
- **Analyst decides. Older than 24 months or the last major release.** The evaluation is 18 months old. The month of the last major release was not given, so the analyst checks it.
- **Passes. No evaluation methods named.** The report describes its evaluation methods.
  > Internal and external testing for WCAG 2.2 AA (page 1)
- **Fails. Tested on one browser and one screen reader only.** The report names no assistive technology and no browser.
- **Passes. "Not Evaluated" outside the AAA table, or "Not Applicable" without a reason.** Every Level A and AA row carries a rating, and every Not Applicable row gives a reason.
- **Analyst decides. Does not cover every interface or platform being bought.** The interfaces being bought were not given. The report covers H5P.com content created using the default content types.
- **Fails. Scope carve-outs in the notes that exclude part of the product.** The notes exclude part of the product in 1 place.
  > Applies to content created on H5P.com using the default content types (page 1)

### Remarks checks

- **Passes. "Partially Supports" or "Does Not Support" without remarks.** Every admission has a remark.
- **Fails. "Supports" on complex criteria without remarks that show the work.** 1 Supports row on complex criteria gives no example or method.
  > We avoid this type of moving, autoupdating etc. information. (page 5) [2.2.2]
- **Fails. A remark describes a failure under a "Supports" rating.** 1 remark describes a result its rating does not match.
  > We try to avoid this type of timing altogether. Some places they are essential (ref the essential exception) like in The Chase, other places there are timers that can be toggled. In single choice set for instance in one mode the user controls when feedback on her answer is displayed and when the next question appears, in another mode the feedback is displayed for a few seconds and then the next question automatically appears. To conform with 2.2.1 the author should use the first mode without timing. (page 4) [2.2.1]
- **Fails. Remarks hedge with "some", "most" or "generally".** 8 remarks hedge with some, most, generally or similar.
  > Example: We use check buttons in most question types and they all have a recognizable icon, but we also have a visible “check” label on the button. (page 3) [1.3.3]
  > We try to avoid this type of timing altogether. Some places they are essential (ref the essential exception) like in The Chase, other places there are timers that can be toggled. In single choice set for instance in one mode the user controls when feedback on her answer is displayed and when the next question appears, in another mode the feedback is displayed for a few seconds and then the next question automatically appears. To conform with 2.2.1 the author should use the first mode without timing. (page 4) [2.2.1]
  > Example: In Interactive Book content is divided up into pages and there is a menu in the beginning of the resource allowing the user to jump directly to a page and also navigate within different sections of the page. Most sections also starts with headings (H tags) (page 5) [2.4.1]
  > H5P content is responsive. For example on some devices Interactive Video will display poster content as posters in landscape mode. In Portrait mode poster content may be too small and will automatically be turned into button content that will use the full screen. (page 6) [1.3.4]
  > All our supported user agents supports zoom and all H5P content may be zoomed. Most H5P features will also work with text size changes, but there are some places where authors define the size of the text areas. Drag and drop for instance allow the author to create draggable boxes with texts and the size of the box has to be defined by the author. In such content types authors rarely allow for the size of the text to grow 200 %. (page 6) [1.4.4]
  (3 more in the review record)

## Qualifications

- **Age: lowered.** Evaluated 2025-04. 18 months old on 2026-10.
- **Author: lowered.** The report names no author.
- **Remarks: lowered.** 2 of 3 admissions are blank, restated, generic, hedged or repeated, and 1 Supports row on complex criteria show no work.

## Leads

The report admits 3 failures. Each becomes a finding once the analyst places it on an essential function and rates its severity. The rating in the report does not set severity.

- **1.4.4 Resize text, Partially Supports.** Names "Drag and Drop" and "draggable boxes". Affects users with low vision.
  > All our supported user agents supports zoom and all H5P content may be zoomed. Most H5P features will also work with text size changes, but there are some places where authors define the size of the text areas. Drag and drop for instance allow the author to create draggable boxes with texts and the size of the box has to be defined by the author. In such content types authors rarely allow for the size of the text to grow 200 %. (page 6)
- **1.4.12 Text Spacing, Partially Supports.** Names "Course Presentation" and "text boxes". Affects users with low vision and with language, cognitive or learning disabilities.
  > Most H5P features will work with text spacing changes, but there are some places where authors define the size of the text areas. Course Presentation for instance allows the author to create boxes with texts and the size of the box has to be defined by the author. In such content types authors rarely allow for the size of the text to grow much. It is possible to avoid these issues by either not using such content types or making sure boxes are big enough for the text to grow inside it. (page 7)
- **4.1.3 Status Messages, Partially Supports.** Names "score status messages". Affects users who are blind.
  > Example: We use aria-live=”polite” for the status messages informing the user about their submitted scores per H5P. We are also now adding role=”status” to this message to fully comply with this criterion. (page 9)

## SFBRN process flags

The SFBRN VPAT Review Process raises these. The matrix has no check for them, so they do not move the rating.

- The report names no browser. The SFBRN heading checks look for named browsers and operating systems.

## What the extraction could not read

- No evaluator, outside firm or author named; only 'Internal and external testing' appears, and the report is issued by H5P Group.
- No assistive technologies or browsers are named in the methods; no evaluation date given separately.
- Product version not stated; only 'H5P.com' is named.
- Row ids 22, 26, 27, 30, 32, 35 and 54 were not sent (Not Applicable, Not Evaluated, or AAA rules); Table 3 AAA rows are outside this transcription.
- Row 4.1.3 Status Messages starts on page 9 and is outside the transcribed front matter; pages 3-8 and 9-10 are not transcribed, so Notes and Legal Disclaimer content is only partly seen.
- The 4.1.1 Parsing criterion cell contains text 'WCAG 2.0 and 2.1 – Always answer Supports' and 'WCAG 2.2 (obsolete and removed) - Does not apply', which are not part of the criterion name.
- Page 10 legal disclaimer says H5P Group does not warrant or accept liability for errors in the information; this is a vendor disclaimer, recorded here only.
- Several Supports remarks use 'Example:' with partial coverage; row 12 states the author must choose the untimed mode to conform, which I marked as contradicting the Supports rating.
- Two-pass extraction: claude-haiku-5-5 transcribed 87 rows; claude-sonnet-5-5 labelled 49; 38 Not Applicable, Not Evaluated or Level AAA rows were labelled by rule; 0 rows whose rating cell points to another section or marks a heading were left out; 0 EN 301 549 rows were left out, since the review does not use that standard.

## Rules applied

- Complex criteria for the bare-Supports check: 1.1.1, 1.2.2, 1.3.1, 1.4.1, 2.1.1, 2.2.2, 2.4.1, 2.4.3, 4.1.2.
- A remark repeated on 3 or more rated rows counts as repeated. Not Applicable and Level AAA rows do not count.
- A Supports remark on a complex criterion shows the work when it names where it was checked or the method. A blank, restated or generic remark does not.
- Remarks rate raised when every admission reads like a bug report, lowered when any admission is blank, restated, generic, hedged or repeated, and named otherwise.
- These rules are proposals for the pilot to calibrate. Matrix version 3, run on 2026-10, extraction by undefined.
