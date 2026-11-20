# YSE cross-check plan

Status: not started. Written 2026-10-29 after the SF State goal 8 Evidence Summary rewrite.

## Why

The first goal 8 summaries published three kinds of error. One was testimony stated as
fact: the LTI accessibility review rested on one sentence Cristian Alvarado said on
2026-10-26. Another was work from the following year counted toward 2025-2026, such as the
August 2026 orientation agenda, the fall 2026 Teaching Square and the ATI points series.
The third was in-year evidence missed: a 6.8 note held the spring 2026 remediation of about
4,000 courses, and the check of 8.13 never reached it.

Each error was findable through paths the graph already holds, but a check of one entry
does not walk those paths. Four facts the check needs live only in prose.

## Paths that already connect entries

| Path | Use in a cross-check |
|---|---|
| Item `is_evidence_for` many YearSuccessEvidence | Compare one item's rationales across every entry it is linked to. A claim copied without a source shows up as the same sentence on several entries. A Process averages about 88 linked entries. |
| MeetingMinutes `has_note` Note, YearSuccessEvidence `has_note` the same Note | Find every meeting that reached this entry or a sibling entry, then read the full meeting text. There are 194 such notes. |
| YearSuccessEvidence `tracks` SuccessIndicator, other years | Read the same indicator's entries a year before and a year after, to catch facts filed under the wrong year. |
| Item `is_documented_by` Webpage, Document or Note | Test a rationale against the saved page text. |
| Person `participated_in`, `implements`, `raised_by` | Confirm the person quoted attended the meeting. |

## Phase 1: a registry query (read-only, no schema change)

Add `yse_cross_check` to `app/database/cypher_runner/query_registry.yaml`, taking
`year_identifier`. For the entry it returns:

1. Each listed item's other `is_evidence_for` links, with the rationale on each.
2. Every MeetingMinutes reached through a note on this entry, or on a same-campus,
   same-year entry that shares an item, with full `content`.
3. Notes on the same indicator's entries in the adjacent years.
4. Notes on this entry with `date_created` before July of its academic year.
5. Concerns and Queries on the listed items.

The `date_created` test must normalize types first. 490 notes store `date_created` as a
string and 279 store it as a date, so use `date(left(toString(n.date_created), 10))`.

Then make Step 5 of `.claude/skills/maturity-status-reviewer/SKILL.md` run the query
before drafting.

**Acceptance test.** Run the query on `2025-2026-8.13-ins-sfsu`. The result must surface the
6.8 ATAC note (spring 2026, about 71% to the 80s), the July 24 minutes (about 4,000 spring
courses), and the LTI rationales on 4.11, 5.14 and 5.15.

## Phase 2: schema additions (needs a decision)

1. **Speaker and basis on Note.** Add `Note -[:attributed_to]-> Person` for the person who
   said it. Today `created_by` names the writer, and the speaker appears only in the prose.
   Add `basis` with the values below, so a check can flag a summary sentence whose only
   support is testimony.
   - `testimony`
   - `record`
   - `observation`
2. **Event date on Note and Document.** Add `observed_on` (or `covers_period`) for when the
   described event happened, separate from `date_created`. This moves the year test from
   reading to a query. The 2026 New Faculty Foundation agenda, listed on 2025-2026 entries,
   is the test case.
3. **Supersession between notes.** Add `Note -[:supersedes]-> Note`. The 2026 minutes
   overturn the 2024 note "DPRC Director speaks at each New Faculty and New Lecturer
   Orientation". Nothing in the graph marks the 2024 note as replaced.
4. **Transcript path on MeetingMinutes.** Add a `transcript_path` property pointing into
   `app/database/ontology/raw_transcripts/`, so verification reads the source rather than
   the condensed minutes.

Each addition goes through `graph_schema.py`, the create functions in
`queries/<domain>/create.py`, and `/ontology-ingest`, which would set the new fields at
ingest time.

## Data problems found along the way

- 340 `created_by` edges from Notes point at nodes with no label and no properties.
- 108 notes on 2025-2026 entries were written before July 2025, carried forward by the
  year rollover.
- The Metric `2025-2026_canvas_ati_points_sfsu_2026-10-23` is filed under 2025-2026 but
  measures fall 2026 courses.
