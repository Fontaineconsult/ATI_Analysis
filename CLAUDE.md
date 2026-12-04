# ATI Analysis — Codebase Guide

A Flask + neomodel + Neo4j knowledge graph for tracking the CSU Accessible Technology Initiative across multiple campuses, with a React frontend.

## Stack

- **Backend:** Python 3.12 + Flask + neomodel ORM over Neo4j (Bolt). Live DB at the address in `app/.env.development`.
- **Frontend:** React 18 + Chakra UI + axios + react-router-dom (CRA-based).
- **Tests:** pytest (backend, project root); Jest + React Testing Library (frontend, via CRA).

## Frontend design

When building or restyling any frontend area, follow the canonical visual + interaction
language in **`claude_files/design-sense.md`** (the "design sense"). It codifies the newer
"graph components" language (Assets/Governance/Indicators) as the standard — color/spacing
tokens, the stat-strip + 1:2 master-detail shell, `Card`/`Section` primitives, config-driven
badges, state treatments, accessibility conventions, and a "build a new area" recipe — plus
the legacy patterns to avoid. Read it before adding UI; keep it updated when design decisions
change.

## Writing style

All prose written for this project follows **`app/database/ontology/writing-style.md`**
(the "writing style"). It is the prose counterpart to the design sense: node text
(Recommendation/Concern detail, Plan description, Notes), follow-up emails, interview
guides, reports, commit messages, and code comments. It bans marketing vocabulary
outright, separates words that are fine as facts from the same words used as praise
(`robust` is a WCAG principle; "a robust pipeline" is puffery), forbids em dashes as an
anti-tell, and sets sentence rules: one claim per sentence, name the relation instead of
gesturing at it, no throat-clearing.

Quoted material is exempt and never edited. Success indicator text is quoted verbatim
because the Chancellor's Office wrote it, which is why `integrated` and `alignment` appear
in indicators 8.11-ins and 1.21-web. Skills that produce prose reference the guide rather
than restating it.

## Run quick reference

```bash
# Flask dev server
python run.py

# Backend tests (project root)
pytest                                       # all
pytest tests/test_campus_plans_api.py -v     # one file
pytest -m "not integration"                  # pure unit tests only

# Frontend tests (from app/frontend/src)
CI=true npm test                              # all, no watch mode
CI=true npm test -- --testPathPattern=services/api  # filter

# Academic-year rollover
python -m app.database.tools.create_new_ay_campus

# Batch cypher files (e.g. ontology-ingest output in app/database/batch/auto-assignments/)
# Both runners go through neo4j-cli (credential in the OS keyring); --execute is one atomic transaction
python -m app.database.cypher_runner.run_file <file.cypher>            # EXPLAIN-validate only
python -m app.database.cypher_runner.run_file <file.cypher> --execute  # validate, then run

# Curated single queries against the graph (registry: app/database/cypher_runner/query_registry.yaml)
python -m app.database.cypher_runner.run_query --list
python -m app.database.cypher_runner.run_query --query <name> --param k=v [--table]

# Direct Cypher from a terminal (reads need no flag; writes need --rw, ask first)
neo4j-cli query :schema --format toon
neo4j-cli query 'MATCH (c:Campus) RETURN c.abbreviation' --format toon

# Run graph_schema.py to install neomodel constraints
PYTHONPATH=. python app/database/graph_schema.py
```

## Codebase layout

