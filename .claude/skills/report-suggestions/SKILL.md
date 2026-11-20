---
name: report-suggestions
description: Generate ideas for a campus's President's Summary Report. Reads the graph for one campus and year (plans, indicator status changes, open concerns and recommendations, scan metrics, and the full text of meeting minutes) and writes ReportSuggestion nodes, each tied to one text box of the report and pointing at the nodes it came from. People write the report prose; this skill only supplies ideas to pursue. On a re-run it improves or adds, and never duplicates. Shows every proposed change for approval before writing. Triggered by "suggest ideas for the president's report", "report suggestions for SFSU", "what should we say in the president's report", "refresh the report ideas".
---

# Report suggestions: ideas for the President's Summary Report

The report modal on the Campus Plan page has a text box for each part of the
Chancellor's Office template. A person writes every sentence that goes in those boxes.
This skill reads the graph and leaves short ideas under each box, so the writer starts
from what the record holds.

**A suggestion is an idea to pursue. It is never report prose.** Do not draft sentences
for the report, and do not write an idea in the president's register. "The expanded
captioning contract." is an idea. "This year the campus expanded its captioning
contract, improving access for all students." is prose, and prose is the writer's job.

## Graph access: neo4j-cli only

Every read and write this skill makes goes through neo4j-cli.

- **Curated reads:** `python -m app.database.cypher_runner.run_query --query <name> --param k=v`.
- **Ad-hoc reads:** `neo4j-cli query '...' --format toon`.
- **Writes:** a batch file run with
  `python -m app.database.cypher_runner.run_file <file> --execute`. Confirm before any write.

Graph work never goes through the HTTP API, Python that imports the driver or the
queries layer, `cypher-shell`, or a direct connection to port 7687. The hook in
`.claude/hooks/graph_access_gate.py` refuses those paths.

## Inputs

A campus abbreviation and an academic year, for example `sfsu` and `2025-2026`. The
previous year is the year before (`2024-2025`). Ask if either is missing. One run covers
one campus.

## Step 0: what the report asks for

Read the template once per session. It is the Guideline node titled
"2025-2026 ATI President's Summary Report", and its `raw_text` holds the full
instructions.

```bash
neo4j-cli query "MATCH (g:Guideline) WHERE g.title CONTAINS \"President's Summary Report\" RETURN g.title, g.raw_text" --format toon
```

Each text box has a `section` key. An idea belongs to the box whose instruction it
helps answer.

| Section key | Text box | The template asks for |
|---|---|---|
| `executive_summary` | Executive Summary | Overall ATI status, the most significant accomplishment, the largest remaining gap or risk, the main support requested |
| `web.milestones`, `ins.milestones`, `pro.milestones` | Milestones met | Key accomplishments this year against the ATI Campus Plan |
| `web.testing` | Automated and manual testing (Web only) | Whether the homepage, templates and high-traffic pages pass automated testing, the tool used, remaining errors, the manual evaluation and the plan to resolve what it found |
| `web.priorities`, `ins.priorities`, `pro.priorities` | Top priorities below Established | Up to three indicators the campus will focus on next, with planned next steps |
| `support_requested` | Support Requested from Leadership | Specific needs (funding, staffing, policy, coordination across divisions), each with what is needed, why it matters and by when |

The keys are `data_config.presidents_summary_sections`. `ins` is Instructional
Materials and `pro` is Procurement. There is no testing box outside Web.

## Step 1: what already exists (run this first, every time)

```bash
python -m app.database.cypher_runner.run_query --query report_suggestions_for_report --param campus_abbreviation=sfsu --param academic_year=2025-2026
python -m app.database.cypher_runner.run_query --query report_text_for_report --param campus_abbreviation=sfsu --param academic_year=2025-2026
```

The first returns every suggestion already on the report, with its section, idea, basis
and sources. The second returns the prose the writers have saved. Keep both in view for
the whole run. They decide what you may add.

- An idea the saved prose already covers is not suggested.
- A candidate that matches an existing suggestion improves that suggestion. It does not
  become a second node. See Step 4.

`report_exists: false` means nobody has opened the report yet. The write in Step 6
creates the report node.

## Step 2: read the record

Run all of these for the campus and year.

| Query | Read it for |
|---|---|
| `report_inputs_indicators` (also takes `previous_year`) | Status this year against last year, which indicators are prioritized, which have no plan |
| `report_inputs_plans` | Completed plans, plans in progress, stalled plans |
| `report_inputs_accomplishments` | Accomplishments, including ones recorded by hand with no plan |
| `report_inputs_open_issues` | Open Concerns and Recommendations |
| `report_inputs_metrics` | Scan Trackings and their Metrics |
| `report_inputs_minutes`, then `report_inputs_minutes_body` for each meeting | What was said in meetings |

