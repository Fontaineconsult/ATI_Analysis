# Plan: fixing what the 26-ACR run found

Date: 2026-12-09, last updated 2026-12-16. Source: `acr-run-report-2026-12-09.md` in this folder. Schema: 0.17.0 when the plan was written and 0.48.0 now. Issue codes such as A1 and D2 refer to that report.

The plan records work in dated sections under the step the work belongs to. Schemas 0.18.0 to 0.20.0 and the commit that streams the tool loop have no section of their own here. Their commit messages are the record.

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

### Done on 2026-12-12: the test set run on schema 0.20.0

All eight documents ran through stages 00, 01 and 02 and ended `parsed`, three at a time, one process for each file. The runner is a script outside the project, so the decision above is still open. `relate-db` 1.5.0 had to be installed in `.venv314` first.

| Document | Calls | Results | Unreported, silent | Deviations | Configurations | Items |
|---|---|---|---|---|---|---|
| Cambridge Core | 84 → 84 | 56 → 56 | 31, 31, same | 4 → 4 | 3 → 3 | 3 → 3 |
| Pearson Revel | 275 → 274 | 139 → 140 | 185, 0, same | 129 → 113 | 6 → 6 | 11 → 11 |
| Sage Reference | 160 → 158 | 104 → 104 | 213, 1, same | 121 → 111 | 1 → 1 | 12 → 10 |
| Euna Budget Pro | 82 → 80 | 55 → 55 | 32, 32, same | 1 → 1 | 1 → 1 | 7 → 5 |
| Mentor Collective 2025 | 300 → 395 | 252 → 345 | none → 32, 32 | 107 → 62 | 4 → 0 | 14 → 12 |
| Articulate Studio | 59 → 61 | 0 → 0 | 0, 0, same | 87 → 93 | 0 → 0 | 0 → 0 |
| AppFolio | 38 → 39 | 27 → 32 | 48, 48, same | 3 → 35 | 0 → 0 | 0 → 0 |
| NYT News | 108 → 109 | 55 → 55 | 32, 1, same | 0 → 0 | 1 → 2 | 6 → 5 |

Each cell is the 2026-12-09 baseline, then this run.

- Mentor Collective 2025 finishes. The baseline was cut at 300 calls.
- AppFolio records each cell's five component answers as one composite term, which gives 32 `term_outside_template` deviations. Step 4 is not done.
- Revel and Sage still show 55 or 56 `term_outside_template` each. Steps 2 and 3 are not done.
- NYT still links no remark to a view. Step 9 is not done.

No graph was read against its PDF. Since then Mentor Collective, Euromonitor, Sage, Cheqroom and Wiley Cochrane have been run on later schemas. The graphs of Cambridge, Revel, Euna, Articulate, AppFolio and NYT in `rl_files/` are from schema 0.20.0.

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

### Done on 2026-12-14: step 1, schemas 0.30.0 to 0.32.0

| Point | What was done | Schema or commit |
|---|---|---|
| 1 | Stage 01 raises when a turn stops on the output cap, and now also when the loop uses up its turns | Before this plan's update, and 0.31.0 |
| 2 | Each turn is streamed under the streaming ceiling of 64,000 tokens, and the prompt limits a turn to 30 calls | Before this plan's update |
| 3 | A run on a report left at `parsing` is told what the earlier run recorded and which row came last | "Carry on a reading that was cut off" |
| 4 | `finish_reading` refuses to finish while a row the text holds has no row recorded | 0.31.0 |
| 5 | `record_not_recorded` writes an `Omission` | 0.31.0 |
| 6 | Stage 00 marks a file with no text `unreadable` | 0.30.0 |
| 7 | Stage 00 records `text_sha256` and `text_characters` | 0.30.0 |
| 8 | Each call that ended in an error is a `ToolError` node, with two counts on the run | 0.32.0 |

**The decision.** A report with an omission that a function takes is `parsed_with_gaps`. Content about the product that no function takes is noted as an omission of kind `no_function` and leaves the status at `parsed`. The schema lists the kinds that leave a gap.

**The five endings.** A reading ends `parsed`, `parsed_with_gaps`, `not_an_acr` or `failed`, or stays at `parsing` when it was cut off. `record_not_an_acr` is the model's way to end the reading of a file that is not a report. A run the model ends with neither call is `failed`. Stage 02 runs on the first two.

**The row check.** Before the model reads, code finds each catalog criterion number that starts a line of the text with a title after it. `finish_reading` lists the numbers with no row recorded and refuses. The model records them, or passes a number that is not a row in `not_rows`. After three refusals the rows left are named in a program omission.

**Why points 4 and 5 shipped together.** With the omission function alone, a Mentor Collective run made 16 calls, declared every criteria row and the whole evaluation section as one omission, and finished. The status was honest and the graph was empty. The row check is what stops a reading from ending that way.

**What was not done.** Strict tool definitions are not turned on, because a strict schema needs every property required and the write functions take optional arguments. Nothing looks up a text hash across graph files. Nothing checks the front page or the evaluation section against the text. The row check misses a row whose number and title are printed apart: 21 of 346 in Mentor Collective.

### Proven on 2026-12-14

| Document | Baseline | Now |
|---|---|---|
| Cheqroom | Cut on the first turn, nothing recorded | `parsed`: 105 calls, 50 results and 28 not-evaluated rows against 78 rows in the text |
| Wiley Cochrane (.docx) | Cut on the first turn, nothing recorded | `parsed`: 211 calls, 182 results. `finish_reading` was refused once over a number that is not a row, and the model dismissed it. |
| Mentor Collective 2025 | Cut at 300 calls | `parsed` in every run. Cut on purpose after 6 turns, a second run carried on from call 172 and ended with the 345 results of an uncut run. |
| Sage Reference | `parsed` with its 28 tested pages and downloads table skipped | `parsed_with_gaps`. The model declared the two tables as one omission. It still did not record them. |
| Euromonitor Passport | `parsed` | With two functions made to raise: 5 `ToolError` nodes, 1 made good, and `parsed_with_gaps`. Cut after 2 turns, the second run called `finish_reading` with row 4.1.3 missing, was refused, recorded the row and finished. |
| ENVI (scan) | `parsing`, nothing recorded | `unreadable` in stage 00. Both later stages are published as skipped. |
| Staff forum slides | `parsing`, nothing recorded | `not_an_acr` after one call, with the model's reason |
| The two "ACR-latest" files | Two analyses with nothing to connect them | One `text_sha256` on both reports |

The row detector was measured on eleven graphs read to the end, of 32 to 346 rows. It found no number in the text that the run had not recorded. Its one false row, "11.1.2.1.2.1 and 11.1.2.1.2.2 (Closed Software)" in an "Also applies to" list, is now excluded.

Sage shows the limit of step 1. The gap is declared and the status is right, and the 28 pages are still not in the graph. Recording them is step 8, point 3.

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

**Item 1 on 2026-12-14.** Schema 0.25.0 records a part listed alone as an entry of its own and tells the model never to join an entry of one list to an entry of another. A Euromonitor run on it records Chrome, Firefox, Windows 10, NVDA, JAWS and the Windows magnifier as six entries with the relation `listed`. The code check that refuses a `printed_text` the document does not print is still step 3.

**What a schema edit changes by itself, after the refactor:** which values a function accepts, the list in the tool definition, and the line the model reads about each value. It does not change which properties a function writes or which rule picks a value.

**Decide:** whether a vendor's verdict on its own conformance is an `EvaluationItem` kind or a node of its own.

### Done on 2026-12-11: items 2 and 5

- `_claim` reads the term's family. A `variant` writes one `term_wording` deviation for each distinct wording, with a count and the template term it stands for. "N/A" names "Not Applicable".
- The decisions are recorded with `about` set to `declared_template` and `matched_template`.
- The schema's descriptions, the READMEs and two docstrings no longer use `Edition` or `Vendor` as a label. The schema stays at 0.17.0, because only description text changed.

Checked without a model, on a stub built here from the edited schema (466 constraints, 16 templates): seven rows recorded through `record_reported_result`, then `finish_reading`. No document has been run.

**Found:** the committed stub cannot be opened on a machine with relate 1.5.0. `relate clone` answers "unsupported snapshot version 10". The stub was built by a newer relate.

