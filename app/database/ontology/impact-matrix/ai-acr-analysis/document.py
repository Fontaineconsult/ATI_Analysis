"""Read an ACR file into text a model can read.

    from document import read
    text = read("path/to/acr.pdf")

A PDF comes back with a "[page N]" line before each page. A Word document has
no pages, so it comes back as its paragraphs and tables in the order printed,
with the cells of a table row joined by " | ".
"""
import hashlib
import re
from pathlib import Path

PAGE_MARK = re.compile(r"\[page \d+\]")


def measure(text):
    """The text's size and its hash, with the page markers and all spacing taken out: (characters, sha256 or None).

    Two files that hold the same text under different bytes give the same hash.
    A file with no text gives 0 and None.
    """
    flat = "".join(PAGE_MARK.sub("", text or "").split())
    return len(flat), (hashlib.sha256(flat.encode("utf-8")).hexdigest() if flat else None)


def read(acr_path):
    path = Path(acr_path)
    suffix = path.suffix.lower()
    if suffix == ".pdf":
        import pymupdf
        return "\n".join(f"[page {n}]\n{page.get_text()}" for n, page in enumerate(pymupdf.open(path), start=1))
    if suffix == ".docx":
        from docx import Document
        from docx.table import Table
        from docx.text.paragraph import Paragraph
        doc = Document(str(path))
        lines = []
        for element in doc.element.body.iterchildren():
            if element.tag.endswith("}p"):
                lines.append(Paragraph(element, doc).text)
            elif element.tag.endswith("}tbl"):
                for row in Table(element, doc).rows:
                    lines.append(" | ".join(cell.text for cell in row.cells))
        return "\n".join(line for line in lines if line.strip())
    raise ValueError(f"Not a .pdf or .docx file: {path.name}")
