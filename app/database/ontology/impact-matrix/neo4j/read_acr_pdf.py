"""Read an ACR PDF into plain data, by table geometry.

The reading holds only what the document prints. A field with no text is left
out, and nothing is inferred beyond three rules that the template fixes:
the vendor is the text before 'Accessibility Conformance Report' in the title,
a yes or no is read only from the exact form 'Level A (Yes)', and a date is
read only when the text gives a day, a month and a year.

A model-based reader can replace this one, provided it returns the same shape.

Usage: python read_acr_pdf.py <acr.pdf>     prints the reading as JSON
"""
import hashlib
import json
import os
import re
import sys
from datetime import date

import pymupdf

pymupdf.no_recommend_layout()  # keeps a library notice out of the JSON on stdout

PARSER = "pdf-table-geometry"
LABELS = {
    "Name of Product/Version": "name_of_product_version",
    "Report Date": "report_date_text",
    "Product Description": "product_description",
    "Contact Information": "contact_information",
    "Notes": "notes",
    "Evaluation Methods Used": "evaluation_methods",
}
TITLE = re.compile(r"^(.*?)\s*Accessibility Conformance Report$")
VERSION = re.compile(r"Based on VPAT\S*\s+Version\s+([\w.]+)\s*\)")
HEADING = re.compile(r"^(Table \d+:|Chapter \d+:|Clause \d+:)")
FOOTER = re.compile(r"^Page \d+ of \d+$")
NUMBER = re.compile(r"^(\d+(?:\.\d+)+)\b")
LEVEL_FLAG = re.compile(r"Level (A{1,3}) \((Yes|No)\)")
MONTHS = {m: i for i, m in enumerate(
    ["january", "february", "march", "april", "may", "june", "july", "august",
     "september", "october", "november", "december"], start=1)}


def clean(text):
    return (text or "").replace("​", "").strip()


def one_line(text):
    return re.sub(r"\s+", " ", clean(text))


def exact_date(text):
    """An ISO date, only when the text gives a day, a month name and a year."""
    t = text.strip()
    m = re.fullmatch(r"([A-Za-z]+)\s+(\d{1,2})(?:st|nd|rd|th)?,?\s+(\d{4})", t)
    if m and m.group(1).lower() in MONTHS:
        return date(int(m.group(3)), MONTHS[m.group(1).lower()], int(m.group(2))).isoformat()
    m = re.fullmatch(r"(\d{1,2})(?:st|nd|rd|th)?\s+([A-Za-z]+),?\s+(\d{4})", t)
    if m and m.group(2).lower() in MONTHS:
        return date(int(m.group(3)), MONTHS[m.group(2).lower()], int(m.group(1))).isoformat()
    m = re.fullmatch(r"(\d{4})-(\d{2})-(\d{2})", t)
    if m:
        return t
    return None


def stream(doc):
    """Every text line outside a table, and every table, in reading order."""
    items = []
    for page_number, page in enumerate(doc, start=1):
        tables = page.find_tables().tables
        boxes = [pymupdf.Rect(t.bbox) for t in tables]
        on_page = [(pymupdf.Rect(t.bbox).y0, "table", t) for t in tables]
        for block in page.get_text("dict")["blocks"]:
            for line in block.get("lines", []):
                rect = pymupdf.Rect(line["bbox"])
                middle = pymupdf.Point((rect.x0 + rect.x1) / 2, (rect.y0 + rect.y1) / 2)
                if any(box.contains(middle) for box in boxes):
                    continue
                text = clean("".join(span["text"] for span in line["spans"]))
                if text and not FOOTER.match(text):
                    on_page.append((rect.y0, "line", text))
        for _, kind, value in sorted(on_page, key=lambda item: item[0]):
            items.append((page_number, kind, value))
    return items


def cells_of(row):
    return [clean(c) for c in row if c is not None]


