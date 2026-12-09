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
| `initialize.cypher` | What stage 00 added, one row per report: hash, status, source file, page count, the skeleton's edition, whether a product exists, product name, and the counts of criteria tables and criteria. |
| `extract.cypher` | What stage 01 added, one row per report: the front page fields and the counts of standards rows, tables, results, not-evaluated criteria, unmatched rows and deviations. |
| `deviations.cypher` | Each place the document departs from the template, by kind. |
| `decisions.cypher` | Each choice a stage made about how to read the document, with its reason. |
| `format_template.cypher` | The template the report is laid out on: the skeleton's edition and version, and what the document names. |
| `format_front_page.cypher` | The front page as recorded: heading lines, labelled fields, and which labels were printed. |
| `format_standards.cypher` | The template's applicable standards rows, with what the document prints for each. |
| `format_tables.cypher` | The criteria tables in document order, with the heading and notes the document prints. |
| `format_rows.cypher` | Every row of every criteria table, with what the document reports for it. |
| `format_unmatched.cypher` | Rows the document prints that have no criterion of their own in the template. |

The `format_*` queries are used by `test/format_acr.py`, which prints a graph as text.
| `runs.cypher` | Each run of each stage: when, which model, how many calls, why it stopped and what it said. |
| `calls.cypher` | Every call of every run, in order: the function or prompt, the values passed and the answer. |
