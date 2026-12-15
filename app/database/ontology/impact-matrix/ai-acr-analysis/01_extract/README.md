# 01 Extract

This stage reads the ACR and records what it prints. A model does the reading.

## Purpose

The stage turns the document into graph data without judging it. It records
the vendor's account: the front page fields, the standards the report covers,
the test process it discloses, and one reported result for each criterion the
document reports on. Everything recorded here is a claim by the vendor. Whether
a claim is true is a question for a later stage.

## The absence rule

A value is written only when the document prints it. The model is never asked
to fill a field, and no field has a default. A criterion with no reported
result is a criterion the document reports nothing for. A front page field with
no value is a field the document left empty.

This rule is what lets the graph answer "what is missing". It holds only for a
report whose status is `parsed`.

## How to run it

    python extract.py path/to/acr.pdf

The file must have been through stage 00. Each call the model makes is printed
as it happens, with the sentence the function answered.

## How the model writes

The model does not write Cypher. It calls the write functions in `writes.py`.
Each function does one action and runs fixed Cypher, kept as constants at the
top of that file. One call writes one thing: one front page field, one
standards row, one heading, one reported result.

Each function has its own signature, and the signature is all the model can
pass. It cannot pass a label, a property name or a statement. The graph file
and the report id are fixed by the stage before the model sees the functions.

A function answers with a sentence. It says what was written, or why nothing
was written and which function to call instead. When it notes a deviation, it
states what the document prints, what the template holds in that place, and
the kind of deviation recorded. A row whose number no standard in the catalog
holds is refused by `record_reported_result`, and the model is told to send it
to `record_unmatched_row`.

| Function | Writes |
|---|---|
| `record_title`, `record_edition`, `record_template_version` | One part of the report heading. The title is every line of the title block. The edition is recorded as a line of its own or from inside a sentence, and the function keeps which. |
| `record_name_of_product_version`, `record_report_date`, `record_contact_information`, `record_notes` | One labelled front page field, and that the label was printed. |
| `record_not_recorded` | One part of the document the model leaves unrecorded, and why. A part a function takes makes the report `parsed_with_gaps`. |
| `record_not_an_acr` | Ends the reading of a file that is not a conformance report, with the status `not_an_acr`. |
| `record_legal_disclaimer` | The text under a "Legal Disclaimer" heading. It takes the heading and refuses one that does not say "Disclaimer". |
| `record_product_description` | The product's description. |
| `record_evaluation_methods` | The whole "Evaluation Methods Used" field as printed. |
| `record_test_configuration` | One combination the product was tested in, split into its environment, user agent and assistive technology. |
| `record_evaluation_item` | One other thing the document states about its evaluation, with its kind. |
| `record_vendor_name` | The vendor's name. |
| `record_digital_product` | One version of the product the document reports on by itself, such as "Web" or "Mobile App". |
| `record_sample_set` | The sentence that states what was sampled. |
| `record_view` | One page, screen, document, component or video the sample lists. |
| `record_process`, `record_process_step` | One complete process the document names, and its steps in order. |
| `record_term_definition` | The document's definition of one conformance term. |
| `record_reading_note` | One note that tells the reader how to read the report, such as what the tables also cover. |
| `record_standard` | One row of the applicable standards table. The program reads the cell into a Yes or a No for each level it names, or for the standard. It keeps the standard as printed, and reads the highest level the row names with no Yes or No, as in "WCAG 2.2, Level AA". |
| `record_criteria_heading` | One heading the document prints over criteria rows, and its notes. |
| `record_reported_result` | One result for one criterion, with each conformance level its cell claims. |
| `record_not_evaluated` | That one criterion is declared not evaluated. |
| `record_unmatched_row` | One row with no criterion of its own: no number, a number no standard holds, or a repeat. |
| `finish_reading` | The template the document names, the template that fits best, the standing of every claim, and the status `parsed`. |

## How a row finds its criterion

