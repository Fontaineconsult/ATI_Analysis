---
name: ontology-ingest
description: Use when turning source material (meeting transcripts, documents, emails, notes) into graph nodes — deciding WHICH ontology target each fact maps to (Note vs Plan vs Query vs Concern vs Implementation vs Person vs Tool...) and whether the SIGNAL is strong enough to justify each node and edge. Triggered by "ingest this transcript", "graph this meeting", "turn this into cypher", "add this to the graph", "which node should this be", or any raw_transcripts analysis.
---

# Ontology ingest — routing and signal strength

Turn source material into an idempotent batch Cypher file. Two judgments dominate:
**routing** (which element a statement maps to) and **signal strength** (whether it
justifies that element at all). When in doubt route DOWN, toward Note — a fact filed
as a Note is recoverable; a fabricated Process pollutes the evidence chain.

## Graph access: neo4j-cli only

Direct graph work goes through neo4j-cli, in every session. That covers every read
and every write this skill makes against the graph:

- **Curated reads:** `python -m app.database.cypher_runner.run_query --query <name>`.
  The runner hands the Cypher to neo4j-cli.
- **Ad-hoc reads:** `neo4j-cli query '...' --format toon`.
- **Writes:** a batch file run with
  `python -m app.database.cypher_runner.run_file <file> --execute`, which passes it to
  `neo4j-cli query --rw --atomic`. A single edit the user names may go through
  `neo4j-cli query --rw`. Confirm before any write.

Graph work never goes through the HTTP API, Python that imports the driver, neomodel or
the queries layer, `cypher-shell`, or a direct connection to port 7687. The `ati-graph`
MCP server serves Claude Desktop and IDE clients, not this terminal. The hook in
`.claude/hooks/graph_access_gate.py` refuses the other paths.

Testing the application is the exception. App development runs Flask, calls its
endpoints, and tests write endpoints with pytest's `flask_client` on sentinel data.
That checks how the app behaves and changes no graph data, so it is not graph work.
Setup for the CLI is in `app/database/cypher_runner/cli/README.md`.

## Before anything: load the principles

Run this once at the start of the session, before recon or any other query, and keep
the result in context:

```bash
python -m app.database.cypher_runner.run_query --query principles_context
```

It returns every Principle node: the framework's commitments, with the law, policy and
scholarship that ground or contest each one. They are the standard every call in this
skill is made against. Check routing and wording against them: a TAAP is not compliance (`principle:time-bound-alternative-when-not-conformant`), a stake is not ownership, and a stewarded asset nobody can remediate is an elevation signal, not a gap.

When a principle decides a call, name it by handle (`principle:closest-to-capacity`) in
the gate, manifest or report, so a reader can see which commitment did the work. When
the material in front of you contradicts a principle, say so rather than bending the
material to fit; the principle may be the thing that is wrong. Do not re-run the query
in the same session unless a principle has been edited. If it fails, say so before
continuing.

## Step 0 — Recon (read-only)

Never route from the source alone. Prefer the registry runner
(`run_query --list` to discover; `yse_catalog_for_year` resolves mentions to
year_identifiers; `notes_for_yse` / `notes_for_implementation` check for existing
annotations). For anything the registry lacks, run the Cypher with
`neo4j-cli query '...' --format toon`. That is the only other way to read the
graph from a terminal: no Python that opens a driver, no scratch script, no
`cypher-shell`. The project hook refuses those and points back here.

### Where the source lives — the graph holds it, look there first

**A meeting named without a file attached is already in the graph.** Minutes are
loaded as a `MeetingMinutes` node carrying the full text in `content`, and
`ontology_ingested = false` marks the ones waiting for this skill. That node is the
source: read it before looking anywhere else.

```cypher
MATCH (m:MeetingMinutes)
RETURN m.unique_id, m.title, toString(m.meeting_date), m.ontology_ingested,
       size(coalesce(m.content, '')) AS chars
ORDER BY coalesce(m.date_created, date('1900-01-01')) DESC LIMIT 15
```

**Match on the title, never on a date comparison.** `meeting_date` is not one type
across the node set, so `WHERE m.meeting_date >= date(...)` silently drops the nodes
holding it as a string and returns a short list that looks complete. "Procurement
Working Group 11/12" is the title verbatim; filter with `CONTAINS` on a fragment of it.

