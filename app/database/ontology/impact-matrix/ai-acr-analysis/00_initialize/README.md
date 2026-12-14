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

Every ACR is analysed in its own `.rl` file. The file starts as a copy of the
one stub, `neo4j/rl-files/vpat-catalog.stub.rl`.

The stub is a catalog. It holds every standard, conformance category and
criterion that any VPAT template asks for, each one once. It also holds the
sixteen templates (four editions at four versions) as `Template` nodes, with
edges that say which categories and criteria each template asks for and how it
words them. The ITI templates it is built from are in `vpat-templates/`.

The stub holds one empty report, attached to nothing in the catalog. Every
criterion starts unclaimed. Stage 01 claims a criterion when the document
reports on it.

This stage makes no choice about which template the document follows. The same
stub is copied for every ACR, so a document that mixes editions, or names none,
loses nothing. Later stages write only into the copy. The stub is never changed.

## What it does

1. Hashes the ACR file as submitted (SHA-256).
2. Copies the stub to `rl_files/<hash>.rl`. The hash names the file from here
   on, and the web application uses it to address the analysis.
3. Records the source document on the report: file name, hash, and page count
   where the format gives one. The report's id is the hash.
   It also records the size of the text read from the file and that text's own
   hash, taken with the page markers and all spacing removed. Two files that
   hold the same text under different bytes share the text hash.
4. Moves the report's status from `stub` to `parsing`.
5. Reads the product name from the opening text of the document and writes it
   on the product. This is the stage's one AI call.
6. Moves a report whose file gave no text from `parsing` to `unreadable`. No
   later stage runs on it, and `stage_controller.run` publishes each as skipped
   with that status as the reason.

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
| Input | The stub, built by `neo4j/build_stub.py` from the templates. |
| Output | `rl_files/<hash>.rl`, with the report at status `parsing`, or `unreadable` when the file gave no text. |

## Where the writes come from

The stage calls `begin_report` and `set_product` in `neo4j/acr_graph.py`. That
module is the only code that writes to the graph. A stage never writes Cypher
of its own.

## The prompt

`product_name.prompt.md` in this folder is the prompt, word for word.
`{{text}}` is where the program puts the document's opening text. Edit the
file to change the prompt. No program file needs to change.

The model is reached through `ai_controller.py` in the folder above. The stage
does not know which controller answers.

## Known limits

- The catalog holds template versions 2.4, 2.4Rev, 2.5 and 2.5Rev. A report on
  an older version is still read. It has no template in the catalog to be
  measured against.
- A scanned PDF with no text layer gets no product name and the status
  `unreadable`. There is no OCR step.
- The old `.doc` format is not read. Save it as `.docx` first.

## Verifying the stage

    python verify.py <hash>

It runs `initialize.cypher` and `runs.cypher` from `cypher_queries/`.
