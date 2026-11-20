# ACR analysis: Wharton Research Data Services (WRDS)

The rubric rates this ACR E1-, below face value, because of a report defect. The analyst confirms each call below before the rating goes into the review.

The extraction cannot settle 2 checks, which the analyst decides.

- Older than 24 months or the last major release. The evaluation is 9 months old. The month of the last major release was not given, so the analyst checks it.
- Does not cover every interface or platform being bought. The interfaces being bought were not given. The report covers WRDS website.

## Expectations

What a complete ACR on the VPAT template holds. A blocking expectation holds the rating; the others are findings for the analyst.

- **Met, blocks. The extraction holds a WCAG Level A and AA conformance table.** The extraction holds 50 WCAG Level A and AA rows.
- **Met, blocks. Every required criterion in the document's text is in the extraction.** Every required criterion the document's text names is in the extraction.
- **Met, blocks. Every extraction call finished and every row was labelled.** All 3 calls finished.
- **Met, blocks. Every WCAG Level A and AA row carries a rating the rubric can read.** Every WCAG Level A and AA row is rated in a template term.
- **Met. The report names the WCAG version it was evaluated against.** The report names WCAG 2.1.
- **Met. The report is on a recognised VPAT edition.** The report is on the WCAG edition.
- **Met. The report rates every Level A and AA criterion of the WCAG version it names.** The report rates all 50 Level A and AA criteria of WCAG 2.1.
- **Met. A report that names Section 508 rates every provision of Chapters 3, 5 and 6.** The report does not name Section 508.
- **Met. Every row is a WCAG criterion or a Section 508 provision.** Every row is a known WCAG criterion or Section 508 provision.
- **Met. No criterion is rated twice with different ratings.** No criterion carries two different ratings.
- **Met. Every rating is one of the template's five terms.** Every rating is one of the five template terms.
- **Met. The conformance tables carry remarks.** 40 of 40 rated rows carry a remark.
- **Met. The document has a text layer to check the extraction against.** 9 of 9 pages carry text.

## Report checks

### Document checks

- **Passes. Reports WCAG 2.0 only (508 edition) for a web or mobile product.** The report covers WCAG 2.0 and WCAG 2.1.
- **Fails. No month and year, no product version, or a different version.** The report names no product version.
- **Analyst decides. Older than 24 months or the last major release.** The evaluation is 9 months old. The month of the last major release was not given, so the analyst checks it.
- **Passes. No evaluation methods named.** The report describes its evaluation methods.
  > Assistive technologies used in this evaluation included VoiceOver and NVDA, as well as exclusive use of the keyboard to navigate and operate the site content and functionality. Automatic tests were performed using the WAVE browser extension. (page 1)
- **Passes. Tested on one browser and one screen reader only.** The report names VoiceOver and NVDA and no browser.
- **Passes. "Not Evaluated" outside the AAA table, or "Not Applicable" without a reason.** Every Level A and AA row carries a rating, and every Not Applicable row gives a reason.
- **Analyst decides. Does not cover every interface or platform being bought.** The interfaces being bought were not given. The report covers WRDS website.
- **Fails. Scope carve-outs in the notes that exclude part of the product.** The notes exclude part of the product in 1 place.
  > Not applicable. WRDS was not evaluated for WCAG 2.1 Level AAA conformance. (page 8)

### Remarks checks

- **Passes. "Partially Supports" or "Does Not Support" without remarks.** Every admission has a remark.
- **Fails. "Supports" on complex criteria without remarks that show the work.** 7 Supports rows on complex criteria give no example or method.
  > All videos with audio have captions provided or the ability for auto-captions to be enabled. (page 3) [1.2.2]
  > Visual structure and relationship information is provided through object information or is available in text. (page 3) [1.3.1]
  > Site content and functionality does not convey information through color alone. (page 4) [1.4.1]
  > Site functionality can be accessed and operated using a keyboard. (page 4) [2.1.1]
  > The site supports all pause, stop, and hiding. (page 4) [2.2.2]
  (2 more in the review record)