**Read every meeting's body in full.** A meeting holds things no structured node
records: a need someone voiced, a milestone nobody wrote up as a Plan, a decision about
next year. An earlier ingest may have turned some of the meeting into nodes, and it will
have missed things. Minutes are a full source for a suggestion in their own right.

Two cautions on the plan query.

- A plan appears for this year when it furthers this year's evidence. A plan completed
  in an earlier year can still appear. Check `completed_year` and `completed_date`
  before calling a plan a milestone of the report year.
- One plan can appear under two working groups. Suggest it once, in the box where it
  fits best.

## Step 3: derive candidate ideas

One idea names one thing. Keep it to a short sentence or a noun phrase, with the
specific name of the plan, indicator, product or person involved.

| Signal in the record | Section | Source to point at |
|---|---|---|
| A plan completed in the report year | `<area>.milestones` | the Plan |
| An Accomplishment with no plan behind it | `<area>.milestones` | the Accomplishment |
| An indicator whose status rose | `<area>.milestones` | the YearSuccessEvidence |
| A milestone described in a meeting and recorded nowhere else | `<area>.milestones` | the MeetingMinutes |
| A prioritized indicator below Established, with or without a plan | `<area>.priorities` | the YearSuccessEvidence, plus the Plan if one exists |
| An indicator whose status fell | `<area>.priorities` | the YearSuccessEvidence |
| An open Recommendation that names the next step | `<area>.priorities` | the Recommendation |
| A scan Metric, or a manual evaluation discussed in a meeting | `web.testing` | the Metric or Tracking, or the MeetingMinutes |
| A need only leadership can meet, raised in a Concern, a Recommendation or a meeting | `support_requested` | the Concern, Recommendation or MeetingMinutes |
| A prioritized indicator with no plan and a stated reason nobody can start | `support_requested` | the YearSuccessEvidence |
| The largest movement of the year, in either direction | `executive_summary` | the nodes behind it |

Rules for candidates.

- **Every idea has one source or more, and each source is a node you read in Step 2.**
  An idea with no node behind it is not written. Allowed source labels are
  `data_config.report_suggestion_source_labels`: Plan, Accomplishment,
  YearSuccessEvidence, SuccessIndicator, Concern, Recommendation, Query, Metric,
  Tracking, MeetingMinutes, Note.
- **Point at the most specific source.** A finished plan is its own source. An idea that
  came from a meeting points at the MeetingMinutes node. An idea can point at both when
  a meeting added something the plan does not say.
- **`basis` is optional.** Leave it null when the source says everything, as a completed
  plan does. Fill it when the source alone does not show why the idea is there. For a
  meeting, say where in the minutes the idea came from, in a sentence, or quote the
  passage. A quote is copied exactly and never edited.
- **Support requested takes only what leadership can grant.** Most open Concerns are for
  the program to fix. Read the detail. Suggest a concern here only when the record shows
  the fix needs funding, staffing, a policy decision or another division's cooperation.
- **Do not grade.** An idea does not say a status is right or wrong, and does not claim
  an indicator has reached a level. That is `/maturity-status-reviewer`.
- **Do not fill a box for the sake of filling it.** A box with nothing behind it gets no
  ideas. Say so in the gate.
- **Three to six ideas per box is usual.** A box with twelve ideas has not been thought
  about. Pick what a president should hear.

Wording follows `app/database/ontology/writing-style.md`. An idea is plain and names
the thing. No praise words. Indicator text and anything quoted from minutes stay as
written.

## Step 4: compare with what exists

For each candidate, look through the existing suggestions from Step 1 in the same
section.

| Finding | Action | Identifier |
|---|---|---|
| An existing suggestion has the same sources, or says the same thing in other words | **improve** it, if the new wording or basis is better. Otherwise **keep** it unchanged. | the existing `suggestion_identifier`, exactly |
| No existing suggestion matches | **add** | new: pick a slug |
| An existing suggestion's source no longer supports it (plan abandoned, concern resolved, indicator regraded so the idea is false) | **stale**, proposed for deletion | the existing identifier |
| An existing suggestion still holds and no candidate touches it | **keep** | unchanged, not written |

The same idea must never exist twice in one section. Match on meaning and on sources,
not on the slug. Two differently worded ideas about the same plan in the same box are
one idea.

A new slug is lowercase kebab-case and names what the idea is about
(`verbit-contract`, `1-6-web-no-plan`). The identifier is
`<report_identifier>--<section>--<slug>`, built the way
`identifiers.make_report_suggestion_identifier` builds it. An improved suggestion keeps
its identifier even when its wording changes.

## Step 5: the gate (show before writing)

Present everything before any Cypher is written. One table per text box, in template
order, with every existing and proposed suggestion in it.

| Action | Idea | Basis | Sources |
|---|---|---|---|
| add | ... | ... | Plan: ..., Minutes: ... (date) |
| improve | **was:** ... **now:** ... | ... | ... |
| keep | ... | ... | ... |
| stale (delete) | ... | why the source no longer supports it | ... |