def read(path):
    with open(path, "rb") as f:
        sha256 = hashlib.sha256(f.read()).hexdigest()
    doc = pymupdf.open(path)
    items = stream(doc)

    reading = {
        "source": {"source_file": os.path.basename(path), "source_sha256": sha256, "page_count": len(doc), "parser": PARSER},
        "front": {}, "labels_found": [], "vendor_name": None, "product_description": None,
        "test_process_text": None, "standards": [], "tables": [], "rows": [], "unplaced": [],
    }
    front = reading["front"]

    # Front page: every line before the Applicable Standards heading.
    end = next((i for i, (_, k, v) in enumerate(items) if k == "line" and v.startswith("Applicable Standards")), len(items))
    current = None
    for _, kind, text in items[:end]:
        if kind != "line":
            continue
        label = next((l for l in LABELS if text.startswith(l + ":")), None)
        if label:
            reading["labels_found"].append(label)
            current = LABELS[label]
            value = text[len(label) + 1:].strip()
            if value:
                front[current] = value
        elif TITLE.match(text) and "title" not in front:
            front["title"] = text
            reading["vendor_name"] = TITLE.match(text).group(1) or None
        elif text.endswith("Edition") and "edition_text" not in front:
            front["edition_text"] = text
        elif VERSION.search(text):
            front["template_version_text"] = VERSION.search(text).group(1)
        elif current:
            front[current] = (front.get(current, "") + " " + text).strip()
    reading["product_description"] = front.pop("product_description", None)
    reading["test_process_text"] = front.pop("evaluation_methods", None)
    if "report_date_text" in front:
        front["report_date"] = exact_date(front["report_date_text"])

    # Everything after it: the standards table, the criteria tables and the disclaimer.
    table = None            # the criteria table heading in force
    awaiting_rows = False   # between a heading and its first table, where the Notes line sits
    disclaimer = None
    last_row = None
    for page_number, kind, value in items[end:]:
        if kind == "line":
            if value.startswith("Legal Disclaimer"):
                disclaimer, table = [], None
            elif disclaimer is not None:
                disclaimer.append(value)
            elif HEADING.match(value):
                table = {"heading_text": value, "page": page_number, "notes_label_found": False, "notes": None}
                reading["tables"].append(table)
                awaiting_rows, last_row = True, None
            elif table and awaiting_rows and value.startswith("Notes:"):
                table["notes_label_found"] = True
                table["notes"] = value[len("Notes:"):].strip() or None
            elif table and awaiting_rows and table["notes_label_found"]:
                table["notes"] = ((table["notes"] or "") + " " + value).strip()
            continue

        rows = [cells_of(r) for r in value.extract()]
        if rows and rows[0] and "Standard/Guideline" in rows[0][0]:
            for cells in rows[1:]:
                included = one_line(cells[1]) if len(cells) > 1 else ""
                flags = {f"level_{level.lower()}": answer == "Yes" for level, answer in LEVEL_FLAG.findall(included)}
                if not flags and included in ("(Yes)", "(No)"):
                    flags = {"included": included == "(Yes)"}
                reading["standards"].append({"name": one_line(cells[0]), "page": page_number,
                                             "included_text": included or None, "flags": flags})
            continue
        awaiting_rows = False
        for cells in rows:
            if "Conformance Level" in cells and "Criteria" in cells:
                continue
            cells = (cells + ["", "", ""])[:3] if len(cells) <= 3 else [cells[0], cells[1], " ".join(cells[2:])]
            criterion, conformance, remarks = cells
            if not criterion and not conformance and last_row is not None:
                # A row that continues from the page before.
                if remarks:
                    last_row["reported_text"] = ((last_row["reported_text"] or "") + " " + one_line(remarks)).strip()
                continue
            if not criterion and not conformance and not remarks:
                continue
            first = one_line(criterion.split("\n")[0]) if criterion else ""
            number = NUMBER.match(first)
            last_row = {
                "table": table["heading_text"] if table else None,
                "number": number.group(1) if number else None,
                "page": page_number,
                "criterion_text": "\n".join(one_line(l) for l in criterion.split("\n") if l.strip()) or None,
                "conformance_text": one_line(conformance) or None,
                "reported_text": one_line(remarks) or None,
            }
            reading["rows"].append(last_row)
    if disclaimer:
        front["legal_disclaimer"] = " ".join(disclaimer)
    return reading


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    json.dump(read(sys.argv[1]), sys.stdout, indent=2, ensure_ascii=False)
