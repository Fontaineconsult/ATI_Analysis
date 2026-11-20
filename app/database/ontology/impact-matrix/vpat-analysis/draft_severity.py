"""Draft severity ratings for an ACR's leads, in the shape of the review form's WCAG failures rows.

    python draft_severity.py <acr>.review.json [--effort medium]

Reads the leads from apply_rules.js and, when present, <acr>.context.json from
product_context.py. Code splits each remark into barriers, one per bullet. One Sonnet call lists
the essential functions; parallel calls then place every barrier on that fixed list, with a
proposed severity per disability group (S3, S2 or S?, never S1). Code checks that every barrier
came back and every id is on the vocabularies, then writes <acr>.severity.json. Its `findings`
list has the form's fields: role, group, essentialFunction, severity. Every row is a draft the
analyst confirms.

Uses the credential resolution of extract_acr.py.
"""
import argparse
import datetime
import json
import re
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import anthropic

sys.path.insert(0, str(Path(__file__).resolve().parent))
from extract_acr import LABEL_MODEL, call, client  # noqa: E402

HERE = Path(__file__).resolve().parent
PROMPT = (HERE / "severity-prompt.md").read_text(encoding="utf-8")
ROLES = ["students", "employees", "applicants", "public"]
GROUPS = ["without_vision", "limited_vision", "without_color_perception", "without_hearing",
          "limited_hearing", "without_speech", "limited_manipulation", "limited_reach_and_strength",
          "limited_language_cognitive_learning"]
SEVERITIES = ["S3", "S2", "S?"]
BARRIERS_PER_CALL = 60
BULLET = re.compile(r"\s*(?:[•●▪‣]|\n\s*[-*]\s+|\n\s*\d+[.)]\s+)\s*")
WCAG = re.compile(r"^\d\.\d{1,2}\.\d{1,2}$")

FUNCTIONS_SCHEMA = {
    "type": "object", "additionalProperties": False,
    "required": ["essential_functions", "notes"],
    "properties": {
        "essential_functions": {"type": "array", "items": {
            "type": "object", "additionalProperties": False,
            "required": ["id", "function", "role", "basis", "why_essential"],
            "properties": {
                "id": {"type": "string", "description": "F1, F2 and so on"},
                "function": {"type": "string", "description": "verb phrase of at most 6 words, such as Complete assigned training"},
                "role": {"type": "string", "description": "students, employees, applicants or public"},
                "basis": {"type": "string", "enum": ["research", "acr"]},
                "why_essential": {"type": "string", "description": "at most 15 words"},
            }}},
        "notes": {"type": "array", "items": {"type": "string"}},
    },
}

PLACE_SCHEMA = {
    "type": "object", "additionalProperties": False,
    "required": ["barriers", "notes"],
    "properties": {
        "barriers": {"type": "array", "items": {
            "type": "object", "additionalProperties": False,
            "required": ["id", "feature", "placement", "function_id", "placement_reason", "ratings"],
            "properties": {
                "id": {"type": "string", "description": "the barrier's id as given"},
                "feature": {"type": "string"},
                "placement": {"type": "string", "enum": ["essential", "not_essential", "unplaceable", "restates"]},
                "function_id": {"type": "string", "description": "id of the essential function, or empty"},
                "placement_reason": {"type": "string", "description": "at most 10 words"},
                "ratings": {"type": "array", "items": {
                    "type": "object", "additionalProperties": False,
                    "required": ["group", "severity", "reason"],
                    "properties": {
                        "group": {"type": "string"},
                        "severity": {"type": "string", "enum": SEVERITIES},
                        "reason": {"type": "string", "description": "at most 15 words, a plain fact"},
                    }}},
            }}},
        "notes": {"type": "array", "items": {"type": "string"}},
    },
}


def supports_admissions(ex_path: Path) -> list:
    """Supports rows whose remark admits a failure the rating denies. An admission is credible at
    any rating, so these are drafted alongside the leads."""
    if not ex_path.exists():
        return []
    ex = json.loads(ex_path.read_text(encoding="utf-8"))
    return [{"criterion": r["criterion"], "name": r.get("name") or "", "level": r.get("level"),
             "conformance": r["conformance"], "page": r.get("page"), "remarks": r.get("remarks") or "",
             "features": r.get("features_named") or [], "suggestedGroups": r.get("affected_groups") or [],
             "admittedIn": "supports_row"}
            for r in ex.get("rows", []) if r.get("contradicts_rating") and r["conformance"] == "Supports"]


