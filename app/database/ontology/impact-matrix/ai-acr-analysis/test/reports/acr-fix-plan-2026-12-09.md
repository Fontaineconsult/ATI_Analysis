# Plan: fixing what the 26-ACR run found

Date: 2026-12-09. Source: `acr-run-report-2026-12-09.md` in this folder. Schema: 0.17.0, which is ahead of the code in its labels and property names. See step 1A. Issue codes such as A1 and D2 refer to that report.

## How to use this plan

The steps are in the order they should be done. Each step depends only on steps before it. A step lists what to change, where, what you need to decide first, and which documents prove it worked.

The order follows three rules:

1. **Make failures visible before fixing anything else.** A fix cannot be judged while runs fail without saying so.
2. **Fix what is recorded before fixing what is concluded from it.** Stage 02 and the counts rest on stage 01's output.
3. **Leave the largest change, how the document is read, until the smaller fixes have shown what is still wrong.**

Paths are relative to `ai-acr-analysis/` unless they start with `neo4j/` or `app/`.

## Step 0. Keep a baseline

**Why first.** Every later step is checked by rerunning documents and comparing with today's numbers.

- Keep the per-document table in the run report as the baseline.
- Keep the 26 graph files of this run somewhere outside `rl_files/`, because a rerun needs that folder empty for each file.
- Write down the batch procedure: call `stage_controller.run(path)` for each unique file, three at a time. Do not use `python stage_controller.py run`, because `__main__` runs a hard-coded Revel path first.
- Choose a small test set for quick checks, so that most steps need 5 or 6 runs and not 26.

| Purpose | Document |
|---|---|
| Plain WCAG report | Cambridge Core |
| International edition, per-platform answers, sample list | Pearson Revel |
| Component prefix, removed tables, skipped sample | Sage Reference |
| Unrecognised edition line, sample under Notes | Euna Budget Pro |
| Long document that hits the cap | Mentor Collective 2025 |
| Out of catalog | Articulate Studio |
| Five component rows per criterion | AppFolio spreadsheet |
| Views named without quotation marks | NYT News |

**Decide:** whether a batch runner should become part of the project, since the run report was made with one-off commands.

## Step 1. Stop runs from failing silently

Issues A1, A2, A4, A5.

1. **Check the stop reason.** `01_extract/extract.py` returns the model's stop reason and nothing acts on it. A stop on `max_tokens` should fail the stage, and `stage_controller.run` should publish it as failed.
2. **Remove the cause of the cut.** `MAX_TOKENS = 16000` in `app/claude_controller/config.py` caps one model turn. Two options that do not conflict:
   - Raise the cap for the tool-calling path, or let `ai_controller.run_functions` pass its own.
   - Tell the model in `extract.prompt.md` to make a bounded number of calls in one turn.
3. **Let a cut run continue.** A report at `parsing` with calls already recorded should be resumable. The write functions already refuse repeats, so a second pass over the same document is safe.
4. **Check completeness before `finish_reading` is accepted.** Compare what was recorded with what the text holds. A first version can be simple:
   - Count lines in the document text that start with a criterion number, and compare with the number of results.
   - Refuse `finish_reading` with a sentence that names the gap, and let the model either record the rest or state that it could not.
5. **Record what the model says it left out.** Its closing statement lists omissions today and nothing reads it. Give it a function, such as `record_not_recorded(what, why, page)`, and have the prompt require a call for each thing it skips.
6. **Say when a file has no text.** Stage 00 already sees that the opening text is empty. It should record that on the report, so a scan is distinguishable from a refusal.
7. **Detect the same text under different bytes.** Store a hash of the extracted text on the report beside the file hash.
8. **Read the error results of the tool loop.** Added 2026-12-10. This is not in the run report. It was found by reading the SDK's loop code. Three kinds of request never reach a write function:
   - a request that names a function the model was not given;
   - a request whose inputs fail the function's type hints;
   - a request whose write function raises an exception.

   The SDK answers each with an error result, which the model reads on its next turn. The run carries on. The wrapper in `01_extract/extract.py` never runs for the first two, so no `Call` node is written and nothing is printed. A run can lose calls this way and still end as `parsed`.
   - Count the error results when the loop ends, and keep each one's function name and error text.
   - Record the count on the `Run` node, so `runs.cypher` shows it.
   - Treat a run with error results as a run with gaps, unless a later call for the same item succeeded.
   - Consider sending the tool definitions in strict mode, which removes the second kind at the source.

   **Where:** `app/claude_controller/tools.py` returns only the last message of the loop. The stage needs the whole conversation, or the error results taken from it. `ai_controller.run_functions` then passes them on to `extract()`.

   **Schema:** `Run` has no property for an error count.