The graph file holds a catalog: every criterion of WCAG, Revised Section 508
and EN 301 549 that any VPAT template asks for. No criterion is attached to the
report in advance. A row claims a criterion when the document reports on it.

A row is looked up by its number across the whole catalog, never only in the
template the document names. A Section 508 provision in a report that names
the WCAG edition is recorded against the real provision.

A number alone is not trusted where two standards use it. Then the heading the
row is printed under decides, and after that the criterion's name in the
printed cell. When neither decides, the row is kept with no criterion and an
`ambiguous_row` deviation names the candidates.

Each claim carries two marks on its relationship:

| Mark | Meaning |
|---|---|
| `standing` | Whether the template the document names asks for the criterion. |
| `placement` | Whether the row is printed under a heading for the criterion's own category. |

The values of each mark are defined in `neo4j/schema.json`, under
`HAS_REPORTED_RESULT.standing` and `HAS_REPORTED_RESULT.placement`.

## How a conformance level is read

Every claim points at one of the five levels the template defines. A query for a
level then means the same thing in every graph, whatever words a vendor prints.

The row keeps its Conformance Level cell whole, as printed, in `conformance_text`.
The levels read from the cell are its `CLAIMS_CONFORMANCE` edges. Each edge keeps
the words printed for that level and says in `fit` how the level was read.

- **A cell that answers for each component is one row with one claim for each.**
  "Web: Supports Electronic Docs: Partially Supports" gives two claims. Each names
  its component. A label the template does not have, such as "Mobile App", is
  kept as printed and noted as a deviation.
- **The code reads a level when it can.** It reads the template's own term, a
  known wording of it such as "N/A", and a VPAT 1.x term such as "Supports with
  Exceptions". The wordings and the level each is read as are listed in the
  schema, beside `CLAIMS_CONFORMANCE.fit`.
- **The model fits the rest.** For any other words the function writes nothing
  and asks for `best_fit`. The model calls again with the template level that
  says the same thing. Text that states no level gets no claim.

A level read from words that are not the template's is noted once for each
wording, as a `term_outside_template` deviation with the level it was read as.
No claim points at a term the vendor made up.

## Claimed, printed with no answer, and no row

A criterion is in one of three states, and a reviewer asks a different question for each.

- **Claimed.** A row claims a conformance level for it, or declares it not evaluated.
- **Printed with no answer.** The document prints the row and gives no level in it. The cell is blank, or its text
  states no level, or it holds template text that belongs in another kind of row.
- **No row.** The document prints nothing for it. Stage 02 then looks for a heading's note or a carried claim before
  the criterion counts as not reported.

The counts table and the page call the last two **not reported**, since neither answers the criterion. The
difference is kept on the row and in the deviations. Template text where an answer is due is a
`template_text_as_answer` deviation. A row the document does not print is noted when the reading ends, against the
template the document names or the best fit:

- `row_omitted` for a criterion whose table has other rows.
- `row_omitted` for a category, with the number of rows in `count`, when the heading is printed with no row under it.
- `section_omitted` for a category, with the number of rows in `count`, when the document prints neither.

Before the deviations, `finish_reading` writes a `CategoryLayout` node for each
category of that template. It says how the document prints the category: as a
table, as a heading with no rows, or not at all. It keeps the number of answer
rows the template asks for and the number the document prints, and it links to
each heading the document prints for the category. The three deviations above
are written from the node. Why rows are missing is not on the node. Stage 02
links it to the statement that accounts for them.

Last, `finish_reading` writes a `LEAVES_UNCLAIMED` edge from the report to each
criterion that template asks an answer for and the report gives none for. The
edge's `row` says what the document prints for the criterion: a blank cell, the
template's own text, other words that state no level, or no row. Stage 02 adds
the outcome to the edge. Every count of unanswered criteria reads these edges.

A row that keeps the template's own text for a row that takes no answer, such as "Heading cell - no response
required", is none of the three. It is not counted as a claim. The template is fitted on the answer rows the
document prints, whether or not each gives an answer, since a printed row shows which template was used.

