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

The runner does not stream unless ``stream=True`` is passed. Without it the token
ceiling is the smaller one in ``config.py``. With it the ceiling is the streaming
one, and ``run_tools_eagerly=True`` runs each call as soon as the model finishes
writing it. A turn that stops on ``max_tokens`` ends the loop and the SDK runs
none of the calls still waiting, so an eager run keeps the calls made before the
cut and a run that waits loses the whole turn. Either way the tools leave
``eager_input_streaming`` off, so each call's input arrives whole.
"""
import time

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
    cache_conversation=False,
    messages=None,
    stream=False,
    run_tools_eagerly=False,
):
    """Run the loop until Claude stops asking for tools.

    ``tools`` holds decorated functions, and may also hold a server tool's literal
    definition dict, which runs on Anthropic's side with no function to implement.

    A call can end in an error result three ways: it names a function the model was
    not given, its input does not fit the function, or the function raises. The SDK
    sends the model the error and the loop carries on, so nothing here raises for
    it. ``Reply.tool_errors`` lists each one with its turn, the name and input the
    model sent, and the error text.

    The returned ``Reply`` carries the final message. Its ``usage`` covers every
    turn of the loop, not just the last one, because the counts are accumulated as
    the runner yields each message. Its ``turns`` lists each turn on its own: the
    seconds from sending the request to holding the whole message, the token
    counts, the stop reason and how many tool calls the message holds. With
    ``run_tools_eagerly`` those seconds include the functions that ran while the
    turn streamed.

    ``cache_conversation`` caches the conversation as it grows. Each request
    carries the whole loop so far, and without this every turn pays the full input
    rate for it again. With it the API marks the last block of each request, so a
    turn reads the earlier turns from the cache and writes only what the last turn
    added. It is separate from ``cache_system``, which marks the system prompt.

    ``stream`` streams each turn, which lifts the default ceiling to the streaming
    one. ``run_tools_eagerly`` needs ``stream`` and runs each function as its call
    finishes streaming, before the turn ends.
    """
    model = model or cfg.model()
    turns = messages if messages is not None else [{"role": "user", "content": prompt}]
    kwargs = {}
    system_arg = system_blocks(system, cache=cache_system)
    if system_arg is not None:
        kwargs["system"] = system_arg
    if cache_conversation:
        kwargs["cache_control"] = {"type": "ephemeral"}

    runner = client.beta.messages.tool_runner(
        model=model,
        max_tokens=max_tokens or (cfg.MAX_TOKENS_STREAMING if stream else cfg.MAX_TOKENS),
        thinking=cfg.THINKING,
        output_config={"effort": effort or cfg.effort()},
        messages=turns,
        tools=tools,
        max_iterations=max_iterations,
        stream=stream,
        run_tools_eagerly=run_tools_eagerly,
        **kwargs,
        **cfg.fallback_kwargs(model),
    )

    usage = Usage(model=model)
    message = None
    turn_records = []
    tool_errors = []
    started = time.perf_counter()
    for item in runner:
        # A streaming runner yields each turn as a stream. Reading it to its final
        # message is what lets an eager run call the functions.
        message = item.get_final_message() if stream else item
        usage.add(message.usage)
        now = time.perf_counter()
        turn_records.append({
            "seconds": round(now - started, 3),
            "stop_reason": message.stop_reason,
            "tool_calls": sum(1 for block in message.content if block.type == "tool_use"),
            **Usage.of(model, message.usage).counts(),
        })
        started = now
        if message.stop_reason == "tool_use":
            # The results the runner will send back for this turn. The call is cached, so the runner reuses them and
            # no function runs twice. A turn cut on max_tokens is left alone: the runner runs none of its waiting calls.
            asked = {block.id: block for block in message.content if block.type == "tool_use"}
            results = runner.generate_tool_call_response()
            for result in (results or {}).get("content", []):
                if result.get("type") == "tool_result" and result.get("is_error"):
                    block = asked.get(result.get("tool_use_id"))
                    content = result.get("content")
                    tool_errors.append({
                        "turn": len(turn_records),
                        "name": block.name if block else None,
                        "input": block.input if block else None,
                        "error": content if isinstance(content, str) else "".join(
                            part.get("text", "") for part in content or [] if isinstance(part, dict)),
                    })

    return Reply(
        message=message,
        usage=usage,
        request_id=getattr(message, "_request_id", None),
        turns=turn_records,
        tool_errors=tool_errors,
    )