**Decide:** whether a report with recorded omissions may still become `parsed`, or needs a third status such as `parsed_with_gaps`.

**Proves it:** Cheqroom, Wiley Cochrane and Mentor Collective 2025 either finish or fail loudly. Sage cannot reach `parsed` without its 28 pages or a recorded omission. A write function made to raise on purpose shows as an error count on its run, and the report does not reach `parsed`.

## Step 1A. Bring the code and the stub to schema 0.17.0

Added 2026-12-09, after the vocabulary review. `neo4j/schema.json` is at 0.16.0 and holds the vocabulary agreed from the run. The code, the stub and the 26 graph files are still on 0.15.0 names.

**Do not rebuild the stub before this step is done.** A stub built from 0.16.0 requires properties the write functions do not set yet, and stage 01 would fail on it.

**One effect was live on 2026-12-09 and is now closed.** The write functions read their value lists from the schema. `record_evaluation_item` refused the kind `scope` while its own text and the prompt still said `scope`. The function text and the prompt now come from the schema too.

### Done on 2026-12-10: the schema defines every term

The schema is now at 0.17.0. The change from 0.16.0 is prompt text, added in the slot the ontology spec gives for user data (`extensions.custom.prompt`). No value list changed.

- `terms.py` is the one place the stages read a value list from. A write function checks a value against the schema's list, and its tool definition carries the list.
- What the model is told about each value is kept in the schema beside the list. A prompt file and a docstring name a list with a key such as `{{bullets SectionStatement.kind}}`, and the key is filled in from the schema.
- A value the code names is looked up with `terms.value`. A value the schema no longer holds stops the stage when its file is loaded.
- `test/test_terms.py` fails when a key does not resolve, a value has no prompt text, or a file holds its own copy of a list.

This carried out two rows of the renames table below: the statement kind `out_of_review_scope` and the item kinds `scope_included` and `scope_excluded`. Both changed what the model is sent, and neither has been run against a document yet.

Three things the model is now told that it was not told before:

- `EvaluationItem.found_in` has 12 values with a line on each. The docstring listed 5.
- `View.kind` has a line on each of its 9 values, including `area` and `page_template`.
- Stage 02 may answer `not_included` and `table_removed` for a heading's note.

### Found and fixed on 2026-12-10: the database refused the schema

`db.ontology.set` refuses a property description over 1,024 characters. Two were over: `EvaluationItem.kind` at 1,155 and `Deviation.kind` at 1,872. Both were over in 0.16.0, so the stub could not have been rebuilt from it.

Each was long because it described every value in one string. The text for each value now sits in a map, `extensions.custom.value_descriptions`, word for word, and the description is one or two sentences. `terms.described` reads the map. `db.ontology.set` accepts 0.17.0 on a copy of the stub.

Two checks in `test/test_terms.py` guard this: no description is over the limit, and a map has one entry for each value of its list, in the list's order.

The other value lists still describe their values inside the description. None is over the limit.

### Renames to carry through