**On 2026-12-12 this no longer held.** The stub of schema 0.20.0 opened through `relate-db` 1.5.0. The stub has since been rebuilt with that version five times, last from schema 0.29.0: 533 constraints, 16 templates, 929 nodes and 8,449 relationships. Each rebuild was compared with the stub before it, label by label and type by type, and the catalog did not change.

## Step 2. Stop treating the template's own text as a claim

Issues F (template text), D3, and part of C2.

1. **Read the row's kind before making a claim.** The catalog holds `row_kind` and `instruction` on each `INCLUDES_CRITERION`. In `_claim` in `01_extract/writes.py`, a cell that equals the row's instruction is not a conformance term. Record the row as printed and make no `ConformanceTerm` and no deviation.
2. **Note a real difference from the instruction as its own deviation kind,** such as "See WCAG 2.2 section" against the template's "See WCAG 2.x section".
3. **Do not count heading, reference, reserved and advisory rows as claims.** `CLAIMED`, `FIT` and the "criteria claimed" sentence in `finish_reading` count them today.
4. **Count an answer only when there is a claim.** `FIT` and `UNREPORTED` test for a result. They should test for a result that claims a conformance level, or a not-evaluated declaration. A row printed with an empty cell then shows as unanswered.
5. **Note an answer that ignores a row's instruction,** such as "Supports" on a row that says to enter "not applicable" when the product is not an authoring tool.

**Schema:** one or two new deviation kinds in `neo4j/schema.json`.

**Proves it:** Mentor Collective 2019 shows 55 unanswered rows. The 117 template-text deviations across five documents are gone. Sage reports 97 claims, not 104.

### Done on 2026-12-14: schema 0.34.0

Point 1 was already built. The other four are built now.

| # | What changed |
|---|---|
| 2 | Template text in other words, such as "See WCAG 2.2 section", is a `template_text_wording` deviation. A lost dash, letter case and line breaks are not differences. |
| 2 | Template text in a row that takes an answer is a `template_text_as_answer` deviation. The row claims no level. The model is no longer asked to fit it. |
| 3 | `finish_reading` counts a criterion as claimed only when a row claims a level for it or declares it not evaluated. Rows that keep the template's text are counted apart. |
| 4 | A criterion has three states: claimed, printed with no answer, and no row. Daniel ruled on 2026-12-14 that a row printed with no answer is its own state. `extract.cypher` and the counts table give each. |
| 4 | The template is still fitted on the answer rows the document prints, with or without an answer. This departs from the point as written, because a printed row shows which template was used. |
| 5 | An answer in a row no template takes an answer for is an `instruction_not_followed` deviation, unless the row's instruction allows that answer. Only 11.8.2 has such an instruction, which allows "Not Applicable". |

**Before and after, eleven documents read on 0.33.0 and again on 0.34.0.**

| Document | What the new counts show |
|---|---|
| Mentor Collective | 273 criteria claimed, where the old count said 346. 69 rows keep template text. 3 rows are printed with no answer. 2 print "See WCAG 2.2 section" where an answer is due. |
| Wiley Cochrane | 149 claimed and 33 template text rows. One answer on 602.3, which takes none. |
| Revel | 124 claimed, 15 template text rows, 1 row with no answer, 2 answers in rows that take none. |
| Sage | 93 claimed, 10 template text rows, 1 row with no answer. |
| The other seven | Every row claims a level. Nothing changed but the new columns. |

The level counts did not move in any document. Sage ended `parsed_with_gaps` this time and `parsed` the time before, with 32 sampled pages in one reading and none in the other. That is the model's variation on the evaluation section, which step 8 covers.

The first reading on 0.34.0 noted 26 false wording differences in Mentor Collective, because the file's text drops the dash from "Heading cell – no response required". The comparison now reads letters and digits only.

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

### Done on 2026-12-14: points 1 to 3, schema 0.35.0

| # | What changed |
|---|---|
| 1 | Every row keeps its criteria cell in `criteria_cell_text`. The property was in the schema and nothing wrote it. |
| 2 | Each value passed as printed text is looked for in the document before its call reaches a write function. Words the text does not hold are refused and named. `what_text` and `why_text` are the model's own words and are not checked. |
| 2 | The comparison reads letters and digits only, and asks that every run of ten be in the text. A value joined across lines or pages passes. A value refused twice is let through with a `text_not_in_document` omission. |
| 3 | A criteria cell passed short is refused when the document prints the template's next words right after it. |
| 3 | The cell comparison reads letters and digits only. A list mark or a line break is no longer a difference. |
| | The prompt says that a summary, a "..." or a note in place of printed text is refused, and that the criteria cell is passed whole. |
| | A part declared as not recorded is sent back once before it is taken. `finish_reading` is then held once for the parts sent back and not declared again. A `parts_sent_back` decision keeps the list. |

**Decided:** the check ignores list marks, hyphenation at line ends and page breaks. Its cost is that a short joining word the model adds between two printed pieces is not caught.

**Proven before any reading was paid for.** The calls held in eleven graphs were replayed against each document's text. Of about 4,400 values, one held words the text does not: Sage's "Evaluation Methods Used", with "(28 pages listed in table)" in it. 154 criteria cells in Cheqroom, Wiley Cochrane and Sage were short.

**Eleven documents, read on 0.33.0 and again on 0.35.0.**

| Document | `criterion_cell_differs` before | After | Other change |
|---|---|---|---|
| Cheqroom | 78 | 0 | |
| Sage | 55 | 0 | The 28 tested pages and the downloads are recorded as 31 views. Three earlier readings on this branch recorded none. |
| Cambridge | 1 | 0 | |
| Mentor Collective | 58 | 57 | The document prints its cells without "(Level A)". These differences are real. |
| Revel | 56 | 56 | The document prints its cells without the "Also applies to" lines. Real. |
| Wiley Cochrane | 50 | 50 | The cells differ from the template further down. Real. |
| The WCAG table copy | 3 | 1 | Ends `parsed_with_gaps`. The model was sent back for the remarks cells and declared them again. |

No level count moved in any document. No call was refused for unprinted words or a short cell in the final reading: the two prompt lines were enough, and the checks stand behind them. The eleven readings cost 6.09 dollars before and 6.20 after.

**What the check does not catch.** A value made of printed pieces with other pieces left out passes. Sage's methods field is 2,053 characters after the change and held "..." before it, and nothing says the 2,053 are the whole field.

**Not done:** points 4, 5 and 6.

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

### Done on 2026-12-14: every claim points at a template level, schema 0.33.0

The counts table of `format_acr.py` showed the fault. Sage's 55 "Web: ..." cells were each kept as a term of the vendor's own, so a count by level was wrong and differed from graph to graph. Daniel ruled that a claim holds one of the template's approved levels and that the reader finds the best fit. The rule that a printed term is never replaced does not apply to the level a claim points at.

This was built in a different shape from points 2 and 3 above. A row stays one result. Each level its cell claims is one `CLAIMS_CONFORMANCE` edge. Every query that assumes one result per criterion still holds.

| # | What changed |
|---|---|
| 1 | A claim always points at one of the five template terms. No claim points at a term the vendor made. |
| 2 | The cell is kept whole in `ReportedResult.conformance_text`. The edge keeps the words printed for its level in `printed_text`. |
| 3 | The edge says in `fit` how the level was read: the template's own term, a known wording, a VPAT 1.x term, or a fit the reader chose. |
| 4 | A cell that answers for each component gives one edge for each, with `component` and `component_id`. The code splits the cell. Daniel ruled on 2026-12-14 that this is the wrong place for it. It stays as a stopgap until the section below is built. |
| 5 | The known wordings and the VPAT 1.x terms are listed in the schema beside `CLAIMS_CONFORMANCE.fit`, each with its level. |
| 6 | For any other words the row function writes nothing and asks for `best_fit`. The model calls again with a template level, or with `none` for text that states no level. |
| 7 | `FOR_COMPONENT` is removed. A label outside the template's five is kept and noted as a `component_outside_template` deviation. |
| 8 | `term_outside_template` is now one node for each wording, with the level it was read as. |
| 9 | `user_queries/conformance_counts.cypher` counts claims by level. The reader prints it under its header. |

**Proven on three readings.**