Three deviations come from template text. `template_text_wording` notes template text in other words, such as
"See WCAG 2.2 section". `template_text_as_answer` notes template text in a row that takes an answer.
`instruction_not_followed` notes an answer in a row no template takes an answer for.

## Printed text is checked against the document

Every argument whose name ends in `_text` holds text the document prints, apart from `what_text` and `why_text`,
which hold the model's own words. Before a call reaches its write function, each such value is looked for in the
document's text. A value that holds words the text does not is refused, and the answer names the words.

- **The comparison reads letters and digits only.** Spacing, punctuation, list marks, line breaks and page breaks
  are set aside, so a value joined across lines or pages passes.
- **Every run of ten letters and digits must be in the text.** A summary, a "..." standing for a table or a note
  of the model's own is caught. A short joining word the model adds between two printed pieces is not.
- **A value refused twice is let through the third time.** An `Omission` of kind `text_not_in_document` then says
  the graph holds words the text does not, and the report ends as `parsed_with_gaps`.

The row functions also refuse a criteria cell passed short. A cell is short when a template's cell starts with it
and the document prints the template's next words right after it. The cell is kept on the row as
`criteria_cell_text`. The two numbers, the run length and the count of refusals, are in the schema beside
`Omission.kind`.

## How the evaluation is recorded

The kinds follow the W3C WCAG Evaluation Methodology (WCAG-EM) 2.0, which lists
what an evaluation report documents. None is required of a vendor. A kind with
no item on a parsed report is a thing the document does not state, and a review
scores that absence. `evaluation_coverage.cypher` lists the count for each kind.

| Recorded as | What |
|---|---|
| `EvaluationMethods` | The "Evaluation Methods Used" field in full. |
| `TestConfiguration` | One tested combination, such as "Windows 11/Google Chrome/JAWS 2023", or one operating system, browser or assistive technology listed alone. |
| `Environment`, `UserAgent`, `AssistiveTechnology` | The parts of a combination. Each is held once for a report and shared by the combinations that print it. |
| `SampleSet`, `View` | The sample statement and each thing the sample lists. A view's kind is recorded only when the document says what the entry is. |
| `Process` | A complete process the document names, with ordered steps to views. |
| `EvaluationItem` | Anything else, with its kind. The kinds are the values of `EvaluationItem.kind` in `neo4j/schema.json`. |

Each part has a `name` chosen from a list in `neo4j/schema.json`, such as
`Chrome` for "Google Chrome". A product outside the list is kept as printed
with no name. The functions read the lists from the schema through `terms.py`
and refuse a value outside them, because the database does not. The lists and
the text that describes each value in a function's docstring are filled in
from the schema, so the model is told what the schema holds.

The model looks for these in the whole document. An evaluator named in the
front page Notes is recorded with `found_in` set to `notes`.

## The product and its versions

`ProductName` is the product as the report names it. Under it sits at least one
`DigitalProduct`: one for each version the document reports on by itself. When
the document names no version, `finish_reading` adds one with no printed text,
which stands for the product as a whole.

## What `finish_reading` works out

1. The declared template. The printed edition line and version must together
   name one template of the catalog. A document that prints a version and no
   edition declares none.
2. The matched template. Among the templates of the printed version, or all of
   them when no version is held, the one whose rows best fit the claims.
3. The standing of every claim and every listed standard, against the declared
   template.
4. How many criteria are unreported, against the declared template, or the
   matched one when none is declared.

The first two are kept as `Decision` nodes with their reasons. A review starts
from the declared template: whether the vendor did what that template asks.

## The prompt

`extract.prompt.md` is the prompt. The document text is put in at
`{{document}}`. `document.py` in the core folder turns the file into text, with
a `[page N]` line before each page of a PDF.

## The AI controller

The stage does not call a model provider directly. It hands plain Python
functions to `ai_controller.run_functions`, which lets the model call them
until it stops. Another controller can replace it without a change to this
stage.

## Verifying the stage

    python verify.py <hash>