| Was | Is now | Where it is used |
|---|---|---|
| `Edition` (label) | `Template` | `neo4j/build_stub.py`, `01_extract/writes.py`, most files in `cypher_queries/` |
| `DECLARES_EDITION`, `MATCHES_EDITION` | `DECLARES_TEMPLATE`, `MATCHES_TEMPLATE` | `writes.py`, `cypher_queries/`, `test/format_acr.py` |
| `Vendor` (label) | `ProductOwner` | `build_stub.py`, `neo4j/acr_graph.py`, `writes.py`, three queries |
| `Report.parse_status` | `Report.read_status` | `acr_graph.py`, `writes.py`, `02_expand/expand_writes.py`, `stage_controller.py`, queries |
| `ReportedResult.reported_text` | `remarks_text` | `writes.py`, `cypher_queries/`, `02_expand/expand.py` |
| Statement kind `not_reviewed` | `out_of_review_scope` | Done 2026-12-10. The list comes from the schema. |
| Item kind `scope` | `scope_included`, `scope_excluded` | Done 2026-12-10. The list comes from the schema. |

### New vocabulary and the step that uses it

| In the schema | Used in |
|---|---|
| `read_status` values `failed`, `unreadable`, `not_an_acr`, `parsed_with_gaps` | Step 1 |
| Deviation kinds `instruction_not_followed`, `term_outside_allowed_level` | Step 2 |
| `ReportedResult.criteria_cell_text`; deviation kinds `standards_cell_differs`, `placeholder_unfilled` | Step 3 |
| `ConformanceTerm.family` | Step 4 |
| `standing` value `template_not_in_catalog`; `placement` values `heading_spans_categories`, `no_heading` | Step 5 |
| Statement kinds `not_included`, `table_removed`; deviation kinds `row_omitted`, `section_omitted` | Step 6 |
| `EvaluationItem.method_type` and `tool_name`; `TestConfiguration.relation`; `AssistiveTechnology.category`; `UserAgent.kind`; the `Evaluator` node; the new `found_in` values | Step 8 |
| View kinds `area`, `page_template`; the `RemarkPart` node | Steps 8 and 9 |
| `Report.document_kind` and `authorship`; the `Inconsistency` node; deviation kind `template_instructions_retained`; the `Section 508 (1998)` family and the `section` and `guideline` category kinds | Step 10 |
| `basis` value `stated` | Any step that writes a basis |

### Done on 2026-12-10: renames, required properties, stub rebuilt

1. The renames in the table above are made in `01_extract/writes.py`, `02_expand/`, `cypher_queries/`, `neo4j/acr_graph.py` and `neo4j/build_stub.py`. The row functions' argument `reported_text` is now `remarks_text`, so the model sees the new name.
2. `build_stub.py` sets `ConformanceTerm.family` to `template` on the five template terms. `_claim` sets it on a term the document adds, by a rule that reads letters only: `variant` for a template term in other punctuation and for "N/A", `legacy` for a VPAT 1.x term, `vendor_own` for the rest. A reworded template term such as "Supported" is `vendor_own` under this rule.
3. `record_test_configuration` takes `relation`, with `tested_with` as its default. The schema holds prompt text for the four values.
4. The stub is rebuilt from 0.17.0: 466 constraints, 16 templates. Its node and relationship counts equal the old stub's.

Not renamed: `neo4j/acr_checks.py`, `neo4j/read_acr_pdf.py` and `neo4j/load_acr.py`, which the stages do not run. The READMEs still use the old names in places.

One run on the new stub, Euromonitor Passport, against its baseline row:

| | Baseline 2026-12-09 | 2026-12-10 |
|---|---|---|
| Status, declared, best fit | parsed, WCAG-2.5Rev, WCAG-2.5Rev | Same |
| Calls in stage 01 | 86 | 84 |
| Results | 56 | 56 |
| Unreported, silent | 31, 31 | 31, 31 |
| Deviations | 12 | 12 |
| Test configurations | 5 | 3 |
| Evaluation items | 3 | 3 |
| Views, carried claims | 0, 0 | 0, 0 |

No call was refused. The 11 "N/A" terms carry the family `variant`. The two fewer calls are the two fewer configurations: the baseline recorded each of the three assistive technologies as a configuration of its own, and this run recorded two combinations and the magnifier. The printed text of both combinations is still composed from a sentence. The run also paired Chrome with NVDA and Firefox with JAWS, and the document states no pairing. That is issue 2 of the Euromonitor section of the run report and belongs to step 8.

**Still to prove:** the rest of the small test set from step 0 on the new stub.

