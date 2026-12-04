---
name: executive-summary
description: Write the Executive Summary of a campus's President's Summary Report as a short picture in prose. One or two global sentences on the state of the campus, one sentence on each area's program (what exists and how mature it is) with no individual named, a concern opened by a transition word, one sentence on where the campus needs to go, one closing sentence tied to the support requested. Written last, from the report's other saved boxes and the record behind them, after the pre-organization has settled the graph. Shows the draft sentence by sentence with its sources and saves only on approval. Triggered by "write the executive summary", "draft the exec summary for CSUEB", "summarize the president's report".
---

# Executive summary: the President's Summary Report in six to eight sentences

The Executive Summary is the first box a president reads and the last one written. It
paints the program in prose: who holds each area, where each area stands, what worries
the program, where it goes next, and what it needs. A president should read it in under a
minute and know where things stand at the program level.

It is not a list of facts. A draft that opens with status counts, strings single results
together, stacks three risks in one sentence, and ends on an ask that connects to nothing
has failed, even when every fact in it is true.

**The summary names no individuals.** It speaks of the campus, SFBRN, a unit, a team or a
program. The people who did the work are credited by name in the milestones boxes, which
is where a president looks for them.

Prose follows `app/database/ontology/writing-style.md`. No praise words, no em dashes,
one claim per sentence where the shape allows it.

## Voice: no first person anywhere in the report

