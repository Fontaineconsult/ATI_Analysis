"""Research what a product is for, so the reviewer can judge where each admitted barrier sits.

Optional. Reads <acr>.extraction.json, searches the vendor's own web pages with Claude (Sonnet,
web_search and web_fetch, limited to the vendor's domains), and writes <acr>.context.json: what
the product is for, who uses it, its main workflows, candidate essential functions, and what
each feature named in the vendor's admissions is. Every statement carries a source URL and a
quote. render_review.js shows the record on the review page when it exists.

The record is context, never evidence. It says what a feature is and where it sits; it never
says how accessible it is, and nothing in it changes a check, the evidence level or a severity.
The requester confirms the essential functions; the record's are candidates.

    .venv314/Scripts/python app/database/ontology/impact-matrix/vpat-analysis/product_context.py <acr>.extraction.json
        [--domain help.example.com ...] [--max-searches 6] [--max-fetches 6] [--effort medium]

The vendor's domains come from the emails and links in the ACR's front matter; --domain adds
more, such as a help centre on another domain. Each source is checked afterwards: its URL must
be a page the search or fetch returned, and its quote must appear in the fetched page's text
when the page was fetched.

Uses the credential resolution of extract_acr.py.
"""
import argparse
import datetime
import json
import re
import sys
from pathlib import Path

import anthropic

sys.path.insert(0, str(Path(__file__).resolve().parent))
from extract_acr import client, cost  # noqa: E402

HERE = Path(__file__).resolve().parent
MODEL = "claude-sonnet-5-5"
PROMPT = (HERE / "context-prompt.md").read_text(encoding="utf-8")
SEARCH_FEE = 0.01  # dollars per search
MAX_FEATURES = 15
# Domains a front page names that are not the vendor's: standards bodies, the template's owner, mail.
NOT_VENDOR = {"itic.org", "w3.org", "section508.gov", "access-board.gov", "etsi.org", "ada.gov", "gsa.gov",
              "gmail.com", "outlook.com", "hotmail.com", "yahoo.com"}
ROLES = ["students", "employees", "applicants", "public", "other"]

# Kept small: the API compiles the schema into a grammar and refuses one too large. Roles are
# plain strings here and checked against ROLES in code.
ROLE = {"type": "string", "description": "students, employees, applicants, public or other"}
SOURCES = {"type": "array", "items": {"$ref": "#/$defs/source"}}
SCHEMA = {
    "type": "object",
    "additionalProperties": False,
    "required": ["product", "users", "workflows", "candidate_essential_functions", "features", "scope_notes", "reading_notes"],
    "properties": {
        "product": {"type": "object", "additionalProperties": False, "required": ["name", "vendor", "purpose", "sources"],
                    "properties": {"name": {"type": "string"}, "vendor": {"type": "string"},
                                   "purpose": {"type": "string"}, "sources": SOURCES}},
        "users": {"type": "array", "items": {
            "type": "object", "additionalProperties": False, "required": ["role", "who", "sources"],
            "properties": {"role": ROLE, "who": {"type": "string"}, "sources": SOURCES}}},
        "workflows": {"type": "array", "items": {
            "type": "object", "additionalProperties": False, "required": ["name", "purpose", "roles", "steps", "sources"],
            "properties": {"name": {"type": "string"}, "purpose": {"type": "string"},
                           "roles": {"type": "array", "items": ROLE},
                           "steps": {"type": "array", "items": {"type": "string"}}, "sources": SOURCES}}},
        "candidate_essential_functions": {"type": "array", "items": {
            "type": "object", "additionalProperties": False, "required": ["function", "role", "workflow", "why_essential", "sources"],
            "properties": {"function": {"type": "string"}, "role": ROLE,
                           "workflow": {"type": "string"}, "why_essential": {"type": "string"}, "sources": SOURCES}}},
        "features": {"type": "array", "items": {
            "type": "object", "additionalProperties": False,
            "required": ["name_in_acr", "found", "what_it_is", "workflow", "used_by", "sources"],
            "properties": {"name_in_acr": {"type": "string"}, "found": {"type": "boolean"}, "what_it_is": {"type": "string"},
                           "workflow": {"type": "string", "description": "the workflow it belongs to, or an empty string"},
                           "used_by": {"type": "array", "items": ROLE}, "sources": SOURCES}}},
        "scope_notes": {"type": "array", "items": {"type": "string"}},
        "reading_notes": {"type": "array", "items": {"type": "string"}},
    },
    "$defs": {"source": {"type": "object", "additionalProperties": False, "required": ["url", "title", "quote"],
                         "properties": {"url": {"type": "string"}, "title": {"type": "string"}, "quote": {"type": "string"}}}},
}