### Found on 2026-12-10: the Euromonitor graph read against its PDF

All 56 rows match the PDF in term, remark and page. The front page, the standards table, the term definitions, the reading note and both headings match too. Five things do not.

| # | What the graph holds | What the PDF prints | Fixed by | Step |
|---|---|---|---|---|
| 1 | Configurations "Windows 10/Chrome/NVDA" and "Windows 10/Firefox/JAWS" | "Chrome & Firefox on Windows 10", then "NVDA & JAWS" in the next sentence. No pairing is stated. | Code: refuse a `printed_text` the document does not print. | 3 and 8 |
| 2 | "N/A" has the family `variant` and a `term_outside_template` deviation | "N/A" in 11 cells | Code: `_claim` picks the deviation kind without reading the family. A `variant` is a `term_wording`. | 1A, done 2026-12-11 |
| 3 | 31 unreported AAA criteria, no statement, no `section_omitted` deviation, `level_a` to `level_aaa` empty on `COVERS` | No Table 3. The standards table lists Level A and Level AA only. | Code: `record_standard` takes only the printed cell text. The schema already has the vocabulary. | 6 |
| 4 | The verdict and the scope statement are only inside `Report.notes` | "The current platform is not fully WCAG 2.1 Level AA compliant", and low-usage dashboards that may not meet the criteria | Schema for the verdict: `EvaluationItem.kind` has no value for an overall claim or a roadmap. The scope statement already fits `scope_excluded` found in `notes`, and the model did not record it. | 8 |
| 5 | Decisions with `about` set to `declared_edition` and `matched_edition` | Not applicable | Code, and the examples in the schema's description of `Decision.about`. | 1A, done 2026-12-11 |

Item 1 is the only one that puts a false fact in the graph.

**What a schema edit changes by itself, after the refactor:** which values a function accepts, the list in the tool definition, and the line the model reads about each value. It does not change which properties a function writes or which rule picks a value.

**Decide:** whether a vendor's verdict on its own conformance is an `EvaluationItem` kind or a node of its own.

### Done on 2026-12-11: items 2 and 5

- `_claim` reads the term's family. A `variant` writes one `term_wording` deviation for each distinct wording, with a count and the template term it stands for. "N/A" names "Not Applicable".
- The decisions are recorded with `about` set to `declared_template` and `matched_template`.
- The schema's descriptions, the READMEs and two docstrings no longer use `Edition` or `Vendor` as a label. The schema stays at 0.17.0, because only description text changed.

Checked without a model, on a stub built here from the edited schema (466 constraints, 16 templates): seven rows recorded through `record_reported_result`, then `finish_reading`. No document has been run.

**Found:** the committed stub cannot be opened on a machine with relate 1.5.0. `relate clone` answers "unsupported snapshot version 10". The stub was built by a newer relate.

## Step 2. Stop treating the template's own text as a claim

Issues F (template text), D3, and part of C2.

1. **Read the row's kind before making a claim.** The catalog holds `row_kind` and `instruction` on each `INCLUDES_CRITERION`. In `_claim` in `01_extract/writes.py`, a cell that equals the row's instruction is not a conformance term. Record the row as printed and make no `ConformanceTerm` and no deviation.
2. **Note a real difference from the instruction as its own deviation kind,** such as "See WCAG 2.2 section" against the template's "See WCAG 2.x section".
3. **Do not count heading, reference, reserved and advisory rows as claims.** `CLAIMED`, `FIT` and the "criteria claimed" sentence in `finish_reading` count them today.
4. **Count an answer only when there is a claim.** `FIT` and `UNREPORTED` test for a result. They should test for a result that claims a conformance level, or a not-evaluated declaration. A row printed with an empty cell then shows as unanswered.
5. **Note an answer that ignores a row's instruction,** such as "Supports" on a row that says to enter "not applicable" when the product is not an authoring tool.

**Schema:** one or two new deviation kinds in `neo4j/schema.json`.

**Proves it:** Mentor Collective 2019 shows 55 unanswered rows. The 117 template-text deviations across five documents are gone. Sage reports 97 claims, not 104.

