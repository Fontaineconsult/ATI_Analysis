# Cypher queries

This folder holds the raw Cypher that reads a graph file in `rl_files/`.

## One query per file

Each query is one file named `<name>.cypher`. The file is the query, word for
word. A comment line at the top says what the query returns and names its
parameters.

A query reads its parameters as `$p.<name>`, for example `$p.number`.

## Running a query

From Python:

    from queries import read
    read("<hash>", "initialize")

From a terminal:

    python queries.py <hash> initialize

`read` returns the rows as a list of dicts. The hash is the name of the graph
file without `.rl`.

## Read only

`queries.py` opens the graph file read-only. A query that tries to write is
refused by the database, and a hash with no graph file is an error. Writes stay
in the write functions the stages call.

## The queries

| File | Returns |
|---|---|
| `initialize.cypher` | What stage 00 added, one row per report: hash, status, source file, page count, product name, the size of the catalog, and the number of claims, which is 0. |
| `extract.cypher` | What stage 01 added, one row per report: the front page fields, the declared and matched templates, and the counts of standards, headings, results, not-evaluated criteria, claims outside the declared template, unreported criteria, rows with no criterion and deviations. |
| `standing.cypher` | Every claim, with its standing against the declared template and whether it is printed out of its category. |
| `unreported.cypher` | The criteria the declared template asks an answer for that the document makes no claim on. Uses the matched template when none is declared. |
| `deviations.cypher` | Each place the document departs from the template, by kind. |
| `decisions.cypher` | Each choice a stage made about how to read the document, with its reason. |
| `runs.cypher` | Each run of each stage: when, which model, how many calls, why it stopped and what it said. |
| `calls.cypher` | Every call of every run, in order: the function or prompt, the values passed and the answer. |
| `format_template.cypher` | The template the report is laid out on: the one the document names, or the best fit. |
| `format_front_page.cypher` | The front page as recorded: heading lines, labelled fields, and which labels were printed. |
| `format_standards.cypher` | The standards the document lists, with what it prints for each and its standing. |
| `format_sections.cypher` | The headings the document prints over its criteria rows, with the categories each names. |
| `format_rows.cypher` | Every row one template asks for, with what the document reports for it. Takes `template`. |
| `format_outside.cypher` | The claims on criteria one template does not ask for, by category. Takes `template`. |
| `format_unmatched.cypher` | Rows with no criterion of their own: in no standard, a repeat, or a number two standards share. |

The `format_*` queries are used by `test/format_acr.py`, which prints a graph as text.