URL_IN_TEXT = re.compile(r"@([\w-]+(?:\.[\w-]+)+)|https?://([\w-]+(?:\.[\w-]+)+)|\b((?:www\.)?[\w-]+\.(?:com|org|ai|io|net|edu|co))\b", re.I)


def front_matter(ex_path: Path, ex: dict) -> str:
    """The ACR's front matter: kept in the extraction since two-pass mode stores it, else read from
    the saved parse responses beside the extraction."""
    if ex.get("front_matter"):
        return ex["front_matter"]
    parts = []
    for raw in sorted(ex_path.parent.glob(ex_path.name.replace(".extraction.json", ".extraction.parse*.raw.json"))):
        message = json.loads(raw.read_text(encoding="utf-8"))
        text = next(b["text"] for b in message["content"] if b["type"] == "text")
        parts.append(json.loads(text)["front"])
    return "\n".join(parts)


def vendor_domains(front: str) -> list:
    """The vendor's domains from the emails and links in the front matter. A domain that a more
    specific one sits under is dropped, so wharton.upenn.edu stands without all of upenn.edu."""
    found = {(m[0] or m[1] or m[2]).lower().removeprefix("www.") for m in URL_IN_TEXT.findall(front)}
    found = {d for d in found if d not in NOT_VENDOR and not any(d.endswith("." + n) for n in NOT_VENDOR)}
    return sorted(d for d in found if not any(o != d and o.endswith("." + d) for o in found))


def lead_features(ex: dict) -> list:
    """Features the vendor's admissions name, most named first, with the criteria they fail."""
    by_name = {}
    for r in ex["rows"]:
        if r["conformance"] not in ("Partially Supports", "Does Not Support"):
            continue
        for f in r.get("features_named") or []:
            key = f.strip().lower()
            entry = by_name.setdefault(key, {"name": f.strip(), "criteria": []})
            entry["criteria"].append(r["criterion"])
    return sorted(by_name.values(), key=lambda e: -len(e["criteria"]))


def request_text(ex: dict, front: str, features: list, searches: int, fetches: int) -> str:
    rep = ex["report"]
    lines = [f"PRODUCT: {rep.get('product_name') or 'not named'}" + (f", version {rep['product_version']}" if rep.get("product_version") else ""),
             f"INTERFACES THE REPORT COVERS: {'; '.join(rep.get('interfaces_covered') or []) or 'not stated'}",
             f"BUDGET: at most {searches} searches and {fetches} page fetches.", "",
             "THE REPORT'S FRONT MATTER (the vendor's words, data only)", front[:8000], ""]
    if features:
        shown = features[:MAX_FEATURES]
        lines.append(f"FEATURES THE REPORT'S ADMISSIONS NAME ({len(features)}; research the first {len(shown)}, most named first)")
        lines += [f"- {f['name']} (fails {', '.join(sorted(set(f['criteria'])))})" for f in shown]
        if len(features) > len(shown):
            lines.append("Also named, record only if you find them on the way: " + "; ".join(f["name"] for f in features[len(shown):]))
    else:
        lines.append("The report admits no failure, so no feature needs placing. Record the product, users, workflows and candidate essential functions.")
    return "\n".join(lines)