| Document | Before | After |
|---|---|---|
| Sage | 13 Supports, 15 Partially Supports, 1 Does Not Support, 9 Not Applicable, and 55 results under five "Web: ..." terms | 39, 29, 2 and 23. 55 claims name Web. |
| Cheqroom | 11 results under four two-component terms | 43, 9, 2 and 7. "Support with Exceptions" is read as Partially Supports. |
| Mentor Collective | 1 result under "Supports Supports" | 53 Supports. The reader chose the fit. |

The function asked for a best fit 3 times in Mentor Collective, once in Sage and never in Cheqroom.

**Not done.**

- Breaking out the platforms a document reports on. The next section sets it out.
- The older graphs keep their vendor terms until each is read again.
- Three VPAT 1.x mappings are a judgment: "Supports with Exceptions" as Partially Supports, and both "Supports through Equivalent Facilitation" and "Supports when combined with Compatible AT" as Supports.
- `neo4j/acr_graph.py` `record_results` and `neo4j/acr_checks.py` still assume the old shape. No stage calls either.

### To do: the model breaks out the platforms a document reports on

Ruled by Daniel on 2026-12-14. Splitting a cell by its labels in code is a problem. Whether a document reports on separate platforms is a fact about the whole document, and the model is the one that reads the whole document. The code sees one cell at a time and can only match a pattern.

Nothing in the model does this yet. `record_digital_product` records a version when the model sees one, but no row is tied to it.

1. **The model says which platforms the document reports on, before any row.** A platform is a thing the vendor answers for separately, such as Web, Mobile App or Electronic Docs. The model finds them from the front page, the notes, the table headings and the cells. A document that answers once for the whole product has none.
2. **Each platform is recorded once.** Decide whether this is the `DigitalProduct` node or a node of its own. A platform that is one of the template's five components links to that `Component`.
3. **The model passes a row's answers by platform.** The row functions take one answer for each platform: the level as printed and the remark as printed. The function then reads each level as a template level, as it does now.
4. **Each claim links to its platform.** A link to a node replaces the `component` text on the edge, so a query can ask for every claim made for Mobile App.
5. **The remark is split by platform too.** Today the remarks cell is kept whole.
6. **A platform the row does not answer is recorded as not answered.** Mentor Collective 2019 prints "Electronic Docs:" with nothing after it on 61 rows.
7. **A tested combination links to the platform it is printed under**, such as Revel's "Mobile App" group.
8. **The counts are given for each platform.** `conformance_counts.cypher` gets a row for each level and platform.
9. **The split in code is removed.** `_split_cell` and `_level_then_label` in `01_extract/writes.py` go. A cell with labels that reaches a row function unsplit is refused, with a sentence that sends the model back to point 3.

This takes in points 1, 2, 5, 6 and 7 of this step.

**Decide:** the node in point 2, and whether a document's platforms may differ from table to table.

**Proves it:** Sage has one platform, Web, and 55 claims linked to it. Cheqroom has two. Revel has Web and Mobile App, with Mobile App marked as outside the template's five. AppFolio has five. No claim holds a platform as text.

## Step 5. Which template the report is measured against

Issues C1 to C4, K1, K2, K4.

1. **Match the edition line more loosely.** In `_declared`, compare on the edition's distinguishing words, so "WCAG 2.x Edition" and "Web Content Accessibility Guidelines (WCAG) Edition" name the WCAG edition. Keep the `edition_line_wording` deviation for the difference.
   - Done on 2026-12-14, schema 0.26.0, for one case the run report did not list: a document that names its edition only inside a sentence. `record_edition` records the edition's own words with `edition_printed_as` set to `sentence`, the whole sentence and the page. `_declared` is unchanged.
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

### Done on 2026-12-15: point 3 in part, schema 0.36.0

Daniel ruled on 2026-12-15 that a criterion with no answer is not reported, whatever the reason. A blank row, template text in an answer row and a missing row are one count. A missing row is also a deviation, because the document left out a thing the template prints.

| What changed |
|---|
| `conformance_counts.cypher` has one "Not reported" row. It counts every criterion of the template that no row claims a level for. The row "Rows printed with no answer" is gone. |
| `finish_reading` writes a `row_omitted` deviation for a criterion whose table prints other rows. |
| `finish_reading` writes one `row_omitted` deviation with a `count` for a category whose heading is printed with no rows under it. |
| `finish_reading` writes one `section_omitted` deviation with a `count` for a category with no heading and no rows. |
| The two stage 02 rows are named "No answer in a row, answered by the note under a heading" and "No answer in a row, claimed through another row". |

The fifteen graphs in `rl_files/` got their deviations from the new function run on each file. No document was read again.

| Document | Rows left out of a printed table | Under headings with no rows | In parts not printed |
|---|---|---|---|
| Mentor Collective | 1, which is 11.5.2.6 | | 31 in 1 part |
| Sage | 1, which is 4.1.1 | 212 | |
| Revel | | 185 | |
| Cheqroom | | | 219 in 13 parts |
| Wiley Cochrane | | | 155 in 10 parts |
| Cambridge, Euromonitor | | | 31 in 1 part |
| Euna | 1 | | 31 in 1 part |
| NYT | 1 | 31 | |
| The WCAG table copy | | | 48 in 2 parts |

Five graphs have no template and get no deviation. That is point 7.

**Not done:** a blank cell has no deviation of its own. The count does not yet separate a part the document says it leaves out from a part it is silent on. That is points 1 and 2.

### Done on 2026-12-15: points 1, 3, 4, 5 and 7, schema 0.37.0

| # | What changed |
|---|---|
| 1 | `record_standard` reads the "Included In Report" cell into `level_a`, `level_aa`, `level_aaa` or `included` on the `COVERS` edge. The properties were in the schema and nothing wrote them. |
| 1 | Stage 02 writes a `not_included` statement for each category the standards table leaves out, with the rows it rests on. A cell that prints No is `resolved`. A cell that names other levels and not this one is `inferred`. |
| 1 | A statement has a `source`, which is `heading_note` or `standards_table`. The second hangs on the report through `HAS_SCOPE_STATEMENT` and names its category and its standards. |
| 3 | The counts give each criterion with no claim once: answered by a heading's note, left out by the standards table, claimed through another row, or not reported. `unreported.cypher` lists them with a `spoken_to_by` column. |
| 4 | The model gives each heading statement an `extent`. A note about part of its group is kept and covers nothing. |
| 5 | A statement covers a row printed blank, not only a missing row. Stage 02 now asks for the criteria no row claims a level for. |
| 7 | A graph with no template gives null for each count measured against a template. The page prints "not known". `finish_reading` says the number is not known and is not zero. |

The reader's page gives a row left out by the standards table its own badge and filter.

**Proven on the ten graphs read to the end.** The standards cells were filled in from the text each graph holds. Stage 02 was then run on each graph, twice. No document was read again.

| Document | Not reported before | After | What moved |
|---|---|---|---|
| Mentor Collective | 33 | 2 | Level AAA is left out by "Levels AAA (NO)". 6.2.2.1 is blank and 11.5.2.6 is not printed. |
| Cheqroom | 219 | 0 | Level AAA, Section 508 and EN 301 549 each print No. |
| Wiley Cochrane | 155 | 0 | Level AAA and EN 301 549 print No. |
| Cambridge | 31 | 0 | Level AAA prints No. |
| Euromonitor | 31 | 0 | The rows name Level A and Level AA only, so the statement is `inferred`. |
| Revel | 0 | 30 | The Chapter 5 note speaks to closed functionality only and no longer answers for the whole clause. |
| Sage | 1 | 31 | The Clause 5 note is about closed functionality too. 4.1.1 is the other one. |
| NYT | 1 | 1 | |
| Euna | 32 | 32 | The standards row has an empty cell. This is a real gap. |
| The WCAG table copy | 48 | 48 | The document has no standards table. |

Cambridge was then read again through all three stages, as the one test of `record_standard` in a real reading. Its three WCAG rows hold Level A and AA as included and Level AAA as not included, and its counts match the table.

The step asked for Revel to show 10. It shows 30, which is every answer row of Clause 5. Schema 0.40.0 brings it to 10, in the section below.

**Found on the way.**

- The first run read Sage's Clause 11 note as part of its group. The note says "it does not apply to websites, and there was no authoring tool functionality". A rule in the prompt now says that a note with any part about the whole group is `whole_group`. The second run read it so.
- Two runs gave Sage's removed tables the kind `not_applicable` and then `table_removed`. The note says both. That is point 6.
- Cheqroom and Wiley Cochrane carry 417 and 300 claims into standards their own tables mark No. That is step 7, point 1.
- Mentor Collective's rows 10.1.1.1 and 11.1.1.1 are outside every International template, which prints a span row in their place. They are not in the count.

