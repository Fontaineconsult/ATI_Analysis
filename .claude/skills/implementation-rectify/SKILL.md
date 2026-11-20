---
name: implementation-rectify
description: Audit and repair how implementations are wired — accountable communities, evidence links, and the sources behind them. Three entry points. From a Community of Practice, walk its indicator stakes and fix accountable_community coverage. From a YearSuccessEvidence, find implementations that SHOULD evidence the indicator and do not. From the /implementations context, take a whole set, refresh its Source Text, find members that describe the same work, sweep the hosts it already cites for pages and downloadable files it does not. Proposes; writes only on approval. Triggered by "rectify", "implementation-rectify", "audit community accountability", "what implementations are we missing on 7.3", "is anything unwired", "check this set for overlap", "sweep the sites we already cite".
---

# Implementation rectify — find the wiring that should exist

Three questions, one skill, because all three are the same defect seen from
different ends: something exists — work, a page, a file — and is not connected to
the thing it answers for.

- **CoP mode** — start at a Community of Practice, walk its indicator stakes, and
  fix `accountable_community` on the implementations underneath.
- **YSE mode** — start at a YearSuccessEvidence, and find implementations that
  should carry `is_evidence_for` to it but do not.
- **Corpus mode** — start at the `/implementations` context with a whole set,
  refresh the Source Text behind it, then read the set against itself for members
  that describe the same work, and against the hosts it already cites for pages and
  downloadable files it does not.

Every mode PROPOSES. Nothing is written until the user approves, because all three
are judgment about meaning, not shape, and a wrong edge is worse than a missing one:
an unwired implementation is an honest gap, a wrongly wired one is a false claim
about evidence that a maturity review will then grade.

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

## Registry queries first, ad-hoc reads last

Every read in this skill goes through a registry query when one exists. Each mode
below names the registry query for each of its steps, and those are the reads the
run uses. An ad-hoc `neo4j-cli query` is allowed only when no registry query can
answer the step. Before writing one, name in the session the step it serves and the
registry queries checked and found insufficient.

The rule exists because hand-written reads fail without any error. On 2026-11-19 an
SFSU Goal 1 pass wrote its own reads and guessed three property names
(`si.indicator`, `s.name`, `n.note`), each of which returned null. It also never
selected `depreciated`, and so rated Academic Senate policy S08-249 as Full evidence,
although the policy had been depreciated since 2012. `yse_maturity_evidence` would have
excluded the policy, because the registry queries filter depreciated,
`no_longer_exists` and retired items.

When an ad-hoc read is unavoidable:

1. Pull the node type's properties first (`describe_node_type`, or `keys(n)` on one
   node). Never guess a property name.
2. Select `depreciated`, `no_longer_exists` and `retired` on every documentation item
   and implementation the read returns. Treat any item carrying one of these flags as
   absent.
3. If the next run will ask the same question, add the read to
   `query_registry.yaml`, run `run_query --validate`, and use the new entry from that
   point on. Mention the addition in the report.

**A rating rests on live documentation only.** A depreciated page is not evidence for
any year, whatever `included_in_years` on its edge says. A depreciated item that is
included for the year under review is a curation contradiction. Report it as a
finding, and do not read it as support.

## Before anything: load the principles

Run this once at the start of the session, before recon or any other query, and keep
the result in context:

```bash
python -m app.database.cypher_runner.run_query --query principles_context
```

It returns every Principle node: the framework's commitments, with the law, policy and
scholarship that ground or contest each one. They are the standard every call in this
skill is made against. Accountability calls rest on `principle:closest-to-capacity`, `principle:institution-wide-responsibility` and `principle:shared-responsibility-requiring-coordination`; read them before proposing any owner.

When a principle decides a call, name it by handle (`principle:closest-to-capacity`) in
the gate, manifest or report, so a reader can see which commitment did the work. When
the material in front of you contradicts a principle, say so rather than bending the
material to fit; the principle may be the thing that is wrong. Do not re-run the query
in the same session unless a principle has been edited. If it fails, say so before
continuing.

