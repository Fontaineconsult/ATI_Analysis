"""A playground for app/claude_controller. Run one example, or all of them.

    python app/claude_controller/test.py              # list the examples
    python app/claude_controller/test.py text         # run one
    python app/claude_controller/test.py 3            # run one by number
    python app/claude_controller/test.py all          # run every example

Two of the examples are free. The rest send real requests and cost real money, a
fraction of a cent each at the sizes used here. The total is printed at the end.

A credential is needed for the ones that spend. This project keeps it as
CLAUDE_API_KEY in app/.env.development. It has to be a Console API key, which
starts with sk-ant-api. ANTHROPIC_API_KEY, ANTHROPIC_AUTH_TOKEN and an
`ant auth login` profile also work.
"""
import sys
from pathlib import Path

# Run this file directly from anywhere. The project root has to be on the path
# before `app.claude_controller` resolves, which is what PYTHONPATH=. does for
# pytest and what PyCharm does from its content roots.
ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from app.claude_controller import claude, tool  # noqa: E402
from app.claude_controller import config as cfg  # noqa: E402
from app.claude_controller.usage import Usage  # noqa: E402

SPENT = []


def report(reply, label=""):
    """Print what came back and record the cost."""
    SPENT.append(reply.usage)
    print(reply.text.strip() or "(no text blocks)")
    u = reply.usage
    print(
        f"\n   {label or reply.model}  turns {u.turns}  "
        f"in {u.input_tokens}  out {u.output_tokens}  "
        f"cache read {u.cache_read_input_tokens}  "
        f"cache write {u.cache_creation_input_tokens}  "
        f"${u.cost_usd:.6f}  stop {reply.stop_reason}"
    )


# ---------------------------------------------------------------------------
# 1. One prose call
# ---------------------------------------------------------------------------
def example_text():
    """The simplest call. A prompt in, prose out."""
    reply = claude.text(
        "In two sentences, say what a Community of Practice is in a university "
        "accessibility programme. Do not use the word robust."
    )
    report(reply)



# ---------------------------------------------------------------------------
# 2. A system prompt, and what caching does to the second call
# ---------------------------------------------------------------------------
def example_cached():
    """Send a long system prompt twice and watch the second one read from cache.

    The primer here is the project's own writing style guide, which is the kind of
    thing worth caching. It is long enough to clear the minimum cacheable prefix,
    which is between 1024 and 4096 tokens depending on the model. A shorter system
    prompt silently will not cache at all.

    Caching is a prefix match, so editing writing-style.md invalidates it, and so
    would putting a timestamp or a request id anywhere in the prompt.
    """
    primer_path = ROOT / "app" / "database" / "ontology" / "writing-style.md"
    if not primer_path.is_file():
        print(f"   skipped, no primer at {primer_path}")
        return
    primer = primer_path.read_text(encoding="utf-8")
    print(f"   primer is {len(primer)} characters\n")

    first = claude.text(
        "Rewrite this sentence to follow the guide. "
        "'Our robust new pipeline leverages a comprehensive suite of tools to "
        "seamlessly drive alignment across campuses.'",
        system=primer,
        cache_system=True,
    )
    report(first, label="call 1 (cache write)")

    print()
    second = claude.text(
        "Name the three rules that sentence broke. One line each.",
        system=primer,
        cache_system=True,
    )
    report(second, label="call 2 (cache read)")

    if second.usage.cache_read_input_tokens == 0:
        print(
            "\n   No cache read. Either the prefix was under the minimum, or more "
            "than five minutes passed between the calls."
        )