**Not done:** points 2 and 6. Point 6 is taken up in the section below, and the partial statement of point 4 is finished at 0.40.0. A standard the table does not list at all gives no statement, because there are no words for it to rest on. A level is judged across the three WCAG rows together, so a document that lists WCAG 2.1 and not 2.2 is not told apart.

### To do: the note reaches the page, and a removed table is a fact in the graph

Ruled by Daniel on 2026-12-15. A note that answers for a group must be carried forward to the final rendering in the document's own words. The rendering may leave a table out and print the note in its place when the document does so. That choice must be read from the graph. The rendering must not work it out.

**What is wrong today.**

- The page prints "no row. The note under 'Chapter 5: Software' answers for it: table_removed (resolved)" on each of the chapter's 25 rows. The note itself, "Table removed as the product is entirely web-based.", is not on the row.
- The page prints all 25 template rows for a table the document removed. The document prints one sentence there.
- Nothing in the graph says how the document sets a category out. `format_acr.py` infers it from the number of rows, and `_omitted` in `writes.py` infers it a second time for the deviations. `PrintedSection.layout` is in the schema and no function sets it.
- `table_removed` is a kind of statement beside `not_applicable`. The first says what the document did with the table. The second says why. Sage's note says both, and two runs of stage 02 chose one each. This is point 6.

**What to build.**

1. **Record how the document prints each category of the measured template.** One node for each top category: a WCAG level, a Section 508 chapter or an EN 301 549 clause. Stage 01 writes it in `finish_reading`, because it is a fact about what is printed. It has one of three values.

   | Value | The document |
   |---|---|
   | `table` | prints the heading and rows under it |
   | `heading_only` | prints the heading and no rows |
   | `not_printed` | prints neither |

   The node keeps the number of answer rows the template asks for and the number the document prints. It links to the report, the category and each printed section that presents the category. A category split across two headings links to both. A category with some rows and a note about the rest is a `table`. A document with no template gets no nodes.
2. **Link the node to what accounts for its missing rows.** Stage 02 writes the link, from the node to the statement of a heading's note or of the standards table. A node with no link is not accounted for. The four cases the page needs then read off the graph.

   | Printed as | Linked to | The page calls it |
   |---|---|---|
   | `table` | anything | a table |
   | `heading_only` | a heading's note about the whole group | a note in place of the table |
   | `not_printed` | a standards table statement | left out by the standards table |
   | `heading_only` or `not_printed` | nothing, or a note about part of the group | a gap |

3. **Split what a statement says from what the document did with the table.** The statement's kind keeps the reason: not evaluated, not applicable, out of review scope, not included, refers elsewhere. `table_removed` leaves the list of kinds and becomes a true or false property on the statement. Sage's note is then `not_applicable` with the table removed, on every run. A note that says only "Table removed" and gives no reason is `not_included`.
4. **Keep the two omission deviations in stage 01.** `_omitted` writes the node first and then writes `row_omitted` and `section_omitted` from it. It no longer counts rows a second time.
5. **Render from the node and its link.**
   - A table: the rows, as today. A note about the rows prints above them.
   - A note in place of the table: the heading, the note in the document's words with its page, and one line that says how many criteria the note answers for and as what. The rows are folded, and a control opens them.
   - Left out by the standards table: the heading and the standards cells that leave it out. The rows are folded in the same way.
   - A gap: the heading and a red note. The rows stay open, each marked not reported. A heading printed with no rows and a note that states nothing is a gap.
   - Folded rows are counted in the filter's "N of N rows shown", so the number matches the counts table.
6. **Print the note on a row that is shown.** Where a covered row is printed, such as a blank row under a heading with a note, the row carries the note's words and not the stored kind and basis. The basis moves to the purple program note.
7. **Give the user queries the same node.** `conformance_counts.cypher` and `unreported.cypher` read it, so a count and the page cannot disagree.

**Decided by Daniel on 2026-12-15.**

- The fact is a node. It can hold links to the sections and the statement, which an edge cannot.
- Stage 01 writes how the category is printed. Stage 02 writes only the link to the statement. A graph is then complete after stage 01, and stage 02 adds no printed fact.
- Rows left out by the standards table are folded on the page, like the rows under a note.
- A category with some rows and a note about the rest is a `table`. There is no further value.
- A bare "Table removed" is `not_included` for now.

**A gap this leaves.** A document can remove several tables in one paragraph at its front, away from any heading. A statement comes only from a heading's note or the standards table, so nothing can account for those categories. They will show as gaps. Reading such a paragraph into statements is a later piece.

**Proves it:** Sage's Chapter 5 prints its heading, its sentence and "answers for 25 criteria as not applicable, table removed", with the rows folded. Two runs of stage 02 on Sage and on Revel give the same kind for every note. Mentor Collective's Level AAA prints the three standards cells with the rows folded. Euna's Level AAA prints 31 rows marked not reported. No count moves in any graph. The page and `conformance_counts` give the same numbers for every graph. No line of `format_acr.py` counts rows to decide a layout.

### Done on 2026-12-15: the category layout, schema 0.38.0

Built as the section above sets out, on branch `acr-step-6-category-node`.

| # | What changed |
|---|---|
| 1 | `finish_reading` writes a `CategoryLayout` node for each category of the measured template, with `printed_as`, `rows_asked` and `rows_printed`. It links to the report, the category and each printed heading. |
| 2 | Stage 02 writes `ACCOUNTED_FOR_BY` from the node to each statement about the whole category. |
| 3 | `table_removed` is no longer a kind. It is a true or false property of a statement, and the model gives it apart from the reason. |
| 4 | `_omitted` writes the node and then the deviations from it. |
| 5 | The page reads the node. A category with no rows and a statement prints its note, one line on what the note answers for, and its rows folded under a control. A category with no rows and no statement prints a red gap note and keeps its rows open. |
| 6 | A covered row prints the note's words, then the reason and the basis. |
| 7 | `user_queries/category_layouts.cypher` lists each category with its layout and what accounts for it. `unreported.cypher` gives the layout of each criterion's category. |

**Point 7 was built in part here, and finished at 0.39.0 in the section below.** `conformance_counts.cypher` still counts criterion by criterion and does not read the node. The page takes a row's state from the same statements the count reads, in the same order, so the two agree on every graph today. Nothing enforces that.

**Proven on the ten graphs read to the end.** The nodes were written by the new function on each graph. Stage 02 was then run on each. No document was read for this.

| Check | Result |
|---|---|
| Counts | No count moved in any graph. |
| Deviations | The same number in every graph. The function writes the same nodes as before. |
| Sage's Chapter 5 | Prints its sentence and "The note answers for 25 criteria as not applicable, table removed", with 25 rows folded. |
| Kinds across two runs | Sage and Revel give the same layout, reason and `table_removed` for every category. |
| Mentor Collective's Level AAA | Prints the three standards cells, with 31 rows folded. |
| Euna's Level AAA | A gap, with 31 rows open and marked not reported. |
| Sage's and Revel's Clause 5 | A gap. The note is about closed functionality only and prints above the rows. |
| The filter | Sage shows "378 of 378 rows shown" with seven categories folded. The page has no script errors. |

Cambridge was then read again through all three stages, as the one test of the node in a real reading. It has two tables and a Level AAA that is not printed and is accounted for by the standards table. Its counts did not move.

Folds by page: Cheqroom 13, Wiley Cochrane 10, Revel 9, Sage 7 and one each for Cambridge, Euromonitor, Mentor Collective and NYT.

**Not done.** The page was looked at on Sage only, in one screenshot. It was not checked with axe or by keyboard. The front paragraph that removes several tables is still the gap named above.

### Done on 2026-12-15: one stored outcome for each unclaimed criterion, schema 0.39.0

This finishes point 7 of the section above. The rule that sorts an unclaimed criterion was written three times: in `conformance_counts.cypher`, in `unreported.cypher` and in `format_acr.py`. The category node could not replace the three copies, because the graph holds one node for a category and the counts need one outcome for a criterion.