---

# CoP mode — accountable community coverage

**A stake is not ownership.** A community holding a stake in an indicator does NOT
make it accountable for every implementation evidencing that indicator. Faculty
Development has a stake in `7.5-ins`; the Accessible Media Quick Converter under it
is DPRC's, and `accountable_community = Alternative Media` is correct. Assigning by
stake alone overwrites true accountability with a guess.

## Walk out

| Step | Registry query |
|---|---|
| Resolve the community name | `list_communities` |
| Description, members, stakes | `community_detail --param community_name=<name>` |
| Implementations under the stakes | `cop_stake_implementations --param community_name=<name> --param academic_year=<year>` |
| Owner and community coverage for one campus's set | `corpus_accountability_coverage` |
| Sources behind an ownerless node (signal 4) | `source_text_candidates_for_implementation` |

Communities are campus-agnostic, so the walk fans across campuses. The community's
`description` from `community_detail` is the practice area the rubric tests against.

## Five buckets

| Bucket | Condition | Action |
|---|---|---|
| **Correct** | already this community | confirm |
| **Elsewhere** | a DIFFERENT community | **leave alone**, report why it is plausible. Flag as wrong only if that community's practice area plainly does not cover the work — and propose, never rewrite |
| **Assignable** | unassigned + a signal below | propose |
| **Belongs elsewhere** | unassigned but plainly another unit's practice | propose THAT community |
| **Undecidable** | unassigned, no owner, no unit named anywhere | report. **Do not guess** |

Retired implementations are listed separately and never assigned.

## Signals, strongest first

1. **Owner is a member of this community** — `(i)-[:owned_by]->(p)-[:member_of_community]->(c)`. Sufficient alone.
2. **Participants are members** — same edge via `worked_on`. Weaker.
3. **Title or description names the community's unit** — CEETL, CTET, DSS. Test against the community's own description, not intuition about its name.
4. **Attached documentation names the unit** — a page called "Office of Faculty Development" is real evidence for an ownerless node.
5. **Sibling consistency** — near-identical work at another campus already carries this community. Supporting only.

Signals 3–5 alone: propose with the reasoning shown so the user can veto.

---

# YSE mode — missing evidence links

Given `<year>-<composite_key>-<campus>`, find live implementations that plausibly
evidence this indicator and are not wired to it. Read the SI text first and
decompose it: 7.3-ins is *"create, distribute, and update EXAMPLES of accessible
instructional materials"* — the object is examples, so templates, samples,
exemplars and checklists are on-subject and a remediation pipeline is not.

## Reads, in order

| Step | Registry query |
|---|---|
| Resolve a goal or working group to its YSEs | `campus_bar_coverage --param campus_abbreviation=<c> --param academic_year=<y> --param working_group_code=<wg>` |
| Indicator text, bars, status, current links, live documentation, notes, plans | `yse_maturity_evidence --param year_identifier=<yse>` |
| Bar claims, requirement by requirement | `yse_bar_coverage --param year_identifier=<yse>` |
| Search 1, cross-campus peer | `peer_evidence_for_indicator --param composite_key=<key> --param academic_year=<y> --param campus_abbreviation=<c>` |
| Search 2, sibling indicator | `implementations_for_campus --param campus_abbreviation=<c>`, filtered to the goal's composite keys |
| Search 3, subject match | `search_implementations --param search_text=<noun>`, once per decomposed noun |
| Search 4, orphans | `implementations_without_evidence` |
| A candidate's sources | `source_text_candidates_for_implementation --param implementation_title=<title>` |
| Existing notes, before proposing one | `notes_for_yse`, `notes_for_implementation` |

Run `yse_maturity_evidence` first, on every YSE in scope, before any search. Its
`implementations[].documents` and `webpages` hold only live items, and these are the
only sources a rating may cite. When a goal holds several YSEs, review them one at a
time.

## Four candidate searches