Under the tables, state plainly:

- the counts (add, improve, keep, stale),
- any box that gets no ideas and why,
- anything in the record that looked important and fit no box.

Then wait. The user may cut, reword or move any row. Write only what they approve. A
stale suggestion is deleted only when the user approves that row.

## Step 6: write

Save the approved changes as a batch file at
`app/database/batch/auto-assignments/suggest_<YYYY_MM_DD>_<campus>_psr.cypher`.

This Cypher is the twin of `create_report_suggestion` and
`get_or_create_presidents_summary` in `app/database/queries/committees/create.py`. Read
both functions before writing the file. Their side effects, reproduced below, are the
generated `unique_id` (the app reads a null id otherwise), the report's `status` of
`draft`, `date_generated`, and the replacement of the `drawn_from` set.

```cypher
// 1. The report. Created on first use, exactly as the app does.
MATCH (cp:CampusPlan {plan_identifier: "2025-2026-sfsu"})
MERGE (r:PresidentsSummaryReport {report_identifier: "2025-2026-sfsu-psr"})
ON CREATE SET r.unique_id = replace(randomUUID(), "-", ""),
              r.status = "draft"
MERGE (cp)-[:has_presidents_summary]->(r);

// 2. Add and improve. One row per approved suggestion. An improved row uses the
//    existing suggestion's section and slug, so the MERGE lands on the same node.
UNWIND [
  {section: "ins.milestones", slug: "verbit-contract",
   idea: "The expanded Verbit captioning contract.",
   basis: null,
   sources: ["<plan unique_id>"]},
  {section: "support_requested", slug: "remediation-position",
   idea: "A second remediation position.",
   basis: "Raised in the October web working group meeting, when the group discussed the backlog.",
   sources: ["<minutes unique_id>"]}
] AS row
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-sfsu-psr"})
MERGE (s:ReportSuggestion {suggestion_identifier: r.report_identifier + "--" + row.section + "--" + row.slug})
ON CREATE SET s.unique_id = replace(randomUUID(), "-", ""),
              s.section = row.section
SET s.idea = row.idea,
    s.basis = row.basis,
    s.date_generated = date()
MERGE (r)-[:has_suggestion]->(s)
WITH s, row
OPTIONAL MATCH (s)-[stale:drawn_from]->(old)
WHERE NOT old.unique_id IN row.sources
DELETE stale
WITH DISTINCT s, row
MATCH (n:Plan|Accomplishment|YearSuccessEvidence|SuccessIndicator|Concern|Recommendation|Query|Metric|Tracking|MeetingMinutes|Note)
WHERE n.unique_id IN row.sources
MERGE (s)-[:drawn_from]->(n);

// 3. Delete the stale suggestions the user approved for deletion. Omit when there are none.
MATCH (s:ReportSuggestion)
WHERE s.suggestion_identifier IN ["2025-2026-sfsu-psr--web.milestones--old-idea"]
DETACH DELETE s;
```

Suggestions are working notes, not records, so deleting a stale one is allowed. That is
different from Concerns and Recommendations, which are never deleted.

### Bind-check before `--execute`

`EXPLAIN` passes Cypher that binds nothing. A wrong `unique_id` in `sources` would
create a suggestion with no `drawn_from` edge and report no error. Check every anchor
first.

```bash
# The campus plan exists.
neo4j-cli query "MATCH (cp:CampusPlan {plan_identifier: '2025-2026-sfsu'}) RETURN count(cp)" --format toon
# Every source id resolves to a node with an allowed label. `found` must equal the number of ids.
neo4j-cli query "MATCH (n:Plan|Accomplishment|YearSuccessEvidence|SuccessIndicator|Concern|Recommendation|Query|Metric|Tracking|MeetingMinutes|Note) WHERE n.unique_id IN ['<id>', '<id>'] RETURN count(DISTINCT n) AS found" --format toon
```

Then validate, and execute once the user has approved.

```bash
python -m app.database.cypher_runner.run_file app/database/batch/auto-assignments/suggest_<date>_<campus>_psr.cypher
python -m app.database.cypher_runner.run_file app/database/batch/auto-assignments/suggest_<date>_<campus>_psr.cypher --execute
```

## Step 7: read back

Run `report_suggestions_for_report` again and confirm:

- every approved add and improve is present with the approved wording,
- **every suggestion has one source or more** (an empty `sources` list means a source id
  did not bind, and the suggestion must be fixed or removed),
- no section holds two suggestions about the same thing,
- every stale suggestion approved for deletion is gone.

Report the counts to the user and say where the ideas appear: the Campus Plan page,
President's Report card, Open report. The modal lists each idea under its text box, and
its "Hide ideas" button clears them from view.
