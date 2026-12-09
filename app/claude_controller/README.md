# claude_controller

Claude integration for the ATI app. One controller the application connects
through, with two surfaces set up on it.

The **Messages API** answers one question per call. `claude.text` returns prose and
`claude.structured` returns an object that validates against a JSON Schema.

The **tool runner** runs an agent loop over functions written in this project.
`claude.run_tools` sends the request, the SDK calls the functions Claude picks,
feeds the results back, and stops when Claude asks for no more calls.

Both surfaces are the `anthropic` package, which is already a dependency. Neither
is the Claude Agent SDK (`claude-agent-sdk`, Claude Code as a library) or Managed
Agents (Anthropic hosts the loop and a per-session sandbox). Those are separate
products and neither is set up here.

## Layout

| File | Holds |
|---|---|
| `client.py` | `ClaudeController` and the `claude` singleton. Builds the SDK client on first use. |
| `config.py` | Model ids, request defaults, and the settings read through the config gateway. No SDK import, so anything can read it. |
| `messages.py` | `send_text` and `send_structured`, plus the `Reply` a call returns. |
| `tools.py` | The `tool` decorator and `run_tools`, the agent loop. |
| `usage.py` | Token counts and what a call cost. |
| `CLAUDE.md` | Working instructions for this package, the no-wrapping rule among them. |

## Calling it

```python
from app.claude_controller import claude

reply = claude.text("Summarise this campus plan.", system=PRIMER)
print(reply.text)
print(reply.usage.cost_usd, reply.model, reply.request_id)
```

A response that has to be machine-readable goes through `structured`, because
assistant prefill is rejected by current models and a JSON Schema is what replaces
it.

```python
schema = {
    "type": "object",
    "properties": {"status": {"type": "string"}, "rationale": {"type": "string"}},
    "required": ["status", "rationale"],
    "additionalProperties": False,
}
reply = claude.structured("Which status level does this evidence earn?", schema)
reply.data["status"]
```

An agent loop is a prompt plus functions.

```python
from app.claude_controller import claude, tool

@tool
def campus_abbreviations(working_group: str) -> str:
    """Campus abbreviations with evidence for a working group.

    Args:
        working_group: The working group code, such as web or ins.
    """
    return run_registry_query("campus_abbreviations", working_group=working_group)

reply = claude.run_tools(
    "Which campuses have no web evidence this year?",
    tools=[campus_abbreviations],
)
```

The SDK reads each function's signature and docstring to build its schema, so the
hints and the `Args:` block are the tool's interface. `reply.usage` covers every
turn of the loop, not just the last one.

### Two rules for tools

Approval belongs inside the function. A tool that should not act on its own checks
first and returns the refusal as its result, which Claude then reads.

A tool that must be called is named in the prompt. Forced `tool_choice` of `any`
or `tool` returns a 400 on Claude Opus 5.5.

## Failures

Nothing here is caught, translated or re-raised. A failed request ends in the SDK's
own exception, which carries the status code, the response body and the request id.
Catch them from `anthropic` when you want to, most specific first.

```python
import anthropic
try:
    reply = claude.text("...")
except anthropic.AuthenticationError:   # 401, often an expired key
    ...
except anthropic.RateLimitError as e:   # 429, retry-after in e.response.headers
    ...
```

The SDK has already retried 408, 409, 429 and 5xx twice by the time one reaches you.

Two failures arrive as HTTP 200 and are not exceptions at all. A safety classifier
declining the request gives `reply.stop_reason == "refusal"`, with the reason on
`reply.message.stop_details`. Generation hitting the ceiling gives
`reply.truncated`. Check both before trusting the content of a reply, because
neither raises.

Requests carry the server-side fallback parameter, so a declined request is rerun
on another model inside the same call before the refusal reaches you. Claude Haiku
5.5 has no server-side fallback and omits the parameter.

## Settings

Read through `app/config_gateway.py`, so production resolves them from web.config
and local development from `app/.env.development`.

