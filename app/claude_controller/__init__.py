"""Claude integration for the ATI app.

One controller the application connects through (``claude``), with the request
defaults and model choices in ``config.py``. Two surfaces are set up here.

The Messages API answers one question per call, through ``claude.text`` for prose
and ``claude.structured`` for a response that validates against a JSON Schema.

The tool runner runs an agent loop over functions this project writes, through
``claude.run_tools`` and the ``tool`` decorator. The loop lives in the SDK.

    from app.claude_controller import claude, tool

SDK exceptions are not caught or translated anywhere in this package. Catch
``anthropic.AuthenticationError`` and the rest from ``anthropic`` directly. See
README.md for the configuration keys and CLAUDE.md for why there is no wrapping.
"""
from .client import ClaudeController, claude
from .config import MODEL_DEFAULT, MODEL_HAIKU, MODEL_SONNET
from .messages import Reply
from .tools import async_tool, tool
from .usage import Usage

__all__ = [
    "claude",
    "ClaudeController",
    "tool",
    "async_tool",
    "Reply",
    "Usage",
    "MODEL_DEFAULT",
    "MODEL_SONNET",
    "MODEL_HAIKU",
]
