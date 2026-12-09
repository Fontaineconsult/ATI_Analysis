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
standards row, one table heading, one reported result.

Each function has its own signature, and the signature is all the model can
pass. It cannot pass a label, a property name or a statement. The graph file
and the report id are fixed by the stage before the model sees the functions.

A function answers with a sentence. It says what was written, or why nothing
was written and which function to call instead. When it notes a deviation, it
states what the document prints, what the template holds in that place, and
the kind of deviation recorded. A row whose number the
skeleton does not hold is refused by `record_reported_result`, and the model is
told to send it to `record_unmatched_row`.

| Function | Writes |
|---|---|
| `record_title`, `record_edition`, `record_template_version` | One line of the report heading. |
| `record_name_of_product_version`, `record_report_date`, `record_contact_information`, `record_notes` | One labelled front page field, and that the label was printed. |
| `record_legal_disclaimer` | The legal disclaimer. |
| `record_product_description` | The product's description. |
| `record_evaluation_methods` | The test process the document discloses. |
| `record_vendor_name` | The vendor's name. |
| `record_standard` | One row of the applicable standards table. |
| `record_criteria_table` | One criteria table heading and its notes. |
| `record_reported_result` | One result for one criterion, with the conformance level it claims. |
| `record_not_evaluated` | That one criterion is declared not evaluated. |
| `record_unmatched_row` | One row with no criterion of its own: no number, an unknown number, or a repeat. |
| `finish_reading` | The status `parsed`, and the link to the template edition. |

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

It runs `extract.cypher` and `deviations.cypher` from `cypher_queries/`.

## What the functions record on their own

- A row that says the criterion was not evaluated creates no result. The report
  gets a `DECLARES_NOT_EVALUATED` edge to the criterion.
- Each place the document departs from the template becomes a `Deviation` node.
  Examples are a criteria cell worded differently, a conformance term outside
  the template's five, and a row that matches no criterion.

## Inputs and outputs

| | |
|---|---|
| Input | `rl_files/<hash>.rl` at status `parsing`, from stage 00. |
| Input | The ACR file. |
| Output | The same file with the report filled in, at status `parsed`. |

## When the document cannot be read

The model is told not to call `finish_reading` when it could not read the
document or part of it. The report then stays at `parsing`, and the model says
what it could not read. A report at `parsing` makes no claim about absence.