It runs `extract.cypher`, `evaluation_coverage.cypher`, `test_configurations.cypher`, `evaluation_items.cypher`, `digital_products.cypher`, `sample.cypher`, `processes.cypher`, `reading_notes.cypher`, `term_definitions.cypher`,
`decisions.cypher`, `deviations.cypher` and `runs.cypher` from `cypher_queries/`.
`standing.cypher` lists every claim with its standing, and `unreported.cypher` in `user_queries/`
lists the criteria the template asks for that the document makes no claim on.

## What the functions record on their own

- A row that says the criterion was not evaluated creates no result. The report
  gets a `DECLARES_NOT_EVALUATED` edge to the criterion.
- Each place the document departs from the template becomes a `Deviation` node.
  Examples are a criteria cell worded differently, a conformance term outside
  the template's five, and a row that fits no criterion of any standard.

## Inputs and outputs

| | |
|---|---|
| Input | `rl_files/<hash>.rl` at status `parsing`, from stage 00 or from an earlier run that was cut off. |
| Input | The ACR file. |
| Output | The same file with the report filled in, at the status that says how the reading ended. |

## How a run ends

The report's status says how the reading ended. The schema defines each
status, under `Report.read_status`. A stage that ends with the report still
being read raises an error, so `stage_controller.run` publishes the stage as
failed.

**Read in full.** `finish_reading` was accepted and no part that a function
takes was left out. The status is `parsed`.
This is the one status under which absence is a finding.

**Read with gaps.** `finish_reading` was accepted with a part left unrecorded.
Each part is an `Omission`, and the status says the reading has gaps.
Nothing is concluded from the absence of those parts.

**Not a report.** The model called `record_not_an_acr`. Its reason is kept as a
`Decision`, and the reading stops there.
Stage 02 does not run.

**Failed.** The model stopped without either call. What it said is kept as a
`Decision`, and the stage raises.
The report is marked as failed and is not carried on.

**Cut off.** The run reached the output cap or used up its turns. The stage
raises and the report stays as it was, still being read.
The next run carries on from the last row.

## The row check

Before the model reads, the stage finds each criterion number of the catalog
that starts a line of the text with a title after it. The list is kept on the
report as `rows_in_text`. `finish_reading` refuses to finish while one of those
numbers has no row recorded, and it lists them. The model records the rows, or
passes a number that is not a row in `not_rows`. After three refusals the
reading is finished with the remaining rows named in an `Omission`.

The check covers rows only. Nothing checks the front page or the evaluation
section against the text.

## What a reading leaves out

The model declares each part it does not record with `record_not_recorded`. A
part that a function takes leaves a gap. Content about the product that no
function takes is noted with the kind `no_function` and leaves the status
alone. The program writes an `Omission` too: for rows the check found
unrecorded, and for a call that ended in an error.

A part declared as not recorded is taken on the second call, not the first. The first answer sends the model
back to record the part and says that length is no reason to leave it out. The same call made again is taken.
At most four parts in a reading are sent back this way.
`finish_reading` is then held once. It lists the parts that were sent back and not declared again, and asks the
model to record each or declare it. Nothing can check that such a part was recorded. A `parts_sent_back` decision
keeps the list, so a reviewer can see what the model first meant to leave out.

## When a call fails

A call can name a function the model was not given, pass input that does not
fit, or reach a function that raises. The model is sent the error and the run
carries on. Each such call is a `ToolError` node on the run. One that no later
call made good becomes an `Omission`, and the report cannot be `parsed`.

## When a run is cut off

Each turn the model writes has an output cap. The prompt tells the model to
make no more than 30 calls in one turn, which keeps a turn well under the cap.
Each call is written to the graph as soon as the model finishes it. A turn
that still reaches the cap ends the run, and so does a loop that uses up its
turns. The calls made before the cut are kept and the report stays at
`parsing`.

Running the stage again carries on. The model is told how many calls of each
function the earlier run recorded and which criteria row it recorded last, and
it goes on from the row after. The write functions refuse a repeat.

