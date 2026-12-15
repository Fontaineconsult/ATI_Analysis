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
| `conformance_counts.cypher` | How many of each answer the document gives, one row per answer. The claims at each of the template's five levels, the claims read from words that are not the template's, the criteria declared not evaluated, and the criteria answered outside their row. The last row, `Not reported`, counts the criteria the template asks an answer for that get none: the row is blank, holds the template's own text, or is not printed. Which of the three applies is on the row and in the deviations. |
| `unreported.cypher` | The criteria the declared template asks an answer for that the document makes no claim on, one row each. Uses the matched template when none is declared. |

`test/format_acr.py` prints `conformance_counts` as a table under its header.