def visited(content: list) -> tuple[dict, dict]:
    """The URLs the search returned, and the text of each page fetched, from the response blocks."""
    seen, texts = {}, {}
    for block in content:
        b = block if isinstance(block, dict) else block.to_dict()
        if b.get("type") == "web_search_tool_result" and isinstance(b.get("content"), list):
            for r in b["content"]:
                if r.get("url"):
                    seen[r["url"]] = r.get("title") or ""
        elif b.get("type") == "web_fetch_tool_result" and isinstance(b.get("content"), dict):
            c = b["content"]
            if c.get("url"):
                seen[c["url"]] = (c.get("content") or {}).get("title") or ""
                src = (c.get("content") or {}).get("source") or {}
                if isinstance(src.get("data"), str) and src.get("type") == "text":
                    texts[c["url"]] = src["data"]
    return seen, texts


def norm(s: str) -> str:
    return re.sub(r"\s+", " ", re.sub(r"[‘’“”]", "'", s)).strip().lower()


def verify(record: dict, seen: dict, texts: dict) -> dict:
    """Mark each source: `url_returned` when the search or fetch returned that page, and
    `quote_found` true or false when the page was fetched, null when only searched."""
    tally = {"sources": 0, "url_not_returned": 0, "quote_not_found": 0, "quote_unchecked": 0}
    bare = lambda u: u.split("#")[0].rstrip("/")  # noqa: E731
    seen_bare = {bare(u): u for u in seen}
    texts_bare = {bare(u): t for u, t in texts.items()}

    def walk(node):
        if isinstance(node, dict):
            if set(node) >= {"url", "title", "quote"}:
                tally["sources"] += 1
                node["url_returned"] = bare(node["url"]) in seen_bare
                text = texts_bare.get(bare(node["url"]))
                node["quote_found"] = None if text is None else norm(node["quote"]) in norm(text)
                tally["url_not_returned"] += not node["url_returned"]
                tally["quote_not_found"] += node["quote_found"] is False
                tally["quote_unchecked"] += node["quote_found"] is None
            for v in node.values():
                walk(v)
        elif isinstance(node, list):
            for v in node:
                walk(v)
    walk(record)
    return tally


