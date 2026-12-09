"""The agent loop, run by the SDK's tool runner.

A tool is a plain Python function with a docstring and type hints, wrapped in the
``tool`` decorator. The SDK reads the signature to build the tool's schema, sends
the request, calls the functions Claude picks, feeds the results back, and stops
when Claude asks for no more calls. The loop itself is the part this package does
not write.

    from app.claude_controller import claude, tool

    @tool
    def campus_abbreviations() -> str:
        '''Every campus abbreviation in the graph, one per line.'''
        return run_registry_query("campus_abbreviations")

    reply = claude.run_tools(
        "Which campuses have no plan this year?",
        tools=[campus_abbreviations],
    )

Three things to know before adding tools.

Approval belongs inside the tool function. A function that should not act on its
own checks first and returns the refusal as its result, which Claude then reads.

Forced tool use is gone. ``tool_choice`` of ``any`` or ``tool`` returns a 400 on
Claude Opus 5.5, so a tool that must be called is named in the prompt instead.

The runner does not stream, so its token ceiling is the smaller one in
``config.py`` and its tools leave ``eager_input_streaming`` off.
"""
from anthropic import beta_async_tool as async_tool
from anthropic import beta_tool as tool

from . import config as cfg
from .messages import Reply, system_blocks
from .usage import Usage

__all__ = ["tool", "async_tool", "run_tools"]

# How many request-and-execute turns one run may take before it stops. A loop that
# reaches the cap returns its last message, so check ``Reply.stop_reason``.
MAX_ITERATIONS = 10


def run_tools(
    client,
    prompt,
    tools,
    *,
    system=None,
    model=None,
    effort=None,
    max_tokens=None,
    max_iterations=MAX_ITERATIONS,
    cache_system=False,
    messages=None,
):
    """Run the loop until Claude stops asking for tools.

    ``tools`` holds decorated functions, and may also hold a server tool's literal
    definition dict, which runs on Anthropic's side with no function to implement.

    The returned ``Reply`` carries the final message. Its ``usage`` covers every
    turn of the loop, not just the last one, because the counts are accumulated as
    the runner yields each message.
    """
    model = model or cfg.model()
    turns = messages if messages is not None else [{"role": "user", "content": prompt}]
    kwargs = {}
    system_arg = system_blocks(system, cache=cache_system)
    if system_arg is not None:
        kwargs["system"] = system_arg

    runner = client.beta.messages.tool_runner(
        model=model,
        max_tokens=max_tokens or cfg.MAX_TOKENS,
        thinking=cfg.THINKING,
        output_config={"effort": effort or cfg.effort()},
        messages=turns,
        tools=tools,
        max_iterations=max_iterations,
        **kwargs,
        **cfg.fallback_kwargs(model),
    )

    usage = Usage(model=model)
    message = None
    for message in runner:
        usage.add(message.usage)

    return Reply(
        message=message,
        usage=usage,
        request_id=getattr(message, "_request_id", None),
    )