| # | What changed |
|---|---|
| 1 | `finish_reading` writes a `LEAVES_UNCLAIMED` edge from the report to each criterion the template asks an answer for and the report gives none for. Its `row` is `blank`, `template_text`, `no_level_stated` or `not_printed`. This is the home of the detail that left the counts table at 0.36.0. |
| 2 | The last step of stage 02 sets `outcome` and `basis` on each edge. The order of a heading's note, the standards table and a carried claim is set there and nowhere else. |
| 3 | `conformance_counts.cypher`, `unreported.cypher`, `expand.cypher` and the page read the stored outcome. The Python rule in `format_acr.py` is gone. |
| 4 | A printed row with no level whose criterion the template asks no answer for has the badge "No level, and the template asks for none". It was badged "Not reported". |
| 5 | `test/test_page_counts.py` tallies the page's badges for every graph in `rl_files/` and compares them with the counts table, level by level and outcome by outcome. |

**Proven on the ten graphs read to the end.** The edges were written by the new function on each graph, and stage 02 was run on each. Cambridge was then read again through all three stages.

| Check | Result |
|---|---|
| Counts | No count moved in any graph. |
| The new test | Passes on all ten graphs. Five graphs have no template and are skipped. |
| Mentor Collective's page | Two "Not reported" badges, which is the count. It showed four. Rows 10.1.1.1 and 11.1.1.1 have the new badge. |
| Mentor Collective's two | 6.2.2.1 is `blank` and 11.5.2.6 is `not_printed`. Both are in a table the document prints. |
| Cambridge, read again | 31 edges, each `not_printed` and `left_out_by_standards_table`. |

Of 979 unclaimed criteria across the ten graphs, 978 have no row and one has a blank cell. No graph holds a `template_text` or `no_level_stated` row, so no document has exercised those two values.

**The four row values, checked on an altered copy.** On a copy of the Mentor Collective graph, the conformance cell of five answered rows was replaced by hand and `_unclaimed` was run. "See WCAG 2.x section", "See WCAG 2.2 section" and "Heading cell – no response required" gave `template_text`. "See remarks" gave `no_level_stated`. A cell of three spaces gave `blank`. The check covers stage 01 only, and it does not show how the model records such a row during a reading.

**Three documents read again on 0.39.0.** Mentor Collective, Revel and Sage were read from the PDF through all three stages and compared with the graphs they replaced.

| Document | Counts | Category layouts and statement reasons | What moved |
|---|---|---|---|
| Revel | The same | The same | Nothing |
| Sage | The same | The same | Evaluation items 8 to 14, sampled views 31 to 32, omissions 1 to 0 |
| Mentor Collective | Not reported 2 to 1, claimed 273 to 274 | The same | One misprinted row, and evaluation items 16 to 13 |

Both tests pass on the three new graphs.

**To do, under step 3: a rule for a misprinted criterion number.** Mentor Collective prints "1.5.2.6 Row, column, and headers" on page 36 under Chapter 11, where the template prints 11.5.2.6. In the earlier reading the model passed the number as printed, no criterion matched, and 11.5.2.6 counted as not reported. In this reading the model passed 11.5.2.6 with the cell as printed, so the row holds Not Applicable and a `criterion_cell_differs` deviation keeps the misprint. No code decides between the two, so Mentor Collective's count of not reported is 1 or 2 from one reading to the next.

**Not done.** `expand_unanswered.cypher` still finds the unclaimed criteria by its own test and does not read the edges. It gives stage 02 the same set today.

### Done on 2026-12-15: a statement answers for the provisions its words name, schema 0.40.0

This finishes point 4 and states the rule the whole step applies.

**The rule.** A statement answers for a criterion only when its words name a unit of the template that contains the criterion. The unit is a category, a level, a standard, a heading row with the criteria numbered under it, or one criterion. Words that describe the product and name no unit answer for nothing, because deciding which criteria a fact concerns takes knowledge the document did not print.

| Unit the words name | Example | State |
|---|---|---|
| A whole category | "Chapter 4: Hardware. Not applicable." | Built, 0.36.0 |
| A level or a standard | "Level AAA (No)" in the standards table | Built, 0.37.0 |
| One or more groups inside a category | "not subject to closed functionality" | Built here |
| Criteria by number, by range or by name | "5.2 through 5.9 do not apply" | Built here |
| A group less some of its criteria | "Except for 5.1.4, closed functionality does not apply" | Built here |
| Several categories at once | A front paragraph that removes four tables | Not built, the named gap |
| A level by a stated target | "This product targets WCAG 2.1 AA" | Not built, point 2 |

**What was built.**

| # | What changed |
|---|---|
| 1 | A second request asks which provisions each part-of-group note names and which it takes out. The model picks from the rows of the measured template under the note's heading. |
| 2 | `named()` keeps a pick only when the note prints the provision's number or a number above it, or holds every word of its name. The first is `resolved` and the second is `inferred`. Any other pick is dropped. |
| 3 | Each kept pick is a `NAMES_PROVISION` edge. The statement covers the unclaimed criteria under its provisions, less the excepted ones. |
| 4 | `COVERS_CRITERION` holds a basis, and the outcome of an unclaimed criterion takes it. Euromonitor's 31 Level AAA criteria are now `inferred`, as their standards statement always was. |
| 5 | The category stays a gap on the page while any row has no answer. The gap note says how many rows the document accounts for. |

**Proven on notes written for the test.** `test/statement_cases.json` holds 22 notes over three categories, each with the criteria it answers for. Nine of them answer for nothing.

| Check | Result |
|---|---|
| The program's check alone | Passes on all 22. Given every provision of the category as a pick, it keeps only what the note names. |
| The model with the check, three runs | All 22 right each time. The check dropped no pick, so the model alone was right on these notes. |

**Proven by running stage 02 on the ten graphs read to the end.** No document was read again.

| Check | Result |
|---|---|
| Revel | Not reported 30 to 10. The ten are 5.2 through 5.9. |
| Sage | Not reported 31 to 11. The eleven are the same ten and 4.1.1. |
| The other eight graphs | No count moved. |
| Runs repeated on Revel and Sage | The same statements, provisions and covered criteria each time. |
| All tests | 42 pass. |

**Found on the way.** The first build put the groups into the existing request. Sage's Chapter 5 note then came back as no statement in three runs of four. The pick was moved to its own request and the first request was put back as it was.

**Not done.**

- The 22 notes are written by hand. The only wording from a real document is the closed functionality note.
- The name check compares the first six letters of each word, so a note that uses a synonym of a provision's name gets no pick.
- A statement holds one reason. A note that gives two reasons for two groups is stored under one.
- A note about a whole category with an exception, such as "not applicable except 5.3", still covers the whole category. Schema 0.41.0 closes this, in the section below.

### Done on 2026-12-15: a note about a whole category can take provisions out, schema 0.41.0

A whole-category note such as "This clause does not apply to the product, except 5.3" covered every criterion of the category, among them 5.3.

| # | What changed |
|---|---|
| 1 | A statement about a whole category goes to the second request when its note prints a number or holds a name that the template offers under its heading. No exception could pass the check otherwise, so most notes cost no request. |
| 2 | For such a statement the model gives only the provisions the note takes out. `named()` checks each against the words of the note, as it does a pick. |
| 3 | The statement covers every unclaimed criterion of its categories but those under an excepted provision. Each exception is a `NAMES_PROVISION` edge with `excepted` true. |
| 4 | The statement accounts for a category's layout only when it leaves none of the category's unclaimed criteria out. A category with an excepted criterion and no row for it is a gap on the page. |

**Proven on six more notes**, which brings `test/statement_cases.json` to 28. Three take provisions out. Three name a group as their reason and take nothing out, among them Sage's "Table removed since it does not apply to websites, and there was no authoring tool tested".

| Check | Result |
|---|---|
| The program's check alone | Passes on all 28. |
| The model with the check, three runs | All 28 right each time. |
| Stage 02 on the ten graphs, twice | No count moved, and the two runs give the same counts. Revel sent five whole-category notes and Sage four. The model took nothing out of any. |
| All tests | 48 pass. |

**Not done.** For an exception the program's check cannot tell a provision the note takes out from a provision the note names as its reason. Both are named. The model decides that, and the three reason notes in the test set are the evidence it decides well. No real document in the set prints an exception.

### Done on 2026-12-15: a standards row that names a level with no Yes or No, schema 0.42.0

This is point 2, for the case the test set holds. Euna prints its applicable standard as one list item, "WCAG 2.2, Level AA", with no "Included In Report" cell. The row names a level, and nothing read it, so Level AAA was a gap of 31 criteria.

