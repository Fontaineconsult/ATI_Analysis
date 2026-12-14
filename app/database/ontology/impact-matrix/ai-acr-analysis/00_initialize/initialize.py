"""Stage 00: start the graph file for one ACR.

    initialize("path/to/acr.pdf")

Hashes the file, copies the one stub to rl_files/<hash>.rl, records the file
on the report, and reads the product name from the document. It extracts
nothing else. The prompt it sends is product_name.prompt.md in this folder.

It also reads the whole text, as stage 01 will, and records its size and its
hash. A file that gives no text, such as a scan, is marked 'unreadable' here,
so no later stage runs on it and its graph file says why.

The stub is the same for every ACR. It holds every standard and criterion any
VPAT template asks for, so this stage makes no choice about which template the
document follows. That is read from the document in stage 01.

Takes a .pdf or a .docx. The hash is the SHA-256 of the file as submitted.
"""
import hashlib
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
CORE = HERE.parent                                        # ai-acr-analysis
GRAPH = CORE.parent / "neo4j"                             # schema, write functions, the stub
STUB = GRAPH / "rl-files" / "vpat-catalog.stub.rl"        # built by neo4j/build_stub.py
RL_FILES = CORE / "rl_files"
for folder in (CORE, GRAPH):
    if str(folder) not in sys.path:
        sys.path.insert(0, str(folder))

import acr_graph  # noqa: E402
import ai_controller  # noqa: E402
import document  # noqa: E402
import prompts  # noqa: E402
import run_log  # noqa: E402
import terms  # noqa: E402

UNREADABLE = terms.value("Report.read_status", "unreadable")

FRONT_CHARS = 6000  # the product name sits on the front page, so only the opening text is sent

PRODUCT_NAME_SCHEMA = {
    "type": "object",
    "properties": {"product_name": {"anyOf": [{"type": "string"}, {"type": "null"}]}},
    "required": ["product_name"],
    "additionalProperties": False,
}


def opening_text(path):
    """The opening text of the document and its page count, where the format gives one."""
    suffix = path.suffix.lower()
    if suffix == ".pdf":
        import pymupdf
        doc = pymupdf.open(path)
        text = "\n".join(page.get_text() for page in doc)
        return text[:FRONT_CHARS], len(doc)
    if suffix == ".docx":
        from docx import Document
        doc = Document(str(path))
        lines = [p.text for p in doc.paragraphs]
        lines += [cell.text for table in doc.tables for row in table.rows for cell in row.cells]
        return "\n".join(line for line in lines if line.strip())[:FRONT_CHARS], None
    raise ValueError(f"Not a .pdf or .docx file: {path.name}")


def initialize(acr_path):
    """Create rl_files/<hash>.rl for one ACR and return what was recorded."""
    path = Path(acr_path).resolve()
    sha256 = hashlib.sha256(path.read_bytes()).hexdigest()
    db = RL_FILES / f"{sha256}.rl"
    if db.exists():
        # The same file gives the same hash, so it is the same analysis.
        return {"hash": sha256, "rl_file": str(db), "created": False}

    text, page_count = opening_text(path)
    characters, text_sha256 = document.measure(document.read(path))
    acr_graph.clone(STUB, db)
    acr_graph.begin_report(db, sha256, {"source_file": path.name, "source_sha256": sha256, "page_count": page_count,
                                        "text_sha256": text_sha256, "text_characters": characters})

    # The run and the question put to the model are kept in the graph file.
    run_id = run_log.start(db, sha256, "00_initialize")
    product_name = None
    if text.strip():
        product_name = ai_controller.structured(prompts.load(HERE, "product_name", text=text), PRODUCT_NAME_SCHEMA)["product_name"]
        run_log.call(db, run_id, 1, "product_name.prompt", None, {"product_name": product_name})
    # Written only when the document names a product. An absent name stays absent.
    acr_graph.set_product(db, sha256, {"name": product_name})
    run_log.finish(db, run_id)
    if not characters:
        # Nothing can be read from the file. The report leaves 'parsing' here, so stage 01 is not run on it.
        acr_graph.end_reading(db, sha256, UNREADABLE)
    acr_graph.checkpoint(db)
    return {"hash": sha256, "rl_file": str(db), "created": True, "source_file": path.name, "page_count": page_count,
            "product_name": product_name, "text_characters": characters, "text_sha256": text_sha256,
            **({"read_status": UNREADABLE} if not characters else {})}


if __name__ == "__main__":
    for key, value in initialize(sys.argv[1]).items():
        print(f"{key}: {value}")
