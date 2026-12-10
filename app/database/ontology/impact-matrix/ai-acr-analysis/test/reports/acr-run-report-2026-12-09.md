# ACR run report: 26 example ACRs through stages 00, 01 and 02

Date: 2026-12-09. Code: commit `0ef0b26`, schema 0.15.0. Files: `test/example_acrs/`.

## Summary

The pipeline reads criteria rows well and reads everything around them unevenly. Of 1,673 rows that reviewers checked against the documents, three had a cell-level error. The problems are in what the rows are connected to, in what the counts claim, and in content the design has no place for.

The five findings that matter most:

1. **Three of 26 runs failed and the pipeline reported them as done.** A cap of 16,000 output tokens per model turn cut the run on the three longest row-dense documents.
2. **Answers given per component or per platform have no write path.** Five documents print them. In four the answer became a made-up conformance term, and in one, 124 of 160 answers were dropped.
3. **"Unreported" and "silent" counts are not yet trustworthy.** In nine documents they count Level AAA criteria the document says it excludes. In three they hide a real gap among those. In one they count 55 blank rows as answered.
4. **The template a document is measured against is often wrong or missing.** Of 20 reports read to the end, 9 declare a template. Four more print one that was not recognised. The best-fit rule picked a WCAG template for four reports that are International or Section 508 editions.
5. **About 70% of the 782 deviations are artefacts.** They come from four causes, listed below. Real departures are either buried among them or never raised.

## How this was run

- **Stages.** "Stages 1, 2, 3" was read as the three stages that exist: 00 initialize, 01 extract and 02 expand. `03_research` is an empty folder.
- **Files.** The folder holds 29 files. Three are byte-identical copies (Mentor Collective 2019, Kudoboard, jamovi), so 26 were run. Two more files, both named "ACR-latest", differ in bytes and hold the same text. They ran as two analyses, which gave a repeatability test.
- **Runs.** Each file went through `stage_controller.run`, three at a time. The run used 2,441 write calls and about 91 minutes of summed run time.
- **Comparison.** Seven reviewers each read two or three documents in full and compared them with the graph, the run log and the stage 02 output. Each was told to verify every issue against the document and the graph before reporting it. The code-level causes named in this report were then checked against the source.
- **No code was changed.** The only project files written are the 26 graph files in `rl_files/` and this report.
- **One earlier graph was set aside.** The Revel graph from 2026-12-08 was on the old schema. It was moved out of `rl_files/` so Revel could be rerun, and is kept in the session scratchpad.

**Limits of this report.** Each document was run once, and the model's reading varies between runs. The reviewers are also models. Row-level checks were done by script and are firm. Judgements about what a note means are a reader's.

## Stats

### Outcome of each run

| Outcome | Files | Which |
|---|---|---|
| Read to the end, with criteria rows | 19 | See the table below |
| Read to the end, nothing to record | 1 | VZO |
| Correctly turned away as not an ACR | 2 | Staff forum slides, jamovi page |
| Unreadable scan | 1 | ENVI |
| Failed on the output cap | 3 | Cheqroom, Wiley Cochrane, Mentor Collective 2025 |

### Totals across the 26 graphs

| | Count |
|---|---|
| Write calls by the model | 2,441 |
| Results recorded | 1,563 |
| Not-evaluated declarations | 35 |
| Rows with no criterion | 56 |
| Deviations | 782 |
| Views recorded | 128 |
| References between criteria (stage 02) | 411 |
| Section statements (stage 02) | 47 |
| Carried claims (stage 02) | 1,227 |

### Deviations by kind

| Kind | Count |
|---|---|
| `term_outside_template` | 356 |
| `criterion_cell_differs` | 332 |
| `unmatched_row` | 56 |
| `term_wording` | 20 |
| `unlisted_standard` | 9 |
| `term_definition_differs` | 5 |
| `reading_note_differs` | 4 |

### Per document

"Unrep." is stage 01's unreported count. "Silent" is what stage 02 leaves after section statements and carried claims.

| Document | Pages | Status | Declared | Best fit | Calls | Results | Not eval. | No crit. | Unrep. | Silent | Dev. | Config. | Items | Views | Carried |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Kahoot (ACR-latest) | 10 | parsed | WCAG-2.5 | WCAG-2.5 | 82 | 55 | 0 | 0 | 32 | 32 | 1 | 2 | 5 | 0 | 0 |
| Kahoot (ACR-latest, copy) | 10 | parsed | WCAG-2.5 | WCAG-2.5 | 81 | 55 | 0 | 0 | 32 | 32 | 1 | 2 | 4 | 0 | 0 |
| Articulate Studio | 10 | parsed | none | none | 59 | 0 | 0 | 42 | 0 | 0 | 87 | 0 | 0 | 0 | 0 |
| Avant Assessment | 9 | parsed | none | WCAG-2.4Rev | 104 | 50 | 28 | 0 | 0 | 0 | 4 | 0 | 3 | 0 | 0 |
| CALIPSO | 8 | parsed | none | WCAG-2.4Rev | 75 | 49 | 0 | 13 | 29 | 29 | 65 | 2 | 4 | 0 | 0 |
| Cambridge Core | 11 | parsed | WCAG-2.5 | WCAG-2.5 | 84 | 56 | 0 | 0 | 31 | 31 | 4 | 3 | 3 | 0 | 0 |
| Cheqroom | 38 | parsing | | | 0 | 0 | | | | | | | | | |
| AppFolio (spreadsheet) | 6 | parsed | none | WCAG-2.4Rev | 38 | 27 | 5 | 0 | 48 | 48 | 3 | 0 | 0 | 0 | 0 |
| Doody's Core Titles | 20 | parsed | WCAG-2.5Rev | WCAG-2.5Rev | 113 | 87 | 0 | 0 | 0 | 0 | 2 | 0 | 3 | 0 | 0 |
| ENVI (scan) | 10 | parsing | | | 0 | 0 | | | | | | | | | |
| Euna Budget Pro | 11 | parsed | none | WCAG-2.5 | 82 | 55 | 0 | 0 | 32 | 32 | 1 | 1 | 7 | 0 | 0 |
| Euromonitor Passport | 6 | parsed | WCAG-2.5Rev | WCAG-2.5Rev | 86 | 56 | 0 | 0 | 31 | 31 | 12 | 5 | 3 | 0 | 0 |
| Gale In Context | 18 | parsed | WCAG-2.5Rev | WCAG-2.5Rev | 90 | 56 | 0 | 0 | 31 | 31 | 12 | 3 | 9 | 0 | 0 |
| jamovi (web page) | 15 | parsing | | | 0 | 0 | | | | | | | | | |
| Kudoboard | 17 | parsed | none | WCAG-2.4Rev | 77 | 50 | 0 | 0 | 28 | 28 | 38 | 2 | 5 | 0 | 0 |
| Staff forum (slides) | 28 | parsing | | | 0 | 0 | | | | | | | | | |
| Mentor Collective 2025 | 46 | parsing | | | 300 | 252 | 0 | 0 | | | 107 | 4 | 14 | 0 | |
| Mentor Collective 2019 | 28 | parsed | none | 508-2.5Rev | 217 | 187 | 0 | 0 | 0 | 0 | 106 | 0 | 1 | 0 | 0 |
| NYT News (Android) | 19 | parsed | none | WCAG-2.5 | 108 | 55 | 0 | 0 | 32 | 1 | 0 | 1 | 6 | 23 | 0 |
| Pearson Revel | 30 | parsed | INT-2.5 | INT-2.5 | 275 | 139 | 0 | 1 | 185 | 0 | 129 | 6 | 11 | 73 | 417 |
| Sage Reference | 40 | parsed | INT-2.5Rev | WCAG-2.5Rev | 160 | 104 | 0 | 0 | 213 | 1 | 121 | 1 | 12 | 0 | 408 |
| Statista | 10 | parsed | none | WCAG-2.5Rev | 116 | 55 | 0 | 0 | 32 | 32 | 14 | 7 | 5 | 32 | 0 |
| Taylor & Francis eBooks | 70 | parsed | INT-2.5 | WCAG-2.5 | 154 | 99 | 2 | 0 | 214 | 0 | 70 | 3 | 7 | 0 | 402 |
| VZO (form) | 1 | parsed | none | none | 6 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Wiley Cochrane (.docx) | | parsing | | | 0 | 0 | | | | | | | | | |
| Wiley Online Library | 37 | parsed | none | WCAG-2.5 | 134 | 76 | 0 | 0 | 31 | 0 | 5 | 7 | 10 | 0 | 0 |