- **Fails. A remark describes a failure under a "Supports" rating.** 3 remarks describe a result its rating does not match.
  > Most of the site’s components do not initiate a change of context when focused. (page 5) [3.2.1]
  > Most changes of context do not occur automatically on user input. (page 5) [3.2.2]
  > Most focusable elements in site have a visible keyboard focus indicator. (page 7) [2.4.7]
- **Fails. Remarks hedge with "some", "most" or "generally".** 4 remarks hedge with some, most, generally or similar.
  > The site provides sufficient text alternatives for most instances of non-text content. Exceptions include: • When graphs are rendered through HighCharts, there is limited support for assistive technology. • PDF documents supplied by third-party vendors may not be accessible. (page 3) [1.1.1]
  > Most of the site’s components do not initiate a change of context when focused. (page 5) [3.2.1]
  > Most changes of context do not occur automatically on user input. (page 5) [3.2.2]
  > Most focusable elements in site have a visible keyboard focus indicator. (page 7) [2.4.7]

## Qualifications

- **Age: raised.** Evaluated 2026-01. 9 months old on 2026-10.
- **Author: lowered.** The report names no author.
- **Remarks: lowered.** 1 of 1 admissions is blank, restated, generic, hedged or repeated, and 7 Supports rows on complex criteria show no work.

## Leads

The report admits 1 failure. Each becomes a finding once the analyst places it on an essential function and rates its severity. The rating in the report does not set severity.

- **1.1.1 Non-text Content, Partially Supports.** Names "HighCharts graphs" and "third-party PDF documents". Affects users who are blind and with low vision.
  > The site provides sufficient text alternatives for most instances of non-text content. Exceptions include: • When graphs are rendered through HighCharts, there is limited support for assistive technology. • PDF documents supplied by third-party vendors may not be accessible. (page 3)

## SFBRN process flags

The SFBRN VPAT Review Process raises these. The matrix has no check for them, so they do not move the rating.

- The report names no browser. The SFBRN heading checks look for named browsers and operating systems.
- The report rates 10 Level A and AA criteria Not Applicable. Check each against features the product has.

## What the extraction could not read

- Report names no evaluation date and no browsers; the methods mention only the WAVE browser extension.
- No outside evaluator is named; the contact is a Wharton IT Project Manager, so the author_name is taken from the contact line and not from an evaluator statement.
- Product version is not given; only the product name appears.
- Page 9 Product Roadmap was not transcribed in rows; front matter shows one item: Inaccessible PDF Content, 1.1.1 Non-text Content, expected 1Q 2026. The front-page note refers to it.
- Row ids 1, 3, 8, 12, 14, 22, 30, 31, 33, 48 were not sent for labelling, and the table counts (30 Level A, 20 Level AA) exceed the rows given, so those are presumably rated by rule.
- First-pass note says the 4.1.1 Parsing cell on page 5 holds extra printed lines ('WCAG 2.0 and 2.1 – Always answer Supports', 'WCAG 2.2 (obsolete and removed) - Does not apply') that were not transcribed.
- Row 24, 25 and 43 remarks use 'Most' under a Supports rating.
- The legal disclaimer on page 2 is a University of Pennsylvania web-page disclaimer, not a product claim.
- Two-pass extraction: claude-haiku-5-5 transcribed 50 rows; claude-sonnet-5-5 labelled 40; 10 Not Applicable, Not Evaluated or Level AAA rows were labelled by rule; 0 rows whose rating cell points to another section or marks a heading were left out; 0 EN 301 549 rows were left out, since the review does not use that standard.

## Rules applied

- Complex criteria for the bare-Supports check: 1.1.1, 1.2.2, 1.3.1, 1.4.1, 2.1.1, 2.2.2, 2.4.1, 2.4.3, 4.1.2.
- A remark repeated on 3 or more rated rows counts as repeated. Not Applicable and Level AAA rows do not count.
- A Supports remark on a complex criterion shows the work when it names where it was checked or the method. A blank, restated or generic remark does not.
- Remarks rate raised when every admission reads like a bug report, lowered when any admission is blank, restated, generic, hedged or repeated, and named otherwise.
- These rules are proposals for the pilot to calibrate. Matrix version 3, run on 2026-10, extraction by undefined.
