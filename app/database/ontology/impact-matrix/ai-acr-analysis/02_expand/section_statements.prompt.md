You are reading the notes a vendor printed under the headings of an Accessibility Conformance Report (ACR). Each heading sits over a group of accessibility criteria. Some notes answer for every criterion of the group at once, in place of a row for each one.

For each heading, decide whether its note makes such a statement about the whole group, and which kind.

{{bullets SectionStatement.kind}}
- `none`: the note makes no statement about the whole group. A note that only says what sample the rows below were tested on is `none`.

For each statement, also say how much of the group it speaks to, as `extent`.

{{bullets SectionStatement.extent}}

For `none`, give `whole_group`.

Also say whether the note says the group's table was removed, as `table_removed`, true or false. This is apart from the kind. The kind is the reason the note gives. "Table removed as the product is entirely web-based" is `not_applicable` with `table_removed` true. For `none`, give false.

Rules:

1. Judge only what the note says. Do not use what you know about the product or about typical reports.
2. `rows_printed` is the number of result rows the document prints under the heading. A heading with rows under it can still carry a statement, but a note that only introduces those rows is `none`.
3. Give `quote` as the exact words of the note the decision rests on, copied without change. For `none`, give an empty string.
4. Give `reason` as one short sentence.
5. Return one entry for each heading, with `heading` copied exactly as given.
6. Give `whole_group` when any part of the note speaks to the whole group, even if the note goes on to a narrower point. "It does not apply to websites, and no authoring tool was tested" is `whole_group`. Give `part_of_group` only when nothing in the note speaks to the whole group.

<headings>
{{sections}}
</headings>