# ---------------------------------------------------------------------------
# 3. A response that validates against a schema
# ---------------------------------------------------------------------------
def example_structured():
    """Structured output, which is what replaced assistant prefill.

    additionalProperties false and a full required list are what make the schema
    enforceable. The parsed object arrives on reply.data.
    """
    import json

    schema = {
        "type": "object",
        "properties": {
            "status": {
                "type": "string",
                "enum": [
                    "Not Started",
                    "Initial",
                    "Managed",
                    "Established",
                    "Optimized",
                ],
            },
            "confidence": {"type": "string", "enum": ["low", "medium", "high"]},
            "rationale": {"type": "string"},
            "missing_evidence": {"type": "array", "items": {"type": "string"}},
        },
        "required": ["status", "confidence", "rationale", "missing_evidence"],
        "additionalProperties": False,
    }
    evidence = (
        "The campus has a written procurement procedure for accessibility review. "
        "One staff member runs it at 0.2 FTE with no backup. There is no budget line. "
        "Reviews happened for 14 of an estimated 60 purchases last year, and the "
        "procedure has not been updated since 2019."
    )
    reply = claude.structured(
        "Grade this evidence against a five level maturity scale and name what is "
        f"missing to reach the next level.\n\nEvidence\n{evidence}",
        schema,
        system=(
            "You grade accessibility programme maturity. You never claim a level "
            "the evidence does not support."
        ),
    )
    print(json.dumps(reply.data, indent=2))
    print()
    print(f"   status {reply.data['status']}, confidence {reply.data['confidence']}")
    SPENT.append(reply.usage)
    u = reply.usage
    print(
        f"   {reply.model}  in {u.input_tokens}  out {u.output_tokens}  "
        f"${u.cost_usd:.6f}"
    )


# ---------------------------------------------------------------------------
# 4. Several turns, with the history resent each time
# ---------------------------------------------------------------------------
def example_chat():
    """The API is stateless, so a conversation is a list you resend and grow."""
    history = []
    costs = []
    for turn in [
        "I am writing an interview guide for a campus web accessibility lead.",
        "Give me one question that would settle whether they have a budget line.",
        "What artifact would prove the answer?",
    ]:
        history.append({"role": "user", "content": turn})
        reply = claude.text(None, messages=history, effort="low")
        answer = reply.text.strip()
        history.append({"role": "assistant", "content": answer})
        print(f"> {turn}\n{answer}\n")
        SPENT.append(reply.usage)
        costs.append(reply.usage)

    sent = sum(u.input_tokens for u in costs)
    total = sum(u.cost_usd for u in costs)
    print(f"   3 turns, {sent} input tokens in total because the history is resent")
    print(f"   ${total:.6f}")


# ---------------------------------------------------------------------------
# 5. A cheaper model and a lower effort, for a mechanical step
# ---------------------------------------------------------------------------
def example_cheap():
    """The same request on three models, to see what the choice costs.

    Effort is the first quality-trading lever and model choice is the second. A
    step this mechanical does not repay either Opus or high effort.
    """
    prompt = (
        "Turn this into a JSON array of objects with keys abbreviation and name. "
        "Return only the array.\n"
        "SFSU San Francisco State University\n"
        "SSU Sonoma State University\n"
        "CSUEB California State University East Bay"
    )
    for model, effort in [
        (cfg.MODEL_HAIKU, "low"),
        (cfg.MODEL_SONNET, "low"),
        (cfg.MODEL_DEFAULT, "high"),
    ]:
        reply = claude.text(prompt, model=model, effort=effort, max_tokens=2000)
        print(f"-- {model} at {effort} effort")
        report(reply, label=f"{model} / {effort}")
        print()


# ---------------------------------------------------------------------------
# 6. The agent loop
# ---------------------------------------------------------------------------
# Hardcoded stand-ins for graph reads. A real tool would call the curated query
# registry through app.database.cypher_runner, which is the sanctioned path for
# graph access outside the Flask app.
_PLANS = {
    "SFSU": ["Caption backlog", "Procurement review", "LMS audit", "Syllabus policy"],
    "SSU": ["Captioning vendor", "Web remediation"],
    "CSUEB": ["Faculty training", "Document remediation", "Kiosk replacement"],
    "CSUMB": [],
}