```
app/
  __init__.py             # create_app(); imports are deferred inside the function (do not hoist)
  data_config.py          # Pure vocabularies/choices maps. Single source of truth. No graph imports.
  database/
    graph_schema.py       # All neomodel node + relationship classes
    identifiers.py        # make_yse_identifier, make_campus_plan_identifier, YEAR_PREFIX_LENGTH
    class_factory.py      # String→class registries; re-exports vocabularies from data_config
    queries/<domain>/{create,read,update,delete}.py   # All CRUD
    tools/                # One-off scripts: migrations, seeds, exports
    batch/                # Standalone .cypher files
  endpoints/data_api/
    __init__.py           # Blueprint declaration ONLY (do not eagerly load endpoint modules here)
    <domain>.py           # MethodView per domain; URL rules registered at file bottom
    errors/custom_exceptions.py   # NotFoundError, ValidationError, CrudError, ApiError
  frontend/src/src/
    services/api/{get,post,put,delete}.js  # All HTTP calls
    context/                               # SettingsContext (currentCampus, currentAcademicYear), DataContext
    components/dashboard_components/<area>/ # report_, settings_, implementation_, about_
tests/
  conftest.py             # Fixtures: neo4j_connection, sentinel_academic_year, cleanup_*, flask_client
  test_*.py
deployment/               # IIS deploy tooling + docs (see deployment/README.md)
  iis-deploy.md           # The deployment guide
  Setup-AtiIis.ps1        # Idempotent IIS provisioning; writes the full web.config
  web.config.template     # Placeholder reference for prod web.config appSettings (the config source)
  wsgi.py                 # WSGI entry point (deployed to the site root C:\www\ati)
  deploy_to_dprc_server.cmd  # Build frontend + robocopy app\ + wsgi.py to the host
```

## Patterns to follow

### Three graph access paths, and no fourth
The graph is reached one of three ways. **HTTP API:** Flask endpoints over
`app/database/queries/<domain>` (neomodel), the app's path. **MCP server:**
`app/database/cypher_runner/mcp`, with its own driver and credential, for Claude Desktop
and IDE clients. **neo4j-cli:** anyone in a terminal, including an agent session here;
the credential lives in the OS keyring and `run_query.py` / `run_file.py` wrap the CLI.
Nothing on the terminal path opens Bolt from Python or sees a password. Inline Python
that imports the driver or the queries layer, a scratch query script, `cypher-shell`,
or a direct hit on port 7687 is not an access path; the hook in
`.claude/hooks/graph_access_gate.py` refuses them. Details and setup in
`app/database/cypher_runner/cli/README.md`.

**The kind of work picks the path, in every session.**
- **Graph work** (skills, curation, ingest, reading or changing graph data) uses
  neo4j-cli and nothing else. Writes go through `neo4j-cli query --rw` (ask first) or a
  batch file run with `run_file --execute`. Never use the HTTP API as a stand-in for a
  data edit, even though its endpoints call the sanctioned create functions.
- **App development** (building or fixing the app) runs Flask and calls its endpoints to
  check behaviour. A write endpoint under development is tested with pytest's
  `flask_client` on sentinel data, not by curl against the live graph.

`.claude/hooks/graph_access_gate.py` enforces the line: it refuses PUT/POST/PATCH/DELETE
to the data-api, and it lets Flask start and GET requests through. When an app write function has side effects,
reproduce them explicitly in the Cypher and say so: `update_plan` to Completed also
stamps `completed_date`, links `completed_in_year`, and creates an Accomplishment via
`achieved_through`; `add_person` sets `unique_id`, `active`, `can_approve_yse` and
`ati_involvement`, and stores `email` lowercased. Read the function before writing its Cypher twin.

### People: involvement and identity
`Person.ati_involvement` (member / contributor / contact, vocab in `data_config`) says how a
person takes part in the ATI; `active` says only whether they are still in their role. People
pickers offer current members and contributors (`isAtiParticipant` in
`services/utils/personInvolvement.js`); pickers that attach outside people to records (TAAP
signers, vendor contacts, asset stewards, interviewees) offer anyone current. Imports create
contacts `ON CREATE` and never change an existing person's involvement. Email is the unique
identity key, stored trimmed and lowercased (`normalize_email` in `identifiers.py`); a person
without one is matched on name + campus. `Person.name` stays unique. `run_file`'s
person-identity gate refuses a batch file that MERGEs a Person by name when that name already
works at another campus, or writes an email that is unnormalized or held by someone else.

### Vocabularies live in `app/data_config.py`
Add new choice maps (`status_levels`, `working_groups`, `trajectory_choices`, etc.) to `data_config.py` — never to `class_factory.py` or inline in `graph_schema.py`. The `data_config` module has zero project imports, so anything can read from it without triggering load cycles. `class_factory.py` re-exports vocabularies from `data_config` for backward compatibility with older callers.

