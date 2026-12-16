# Cypher queries

This folder holds the raw Cypher the programs run against a graph file in
`rl_files/`: the stages, each stage's `verify.py` and `test/format_acr.py`.
A query written for a person to ask of a graph is kept in `../user_queries/`.
`queries.py` reads both folders, so a query is asked for by its name alone.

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
| `extract.cypher` | What stage 01 added, one row per report: the front page fields, the declared and matched templates, and the counts of standards, headings, results, not-evaluated criteria, criteria claimed, criteria with a row and no answer, claims outside the declared template, unreported criteria, rows with no criterion and deviations. |
| `evaluation_coverage.cypher` | One row for each kind of thing WCAG-EM 2.0 lists for an evaluation, with how many the document states. A 0 on a parsed report is a thing the document does not state. |
| `test_configurations.cypher` | Each combination the product was tested in, split into its environment, user agent and assistive technology. |
| `evaluation_items.cypher` | Each other thing the document states about its evaluation: evaluator, tool, method and the rest, with its kind and where it was found. |
| `digital_products.cypher` | The product name and each version evaluated under it. |
| `sample.cypher` | Each view of the sample in printed order, with its kind, how it was chosen and the version it is placed in. |
| `processes.cypher` | Each complete process and its steps. No rows means the document names none. |
| `reading_notes.cypher` | Each note on how to read the report, and the template note it copies. |
| `tool_errors.cypher` | Each call of a tool loop that ended in an error, and whether a later call made it good. |
| `omissions.cypher` | Each part of the document the reading left unrecorded, with why and who declared it. |
| `term_definitions.cypher` | Each conformance term with the template's definition, the document's, and the number of claims that point at it. |
| `standing.cypher` | Every claim, with its standing against the declared template and whether it is printed out of its category. |
| `deviations.cypher` | Each place the document departs from the template, by kind. |
| `decisions.cypher` | Each choice a stage made about how to read the document, with its reason. |
| `expand.cypher` | What stage 02 added, one row per report: the connections found, the number of criteria with no claim, and the number the document is silent on. |
| `view_mentions.cypher` | Each result whose remark names a view of the sample. |
| `references.cypher` | Each result whose remark points to other criteria. |
| `section_statements.cypher` | What the document says about all the criteria of a category at once, in a heading's note or in the standards table, with the extent of each statement and how many criteria it answers for. |
| `carried_claims.cypher` | Each criterion claimed through a result printed for another criterion. |
| `expand_*.cypher` | The inputs stage 02 reads: results, views, criteria, sections, unanswered criteria, the standards rows of each category, coverage notes and 'Also applies to' links. |
| `runs.cypher` | Each run of each stage: when, which model, how many calls, why it stopped, what it said and its token counts. |
| `turns.cypher` | Each turn of each model loop: its seconds, the seconds spent in graph writes, its calls and its token counts. |
| `calls.cypher` | Every call of every run, in order: the function or prompt, the values passed and the answer. |
| `format_template.cypher` | The template the report is laid out on: the one the document names, or the best fit. |
| `format_front_page.cypher` | The front page as recorded: heading lines, labelled fields, and which labels were printed. |
| `format_standards.cypher` | The standards the document lists, with what it prints for each and its standing. |
| `format_sections.cypher` | The headings the document prints over its criteria rows, with the categories each names. |
| `format_rows.cypher` | Every row one template asks for, with what the document reports for it. Takes `template`. |
| `format_outside.cypher` | The claims on criteria one template does not ask for, by category. Takes `template`. |
| `format_unmatched.cypher` | Rows with no criterion of their own: in no standard, a repeat, or a number two standards share. |
| `format_layouts.cypher` | How the document prints each category of the measured template, with the headings and notes it prints for it and the statements that account for its missing rows. |
| `format_covered.cypher` | Each criterion a statement answers for, with the kind of statement, its basis, and the heading or the standards rows it comes from. |
| `format_carried.cypher` | Each criterion claimed through results printed for other criteria, with those criteria, the conformance they claim and the basis. |
| `format_mentions.cypher` | For each result, the views of the sample its remark names, each with the basis of the match, and the criteria the remark points to. |
| `format_referred.cypher` | For each result whose remark points to other criteria, what the document reports for each of them. |
| `format_statement_issues.cypher` | For each functional performance row, the results short of full support on the requirements that serve that user need. Takes `terms`. The page no longer reads it, because the document says none of it. It is kept for a later cross-check. |

The `format_*` queries are used by `test/format_acr.py`, which prints a graph as text.