## Step 3. Keep the criteria cell, and check that printed text is printed

Issues G, F (truncated cells), M, H4, H7.

1. **Store the printed criteria cell on every result.** Add a property to `ReportedResult` and write it in `record_reported_result`, `record_not_evaluated` and `record_unmatched_row`. The row of an out-of-catalog document then has an identity.
2. **Refuse text that is not in the document.** Stage 01 has the document text. Give the write functions a check: a value passed as printed text must be found in the text, ignoring spacing. On a miss the function answers with a sentence and writes nothing. This one check covers:
   - a criteria cell passed as title only, when the page holds more lines under it;
   - composed test configuration strings;
   - summaries and placeholders in the evaluation methods text;
   - commas and semicolons the model adds when joining lines.
3. **Detect a shortened criteria cell.** When the passed cell is found in the text and the template's cell is longer, look at the lines that follow it on the page. If they are the template's lines, the model shortened the cell. Refuse and ask for the whole cell.
4. **Store the printed standards wording** on the `COVERS` edge, and note a deviation when it differs from every template's row. Keep one printed row as one thing when it resolves to two standards.
5. **Store the label as printed.** `labels_found` should hold what the document prints, with the template label it was read as.
6. **Count deviations one way.** Either every kind is one node per row, or every kind is one node per distinct wording with a count and links to its rows. The second gives counts that can be compared across documents.

**Decide:** how strict the printed-text check is about list marks, hyphenation at line ends and text joined across a page break. Too strict and good values are refused.

**Proves it:** the 111 false `criterion_cell_differs` in Taylor & Francis and Sage are gone. Taylor & Francis's added cell text is in the graph. Nine documents no longer have composed configuration text.

## Step 4. Components and digital products

Issue B. Depends on step 3.

This step needs a design decision before any code, because two ideas overlap.

- **Component** is the template's own split of a cell: Web, Electronic Docs, Software, Closed, Authoring Tool. It is in the catalog.
- **DigitalProduct** is a version of the product the vendor reports on, such as Revel's Web and Mobile App. It is the report's own.

1. **Decide how the two relate.** A workable rule: a label that is one of the five catalog components is a component. Any other label is a digital product. Revel's "Web" is then both, and the report can say so with a link from the digital product to the component.
2. **Give the row functions an "answered for" argument.** One result per criterion and per label, with its own term and its own remark. The result id already has a slot for it.
3. **Write `FOR_COMPONENT`, and add the relationship from a result to a `DigitalProduct`.**
4. **Split the prefix from the term.** "Web: Supports" is the term "Supports" answered for Web.
5. **Record an empty sub-answer as empty.** Mentor Collective 2019 prints "Electronic Docs:" with nothing after it on 61 rows. That is a label printed with no answer.
6. **Rewrite the prompt line** that sends two-answer cells to `record_digital_product`.
7. **Link a tested combination to the digital product** it is printed under, such as Revel's "Mobile App" group.
8. **Update the queries and the formatter** that assume one result per criterion.

**Decide:** the rule in point 1, and whether a criterion's overall answer is ever worked out from its component answers or always left as the set.

**Proves it:** AppFolio holds 160 cells. Revel, Sage, Gale and Mentor Collective 2019 have no composite terms, and their counts by term match the documents. The 179 prefix deviations are gone.

## Step 5. Which template the report is measured against

Issues C1 to C4, K1, K2, K4.

1. **Match the edition line more loosely.** In `_declared`, compare on the edition's distinguishing words, so "WCAG 2.x Edition" and "Web Content Accessibility Guidelines (WCAG) Edition" name the WCAG edition. Keep the `edition_line_wording` deviation for the difference.
2. **Tell a template the catalog lacks from no template.** A document that prints "Version 2.3" declares something. Record the declaration as printed, mark it as outside the catalog, and say so in the decision.
3. **Decide what to do with VPAT 2.3 and earlier.** Either add the older templates to `vpat-templates/` and rebuild the stub, or map an old version to the nearest held one and record that as a decision.
4. **Use more evidence for the best fit.** In `_matched`, use the headings the document prints, the standards it lists and the coverage note, not only the criteria rows. A chapter answered by a note counts as answered.
5. **Report ties.** When two templates fit equally, say so in the decision and pick by the report date, not by sort order.
6. **Compare cells against the matched template** when none is declared, not against the newest.
7. **Match headings with a prefix in front.** `HEADING_NUMBER` in `writes.py` should find "Chapter 4: Hardware" inside "04.2 Chapter 4: Hardware".
8. **Record part headings,** such as "Revised Section 508 Report". They tell two "Chapter 4" headings apart when the title does not.
9. **Keep a heading's note when it has no "Notes:" label.**
10. **Give a placement to a table that spans two levels.**