1. **Cross-campus peer** — what other campuses wire to the SAME composite_key. If
   SSU wires two templates to 7.3-ins and SFSU wires none, ask what SFSU's template
   is. The strongest signal, because it is the same indicator read by other people.
2. **Sibling indicator** — implementations at this campus on other indicators under
   the SAME goal. Evidence often lands on one sibling and not the others.
3. **Subject match** — title/description (and `raw_text`, where /get-source-text has
   filled it) against the SI's decomposed nouns and verbs.
4. **Orphans** — live implementations with no `is_evidence_for` at all. Rare and
   always worth reporting: work nobody has connected to anything.

## Rating a candidate

Propose a `strength` with every link, because an unrated edge is a claim without a
qualifier and the report renders it as such:

- **3 Full** — directly and completely addresses the indicator's requirement
- **2 Partial** — addresses some requirements, not all
- **1 Indirect** — helps without directly addressing it
- **0** — do not propose the link at all; say why it looked like a candidate and was rejected

Set `control` when the source supports it: `external` when the campus relies on a
practice it does not run (SFBRN, the CO, a vendor), `internal` otherwise.

**Reject loudly.** A candidate that surfaced from a search and failed the subject
test is worth one line in the report — it tells the user the search ran and what it
caught, and stops the same false positive being re-proposed next run.

---

# Corpus mode — a set read against itself and against its sources

Entry is the `/implementations` context, so the unit is a set, not a node: every
implementation of a type (`/implementations/Service`), a campus inventory, a
community's or a working group's, or an explicit list the user names.

Three questions that only a set can answer:

1. Does the graph hold what the sources actually say? (**refresh**)
2. Do two members describe the same work? (**overlap**)
3. Do the hosts already cited hold pages and files no member cites? (**sweep**)

## Step 0 — Bound the set, and say how big it is

```
# a campus inventory, with each node's description, indicators, and webpage URLs
run_query --query implementations_for_campus --param campus_abbreviation=sfsu

# a subject slice across types
run_query --query search_implementations --param search_text="captioning"

# the same set, with source-text readability and accountability already joined on
run_query --query corpus_source_text_status --param implementation_label=Guidance --param campus_abbreviation=csueb
run_query --query corpus_accountability_coverage --param implementation_label=Guidance --param campus_abbreviation=csueb
```

`implementations_for_campus` is the best opening read because it returns the
descriptions and the webpage URLs together, which is exactly the input steps 2 and 3
need. Retired members are listed and then excluded from every proposal.

Each member costs a fetch per documented page plus a share of the host sweep. State
the member count and the host count before starting and let the user cut the scope,
rather than discovering at item 30 that they meant six nodes.

## Step 1 — Refresh the Source Text (delegate, do not reimplement)

Run `/get-source-text` over the set. That skill owns the fetching contract: the four
failure modes, the PDF path, and the rule that a write passes `unique_id` and
`raw_text` and nothing else, because every other argument on `update_webpage`
reassigns an association.

Two things this mode adds to it:

- **A corpus run is the ask** for members with no mirror, so fetch those. For members
  that already have one, list the capture date and re-fetch only on the user's word.
  Overwriting a good mirror with a login wall is how this does damage.
- **Unread members stay unread.** A member whose pages 403 or 404 goes into steps 2
  and 3 marked unread, and every finding that touches it says so. Overlap and
  coverage claims made from titles alone are guesses, and in a report they read
  exactly like claims made from text.

## Step 2 — Overlap

**Overlap is not automatically a defect.** Three kinds, one of which is:

| Kind | Example | Verdict |
|---|---|---|
| **Cross-campus parallel** | SFSU and SSU each run a captioning request service | Correct. Campuses are separate practice. Never merge across campuses. |
| **Deliberate layering** | a Guidance that explains the Procedure beneath it | Correct where the types differ and each carries its own sources. Report the pair so the relation is on the record. |
| **Same work, same campus, two nodes** | two Services at one campus whose pages are the same intake form | The defect. Propose consolidation. |

