"""Stage 00: start the graph file for one ACR.

    initialize("path/to/acr.pdf")

Hashes the file, reads which VPAT edition and version the document follows,
copies that template's skeleton to rl_files/<hash>.rl, records the file on the report, and
reads the product name from the document. It extracts nothing else. The
prompts it sends are edition.prompt.md and product_name.prompt.md in this
folder.

Takes a .pdf or a .docx. The hash is the SHA-256 of the file as submitted.
"""
import hashlib
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
CORE = HERE.parent                                   # ai-acr-analysis
GRAPH = CORE.parent / "neo4j"                        # schema, write functions, base stub
STUB_FOLDER = GRAPH / "rl-files"                     # one skeleton per edition and version: vpat-<edition>-<version>.stub.rl
EDITIONS = ["WCAG", "508", "EU", "INT"]
# The International skeleton holds every table of the other three. It is used when the document
# does not show which edition it follows, so that no row is left without a place for lack of a table.
FALLBACK_EDITION = "INT"
RL_FILES = CORE / "rl_files"
for folder in (CORE, GRAPH):
    if str(folder) not in sys.path:
        sys.path.insert(0, str(folder))

import acr_graph  # noqa: E402
import ai_controller  # noqa: E402
import decisions  # noqa: E402
import prompts  # noqa: E402
import run_log  # noqa: E402

FRONT_CHARS = 6000  # the edition and the product name sit on the front page, so only the opening text is sent

EDITION_SCHEMA = {
    "type": "object",
    "properties": {"edition": {"anyOf": [{"type": "string", "enum": EDITIONS}, {"type": "null"}]},
                   "edition_basis": {"anyOf": [{"type": "string", "enum": ["edition_line", "standards_listed"]}, {"type": "null"}]},
                   "edition_evidence": {"anyOf": [{"type": "string"}, {"type": "null"}]},
                   "version": {"anyOf": [{"type": "string"}, {"type": "null"}]}},
    "required": ["edition", "edition_basis", "edition_evidence", "version"],
    "additionalProperties": False,
}

PRODUCT_NAME_SCHEMA = {
    "type": "object",
    "properties": {"product_name": {"anyOf": [{"type": "string"}, {"type": "null"}]}},
    "required": ["product_name"],
    "additionalProperties": False,
}


def number_of(version):
    """The number a version starts with: 2.4 for '2.4Rev'. None when it starts with no number."""
    match = re.match(r"\d+(?:\.\d+)?", version or "")
    return float(match.group()) if match else None


def skeleton_for(edition, version):
    """The skeleton file for an edition and the version the document prints, and why it was chosen.

    The printed version is used when a skeleton exists for it. Otherwise the
    nearest one is used: the oldest for a version older than every skeleton,
    the newest for any other.
    """
    held = {p.name[len(f"vpat-{edition.lower()}-"):-len(".stub.rl")]: p
            for p in STUB_FOLDER.glob(f"vpat-{edition.lower()}-*.stub.rl")}
    key = re.sub(r"\s+", "", version or "").lower()
    ordered = sorted(held, key=lambda v: (number_of(v), v))
    have = ", ".join(ordered)
    if key in held:
        return held[key], f"The document prints version '{version}', and there is a {edition} skeleton for that version."
    asked = number_of(version)
    if not (version or "").strip():
        pick, why = ordered[-1], f"The document prints no template version, so the newest {edition} skeleton ({ordered[-1]}) was used."
    elif asked is not None and asked < number_of(ordered[0]):
        pick, why = ordered[0], (f"The document prints version '{version}'. There is no {edition} skeleton for it (held: {have}). "
                                 f"It is older than every skeleton, so the oldest ({ordered[0]}) was used.")
    else:
        pick, why = ordered[-1], (f"The document prints version '{version}'. There is no {edition} skeleton for it (held: {have}), "
                                  f"so the newest ({ordered[-1]}) was used.")
    return held[pick], why


def edition_reason(read, has_text):
    """Why the edition was chosen, from what the model said its answer rests on."""
    if not has_text:
        return f"The document has no readable text, so the {FALLBACK_EDITION} edition was used. It holds every table of the other three."
    if read["edition"] is None:
        return (f"The opening text prints no edition line and lists no standards, so the {FALLBACK_EDITION} edition was used. "
                "It holds every table of the other three.")
    if read["edition_basis"] == "edition_line":
        return "The document prints this edition line under its title."
    return "The document prints no edition line. The edition was read from the standards it says it covers."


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
    # The edition decides which skeleton is copied, so it is read before the graph file exists.
    read = {"edition": None, "edition_basis": None, "edition_evidence": None, "version": None}
    if text.strip():
        read = ai_controller.structured(prompts.load(HERE, "edition", text=text), EDITION_SCHEMA)
    edition = read["edition"] or FALLBACK_EDITION
    stub, skeleton_reason = skeleton_for(edition, read["version"])
    subprocess.run([acr_graph._relate(), "clone", str(stub), str(db)], check=True, capture_output=True)
    acr_graph.begin_report(db, sha256, {"source_file": path.name, "source_sha256": sha256, "page_count": page_count})

    # The run and the questions put to the model are kept in the graph file.
    run_id = run_log.start(db, sha256, "00_initialize")
    if text.strip():
        run_log.call(db, run_id, 1, "edition.prompt", None, read)

    # Each choice is kept in the graph with its reason, so a later stage and a reader can see why.
    decisions.record(db, sha256, "00_initialize", "edition", decided=edition, reason=edition_reason(read, bool(text.strip())),
                     made_by="model" if read["edition"] else "program", printed_text=read["edition_evidence"])
    decisions.record(db, sha256, "00_initialize", "skeleton", decided=stub.name, reason=skeleton_reason,
                     made_by="program", printed_text=read["version"])

    product_name = None
    if text.strip():
        product_name = ai_controller.structured(prompts.load(HERE, "product_name", text=text), PRODUCT_NAME_SCHEMA)["product_name"]
        run_log.call(db, run_id, 2, "product_name.prompt", None, {"product_name": product_name})
    # Written only when the document names a product. An absent name stays absent.
    acr_graph.set_product(db, sha256, {"name": product_name})
    run_log.finish(db, run_id)
    acr_graph.run(db, ".checkpoint")
    return {"hash": sha256, "rl_file": str(db), "created": True, "source_file": path.name,
            "page_count": page_count, "edition_printed": read["edition"], "version_printed": read["version"],
            "edition": edition, "edition_reason": edition_reason(read, bool(text.strip())),
            "skeleton": stub.name, "skeleton_reason": skeleton_reason,
            "product_name": product_name}


if __name__ == "__main__":
    for key, value in initialize(sys.argv[1]).items():
        print(f"{key}: {value}")