**Decide:** point 3, and whether a version-only line such as "(Based on VPAT® Version 2.5)" should declare a template when the content fits one edition clearly.

**Proves it:** Avant, Euna and Mentor Collective 2019 declare a template. Wiley Online Library, Sage, Taylor & Francis and Kudoboard get an International or Section 508 best fit. Mentor Collective 2025's 196 results get a placement.

## Step 6. What the document says is in and out of scope

Issues D1, D2, D4, D5, D6. Depends on steps 2 and 5.

1. **Read the level scope from the standards table.** "Level AAA (No)", or a row that lists only Level A and AA, is a statement about the whole Level AAA category. Record it as a statement that covers those criteria, with the standards row as its source.
2. **Read it from a stated conformance target** as well, with a lower basis, when the standards table says nothing.
3. **Report absence in separate counts.** The single "unreported" number should become: excluded by the document's stated scope, covered by a heading's note, carried from another row, blank cell, and silent. The real gaps in CALIPSO, Statista, Kahoot and Euna then stand alone.
4. **Let a statement cover part of a heading.** Revel's Chapter 5 note is about closed functionality only. Either the model names the criteria a note speaks to, or a statement that does not clearly speak to the whole group is marked as partial and covers nothing by default.
5. **Let a statement cover rows that are printed blank,** which is Mentor Collective 2019's Chapter 4.
6. **Allow two kinds on one statement,** for notes such as "Not Applicable. Website was not audited for WCAG 2.2 AAA conformance."
7. **Say when a report cannot be measured.** A document with no fitted template should report that its absence counts are unknown, not zero.

**Where:** `02_expand/expand.py`, `02_expand/section_statements.prompt.md`, `cypher_queries/expand.cypher`, `cypher_queries/unreported.cypher`, and `finish_reading`.

**Proves it:** the nine documents that exclude Level AAA show 0 or 1 silent criteria. Revel shows 10.

## Step 7. Carried claims

Issues E1, E2, E3. Depends on steps 4, 5 and 6.

1. **Do not carry into a group the document has spoken to.** A target whose heading has a not-applicable, not-evaluated or not-reviewed statement gets no carried claim. Record the conflict between the coverage note and the heading note as a finding of its own.
2. **Do not carry onto a criterion that has its own row.**
3. **Use the document's own "Also applies to" lines** when it prints them, which step 3 now stores. Fall back to the template's lines only when the document prints none.
4. **Carry by component.** A Web answer carries to the Web line of the "Also applies to" list, not to the Software or Authoring Tool lines.
5. **Read a coverage note that names chapters without the standard's name,** and one that prints only its first line. The template note it copies tells which standard is meant.
6. **Carry a not-evaluated declaration** as not evaluated.
7. **Expand a span row,** such as "11.1.1.1 through 11.4.1.3", into the criteria it stands for.

**Decide:** whether a carried claim should exist at all when the document's notes contradict its coverage note, or whether only the conflict is recorded.

**Proves it:** Revel, Sage and Taylor & Francis keep the Chapter 9 claims and lose the 580 that contradict the documents. Wiley Online Library gets carried claims.

## Step 8. The evaluation section

Issues H1 to H8.

