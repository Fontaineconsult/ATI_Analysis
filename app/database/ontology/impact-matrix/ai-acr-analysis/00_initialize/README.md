# 00 Initialize

This stage starts the graph file for one ACR.

## How to call it

```python
from stage_controller import initialize
initialize("path/to/acr.pdf")
```

or from a terminal, in the `ai-acr-analysis` folder:

```
python stage_controller.py initialize path/to/acr.pdf
```

It takes a `.pdf` or a `.docx` file. It returns the hash, the path of the graph
file, and the product name it read.

## Purpose

Every ACR is analysed in its own `.rl` file. The file starts as a copy of a
base stub, which holds the template skeleton: the edition, the standards, the
criteria tables, the criteria, and the conformance terms. The stub also holds
one empty report with a slot for each standard and each table.

There is one base stub for each VPAT edition at each template version, in
`neo4j/rl-files/`, named `vpat-<edition>-<version>.stub.rl`. The editions are
WCAG, 508, EU and INT. The versions are 2.4, 2.4Rev, 2.5 and 2.5Rev. That is
sixteen stubs. The ITI templates they are built from are in `vpat-templates/`.

This stage reads which edition and version the document follows, copies that
stub and ties the copy to the source document. Later stages write only into
the copy. A base stub is never changed.

## What it does

1. Hashes the ACR file as submitted (SHA-256).
2. Reads which VPAT edition and version the document follows, from its opening
   text. The edition line under the title decides the edition. Without one,
   the standards the document says it covers decide. The version is the one
   printed near the title. This is an AI call.
3. Copies the stub for that edition and version to `rl_files/<hash>.rl`. The
   hash names the file from here on, and the web application uses it to
   address the analysis.
   - When the document does not show its edition, the International edition
     is used, because it holds every table of the other three.
   - When there is no stub for the printed version, the nearest is used: the
     oldest stub for a version older than all of them, the newest otherwise.
     A document that prints no version gets the newest.
4. Records the source document on the report: file name, hash, and page count
   where the format gives one. The report's id is the hash.
5. Moves the report's status from `stub` to `parsing`.
6. Reads the product name from the opening text of the document and writes it
   on the product. This is the second AI call.

Running it again on the same file changes nothing. The hash is the same, so the
existing graph file is returned.

## What it does not do

It extracts nothing but the product name. A report that has passed this stage
holds no title, no vendor, no date, no results and no deviations. Nothing is
defaulted. A document that names no product leaves the product name absent.

## Inputs and outputs

| | |
|---|---|
| Input | The ACR file, `.pdf` or `.docx`. |
| Input | The base stub, built by `neo4j/build_stub.py`. |
| Output | `rl_files/<hash>.rl`, with the report at status `parsing`. |

## Where the writes come from

The stage calls `begin_report` and `set_product` in `neo4j/acr_graph.py`. That
module is the only code that writes to the graph. A stage never writes Cypher
of its own.

## The prompt

The stage has two prompts in this folder: `edition.prompt.md` for the edition
and `product_name.prompt.md` for the product name. Each file is the prompt,
word for word. `{{text}}` is where the program puts the
document's opening text. Edit a file to change its prompt. No program file
needs to change.

The model is reached through `ai_controller.py` in the folder above. The stage
does not know which controller answers.

## Known limits

- There is no stub for versions before 2.4. A report on 2.3 gets the 2.4 stub.
- The edition and the product name are read from the document's text. A scanned PDF with no
  text layer gets no product name and the newest International stub.
- The old `.doc` format is not read. Save it as `.docx` first.

## Decisions the stage records

The stage keeps each choice it makes in the graph as a `Decision` node, with
what was chosen and the facts the choice rests on:

- `edition`: the edition used, the words in the document it was read from, and
  whether the edition line or the listed standards decided it.
- `skeleton`: the stub copied, the version the document prints, and why that
  stub was used when no stub exists for the printed version.

`decisions.py` in the folder above writes them. `cypher_queries/decisions.cypher`
lists them, and `verify.py` runs it.
