# 02 Expand

This stage connects what stage 01 recorded.

## Purpose

Stage 01 records the document one printed item at a time. A document also says
things across its items. A remark names a page of the sample. A note under a
heading answers for every criterion of the heading. The standards table says
Level AAA is not part of the report. A sentence before the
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
| A heading's note answers for all its criteria | `(PrintedSection)-[:HAS_STATEMENT]->(SectionStatement)-[:COVERS_CRITERION]->(Criterion)` | Model, one request, and a second for a note about part of a group |
| A statement accounts for a category's missing rows | `(CategoryLayout)-[:ACCOUNTED_FOR_BY]->(SectionStatement)` | Code |
| The standards table leaves a level or a standard out | `(Report)-[:HAS_SCOPE_STATEMENT]->(SectionStatement)-[:COVERS_CRITERION]->(Criterion)` | Code |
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
each criterion the measured template asks for under that heading that no row
claims a level for. A blank row is covered as a missing row is. Those criteria
are no longer silent: the document speaks to them through the heading.

The kind is the reason the note gives. That the table was removed is not a
reason, so the model gives it apart, as `table_removed`. "Table removed as the
product is entirely web-based" is `not_applicable` with `table_removed` true.
A note that says only that the table was removed is `not_included`.

The model also gives each statement an `extent`. A note that speaks to part of
its group, such as a Chapter 5 note about closed functionality only, is kept
as `part_of_group`.

#### The rule for a note about part of a category

A statement answers for a criterion only when its words name a provision of
the template that contains the criterion. A provision is a heading row, which
stands for the criteria numbered under it, or one criterion. A note names a
provision by printing its number, alone or in a range, or by using the words
of its name. A note that describes the product and names nothing, such as
"the product has no video", answers for no criterion.

Two checks apply the rule.

1. A second request asks the model which provisions each such note names, and
   which it takes out, as in "except for 5.1.4". The model picks from the rows
   of the measured template under the note's heading. A statement about part
   of a group is always sent. A statement about a whole group is sent only
   when its note prints a number or holds a name on offer, and the model then
   gives only what the note takes out. The prompt is
   `statement_provisions.prompt.md`.
2. `named()` in `expand.py` keeps a pick only when the note prints the
   provision's number or a number above it, which is `resolved`, or holds
   every word of its name, which is `inferred`. It drops any other pick.

Each kept pick is a `NAMES_PROVISION` edge from the statement. The statement
covers the unclaimed criteria under its provisions, less the excepted ones,
and each `COVERS_CRITERION` edge holds the basis. With no provision named the
statement covers no criterion.

A statement about a whole group covers every unclaimed criterion of its
categories, less those under a provision it excepts, as in "not applicable
except 5.3". It accounts for a category's layout only when it leaves none of
that category's unclaimed criteria out.

The second request is apart from the first because adding the provisions to
the first request changed its answers for other headings between runs.

`test/test_statement_provisions.py` tests the rule on the notes in
`test/statement_cases.json`. It runs the program's check with no model, and
the model with the check when `ACR_MODEL_TESTS=1` is set.

### Standards table statements

Stage 01 reads each "Included In Report" cell into a Yes or a No: one for each
level a WCAG row names, and one for the standard on any other row. This stage
turns them into statements, one for each category of the measured template.
A category is a WCAG level, a Section 508 chapter or an EN 301 549 clause.

| The rows for the category's standard | Statement |
|---|---|
| Any row prints Yes | None. The category is part of the report. |
| No row prints Yes, and one prints No | `not_included`, `resolved` |
| No row names the level, and a row names another level | `not_included`, `inferred` |
| No row prints a Yes or a No, and the highest level a row names is below the category's, as in "WCAG 2.2, Level AA" | `not_included`, `inferred` |
| No row prints a Yes or a No, and a row names the category's level or a higher one | None. The category is part of the report. |
| The document lists other standards and none of the category's | `not_included`, `inferred` |
| The rows state nothing, or the document lists no standard at all | None |

The statement keeps the rows it rests on in `quote` and points at each standard
through `RESTS_ON_STANDARD`. It covers each criterion of the category that no
row claims a level for.

### Statements from the report's text

A sentence outside the tables can speak to a whole category. The text read is
the front-page notes, the evaluation methods and any sentence stage 01
recorded as the conformance target. One request finds the sentences, and
`report_scope()` checks each against its own words. The prompt is
`report_scope.prompt.md`.

| The sentence | Statement |
|---|---|
| Prints a category's label, such as "Chapter 3" or "Level AAA", and no other category of the template has that label or number | The kind the model gives, `resolved` |
| Prints a category's title, such as "Non-Web Documents", and no other category has that title | The kind the model gives, `inferred` |
| States the WCAG level the report was measured against, as in "evaluated for WCAG 2.2 AA conformance" | `not_included`, `inferred`, for each higher level the standards list settles nothing about |

A template that holds Chapter 5 and Clause 5 is one where a document may print
either word for both, so "Chapter 5" names neither. The request is made only
when some text prints a label or a title or names a level. The statement's
source is `report_text`, and it hangs from the report as a standards
statement does.

`test/test_report_text.py` tests the rule on the sentences in
`test/report_text_cases.json`, and tests the two standards-list rows above
with no model.

A criterion that a heading's note and the standards table both cover is counted
under the heading's note.