Signals that two members are the same work, strongest first:

1. **Shared documentation** — the same Webpage or Document `unique_id` on both, or
   two Webpage nodes carrying the same URL. Strongest, because someone already
   treated one source as covering both. `corpus_shared_documentation` returns these
   directly, including the pairs where the other side is outside the set.
2. **Same source text** — mirrors that name the same service, form, office or owner.
   Compare `raw_text`, not titles: differently named nodes routinely quote the same
   page, and identically named nodes routinely do not.
3. **Same owner and same subject** — `owned_by` matches and the descriptions
   decompose to the same nouns and verbs.
4. **Identical evidence footprint** — the same YSEs at the same campus. Supporting
   only; sibling work legitimately shares indicators.

Title similarity alone is not a signal. Report it as a naming question.

**Do not merge and do not retire on your own reading.** There is no merge action, and
consolidation drops what the loser holds: evidence links with their strength and
control, documentation year curation, participants, annotations. Report the pair, say
which node holds the richer wiring, and name what the other one holds that the keeper
does not. The user decides. If they do, the order is: relink documentation and
evidence onto the keeper, read back, then retire the other with a note naming the
keeper. Never delete.

### Thin members

The fetch also exposes the inverse of overlap: a member whose description says less
than its own source text does. Propose a rewritten description where the mirror
supports a fuller one, one member at a time and never as a batch. Descriptions follow
the writing style, and the source text is quoted material, so a description is
written from it rather than pasted out of it.

## Step 3 — Domain sweep

For each distinct host across the set's live webpages, look for pages on that host
that cover the same subject and that no member cites.

This is the step that runs away, so it runs on stated limits:

- **Same host only.** A link off the host is a finding to name, not a page to fetch.
  If a campus keeps its accessibility content on a second host, report the host and
  ask before extending the sweep to it.
- **Two hops from a cited page.** Links on pages already mirrored, and links on
  those. Past that it stops being nearby and becomes a crawl.
- **Subject test before proposal.** A page qualifies only if it names the same
  service, policy or process as a member. An index page that merely links to it is
  navigation. Say you saw it and rejected it.
- **A stated cap per host.** Report pages examined alongside pages proposed, and stop
  at the cap rather than exhausting a site.

Rate every candidate the way YSE mode rates an evidence link, and for the same
reason, that an unrated proposal reads as an unqualified claim:

- **3 Full** — the page is the implementation's own documentation
- **2 Partial** — it covers part of it: a form, a schedule, an FAQ, a contact page
- **1 Indirect** — it mentions the work inside a wider subject
- **0** — do not propose it; give it one line saying what caught it and why it failed

A candidate already in the graph under a different implementation is not a duplicate.
Documentation legitimately serves more than one implementation, so the proposal there
is `assign_documentation_to_implementation` on the existing node, not a second Webpage
carrying the same URL. Check the URL against the graph before proposing a create, with
`corpus_host_urls_in_graph --param host_fragment=<host>`.

## Step 4 — Downloadable files

Report every downloadable file seen on a scanned page: `.pdf`, `.doc(x)`, `.ppt(x)`,
`.xls(x)`, `.csv`, and any link marked as a download whatever its extension.

**Report, never auto-attach.** A file on a campus page may be a policy the graph
already holds, a governance item rather than documentation, a form belonging to
another unit, or a superseded copy of something current.

Per file: the page it was found on, the link text, the URL, the extension, and whether
a Document already exists with that `uri_path`. The same PDF linked from three pages
is one Document, so resolve that before proposing anything.

Approved files become Documents by `uri_path`, the external URL. Do not upload them.
The file-storage path is for files the user hands us; mirroring someone else's site
into our storage is a different decision and not this skill's to make. Once the
Document exists, `/get-source-text` fills its `raw_text`, extracting PDFs with `pypdf`
per that skill.

---

# Where the artifacts go (all modes)