@tool
def list_campuses() -> str:
    """Every campus abbreviation the graph holds, one per line."""
    print("      [tool] list_campuses()")
    return "\n".join(sorted(_PLANS))


@tool
def plan_count(campus: str) -> str:
    """How many plans one campus has this academic year.

    Args:
        campus: The campus abbreviation, such as SFSU or SSU.
    """
    print(f"      [tool] plan_count(campus={campus!r})")
    if campus not in _PLANS:
        return f"No campus named {campus}. Call list_campuses first."
    return str(len(_PLANS[campus]))


@tool
def plan_titles(campus: str) -> str:
    """The plan titles one campus has this academic year, one per line.

    Args:
        campus: The campus abbreviation, such as SFSU or SSU.
    """
    print(f"      [tool] plan_titles(campus={campus!r})")
    titles = _PLANS.get(campus)
    if titles is None:
        return f"No campus named {campus}."
    return "\n".join(titles) or "(none)"


def example_tools():
    """Three functions and a question that needs most of them.

    Claude has to discover the campuses before it can count anything, so the loop
    runs several turns. Each tool call prints itself, so the loop is visible. The
    usage covers every turn, not just the last one.
    """
    reply = claude.run_tools(
        "Which campus has the fewest plans, and what are the plans at the campus "
        "with the most? Use the tools, do not guess.",
        tools=[list_campuses, plan_count, plan_titles],
    )
    print()
    report(reply)


# ---------------------------------------------------------------------------
# 7. Approval, which belongs inside the tool
# ---------------------------------------------------------------------------
OPERATOR_APPROVED = False


@tool
def archive_plan(plan_identifier: str) -> str:
    """Archive one plan so it no longer appears on the dashboard.

    Args:
        plan_identifier: The plan's composite identifier.
    """
    print(f"      [tool] archive_plan(plan_identifier={plan_identifier!r})")
    if not OPERATOR_APPROVED:
        # The refusal is the tool's result, so Claude reads it and reports back.
        # This is why a human gate needs no manual loop.
        return (
            "Refused. The operator has not approved archiving. Report that the "
            "plan was not archived and say approval is needed."
        )
    return f"Archived {plan_identifier}."


def example_approval():
    """A write tool that refuses, and what Claude does with the refusal.

    Flip OPERATOR_APPROVED at the top of this section to watch it go through.
    """
    reply = claude.run_tools(
        "Archive the plan 2026-2027-SFSU-web-01.",
        tools=[archive_plan, plan_titles],
    )
    print()
    report(reply)


# ---------------------------------------------------------------------------
# 8. Cost arithmetic, no request
# ---------------------------------------------------------------------------
def example_usage():
    """What the models cost on the same workload. Free, nothing is sent."""
    shape = dict(input_tokens=200_000, output_tokens=20_000, turns=1)
    print("   200K input, 20K output, no caching")
    for model in cfg.MODELS:
        print(f"      {model:22} ${Usage(model=model, **shape).cost_usd:.4f}")

    print("\n   The same on Opus, with 180K of the input served from cache")
    cached = Usage(
        model=cfg.MODEL_DEFAULT,
        input_tokens=20_000,
        cache_read_input_tokens=180_000,
        output_tokens=20_000,
        turns=1,
    )
    plain = Usage(model=cfg.MODEL_DEFAULT, **shape)
    print(f"      {cfg.MODEL_DEFAULT:22} ${cached.cost_usd:.4f}")
    print(f"      saved                  ${plain.cost_usd - cached.cost_usd:.4f}")


