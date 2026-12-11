"""Load a stage's prompt from its file.

A prompt lives beside the stage that sends it, as <name>.prompt.md. The file is
the prompt, word for word, with two kinds of key in it.

A value the program fills in is written {{name}}:

    prompts.load(HERE, "product_name", text=opening)

A term the schema defines is written as a schema key, such as
{{bullets SectionStatement.kind}} or {{value ReadingNote.kind scope}}. terms.py
fills those in from neo4j/schema.json, so a prompt never holds its own copy of
a value list. The forms are listed at the top of terms.py.
"""
import re
from pathlib import Path

import terms


def load(stage_folder, name, **values):
    """The prompt text with each {{placeholder}} filled in."""
    # The schema keys are filled in first, so nothing in a value the program passes is read as a key.
    text = terms.render((Path(stage_folder) / f"{name}.prompt.md").read_text(encoding="utf-8").strip())
    wanted = set(re.findall(r"\{\{(\w+)\}\}", text))
    if wanted != set(values):
        raise ValueError(f"{name}.prompt.md takes {sorted(wanted)}, was given {sorted(values)}")
    # One pass, so a value that itself contains {{...}} is not filled in again.
    return re.sub(r"\{\{(\w+)\}\}", lambda m: str(values[m.group(1)]), text)