Every mode produces two kinds of artifact, and both are project files. **Neither goes in
a scratchpad or a temp directory.** These are ETL: the record of what was changed in the
graph and how, and they are reviewed and committed like any other code.

## The writes go in a batch Cypher file

`app/database/batch/auto-assignments/<prefix>_<YYYY_MM_DD>_<slug>.cypher`, `curate_` for a
rectify pass (`ingest_` is for new source material, which this is not). One file per run:

```
python -m app.database.cypher_runner.run_file <file>            # EXPLAIN-validate
python -m app.database.cypher_runner.run_file <file> --execute  # validate, then run
```

Write it before running anything, present it as the proposal, and execute it on approval.
The file IS the proposal, so a bucket the user vetoes is deleted from it rather than
skipped at run time.

Follow the existing files: a header block giving the date, WHY the pass ran, what the
searches found, and a numbered section list; then one section per bucket. Say in the
header what the run deliberately did NOT do and why, because next year's reader cannot
tell a considered omission from an oversight.

Make it idempotent. `MERGE` on the natural key (`url` for a Webpage, `uri_path` for a
Document) and put content in `ON CREATE SET`, so a re-run is a no-op and a fresh database
reproduces the same state:

```cypher
MERGE (w:Webpage {url: "..."})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "...", w.description = "...", w.include_in_report = true;

MATCH (i {unique_id: "..."})
MATCH (w:Webpage {url: "..."})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("YYYY-MM-DD");
```

A node created from raw Cypher gets no `unique_id` unless you set one, so set it
`ON CREATE` every time. Execution reports `nodes created=N, relationships created=N`,
which is the read-back: a second run of a good file creates nothing.

**`raw_text` never goes in a batch file.** `raw_text_captured` is stamped by
`queries/documentation/update.py`, and raw Cypher bypasses it, leaving a mirror with no
capture date. Source Text is filled through `/get-source-text` and its update path, and
the batch file's header records that it was done there.

## The reads go in the query registry

A recon query worth running twice belongs in
`app/database/cypher_runner/query_registry.yaml`, not in a loose file:

```
python -m app.database.cypher_runner.run_query --list
python -m app.database.cypher_runner.run_query --query <name> --param k=v [--table]
```

Corpus mode's four are already there, all taking `implementation_label` (a label such as
`Guidance`, or `''` for every implementation type) and `campus_abbreviation`:

| Query | Step |
|---|---|
| `implementations_for_campus` | 0 — bound the set; descriptions and webpage URLs in one read |
| `corpus_source_text_status` | 1 — readability, per documentation item, with capture dates |
| `corpus_shared_documentation` | 2 — signal 1, documentation cited by more than one implementation |
| `corpus_host_urls_in_graph` | 3 — what a host already has in the graph, before proposing a create |
| `corpus_accountability_coverage` | feedback — community, owner, owner's communities, description length |

CoP mode and YSE mode have their own registry queries, `cop_stake_implementations` and
`peer_evidence_for_indicator`, listed in each mode's reads table. Every step in every mode
maps to a registry query, so a run that writes an ad-hoc read has to say which step none
of them answers (see "Registry queries first, ad-hoc reads last").

An ad-hoc read runs through `neo4j-cli query`, never through Python that opens a driver.
Add a query rather than running an ad-hoc read whenever the same question will be asked of
the next set. `run_query --validate` checks the registry after an edit.

---

# Writing (all modes)

Present every bucket and finding and STOP.

Every write goes through **neo4j-cli and nothing else**, in every session. Not the HTTP
API: graph work never writes through the data-api, even though its endpoints wrap the same
create functions. The artifact IS the proposal: write the batch Cypher file described
above, show it, and execute it on approval with `run_file --execute`, which runs it
through `neo4j-cli query --rw --atomic`. A single edit the user asks for by name may go
straight through `neo4j-cli query --rw` (confirm first). Never loop single writes over a
set, because a loop leaves no reviewable record of what changed. Bind-check every anchor
before executing, and read back after.