| Key | Default | Means |
|---|---|---|
| `CLAUDE_API_KEY` | unset | The credential, under the name this project already uses beside `OPEN_AI_API_KEY` and `ASANA_ACCESS_TOKEN`. Tried first. It must be a Console Developer API key. The SDK does not read this name itself, so `config.api_key()` resolves it and passes it in. |
| `ANTHROPIC_API_KEY` | unset | The same credential under the SDK's own name. Tried second. |
| `ANTHROPIC_AUTH_TOKEN` | unset | A bearer token, used only when no API key is configured. |
| `ANTHROPIC_WORKSPACE_ID` | unset | Required only for a key that is not already scoped to a Console workspace. |
| `ATI_CLAUDE_MODEL` | `claude-opus-5-5` | Must be one of `config.MODELS`. An unknown name falls back to the default. |
| `ATI_CLAUDE_EFFORT` | `high` | Thinking depth and token spend, from `low` to `max`. |
| `ATI_CLAUDE_TIMEOUT_SECONDS` | `120` | Per request. The SDK default of 10 minutes is too long to hold a Flask worker. |
| `ATI_CLAUDE_MAX_RETRIES` | `2` | The SDK retries 408, 409, 429, 5xx and connection errors with backoff. |

### Getting a credential that works

The Messages API takes a Console Developer API key, created on the API keys page at
platform.claude.com. In the create-key dialog, **Linked account** decides the key's
type and therefore its prefix. A key linked to a person is a personal key and reads
`sk-ant-usr-`, which is an ordinary Messages API credential and nothing to worry
about. A service account key suits a shared or unattended workload, because it does
not stop working when one person leaves.

**Scope** decides whether a request has to name a workspace. A key scoped to one
workspace needs no header. A key scoped to the organization requires
`anthropic-workspace-id` on every Claude API request, so set
`ANTHROPIC_WORKSPACE_ID` alongside it or the API returns a 400 saying the header is
missing. Scoping to one workspace is the simpler of the two here.

**Expiration** is chosen at creation and cannot be changed afterwards. The presets
are 3 hours, 1 day, 7 days and 30 days, with a custom date and `Never` also
offered. An expired key returns 401 `authentication_error` and reports nothing more
specific, so a key that worked last month and fails now has usually just run out.
The Expires column on the API keys page is where to check.

A Max plan includes 100 US dollars of API credits a month, and an Ultra plan 200.
They are claimed once, on claude.ai under Settings then Billing, in the API credits
section, by linking a Claude Console organization. The credits then land in that
organization each billing cycle and show up under Promotional credits at
platform.claude.com/settings/billing. The key is created in the same organization.
Three things about that link are worth knowing before clicking it. The organization
cannot be changed afterwards without contacting support, a new subscriber has to
wait seven days on the plan, and unused credit expires at the end of each cycle
with no rollover.

The credits cover the Claude API, Managed Agents, the Agent SDK and the Console
playground. They do not cover Claude Code. The Tool Runner this package uses is
part of the Claude API, so it is covered.

Every key and workspace in the linked organization draws on one balance. To cap
what this package can spend, give it its own Console workspace with a spend limit
and name that workspace in `ANTHROPIC_WORKSPACE_ID`.

`ant auth login` is the other route, and it stores a short-lived token for one
workspace that the SDK finds with no key on disk. On Windows the CLI installs
inside WSL, and code that uses the sign-in has to run there too.

A dead credential surfaces as `anthropic.AuthenticationError` on the first call,
and the API's own message for every cause of it is `invalid x-api-key`. Three
things produce it, which are expiration, a disabled or deleted key, and a stored
value that is not exactly the key. `client.models.list()` is free, so it is the
cheapest way to tell a credential problem from a request problem.

The `ATI_` prefix is not decoration. The Claude Code CLI exports `CLAUDE_EFFORT`
and `CLAUDE_PID` into the environment of everything it runs, and `os.environ`
outranks web.config in the gateway, so a setting named `CLAUDE_EFFORT` would read
the CLI's value whenever a script runs inside an agent session.

## What is not set up yet

The production keys are not in `deployment/web.config.template` or
`Setup-AtiIis.ps1`. Add them there before a deploy relies on a configured model,
effort or credential (see the config gateway notes in CLAUDE.md).

Nothing in the app calls this package. No Flask endpoint, no queries module and no
frontend route reaches it yet.

There are no tests. The layered build order in CLAUDE.md puts them at the client
and helper level with the SDK client replaced, since none of this needs the graph.

Streaming stops at the final message. `send_text` and `send_structured` stream so
a long response does not hit the HTTP timeout, and they return only when the
response is complete. Token-by-token delivery to a browser would need an event
handler on the stream and a Flask response that yields.