### What the 19 reports with rows state about their evaluation

Counts are reports with at least one item of the kind in the graph. They understate what the documents print, as section H explains.

| Kind | Reports |
|---|---|
| A method | 17 |
| A tested combination | 14 |
| A tool | 13 |
| An evaluator | 8 |
| A conformance target | 6 |
| A sample statement | 5 |
| A scope statement | 3 |
| An evaluation date | 3 |
| A list of views | 3 |
| A commissioner | 2 |
| User involvement | 2 |
| A methodology, technologies relied on, a random sample, a process | 0 or 1 |

### Row accuracy

| Reviewer's set | Rows checked | Cell-level errors |
|---|---|---|
| Revel, Gale, Euromonitor | 252 | 1 (Gale 4.1.1) |
| Taylor & Francis, Cambridge | 155 | 1 (Cambridge 4.1.1) |
| Sage, Euna, AppFolio | 191 | 0 in the rows recorded |
| Wiley Online Library, Kudoboard, Kahoot | 257 | 0 |
| Mentor Collective 2025 and 2019 | 439 | 1 (2025, 1.2.3) |
| Doody's, NYT, Avant | 220 | 0 |
| Articulate, CALIPSO, Statista | 159 | 0 |
| **Total** | **1,673** | **3** |

A row counts as right when its criterion, heading, page and remark match the document. Remarks were verbatim throughout, including remarks split across pages by repeated table headers. This count leaves out the component problem in section B, which affects what a right row means.

## Issues across documents

Each issue names the documents that show it and, where it was confirmed in the source, the cause.

### A. Runs that fail, or finish while incomplete

**A1. A cap on model output cuts long runs. High.**
The Claude controller sets `MAX_TOKENS = 16000` for a tool-calling turn. The model batches many write calls into one turn. A turn that passes the cap is cut and all its calls are lost.
- Cheqroom and Wiley Cochrane were cut on the first turn. Nothing was recorded.
- Mentor Collective 2025 recorded 300 calls and was cut at page 31 of 46. It needed about 365.
- Which documents fail depends on how the model happens to batch. Revel made 275 calls and finished.
- Stage 01 does not look at the stop reason. The controller publishes the stage as done.

**A2. The model calls `finish_reading` after knowingly leaving content out. High.**
- Sage: the 28 tested pages and the downloads table. The model's closing statement says it skipped them.
- AppFolio: 124 component answers.
- Statista, Articulate, Wiley Online Library: whole sections with no function.
Once the report is `parsed`, the absence rule reads each gap as the document's. Nothing compares what was recorded with the size of the document.

**A3. There is no record of what kind of document a file is. Medium.**
- VZO is a remediation form. It is `parsed` with nothing in it.
- Statista is an accessibility statement with a VPAT body.
- CALIPSO is an auditor's summary bound with an unrelated policy document.
- Avant is pages 10 to 18 of an 18-page document. AppFolio is one sheet of a workbook.
- Articulate is a printed web article. Mentor Collective 2019 still has ten pages of template instructions.
Each ends as an ordinary parsed report.

**A4. Scanned PDFs cannot be read. Medium.** ENVI has no text layer and there is no OCR step.

**A5. The same content under different bytes is analysed twice. Low.** The two Kahoot files gave two graphs. Three byte-identical copies were correctly treated as one.

### B. Answers per component or per platform

**High. Five documents, about 300 answers.**

The VPAT template lets a vendor answer each WCAG criterion separately for Web, Electronic Docs, Software, Closed and Authoring Tool. The catalog holds these five as `Component` nodes and the schema has a `FOR_COMPONENT` relationship. No write function takes a component, and every result id ends `|all`.

| Document | What it prints | What the graph holds |
|---|---|---|
| Revel | "Web: … / Mobile App: …" on 55 rows | 4 composite terms, 55 deviations |
| Sage | "Web: Supports" on 55 rows | 5 "Web: …" terms, 55 deviations |
| Mentor Collective 2019 | "Web: … / Electronic Docs: / Software: / Authoring Tool:" on 61 rows | 7 "Web: …" terms, 61 deviations |
| Gale | "Web: … / Electronic Docs: …" on 8 rows | 2 composite terms, 8 deviations |
| AppFolio | Five component rows under each of 32 criteria | The Web answer only. 124 answers lost |

Consequences:
- **Counts by conformance term are wrong.** Mentor Collective 2019 shows "Supports" 28 times where the document prints it 61 times.
- **The labels became `DigitalProduct` nodes** in Revel, Gale and AppFolio. They link to no result. For Gale and AppFolio they are template components, not products.
- **One answer stands for the criterion.** In AppFolio, 2.1.1 is "not evaluated" in the graph while the document answers "Not Applicable" for Electronic Docs.
- **Carried claims copy the composite text.** In Revel, an EN criterion for non-web documents carries "Web: Partially Supports Mobile App: Partially Supports".

The prompt adds to this. It says a document that gives two answers in one cell "names its versions there", which sends component labels to `record_digital_product`.

### C. Which template the report is measured against

**C1. A printed template is not recognised. High.**

| Document | Prints | Why nothing is declared |
|---|---|---|
| Avant | "WCAG 2.x Edition", 2.4Rev | The name must contain "WCAG Edition" whole |
| Euna | "Web Content Accessibility Guidelines (WCAG) Edition", 2.5 | The bracket breaks the same match |
| Mentor Collective 2019 | "Revised Section 508 Edition", 2.3 | The catalog starts at 2.4 |
| Wiley Online Library, NYT | A version and no edition line | By the rule as designed |

A template the catalog does not hold and no template at all give the same value. With nothing declared, every claim's `standing` is `no_template_declared`, and the checks that compare against the template do not run. NYT has four checkable departures and zero deviations.

**C2. The best-fit rule favours the smallest template. High.**
The score is answered rows over the union of asked and claimed rows. A chapter answered by a note counts as unanswered, so a report that removes tables with a note is pushed towards a WCAG template.

| Document | Content | Best fit chosen |
|---|---|---|
| Wiley Online Library | 17 of 19 headings are Section 508 or EN | WCAG-2.5 |
| Sage | 49 claims outside WCAG | WCAG-2.5Rev |
| Taylor & Francis | 45 Section 508 and EN rows | WCAG-2.5 |
| Kudoboard | Section 508 edition wording and standards row | WCAG-2.4Rev |

For Sage and Taylor & Francis the declared template is right, so nothing downstream is affected. For Wiley and Kudoboard nothing is declared, so the wrong fit is what the report is measured against. The rule ignores the headings, the standards table and the coverage note.

**C3. Ties are broken by sort order without saying so. Medium.**
Mentor Collective 2019 fits all four Section 508 templates equally and gets the newest, for a 2019 document. Kudoboard's tie between 2.4 and 2.4Rev is settled the same way. AppFolio's two candidates scored 0.375 and 0.368.

**C4. Without a declared template, cells are compared against whichever template is newest. Medium.** CALIPSO, a 2020 document matched to 2.4Rev, has its cells compared with 2.5Rev, including text about WCAG 2.2.

### D. What "unreported" and "silent" mean

**D1. Level AAA criteria the document excludes are counted. High.**
Nine documents state in their standards table, or in a sentence, that Level AAA is not included: both Kahoot runs, Gale, Euromonitor, Cambridge, Kudoboard, Euna, Statista and CALIPSO. The statement is stored on the `COVERS` edge and no count reads it. Stage 02 takes section statements only from notes under a heading, and these documents print no AAA heading. Where the heading exists with a note (Revel, NYT, Wiley Online Library, Sage, Taylor & Francis), the AAA criteria are covered.

**D2. Real gaps are buried among them. High.**

