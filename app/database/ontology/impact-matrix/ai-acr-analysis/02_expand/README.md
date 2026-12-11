# 02 Expand

This stage connects what stage 01 recorded.

## Purpose

Stage 01 records the document one printed item at a time. A document also says
things across its items. A remark names a page of the sample. A note under a
heading answers for every criterion of the heading. A sentence before the
tables says the results also stand for another standard. This stage reads the
whole record and writes those connections.

It reads the graph file. It never reads the document.

## The basis rule

Everything this stage writes carries a `basis`.

| `basis` | Meaning |
|---|---|
| none | Written by stage 01 from the printed text. It is what the document states. |
| `resolved` | The document points at something, and this stage found what it points at. |
| `inferred` | This stage concluded it from the whole. The document does not say it. |

A query for the vendor's own account leaves out anything with a basis.

## How to run it

    python expand.py path/to/acr.pdf

The file must have been through stage 01, and its status must be `parsed`. The
stage can be run again. It first removes what it wrote before.

## What this first pass connects

| Connection | Written as | Made by |
|---|---|---|
| A remark names a view of the sample | `(ReportedResult)-[:NAMES_VIEW]->(View)` | Code |
| A remark points to other criteria | `(ReportedResult)-[:REFERS_TO]->(Criterion)` | Code |
| A heading's note answers for all its criteria | `(PrintedSection)-[:HAS_STATEMENT]->(SectionStatement)-[:COVERS_CRITERION]->(Criterion)` | Model, one request |
| A coverage note names other standards | `(ReadingNote)-[:EXTENDS_TO_CATEGORY]->(ConformanceCategory)` and `-[:EXTENDS_TO_CRITERION]->(Criterion)` | Code |
| A result is carried to a criterion it also applies to | `(Criterion)-[:HAS_CARRIED_CLAIM]->(CarriedClaim)` | Code |

### Views

A view is named when the remark prints its name in quotation marks. The same
name is `resolved`. A quoted name that is the start of exactly one view's name
is `inferred`, such as "Download" for the view "Download Revel App". A name
with no quotation marks is not matched, because many views have everyday names
such as "Search" and "Help".

### References

A remark points to a criterion when it prints the criterion's number, such as
"as disclosed in Table 1: 1.1.1, 1.3.1". A span such as "11.5.2.5 through
11.5.2.17" points to each criterion in it. A number two standards use is left
out.

### Section statements

The model is given each heading with its note and the number of rows printed
under it. It answers with one kind for each heading, or none. The kinds are
the values of `SectionStatement.kind` in `neo4j/schema.json`, and the prompt,
`section_statements.prompt.md`, is told them from there.

An answer is kept only when its quote is in the note. The statement then covers
each criterion the measured template asks for under that heading that has no
row. Those criteria are no longer unreported: the document speaks to them
through the heading.

### Carried claims

A carried claim rests on three things, and each is a relationship:

| Relationship | Points to |
|---|---|
| `CARRIES` | The printed result. |
| `THROUGH` | The criterion that result was printed for, whose "Also applies to" line names the claimed criterion. |
| `LICENSED_BY` | The coverage note that says the results also document the claimed criterion's standard. |

A line marked "Does not apply" carries nothing. A line the measured template
does not print carries nothing.

## Verifying the stage

    python verify.py <hash>

It runs `expand.cypher`, `view_mentions.cypher`, `references.cypher`,
`section_statements.cypher`, `carried_claims.cypher` and `runs.cypher`.
`expand.cypher` splits the criteria with no row into those a section statement
covers, those with a carried claim, and those the document is silent on.

## Inputs and outputs

| | |
|---|---|
| Input | `rl_files/<hash>.rl` at status `parsed`, from stage 01. |
| Output | The same file with the connections added. The status does not change. |

## Not in this pass

- Which version of the product a statement is about.
- Views that are states of one view, and likely processes.
- A row that stands for a span of criteria, such as "11.1.1.1 through 11.4.1.3".
- Functionality named only in remarks.