The other two places a source can be: `app/database/ontology/raw_transcripts/` for a
transcript dropped into the repo, and the user's own message when they paste it.
**That is the whole list.** When none of the three has it, ask. Do not search the
user's home directory, Downloads, Documents, Desktop or OneDrive for it — a named
meeting is not licence to go looking through personal folders, and the file you find
there is not the record the graph will be graded against.

### 0. PULL THE ONTOLOGY FIRST — mandatory, before routing anything

The graph describes itself. `UniversalDescriptor` nodes define every node type,
field, field value and relationship type, and they are the authority on what
exists and what it is called. **Read them before routing, before writing Cypher,
and before trusting any property name.**

```cypher
// the whole map, once
MATCH (d:UniversalDescriptor)
RETURN d.descriptor_kind AS kind, d.descriptor_handle AS handle,
       d.target_label AS label, d.target_field AS field,
       d.description_short AS meaning
ORDER BY kind, handle
```

Pass `--max-rows 0`. The CLI caps output at 100 rows by default and says so in a
warning that is easy to scroll past, and the descriptor set is larger than that, so
the cap drops real field names off the end of the map you are about to trust.

```cypher
// or scoped to the labels this ingest will touch
MATCH (d:UniversalDescriptor) WHERE d.target_label IN $labels
RETURN d.descriptor_kind, d.descriptor_handle, d.target_field, d.description_full
```

Four families: `node_type:*` (what each label means and when to use it),
`field:*` (**the real property names** — this is the one that prevents silent
failures), `field_value:*` (the enumerated values a field accepts), `rel_type:*`
(what an edge asserts). `descriptor_kind` filters them; `target_label` and
`target_field` join them back to the schema.

**Why this is mandatory and not advisory** — calibration, 2026-08-20 SFSU ingest,
where descriptors were skipped:
- `AcademicYear {academic_year_name: …}` — the property is `name`. EXPLAIN passed,
  the MATCH bound nothing, and the statement silently dropped three `includes_plan`
  edges. Caught only by a manual bind-check.
- `Campus {campus_abbreviation: …}` — the property is `abbreviation`. Same failure.
- `Plan` was nearly MERGEd on `name` when the unique index is `description`, which
  would have duplicated plans on every re-run.

Descriptors do NOT cover everything. **Role handles are not in the descriptor
set** — sample the seeded values off existing `worked_on` edges
(`MATCH ()-[w:worked_on]->() RETURN DISTINCT w.role_handle`) and use only those.
Inventing a handle is the same class of error as inventing a property name.

### Bind-check every MATCH target before executing

`run_file` validation is EXPLAIN — it proves the Cypher parses, not that anything
matches. A MATCH on a misspelled property is valid Cypher that binds zero rows,
so the statement no-ops and everything downstream of it silently vanishes. Before
`--execute`, run one query through `neo4j-cli query` that counts each anchor the
file MATCHes — campus, academic year, WGP, every YSE, every node referenced by
`unique_id` — and confirm the counts are what you expect. Treat a zero as a bug,
never as "nothing to do".

1. **Reference data**: campuses, AcademicYears, ATIWorkingGroups, Role handles,
   Dimension handles, Tools, Vendors, Assets, Interfaces.
2. **Anchors**: WorkingGroupPlans for the target year/campus/WG; SuccessIndicator
   composite keys + text; the YSE `year_identifier`s that actually exist.
3. **Dedup**: existing MeetingMinutes (by date/title), implementations evidencing the
   target YSEs, Plans/Notes/Queries/Concerns near the topic, and **Person resolution**.