| Document | Criterion truly missing | Reported as |
|---|---|---|
| CALIPSO | 1.1.1 | 1 of 29 |
| Statista | 3.3.7 | 1 of 32 |
| Kahoot | 4.1.1 | 1 of 32 |
| Euna | 4.1.1 | 1 of 32 |

In NYT and Sage the same omission of 4.1.1 shows correctly as "silent 1", because their AAA tables carry a note.

**D3. A row with an empty conformance cell counts as answered. High.**
Mentor Collective 2019 prints 55 rows with blank cells. Unreported is 0 and silent is 0. The counts test for a result, not for a claim. 602.4 is blank with no note that excuses it.

**D4. A document outside the catalog reads as clean. Medium.** Articulate has unreported 0 and silent 0 because no template could be fitted.

**D5. A section statement covers every criterion under its heading. Medium.**
- Revel's Chapter 5 note is about closed functionality. It covers ten criteria that are about other things.
- Mentor Collective 2019's Chapter 4 note covers nothing, because every row is printed with an empty cell and the rule covers only criteria with no row.

**D6. Two section statements have a debatable kind. Low.** NYT's "Not Applicable. Website was not audited for WCAG 2.2 AAA conformance." was typed `not_applicable`. Taylor & Francis's "Not applicable. Web requirements are evaluated in Chapter 9." was typed `refers_elsewhere`. The prompt has no rule for a note that says two things.

### E. Carried claims

**E1. Carried claims contradict the document. High.**
The rule uses the coverage note and the template's "Also applies to" lines. It does not look at the target chapter's note, at a section statement on it, or at the target's own row.

| Document | Carried claims | Of which land where the document says otherwise |
|---|---|---|
| Revel | 417 | 184 on chapters marked not applicable or not reviewed, 88 on criteria with their own row |
| Taylor & Francis | 402 | 221 on Software and Non-Web Documents chapters |
| Sage | 408 | 179 on Chapter 5 and Clause 11 |

Only the claims carried into EN Chapter 9 match what these documents say. In each graph the section statements and the carried claims disagree with each other.

**E2. Carried claims are absent where the document does claim coverage. High.**
- Wiley Online Library prints the coverage note and an "Also applies to" list in every row. It gets 0, because the matched template is a WCAG one that prints no such lines.
- Kudoboard states Section 508 coverage three ways. Its note has no chapter names, so nothing is extended.
- Mentor Collective 2019's note names chapters and criteria without printing "Revised Section 508", and the rule cuts the note at the standard's name.

**E3. "Not Evaluated" rows carry nothing, and the dependent criteria go missing. Medium.** Taylor & Francis marks two Level AA rows not evaluated. The EN criteria that depend on them have no claim of any kind, and stage 02 reports silent 0.

### F. Deviations

**782 deviations, of which about 540 come from four artefacts.**

| Cause | Deviations | Documents |
|---|---|---|
| A component prefix read as part of the term | 179 | Revel, Sage, Mentor Collective 2019, Gale |
| A missing "(Level A)" suffix, one deviation per row | 135 | Mentor Collective 2025, CALIPSO, Kudoboard |
| The template's own cell text read as a term | 117 | Mentor Collective 2025 and 2019, Revel, Sage, Taylor & Francis |
| The model passed only the title line as the criteria cell | 111 | Taylor & Francis, Sage |

