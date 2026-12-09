"""Model choices, request defaults and settings for the Claude controller.

Vocabularies and resolved settings only. Nothing here opens a connection or imports
the SDK, so any module can read from it without a load cycle (the same rule
``app/data_config.py`` follows for graph vocabularies).

Settings come through ``app.config_gateway``, so production reads them from
web.config and local development reads them from ``app/.env.development``.

Every setting this package owns is named ``ATI_CLAUDE_*``. The bare ``CLAUDE_*``
namespace belongs to the Claude Code CLI, which exports ``CLAUDE_EFFORT`` and
``CLAUDE_PID`` into the environment of anything it runs, and os.environ outranks
web.config in the gateway. A setting named ``CLAUDE_EFFORT`` would therefore read
the CLI's value whenever a script runs inside an agent session. The credential
keys keep their ``ANTHROPIC_*`` names because the SDK reads those itself.
"""
from app.config_gateway import config

# --- models ------------------------------------------------------------------
# Use the exact id. These strings are complete and never take a date suffix.
MODEL_DEFAULT = "claude-opus-5-5"   # the default for everything in this app
MODEL_SONNET = "claude-sonnet-5-5"  # high-volume work where Opus is more than needed
MODEL_HAIKU = "claude-haiku-5-5"    # short, mechanical steps such as reshaping JSON

MODELS = (MODEL_DEFAULT, MODEL_SONNET, MODEL_HAIKU)

# Claude Haiku 5.5 has no server-side refusal fallback, so requests on it omit the
# fallback parameter rather than fail validation.
MODELS_WITHOUT_FALLBACK = frozenset({MODEL_HAIKU})

# --- request defaults --------------------------------------------------------
# Thinking is always on for Claude Opus 5.5. Sending {"type": "disabled"} or a
# budget_tokens value returns a 400, and effort is the only depth control.
THINKING = {"type": "adaptive"}

# Depth and token spend. "high" is the floor for work that turns on judgement, and
# the graph and ontology prose this app reasons over is that kind of work. Drop a
# single call to "low" or "medium" when the step is mechanical.
EFFORT_LEVELS = ("low", "medium", "high", "xhigh", "max")

# max_tokens is a ceiling, not a reservation, so only generated tokens are billed.
# The streaming ceiling is the larger one because streaming does not run into the
# SDK's HTTP timeout. The tool runner does not stream, which is why its loop uses
# the smaller ceiling.
MAX_TOKENS_STREAMING = 64000
MAX_TOKENS = 16000

# Server-side refusal fallback. On a policy decline the API reruns the same request
# on another model inside the same call, so one declined document does not end the
# job. "default" routes by refusal category, which means no model list to maintain.
FALLBACK_BETA = "server-side-fallback-2026-07-01"
FALLBACKS = "default"


def model():
    """The model every call uses unless the call names another one."""
    name = config.get("ATI_CLAUDE_MODEL", MODEL_DEFAULT)
    return name if name in MODELS else MODEL_DEFAULT


def effort():
    level = config.get("ATI_CLAUDE_EFFORT", "high")
    return level if level in EFFORT_LEVELS else "high"


# Credential key names, in the order they are tried. CLAUDE_API_KEY comes first
# because that is what this project already calls it, beside OPEN_AI_API_KEY and
# ASANA_ACCESS_TOKEN. The SDK reads only ANTHROPIC_API_KEY on its own, so a key
# under the project name has to be resolved here and passed in explicitly.
API_KEY_NAMES = ("CLAUDE_API_KEY", "ANTHROPIC_API_KEY")


def api_key():
    """The configured key, or None.

    None does not mean there is no credential. The SDK then falls through to
    ANTHROPIC_AUTH_TOKEN, an `ant auth login` profile and workload identity
    federation, which is how a developer machine signs in without a key on disk.
    """
    for name in API_KEY_NAMES:
        value = config.get(name)
        if value:
            return value
    return None


def api_key_source():
    """Which key name supplied the credential, for a diagnostic line."""
    for name in API_KEY_NAMES:
        if config.get(name):
            return name
    return None


def auth_token():
    """A bearer token, which the SDK sends as Authorization instead of x-api-key."""
    return config.get("ANTHROPIC_AUTH_TOKEN") or None


def workspace_id():
    """The Console workspace a key that is not already scoped to one must name."""
    return config.get("ANTHROPIC_WORKSPACE_ID") or None


def timeout_seconds():
    """Per-request timeout. The SDK default of 10 minutes is too long to hold a
    Flask worker, so this package sets one and leaves it tunable."""
    return config.get_int("ATI_CLAUDE_TIMEOUT_SECONDS", 120)


def max_retries():
    """The SDK retries connection errors, 408, 409, 429 and 5xx with backoff."""
    return config.get_int("ATI_CLAUDE_MAX_RETRIES", 2)


def use_fallbacks(model_name):
    return model_name not in MODELS_WITHOUT_FALLBACK


def fallback_kwargs(model_name):
    """The betas and fallbacks arguments for a request, empty where unsupported."""
    if not use_fallbacks(model_name):
        return {}
    return {"betas": [FALLBACK_BETA], "fallbacks": FALLBACKS}