def split_barriers(leads: list) -> list:
    """One barrier per bullet of each remark; a remark without bullets is one barrier."""
    out = []
    for i, lead in enumerate(leads):
        remark = (lead.get("remarks") or "").strip()
        parts = [p.strip(" .;") for p in BULLET.split(remark)]
        bullets = [p for p in parts[1:] if len(p) > 8]
        for j, text in enumerate(bullets or [remark or "No remark."]):
            out.append({"id": f"L{i + 1}.{j + 1}", "lead": i, "criterion": lead["criterion"],
                        "criterionName": lead["name"], "rating": lead["conformance"], "text": text,
                        "admittedIn": lead.get("admittedIn", "lead"),
                        "preamble": parts[0] if bullets and parts[0] else ""})
    return out


def strip_sources(x):
    """The research's quotes and URLs are for the analyst; the drafting calls do not need them."""
    if isinstance(x, dict):
        return {k: strip_sources(v) for k, v in x.items() if k not in ("sources", "_source")}
    if isinstance(x, list):
        return [strip_sources(v) for v in x]
    return x


def product_text(review: dict, context: dict | None) -> str:
    product = review.get("product") or {}
    head = f"Product: {product.get('name') or 'not named'}" + (f", version {product['version']}" if product.get("version") else "")
    if not context:
        return head + "\n\nNo product research. Draft the essential functions from the ACR alone and mark them acr."
    c = strip_sources({k: context[k] for k in ("product", "users", "workflows", "candidate_essential_functions", "features", "scope_notes")})
    return head + "\n\nProduct research from the vendor's pages:\n" + json.dumps(c, indent=1, ensure_ascii=False)


def functions_request(review: dict, context: dict | None) -> str:
    leads = [{"criterion": f"{l['criterion']} {l['name']}", "rating": l["conformance"], "features": l.get("features") or []}
             for l in review["leads"]]
    return (product_text(review, context) + "\n\nStep one. List the essential functions. The leads, by the features they name:\n"
            + json.dumps(leads, ensure_ascii=False))


def place_request(review: dict, context: dict | None, functions: list, chunk: list, index: list | None) -> str:
    leads = review["leads"]
    shown = [{"id": b["id"], "criterion": f"{b['criterion']} {b['criterionName']}", "level": leads[b["lead"]].get("level"),
              "rating": b["rating"], "barrier": b["text"],
              **({"remark_opening": b["preamble"]} if b["preamble"] else {}),
              "suggested_groups": leads[b["lead"]].get("suggestedGroups") or []} for b in chunk]
    parts = [product_text(review, context),
             "Step two. The essential functions are fixed:\n" + json.dumps(functions, indent=1, ensure_ascii=False),
             f"Place each of these {len(chunk)} barriers. Return one entry per id.\n" + json.dumps(shown, indent=1, ensure_ascii=False)]
    if index:
        parts.append("Every WCAG barrier in the report, for naming the one a barrier restates:\n"
                     + "\n".join(f"{b['id']} {b['criterion']}: {b['text'][:90]}" for b in index))
    return "\n\n".join(parts)


def chunks(barriers: list) -> list:
    """Whole leads per call, up to BARRIERS_PER_CALL barriers, so a call sees a remark's opening with its bullets."""
    out, cur = [], []
    for lead in sorted({b["lead"] for b in barriers}):
        group = [b for b in barriers if b["lead"] == lead]
        if cur and len(cur) + len(group) > BARRIERS_PER_CALL:
            out.append(cur)
            cur = []
        cur = cur + group
    return out + ([cur] if cur else [])


def check(functions: list, placed: dict, barriers: list) -> list:
    problems = []
    fids = {f["id"] for f in functions}
    for f in functions:
        if f["role"] not in ROLES:
            problems.append(f"Function {f['id']} names role '{f['role']}', which is not on the form.")
    for b in barriers:
        p = placed.get(b["id"])
        if not p:
            problems.append(f"Barrier {b['id']} ({b['criterion']}) came back without a placement.")
            continue
        if p["placement"] == "essential" and p["function_id"] not in fids:
            problems.append(f"Barrier {b['id']} is placed on function '{p['function_id']}', which is not listed.")
        if p["placement"] == "essential" and not p["ratings"]:
            problems.append(f"Barrier {b['id']} sits on an essential function and has no rating.")
        for r in p["ratings"]:
            if r["group"] not in GROUPS:
                problems.append(f"Barrier {b['id']} rates group '{r['group']}', which is not a Section 508 group.")
    extra = set(placed) - {b["id"] for b in barriers}
    if extra:
        problems.append(f"The draft placed ids the code never gave: {', '.join(sorted(extra))}.")
    return problems