### Required-relationship invariants enforced by `queries/<domain>/create.py`
neomodel cannot enforce required `RelationshipTo` edges at save time. The codebase pattern is to put the create function in `app/database/queries/<domain>/create.py`. Example: `create_campus_plan` and `create_working_group_plan` live in `queries/committees/create.py`. **Never create a top-level `app/database/factories.py`** — it triggers the data_api circular-import cycle (see Gotchas).

The create function is the **only sanctioned creation path** for nodes with required edges. Calling `Node(...).save()` directly and connecting relationships ad hoc is a bug — the unique-index on `plan_identifier` catches collisions, but there's no backstop for missing required edges.

### Composite identifiers
Nodes with composite identity (`YearSuccessEvidence.year_identifier`, `CampusPlan.plan_identifier`) use `unique_index=True` on a string property whose format is built by helpers in `app/database/identifiers.py`. Cypher that slices these strings should use the `YEAR_PREFIX_LENGTH` constant via a parameter — never hardcode the magic `9`.

### Endpoint organization
Each domain gets one MethodView in `app/endpoints/data_api/<domain>.py`. URL rules registered at the bottom of the file via `data_api_endpoints.add_url_rule(...)`. POST/PUT use action-dispatch:
```python
data = request.get_json()
action = data.get('action')
if action == 'create_campus_plan': ...
```
Map exceptions to HTTP codes: `ValidationError → 400`, `NotFoundError → 404`, `CrudError → 500`.

## Patterns to avoid

- **Don't** add `from app.X` imports at top of `app/__init__.py` — keep them inside `create_app()`. Hoisting them creates a load cycle when `graph_schema.py` is run as `__main__`.
- **Don't** add eager endpoint imports to `app/endpoints/data_api/__init__.py`. Endpoint modules import from queries modules; queries modules import `custom_exceptions` from inside `data_api`. Eager loading turns this into a recursion trap when anything outside Flask boot imports a queries module.
- **Don't** create `app/database/factories.py`. Put create functions in `queries/<domain>/create.py`.
- **Don't** add module-level `set_connection()` calls in queries modules. The connection is configured by the entry point (Flask `create_app()` or a script that calls `set_connection()` explicitly).
- **Don't** use blanket `MATCH (n) DETACH DELETE n` in tests while we share the live DB. All test cleanup must filter by the sentinel year (`9999-9999`) prefix.
- **Don't** write hardcoded year prefix lengths in Cypher (`substring(year_identifier, 9)`). Use `$year_prefix_length` as a parameter, sourced from `YEAR_PREFIX_LENGTH` in `app/database/identifiers.py`.

## Testing protocol

### Layered build order
| Layer | Tool | Needs DB? |
|---|---|---|
| 1. Identifier helpers | pytest | No |
| 2. Schema constraints | pytest + DB | Yes |
| 3. Create functions (`queries/<domain>/create.py`) | pytest + DB | Yes |
| 4. Read queries | pytest + DB | Yes |
| 5. API endpoints | pytest + Flask test client + DB | Yes |
| 6. FE service layer | Jest + mocked axios | No |
| 7. React components | Jest + RTL + mocked service | No |

### Backend — connection model
By default tests run against the **live Neo4j database** (the same one `set_connection()` resolves to). When `NEO4J_TEST_DATABASE_URL` and `NEO4J_TEST_DATABASE` are both set, tests redirect there. Switching to a dedicated test graph in the future is one env-var change.

### Backend — test-data isolation (CRITICAL while sharing live DB)
All test-created data is scoped to academic year `9999-9999` (`TEST_ACADEMIC_YEAR_NAME` in `tests/conftest.py`). The sentinel `AcademicYear` node is created on first run and reused forever. Cleanup fixtures (`cleanup_plan_family`, `cleanup_yse_family`) filter by identifier prefix — they cannot match production data even if a test misuses real campus/year combinations. Real `Campus` / `SuccessIndicator` / `ATIWorkingGroup` / `Person` nodes are reused (shared reference data) but never modified.

### Backend — conftest warm-up (test-only)
`tests/conftest.py` calls `_warmup_data_api()` at import time, which runs `create_app()` once before pytest imports any test files. This forces a clean Flask boot of the data_api package so subsequent module-level imports of queries modules don't trigger the latent circular load. **This is a test-only accommodation; do not remove it without a replacement.**

