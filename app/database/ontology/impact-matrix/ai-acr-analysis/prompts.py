"""Load a stage's prompt from its file.

A prompt lives beside the stage that sends it, as <name>.prompt.md. The file is
the prompt, word for word. A value the program fills in is written {{name}}.

    prompts.load(HERE, "product_name", text=opening)
"""
import re
from pathlib import Path


def load(stage_folder, name, **values):
    """The prompt text with each {{placeholder}} filled in."""
    text = (Path(stage_folder) / f"{name}.prompt.md").read_text(encoding="utf-8").strip()
    wanted = set(re.findall(r"\{\{(\w+)\}\}", text))
    if wanted != set(values):
        raise ValueError(f"{name}.prompt.md takes {sorted(wanted)}, was given {sorted(values)}")
    # One pass, so a value that itself contains {{...}} is not filled in again.
    return re.sub(r"\{\{(\w+)\}\}", lambda m: str(values[m.group(1)]), text)