Under the rule of the step, the row names a unit of the template, Level AA. A row that names a level reports on that level and those below it, because WCAG conformance at a level takes in the lower ones. A higher level is then not part of the report, on an inferred basis.

| # | What changed |
|---|---|
| 1 | `record_standard` keeps the standard as printed, in `printed_name` on the `COVERS` edge. |
| 2 | The program reads `highest_level_named` from the printed name and the cell: the highest level named with no Yes or No beside it. "Level A and AA" and "WCAG 2.1 AA" both give AA. |
| 3 | `standards_statements` writes a `not_included`, `inferred` statement for a level above the highest one named. A Yes or No in a cell still comes first. |

**Proven by reading Euna again through all three stages.** The model passed the row as printed, and the reply said "the row names Level AA with no Yes or No".

| Check | Result |
|---|---|
| Euna | Not reported 32 to 1. The one is 4.1.1 Parsing, which the document does not print. Level AAA is left out by the standards list, inferred. |
| The other nine graphs | No count moved. |
| `_highest_level_named` on nine sample rows | As expected. A row with Yes and No cells gives nothing, and "a Level playing field AA 2.2" gives nothing. |
| All tests | 48 pass. |

**Not done.** A target stated outside the list of standards is not read. Euna also says "evaluated by Accessible Web for WCAG 2.2 AA conformance" under its evaluation methods, and CALIPSO says "evaluated against WCAG 2.1 AA success criteria" in its summary and prints no list of standards. The nine graphs read before this schema hold no `printed_name`, and none of them needs one.

### Done on 2026-12-15: the report's text and an unlisted standard, schema 0.43.0

Three cases were left, each the rule of the step at another place in the document. None has an example among the graphs read to the end, so each is tested on sentences written for it and on the two real sentences the example documents hold.

| Case | What was built |
|---|---|
| A sentence outside the tables names categories | One request finds such sentences in the notes and the evaluation methods. `report_scope()` keeps a category only when the sentence prints its label or its title and no other category of the template shares it. |
| A sentence states the level measured against | The same request returns the level. The program reads the level from the sentence by its own pattern and keeps it only when the two agree. Each higher level is `not_included`, `inferred`, where the standards list settles nothing. |
| The document lists other standards and none of a category's | `standards_statements` writes a `not_included`, `inferred` statement. A document that lists no standard gets none. |

The statements of the first two cases have the source `report_text`. A criterion they cover has the outcome `answered_in_report_text`, which comes after the standards table and before a carried claim. The counts table has a row for it.

**Proven.**

| Check | Result |
|---|---|
| The program's check on 18 sentences | Passes. Given a model that names every category and level, it reaches nothing the sentence does not print. |
| The model with the check, three runs | All 18 right each time. Nine reach nothing, among them Statista's "The Revised 508 Standards incorporate by reference the WCAG 2.0 Level AA Success Criteria". |
| Euna's graph from before 0.42.0, where the standards row was unread | Level AAA is answered by "This application has been evaluated by Accessible Web for WCAG 2.2 AA conformance", inferred. 31 criteria. |
| The two standards-list tests | Pass, with no model. |
| Stage 02 on the ten graphs | No count moved. Each graph's standards list already settles what its text says. |
| All tests | 69 pass. |

**Not done.**

- "Chapter 4" and "Chapter 6" name nothing in an International template, because it also holds Clause 4 and Clause 6. A sentence that says "Chapter 4 of the Section 508 report" is not yet read with its standard.
- The check cannot tell a level a sentence states as its target from one it mentions, or a category a sentence speaks to from one whose label it prints for another reason. The model decides both. One real note says "not fully WCAG 2.1 Level AA compliant", which mentions a level and states no target.
- No graph read to the end needs any of the three, so no count in the test set shows them. CALIPSO has no graph, because the catalog holds no template it fits.
- A sentence in the product description or the legal disclaimer is not read.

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

**Decided by Daniel on 2026-12-15.** A carried claim that a statement of the document contradicts is not written. The conflict is recorded.

### Done on 2026-12-15: points 1, 2 and 6, schema 0.44.0

| # | What changed |
|---|---|
| 1 | No claim is carried to a criterion or a category that a statement says is not applicable, not evaluated, out of the review or not part of the report. The statement is a heading's note, the standards table or the report's text. A `CONTRADICTS_COVERAGE_NOTE` edge from the statement to the coverage note keeps the disagreement, with the number of claims withheld. A statement that the answers are given elsewhere stops nothing. |
| 2 | No claim is carried to a criterion with a row of its own that claims a level or is declared not evaluated. A row that keeps the template's pointer or is blank does not stop a claim. |
| 6 | A row declared not evaluated is carried as not evaluated. The claim has `not_evaluated` true and no result. |

`user_queries/coverage_conflicts.cypher` lists the conflicts. The reader's page prints a line under a category whose statement withholds claims.

**Proven by running stage 02 on the ten graphs read to the end.** No document was read again.

| Document | Carried before | Now | Stopped by an own row | Withheld by a statement | Conflicts |
|---|---|---|---|---|---|
| Revel | 417 | 145 | 88 | 184 | 3 |
| Sage | 408 | 229 | | 179 | 2 |
| Cheqroom | 417 | 0 | | 417 | 6 |
| Wiley Cochrane | 300 | 0 | | 300 | 4 |

Revel's 88 and 184 and Sage's 179 are the figures of issue E1 in the run report. Revel keeps its claims in Clause 9, Clause 11 and Chapter 5, where it prints no statement. Cheqroom and Wiley Cochrane lose every claim, because their standards tables print No for Section 508 and EN 301 549 while their coverage notes say the results apply there.

No count of unclaimed criteria moved. All 76 tests pass. `test/test_carried_claims.py` tests the rule on plain rows, with no graph and no model.

**Not done.**

- Point 6 is tested on plain rows only. No graph in the set carries from a not-evaluated row. Taylor & Francis, which the run report names for it, has no graph.
- A statement about part of a category stops a claim only on a criterion it covers. The targets of carried claims are rows the template prints as pointers or not at all, so no such statement covers one today.
- Points 3, 4, 5 and 7.

**Decided by Daniel on 2026-12-15.** Point 7 is dropped. The graph already carries a claim to each criterion of a span, and no document was found that needs more.

### Done on 2026-12-15: point 3, schema 0.45.0

Stage 02 reads the "Also applies to" lines from the document's own criteria cells, which stage 01 has stored since 0.35.0. `printed_also()` reads a cell line by line under the standard named above the line. A document that prints such lines is read by its own lines only. The template's lines are used when no cell prints any. `CarriedClaim.lines_from` says which.

A line of the document is not held to the measured template. That was the fault of issue E2: Wiley Online Library fits a WCAG template, which prints no such lines, so nothing was carried.

**Proven.** Wiley Online Library was read for the first time. Stage 02 ran on the other ten graphs.

| Document | Lines from | Carried before | Now | Withheld by a statement |
|---|---|---|---|---|
| Wiley Online Library | Document | No graph | 50, all in Clause 9 | 367, in five conflicts |
| Wiley Cochrane | Document | 0 | 74, on 501 and 504.2 | 297 |
| Sage | Document | 229 | 229 | 179 |
| Cheqroom | Document | 0 | 0 | 413 |
| Revel | Template | 145 | 145 | 184 |

Wiley Online Library's headings say Chapter 5, Clause 10 and Clause 11 are not applicable and Chapter 6 and Clause 12 were not evaluated. Its 50 claims in Clause 9 are what the document says it reports. The three documents that print the lines print the same pairs as the template, less a few. Cheqroom's row for 1.2.4 leaves four lines out. No printed line names a criterion the catalog lacks.

Wiley Online Library prints a hollow bullet that the PDF gives as the letter o. The first run read no line for that reason, and the list mark is now dropped.

No count of unclaimed criteria moved in the ten graphs. All 83 tests pass.

**Decided by Daniel on 2026-12-15.** Wiley Cochrane keeps its 74 claims on 501 and 504.2. Its standards table prints No for Section 508, and it prints Section 508 tables with answers all the same. The graph keeps all the data a document presents, so a No in the standards table does not remove a claim in a category the document prints rows for.

**Not done.**