def findings(functions: list, placed: dict, barriers: list) -> tuple[list, list]:
    """The form's rows, one per barrier and group on an essential function, and the S? rows."""
    fn = {f["id"]: f for f in functions}
    rows, unknown = [], []
    for b in barriers:
        p = placed.get(b["id"])
        if not p or p["placement"] != "essential" or p["function_id"] not in fn:
            continue
        f = fn[p["function_id"]]
        for r in p["ratings"]:
            if r["group"] not in GROUPS:
                continue
            row = {"role": f["role"], "group": r["group"], "essentialFunction": f["function"], "severity": r["severity"],
                   "barrierId": b["id"], "criterion": b["criterion"], "criterionName": b["criterionName"],
                   "barrier": b["text"], "feature": p["feature"], "reason": r["reason"],
                   "admittedIn": b["admittedIn"], "proposed": True}
            (unknown if r["severity"] == "S?" else rows).append(row)
    return rows, unknown


def draft(review_path: Path, effort: str) -> dict:
    review = json.loads(review_path.read_text(encoding="utf-8"))
    stem = review_path.name[: -len(".review.json")]
    ctx_path = review_path.with_name(stem + ".context.json")
    context = json.loads(ctx_path.read_text(encoding="utf-8")) if ctx_path.exists() else None
    review["leads"] = review["leads"] + supports_admissions(review_path.with_name(stem + ".extraction.json"))
    barriers = split_barriers(review["leads"])
    calls, notes, functions, placed = [], [], [], {}
    if barriers:
        c = client()
        f_out, usage = call(c, "functions", LABEL_MODEL, PROMPT, [{"type": "text", "text": functions_request(review, context)}],
                            FUNCTIONS_SCHEMA, effort, 16000, review_path.with_name(stem + ".severity.functions.raw.json"))
        functions, calls = f_out["essential_functions"], [usage]
        notes += f_out["notes"]
        wcag_index = [b for b in barriers if WCAG.match(b["criterion"])]
        parts = chunks(barriers)

        def place(n_chunk):
            n, chunk = n_chunk
            index = wcag_index if any(not WCAG.match(b["criterion"]) for b in chunk) else None
            return call(c, f"place {n + 1}/{len(parts)}", LABEL_MODEL, PROMPT,
                        [{"type": "text", "text": place_request(review, context, functions, chunk, index)}],
                        PLACE_SCHEMA, effort, 32000, review_path.with_name(f"{stem}.severity.place{n + 1}.raw.json"))

        with ThreadPoolExecutor(max_workers=6) as pool:
            for out, usage in pool.map(place, enumerate(parts)):
                calls.append(usage)
                notes += out["notes"]
                placed.update({p["id"]: p for p in out["barriers"]})
    problems = check(functions, placed, barriers)
    rows, unknown = findings(functions, placed, barriers)
    return {
        "essential_functions": functions,
        "barriers": [{**b, **placed.get(b["id"], {"placement": "missing", "ratings": []})} for b in barriers],
        "findings": rows,
        "unrated": unknown,
        "notes": notes,
        "problems": problems,
        "_source": {"review": review_path.name, "context": ctx_path.name if context else None,
                    "drafted": datetime.date.today().isoformat(), "model": LABEL_MODEL,
                    "cost_usd": round(sum(u["cost_usd"] for u in calls), 4), "calls": calls},
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("review", type=Path)
    parser.add_argument("--effort", default="medium", choices=["low", "medium", "high", "xhigh", "max"])
    args = parser.parse_args()
    if not args.review.name.endswith(".review.json") or not args.review.exists():
        sys.exit(f"Give a .review.json file from apply_rules.js: {args.review}")
    try:
        record = draft(args.review, args.effort)
    except anthropic.APIStatusError as e:
        sys.exit(f"API error {e.status_code}: {e.message}")
    except anthropic.APIConnectionError:
        sys.exit("Could not reach the Anthropic API.")
    out = args.review.with_name(args.review.name.replace(".review.json", ".severity.json"))
    out.write_text(json.dumps(record, indent=2, ensure_ascii=False), encoding="utf-8")
    rows = record["findings"]
    worst = "S3" if any(r["severity"] == "S3" for r in rows) else "S2" if rows else "none"
    print(f"wrote {out.name}: {len(record['essential_functions'])} functions, {len(record['barriers'])} barriers, "
          f"{len(rows)} rated rows (worst {worst}), {len(record['unrated'])} S? rows, "
          f"{len(record['problems'])} problems, about ${record['_source']['cost_usd']:.3f}")


if __name__ == "__main__":
    main()
