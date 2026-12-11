# Standards sources

The published copies of the standards the catalog is read from. The readers in
`../neo4j/` turn each one into a JSON file, and `build_stub.py` builds the stub
from those files.

| File | Standard | Fetched from | Reader | Output in `../neo4j/` |
|---|---|---|---|---|
| `ecfr-title36-part1194.xml` | Revised Section 508, 36 CFR Part 1194 | `https://www.ecfr.gov/api/versioner/v1/full/2026-01-01/title-36.xml?part=1194` | `read_508.py` | `section-508-provisions.json` |
| `fr-2017-00395-rule.xml` | The final rule with its preamble, 82 FR 5790 (January 18, 2017) | The `<RULE>` for Part 1194 cut out of `https://www.govinfo.gov/content/pkg/FR-2017-01-18/xml/FR-2017-01-18.xml` | `read_508.py` | `section-508-provisions.json` |
| `en_301549v030201p.pdf` | EN 301 549 V3.2.1 (2021-03) | `https://www.etsi.org/deliver/etsi_en/301500_301599/301549/03.02.01_60/en_301549v030201p.pdf` | `read_en_301_549.py` | `en-301-549-v3.2.1-clauses.json` |
| `en_301549v030101p.pdf` | EN 301 549 V3.1.1 (2019-11) | `https://www.etsi.org/deliver/etsi_en/301500_301599/301549/03.01.01_60/en_301549v030101p.pdf` | `read_en_301_549.py` | `en-301-549-v3.1.1-clauses.json` |
| `wcag22.html` | WCAG 2.2 | `https://www.w3.org/TR/WCAG22/` | `read_wcag.py` | `wcag-2.2-criteria.json` |

All five were fetched on 2026-12-11. The eCFR request needs an
`Accept-Encoding` header that permits compression (`curl --compressed`).

The two EN 301 549 PDFs are ETSI's and are not committed. Download them from
the addresses above before running `read_en_301_549.py`.

## What is read

- Section 508: Appendix C, Chapters 3 to 6. Chapters 1 and 7 are left out.
- Section 508 Appendix A, Chapter 2: the scoping section for each of those chapters (E204, E206, E207, E208).
- The final rule's preamble, Part IV: the Access Board's account of each section. It explains the rule and is not part of it.
- EN 301 549: Clauses 4 to 13. Clauses 1 to 3 and Clause 14 are left out.
- EN 301 549 Annex C (normative): the test for each clause, with its type of assessment, pre-conditions, procedure and result.
- EN 301 549 Annex B (informative), Table B.2: the functional performance statements each requirement supports, as primary or secondary.
- The terms each standard defines: E103.4 of Section 508 and clause 3.1 of EN 301 549.
- WCAG 2.2: every success criterion. Its informative notes are kept apart from its normative text.

## To rebuild

    cd ../neo4j
    python read_508.py ../standards-sources/ecfr-title36-part1194.xml ../standards-sources/fr-2017-00395-rule.xml section-508-provisions.json
    python read_en_301_549.py ../standards-sources/en_301549v030201p.pdf en-301-549-v3.2.1-clauses.json
    python read_en_301_549.py ../standards-sources/en_301549v030101p.pdf en-301-549-v3.1.1-clauses.json
    python build_stub.py ../vpat-templates rl-files/vpat-catalog.stub.rl

## The crosswalk

`../neo4j/section-508-en-301-549-crosswalk.json` pairs Section 508 provisions with EN 301 549 clauses.
It is not read from a source. No standards body publishes a provision-level mapping. Two pairs are
stated in the final rule's preamble. The rest were made by reading the two texts side by side, and the
file says so for each pair. Edit the file and rebuild the stub to change a pair.
