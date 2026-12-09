You are reading the notes a vendor printed under the headings of an Accessibility Conformance Report (ACR). Each heading sits over a group of accessibility criteria. Some notes answer for every criterion of the group at once, in place of a row for each one.

For each heading, decide whether its note makes such a statement about the whole group, and which kind.

- `not_evaluated`: the criteria of the group were not evaluated.
- `not_applicable`: the criteria of the group do not apply to the product. A note that says the product is not the kind of thing the group is about says this.
- `not_reviewed`: the part of the product the group concerns was left out of the review.
- `refers_elsewhere`: the answers for the group are given in another part of the report.
- `none`: the note makes no statement about the whole group. A note that only says what sample the rows below were tested on is `none`.

Rules:

1. Judge only what the note says. Do not use what you know about the product or about typical reports.
2. `rows_printed` is the number of result rows the document prints under the heading. A heading with rows under it can still carry a statement, but a note that only introduces those rows is `none`.
3. Give `quote` as the exact words of the note the decision rests on, copied without change. For `none`, give an empty string.
4. Give `reason` as one short sentence.
5. Return one entry for each heading, with `heading` copied exactly as given.

<headings>
{{sections}}
</headings>