The patterns below were verified on 2026-10-06
(`curate_2026_10_06_sfsu_web_content_training.cypher`,
`curate_2026_10_06_sfbrn_accessibility_services.cypher`).

Accountable community:

```cypher
MATCH (i:Guidance {unique_id: "<uid>"})
MATCH (c:CommunityOfPractice {name: "<name>"})
WHERE NOT (i)-[:accountable_community]->()
MERGE (i)-[:accountable_community]->(c);
```

The `WHERE NOT` guard keeps a run from overwriting a community someone already set.
Changing an existing one is a separate, named decision.

An evidence link carries `strength`, `control` and a `rationale` in one statement. An
unrated link renders in the report as an unqualified claim, so rate it in the same run:

```cypher
MATCH (i:Service {unique_id: "<uid>"})
MATCH (y:YearSuccessEvidence {year_identifier: "<year>-<key>-<campus>"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal", e.rationale = "...";
```

To re-rate an existing link, `MATCH` the edge and `SET e.strength`. `satisfies` handles
must belong to the indicator the YSE tracks (see `IsEvidenceForRel`). Leave them unset
unless the companion bar element is named.

All seven implementation types carry `accountable_community` (the four doing types
plus Guidance, InternalPolicy, Tracking); TAAP does not. Never touch
`accountable_working_group` — narrower edge, different meaning, four types only.
Never touch `status_is`.

## Corpus mode writes

A new page, `MERGE`d on its natural key so a re-run creates nothing. Set the Webpage
defaults the app sets:

```cypher
MERGE (w:Webpage {url: "..."})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""), w.name = "...",
              w.description = "...", w.include_in_report = true,
              w.depreciated = false, w.no_longer_exists = false;
```

A downloadable file is a `Document` `MERGE`d on `uri_path` (the external URL). Leave
`file_path` and `storage_key` unset; they belong to uploads.

Linking documentation, for a new page or one already in the graph, carries the year
curation the app writes on the edge:

```cypher
MATCH (i:Guidance {unique_id: "<uid>"})
MATCH (w:Webpage {unique_id: "<uid>"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("YYYY-MM-DD"), r.modified_date = date("YYYY-MM-DD"),
              r.included_in_years = ["<year>"], r.excluded_from_years = [];
```

Adding a year to an existing edge: `MATCH` it and `SET r.included_in_years =
r.included_in_years + ["<year>"], r.modified_date = date(...)`, guarded by
`WHERE NOT "<year>" IN r.included_in_years`.

A rewritten description is a single `SET i.description = "..."`, one member at a time.
Write it from the source text, not pasted out of it.

A new implementation is `MERGE`d on `title` with `ON CREATE SET unique_id`, `retired =
false` and `description`. Add `owned_by`, `uses_tool` and documentation in the same file.

Consolidation runs only on the user's decision, and relinking comes first. Relink
documentation and evidence onto the keeper, read back, then retire the other:

```cypher
MATCH (i:Service {unique_id: "<uid>"})
SET i.retired = true, i.retired_date = date(),
    i.retired_note = "Consolidated into <keeper title> (<keeper uid>)";
```

Never delete.

# Feedback

Counts per bucket, then what is worth acting on beyond the edges:

- **Ownerless work** — for most undecidable items the fix is naming an owner, not
  guessing a community. Say so rather than proposing a community anyway.
- **Stakes or indicators with no implementations at all** — a coverage gap or a
  stake that should not exist. Say which you think it is.
- **Coverage moved** — how many were wired before, how many after.

Corpus runs report three more things, because the run is only auditable if its own
reach is on the record:

- **Readability** — how many members the set could actually be read from, and which
  went unread with the reason. Every downstream finding inherits this number.
- **Overlap by kind** — the cross-campus and layered pairs counted separately from
  the same-campus duplicates, so a large pair count does not read as a large defect
  count.
- **Sweep reach** — per host: pages examined, pages proposed, pages rejected, files
  found, and how many of those files the graph already held.
