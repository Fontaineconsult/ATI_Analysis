# User queries

This folder holds the Cypher a person asks of a graph file in `rl_files/`.
No stage reads a query in this folder to decide what to do next. The queries
the programs run are kept in `../cypher_queries/`.

The rules are those of `../cypher_queries/README.md`. Each query is one file
named `<name>.cypher`. A comment at the top says what it returns. Parameters
are read as `$p.<name>`. The graph file is opened read-only.

## Running a query

From a terminal, in `ai-acr-analysis/`:

    python queries.py <hash> conformance_counts

From Python:

    from queries import read
    read("<hash>", "conformance_counts")

A name is used in one folder only, so the folder is never part of the name.

## The queries

| File | Returns |
|---|---|
| `conformance_counts.cypher` | How many of each answer the document gives, one row per answer. The claims at each of the template's five levels, the claims read from words that are not the template's, the criteria declared not evaluated, and the criteria with no claim. Each of those is counted once, by the outcome stage 02 stores on its `LEAVES_UNCLAIMED` edge: answered by a heading's note, left out of the report by the standards table, answered in the text of the report, claimed through another row, or `Not reported`. A criterion is not reported when its row is blank, holds the template's own text or is not printed, and the document speaks to it nowhere else. A graph with no template gives null for these rows, because the number is not known. |
| `category_layouts.cypher` | How the document prints each category of the template, one row per category: as a table, a heading with no rows, or not at all. Each row says what accounts for missing rows, the reason given, and whether a note says the table was removed. A category with missing rows and nothing that accounts for them is a gap. |
| `coverage_conflicts.cypher` | Where the document disagrees with itself: a statement says a category is out and the coverage note says the report's results answer for it. One row for each pair, with the number of carried claims withheld. |
| `unreported.cypher` | The criteria the declared template asks an answer for that the document makes no claim on, one row each, with what the document prints for its row, the outcome stage 02 stored for it, and how the document prints its category. Uses the matched template when none is declared. |

Each row of `conformance_counts` has an `id`. The schema holds a label and a
plain definition for each id, under `extensions.custom.report_counts`, and a
heading with its own definition for each group of counts, under
`report_count_groups`. Both are written for a person who has not read the
schema. `terms.report_counts()` returns them. The query repeats the label in
`answer`, and `test/test_page_counts.py` fails when the two differ.

`test/format_acr.py` prints the counts under its header, in their groups, each
with its definition. A new count needs an entry in the schema before the page
can print it.

The schema holds the page's other words in the same place. `report_row_marks`
holds the mark on a row that gives no level, and a mark that matches a count
takes the count's definition. `report_labels` holds the reader's words for a
basis, for a level printed in other words and for the reason a statement
gives. `report_glossary` holds the terms the page defines in its last
section. `terms.report_row_marks()`, `terms.report_labels(kind)` and
`terms.report_glossary()` return them.