The report speaks for the campus to its president, so every box is written in the third
person. No "I", "my", "we", "our" or "us", in the summary or in any other box. The
subject of a sentence is the campus, the unit or the team that does the work ("The
Online Campus will publish...", "CSU East Bay completed..."), or the work itself
("Canvas integrations now pass an accessibility review..."). In the milestones and
priorities boxes a person is named when the sentence credits them, never as "I". The
Executive Summary names no one.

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
| 1 | **The strongest area's program.** What the program consists of (a committee, a staffed service, a procedure) and how far along it is. One measured result may ride along as a clause. No person named. | Milestones boxes, Status at a Glance, evidence summaries |
| 1 | **A second area's program**, described the same way. Between the overview and these two sentences, all three areas are placed. | Same |
| 1 or 2 | **Concern.** Opens with a transition word that marks the turn from what exists to the risk ("However,"). One structural risk, anchored to a date or a consequence, with at most two concrete gaps behind it. | `web.testing`, open Concerns, deadlines in the template |
| 1 | **Where we need to go.** The pattern in next year's work across the areas, with one or two named starting points from the priorities boxes. | Priorities boxes, their Plans |
| 1 | **Closing.** Ties the ask in `support_requested` to the work in the where-we-go sentence. | `support_requested` |

The overview may say where the areas stand in words ("most procurement indicators now
have a documented process"), read from Status at a Glance. It does not repeat the counts.
The table beneath it already holds them. Describe a status level by what the rubric says
it means, not by its label: Initiated is "developing practices with no written
procedure", Defined is "a documented process". A president does not know the labels.

Rules for the sentences.

- **Describe the program, not the year's news.** Say what exists in each area and how
  mature it is: "a committee that meets on a recurring schedule and a staffed remediation
  program". A single result is a clause at most. No adjectives of praise.
- **No individuals.** Name the campus, SFBRN, a unit or a team. People are credited in
  the milestones boxes.
- **Name the right unit.** Check a person's record (community memberships, `worked_on`)
  before naming their team anywhere in the report. Evidence summaries can name the wrong
  unit.
- **Say only what has hard evidence.** A claim needs an implementation, a document, a
  metric or a record behind it. One person's account in a meeting is not enough, even
  when the claim is plausible. Leave such a claim out of the summary and out of the
  boxes, and tell the user what was left out and why.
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
- **Mark the turns.** The summary changes direction twice: from what exists to the concern,
  and from the concern to the work ahead. Each turn opens with a word that says so
  ("However,", "Next year"). A summary without them reads as a list of unrelated facts.
- **"And" joins like items, not different claims.** "And" is correct between items of
  the same kind, as in a list: "no website has had a manual evaluation, and no process
  ensures that content owners act on scan results" joins two gaps. Do not use "and" as a
  transition between claims with a different relation. There, use the word that names
  the relation (while, because, so, but). See the rule in `writing-style.md`.
- **The two program sentences cover two areas.** With the overview, they place all three
  areas. Prefer a description the reader meets again in the concern or the next step.
- **Check what a figure can claim.** A figure that carries its own caveat cannot ride
  along unqualified. Pick another or leave the figure to its box.

## The worked example: Sonoma State, 2025-26

The approved summary, sentence by sentence. Use it as the model for other campuses: the
roles, the order and the connectives carry over, the facts do not.

> In 2025-26, SFBRN held responsibility for web and procurement accessibility at Sonoma
> State, while the campus kept responsibility for instructional materials. Most
> instructional materials and procurement indicators have a documented process, while most
> web indicators rest on developing practices with no written procedure. Instructional
> materials is the furthest along, with a committee that meets on a recurring schedule and a
> staffed remediation program in the Center for Teaching and Educational Technology (CTET),
> where a student team completed 37 Fall 2026 courses. Procurement reviews for Sonoma State
> run under one SFBRN procedure, in a review queue that the three campuses now share.
> However, with the Title II deadline set for April 26, 2027, the web program rests on
> automated scanning alone. No Sonoma State website has had a manual evaluation, and no
> process ensures that content owners act on scan results. Next year the work is to put the
> missing procedures in writing, starting with manual evaluation of websites and the ACR
> review for purchases. Finishing the hire for the approved AT3 position will give SFBRN the
> staff to write and run those procedures.

| # | Role | What it does | Source |
|---|---|---|---|
| 1 | Overview | Who holds which area, with active verbs. "While" carries the contrast. | Minutes 2026-09-03 and 2026-06-26 |
| 2 | Overview | Where the areas stand, in words. The Initiated level is described by what it means, not by its label. No counts. | Status at a Glance (IM 22 of 31 Defined, Procurement 15 of 22, Web 26 of 38 Initiated) and the Status Level rubric |
| 3 | Program, strongest area | What the instructional materials program consists of: a committee and a staffed service. One figure, as a clause. No person named. | ins.milestones, the 6.8-ins evidence summary |
| 4 | Program, second area | What procurement runs on: one procedure and one shared queue. | pro.milestones |
| 5 | Concern | "However" turns from what exists to the risk. A structural statement, anchored to the Title II date. | web.testing |
| 6 | Concern, the two gaps behind it | Two like items joined by "and". | web.testing, the open Concern on 3.5-web |
| 7 | Where we go | The pattern across areas (procedures not yet written), with two named starting points. | web and pro priorities |
| 8 | Closing | The staffing ask, tied to the procedures in sentence 7. | support_requested |

What the drafts got wrong on the way, here and at CSU East Bay, so the next campus does not
repeat it:

- The first Sonoma State draft was built from single results (a course count, a scan, an
  error total). The user asked for the program-level picture: where things stand, area
  by area.
- The first Sonoma State draft named three people. The summary names none.
- A milestone said content editors complete an accessibility course before they get
  editing access. The only source was one person's account in a meeting, with no
  implementation, document or record behind it. It was cut from the report.
- A priority said an analyst evaluates sites by hand on referral. That came from an old
  note and no evidence supported it. It was cut, the evidence summaries were rewritten,
  and the note was depreciated.
- The first CSU East Bay overview said instructional materials "stayed with the campus".
  The reader could not tell what stayed.
- A CSU East Bay success credited "the Online Campus team", taken from an evidence
  summary. The person's record placed him in Academic Technology. Check the unit before
  naming it, in the milestones boxes as well.
- A success said alternative media grew "up from 7 to 9" for "this year". The figure came
  from minutes dated August 31, 2026, the start of the next year, and the construction
  read as 7 becoming 9.
- A concern began without a transition, so the turn to risk was not marked.

CSU East Bay's saved 2025-26 summary was written before the program-level and no-names
rules. It still names a person and leads with single results. It is due for a rewrite in
this form and is not a model.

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