1. **Tighten the kinds in the prompt and the function text.** Give each kind a test the model can apply, with an example and a counter-example. A tool is named software or hardware. "Color contrast" is a method.
2. **Tell the model where scope hides.** Scope statements sit in the Notes field, in remarks and in the legal disclaimer. Name those places.
3. **Tell the model where sample lists hide.** Under "Notes", under "Scope", and in tables with a URL column. Give `record_view` a place for a per-entry note.
4. **Separate a listed part from a tested combination.** A browser, an operating system or an assistive technology listed alone is a part the document names. It is a combination only when the document states the parts together. The count of combinations then means what it says.
5. **Allow a negative statement as an item,** such as "assistive technology testing has not yet been fully applied".
6. **Record recommended or designed-for combinations** apart from tested ones.
7. **Record test depth** when the document gives it, such as "Smoke QA".
8. **Separate the vendor, the evaluator and the commissioner.** When the document is written by a third party, the vendor is the party whose product is reported on.
9. **Measure repeatability.** Run one document three times and compare the evaluation items. Repeat after each prompt change until the kinds are stable.
10. **Make each tool a node.** Added 2026-12-11, from the Mentor Collective rerun. The document names 12 tools. Stage 01 records each as an `EvaluationItem` of kind `tool`, so a tool exists only as printed text inside one report.
    - Add a `Tool` node to the schema, held once and shared by every report, as `AssistiveTechnology` and `UserAgent` are. It has a name and a kind, such as automated checker, contrast checker, markup validator or document checker. The stub holds the common ones.
    - Link the item to the tool it names. The item keeps the printed text, the version, the stated use ("used punctually on dubious contrasts") and where it was found. A tool the stub does not hold is created with its printed name and marked as not in the catalog.
    - One item names one tool. "AXE e Lighthouse for Chrome" is two tools, so `record_evaluation_item` is called once for each, and the function refuses a text that names two.
    - Tell a tool from a part of a tested combination. A screen reader in a tested combination is an `AssistiveTechnology`. The same product used only to inspect is a tool.
    - A query can then ask which reports used a tool, and which reports state no automated tool or no manual one.

**Proves it:** the two Kahoot runs agree. Sage, Euna and Wiley Online Library have their samples. Scope is found in the ten documents that print it.

## Step 9. Views named in remarks

Issue I. Depends on step 8, because a view must be recorded before a remark can be linked to it.

1. **Match a view name without quotation marks** when the name is long or distinctive, or when it follows a fixed phrase such as "on the following screen(s):" or "On … page".
2. **Keep the quotation-mark rule for short everyday names** such as "Search" and "Help".
3. **Split a remark into its separate findings** when it is a list, each with the views it names. This needs a node for a finding inside a remark.
4. **Record a page named in remarks that is in no sample list** as a view with a basis of `inferred`.

**Decide:** whether point 3 belongs in stage 02 or in the later normalize stage.

**Proves it:** NYT links about 75 mentions. Statista links about 27 remarks.

## Step 10. Document kind and content outside the template

Issues A3, J, M (nearest-slot errors).

1. **Record what kind of document the file is:** a VPAT report, an accessibility statement, a third-party audit summary, a remediation form, a fragment, a file that holds more than one document. Record it with the evidence.
2. **Record which pages belong to the report,** so CALIPSO's last two pages and Mentor Collective 2019's first ten are accounted for.
3. **Record a fragment** from its own page footers, such as "Page 10 of 18".
4. **Add a place for prose no function takes.** A `Passage` node with the text, its heading and its page. Stage 02 then has the whole document in the graph.
5. **Add the specific slots the run showed a need for,** in order of how many documents print them:
   - an overall conformance claim (5 documents);
   - a roadmap or remediation entry (4);
   - a summary table or section-level conformance (3);
   - a cover page and document version (3);
   - several products under one report (2).
6. **Mark unfilled placeholders,** such as "TBD", "[Company]" and the template's own instruction text. The template files hold that text, so it can be recognised.
7. **Stop stage 00 from changing the product name.** Store it as printed.

**Decide:** whether the original Section 508 standard and WCAG at guideline level go into the catalog. Articulate and CALIPSO are the only two documents that need them.

**Proves it:** VZO holds its conformance claim and is marked as a form. Statista's statement half is in the graph. Articulate's summary table is held.

## Step 11. How the document is read

