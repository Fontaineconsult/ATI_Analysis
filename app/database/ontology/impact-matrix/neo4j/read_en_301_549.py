"""Read the clauses of EN 301 549 out of a saved copy of the standard.

Usage: python read_en_301_549.py <en_301549vNNNNNNp.pdf> <out.json>

The file is the PDF ETSI publishes, such as
https://www.etsi.org/deliver/etsi_en/301500_301599/301549/03.02.01_60/en_301549v030201p.pdf

Only Clauses 4 to 13 are read. Those clauses hold the functional performance
statements and the requirements, which are what an ACR answers for. Clauses 1
to 3, Clause 14 and the annexes are left out.

The clause numbers and titles come from the PDF's own outline. The output maps
each clause number to its title and its text. The text is everything the
standard prints under the clause heading up to the next heading: its
paragraphs, list items, notes and table cells, one line for each block of the
page. A clause that only groups other clauses has no text.

Two annexes are read for what they say about each clause. Annex C (normative)
gives the test for a clause: the type of assessment, the pre-conditions, the
procedure and the result. It goes in 'conformance_test'. Annex B (informative),
Table B.2, says which functional performance statements of clause 4.2 a
requirement supports, as a primary or a secondary relationship. It goes in
'supports'.

The terms clause 3.1 defines go in 'definitions', each with its notes.
"""
import json
import re
import sys

import pymupdf

RELEASE = re.compile(r"en_301549v(\d\d)(\d\d)(\d\d)p\.pdf$")
NUMBER = re.compile(r"^(\d+(?:\.\d+)*)\s+(.*)$")
FIRST, LAST = 4, 13
MARGIN_TOP, MARGIN_BOTTOM = 60, 60   # points. The running head and the footer sit inside these.
RUNNING = re.compile(r"^(ETSI( CEN CENELEC)?|\d+|EN 301 549 V\d+\.\d+\.\d+ \(\d{4}-\d{2}\))$")   # a line of the running head or footer
MARK = re.compile(r"\s+(?=(?:NOTE(?: \d+)?:|EXAMPLE(?: \d+)?:|•)\s)")   # where a note, an example or a bullet starts inside a block
OPENS = re.compile(r"^(NOTE(?: \d+)?:|EXAMPLE(?: \d+)?:)")
ENDS = (".", ";", ":")
# Where a new line starts in a test of Annex C, which comes off the page as one block.
TEST_PART = re.compile(r"\s+(?=(?:Pre-conditions|Procedure|Result)\b|(?:Pass|Fail|Not applicable):|\d+\.\s)")


def flat(text):
    return " ".join(text.split())


def squash(text):
    return re.sub(r"\W+", "", text).lower()


def outline(doc):
    """The clauses of the outline from Clause 4 to Clause 13, in order, and the page after the last one."""
    clauses, end = [], doc.page_count
    for _, entry, page in doc.get_toc():
        match = NUMBER.match(flat(entry))
        if not match:
            if clauses:
                end = page
                break
            continue
        top = int(match.group(1).split(".")[0])
        if top > LAST:
            end = page
            break
        if top >= FIRST:
            clauses.append({"number": match.group(1), "title": match.group(2), "page": page})
    return clauses, end


def blocks(doc, first_page, end_page):
    """Each block of text on the pages, top to bottom, without the running head and the footer."""
    out = []
    for index in range(first_page - 1, end_page):
        page = doc[index]
        for x0, y0, x1, y1, text, _, kind in sorted(page.get_text("blocks"), key=lambda b: (round(b[1]), b[0])):
            if kind != 0 or y0 <= MARGIN_TOP or y1 >= page.rect.height - MARGIN_BOTTOM:
                continue
            printed = [flat(line) for line in text.splitlines()]
            # A page number is dropped only in a block that also holds the running head, so a clause number on its own line stays.
            if any(RUNNING.match(line) and not line.isdigit() for line in printed):
                printed = [line for line in printed if not RUNNING.match(line)]
            kept = flat(" ".join(printed))
            out.extend(part for part in MARK.split(kept) if part)
    return joined(out)


def joined(lines):
    """A note or an example set with a hanging indent comes off the page as one block for each printed line. Join them."""
    out, open_note = [], False
    for line in lines:
        if out and open_note and not out[-1].endswith(ENDS) and not OPENS.match(line) and not re.match(r"^\d+(\.\d+)+ ", line):
            out[-1] += " " + line
        else:
            out.append(line)
            open_note = bool(OPENS.match(line))
    return out


def split(lines, entries):
    """The text under each heading, up to the next heading: {number: lines}, and the numbers whose heading was not found."""
    out, at, missing, starts = {}, 0, [], []
    for entry in entries:
        # A heading is a block that starts with the number and goes on with the title.
        want = squash(entry["number"] + entry["title"])
        found = next((i for i in range(at, len(lines)) if squash(lines[i]).startswith(want)
                      or (want.startswith(squash(lines[i])) and lines[i].startswith(entry["number"] + " ")
                          and i + 1 < len(lines) and squash(lines[i] + lines[i + 1]).startswith(want))), None)
        if found is None:
            missing.append(entry["number"])
            continue
        starts.append((found, entry))
        at = found + 1
    for (start, entry), following in zip(starts, starts[1:] + [(len(lines), None)]):
        body = lines[start:following[0]]
        # Drop the heading itself, which can run over two blocks, and keep what follows it.
        rest = squash(" ".join(body))[len(squash(entry["number"] + entry["title"])):]
        text, kept = [], ""
        for line in reversed(body):
            if len(squash(kept) + squash(line)) > len(rest):
                break
            text.insert(0, line)
            kept = line + kept
        out[entry["number"]] = text
    return out, missing