### Frontend — axios mocking
axios v1 ships as ESM and CRA's Jest doesn't transform `node_modules`. A bare `jest.mock('axios')` SyntaxErrors. Use the inline factory pattern:
```js
jest.mock('axios', () => ({
    __esModule: true,
    default: { get: jest.fn(), post: jest.fn() },
}));
import axios from 'axios';
```

### Pytest markers
Declared in `pytest.ini`:
- `unit` — pure unit tests, no external dependencies
- `integration` — requires a configured Neo4j connection
- `api` — exercises Flask endpoints via the test client

Run only API tests: `pytest -m api`. Run only unit tests: `pytest -m "not integration"`.

## Known gotchas

### Running `graph_schema.py` as a script
Use `PYTHONPATH=. python app/database/graph_schema.py` from the project root. Without `PYTHONPATH=.`, Python can't resolve `from app.data_config import ...`. PyCharm sets PYTHONPATH automatically; bare shells do not.

### `pytest` from a bare shell
Same root cause. `pytest.ini` declares `pythonpath = .` to handle this when running `pytest` from PowerShell/bash. PyCharm test configs work without it because the IDE adds content roots.

### PyCharm running unittest by default
First-time pytest setup: Settings → Tools → Python Integrated Tools → Default test runner = pytest. Then delete any pre-existing run configurations that show `_jb_unittest_runner.py` in the launch line — they were created before the runner switch.

### Neo4j driver deprecation warnings
neomodel doesn't always close its session explicitly, which the neo4j driver complains about. Cosmetic, library-level, not anything we wrote. Suppressed via `pytest.ini` `filterwarnings` if it gets noisy.

## Memory

Established preferences from prior sessions live in `.claude/projects/<project>/memory/MEMORY.md`. Read those at the start of each session for user-confirmed conventions that don't fit this guide.

## Skills

`/semester-migration` — rolls the app to a new academic year (creates new AcademicYear node, duplicates YSE across campuses, creates CampusPlan + WorkingGroupPlan stubs, resets admin review flags, updates frontend year defaults). Triggered by requests like "migrate to 2025-2026", "academic year rollover".

`/accessibility-scan` — runs the axe sweep in `e2e/` over every page, aggregates violations into a per-component worklist, fixes them at the token/component level (fix cookbook included), and re-verifies to green. Triggered by "run an accessibility scan", "fix the axe/WAVE errors", or after UI changes.

`/stakeholder-interview` — preps a stakeholder interview: recons the graph for the campus/topic and generates a guide in `app/database/ontology/interviews/` built around **the maturity bar**. Each target indicator's companion guide (`established_example` / `examples_of_evidence`, falling back to the generic Status Level rubric when none is authored) is decomposed into its elements — Position / Budget / Procedures / Output — and each element gets what the graph holds today, the question that settles it, and the artifact that would evidence it. Targets are ranked by distance to Established, not by weakness. The goal is to collect enough to earn Established while refusing to claim it when the evidence doesn't match the bar. Also carries follow-ups from prior minutes, open Queries to settle live, and the standing protocol + transcript-hygiene habits. The transcript feeds `/ontology-ingest` (which reports coverage element by element), then `/maturity-status-reviewer` grades it. Triggered by "prep an interview with X", "I'm meeting X about Y".

`/ontology-ingest` — turns source material (transcripts in `app/database/ontology/raw_transcripts/`, documents, emails) into idempotent batch Cypher saved to `app/database/batch/auto-assignments/`. Encodes the routing rubric (which ontology element a fact maps to) and the signal-strength scale (how strong the evidence must be per node/edge type), plus person-identity resolution and recon protocol. A verify-before-commit gate presents every decision under clear headings with reasoning for user approval before any Cypher is written or executed. Triggered by "ingest this transcript", "graph this meeting", "turn this into cypher".