Issues L1 to L4, A4, and what remains of A1.

This is the design already agreed and held: code turns the file into blocks, one model request maps each block to a role and a layout, then one structured request per category, and code calls the write functions.

1. **Keep cell boundaries.** Read tables as tables where the file has them. The three cell-level errors in the run all come from losing column positions.
2. **Use one page numbering.** Store the page marker and the printed footer number as two values.
3. **Add OCR** for files with no text layer.
4. **Replace the long tool loop** with one structured request per category. The output cap then cannot cut a run, and each request is small.
5. **Let the map record layout** in `PrintedSection.layout`, which no function sets today.

**Why last.** It changes stage 01 the most, and steps 1 to 10 change what stage 01 must write. Doing them first means the redesign is built once, against the final set of functions.

**Proves it:** Cambridge and Gale record 4.1.1 correctly. ENVI is read. No run depends on how the model batches its calls.

## Step 12. Rerun and compare

1. Run all 26 files.
2. Rebuild the per-document table and compare with the baseline from step 0.
3. Expect these changes:

| Measure | Baseline | Expected |
|---|---|---|
| Runs that fail without saying so | 3 | 0 |
| Reports that declare a template | 9 of 20 | 12 or more |
| Deviations | 782 | Under 250 |
| Composite or prefixed conformance terms | 18 | 0 |
| Documents with Level AAA wrongly silent | 9 | 0 |
| Carried claims that contradict the document | about 580 | 0 |
| Remarks linked to a view | 6 | Over 100 |
| Cell-level row errors | 3 of 1,673 | 0 |

4. Review three documents by hand again, one plain, one International and one non-standard, since the reviewers in the first run were models.

## Run time and cost

Added 2026-12-11. This is not in the run report. It comes from timing Mentor Collective September 2025, 46 pages and 411 calls.

### Done on 2026-12-11

- **The database runs inside the process.** Every query started a `relate` CLI process. The `relate-db` package removed that, and the whole run went from 742 seconds to 358.
- **Each turn is recorded.** A `Turn` node holds the turn's seconds, the seconds its calls spent writing, and its token counts. `turns.cypher` reads them.

### What the timings show

Stage 01 takes 351 seconds over 16 turns. Graph writes take 29 of them. The rest is the model writing 75,176 output tokens, about 183 for each call.

### To do

1. **Cache the conversation.** The system prompt, which holds the document, is read from the cache on every turn. The conversation is not cached. It grows to 107,920 tokens by turn 16 and is resent at the full rate each turn, 864,970 input tokens in all.
   - Pass a top-level `cache_control` through `run_tools` in `app/claude_controller/tools.py`. The API then places a breakpoint on the last block and moves it forward each turn. The SDK's `tool_runner` accepts the parameter.
   - Estimated effect on this document, from the controller's rate table: the run's cost falls from about $2.50 to about $1.15. It is not expected to shorten the run, because caching affects input and the time goes to output.
   - **Proves it:** the `Turn` nodes of a rerun show `cache_read_input_tokens` growing each turn and `input_tokens` staying small.
2. **Write fewer output tokens for each row.** The model copies the whole criteria cell and the whole remark into each call. A function that takes the row's number and reads the cell from the document text would need less. This changes the function contract, so compare a rerun against the current graph.
3. **Read parts of the document in parallel.** One loop for each standard's table, for example. A graph file takes one writer, so the loops must take turns at the file or write to it through one thread.

## Decisions to make before starting

| Step | Decision |
|---|---|
| 1 | May a report with recorded omissions become `parsed`? |
| 3 | How strict is the check that printed text is in the document? |
| 4 | How do `Component` and `DigitalProduct` relate? |
| 5 | Add VPAT 2.3 and earlier templates, or map them? |
| 5 | Does a version-only line declare a template? |
| 7 | Is a carried claim written when the document's notes contradict its coverage note? |
| 9 | Do findings inside a remark belong to stage 02 or to normalize? |
| 10 | Do the original Section 508 standard and WCAG guidelines go into the catalog? |
| Earlier, still open | Does normalize run before or after expand? |
