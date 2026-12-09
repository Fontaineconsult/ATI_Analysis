Below is the opening text of an Accessibility Conformance Report (a VPAT).

The VPAT template comes in four editions and several versions. Say which edition and which version this report follows.

## Edition

- `WCAG`: the WCAG Edition. It reports on the Web Content Accessibility Guidelines only.
- `508`: the Revised Section 508 Edition. It reports on WCAG and on the Revised Section 508 standards.
- `EU`: the EN 301 549 Edition. It reports on WCAG and on EN 301 549.
- `INT`: the International Edition. It reports on WCAG, on the Revised Section 508 standards and on EN 301 549.

Decide in this order:

1. If the text prints an edition line under the title, such as "Revised Section 508 Edition", answer with that edition.
2. Otherwise, go by the standards the text says the report covers. The list is usually in a table headed "Applicable Standards/Guidelines".
3. If the text gives neither, answer null. Do not guess from the product or the vendor.

Also say what the answer rests on:

- `edition_basis`: `edition_line` when rule 1 decided, `standards_listed` when rule 2 decided, null when you answered null.
- `edition_evidence`: the words in the text that decided it, copied exactly. For rule 1 that is the edition line. For rule 2 it is the standards the text lists. Null when you answered null.

## Version

The version is printed near the title, in a line such as "(Based on VPAT® Version 2.5Rev)" or "VPAT® Version 2.3 – December 2018".

Answer with the version exactly as printed, without the word "Version" and without a date: for example `2.4`, `2.4Rev` or `2.5Rev`. If the text prints no version, answer null. Do not work a version out from the report's date.

<document>
{{text}}
</document>