`/implementation-rectify` — audits and repairs how implementations are wired, from either end. **CoP mode**: start at a Community of Practice, walk its `has_stake_in` indicators, and fix `accountable_community` coverage — with the standing rule that a stake is NOT ownership, so work belonging to another unit is reported, never overwritten. **YSE mode**: start at a YearSuccessEvidence and find implementations that should carry `is_evidence_for` and do not, via four searches (cross-campus peer, sibling indicator under the same goal, subject match, orphans). Proposes with a strength rating; writes only on approval. Triggered by "rectify", "audit community accountability", "what implementations are we missing on X".

`/follow-up` — composes the post-meeting message that chases what a meeting left open, one per community-of-practice × campus. Reads the gap table (`meeting_followup_table`) **plus the prose the table cannot see** — note bodies, the interview guide's bar elements, source text, prior follow-ups — because artifacts a stakeholder OFFERED live in prose, not in Query nodes. Saves a `FollowUp` node wired to the asks it carries (`includes_query`/`_recommendation`/`_concern`), which is what makes "what did we chase, and what came back" answerable. The app never composes these; it displays, timestamps and copies them. Triggered by "draft the follow-up", "chase the gaps from X", "what do we still need from Y".

`/report-suggestions` — generates ideas for a campus's President's Summary Report. Reads one campus and year through the `report_inputs_*` registry queries (indicator status changes, plans, accomplishments, open concerns and recommendations, scan metrics) **and the full text of the meeting minutes**, then writes `ReportSuggestion` nodes. Each suggestion belongs to one text box of the report (`section`) and points at the nodes it came from through `drawn_from`, which may be a finished Plan or a MeetingMinutes node. A suggestion is an idea to pursue, never report prose: people write the report. A re-run reads what exists first and improves or adds, never duplicates, and proposes stale ideas for deletion. Every change is shown in a table for approval before any Cypher is written. The app only displays suggestions, under their text box in the report modal, with one toggle that hides them. Triggered by "suggest ideas for the president's report", "report suggestions for SFSU", "refresh the report ideas".

`/executive-summary` — writes the Executive Summary of a campus's President's Summary Report as a short picture in prose: one or two global sentences on the state of the campus, one on each of two areas' programs (what exists and how mature it is) with no individual named, a concern opened by a transition word, one on where the campus needs to go, one closing tied to the support requested. Written last. A pre-organization checklist comes first: every other box filled, all plans read (the `is_campus_plan` flag is not maintained), finished plans recorded, priorities re-picked to three real ones per area, missing figures recorded as Metrics, and saved prose checked against indicator statuses (mismatches flagged, never edited). The draft is shown sentence by sentence with sources and saved on approval as a twin of `save_presidents_summary_text`. Triggered by "write the executive summary", "draft the exec summary for X".

`/get-source-text` — fetches the live content behind a Webpage or Document and stores it as **Source Text** (`raw_text`), so a link is readable rather than just titled. Entry points: an implementation (fills every live page it is documented by), a single page/document, or a campus backlog — via the `source_text_candidates_for_implementation` and `documentation_missing_source_text` registry queries. Writes ONLY `{unique_id, raw_text}`, because the other arguments on `update_webpage`/`update_document` silently reassign the maintainer or add association edges; `raw_text_captured` is stamped by the query layer and moves only when the text changes. 403s and 404s are reported as manual-paste and link-rot findings, never summarised from the title. Triggered by "get the source text", "pull the live content", "mirror this page".

`/ontology-extract` — the inverse of `/ontology-ingest`: pulls information OUT of the graph to feed an external project (another repo, a Claude project, a report, a page, an agent). Takes a brief (consumer, question, reader register, form, snapshot or live feed), recons through the descriptors and the registry, then grades every claim before it leaves: source text in hand, administered fact, curated description, attested note, or derived. Attested items leave attributed, derived items leave as questions or labelled absences, and nothing is upgraded. A selection table maps each kind of question to the element and edge that answer it. An extraction manifest (facts by grade, attributed, questions, absences with bind-check counts, withheld PII/drafts/test data, staleness, refresh recipe) is presented for approval before any file is written. Snapshots go to `app/database/ontology/exports/`; a live feed is a `read` entry added to the query registry, which the MCP server exposes as a tool of the same name. Read-only against the graph. Triggered by "pull this from the graph for X", "build a context packet", "feed the graph into", "export the ontology for".