# AI ACR analysis

This folder is the core of an AI-driven analysis of Accessibility Conformance
Reports (ACRs). It takes one ACR and builds a graph of what the report claims.

The folder is being built here first. Once the stages work, it becomes the core
of a separate project, and a web application is built around it there.

## Status

Stage 00 works. Stage 01 runs: a model reads the document and writes through the functions in `01_extract/writes.py`.

## Architecture

**One graph file per ACR.** Each analysis lives in a single `.rl` file. The
stages build that file up in order: stage 00 creates it, and each later stage
adds to it. No stage keeps its results anywhere else.

**The graph file is the source of truth.** The web application reads the graph
file and nothing else. It holds no second copy of the analysis in a database
of its own. What the application shows about an ACR is what the file holds.

**The database runs inside the Python process.** The `relate-db` package opens
a graph file directly. `neo4j/acr_graph.py` is the one module that imports it.
A graph file takes one writer, and nothing else can read it while that writer
is open. So a process keeps one connection to a file, every read and write in
that process goes through it, and a run closes it when it ends. A connection
belongs to the thread that opened it, so a run opens and closes its file on
its own thread. A new graph file is a copy of the stub file.

**A graph file is named by its hash.** The file is stored as
`rl_files/<hash>.rl`, and the application addresses it by that hash in a URI,
such as `/acr/<hash>`. The hash is the file's identity everywhere: on disk, in
a link, and in a request.

**The hash is the hash of the original ACR.** Stage 00 hashes the ACR file as
it was submitted, before anything reads it. That hash names the graph file and
never changes, because the source file never changes. The same ACR submitted
twice gives the same hash, so it resolves to the same analysis.

**What is stored with the hash.** The graph file records the hash together
with the product name and the report date, so an analysis can be listed and
found without knowing its hash. Both are read from the document: the product
name in stage 00, the date in stage 01. Neither is typed in by the person who
submits the ACR.

**The submitter supplies the file and nothing else.** Everything the system
knows about an ACR comes from the file. After stage 00 a graph file holds the
hash, the facts of the file, and the product name when the document prints
one. The date appears after stage 01, again only when the document prints it.

**One catalog under every report.** Every graph file starts as a copy of the
same stub. The stub holds every standard, conformance category and criterion
that any VPAT template asks for, each once, and the sixteen templates as
`Template` nodes that say what each one asks for. A conformance category is a
WCAG level, a Section 508 chapter or an EN 301 549 clause. It is a grouping of
criteria, not a table.

**A report is assembled from what its document prints.** No criterion is
attached to a report in advance. A criterion is claimed when the document
reports on it, whichever standard it belongs to and whichever template the
document names. A criterion with no claim is unreported.

**The review starts from the template the document names.** Each claim carries
a `standing` on its relationship: inside the declared template, outside it, or
no template declared. What a document reports beyond its template is kept and
used, and it is marked. Whether the vendor did what its own template asks is
read from the criteria that template asks for and the claims made on them.

## Stages

The analysis runs in numbered stages. Each stage has its own folder and its own
README. More stages will be added.

| Stage | Folder | What it does | Uses AI |
|---|---|---|---|
| 00 | `00_initialize/` | Copies the one stub graph, ties the copy to one ACR, and reads the product name. | One call |
| 01 | `01_extract/` | Reads the ACR and records what it prints, then works out which template it names and how each claim stands against it. | Yes |
| 02 | `02_expand/` | Connects what stage 01 recorded: views named in remarks, references between criteria, notes that answer for a whole heading, and results carried to other standards. | One call |

`stage_controller.py` holds one function per stage, one per stage check, and `run`, which does every stage in order and checks each one. `ai_controller.py` is the
one place the stages reach a model.

**Prompts are kept out of the program files.** Each prompt is its own file in
the folder of the stage that sends it, named `<name>.prompt.md`. A value the
program fills in is written `{{name}}`. `prompts.py` loads them.

**The schema defines every term.** A term is one value of a property's
`one_of` list in `neo4j/schema.json`, such as the evaluation item kind `tool`.
`terms.py` is the one place the stages read those lists from. Nothing else
holds a copy:

- A write function checks a value against the schema's list, and its tool
  definition carries that list, so the model is shown it.
- What the model is told about each value is kept in the schema beside the
  list, under `extensions.custom.prompt`. The property's `description` is
  written for a reader of the schema, and the prompt text is written for the
  model.
- A prompt file and a write function's docstring name a list with a key, such
  as `{{bullets SectionStatement.kind}}`. The key is filled in from the schema
  when the prompt is loaded and when the function is defined.
- A value the code names, such as the status `parsing`, is looked up with
  `terms.value`. A value the schema no longer holds stops the stage when its
  file is loaded.

To add, rename or reword a value, edit `neo4j/schema.json` and nothing else.
`test/test_terms.py` fails when a prompt key does not resolve, when a value has
no prompt text, or when a file holds its own copy of a list.

A prompt still holds the procedure by hand: the order to read in, where a
statement tends to sit, and when to stop. The schema says what a thing is. The
prompt says how to find it.

**Read queries are kept as raw Cypher.** Each query is its own file, named
`<name>.cypher`. `cypher_queries/` holds the queries the programs run.
`user_queries/` holds the queries written for a person to ask of a graph.
`queries.py` runs a query from either folder against a graph file, which it
opens read-only.

**Each run is logged in the graph file it worked on.** A stage run is a `Run` node on the report, and each call
made in it is a `Call` node, written as the call happens. `run_log.py` writes them. `runs.cypher` and
`calls.cypher` read them. A run with no finish time stopped part way.

`rl_files/` holds the graph files, one per ACR, each named by its hash.

## Rules every stage keeps

**Absence is data.** A value is written only when the document prints it.
Nothing is defaulted and nothing is stored blank. A criterion is unreported
when it has no claim, and that is measured against a template, never against
the whole catalog.

**The report is the vendor's account.** Everything a stage records from the
document is a claim. Whether a claim is true is settled by a later stage, and
the two are kept apart in the graph.

**One write path.** A stage never writes Cypher. It calls predefined functions,
and each function runs fixed, parameterised Cypher.

**The AI controller is replaceable.** A stage that needs a model calls an AI
controller through a small interface. It does not depend on which controller
answers. For now the controller is the project's `app/claude_controller`
package. A different one can be slotted in later without changing the stages.

## What the folder still depends on

The schema, the write functions and the stub builder currently live in the
sibling `neo4j/` folder. Before this folder moves to its own project, it needs
its own copies of them, and its own AI controller or a way to be given one.

## Watching a run

`stage_controller.start(acr_path)` runs every stage in a background thread and
returns the file's hash at once. `stage_controller.status(hash)` returns what
the run has published. A front end calls it once a second.

The controller publishes when each stage starts and when each one finishes.
The state lists every stage in `STAGES` with its status: `pending`, `running`,
`done`, `skipped` or `failed`. A finished stage carries what the stage returned
and the rows of its verify queries. `status` reads only what was published and
never opens the graph file.

The published state lives in `polling/`, which keeps it in memory by default. During a stage, `progress.py` adds an entry for each point worth reporting. Stage 01 adds one for each function the model calls. The fields of an entry are a placeholder until the front end's needs are settled, and `progress.py` is the one file that sets them.
It is lost when the process stops. The graph file is the record of an analysis.