def annex(doc, letter):
    """The pages of one annex, and its numbered entries from the outline, such as 'C.5.1.3.1 Audio output of visual information'."""
    entries, first, end = [], None, doc.page_count
    for level, entry, page in doc.get_toc():
        if level == 1 and first is not None:
            end = page
            break
        if level == 1 and flat(entry).startswith(f"Annex {letter} "):
            first = page
        match = first is not None and re.match(rf"^({letter}\.\d+(?:\.\d+)*)\s+(.*)$", flat(entry))
        if match:
            entries.append({"number": match.group(1), "title": match.group(2), "page": page})
    return first, end, entries


def conformance_tests(doc):
    """Annex C: how conformance with each clause is determined. C.5.1.3.1 holds the test for clause 5.1.3.1."""
    first, end, entries = annex(doc, "C")
    found, missing = split(blocks(doc, first, end), entries)
    return {number[2:]: "\n".join(part for line in text for part in TEST_PART.split(line))
            for number, text in found.items() if text and int(number[2:].split(".")[0]) >= FIRST}, missing


def supported_statements(doc):
    """Annex B, Table B.2: which functional performance statements of clause 4.2 each requirement supports.

    A cell holds P for a primary relationship, S for a secondary one, or a dash."""
    first, end, _ = annex(doc, "B")
    out, columns = {}, None
    for index in range(first - 1, end - 1):
        for table in doc[index].find_tables().tables:
            for row in table.extract():
                cells = [flat(cell or "") for cell in row]
                if cells[0] == "Requirements":
                    columns = [cell.split(" ")[0] for cell in cells[1:]]   # '4.2.1 WV' is the statement 4.2.1
                    continue
                match = NUMBER.match(cells[0])
                if not columns or not match or len(cells) != len(columns) + 1:
                    continue
                held = {statement: {"P": "primary", "S": "secondary"}[mark]
                        for statement, mark in zip(columns, cells[1:]) if mark in ("P", "S")}
                if held:
                    out[match.group(1)] = held
    return out


def definitions(doc):
    """The terms clause 3.1 defines: {term: definition}. A term's notes follow its definition, one line each."""
    pages = {flat(entry).split(" ")[0]: page for _, entry, page in doc.get_toc()}
    out, term = {}, None
    for line in blocks(doc, pages["3.1"], pages["3.2"]):
        if re.match(r"^3\.2\s", line):
            break
        match = re.match(r"^([^:]{2,90}?): (.+)$", line)
        if OPENS.match(line):
            if term:
                out[term] += "\n" + line
        elif match and not re.match(r"^3(\.1)?\s", line):
            term = match.group(1)
            out[term] = match.group(2)
        elif term and not re.match(r"^(3(\.1)?\s|For the purposes)", line):
            out[term] += "\n" + line
    return out


def read(path):
    doc = pymupdf.open(path)
    clauses, end_page = outline(doc)
    found, missing = split(blocks(doc, clauses[0]["page"], end_page), clauses)
    tests, missing_tests = conformance_tests(doc)
    supports = supported_statements(doc)
    out = {}
    for clause in clauses:
        number = clause["number"]
        if number not in found:
            continue
        out[number] = {"title": clause["title"], "clause": int(number.split(".")[0]),
                       **({"text": "\n".join(found[number])} if found[number] else {}),
                       **({"conformance_test": tests[number]} if number in tests else {}),
                       **({"supports": supports[number]} if number in supports else {})}
    stray = sorted((set(tests) | set(supports)) - set(out))
    return out, missing + missing_tests, stray, definitions(doc)


if __name__ == "__main__":
    source, target = sys.argv[1], sys.argv[2]
    major, minor, patch = (int(part) for part in RELEASE.search(source.replace("\\", "/")).groups())
    clauses, missing, stray, defined = read(source)
    if missing:
        raise SystemExit(f"No heading found in the text for: {missing}")
    with open(target, "w", encoding="utf-8") as f:
        json.dump({"source": f"https://www.etsi.org/deliver/etsi_en/301500_301599/301549/"
                             f"{major:02d}.{minor:02d}.{patch:02d}_60/{source.replace(chr(92), '/').split('/')[-1]}",
                   "release": f"V{major}.{minor}.{patch}", "definitions": defined, "clauses": clauses}, f, indent=1, ensure_ascii=False)
    print(f"{target}: {len(clauses)} clauses, {sum('text' not in row for row in clauses.values())} with no text, "
          f"{sum('conformance_test' in row for row in clauses.values())} with a conformance test, "
          f"{sum('supports' in row for row in clauses.values())} with supported statements")
    if stray:
        print(f"  Annex B or C names clauses that Clauses 4 to 13 do not hold: {stray}")