### What accounts for a category

Stage 01 leaves a `CategoryLayout` node for each category of the measured
template, which says how the document prints it. This stage links the node to
each statement that speaks to the whole category, from a heading's note or from
the standards table. A statement about part of a group is not linked.

A node with missing rows and no link is a gap: the document says nothing that
accounts for those rows. A reader or a page tells the cases apart from the node
and its link, and counts no rows to do it.

### Carried claims

A carried claim rests on three things, and each is a relationship:

| Relationship | Points to |
|---|---|
| `CARRIES` | The printed result. |
| `THROUGH` | The criterion that result was printed for, whose "Also applies to" line names the claimed criterion. |
| `LICENSED_BY` | The coverage note that says the results also document the claimed criterion's standard. |

The "Also applies to" lines are read from the document when it prints them in
its own criteria cells. `printed_also()` reads each cell line by line under the
standard named above the line. A document that prints the lines is read by its
own lines only, so a row where it prints none carries nothing. A line printed
in a table's heading stands for every row under that heading that has no line
of its own. Lines run together with no line breaks are read too. The template's
lines are used when no cell of the document prints any. `lines_from` on the
claim says which of the two it rests on.

A line marked "Does not apply" carries nothing. A template line the measured
template does not print carries nothing. A line of the document is not held to
the template, which is how a document on a WCAG template carries to the
standards its own lines name.

A row the document declares not evaluated is carried as not evaluated. Such a
claim has `not_evaluated` true and no `CARRIES` edge.

A coverage note is read from its own words where it prints a standard's name
and a chapter under it. Three notes leave something out, and the template's
own coverage note supplies it. A claim that rests on one is `inferred`.

| The note | What it reaches |
|---|---|
| Names a standard and nothing under it, as in "also document conformance with Revised Section 508" | What the templates' notes name under that standard |
| Names chapters and no standard, as in "Chapter 5 – 501.1 Scope" | Those chapters in the one standard whose template note names all of them |
| Prints its first line and no more | What the measured template's own note names |

Three things stop a claim.

| What the document does | Result |
|---|---|
| Answers the carried row by component, such as "Web: Supports", and the "Also applies to" line names no component the row answers for | No claim. A line's parentheses say what the target is about: "(Web)", "(Non-web document)", "(Authoring Tool)". |
| Prints a row for the criterion that claims a level or declares it not evaluated | No claim. The document answered the criterion directly. |
| Says the criterion or its category is not applicable, not evaluated, out of the review or not part of the report | No claim, and a `CONTRADICTS_COVERAGE_NOTE` edge from that statement to the coverage note, with the number of claims withheld |

A claim from a row that answers by component carries only the answers for the
components the line names, and keeps their labels in `components`. A row with
one answer for the whole product is carried whole. "(Product Docs)" and
"(Support Docs)" name no component, and a label outside the template's five,
such as "Mobile App", matches no line.

The third row of the table is the document disagreeing with itself: its coverage note says the
results apply there, and its heading, its standards table or its text says the
category is out. The statement stands and the disagreement is kept as a
finding. A statement that the answers are given elsewhere agrees with the
coverage note and stops nothing. `user_queries/coverage_conflicts.cypher`
lists the conflicts, and `test/test_carried_claims.py` tests the rule with no
graph.

### The outcome of each unclaimed criterion

Stage 01 leaves a `LEAVES_UNCLAIMED` edge for each criterion the template asks
an answer for and the report gives none for. The last step of this stage sets
`outcome` on each edge, taking the first that fits.

| Order | Outcome | When |
|---|---|---|
| 1 | Answered by a heading's note | A heading's note about its whole group covers the criterion |
| 2 | Left out by the standards table | A standards table statement covers it |
| 3 | Answered in the report's text | A statement from the report's text covers it |
| 4 | Claimed through another row | A result is carried to it |
| 5 | Not reported | None of the four |

The stored values are those of `LEAVES_UNCLAIMED.outcome` in `neo4j/schema.json`.

The basis is that of the covering edge. A carried claim is `resolved` and the last is `inferred`. The order is set in
`OUTCOMES` in `expand_writes.py` and nowhere else. `conformance_counts.cypher`,
`unreported.cypher` and `test/format_acr.py` read the stored outcome and apply
no rule of their own. `test/test_page_counts.py` checks that the page and the
counts table give the same numbers for every graph in `rl_files/`.

## Verifying the stage

    python verify.py <hash>

It runs `expand.cypher`, `view_mentions.cypher`, `references.cypher`,
`section_statements.cypher`, `carried_claims.cypher` and `runs.cypher`.
`expand.cypher` gives the number of criteria with no claim and the number the
document is silent on.

## Inputs and outputs

| | |
|---|---|
| Input | `rl_files/<hash>.rl` at status `parsed`, from stage 01. |
| Output | The same file with the connections added. The status does not change. |

## Not in this pass

- A level or a standard left out by a stated conformance target, when the standards table says nothing.
- A standard the standards table does not list at all.
- A paragraph at the front of the document that removes several tables at once. No statement comes from it, so those categories show as gaps.

- Which version of the product a statement is about.
- Views that are states of one view, and likely processes.
- A row that stands for a span of criteria, such as "11.1.1.1 through 11.4.1.3".
- Functionality named only in remarks.