- The disagreement between Wiley Cochrane's standards table and its Section 508 tables is not recorded as a finding.
- A document that prints the lines in some rows and leaves them out of others carries nothing from the rows without. That follows the document, and it is not tested on a real one beyond Cheqroom's row.
- Points 4 and 5.

### Done on 2026-12-15: points 4 and 5, schema 0.46.0

**Point 4, carry by component.** A row that answers by component, such as "Web: Supports", carries only the answers for a component the "Also applies to" line names in its parentheses. The claim keeps those labels in `components`. No claim is written when the line names no component the row answers for. A row with one answer for the whole product is carried whole.

| The line's parentheses | Component |
|---|---|
| (Web) | Web |
| (Non-web document) | Electronic Docs |
| (Software), (Open Functionality Software) | Software |
| (Closed Software), (Closed Functionality Software) | Closed |
| (Authoring Tool) | Authoring Tool |
| (Product Docs), (Support Docs) | None |

**Point 5, a coverage note that leaves something out.** The template's own coverage note supplies what is missing, and the claims that rest on it are `inferred`.

| The note | What it reaches |
|---|---|
| Names a standard and nothing under it. Kudoboard prints "also document conformance with Revised Section 508". | What the templates' notes name under that standard |
| Names chapters and no standard. Mentor Collective 2019 prints "Chapter 5 – 501.1 Scope". | Those chapters in the one standard whose template note names all of them |
| Prints its first line and no more | What the measured template's own note names |

Kudoboard showed one more case. It prints its "Also applies to" line in the heading of each WCAG table and not in the rows: "Also applies to:2017 Section 508, 501 (Web)(Software)". A line in a table's heading now stands for every row under it that has no line of its own. Lines run together are read, and "2017 Section 508" is read as the Revised Section 508.

**Proven.** Kudoboard was read for the first time. Stage 02 ran on the other eleven graphs.

| Document | Carried before | Now | Why |
|---|---|---|---|
| Kudoboard | No graph | 50, on 501, inferred | The note names the standard only. The heading's line names 501. |
| Sage | 229 | 49, all in Clause 9 | Its 55 rows answer for Web only. 180 claims on lines for documents, software and authoring tools are gone. |
| Revel | 145 | 89 | Its rows answer for Web and Mobile App. The 56 claims on the Clause 11 software lines are gone. |
| Wiley Online Library | 50 | 50 | One answer for the whole product |
| Wiley Cochrane | 74 | 74 | One answer for the whole product |

Sage now matches what the plan asked of this step: it keeps the Clause 9 claims and no other. No count of unclaimed criteria moved. All 96 tests pass, 25 of them in `test/test_carried_claims.py` with no graph and no model.

**Not done.**

- Revel's "Mobile App" answers carry nowhere. The label is outside the template's five components, and the program does not read a mobile app as software. Step 4 is where a document's own platforms get a home.
- Mentor Collective 2019's note is tested on its own words only. The document has no graph, because the catalog holds no template for VPAT 2.3.
- A note that prints only its first line is tested on words written for the test. No example document prints one.
- The match from a line's parentheses to a component is a fixed list in `component_of()`. A wording outside it names no component.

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

### Found on 2026-12-12: why the section differs between runs

Three runs of Mentor Collective on one code gave 0, 4 and 12 test configurations and 12, 15 and 13 evaluation items, and disagreed on the legal disclaimer. All 346 row calls and all 63 deviations agreed across the two runs compared.

- **The section is recorded last.** In each run the model records the front page, then every row, and only after about 380 calls goes back for the evaluation section. It records from memory of pages it passed at the start.
- **This document prints the material outside the front page.** The test environments are on pages 4 and 5, before the front page on page 7. The methodology is on pages 44 and 45, after the tables. The "Evaluation Methods Used" field holds only "(see 05.3 - Methodology)".
- **The definitions allowed two readings.** Three unpaired lists of operating systems, browsers and assistive technologies could be zero combinations or twelve.
- **Nothing checked the section.** A row is checked against the catalog. An evaluation call was accepted as passed.

### Found on 2026-12-14: what a review reads from the section

`rubric-core.md` section 5 and `ACR_CHECKS` in `review-matrix.js` ask a fixed list of questions outside the criteria tables. The schema names ten of them under `extensions.custom.review_questions`, each with the file it comes from, and each property says which it answers under `extensions.custom.review_use`.

| Question | Asks | Answered by |
|---|---|---|
| `single_browser_at` | The browsers and the screen readers tested with, counted separately | `TestConfiguration.relation`, `UserAgent.kind`, `AssistiveTechnology.category` |
| `no_methods` | Whether the report names an evaluation method | `EvaluationMethods.printed_text`, kinds `methodology`, `method`, `tool` |
| `author` | An outside firm with its method, the vendor's staff, or nobody named | Kinds `evaluator`, `methodology`, `Report.authorship`, `Evaluator.name`, the methodology properties |
| `age`, `stale` | The evaluation date, or the report date | Kind `evaluation_date`, `Report.report_date` |
| `no_date_or_version` | The report's date and the product version | `Report.report_date`, `Report.product_version` |
| `missing_interface` | The interfaces and platforms covered | `DigitalProduct.kind`, `Environment.name`, kind `scope_included` |
| `carve_outs` | The parts of the product excluded | Kind `scope_excluded` |
| `design_intent_language` | A claim of intent in place of behaviour | Kind `intent_claim` |
| `wrong_edition` | The standards and WCAG version covered | No property marked yet |

The review counts browsers and screen readers and never reads which was paired with which. It does not read the legal disclaimer, or the kinds `commissioner`, `additional_requirement`, `user_involvement`, `technology`, `conformance_target` and `other`. Those kinds stay in the schema, unmarked.

### Done on 2026-12-14: schemas 0.21.0 to 0.29.0

Each schema was tested on Mentor Collective before its commit. The stub was rebuilt at 0.25.0 and at each schema from 0.26.0.

| Schema | Change | Enforced in code |
|---|---|---|
| 0.21.0 | The review questions and `review_use`. The prompt lists the reviewed kinds first. | `test_terms.py` checks each question against `review-matrix.js` |
| 0.22.0 | `method_type`, `AssistiveTechnology.category`, `UserAgent.kind` and `Report.product_version` become recordable | A listed product name settles the category or kind. A version the field does not print is refused. |
| 0.23.0 | `Report.authorship` takes `third_party`, `vendor_staff` or `not_named`. A third party becomes the `Evaluator` node. | `finish_reading` works it out from the `evaluator` items and the owner's name, and records a Decision |
| 0.24.0 | Kind `intent_claim` | None beyond the value list |
| 0.25.0 | A part listed alone is a configuration with the relation `listed`. The legal disclaimer is the text under a heading that says "Disclaimer". | One part is always `listed`. `record_legal_disclaimer` takes the heading and refuses one without the word. |
| 0.26.0 | The edition is recorded from a line or from a sentence. The title is the whole title block, without the repeating page header. | A sentence must hold the words passed as the edition |
| 0.27.0 | `methodology_name`, with the published methodologies and the wordings each is recognised by | The function finds the name in the printed text |
| 0.28.0 | A methodology off the list is `other` and needs the place it can be read: `methodology_source_text` and `methodology_source_kind` | Refused without a place. A web address must hold one. |
| 0.29.0 | `methodology_stages`. A methodology has an identity, a place to read it and rules for more than one stage. ACT Rules leaves the list. | A published methodology takes its stages from the schema. An `other` one needs two, the schema's `minimum_for_other`. |

Decisions taken on the way:

- A section of the vendor's own report counts as a place to read a methodology. The item keeps the kind of place, so a review can weigh a section against a published document.
- The W3C ACT Rules are a method. They are test rules with no rule for the sample or the report.
- The WCAG-EM kinds a review does not read are kept and left unmarked.

Mentor Collective across the runs, each on the code of its row:

