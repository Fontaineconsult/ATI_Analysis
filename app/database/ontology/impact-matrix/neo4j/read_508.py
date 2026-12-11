"""Read the provisions of the Revised Section 508 Standards out of a saved copy of 36 CFR Part 1194.

Usage: python read_508.py <ecfr-title36-part1194.xml> <fr-2017-00395-rule.xml> <out.json>

The file is the eCFR's XML of the part:
https://www.ecfr.gov/api/versioner/v1/full/<date>/title-36.xml?part=1194
The request needs an Accept-Encoding header that permits compression.

Only Appendix C, Chapters 3 to 6, is read. Those chapters hold the functional
performance criteria and the technical requirements, which are the provisions
an ACR answers for. Chapters 1 and 2 (application and scoping) and Chapter 7
(referenced standards) are left out.

The output maps each provision number to its title and its text. The text is
everything the rule prints under the number up to the next number: the
provision's sentences, its exceptions, its lettered lists and its tables, one
line each. A table row is one line with ' | ' between its cells. A section
head such as '402 Closed Functionality' is a provision with no text.

Two more things are read because they say how to apply a provision.

The scoping sections of Appendix A, Chapter 2, say when each chapter applies
and what is excepted: E204 for Chapter 3, E206 for Chapter 4, E207 for Chapter
5 and E208 for Chapter 6. Each goes in 'scoping', under its chapter.

The second file is the final rule as the Federal Register printed it, 82 FR
5790 (January 18, 2017), document 2017-00395, cut out of the issue's XML at
https://www.govinfo.gov/content/pkg/FR-2017-01-18/xml/FR-2017-01-18.xml
Part IV of its preamble gives, section by section, the Access Board's account
of what a provision means, what commenters asked and why the Board wrote it as
it did. The account under a heading such as '402 Closed Functionality' goes in
that provision's 'rulemaking_discussion'. What the preamble says about a
chapter as a whole goes in 'scoping', under the chapter. The preamble explains
the rule. It is not part of the rule.

The terms E103.4 defines go in 'definitions'.
"""
import html
import json
import re
import sys

SOURCE = "https://www.ecfr.gov/current/title-36/part-1194"
CITATION = "36 CFR Part 1194, Appendix C"
APPENDIX = re.compile(r"<HEAD>Appendix C to Part 1194.*?</HEAD>(.*?)<HEAD>Appendix D", re.S)
BLOCK = re.compile(r"<(HD1|P|TR|CAPTION|img)\b[^>]*?(?:/>|>(.*?)</\1>)", re.S)
CHAPTER = re.compile(r"^Chapter (\d):")
SECTION = re.compile(r"^(\d{3})\W+(.*)$")
PROVISION = re.compile(r"^<P>\s*(\d{3}(?:\.\d+)+)\s*<I>(.*?)</I>\s*(.*)</P>$", re.S)
CELL = re.compile(r"<T[DH]\b[^>]*>(.*?)</T[DH]>", re.S)
CHAPTERS = ("3", "4", "5", "6")
SCOPED_BY = {"3": "E204", "4": "E206", "5": "E207", "6": "E208"}
APPENDIX_A = re.compile(r"<HEAD>Appendix A to Part 1194.*?</HEAD>(.*?)<HEAD>Appendix B", re.S)
SCOPING = r"<HD1>\s*%s\s+([^<]*?)\s*</HD1>(.*?)(?=<HD1>|$)"
PARAGRAPH = re.compile(r"<P>(.*?)</P>", re.S)
PREAMBLE = re.compile(r"(<HD SOURCE=\"HD2\">E\. Chapter 3: Functional Performance Criteria</HD>.*?)<HD SOURCE=\"HD2\">I\. Chapter 7", re.S)
PREAMBLE_PART = re.compile(r"<HD SOURCE=\"(HD2|HD3)\">(.*?)</HD>|<P>(.*?)</P>", re.S)
DEFINITIONS = re.compile(r"<HD1>\s*E103 Definitions\s*</HD1>(.*?)(?=<HD1>)", re.S)
DEFINED = re.compile(r"^<I>([^<]+?)\.?</I>\s*(.+)$", re.S)
DISCUSSION_SOURCE = "https://www.govinfo.gov/content/pkg/FR-2017-01-18/xml/FR-2017-01-18.xml"
DISCUSSION_CITATION = "82 FR 5790 (January 18, 2017), preamble, Part IV"


def plain(markup):
    """The text of a piece of markup on one line."""
    return " ".join(html.unescape(re.sub(r"<[^>]+>", " ", markup)).split())