4. **The open questions — pull before routing.** Both are intake instruments:

   ```cypher
   MATCH (q:Query)-[:raised_under_plan]->(wgp:WorkingGroupPlan)
   WHERE wgp.plan_identifier CONTAINS $campus AND q.status = 'open'
   OPTIONAL MATCH (q)-[:addresses_evidence]->(y:YearSuccessEvidence)
   RETURN q.unique_id, q.question, q.detail, q.category, collect(y.year_identifier)
   ```

   Read the source WITH that list in hand — a transcript states the fact, it never
   announces "this answers your open question". Then the **interview guide**: check
   the graph FIRST — an InterviewGuide node whose `targets` hit this meeting's YSEs
   or whose `prepared_for` names the attendees — then
   `app/database/ontology/interviews/` for the file (see /stakeholder-interview): its
   bar-element tables are the intake checklist. Walk the source against those rows,
   not just the topic — a fact filling a named bar element is evidence; the same fact
   routed generically is an unremarkable Note. When a guide NODE preps this meeting,
   the batch's stamp step ALSO sets its closure — MATCH the guide and MERGE
   `(g)-[:resulted_in]->(mm)` alongside the ontology_ingested flags — so the
   plan-vs-record pairing survives for next-cycle recon.

Everything is read-only until the gate clears: **no Cypher is written or executed
until the decision manifest has been presented and approved.**

## Person identity resolution (before creating anyone)

Transcripts garble names — ASR wrote "Zach Autry" for **Zach Oshri**; first-name-only
"Timothy" resolved to **Tim Hensel** via campus + WG-lead context. Order:

1. Email match, when the source gives an address. Email is the unique identity key,
   stored trimmed and lowercased.
2. Exact name match at the same campus. A name that exists at a different campus is a
   collision, not a match: `run_file`'s person-identity gate blocks the file, and the
   report asks which person is meant.
3. First name + campus + role context (WGP `has_group_lead`, `works_at_campus`, dept).
4. **Fuzzy sweep before calling anyone unresolved.** Search `Person.name` on each
   name fragment separately (first name, surname, the first three or four letters of
   the surname) AND `Person.title` on the role the source gives ("technologist",
   "director"), scoped to the campus. Then read the hits' `employs` department and
   `member_of_community` edges against the source's description. "Ray Chaudhuri" and
   "Dallas Maria Stockton", both described as DPRC accessible technologists, are
   **Ray Choudhury** and **Dalice Mariah Stogden**. An exact-spelling search found
   neither, a title search on "technologist" finds both, and that miss was reported
   as "not in the graph".
5. Unresolved AND load-bearing (owns work being modeled) → create, flag **"name as
   heard — verify"** in the file header AND the report.
6. Unresolved and peripheral → Note prose only, no node.

**"Not in the graph" is a claim you have to have searched for.** A source that asks
whether a person is real, or flags a name as possibly made up, is asking an identity
question. Answer it with step 4's sweep and show the query in the gate. Never answer
it by grepping text fields for the exact string the source misspelled.

**State only the roles the graph records.** Who leads a unit, who directs an office
and who reports to whom come from `Person.title`, `employs` edges, `has_group_lead`
and `holds_role`. Read them before you write any such sentence, and never infer them
from a title that names a different thing. "Accessibility Lead" does not mean DPRC
director. The DPRC director is the Person whose title says so (Christina Darleen
Passmore). When the graph does not say who holds a role, say that, or ask.

**Pronouns.** `Person` has no pronoun field, so the graph never tells you. Use
they/them in the manifest, report and node text unless the user or the source states
a person's pronouns. A first name is not evidence.

**Involvement.** Set `ati_involvement` `ON CREATE` only, never on an existing person.
A person who appears in a source without doing ATI work (a signer, a vendor contact, a
department head named in passing) is a `contact`. Someone the source shows doing ATI
work without a committee seat is a `contributor`. `member` is for committee or working
group seats, which come from the roster, not from a transcript.

**Departed people who own no current work get NO node** (calibration: Kristen Denver,
Doug Ferguson) — Note prose only. Create an inactive Person (`active = false`,
context in `ati_role`) only when edges must reach them, e.g. they authored evidence.

## Signal strength

| Tier | Signal |
|---|---|
| **S1 Operational first-person** | The person who runs the work describes it as current practice ("we do all the PDFs") |
| **S2 Committed intent** | The would-be owner states they are doing / will do it ("we're working on getting the contracts set up") |
| **S3 Recommendation / open decision** | A proposal awaiting authority, or an unresolved question ("I've recommended we buy Verbit") |
| **S4 Secondhand / contextual** | Absent parties, history, environment ("she left in April of 25") |
| **S5 Garbled / speculative** | Unclear referent, ASR noise, musing ("maybe in Trello or something") |