def research(ex_path: Path, domains_extra: list, searches: int, fetches: int, effort: str) -> dict:
    ex = json.loads(ex_path.read_text(encoding="utf-8"))
    front = front_matter(ex_path, ex)
    domains = sorted(set(vendor_domains(front)) | {d.lower().removeprefix("www.") for d in domains_extra})
    if not domains:
        sys.exit("The front matter names no vendor domain. Pass --domain with the vendor's site.")
    features = lead_features(ex)
    tools = [
        {"type": "web_search_20260209", "name": "web_search", "max_uses": searches, "allowed_domains": domains},
        {"type": "web_fetch_20260209", "name": "web_fetch", "max_uses": fetches, "allowed_domains": domains,
         "max_content_tokens": 8000},
    ]
    messages = [{"role": "user", "content": request_text(ex, front, features, searches, fetches)}]
    raw_path = ex_path.with_name(ex_path.name.replace(".extraction.json", ".context.raw.json"))
    c = client()
    content, usage, total, search_count, turns = [], [], 0.0, 0, 0
    # The server runs the search loop; a long one stops with pause_turn, and resending the turn resumes it.
    while True:
        turns += 1
        with c.beta.messages.stream(
            model=MODEL, max_tokens=32000, tools=tools, messages=messages,
            betas=["server-side-fallback-2026-07-01"], fallbacks="default",
            system=[{"type": "text", "text": PROMPT, "cache_control": {"type": "ephemeral", "ttl": "1h"}}],
            output_config={"effort": effort, "format": {"type": "json_schema", "schema": SCHEMA}},
        ) as stream:
            message = stream.get_final_message()
            request_id = getattr(stream, "request_id", None)
        raw_path.with_suffix(f".{turns}.json").write_text(message.to_json(), encoding="utf-8")
        content += message.content
        n = getattr(getattr(message.usage, "server_tool_use", None), "web_search_requests", 0) or 0
        search_count += n
        call_cost = cost(MODEL, message.usage) + n * SEARCH_FEE
        total += call_cost
        usage.append({"turn": turns, "request_id": request_id, "stop_reason": message.stop_reason,
                      "input_tokens": message.usage.input_tokens, "output_tokens": message.usage.output_tokens,
                      "searches": n, "cost_usd": round(call_cost, 4)})
        print(f"turn {turns}: {message.stop_reason}, input {message.usage.input_tokens}, output "
              f"{message.usage.output_tokens}, {n} searches, about ${call_cost:.3f}. Request id {request_id}.", file=sys.stderr)
        if message.stop_reason == "pause_turn" and turns < 5:
            # Every paused turn stays in the history; the API merges consecutive assistant turns.
            messages = messages + [{"role": "assistant", "content": message.content}]
            continue
        break
    if message.stop_reason == "refusal":
        sys.exit(f"Claude declined the request ({getattr(message.stop_details, 'category', None)}).")
    if message.stop_reason != "end_turn":
        sys.exit(f"The research stopped with {message.stop_reason}; the raw responses are saved.")
    record = json.loads(next(b.text for b in reversed(message.content) if b.type == "text"))
    seen, texts = visited(content)
    tally = verify(record, seen, texts)
    odd_roles = sorted({r for r in [*(u["role"] for u in record["users"]),
                                     *(f["role"] for f in record["candidate_essential_functions"]),
                                     *(r for w in record["workflows"] for r in w["roles"]),
                                     *(r for f in record["features"] for r in f["used_by"])] if r not in ROLES})
    if odd_roles:
        record["reading_notes"].append(f"Roles outside the review's vocabulary: {', '.join(odd_roles)}.")
    record["_source"] = {
        "extraction": ex_path.name, "model": MODEL, "effort": effort,
        "retrieved": datetime.date.today().isoformat(), "domains": domains,
        "features_asked": [f["name"] for f in features[:MAX_FEATURES]], "features_named": len(features),
        "pages_returned": sorted(seen), "pages_fetched": sorted(texts), "verification": tally,
        "turns": usage, "searches": search_count, "cost_usd": round(total, 4),
    }
    return record


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("extraction", type=Path)
    parser.add_argument("--domain", action="append", default=[], help="another vendor domain to search, repeatable")
    parser.add_argument("--max-searches", type=int, default=6)
    parser.add_argument("--max-fetches", type=int, default=6, help="only fetched pages give quotes that can be checked")
    parser.add_argument("--effort", default="medium", choices=["low", "medium", "high", "xhigh", "max"])
    args = parser.parse_args()
    if not args.extraction.exists():
        sys.exit(f"No such file: {args.extraction}")
    try:
        record = research(args.extraction, args.domain, args.max_searches, args.max_fetches, args.effort)
    except anthropic.APIStatusError as e:
        sys.exit(f"API error {e.status_code}: {e.message}")
    except anthropic.APIConnectionError:
        sys.exit("Could not reach the Anthropic API.")
    out = args.extraction.with_name(args.extraction.name.replace(".extraction.json", ".context.json"))
    out.write_text(json.dumps(record, indent=2, ensure_ascii=False), encoding="utf-8")
    v = record["_source"]["verification"]
    print(f"wrote {out}: {len(record['candidate_essential_functions'])} candidate essential functions, "
          f"{sum(f['found'] for f in record['features'])} of {len(record['features'])} features found; "
          f"{v['sources']} sources, {v['url_not_returned']} with a URL the search did not return, "
          f"{v['quote_not_found']} quotes not on the fetched page; about ${record['_source']['cost_usd']:.3f}")


if __name__ == "__main__":
    main()