# ---------------------------------------------------------------------------
# 9. Shape check with no spend
# ---------------------------------------------------------------------------
def example_offline():
    """Prove every request shape is valid without paying for it. Free.

    The client is pointed at a dead local port. The SDK still has to accept every
    argument this package sends and build the request, so a TypeError or a
    validation error here is a real defect, while a connection failure means the
    request was built and sent. This is the check to run after editing messages.py
    or tools.py.
    """
    import anthropic

    real = claude._client
    claude._client = anthropic.Anthropic(
        api_key="sk-ant-offline-shape-check",
        base_url="http://127.0.0.1:1",
        max_retries=0,
        timeout=3.0,
    )
    schema = {
        "type": "object",
        "properties": {"ok": {"type": "boolean"}},
        "required": ["ok"],
        "additionalProperties": False,
    }
    checks = [
        ("text", lambda: claude.text("ping", system="be terse")),
        ("text cached", lambda: claude.text("ping", system="x" * 200, cache_system=True)),
        ("structured", lambda: claude.structured("ping", schema)),
        ("run_tools", lambda: claude.run_tools("ping", tools=[list_campuses])),
        ("haiku, no fallback", lambda: claude.text("ping", model=cfg.MODEL_HAIKU)),
    ]
    try:
        for label, call in checks:
            try:
                call()
                print(f"   {label:22} UNEXPECTED success")
            except anthropic.APIConnectionError:
                print(f"   {label:22} shape accepted, request sent")
            except Exception as exc:
                print(f"   {label:22} DEFECT {type(exc).__name__} {exc}")
    finally:
        claude._client = real


# ---------------------------------------------------------------------------
EXAMPLES = [
    ("text", True, example_text, "one prose call"),
    ("cached", True, example_cached, "a long system prompt, called twice, cached"),
    ("structured", True, example_structured, "a response validated against a schema"),
    ("chat", True, example_chat, "three turns, history resent each time"),
    ("cheap", True, example_cheap, "the same job on three models"),
    ("tools", True, example_tools, "the agent loop over three functions"),
    ("approval", True, example_approval, "a write tool that refuses inside itself"),
    ("usage", False, example_usage, "cost arithmetic, nothing sent"),
    ("offline", False, example_offline, "request shapes checked against a dead port"),
]


def show_menu():
    print(__doc__.strip())
    print("\nExamples")
    for i, (name, spends, _, blurb) in enumerate(EXAMPLES, start=1):
        mark = "$" if spends else " "
        print(f"  {i} {mark} {name:12} {blurb}")
    print("\n  $ marks an example that sends a real request.")
    print("\nSettings now")
    print(f"  model          {cfg.model()}")
    print(f"  effort         {cfg.effort()}")
    print(f"  timeout        {cfg.timeout_seconds()}s")
    print(f"  key configured {bool(cfg.api_key())}  from {cfg.api_key_source()}")
    print(f"  workspace      {cfg.workspace_id() or '(none)'}")
    if not cfg.api_key():
        print(
            "\n  No CLAUDE_API_KEY or ANTHROPIC_API_KEY configured. The SDK will "
            "look for an\n  `ant auth login` profile. With no credential at all, "
            "the first call raises\n  anthropic.AuthenticationError."
        )


def resolve(argument):
    """The examples a command line argument selects."""
    if argument == "all":
        return EXAMPLES
    if argument.isdigit():
        index = int(argument) - 1
        if 0 <= index < len(EXAMPLES):
            return [EXAMPLES[index]]
        return []
    return [row for row in EXAMPLES if row[0] == argument]


def main():
    if len(sys.argv) < 2:
        show_menu()
        return 0

    selected = resolve(sys.argv[1])
    if not selected:
        print(f"No example called {sys.argv[1]!r}. Run with no argument to see them.")
        return 1

    for name, spends, fn, blurb in selected:
        tag = "  [sends a request]" if spends else ""
        print("\n" + "=" * 70)
        print(f"{name}  {blurb}{tag}")
        print("=" * 70)
        # Nothing is caught. An SDK exception ends the run with a traceback naming
        # the real class, the status code and the request id.
        fn()

    if SPENT:
        total = sum(u.cost_usd for u in SPENT)
        turns = sum(u.turns for u in SPENT)
        print("\n" + "-" * 70)
        print(f"{len(SPENT)} call(s), {turns} turn(s), ${total:.6f}")
    return 0


if __name__ == "__main__":
    example_text()

    sys.exit(main())
