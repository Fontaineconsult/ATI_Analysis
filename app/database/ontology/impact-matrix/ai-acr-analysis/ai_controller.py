"""The one place the stages reach a model.

A stage calls the functions here and nothing else. It does not know which
controller answers. To slot in a different controller, replace the bodies of
these functions and leave the stages alone.

For now the controller is the project's app/claude_controller package.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[5]  # the project root, which holds app/


def structured(prompt, schema, system=None):
    """Ask one question and return the answer as a dict that fits the JSON Schema."""
    if str(ROOT) not in sys.path:
        sys.path.insert(0, str(ROOT))
    from app.claude_controller import MODEL_HAIKU, claude

    reply = claude.structured(prompt, schema, system=system, model=MODEL_HAIKU, effort="low")
    return reply.data


def run_functions(prompt, functions, system=None, max_turns=10):
    """Let the model call plain Python functions until it stops.

    Returns {'said': what it says at the end, 'stop_reason': why it stopped, 'model': which model answered,
    'usage': the token counts of the whole loop, 'turns': one dict per turn with its seconds and token counts,
    'errors': one dict per call that ended in an error, with its turn, the name and input sent, and the error}.

    A call ends in an error when it names a function not in the list, when its input does not fit the function, or
    when the function raises. The model is sent the error and the loop carries on. Nothing is raised here for it.

    Each function has type hints and a docstring with an Args section. That is
    all the model is told about it.

    Each turn is streamed, and a function runs as soon as the model finishes
    writing its call. A turn cut on the output cap therefore keeps the calls made
    before the cut. The stop reason is then 'max_tokens'.

    The system prompt and the conversation are both cached. A turn reads the
    earlier turns from the cache and writes only what the turn before it added.
    """
    if str(ROOT) not in sys.path:
        sys.path.insert(0, str(ROOT))
    from app.claude_controller import MODEL_SONNET, claude, tool
    reply = claude.run_tools(prompt, [tool(function) for function in functions], system=system,
                             model=MODEL_SONNET, effort="medium", max_iterations=max_turns, cache_system=True,
                             cache_conversation=True, stream=True, run_tools_eagerly=True)
    return {"said": reply.text, "stop_reason": reply.stop_reason, "model": reply.model,
            "usage": reply.usage.counts(), "turns": reply.turns, "errors": reply.tool_errors or []}
