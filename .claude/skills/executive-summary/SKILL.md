---
name: executive-summary
description: Write the Executive Summary of a campus's President's Summary Report as a short picture in prose. One or two global sentences on the state of the campus, two sentences of success from different areas that name the people who did the work, a concern opened by a transition word, one sentence on where the campus needs to go, one closing sentence tied to the support requested. Written last, from the report's other saved boxes and the record behind them, after the pre-organization has settled the graph. Shows the draft sentence by sentence with its sources and saves only on approval. Triggered by "write the executive summary", "draft the exec summary for CSUEB", "summarize the president's report".
---

# Executive summary: the President's Summary Report in six to eight sentences

The Executive Summary is the first box a president reads and the last one written. It
paints the year in prose: what the year was, what went well and who did it, what worries
us, where we go next, and what we need. A president should read it in under a minute.

It is not a list of facts. A draft that opens with status counts, stacks three risks in
one sentence, and ends on an ask that connects to nothing has failed, even when every
fact in it is true.

Prose follows `app/database/ontology/writing-style.md`. No praise words, no em dashes,
one claim per sentence where the shape allows it.

## Voice: no first person anywhere in the report

The report speaks for the campus to its president, so every box is written in the third
person. No "I", "my", "we", "our" or "us", in the summary or in any other box. The
subject of a sentence is the campus, the unit or the team that does the work ("The
Online Campus will publish...", "CSU East Bay completed..."), or the work itself
("Canvas integrations now pass an accessibility review..."). A person is named when the
sentence credits them, never as "I".

Boxes are often drafted by the person who did the work, in their own voice. Write them
for the campus, not for one contributor:

| Contributor wrote | The report says |
|---|---|
| "I'll start sending a report each term..." | "Each term the Online Campus will send a report..." |
| "We turned away at least 12." | "At least 12 were declined." |
| "Our remediation operation." | "The Online Campus runs a remediation service for course materials." |
| "my Alternative Media CoP and Pamela's Disability Services CoP" | "the Alternative Media and Disability Services communities of practice" |
| "I'd like to document that route" | "The next step is to document that route" |

Hedges that come with the first person ("which should help", "it should work well")
go with it. A plan is stated as the plan. Facts, figures and indicator numbers stay
exactly as written.

## Graph access: neo4j-cli only

Reads use `run_query` and `neo4j-cli query`. The write is a batch file run with
`python -m app.database.cypher_runner.run_file <file> --execute`, only after the user
approves the draft. Never the HTTP API, never Python that opens Bolt.

## Inputs

A campus abbreviation and an academic year, for example `csueb` and `2025-2026`.

## Step 0: the pre-organization (before any prose)

The summary draws on every other box, so those boxes and the graph behind them come
first. Check each item below. Anything not settled is raised with the user and settled
before drafting, because a summary written over an unsettled record repeats its errors.

1. **Every other box has text.** Run
   `run_query --query report_text_for_report --param campus_abbreviation=<c> --param academic_year=<y>`.
   Milestones and priorities for `web`, `ins`, `pro`, `web.testing` and
   `support_requested` should all be present. A missing box is written first.
2. **The full record has been read.** Use the read protocol in the
   `report-suggestions` skill (Step 2): indicators against the previous year, plans,
   accomplishments, open issues, metrics, and every meeting body in full.
3. **All plans count, not only flagged ones.** `report_inputs_plans` keeps only plans
   with `is_campus_plan = true`, and that flag is not maintained. Read every plan on the
   year's evidence:
   ```bash
   neo4j-cli query "MATCH (p:Plan)-[:furthers_yse]->(y:YearSuccessEvidence) WHERE y.year_identifier STARTS WITH '<year>' AND y.year_identifier ENDS WITH '-<campus>' RETURN DISTINCT p.unique_id, p.name, p.plan_status, p.description" --format toon
   ```
4. **Finished work is recorded as finished.** A plan that is done gets `Completed` and
   its Accomplishment. Completion notes that say something is still missing are checked
   against the live source and corrected.
5. **Priorities are real.** Priorities are `prioritizes_success_indicator` edges from
   the year's WorkingGroupPlan. Edges added while the process was being built, and never
   acted on, are re-picked with the user: up to three per area, each below Established,
   each with a plan that names a next step. The priorities box itself is plain text.
6. **Metrics are current enough to quote.** A scan metric is quoted with its date. If
   the report needs a figure the graph lacks (a homepage result, for example), it is
   pulled and recorded as a Metric first, never quoted from a tool output alone.
7. **Saved prose agrees with the graph.** Compare status claims in the saved boxes with
   the indicator statuses. A mismatch is flagged to the user. Never edit another
   writer's box to fix it, and never repeat the disputed claim in the summary.
8. **Statuses are recorded as the graph has them.** Do not explain a status change the
   record does not explain.
9. **Every box is in the third person.** Read each saved box for "I", "my", "we", "our"
   and "us" (see Voice). A box in the first person is redrafted in the campus voice,
   shown to the user beside the original, and saved only on approval, through the same
   `save_presidents_summary_text` twin as the summary. Only the voice changes, never
   the facts.

## Step 1: the shape

| Sentences | Role | Draws on |
|---|---|---|
| 1 or 2 | **Overview.** The state of things at the campus as a whole. Who carries the ATI work and how it is organized, and where the areas stand against each other. Global, never one area's news and never a single result. A president who reads only these sentences knows where the campus is. | Minutes, Status at a Glance, the milestones boxes |
| 1 | **Success.** The largest measured result, with the person or team who produced it named. | Milestones boxes, Metrics, Accomplishments |
| 1 | **A second success** from a different area, also named. Pick the one that sets up the concern or the next year's work, so the summary moves from success to risk to next step without new facts. | Same |
| 1 or 2 | **Concern.** Opens with a transition word that marks the turn from successes to problems ("However,"). One risk, anchored to a date or a consequence, with at most two concrete facts behind it. A second fact gets its own sentence with its own connective ("Additionally,"). | `web.testing`, open Concerns, deadlines in the template |
| 1 | **Where we need to go.** Next year's work, taken from the priorities boxes. | Priorities boxes, their Plans |
| 1 | **Closing.** Ties the ask in `support_requested` to the work in the where-we-go sentence. | `support_requested` |

The overview may say where the areas stand in words ("most procurement indicators now
have a documented process"), read from Status at a Glance. It does not repeat the counts.
The table beneath it already holds them.

Rules for the sentences.

- **Credit comes from specifics.** Name the person and what they built or produced, with
  the figure. "Zach Oshri and the Academic Technology team built a remediation service
  that worked on 5,446 faculty files across 184 courses." No adjectives of praise.
- **Credit goes to the right unit.** Check the person's record (community memberships,
  `worked_on`) before naming a team. Evidence summaries can name the wrong unit, and the
  summary must not repeat that.
- **Every figure traces to a node or a meeting** read in Step 0. Copy figures exactly
  ("worked on" stays "worked on", it does not become "remediated").
- **The concern is one concern.** If three facts compete, pick the one tied to the
  nearest deadline and drop the others to their boxes.
- **The closing answers the concern.** The ask in the closing is the thing that makes
  the where-we-go sentence possible.
- **Do not open with a decline.** Status counts belong in Status at a Glance.
- **Say who holds what.** The overview names who carries each part of the work with an
  active verb: "SFBRN took over web and procurement accessibility", "the campus kept
  responsibility for instructional materials". A vague verb such as "stayed", "moved" or
  "sits with" leaves the reader asking what stayed: the coordination, the working group,
  the people or the responsibility. Name the thing.
- **Mark the turns.** The summary changes direction twice: from successes to the concern,
  and from the concern to the work ahead. Each turn opens with a word that says so
  ("However,", "Next year"). A summary without them reads as a list of unrelated facts.
- **No ", and" between two finished claims.** Join related clauses with the word that
  names the relation (while, because, so, but). See the rule in `writing-style.md`. Never
  write "X happened, and Y happened".
- **Two successes come from two areas.** A second success from the same area adds weight
  but no breadth. Prefer a success the reader meets again later in the summary.
- **Check what the success can claim.** A milestone that carries its own caveat ("CSUBuy
  does not record which approvals were accessibility reviews") cannot become an
  unqualified success. Pick another.

## The worked example: CSU East Bay, 2025-26

The approved summary, sentence by sentence. Use it as the model for other campuses: the
roles, the order and the connectives carry over, the facts do not.

> In 2025-26, SFBRN took over web and procurement accessibility for CSU East Bay, while the
> campus kept responsibility for instructional materials. Most instructional materials and
> procurement indicators now have a documented process, while most web indicators are still
> at the Initiated level. Zach Oshri and the Academic Technology team built a remediation
> service that worked on 5,446 faculty files across 184 courses. On the web side, Zach also
> remediated every public PDF and Excel file on the CSU East Bay Cascade sites. However,
> with the Title II deadline set for April 26, 2027, the campus homepage still fails
> automated testing. Additionally, no campus website has had a manual evaluation. Next year
> the work is to put the remediated PDFs on the public sites, begin regular manual
> evaluation, and complete the first TAAPs for products that do not conform. Finishing the
> hire for the approved AT3 position will give the network the staff to implement this work.

| # | Role | What it does | Source |
|---|---|---|---|
| 1 | Overview | Who holds which area, with active verbs. "While" carries the contrast. | Minutes 2026-09-16 (SFBRN centralization) |
| 2 | Overview | Where the areas stand, in words. No counts. | Status at a Glance (IM 21 of 31 Defined, Procurement 14 of 22, Web 23 of 38 Initiated) |
| 3 | Success (IM) | A measured result, with the person and team named. | ins.milestones, IM-6.8 evidence |
| 4 | Success (Web) | A second area. Sets up the concern and the next step, which both turn on PDFs. "On the web side" marks the change of area. | web.milestones 3 |
| 5 | Concern | "However" turns from successes to risk. Anchored to the Title II date. | web.testing, Pope Tech metric 2026-12-01 |
| 6 | Concern, second fact | Its own sentence, opened by "Additionally". | web.testing |
| 7 | Where we go | Three items from the priorities boxes, the first answering sentence 4. | web, pro priorities |
| 8 | Closing | The staffing ask, tied to the work in sentence 7. | support_requested |

What the drafts got wrong on the way, so the next campus does not repeat it:

- The first overview said instructional materials "stayed with the campus". The reader
  could not tell what stayed.
- The first success credited "the Online Campus team", taken from an evidence summary.
  Zach's record places him in Academic Technology.
- A success said alternative media grew "up from 7 to 9" for "this year". The figure came
  from minutes dated August 31, 2026, the start of the next year, and the construction
  read as 7 becoming 9.
- A second success read "Every Canvas integration faculty requested passed a review, and
  at least 12 were declined": two finished claims joined by ", and". It was cut.
- The concern began without a transition, so the turn from success to risk was not marked.

## Step 2: the gate

Show the draft as one paragraph, then a short list of each sentence's role and source.
Wait. The user may reshape a sentence, add a success, or change the voice. Revise and show
again until the user approves the exact text.

## Step 3: save

Write `app/database/batch/auto-assignments/psr_<YYYY_MM_DD>_<campus>_executive_summary.cypher`.
It is the twin of `save_presidents_summary_text` in
`app/database/queries/committees/update.py` (`executive_summary` maps to
`PresidentsSummaryReport.executive_summary`). Keep the string on one line, escape single
quotes as `\'`, and list the sources in a comment.

```cypher
// <campus> <year> President's Summary Report: executive summary.
// Sources: <minutes dates and what each supplied>, <boxes and metrics>.
MATCH (:CampusPlan {plan_identifier: '<year>-<campus>'})-[:has_presidents_summary]->(r:PresidentsSummaryReport)
SET r.executive_summary = '<approved text>';
```

If the report node does not exist yet, create it first with the twin of
`get_or_create_presidents_summary` shown in the `report-suggestions` skill, Step 6.

```bash
python -m app.database.cypher_runner.run_file <file>
python -m app.database.cypher_runner.run_file <file> --execute
```

## Step 4: read back

Run `report_text_for_report` again and confirm the `executive_summary` row matches the
approved text word for word. Tell the user which boxes are filled and name any open
conflict from Step 0 that still needs a decision before the report is submitted.
