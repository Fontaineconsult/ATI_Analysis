You are reading the text an Accessibility Conformance Report (ACR) prints outside its tables: its notes and its account of how the product was evaluated. Some of these sentences say something about a whole category of the report at once. Your task is to find them.

The categories of the report are listed below by name. A category is a WCAG level, a chapter of Section 508 or a clause of EN 301 549.

Return one entry for each sentence that does one of two things.

**It speaks to one or more whole categories by name.** "The tables for Chapter 4 and Chapter 6 were removed because the product is a website" speaks to two categories. Give their names in `categories`, copied exactly from the list, and give `kind`.

{{bullets SectionStatement.kind}}

Give `table_removed` as true when the sentence says the category's table was removed. This is apart from the kind, which is the reason the sentence gives.

**It states the WCAG level the report was measured against.** "The product was evaluated for WCAG 2.2 AA conformance" states Level AA. Give `target_level` as that level. A sentence that mentions a level for another purpose states no target: "Section 508 incorporates WCAG 2.0 Level AA by reference" is not about what this report measured.

Rules:

1. Give `quote` as the exact words of the sentence, copied without change.
2. A sentence that names no category gets an empty `categories` list and a `kind` of `none`. A sentence that states no target level gets a `target_level` of `none`.
3. Give only categories the sentence names, by a label such as "Chapter 4" or "Level AAA" or by the words of a title such as "Hardware". Do not work out which categories a fact about the product concerns. "The product has no hardware components" names no category.
4. Leave out every sentence that does neither of the two things. Return an empty list when no sentence does.
5. Judge only what the text says. Do not use what you know about the product or about typical reports.
6. Give `reason` as one short sentence.

<categories>
{{categories}}
</categories>

<texts>
{{texts}}
</texts>