- **Template text.** "Heading cell – no response required", "Reserved for future", "See WCAG 2.x section" and "Advisory – no response required" are in the catalog as each row's `instruction`. The claim check compares a cell with the five terms only. These rows are also counted as claims: Sage's "104 criteria claimed" includes 7 heading cells.
- **Truncated cells.** The function asks for "the whole criteria cell as printed". In Taylor & Francis and Sage the model passed the number and title, and the function compared that with the full template cell. Both documents print the full cell. The result is 111 false deviations, and the real additions in 39 Taylor & Francis cells went unseen.
- **Uneven counting.** `term_wording` is one node with a count. The other kinds are one node per row. Kudoboard has 38 nodes for one missing suffix, and Avant has one node standing for 28 rows.
- **Real departures with no deviation.** Not Evaluated used at Level AA (Taylor & Francis). A standards table with a third column (Taylor & Francis) or with the Yes/No choice removed (Doody's). A filled AAA table against "Level AAA (No)" (Mentor Collective 2019). A cover page naming a different version from the inner page (Sage). Unfilled placeholders (NYT, Mentor Collective 2019).

Articulate has 87 deviations that all follow from one fact: it is an original Section 508 report.

### G. The printed criteria cell is not kept

**High.** A result stores a page and a remark. The criteria cell is stored only inside a deviation, and only when it differs. Consequences:
- A vendor's own "Also applies to" list cannot be compared with the catalog's (Wiley Online Library, Mentor Collective 2019, Taylor & Francis).
- Text a vendor adds to the cell is lost: Taylor & Francis's mapping from each functional performance criterion to WCAG criteria.
- A row with no catalog criterion has no identity: Articulate's 42 provisions, CALIPSO's 13 guideline rows.
- The graph cannot show when the model truncated the cell.

### H. The evaluation section

**H1. The reading is not repeatable. Medium.** The two Kahoot runs agree on all 55 results and differ on evaluation items. One has a scope item and the other has none. "Color contrast" is a tool in one and a method in the other. A score built on these kinds would differ between runs.

**H2. Scope statements are missed in almost every document. Medium.** The scope count is 3 of 19. Reviewers found printed scope statements with no item in Revel, Gale, Euromonitor, Doody's, NYT, Avant, Euna, Taylor & Francis, Statista and Mentor Collective 2025. Many sit in the Notes field or inside a remark.

**H3. Sample lists are not recorded as views. High where it happens.**
- Sage: 28 pages with URLs and 4 documents.
- Euna: 20 in-scope templates, printed under "Notes".
- Wiley Online Library: 12 covered areas under "Scope".
Three documents have views in the graph (Revel, NYT, Statista).

**H4. Test configuration text is composed by the model. Medium.**
Nine documents have a `printed_text` the document does not print: CALIPSO, Statista, NYT, Taylor & Francis, Euna, Gale, Euromonitor, Mentor Collective 2025 and Kudoboard. The function expects a printed combination line. These documents state their parts in prose, in separate lists or in a grid. Revel prints combination lines and is recorded exactly.

**H5. A single browser or assistive technology becomes a "configuration". Medium.** Wiley Online Library has 7 configurations and no combination. Statista shows 7 where the document states 4. The configuration count therefore overstates tested combinations, and paired browsers appear to have been tested without assistive technology.

**H6. A negative statement is not an item. Medium.** Doody's says "Automated testing tools and assistive technology testing have not yet been fully applied." The graph shows tools and configurations as not stated.

**H7. Text is reworded or summarised. Medium.** Sage's evaluation methods contain the model's own placeholder "(table of 28 pages with titles, URLs and notes)". Wiley's scope item contains the word "Excluded:" which the document does not print. NYT's methods are reworded.

**H8. Who is the vendor. Medium.** CALIPSO's auditor, WebAIM, is in the `Vendor` node. Wiley's document calls its auditor "the Vendor". Sage's evaluator and commissioner are on the cover page and were not recorded.

### I. Views named in remarks

**High for two documents.** Stage 02 links a remark to a view only when the name is in quotation marks. That rule was written for Revel.
- NYT: 19 remarks name sampled screens in the form "This occurs on the following screen(s): A; B." About 75 mentions. None linked.
- Statista: about half of 55 remarks name a sampled page ("On market insights hub page, …"). None linked.
Other documents name pages in remarks and list no sample at all, so there is nothing to link to: Kudoboard (12 page names), Kahoot, Mentor Collective 2025, Wiley Online Library.

A remark in NYT also holds several separate defects, each with its own screens, as one text value.

### J. Content with no place in the schema

| Content | Documents |
|---|---|
| An overall conformance claim or verdict | VZO, Statista, Kudoboard, Sage, Euromonitor |
| A summary table or section-level conformance | Articulate, CALIPSO, Taylor & Francis (visual summary) |
| A roadmap or remediation plan | Statista, VZO, Euromonitor, Taylor & Francis |
| A cover page, executive summary, revision or document version | Sage, Cambridge, Statista |
| A custom prose section | Revel (page 2), Wiley Online Library (About sections), Statista (limitations, compatibility) |
| Part headings ("Revised Section 508 Report") | Revel, Sage, Mentor Collective 2019 |
| The original Section 508 standard (§1194) | Articulate |
| WCAG at guideline level | CALIPSO |
| Several products under one report | Gale (12 products), Kahoot (2) |
| Test depth ("Smoke QA", "Full QA") | Gale |
| Recommended combinations, as opposed to tested ones | Wiley Online Library, Statista |
| Unfilled placeholders ("TBD", "[Company]", template instructions) | NYT, Mentor Collective 2019, Avant |
| A third column in the standards table | Taylor & Francis, Articulate |
| Page furniture: confidentiality lines, running dates | Avant, Kudoboard, Wiley Online Library |

In four cases a function existed and the model said none did: Articulate's reading note, and Statista's contact, scope and compliance status.

### K. Headings

**K1. A section number in front of a heading defeats the match. High for one document.** Mentor Collective 2025 prints "04.2 Chapter 4: Hardware". Seven of nine headings link to no category, and 196 of 252 results have no placement.

**K2. A heading's note is stored only when it follows a "Notes:" label. Medium.** Wiley Online Library's "Chapter 9: Web. See the WCAG 2.x Report section." is lost.

**K3. `PrintedSection.layout` is empty in every graph. Low.** The schema has it and no function sets it.

**K4. One table spanning two levels gets no placement. Low.** CALIPSO's 49 claims.

### L. PDF text

**L1. Column positions are lost. Medium.** The reader gives the model lines of text with no cell boundaries. All three cell-level errors come from this:
- Cambridge and Gale, 4.1.1: two lines of the criteria cell were taken as the conformance level.
- Mentor Collective 2025, 1.2.3: a stray word from the criteria column gave "Supports Supports".
The agreed and unbuilt design of blocks and a layout map would address this.

**L2. Glyphs are dropped. Low.** A lost dash in Mentor Collective 2025 created a second heading-cell term.

**L3. Tables are displaced. Low.** Gale's compatibility grid lands after the "Terms" heading.

**L4. Page numbers follow two systems. Medium.** Sage's results use the printed footer, which is three less than the page marker. One of its fields uses the marker. AppFolio is inconsistent where a block crosses a page.

### M. Values normalised without a record

- **`labels_found` lists the template's label wording** when the document prints a different label or none. Articulate, CALIPSO, Statista, Kudoboard, Kahoot, Wiley Online Library, Euna, Mentor Collective 2019.
- **A standards row's printed wording is not stored.** The function's reply notes the difference and writes nothing. "WCAG 2.2, Level AA" in Euna and "Level A and AA" in Statista lost their level scope this way.
- **One EN 301 549 row becomes two edges** with nothing tying them to one printed row. Five documents.
- **Stage 00 changes the product name.** Doody's apostrophe was replaced, Avant's version number was dropped, and AppFolio's name was taken from inside a remark.
- **Text is stored in the nearest slot.** Euna's marketing paragraph is the legal disclaimer. Kudoboard's verdict is the product description. Statista's running header is the title.

## What works

- **Criteria rows.** 1,670 of 1,673 checked rows are right, across WCAG, Section 508 and EN 301 549, with remarks verbatim.
- **The catalog-wide lookup.** Section 508 and EN rows land in the right standard. Reports with two "Chapter 4" headings resolve both correctly (Revel, Taylor & Francis, Wiley Online Library, Sage).
- **Non-standard terms are kept as printed.** "Supports with Exceptions", "N/A", "Yes, author controlled" and lower-case variants were never mapped onto a template term.
- **The model does not invent.** No reviewer found a value with no basis in the document. Missing dates were left without an ISO date, and absent disclaimers were left absent, with the one Euna exception.
- **Non-ACR files are turned away.** The slide deck, the web page and the unreadable scan were each left at `parsing` with a stated reason.
- **References between criteria.** All 411 that reviewers checked match the printed lists.
- **Section statements where a heading carries a note.** They explain all 185 of Revel's unreported rows, 212 of Sage's 213 and all 214 of Taylor & Francis's.
- **Real departures that were caught.** Altered "Not Evaluated" definitions (5), reworded scope notes (4), and "Supports with Exceptions".

## Document by document

Severity is high, medium or low. The 12-character code after each name is the start of the file's hash, which names its graph file.

### Files that produced no report

| File | What it is | Outcome | Right outcome? |
|---|---|---|---|
| `Leader-Staff_Forum-Dec_2026.pdf` | A slide deck on an accessibility plan | 0 calls, left at `parsing`, model said why | Yes |
| `accessibility+-+jamovi.pdf` | A printed web page on accessibility features | 0 calls, left at `parsing`, model said why | Yes |
| `7.14.25_ENVI_VPAT_6.x_1.5.26.pdf` | A 10-page scan with no text layer | 0 calls, left at `parsing`, model said it could not read it | Correct refusal. The report is lost for want of OCR. |
| `Cheqroom+VPAT….pdf` | A 38-page International Edition 2.4Rev report | First turn cut at the output cap, 0 calls | No |
| `Wiley+Cochrane-VPAT-2026.docx` | An EN 301 549 Edition 2.5Rev report, 55,000 characters | First turn cut at the output cap, 0 calls | No |
| `Mentor Collective VPAT September 2025.pdf` | See its section | Cut after 300 calls | No |

### VZO (`7fa1f7b30fa8`)

A one-page "Accessibility Conformance and Remediation Form". It has vendor and product fields, one remediation row and a paragraph of additional information. It is not a VPAT.

1. **High. The report is `parsed` with zero claims and zero deviations.** In the graph it cannot be told from a document that says nothing.
2. **High. Its one substantive claim is lost:** "Current platform version (v5.5) meets WCAG 2.1 A & AA requirements". No function takes an overall conformance claim.
3. **Medium. The remediation row is lost:** an upgrade in progress, planned for Q3 2025, with WAVE and manual testing scheduled.

Went right: the front fields, the vendor, and the model declining to record scheduled testing as testing done.

### Pearson Revel (`3900f12beadb`)

A 30-page International Edition 2.5 report. WCAG cells give two answers, "Web: … / Mobile App: …". It lists 74 sample entries and six tested combinations. Eleven of its 17 headings carry a note and no rows.

| | Document | Graph |
|---|---|---|
| Rows | 140 | 140 |
| Views | 74 printed, 73 distinct | 73 |
| Template | International Edition, 2.5 | INT-2.5 declared and matched |
| Deviations | | 129 |
| Stage 02 | | 6 view mentions, 120 references, 11 statements, 417 carried claims, silent 0 |

1. **High. Carried claims contradict the document's own notes and rows.** 46 land on Chapter 10, which the document says is not applicable. 138 land on 12.1.2, 12.2.4 and 602.3, in chapters the document says were not reviewed. 88 land on 504.2 and 11.8.2, which have rows of their own saying the product is not an authoring tool.
2. **High. One section statement covers criteria its note does not speak to.** The Chapter 5 note is about closed functionality. The statement covers all 30 criteria under the heading, and ten of them are about other things (5.2 to 5.9). So "silent 0" is overstated by ten.
3. **High. Per-platform answers are one composite term.** 55 results hang on four terms such as "Web: Supports Mobile App: Partially Supports". The two `DigitalProduct` nodes link to no result and no view.
4. **Medium. Sixteen deviations are for the template's own text:** twelve heading cells and four "See …" cells.
5. **Medium. The span row "11.1.1.1 through 11.4.1.3" is kept with no criterion,** though it is the template's own row.
6. **Medium. The page 2 statement is not in the graph.** No function takes it.
7. **Low. "Revised Section 508 Report" was recorded as a reading note of kind `other`.** It is a part heading. "EN 301 549 Report" is in no node.
8. **Low. Scope statements in the Notes produce no item,** including that integrated learning tools are audited separately.
9. **Low. A sample entry printed twice is held once.** The document says 71 pages and components, prints 71, and the graph holds 70.

Went right: all 140 rows, remarks and pages. All 120 references match the printed lists. The six view mentions are correct.

### Gale In Context (`1d1e40a1a46f`)

An 18-page WCAG Edition 2.5Rev report for 12 named products, tested by Qualitest for Cengage. Eight rows give two answers, "Web: … / Electronic Docs: …". Its tested combinations are a grid.

| | Document | Graph |
|---|---|---|
| Rows | 32 + 24 | 56, all matched |
| Template | WCAG Edition, 2.5Rev | WCAG-2.5Rev declared and matched |
| Digital products | None; 2 component labels | 2 |
| Unreported | AAA stated as not included | 31, all silent |

1. **High. Per-component answers are composite terms, and the catalog's own "Web" and "Electronic Docs" components are not used.** The model recorded them as digital products. Eight partial answers for Electronic Docs are not counted under "Partially Supports".
2. **Medium. On 4.1.1, two lines of the criteria cell were recorded as the conformance level.** Two false deviations follow. This is the same error as in Cambridge Core.
3. **Medium. The compatibility grid is outside the recorded field, and its three configurations are composed.** The PDF text places the grid after the "Terms" heading. The test depth labels "Smoke QA" and "Full QA" have no slot.
4. **Medium. The 31 AAA criteria are silent although the standards table prints "Level AAA (No)".**
5. **Medium. Three "Not Applicable" answers say in their remarks that mobile testing "was not part of the current audit scope".** They read as plain not applicable, and no scope item was recorded.
6. **Low. Twelve named products are one string.**

Went right: all 56 rows, five of them split across pages, and the evaluator and commissioner were both found.

### Euromonitor Passport (`6b1ac2ebb490`)

A 6-page WCAG Edition 2.5Rev report. Its Notes field is an accessibility roadmap. Eleven conformance cells print "N/A".

| | Document | Graph |
|---|---|---|
| Rows | 32 + 24 | 56, all matched |
| Template | WCAG Edition, 2.5Rev | WCAG-2.5Rev declared and matched |
| Test configurations | One sentence | 5 |
| Unreported | AAA not listed | 31, all silent |

1. **Medium. The 31 AAA criteria are silent.** The standards table lists Level A and Level AA only.
2. **Medium. The tested combinations are composed and split.** "Windows 10/Chrome" is not printed, and three assistive technologies became configurations of their own.
3. **Low. The roadmap has no structured home.** It includes "the current platform is not fully WCAG 2.1 Level AA compliant" and a rebuild planned for late 2026.
4. **Low. "N/A" is kept apart from "Not Applicable",** with 11 deviations for one wording.

Went right: all 56 rows, and a standards row split across two pages was joined.

### Taylor & Francis eBooks (`d52ab5126d00`)

A 70-page International Edition 2.5 report for one website. The version line is the last sentence of the Notes field. It adds a custom "Visual summary of WCAG 2.2 compliance" grid on page 4. Its Section 508 and EN criteria cells add the vendor's paraphrase and a list of related WCAG criteria. Nine chapters have a note and no rows.

| | Document | Graph |
|---|---|---|
| Rows | 101 | 99 results, 2 not evaluated |
| Headings | 19 | 19, all linked |
| Template | International Edition, 2.5 | INT-2.5 declared, WCAG-2.5 matched |
| Deviations | | 70 |
| Stage 02 | | 153 references, 14 statements, 402 carried claims, silent 0 |

1. **High. Carried claims contradict the document's own scope.** The Table 1 note says results are "evaluated for the Website only. Electronic documents, Software, and Authoring Tool are not applicable." Chapters 5, 10 and 11 carry notes "Not applicable" or "Not evaluated". The graph still carries 221 claims into those chapters. Only the 48 into Chapter 9 match what the document says. The carried-claim rule consults neither heading notes nor section statements.
2. **High. 56 of 57 `criterion_cell_differs` deviations are false.** The document prints the full "Also applies to" lists. The model passed only the number and title as the criteria cell, and said so in its closing statement.
3. **High. The vendor's added text in 39 Section 508 and EN criteria cells is lost with no flag,** including its mapping from each functional performance criterion to WCAG criteria. `ReportedResult` has no property for the criteria cell.
4. **Medium. The best fit is WCAG-2.5 for a document with 45 Section 508 and EN rows.** Chapters answered by a note count as unanswered, which penalises the larger template. The declared template is right, so nothing downstream is affected here.
5. **Medium. Three conformance terms were created from a term plus a note in the same cell,** such as "Partially Supports / Notes: • 1,006 occurrences…". "Partially Supports" counts 39 where the document has 42.
6. **Medium. Nine `term_outside_template` deviations are for text the template itself prints:** "Heading cell – no response required" and "See WCAG 2.2 section". These rows are also counted as claims.
7. **Medium. "Not Evaluated" on two Level AA rows raises no deviation,** though the document's own definition limits the term to Level AAA. The EN criteria that depend on those two rows have no claim of any kind, and stage 02 still reports silent 0.
8. **Medium. The visual summary on page 4 is absent.** Its Level AA totals disagree with Table 2 (15 Supports against 14), and it uses two categories of its own, "Not supported" and "To be tested/confirmed".
9. **Medium. The EN Chapter 5 statement has the wrong kind.** The note is "Not applicable. Web requirements are evaluated in Chapter 9." and it was typed `refers_elsewhere`.
10. **Medium. Test configuration 1 is not verbatim.** It contains "..." and "(NVDA)", and pairs NVDA with a browser the document does not pair it with.
11. **Low. The standards table's third column, "Not included in report", is dropped.**
12. **Low. Audit date, scope and conformance target are printed and not recorded as items.**
13. **Low. Remediation dates ("by end of July 2027") and the "Issues on eReader:" blocks live only inside remark text.**

Went right: all 101 rows are on the right criterion in the right standard, with verbatim remarks. The duplicate chapter numbers of Section 508 and EN resolved correctly. All 214 criteria with no row are explained by heading notes.

### Cambridge Core (`1f36596ad3ed`)

An 11-page WCAG Edition 2.5 report with a cover page. It has Level A and Level AA tables and no Level AAA table.

| | Document | Graph |
|---|---|---|
| Rows | 32 + 24 | 56, all matched |
| Template | WCAG Edition, 2.5 | WCAG-2.5 declared and matched |
| Deviations | | 4 |
| Unreported | 31 AAA, stated as not included | 31, all silent |

1. **High. On 4.1.1, two lines of the criteria cell were recorded as the conformance level.** The graph's term is "WCAG 2.0 and 2.1 – Always answer 'Supports' WCAG 2.2 (obsolete and removed) - Does not apply Supports". Two false deviations follow, and "Supports" counts 45 where the document has 46.
2. **Medium. The 31 AAA criteria are silent although each standards row prints "Level AAA (No)".** Stage 02 takes statements only from notes under a heading, and this document has no AAA heading.
3. **Low. The `term_wording` deviation is not linked to its row.**
4. **Low. Three screen readers named with no browser became three test configurations.**
5. **Low. The cover page is not recorded.**

Went right: all 56 rows, the template, the front page, the standards rows and the five definitions.

### Sage Reference (`d163476bd437`)

A 40-page International Edition 2.5Rev report written by Tech for All for Sage, with a cover page, a table of contents and an Executive Summary. It lists 28 tested pages with URLs and four downloaded documents. Eight headings carry a "Notes: Table removed…" sentence in place of a table. Every WCAG conformance cell is prefixed "Web:".

| | Document | Graph |
|---|---|---|
| Rows | 104 | 104, all matched |
| Headings | 17 | 17 |
| Template | International Edition, 2.5Rev | INT-2.5Rev declared, WCAG-2.5Rev matched |
| Views | 28 pages, 4 documents | 0 |
| Deviations | 1 real | 121 |
| Stage 02 | | 8 statements covering 212, 408 carried claims, silent 1 |

1. **High. The 28 tested pages and the downloads table are missing, and the report is marked `parsed`.** The model's closing statement says it skipped them, and it still called `finish_reading`. The graph now reads as a document that lists no views.
2. **High. The Evaluation Methods text is summarised with placeholders:** "Pages tested: (table of 28 pages with titles, URLs and notes)". The document prints no such words.
3. **High. All 55 `criterion_cell_differs` deviations are false.** The model passed only the title line. The document's cells match the template line for line.
4. **High. The "Web:" prefix became part of the conformance term.** Five new terms were created ("Web: Supports" 25, "Web: Partially Supports" 14 and so on) with 55 deviations. The catalog has a `Component` named Web and the schema has `FOR_COMPONENT`, and no write function takes a component. The one real departure, "Web: Support" on 2.4.5, is one of 55 that look alike.
5. **Medium. Eleven deviations are for the template's own instruction text,** and the seven heading-cell rows are counted as claims.
6. **Medium. 179 carried claims land on Chapter 5 and Clause 11,** which the document says were removed as not applying to a website.
7. **Medium. Page numbers mix two systems.** Most follow the printed footer, which is three less than the page marker. One field follows the marker.
8. **Medium. Evaluator and commissioner are not recorded,** though the cover prints "Prepared By: Tech for All, Inc." and "Presented to: SAGE Publishing".
9. **Medium. The cover and Executive Summary have no slot.** Lost: the overall claim "the website tested Partially Supports the accessibility standards", the revision "Rev 1.2", and a second template line that says 2.5 where the inner page says 2.5Rev.
10. **Low. `PrintedSection.layout` is empty on every section in every graph,** because no function sets it.

Went right: all 104 rows under the right heading, remarks joined across page breaks, and the 8 statements match the 8 "Table removed" notes. The 1 silent criterion, 4.1.1, is truly omitted.

### Euna Budget Pro (`ab2dd044fbbf`)

An 11-page report written by Accessible Web. It prints "Web Content Accessibility Guidelines (WCAG) Edition" and version 2.5. Its Notes field holds a scope paragraph and a list of 20 in-scope templates. Its standards section is one line, "WCAG 2.2, Level AA".

| | Document | Graph |
|---|---|---|
| Rows | 31 + 24 | 55, all matched |
| Template | WCAG Edition, 2.5, worded differently | None declared, WCAG-2.5 matched |
| Views | 20 | 0 |
| Unreported | 1 real (4.1.1) | 32, all silent |

1. **High. No template is declared although edition and version are printed.** The bracket in "(WCAG) Edition" breaks the name match.
2. **High. The 20 in-scope templates are not recorded as a sample.** The list sits under "Notes", and the prompt says page lists are found under Evaluation Methods.
3. **Medium. A marketing paragraph about the evaluator is stored as the legal disclaimer.** The document prints no disclaimer.
4. **Medium. The test configuration "Primary - Windows 11 / Chrome 146 / NVDA for PC" is assembled from three separate lists.** The document never says they were used together.
5. **Medium. "WCAG 2.2, Level AA" was read as WCAG 2.2 and the printed wording discarded.** It is the document's only standards-level statement that AAA is out of scope.
6. **Low. Scope statements in Notes are not items,** including that a specially configured version was built for the audit.

Went right: all 55 rows, and the one deviation is real.

### AppFolio, "Copy of VPAT WGAC Table" (`22801032cc66`)

A 6-page spreadsheet export of one sheet: the WCAG Level A table. It has no front page, no template line and no headings. Each of its 32 criteria has five component rows (Web, Electronic Docs, Software, Closed, Authoring Tool), each with its own term and remark.

| | Document | Graph |
|---|---|---|
| Criteria | 32 | 27 results, 5 not evaluated |
| Component cells | 160 | 32, the Web cell of each |
| Digital products | None named | 5 |

1. **High. Four of the five component answers per criterion are missing: 124 cells.** The model said it left them out because they would be filed as repeats, and still called `finish_reading`. A criterion can hold one result, and a second answer can only go in as an unmatched row.
2. **High. The Web answer stands as the answer for the whole criterion.** 2.1.1 is "not evaluated" in the graph while the document answers "Not Applicable" for Electronic Docs.
3. **High. The five template component labels were recorded as digital products.** They are the catalog's five `Component` nodes. The prompt's wording about "two answers in one conformance cell" led there.
4. **Medium. The best fit is WCAG-2.4Rev though the document prints "(Level A 2.2 only)" rows.** The two scores were 0.375 and 0.368.
5. **Medium. "Silent 48" describes a one-table export as a full report.**
6. **Medium. The product name comes from inside a remark.** Stage 00 took "AppFolio Property Manager (APM) and Investment Manager (IM)" from a Software cell that stage 01 did not record.

Went right: all 32 Web answers are verbatim, and "Not Evaluated" at Level A was kept as printed.

### Wiley Online Library (`2e53c47d71aa`)

A 37-page report prepared by TetraLogical for Wiley, dated October 2025. It prints "(Based on VPAT® Version 2.5)" and no edition name, and its content is the International edition. Its front page is a two-column table. It has custom sections: Summary, Scope (12 areas covered, 4 excluded), Recommendations for users, About Wiley and About the Vendor.

| | Document | Graph |
|---|---|---|
| Rows | 76 | 76, all matched |
| Headings | 19 | 19 |
| Template | Version 2.5, no edition | None declared, WCAG-2.5 matched |
| Test configurations | 0 stated; 4 browsers and 3 assistive technologies listed apart | 7, each a single part |
| Stage 02 | Coverage note and "Also applies to" lists in every WCAG row | 136 references, 12 statements, 0 carried claims |

1. **High. The best fit is WCAG-2.5 for an International edition report.** Seventeen of 19 headings are outside WCAG, and 20 of its claims fall outside the matched template. The score favours the smallest template whenever chapters are answered by a note.
2. **High. Zero carried claims and "silent 0" are artefacts of that match.** The document prints the coverage note and the lists, and nothing is carried, because the matched template prints no such lines. The 230 criteria the International edition asks for in the Section 508 and EN chapters are never measured. Eleven of the 12 section statements cover 0 criteria.
3. **Medium. No template is declared,** so all 76 claims have no standing, and no deviation records the missing edition line.
4. **Medium. The document's own "Also applies to" lists are not in the graph.** Departures inside them are invisible, such as 3.2.6 printing "EN 301 549 Criteria – Does not apply".
5. **Medium. The scope text is reworded.** The item reads "…Excluded: Marketing and resource pages; External sites…", and the word "Excluded:" and the semicolon list are the model's. The Scope section's descriptions are nowhere in the graph.
6. **Medium. The 12 covered areas were not recorded as a sample,** though the functions exist. Remarks name those areas and cannot be linked.
7. **Medium. "Chapter 9: Web. See the WCAG 2.x Report section." is lost,** because that heading's text has no "Notes:" label and the function stores only text after the label.
8. **Medium. Seven configurations are single parts.** The three combinations the document does print, under "Recommendations for users", have no function.
9. **Low. The legal disclaimer is cut before its last paragraph,** which marks the document confidential.
10. **Low. The document calls TetraLogical "the Vendor".** The graph's vendor is Wiley. The About sections and the footnote are not recorded.
11. **Low. The title absorbed the version line.**

Went right: all 76 rows, the Section 508 and EN functional rows in the right standards, and all 136 references.

### Kudoboard (`ca5d0356a284`)

A 17-page report written by accessiBe for a test site. It prints no template line. Its standards table includes Revised Section 508, and its coverage sentence and headings say the tables also apply to Section 508. It has Level A and AA tables only.

| | Document | Graph |
|---|---|---|
| Rows | 30 + 20 | 50, all matched |
| Template | None printed | None declared, WCAG-2.4Rev matched |
| Deviations | | 38, one cause |
| Unreported | AAA excluded by the standards table | 28, all silent |

1. **High. The Section 508 claim leads nowhere.** It is stated three ways, and the coverage note has no outgoing link, no category is extended and nothing is carried. The coverage rule needs chapter names in the note, and this document prints only the note's first line.
2. **High. The absence of every Section 508 chapter is not visible,** because the best fit is a WCAG template.
3. **Medium. The 28 AAA criteria are silent although the standards table says "Level A, Level AA".**
4. **Medium. WCAG-2.4 and WCAG-2.4Rev fit equally, and the tie is broken by string order without saying so.** Cells were meanwhile compared against a third template, WCAG-2.5Rev.
5. **Medium. "Description" was recorded as the product description.** It reads "The testing process was carried out in compliance with the WCAG 2.1 AA guidelines. The product was found to be overall partially supportive." That is a conformance target and an overall verdict.
6. **Low. 38 deviations, all for a missing "(Level A)".**
7. **Low. The running header "Date: 12/12/2022" is nowhere in the graph.**
8. **Low. Twelve page names recur in remarks and have no nodes.**

Went right: all 50 rows, including numbered lists split over three pages.

### Kahoot!, "ACR-latest" (`8b179877e8d6` and `7a34ea9d9f8e`)

A 10-page WCAG Edition 2.5 report covering two named things, "Kahoot! Website" and "Kahoot! Game Experience for Participants". The two files differ in bytes and have identical text, so they ran as two separate analyses.

| | Document | First graph | Second graph |
|---|---|---|---|
| Rows | 31 + 24 | 55 | 55 |
| Template | WCAG Edition, 2.5 | WCAG-2.5 | WCAG-2.5 |
| Evaluation items | | 5 | 4 |
| Calls | | 82 | 81 |
| Unreported | 1 real (4.1.1) | 32 | 32 |

1. **Medium. The reading of the evaluation section is not repeatable.** Everything else in the two graphs is identical, including all 55 results. The differences are a `scope` item present in one and absent in the other, and "Color contrast" typed `tool` in one and `method` in the other. A score built on evaluation coverage would differ between two runs of the same text.
2. **Medium. The one real gap, 4.1.1, is buried among 31 AAA criteria** that the document says are not included.
3. **Low. Two named products, one `DigitalProduct` with no text.** The remarks separate them ("in the game", "on the Price plan – Student screen").
4. **Low. The same file content under two names gives two graphs,** because identity is the hash of the bytes.

Went right: all 55 rows in both runs, and the one deviation is real.

### Mentor Collective, September 2025 (`056dbfe61e64`)

A 46-page third-party audit laid out like the International edition. The auditor is never named, and no VPAT version is printed. Headings carry a section number in front, such as "04.2 Chapter 4: Hardware". It has 346 rows, including all 77 hardware rows and the EN chapters written out in full.

**The run did not finish.** The model made 300 calls in six turns, and the seventh turn was cut by the output cap. The report is at `parsing` and stage 02 was skipped.

| | Document | Graph |
|---|---|---|
| Rows | 346 | 252 (pages 10 to 31) |
| Headings | 16 | 9, of which 2 linked to a category |
| EN Chapters 7 to 13 | 7 headings, 94 rows | 0 |
| Deviations | | 107 |

1. **High. Seven headings and 94 rows are absent.** The document needs about 365 calls.
2. **High. Seven of the nine recorded headings link to no category,** so 196 of 252 results have no placement. The heading matcher expects the heading to start with "Table", "Chapter", "Clause" or "Section", and this document puts "04.2 " first.
3. **High. 47 deviations and 8 terms are for text the template itself prints:** "Heading cell – no response required", "Reserved for future", "See 5.2 through 13". The catalog already holds that text as each row's `instruction`, and the claim check does not read it.
4. **Medium. 1.2.3 is recorded as "Supports Supports".** A stray word in the criteria column was read into the conformance cell, because the extracted text has no column positions.
5. **Medium. A lost dash made a second term.** The PDF text reads "Heading cell  no response required" on some pages, so the graph has two heading-cell terms with 30 and 9 results.
6. **Medium. The test environment lists are partly recorded.** Four browsers are listed and there are 0 user agents. Two configuration texts are reworded.
7. **Medium. "Client: Mentor Collective" and the URL are not recorded.** The URL is the only product identifier, because the product name field is blank.
8. **Medium. 51 of 57 cell deviations are for a missing "(Level A)".** The five real wording differences are lost among them.
9. **Low. Every claim already carries `no_template_declared`** before any decision exists. It is the default written with the claim.

Went right: all 252 recorded rows are on the right criterion in the right standard, in order, with none recorded twice.

### Mentor Collective, 2019 (`4ff9460861b9`)

A vendor-filled ITI template with the instructions left in: pages 1 to 10 are the template's own guidance. It prints "Revised Section 508 Edition, Version 2.3, December 2018" twice. Its title is still "[Company] Accessibility Conformance Report". Every WCAG cell prints four sub-answers, and only "Web:" is filled. Chapter 4 prints all 77 hardware rows with empty cells under a note that the section does not apply.

| | Document | Graph |
|---|---|---|
| Rows | 187 | 187, all matched |
| Rows with an empty conformance cell | 55 | 55 results with no claim |
| Template | 508 Edition, 2.3 | None declared, 508-2.5Rev matched |
| Deviations | | 106 |

1. **High. Nothing is declared although the edition and version are printed twice.** Version 2.3 is not in the catalog, which starts at 2.4. "Declared a template the catalog does not hold" and "declared nothing" give the same value.
2. **High. All 61 WCAG results hang on "Web: …" terms.** There are seven of them, including "Web: n/a", "Web: Partially supports." and "Web:Partially supports". The graph counts "Supports" 28 times where the document prints it 61 times.
3. **High. 55 blank rows count as answered.** Unreported is 0 and silent is 0. The counts test for a result, not for a claim. 602.4 has no answer and no note that excuses it.
4. **Medium. The best fit is a four-way tie settled by sort order.** All four Section 508 templates fit 153 of 153, and the newest wins for a 2019 document.
5. **Medium. The Chapter 4 statement covers 0 criteria.** Stage 02 covers only criteria with no row, and this document prints every row with an empty cell.
6. **Medium. The coverage note links to nothing.** It names chapters and criterion numbers without printing "Revised Section 508", and the rule cuts the note at the standard's name.
7. **Medium. One standards row was split in two,** and its second line became an `unlisted_standard` deviation.
8. **Medium. Ten pages of retained template instructions leave no trace,** including the instruction to remove them before publishing.
9. **Low. The Level AAA table is filled in although the standards table says "Level AAA (No)".** Nothing connects the two.
10. **Low. Placeholder text is stored as the vendor's own:** the title and "Include your company legal disclaimer here, if needed."

Went right: all 187 rows, blank cells kept blank, and the printed wording kept on each claim.

**The same product, six years apart.** The graphs let someone compare 164 shared criteria by catalog id, with remarks side by side, and compare what each report disclosed about its evaluation (one item in 2019, twelve tools in 2025). They do not let someone compare conformance by term, because 2019's claims hang on "Web: …" terms. Nothing in either graph says the two reports are about the same product: 2019 has a product name and no vendor, and 2025 has a vendor and no product name.

### Articulate Studio Section 508 VPAT (`7e38f1bbe382`)

A browser print of a support article that holds a VPAT 1.x report against the original Section 508 standards (36 CFR 1194). It prints no edition or version line. It has an 8-row Summary Table and five detail tables of lettered provisions, 42 in all. Its terms are "Yes", "Yes, author controlled", "Yes, with exceptions", "No" and "Not applicable".

| | Document | Graph |
|---|---|---|
| Provisions | 42 | 42 rows, none matched to a criterion |
| Summary Table rows | 8, three columns | 8 `unlisted_standard` deviations, two columns |
| Headings | 5 | 5, none linked to a category |
| Deviations | | 87 |
| Stage 02 | | Nothing found |

1. **High. No row has an identity.** The catalog has no original Section 508. Each row is a result with only a page and a remark. The provision text sits on the paired `unmatched_row` deviation, and the letter and section number are not properties. "1194.22(a)" can only be rebuilt by parsing two text fields.
2. **High. The Summary Table's Compliance column is dropped.** "Section 1194.21 … Applicable / Supports with exceptions" is stored as "… | Applicable". These are the document's five section-level conformance claims. `record_standard` takes one text value.
3. **Medium. Three sections answered "Not applicable" at section level leave no trace** beyond a deviation (1194.23, 1194.25, 1194.26).
4. **Medium. The absence counts read as a clean report.** Unreported 0 and silent 0, because no template could be fitted to a document whose content is all outside the catalog.
5. **Medium. The paragraph that explains how to read the tables is not recorded,** though `record_reading_note` exists. The same paragraph scopes the claims to published output, not the authoring tool.
6. **Medium. "This article applies to: Studio 360 Studio 13" and "Article Last Updated Jan 16, 2026" are not recorded.**
7. **Medium. 87 deviations for one fact.** `term_outside_template` writes one node per row and `term_wording` writes one node with a count.
8. **Low. `labels_found` lists "Name of Product/Version" for a document that prints "Name of product:".**
9. **Low. The vendor has no name,** and nothing marks the source as a printed web page.

Went right: all 42 rows are verbatim with the right heading and page, and the non-standard terms were kept as printed.

### CALIPSO, "VPAT Essential Functions" (`1f31bb2e35c5`)

Two unrelated documents in one file. Pages 1 to 6 are a third-party audit summary by WebAIM dated 3 September 2020, with a 13-row table at WCAG guideline level and a 49-row table at success criterion level. Pages 7 and 8 are a graduate student "Essential Functions" policy.

| | Document | Graph |
|---|---|---|
| Success criterion rows | 49 | 49, all matched |
| Guideline rows | 13 | 13, none matched |
| Deviations | | 65 |
| Unreported | 1 real (1.1.1) | 29 |

1. **High. The evaluator is recorded as the vendor.** The graph has `Vendor {name: "webaim.org"}` and no evaluator item. The document is "prepared for CALIPSO by" WebAIM.
2. **High. The one missing A/AA criterion is hidden among 28 AAA criteria.** There is no 1.1.1 row. Unreported and silent are both 29. The document says it was "evaluated against WCAG 2.1 AA", and that is recorded as an item but not used to measure absence.
3. **Medium. The 13 guideline-level rows have no identity.** The catalog has no WCAG guideline level. These rows disagree with the criterion rows in three places (1.3 against 1.3.1, 2.4 against 2.4.3, 1.4 against 1.4.3), and the graph cannot show it.
4. **Medium. Pages 7 and 8 are a different document and nothing in the graph says so.**
5. **Medium. 49 `criterion_cell_differs` deviations, of which 3 are real.** The other 46 differ only by a missing "(Level A)". The comparison text comes from WCAG-2.5Rev, while the best fit is WCAG-2.4Rev and the document is from 2020.
6. **Low. Test configuration text is composed.** "NVDA screen reader on Chrome in Windows 10" is not a string the document prints.
7. **Low. The executive summary's findings are not recorded.**
8. **Low. `placement` is empty on all 49 claims,** because one table spans Levels A and AA.

Went right: all 49 criteria are right and verbatim, and the model left the unrelated pages out.

### Statista accessibility statement (`fd323b3e3faa`)

A hybrid. Sections 1 to 3 are an EU-style accessibility statement. Sections 4 to 8 are VPAT front matter and a WCAG 2.2 report with 31 Level A and 24 Level AA rows. Section 9 is a roadmap giving a fix quarter for each of 32 sampled pages. It has no edition or version line and no AAA table.

| | Document | Graph |
|---|---|---|
| Rows | 55 | 55, all matched |
| Views | 32 | 32 |
| Test configurations | 4 pairs, plus 3 assistive technologies listed apart | 7 |
| Roadmap entries | 32 | 0 |
| Unreported | 1 real (3.3.7) | 32 |

1. **High. No remark is linked to a sampled page, though about half name one.** "On market insights hub page, some images have no text alternatives." Stage 02 matches a view only when it is in quotation marks.
2. **High. The accessibility statement half is absent.** Not recorded: the feedback contact, the scope, "This website is partially compliant with EN 301 549 and WCAG 2.2 Level AA", the preparation and review dates, the limitations and alternatives, the compatibility statement, the roadmap and the document version. For contact and scope a function exists and the model said none did.
3. **High. The one missing A/AA criterion (3.3.7) is hidden among 31 AAA criteria.** The model's closing statement explains all 32 as out of scope, which is wrong for 3.3.7.
4. **Medium. The standards row loses "Level A and AA".** It was printed as one sentence and read as WCAG 2.2 with nothing kept of the scope.
5. **Medium. Three assistive technologies became test configurations of their own,** so the graph shows 7 combinations where the document states 4, and shows the 4 as tested without assistive technology.
6. **Low. The title is the running header.** The full title, the only place the document calls itself a VPAT, is not in the graph.
7. **Low. The product description holds one of three paragraphs.**

Went right: all 55 rows are right, long remarks are whole across page breaks, and the altered "Not Evaluated" definition was caught.

### Doody's Core Titles (`da603cf31d15`)

A 20-page WCAG Edition 2.5Rev report. All three tables are answered, including Level AAA.

| | Document | Graph |
|---|---|---|
| Rows | 32 + 24 + 31 | 87, all matched |
| Template | WCAG Edition, 2.5Rev | WCAG-2.5Rev declared and matched |
| Deviations | | 2, both capitalisation |

1. **Medium. A stated limitation is not an item.** "Automated testing tools and assistive technology testing have not yet been fully applied." Tools and configurations read as not stated, when the document states it outright.
2. **Medium. Scope and sample statements are not recorded.** "Testing focused on core user flows including quick search, advanced search…", and the Stripe exclusion inside the 3.3.4 remark.
3. **Low. The standards cells were joined with commas the document does not print,** and the removed Yes/No choice leaves no mark.
4. **Low. The title drops its first line,** and stage 00 changed the apostrophe in the product name.

Went right: every row, including 13 remarks split across pages.

### New York Times, NYT News for Android (`f7c38c2d63c2`)

A 19-page report written by Deque for a native Android app. It prints version 2.5 and no edition line. Product description and contact are "TBD". It lists 20 screens and 3 components as its sample. Table 3 has one note and no rows.

| | Document | Graph |
|---|---|---|
| Rows | 31 + 24 | 55, all matched |
| Views | 20 screens, 3 components | 23, with kinds |
| Remarks that name sampled views | 19, about 75 mentions | 0 linked |
| Deviations | | 0 |

1. **High. No remark is linked to a view.** The remarks end "This occurs on the following screen(s): A; B." with no quotation marks.
2. **Medium. The AAA note is typed `not_applicable`.** It reads "Not Applicable. Website was not audited for WCAG 2.2 AAA conformance." The 31 AAA criteria now read as not applying to the product.
3. **Medium. Each remark holds several separate defects, each with its own screens, and they are one text value.**
4. **Medium. The test configuration text is composed** from two sentences, and "latest version" is not stored as the version.
5. **Low. Placeholders are stored as values:** "TBD", and the template's own "Include your company legal disclaimer here, if needed."
6. **Low. Zero deviations on a document that omits 4.1.1, rewords the scope note and prints no edition line.** The template-relative checks run only when a template is declared.
7. **Low. Nothing records that the product is a native Android app.**

Went right: all rows, the evaluator and the test dates found in the Notes, and the Table 3 note that let stage 02 cover the AAA criteria.

### Avant Assessment, STAMP Tests (`efb91b9394a9`)

A 9-page WCAG report on 2.4Rev. Its footers run "Page 10 of 18" to "Page 18 of 18", so the file is the second half of a longer document. Table 3 prints 28 rows as "Not evaluated".

| | Document | Graph |
|---|---|---|
| Rows | 30 + 20 + 28 | 50 results, 28 not evaluated |
| Template | "WCAG 2.x Edition", 2.4Rev | None declared, WCAG-2.4Rev matched |

1. **High. The template is not declared although the document names it.** The matcher needs "WCAG Edition" whole, and the document prints "WCAG 2.x Edition".
2. **Medium. The file is a fragment and nothing records that.** The absence rule is applied to half a document.
3. **Medium. "This report does not cover the administrative back end environment" is not a scope item.**
4. **Low. The disclaimer cites "VPAT® 2.4 Revised 508, EN 301 549" and "© 2023" on a WCAG report dated June 2025.** Kept as text only.
5. **Low. Three of four deviations are capitalisation,** covering 49 rows.

Went right: all 78 rows, and "Supports with Exceptions" kept as printed.

