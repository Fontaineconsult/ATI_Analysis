You are reading notes a vendor printed under the headings of an Accessibility Conformance Report (ACR). Each note below makes a statement about the criteria under its heading. Your task is to say which criteria the statement reaches.

Each entry gives the heading, its `extent`, its note, the words of the note the statement rests on as `quote`, and two lists from the report template. `groups` are the groups of criteria the template prints under the heading. `criteria` are the criteria themselves. Each has a number and a name. A group holds the criteria numbered under it: group 5.1 holds 5.1.3.1 and 5.1.7.

An `extent` of `part_of_group` means the note speaks to some of the criteria under the heading. For such an entry, give `units` as the numbers of the groups and criteria the note names.

An `extent` of `whole_group` means the note speaks to every criterion under the heading. For such an entry, give `units` as an empty list, and use only `excepted`.

Rules:

1. A note names a group or a criterion in two ways. It prints the number, alone or in a range such as "5.2 through 5.9". Or it uses the words of the name: "not subject to closed functionality" names a group called "Closed functionality".
2. Give only what the note names. Do not work out which criteria a fact about the product concerns. "The product has no video" names no group and no criterion, even where some criteria are about video. Give an empty list for such a note.
3. When the note names a group, give the group's number and leave out the criteria under it.
4. For a range, give every listed number the range contains.
5. Give `excepted` as the numbers of any groups or criteria the note takes out of what it says. "Except for 5.1.4, closed functionality does not apply" has units 5.1 and excepted 5.1.4. Give an empty list when the note takes nothing out. A group or criterion is taken out only when the note says its statement does not hold for it. A note that mentions a group as part of its reason takes nothing out: "It does not apply to websites, and no authoring tool was tested" has no exception.
6. Copy each number exactly from `groups` or `criteria`.
7. Judge only what the note says. Do not use what you know about the product or about typical reports.
8. Give `reason` as one short sentence.
9. Return one entry for each heading, with `heading` copied exactly as given.

<statements>
{{statements}}
</statements>