| Schema | Configurations | Items | Edition | What the run showed |
|---|---|---|---|---|
| 0.20.0 | 12, all `tested_with` | 13 | Recorded | A legal disclaimer recorded from an unlabelled paragraph |
| 0.21.0 | 4 | 14 | Missed | The Linux exclusion recorded as `scope_excluded` for the first time |
| 0.22.0 | 4 | 13 | Recorded | The four screen readers carry the category `screen_reader` |
| 0.23.0 | 4 | 13 | Recorded | Authorship `not_named` |
| 0.24.0 | 12, all `tested_with` | 16 | Recorded | No intent claim, which is right for this document |
| 0.25.0, two runs | 13 and 13, all `listed` | 14 and 13 | Missed twice | NVDA and JAWS are two entries in the document's own words |
| 0.26.0, two runs | 13 and 13 | 14 and 13 | Recorded twice, as a sentence | The same title in both |
| 0.27.0 | 13 | 14 | Recorded | The "methodology" heading recorded as a method |
| 0.28.0, two runs | 13 and 13 | 16 and 16 | Recorded twice | The same 16 items. The heading is an `other` methodology whose source is section 06.3. |
| 0.29.0, two runs | 13 and 13 | 15 and 16 | Recorded twice | No methodology in either. One run splits "AXE e Lighthouse for Chrome" into two tools. |

From 0.25.0 every run records the same 13 products as test configurations, and no run records a legal disclaimer.

What this leaves of the ten points above:

- **Point 1** is done for `methodology` against `method`. The other kinds have no test of their own yet.
- **Point 4** is done.
- **Point 6** is recordable through the relation and is not checked on a document that prints one.
- **Point 8** is done for the evaluator and the owner. The commissioner is a kind with no rule.
- **Point 9** is measured on one document. Two runs agreed on the items once, at 0.28.0.
- **Points 2, 3, 5, 7 and 10** are open.

### Still to do after 2026-12-14

1. **Read the front matter and the evaluation section in a pass of their own.** A second, short model loop gets the document and only those functions, with no rows in the conversation. This is the test of the late-sweep finding. It is not built.
2. **Run the rest of the test set on 0.29.0.** Every rule above is proven on Mentor Collective and nowhere else. Revel and Sage print real combinations, Kahoot is the repeatability pair, and none has been run.
3. **Check the stages of the five published methodologies against their texts.** They are a reading from memory. Trusted Tester without a sampling rule is the least sure.
4. **Enforce the title rule.** Three of the seven runs since 0.26.0 kept the page header "VPAT REPORT MENTOR COLLECTIVE" in the title. Code can strip the line that repeats at the top of every page, once the write functions are given the document text.
5. **Find the names in the document text.** The schema holds the names of the assistive technologies, browsers and operating systems. Code can find them in the text and tell the model which it has not accounted for.
6. **The ISO form of the report date** is missing from five of the last eight runs, among them both runs on 0.26.0. The commit message of 0.26.0 says both recorded it, which is wrong: both recorded the printed date and neither its ISO form.
7. **Small differences that remain between two runs:** "(last version)" kept or dropped in a part's text, the stated use of a tool, the heading on the two scope notes, the misprinted row "1.5.2.6", and "Supports Supports" on row 1.2.3, which comes from the lost cell boundary of step 11.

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

## A page for checking a graph by eye

Added 2026-12-15, outside the twelve steps. `test/format_acr.py <name> --html` writes one page for a graph to `html_reports/`, and `all --html` writes every graph with an index. The text output is unchanged apart from one string.

- The page opens with the read status, the counts table and the front page fields.
- Each row shows the criteria cell, a badge for each level it claims, the printed cell and the remark.
- A row with no answer has the badge "Not reported" and a note that says which case it is: blank, the template's text, or no row printed.
- Checkboxes filter the rows by level and state. The page says how many rows are shown.

The page and the text output are printed from one list of blocks, so they cannot differ in content. The page was looked at on Sage and Mentor Collective. It was not checked with axe or by keyboard.

### Done on 2026-12-16: the page's words come from the schema, schemas 0.47.0 and 0.48.0

Daniel read the counts on a page and could not tell their meaning. The labels were written in the graph's vocabulary, such as "No answer in a row, claimed through another row".

**Schema 0.47.0.** The schema holds a label and a plain definition for each count, under `extensions.custom.report_counts`, and a heading with a definition for each of three groups, under `report_count_groups`. The page prints the counts by group in a table with the columns Count, How many and What it means. `conformance_counts.cypher` returns an `id` for each row. The page has a "Not reported" tile beside the five levels.

**Schema 0.48.0.** The page takes its other words from the schema too.

- **`report_row_marks`.** The mark on a row that gives no level. A row's state on the page is now the outcome the graph stores, so each outcome has a mark of its own. The marks "Answered outside the row" and "Left out by the standards table" are gone.
- **`report_labels`.** The reader's words for a basis, for a level printed in other words and for the reason a statement gives. A note prints "(the document says so)" where it printed "(resolved)".
- **`report_glossary`.** The terms the page defines in its last section, "Terms used on this page". The legend links to the section.

The page says "answer" where it said "claim", and "the program passes no WCAG answer here" where it said "carried claims are withheld".

**Every description in the schema follows the writing guide.** The 414 descriptions and the 47 value descriptions were rewritten. No description reaches a prompt. The prompts read `extensions.custom.prompt`, which this change leaves alone, so no document needed a second reading. The check for that compares the schema with the committed one after removing each description, and finds no other difference. One fact was corrected on the way: `placement` has the value `in_category`, which the old description left out.

Checks: `test_page_counts.py` compares the count of each outcome with the rows that carry its mark, for every graph. A new test fails when an outcome has no mark, or a basis, fit or statement kind has no label. 98 tests pass and 7 are skipped. The stub was rebuilt and its catalog is unchanged.

Not done: the prompt text under `extensions.custom.prompt` keeps its old wording, because a change there changes the readings. The page still prints three graph values as they are: the read status, the authorship and the kind of a deviation.

## Run time and cost

Added 2026-12-11. This is not in the run report. It comes from timing Mentor Collective September 2025, 46 pages and 411 calls.

### Done on 2026-12-11

- **The database runs inside the process.** Every query started a `relate` CLI process. The `relate-db` package removed that, and the whole run went from 742 seconds to 358.
- **Each turn is recorded.** A `Turn` node holds the turn's seconds, the seconds its calls spent writing, and its token counts. `turns.cypher` reads them.

### Done on 2026-12-12: the conversation is cached

`run_tools` in `app/claude_controller/tools.py` takes `cache_conversation`, which sends a top-level `cache_control`. `ai_controller.run_functions` turns it on.

Mentor Collective September 2025, run twice on 2026-12-12, before and after the change. Costs are from the controller's rate table.

| | Before | After |
|---|---|---|
| Turns, calls | 17, 395 | 17, 403 |
| Input at the full rate | 888,839 | 36 |
| Cache writes | 32,723 | 138,538 |
| Cache reads | 523,568 | 1,366,341 |
| Output | 72,245 | 73,606 |
| Seconds | 350 | 352 |
| Cost | $2.63 | $1.22 |

Each turn after the first reads everything before it and writes between 2,781 and 10,661 tokens. No turn missed the cache, so the 20-position lookback held on turns of up to 31 calls.

### What the timings show

Stage 01 takes 351 seconds over 16 turns. Graph writes take 29 of them. The rest is the model writing 75,176 output tokens, about 183 for each call.

### To do

1. **Write fewer output tokens for each row.** The model copies the whole criteria cell and the whole remark into each call. A function that takes the row's number and reads the cell from the document text would need less. This changes the function contract, so compare a rerun against the current graph.
2. **Read parts of the document in parallel.** One loop for each standard's table, for example. A graph file takes one writer, so the loops must take turns at the file or write to it through one thread.

## Decisions to make before starting

| Step | Decision |
|---|---|
| 3 | How strict is the check that printed text is in the document? |
| 4 | How do `Component` and `DigitalProduct` relate? |
| 5 | Add VPAT 2.3 and earlier templates, or map them? |
| 5 | Does a version-only line declare a template? |
| 7 | Is a carried claim written when the document's notes contradict its coverage note? |
| 9 | Do findings inside a remark belong to stage 02 or to normalize? |
| 10 | Do the original Section 508 standard and WCAG guidelines go into the catalog? |
| Earlier, still open | Does normalize run before or after expand? |
| 0 | Does a batch runner become part of the project? |
| 8 | Is a vendor's verdict on its own conformance an `EvaluationItem` kind or a node of its own? No review question reads it. |
| 8 | Is two the right number of stages for a methodology off the list? |

Decided on 2026-12-14, under step 1: a report with an omission that a function takes is `parsed_with_gaps`. Under step 8: a section of the vendor's own report counts as a place to read a methodology, the ACT Rules are a method, and the WCAG-EM kinds a review does not read are kept.
