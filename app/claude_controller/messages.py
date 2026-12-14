"""Single calls to the Messages API.

Plain functions over a client, so the controller in ``client.py`` holds the client
and delegates here. Both helpers stream, because streaming keeps a long response
from running into the HTTP timeout, and both return a ``Reply``.

Nothing here raises. A refusal and a ``max_tokens`` cut are stop reasons on the
message, so they are returned and read off ``Reply.stop_reason``.
"""
import json
from dataclasses import dataclass

from . import config as cfg
from .usage import Usage


@dataclass
class Reply:
    """What one call returned.

    ``message`` is the SDK object, kept so a caller can read content blocks and
    fields this class does not surface, ``stop_details`` among them.
    """

    message: object
    usage: Usage
    request_id: str = None
    # One dict per turn of a tool loop: seconds, stop_reason, tool_calls and the token counts. None for a single call.
    turns: list = None
    # One dict per call of a tool loop that ended in an error result: turn, name, input and error. None for a single call.
    tool_errors: list = None

    @property
    def text(self):
        """The text blocks joined. Thinking blocks are not text and are skipped."""
        return "".join(
            block.text for block in self.message.content if block.type == "text"
        )

    @property
    def data(self):
        """``text`` parsed as JSON, for a call that sent a schema.

        Parsed on access rather than on return, so a response that is not JSON
        still arrives as a Reply and ``text`` shows what came back.
        """
        return json.loads(self.text)

    @property
    def model(self):
        """The model that served the response, which a refusal fallback can change."""
        return self.message.model

    @property
    def stop_reason(self):
        """Why generation stopped. ``refusal`` and ``max_tokens`` are the two to
        check before trusting the content, and both arrive as HTTP 200."""
        return self.message.stop_reason

    @property
    def truncated(self):
        return self.message.stop_reason == "max_tokens"


def system_blocks(system, cache=False):
    """The system argument, as a cached block when ``cache`` is set.

    Cache a system prompt that is long and byte-stable across requests, such as an
    ontology primer. Caching is a prefix match, so a timestamp or a per-request id
    inside the prompt invalidates it on every call.
    """
    if not system:
        return None
    if not cache:
        return system
    return [{"type": "text", "text": system, "cache_control": {"type": "ephemeral"}}]


def send_text(
    client,
    prompt,
    *,
    system=None,
    model=None,
    effort=None,
    max_tokens=None,
    cache_system=False,
    messages=None,
):
    """One call that returns prose.

    ``prompt`` is the user turn. Pass ``messages`` instead to send a whole
    conversation, in which case ``prompt`` is ignored. The API is stateless, so a
    multi-turn exchange resends its history every time.
    """
    model = model or cfg.model()
    turns = messages if messages is not None else [{"role": "user", "content": prompt}]
    kwargs = {}
    system_arg = system_blocks(system, cache=cache_system)
    if system_arg is not None:
        kwargs["system"] = system_arg

    with client.beta.messages.stream(
        model=model,
        max_tokens=max_tokens or cfg.MAX_TOKENS_STREAMING,
        thinking=cfg.THINKING,
        output_config={"effort": effort or cfg.effort()},
        messages=turns,
        **kwargs,
        **cfg.fallback_kwargs(model),
    ) as stream:
        message = stream.get_final_message()
        request_id = getattr(stream, "request_id", None)

    return Reply(
        message=message,
        usage=Usage.of(model, message.usage),
        request_id=request_id,
    )


def send_structured(
    client,
    prompt,
    schema,
    *,
    system=None,
    model=None,
    effort=None,
    max_tokens=None,
    cache_system=False,
    messages=None,
):
    """One call whose response validates against ``schema``, a JSON Schema dict.

    Structured output replaces assistant prefill, which current models reject. Read
    the parsed object from ``Reply.data``.
    """
    model = model or cfg.model()
    turns = messages if messages is not None else [{"role": "user", "content": prompt}]
    kwargs = {}
    system_arg = system_blocks(system, cache=cache_system)
    if system_arg is not None:
        kwargs["system"] = system_arg

    with client.beta.messages.stream(
        model=model,
        max_tokens=max_tokens or cfg.MAX_TOKENS_STREAMING,
        thinking=cfg.THINKING,
        output_config={
            "effort": effort or cfg.effort(),
            "format": {"type": "json_schema", "schema": schema},
        },
        messages=turns,
        **kwargs,
        **cfg.fallback_kwargs(model),
    ) as stream:
        message = stream.get_final_message()
        request_id = getattr(stream, "request_id", None)

    return Reply(
        message=message,
        usage=Usage.of(model, message.usage),
        request_id=request_id,
    )
