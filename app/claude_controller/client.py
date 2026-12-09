"""The controller the application connects through.

One facade over the Anthropic SDK. The client is constructed on first use and
reused after that, so importing this module costs nothing and a process that never
calls Claude never builds a client.

    from app.claude_controller import claude

    reply = claude.text("Summarise this plan.", system=PRIMER)
    print(reply.text, reply.usage.cost_usd)

SDK exceptions are not caught here. An `anthropic.AuthenticationError` carries the
status code, the response body and the request id, and a traceback naming it is
more use than anything this package could say instead.
"""
from . import config as cfg
from .messages import send_structured, send_text
from .tools import run_tools


class ClaudeController:
    """Holds the client and applies the defaults."""

    def __init__(self):
        self._client = None

    # --- the client ----------------------------------------------------------
    @property
    def client(self):
        """The shared SDK client, built on first use.

        A credential is not required here. With no key configured the SDK resolves
        ANTHROPIC_AUTH_TOKEN, then an `ant auth login` profile, then workload
        identity federation, and an authentication failure surfaces on the first
        call rather than at import time.
        """
        if self._client is None:
            self._client = self._build_client()
        return self._client

    def _build_client(self):
        import anthropic

        kwargs = {
            "timeout": float(cfg.timeout_seconds()),
            "max_retries": cfg.max_retries(),
        }
        key = cfg.api_key()
        token = cfg.auth_token()
        if key:
            kwargs["api_key"] = key
        elif token:
            kwargs["auth_token"] = token
        workspace = cfg.workspace_id()
        if workspace:
            # A key scoped to the organization rather than to one workspace names a
            # workspace on every request. Setting the header on the client applies
            # it to every call, the tool runner included.
            kwargs["default_headers"] = {"anthropic-workspace-id": workspace}
        return anthropic.Anthropic(**kwargs)

    def reset(self):
        """Drop the cached client, so the next call rebuilds it from configuration."""
        self._client = None

    # --- the calls -----------------------------------------------------------
    def text(self, prompt, **kwargs):
        """One call that returns prose. See ``messages.send_text``."""
        return send_text(self.client, prompt, **kwargs)

    def structured(self, prompt, schema, **kwargs):
        """One call whose response validates against a JSON Schema dict."""
        return send_structured(self.client, prompt, schema, **kwargs)

    def run_tools(self, prompt, tools, **kwargs):
        """Run the agent loop over decorated functions. See ``tools.run_tools``."""
        return run_tools(self.client, prompt, tools, **kwargs)


# The single controller the application reads through. Constructing it opens no
# connection and reads no configuration.
claude = ClaudeController()
