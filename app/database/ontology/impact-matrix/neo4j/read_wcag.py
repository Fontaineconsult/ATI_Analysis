"""Read the success criteria out of a saved copy of the WCAG 2.2 Recommendation.

Usage: python read_wcag.py <WCAG22.html> <out.json>

The page is https://www.w3.org/TR/WCAG22/. The output maps each criterion
number to its name, level and description. The description is the normative
text of the criterion: its paragraphs, definition lists and bullet lists, one
line each. Notes are informative. They are left out of the description and kept
apart as 'notes', one line each. The page's 'New' label is left out. A criterion the page gives
no normative text for, such as 4.1.1 Parsing, gets no description.
"""
import json
import re
import sys

import lxml.html

SOURCE = "https://www.w3.org/TR/WCAG22/"
HEADING = re.compile(r"^Success Criterion (\d+\.\d+\.\d+)\s+(.*)$")


def text(node):
    return " ".join(node.text_content().split())


def classes(node):
    return (node.get("class") or "").split()


def lines(node):
    """The printed lines of one block of a criterion, with notes left out."""
    if not isinstance(node.tag, str) or {"note", "change"} & set(classes(node)):
        return []
    if node.tag == "p":
        return [text(node)] if text(node) else []
    if node.tag == "dl":
        out, term = [], None
        for child in node:
            if child.tag == "dt":
                term = text(child)
            elif child.tag == "dd":
                body = [line for part in child for line in lines(part)] or [text(child)]
                out.append(f"{term}: {body[0]}")
                out.extend(body[1:])
        return out
    if node.tag in ("ul", "ol"):
        return [f"- {text(item)}" for item in node if item.tag == "li"]
    return [line for child in node for line in lines(child)]


def read(path):
    with open(path, encoding="utf-8") as f:
        page = lxml.html.fromstring(f.read())
    criteria = {}
    for section in page.xpath("//section[contains(@class, 'guideline')]"):
        match = HEADING.match(text(section.xpath(".//h4")[0])) if section.xpath("./div/h4") else None
        if not match:
            continue
        number, name = match.groups()
        level, body = None, []
        notes = [re.sub(r"^Note( \d+)?\s*", "", text(note)) for note in section.xpath(".//*[contains(concat(' ', @class, ' '), ' note ')]")]
        for child in section:
            kinds = classes(child)
            if "header-wrapper" in kinds or "doclinks" in kinds:
                continue
            if "conformance-level" in kinds:
                level = re.search(r"Level (A+)", text(child)).group(1)
                continue
            body.extend(lines(child))
        entry = {"name": name}
        if level:
            entry["level"] = level
        if body:
            entry["description"] = "\n".join(body)
        if [note for note in notes if note]:
            entry["notes"] = "\n".join(note for note in notes if note)
        criteria[number] = entry
    return {"source": SOURCE, "criteria": criteria}


if __name__ == "__main__":
    result = read(sys.argv[1])
    with open(sys.argv[2], "w", encoding="utf-8", newline="\n") as f:
        json.dump(result, f, indent=2, ensure_ascii=False)
    described = sum(1 for c in result["criteria"].values() if "description" in c)
    print(f"{len(result['criteria'])} criteria, {described} with a description")