def read(path):
    with open(path, encoding="utf-8") as f:
        appendix = APPENDIX.search(f.read()).group(1)
    provisions, chapter, current, seen = {}, None, None, set()
    for block in BLOCK.finditer(appendix):
        tag, inner, whole = block.group(1), block.group(2) or "", block.group(0)
        if tag == "HD1":
            head = plain(inner)
            if CHAPTER.match(head):
                # The table of contents names each chapter once before the chapter itself starts.
                number = CHAPTER.match(head).group(1)
                chapter, current = (number if number in seen else None), None
                seen.add(number)
            elif chapter in CHAPTERS and SECTION.match(head):
                number, title = SECTION.match(head).groups()
                current = provisions[number] = {"title": title, "chapter": int(chapter), "lines": []}
            continue
        if chapter not in CHAPTERS:
            continue
        start = PROVISION.match(whole) if tag == "P" else None
        if start:
            number, title, rest = start.groups()
            current = provisions[number] = {"title": plain(title).rstrip("."), "chapter": int(chapter), "lines": []}
            if plain(rest):
                current["lines"].append(plain(rest))
        elif current is not None:
            if tag == "TR":
                line = " | ".join(plain(cell) for cell in CELL.findall(inner))
            elif tag == "img":
                line = "[figure]"
            else:
                line = plain(inner)
            # A caption's paragraph is matched twice, once inside the caption and once on its own.
            if line and (not current["lines"] or current["lines"][-1] != line):
                current["lines"].append(line)
    return {number: {"title": row["title"], "chapter": row["chapter"], **({"text": "\n".join(row["lines"])} if row["lines"] else {})}
            for number, row in provisions.items()}


def scoping(path):
    """The Appendix A section that scopes each chapter: {chapter: {provision, title, text}}."""
    with open(path, encoding="utf-8") as f:
        appendix = APPENDIX_A.search(f.read()).group(1)
    out = {}
    for chapter, section in SCOPED_BY.items():
        title, body = re.findall(SCOPING % section, appendix, re.S)[-1]   # the table of contents names the section first
        out[chapter] = {"provision": section, "title": plain(title),
                        "text": "\n".join(plain(p) for p in PARAGRAPH.findall(body) if plain(p))}
    return out


def definitions(path):
    """The terms E103.4 defines: {term: definition}."""
    with open(path, encoding="utf-8") as f:
        section = DEFINITIONS.findall(APPENDIX_A.search(f.read()).group(1))[-1]
    out = {}
    for paragraph in PARAGRAPH.findall(section):
        match = DEFINED.match(paragraph.strip())
        if match:
            out[plain(match.group(1)).rstrip(".")] = plain(match.group(2))
    return out


def discussion(path):
    """The preamble's account of each section: {provision number: text}, and {chapter: text} for what is said of a whole chapter."""
    with open(path, encoding="utf-8") as f:
        preamble = PREAMBLE.search(f.read()).group(1)
    by_provision, by_chapter, chapter, targets = {}, {}, None, []
    for kind, head, paragraph in PREAMBLE_PART.findall(preamble):
        if kind == "HD2":
            chapter, targets = re.search(r"Chapter (\d)", plain(head)).group(1), []
        elif kind == "HD3":
            # A heading can name two sections, as 'Section 301 General and 302 Functional Performance Criteria' does.
            targets = re.findall(r"\b\d{3}(?:\.\d+)*\b", plain(head))
            if not targets:
                by_chapter.setdefault(chapter, []).append(plain(head))
        elif plain(paragraph):
            for held in ([by_provision.setdefault(number, []) for number in targets] or [by_chapter.setdefault(chapter, [])]):
                held.append(plain(paragraph))
    return ({number: "\n".join(lines) for number, lines in by_provision.items()},
            {number: "\n".join(lines) for number, lines in by_chapter.items()})


if __name__ == "__main__":
    source, rule, out = sys.argv[1], sys.argv[2], sys.argv[3]
    provisions, chapters = read(source), scoping(source)
    by_provision, by_chapter = discussion(rule)
    stray = sorted(set(by_provision) - set(provisions))
    if stray:
        raise SystemExit(f"The preamble discusses sections Appendix C does not hold: {stray}")
    for number, text in by_provision.items():
        provisions[number]["rulemaking_discussion"] = text
    for chapter, text in by_chapter.items():
        chapters[chapter]["rulemaking_discussion"] = text
    with open(out, "w", encoding="utf-8") as f:
        json.dump({"source": SOURCE, "citation": CITATION, "discussion_source": DISCUSSION_SOURCE,
                   "discussion_citation": DISCUSSION_CITATION, "scoping": chapters, "definitions": definitions(source),
                   "provisions": provisions},
                  f, indent=1, ensure_ascii=False)
    print(f"{out}: {len(provisions)} provisions, {sum('text' not in row for row in provisions.values())} with no text, "
          f"{len(by_provision)} with the rulemaking discussion, {len(chapters)} chapters scoped")