## Routing table

Minimum signal is a floor; weaker signal routes to a DIFFERENT row, never to a
degraded version of the same node.

| Target | Min | Test |
|---|---|---|
| **Implementation** (Process/Procedure/Service/Guidance/Project/InternalPolicy) | S1 | The work EXISTS and operates today. Never from intent. |
| **Plan** | S2 | Future/ongoing work with commitment language from its owner. Name it as a completable task, describe the WORK not the subject (see below). `plan_status` "In Progress" if started, else "Not Started". |
| **Query** | S3 | A decision someone must make, WITH a decider. Awaiting authority = `resource_request`; method choice = `technical_clarification`; a document someone OFFERED and has not sent = `artifact_request`. Already decided → Note or Plan. **Set `answerable_by` whenever the source names who can settle it.** |
| **Concern** | S1–S3 | A problem with NO path to resolution — no owner, no decider, no agreed change. Anchors to a YSE (`has_concern`). Converting to a Recommendation or Plan later is a first-class outcome; the `became_*` edge keeps provenance. |
| **Recommendation** | S2–S3 | A stated improvement — the path IS "make this change". If nobody said what should change, it is a Concern. |
| **Note** | S1–S4 | Default sink: history, background, status colour, tooling gaps, metrics-in-passing, action items. Then decide WHERE it attaches, per "Where a Note attaches" below — the implementation it describes, not the indicator, whenever there is one. |
| **MeetingMinutes** | per meeting | One per meeting. CHECK FOR AN EXISTING NODE first; enrich via `has_note`, don't duplicate. |
| **Person** | resolved | See above. |
| **Tool** | S1 use | An instrument the work USES. Named-but-unused stays in Note prose unless a Plan commits to adoption. |
| **Asset** | steward known | A thing whose accessibility must be MAINTAINED. Usually already exists; rarely created from a transcript. |
| **Interface** | never from transcript | 4-coordinate identity is a deliberate modeling act. Link existing ones only. |
| **Metric** | artifact in hand | Only when the file/number set exists. Numbers in passing are description content; a promised export is a Plan. |
| **CommunityOfPractice / member_of_community** | S1 self-ID or roster | Check `list_communities` first — near-miss names resolve to the existing node. A transcript attesting the person does this community's work at SPECIFIC campuses may set the membership edge's `campuses` list (assign_person_to_community's campuses parameter); silence about campus = leave unset, which follows their home campus. |
| **has_stake_in** | S1/S2 subject-matter | One or two best SIs; don't spray a community across a family. |
| **Accomplishment** | S1 + completed | A finished, claimable outcome. |
| **StatusLevel** | never | Status moves only through admin review. |

### Problem-shaped facts — route on the resolution, not the severity

| The source shows a problem, and… | Target |
|---|---|
| nobody has said what would fix it | **Concern** |
| someone named the change to make | **Recommendation** |
| a decision is pending with a named decider | **Query** |
| someone committed to doing something | **Plan** |
| it is context, not something to act on | **Note** |

Calibration: *"there's no 504/ADA Coordinator on campus"* = Concern. *"we should
reinstate the syllabus statement as required"* = Recommendation. *"I'm pushing the
provost to reissue the policy"* = Plan. Never upgrade a Concern by inventing the fix
yourself — the empty resolution path is the fact being recorded.

### Global state, not transactions

Notes and Queries record the standing state of a process: what the rule is, what
practice is in place, what gap exists, what decision about the process is still open.
They never record a single transaction moving through that process.

- **Never ingest an individual procurement review.** A requisition, a product's ACR
  findings, whether one product needs a TAAP, a TAAP for one vendor: none of it becomes
  a Note, Query, Concern or Plan. Wording such as "Does campus-wide Gradescope need a
  TAAP?" or "Grubhub does not rise to TAAP level" is a case being worked, not a state
  of the program. Completed TAAPs reach the graph through the TAAP import, not
  through meeting ingest.
- **Strip the case from a general point.** When a review illustrates a rule ("a TAAP is
  warranted when a task is blocked, not when the product is unpleasant to use"), record
  the rule. Leave out the product, the requester and the department.
- **The same test applies to Queries.** A Query asks something about the process ("should
  the completed impact analysis be shown to requesters?"), never about one review.
- **Meeting logistics are never ingested.** That covers calendar problems, VPN trouble,
  who hosts the call and the next meeting date.
- **Say TAAP.** The program's term is TAAP (Temporary Alternate Access Plan), even
  when speakers say "TAP" or "EAP". Use TAAP in every node's text.
- **Settle a Query when the user says the artifact arrived**, even when the source
  meeting says it is still outstanding. The user's statement is newer than the minutes.

Calibration (2026-10-14 SFBRN procurement): the first manifest carried a Gradescope
TAAP Query and a Note covering three requisitions (Grubhub, The Economist, The Atlantic).
The user struck both. Only the process-level items survived: the review outcome
framework, the WCAG baseline, the impact-matrix gaps and the TAAP review practices.

### No Note for state the graph already holds

Before proposing a Note, check whether a flag, property or edge already records the
fact. If one does, the Note duplicates the record and adds nothing. A Webpage with
`no_longer_exists = true`, an implementation with `retired = true`, a rename already
made, an `accountable_community` edge someone set live in the meeting: each of these
is the record. A Note is for what the structure cannot hold, such as a reason, a
count, or a condition nobody has modelled. When the meeting adds only "the page is
dead, there is no replacement yet", the flag already says the page is dead and the
missing replacement is not a fact about anything that exists. Write no Note.
(Calibration, 2026-11-16 SFSU final evidence review: a Note on LMS Promotional
Materials restated the dead-page flag set in the meeting. The user struck it.)

Check every live edit a meeting reports by reading it back during recon. List the
edits under "Already fixed live" in the gate, and write nothing for them.

### Where a Note attaches — the implementation, not just the indicator

Routing a fact to Note is half the decision. The other half is what it hangs off, and
the default is wrong. A note attached only to a YearSuccessEvidence floats at indicator
level, where it reads as generic commentary; the same note attached to the implementation
it describes is operational detail about a named thing, and it reaches the evidence tree
a status review walks. Most notes worth keeping describe how something operates, so most
notes belong on an implementation.

**The test.** Does this fact say how a named, existing thing works, fails, or is bounded?
Then it documents that thing. Is it a rule, a position or a state of affairs that no
implementation yet carries? Then it is indicator-only, and say so rather than forcing it.

| The fact | Where it goes |
|---|---|
| How a review closes, what a tool cannot rate, who performs a step, what a form receives | the implementation, plus its indicator |
| Counts that change what an implementation's own figures mean | the implementation whose content is those figures |
| A drafting or decision rule that binds the next instance | the process that authors instances, not the one instance |
| A rule agreed in the room that no procedure states yet | the indicator alone |
| Campus structure, a gap with no owner, history | the indicator alone |

**The wiring, all three edges.** An implementation note carries the documentation edge
AND the indicator edge AND the minutes edge. The documentation edge is year-curated, and
excluding the reporting year is what stops the note rendering twice: once under its
indicator, once under the implementation's documentation list.

```cypher
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(author)
MERGE (impl)-[d:is_documented_by]->(n)
ON CREATE SET d.added_date = date('<today>'), d.modified_date = date('<today>'),
              d.included_in_years = [], d.excluded_from_years = ['<reporting year>']
```

**Three traps.**

- **Do not attach a rule to published guidance that does not state it.** A note on a
  Guidance node reads as though that page says it. When the rule is days old and lives
  in no document, indicator-only is the honest placement. (Calibration, 2026-11-12: the
  signage second-channel rule. `SSU Accessible Procurement Guidance` covers signage in
  scope and says nothing about the rule, so the note stayed on 4.6-pro-ssu alone.)
- **The implementation does not have to evidence the note's indicator.** Sometimes the
  crossing IS the finding. (Calibration: the CSUEB barrier report form evidences
  1.19-web-csueb; the note about library barriers went on the form and on
  7.11-ins-csueb, because routing library barriers through that form is the proposal.)
- **A mismatch can be a missing evidence link, so report it.** When an implementation
  plainly answers an indicator it does not evidence, say so in the gate and the report.
  Do not add `is_evidence_for` in the same breath; that edge asserts far more than a
  note, and it is the user's call. (Calibration: the CSUEB LTI gate holds the review
  authority 1.11-pro asks about and does not evidence 1.11-pro-csueb.)

Find the candidates by pulling what already evidences the target indicator, and by
searching implementation titles and descriptions for the subject:

```cypher
MATCH (i)-[:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: $yid})
RETURN labels(i), i.title, i.unique_id, i.retired
```

Check the candidate's own description before writing, so the note adds detail instead of
repeating what the node already says.

### Writing Recommendation and Concern detail

**All prose here follows `app/database/ontology/writing-style.md`** (the project writing style): no marketing vocabulary, no em dashes, one claim per sentence, name the relation instead of gesturing at it, no throat-clearing. Quoted material and success-indicator text are exempt and go in verbatim.


State the thing. Do not narrate the meeting. Four or five plain sentences, each
asserting one condition that should hold.

- `Recommendation.detail` = what closing it looks like, and who owes the next move.
- `Concern.detail` = why no path exists yet.
- Everything else — history, how the ask arose, who said what, why you routed it this
  way — is a **Note** on the same YSE. Never repeat it in the detail.

No "Agreed with X on <date>" openers, no numbered lists, no date stamps, no pointer
back to the notes: the node already carries its own date and author, and the reader
sees both records side by side. Both fields render on the public report, where the
reader wants the ask, not the archive. A detail that opens with context is a Note
wearing the wrong label.

### Writing Plan name and description

A Plan is **work someone will complete**, not a topic someone discussed. Both
fields go wrong in the same way — by describing the subject instead of the task.

**`Plan.name` must be a completable task, verb-led.** The test: could someone set
this to Completed and have that be unambiguously true or false? A noun-phrase
lifted from the transcript fails the test, because a topic is never finished.

| Not a plan name | A plan name |
|---|---|
| `SFSU: CEETL Teaching Square rollout` | `SFSU: Verify CEETL Teaching Square rollout` |
| `SFSU: AT accessibility documentation catalog` | `SFSU: Publish the AT accessibility documentation catalog` |
| `SFSU: Captioning vendor` | `SFSU: Execute the Verbit captioning contract` |

Keep the campus prefix — it keeps names unique across campuses, which the MERGE
depends on. Start the rest with a verb: publish, verify, document, deliver,
allocate, wire, obtain, decide.

**`Plan.description` must state what needs to happen, not what the thing is.**
This is the mistake to watch for, because the source material is *about* the
subject, so the subject is what comes to hand. Ask: does this paragraph describe
a thing, or describe work? If a thing — it belongs on the implementation node, or
in a Note. The plan wants the task, the owner, and the done-condition.

- **Never duplicate an implementation's description into a Plan.** When a Plan and
  an implementation cover the same programme, the implementation says what it IS
  and the Plan says what must HAPPEN. If both paragraphs read alike, one is wrong.
- Include the done-condition explicitly — the reader should be able to tell when
  to flip `plan_status` without asking anyone.
- Background, funding structure, history and who said what go in a **Note** on the
  same YSE, exactly as with Recommendation and Concern detail.

Calibration (2026-08-20 SFSU): a plan was filed as `SFSU: CEETL Teaching Square
rollout`, with a description that explained what a Teaching Square is, who leads
it, and how the stipends are funded. Every sentence was true and none of it was a
plan — the programme description belonged on the Guidance node, and the name named
a topic nobody could ever mark complete.

### Writing implementation descriptions

**Two or three sentences saying what the thing IS.** An implementation description
is a standing definition, not a record of how we came to know about it. Written
right, it reads the same whether it was captured today or three years ago, and it
does not age when the next meeting happens.

Ask of every sentence: *would this still be true and still belong if I had learned
it from the campus website instead of a meeting?* If no, it is a Note.

Keep:
- what the work is, who runs it, and who it serves
- its standing structure — the levels, the strands, the cadence, the eligibility chain
- the durable facts a reader needs to recognise it

Move to a **Note** on the same YSE:
- **attestation** — "Attested by X on <date>", "X confirmed on <date>", "Recorded
  <date> from the CTET page". The Note already carries its own date and author
- **history and origin stories** — how the programme started, who chaired it before,
  what it replaced
- **corrections and their reasoning** — "Corrected <date>: completion letters are no
  longer issued. The earlier description claimed…". Correct the sentence and let the
  Note explain. A description that argues with its own previous version is a
  changelog wearing the wrong label
- **naming disputes, verification flags, as-heard caveats**
- **specific instances** — individual cohort date ranges, one session in one March,
  this year's dollar amounts, who attended
- **anything scoped to one reporting year.** The node outlives the year

Do not append. The failure mode is additive: each ingest adds a paragraph about what
that meeting said, and after three cycles the description is a meeting log with a
definition buried at the top. Rewrite the sentence instead, and put the change in a
Note.

Calibration (2026-09-03 SSU): `CTET Canvas Professional Development Ladder (Levels
1-3)` reached 2,093 characters across sixteen sentences — three Fall 2025 cohort
date ranges, a paragraph correcting the completion-letter claim, and a paragraph
disputing the word "Ladder". Every sentence was true. Three of sixteen said what the
programme is. The same ingest wrote six new implementations averaging 800 characters
each, all carrying "Attested by … on 2026-09-03" and their own origin stories, all of
which was already recorded in the Notes attached to the same YSEs.

### Implementation sub-routing (all S1)

Repeatable workflow, no endpoint → **Process** · documented step-by-step method →
**Procedure** · standing on-demand capability → **Service** · advisory/training
material → **Guidance** · time-bound with an end state → **Project** · institutional
mandate → **InternalPolicy**. Title suffixes the operating unit: "Canvas Course
Remediation (CTET)".

## Edge-wiring strength

Edges assert harder claims than nodes; grade them separately.

- **`is_evidence_for`**: implementation at S1 AND an on-subject SI match (read the SI
  text from recon; don't wire by vibes). Plausible-but-uncertain → `has_note` instead.
  Set `control` when attested: `'external'` when the owners rely on a practice they
  don't control, `'internal'` when they operate it. Relative to THIS YSE.
- **`furthers_yse`** (Plan): one or two best matches; don't spray.
- **`worked_on {role_handle, note, added_date}`**: only people who demonstrably do the
  work. MERGE with `role_handle` inside the pattern. Handles from the seeded Role set.
- **`implements`** (Person → YSE): accountable for that evidence area.
- **`holds_role`**: record PD status honestly (`in_position_description=false` +
  `pd_description` when informally absorbed).
- **`owned_by`**: custodial, usually exactly one.
- **`uses_tool` / `remediates`**: S1 use as described by the operator.
- **`addresses_evidence`** (Query → YSE): the YSE the answer would unblock.
- **`answerable_by`** (Query → Person): who OWES the answer — distinct from
  `query_raised_by` (who asked) and `query_settled_by` (who eventually answered).
  Set it whenever the source names someone who can settle the question, even
  loosely: *"Dawna would know via FDEC"*, *"Zach can answer that directly"*. Two
  people is fine when the source is genuinely unsure which of them owns it.
  **Why it matters:** the follow-up that chases this question groups by this
  edge. Left unset the owner survives only inside `detail` prose, which reads
  fine to a person and cannot be grouped by — so the chase goes to the whole
  room instead of the one person who can end it. Writing "Zach can answer this"
  into the detail and skipping the edge is the specific mistake to avoid.

## Anchoring

- **Year**: the CURRENT REPORTING year — the app's working default, NOT the latest
  rolled AcademicYear. Rollover scaffolds next year early while reporting continues
  (2026-2027 rolled 2026-07-28; reporting stayed 2025-2026). Confirm the WGP exists.
- **Campus**: each fact anchors to the campus whose program it describes; multi-campus
  meetings split into per-campus nodes.
- **Working group**: instructional content = `ins`, public web = `web`,
  purchasing/contracts = `pro`.
- **Cross-campus/SFBRN work**: anchor under the convening campus's WGP (usually sfsu).

## Verify before commit — the decision manifest (required gate)

After routing but BEFORE any Cypher, present every decision and STOP. The user is
reviewing judgment, not syntax — lead with WHY. Omit empty sections except where noted.

```
## Anchors               year / campus / WGP targets, and why
## Identity resolutions  name → node (or "create new"), evidence, as-heard flags
## Implementations       type + signal tier + quote, sub-routing reasoning, owner,
                         participants + role handles, tools, remediation targets
## Evidence wiring       every is_evidence_for / furthers_yse / implements: which SI
                         (quote it) and why on-subject; flag downgraded-to-note
## Plans                 WGP anchor, plan_status + the commitment language, furthers_yse
## Questions settled     each open Query the source ANSWERS + the answer text. Settle
                         them in this ingest. ALWAYS PRESENT, even if "none of N".
## Queries               category, the open decision, who raised it, WHO OWES THE
                        ANSWER (answerable_by), which YSE
## Concerns              the issue, its YSE, who raised it, and why it is a Concern
                         rather than a Recommendation or Plan — i.e. what the source
                         does NOT say about resolving it
## Guide coverage        per bar element: converted / probed-but-empty / not reached
## Notes                 name, what it captures, which YSE + minutes, and WHICH
                         IMPLEMENTATION it documents — or, for each one with none, the
                         candidate considered and why it was rejected
## Tools / Assets        new vs existing, S1-use evidence for each new Tool
## Down-routed, omitted  what was heard but routed weaker or dropped, one line each
```

On approval: write the Cypher, EXPLAIN-validate, execute. Any deviation forced by
validation or a late finding → stop and re-present the delta first.

## Mechanical conventions (non-negotiable)

- MERGE on each label's unique key: `Person.name`, impl `.title`, `Note.name`,
  `Tool.tool_identifier`, `Plan` by `name` (keep names unique, campus-prefixed).
- Department / College MERGE with BOTH labels: `MERGE (d:Department:OrgUnit {name:…})`.
  A single-label node 500s every neomodel read of that class.
- **Concern** has no natural unique key. MERGE on the `has_concern` pattern with the
  concern text, or guard with an existence check — never blind CREATE.
- Every `ON CREATE` sets `unique_id = randomUUID()` plus neomodel defaults
  (`Person.active/can_approve_yse`, `Person.ati_involvement` = `"contact"` unless the source
  shows ATI work, `Note.include_in_report`,
  `Plan.is_key_plan/is_campus_plan/abandoned`, `Query.status`, `Concern.status`).
- Note naming `<slug>-<mon>-<year>-yse:<year_identifier>-<8hex>`, with a LITERAL hex
  suffix, because a generated one gives the note a new name and duplicates it on re-run.
  Attach `has_note` to BOTH the YSE and the MeetingMinutes, `created_by` → the ingesting
  user, and `is_documented_by` from the implementation it describes, year-curated. See
  "Where a Note attaches".
- `Plan` MERGEs on **`description`**, which is the enforced unique constraint. `name`
  carries none, so merging on it can create a second node that then violates the
  description constraint and fails the file.
- Dates as `date('YYYY-MM-DD')`. Prose double-quoted (apostrophe-safe); statements end
  `;` at end-of-line only (the validator splits on that).
- File → `app/database/batch/auto-assignments/ingest_<date>_<topic>.cypher`, nowhere
  else, with a header carrying source, recon findings, identity mappings, as-heard
  flags, and every judgment call from the approved manifest.
- **Stamp the source minutes**: last statement sets `ontology_ingested = true`,
  `ontology_ingest_date`, and `ontology_ingest_note` (counts summary) on every
  MeetingMinutes the ingest anchored to. An already-stamped node means enrich, not
  re-create.
- Validate and execute ONLY through the runner, never ad-hoc scripts:
  `run_file <file>` then `run_file <file> --execute`. The runner hands the file to
  `neo4j-cli query --rw --atomic`, so a failure anywhere rolls the whole file back.
  The CLI reports no write counters, so idempotence is confirmed by read-back, not
  by a zero-write message: count the anchors again after the run and compare.

## Post-run report

Counts created vs enriched per category, **verified by read-back query, not assumed**;
any unexpected merges; unresolved identities still needing verification; a pointer to
the saved .cypher file. Confirm by read-back that the minutes carry
`ontology_ingested = true` with the counts summary — the stamp is not optional.
