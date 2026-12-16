"""The schema's defined terms, for the code and for the prompts.

neo4j/schema.json is the one place a term is defined. A term is one value of a
property's `one_of` list, such as the EvaluationItem kind 'tool'. This module
is the one place the stages read those lists from.

    import terms
    terms.values("EvaluationItem.kind")              # the list, in the schema's order
    terms.value("Report.read_status", "parsing")     # 'parsing', or an error if the schema has no such value
    terms.render(text)                               # the text with its {{...}} keys filled in from the schema

A property is named by its owner and its name, joined by a dot. The owner is a
node label or a relationship type: "View.kind", "INCLUDES.selection".

What the model is told about a value is kept in the schema beside the list, in
the slot the ontology spec gives for user data:

    "kind": {
      "one_of": ["tool", "method"],
      "description": "...",                           for a reader of the schema
      "extensions": {"custom": {"prompt": {
        "values": {"tool": "...", "method": "..."}    for the model, one entry for each value
      }}}
    }

A property with no list keeps one text for the model in the same slot, as
{"prompt": {"text": "..."}}.

Two properties with the same list keep the text once. The second one points at
the first with {"same_as": "EvaluationItem.found_in"}.

The database refuses a description over 1,024 characters. A list too long to
describe in one description keeps the reader's text for each value in the same
slot, as {"value_descriptions": {"tool": "...", "method": "..."}}, and
described() reads it.

The schema also names the questions a review of an ACR asks, such as the browsers
and screen readers the report was tested with. They are listed once, at the top
of the schema, under extensions.custom.review_questions, each with the file of
the review matrix it comes from. A property says which
of them it answers in the same slot as its prompt text:

    "review_use": {"values": {"evaluator": ["author"]}}    the questions each value answers
    "review_use": {"questions": ["no_methods"]}            the questions the whole property answers

A value with no entry answers no review question. It is still recorded.

A list of product names can say what each name implies for another property,
again in the same slot. implied() reads it:

    "implies": {"property": "AssistiveTechnology.category", "values": {"JAWS": "screen_reader"}}

A list of names can also hold the wordings each name is recognised by in
printed text, so a function can find the name itself. recognised() reads it:

    "recognised_by": {"WCAG-EM": ["WCAG-EM", "Website Accessibility Conformance Evaluation Methodology"]}

A prompt file and a write function's docstring refer to a list with a key:

    {{list View.kind}}                  "page", "screen" or "document"
    {{values EvaluationItem.kind}}      one line for each value:  "tool": one named piece of software ...
    {{bullets SectionStatement.kind}}   one Markdown bullet for each value:  - `not_evaluated`: the criteria ...
    {{value ReadingNote.kind scope}}    scope, after checking the schema holds it
    {{review EvaluationItem.kind}}      the values a review question reads:  "evaluator", "method" and "tool"
    {{text Report.legal_disclaimer}}    what the model is told about a property that has no list

`values` and `bullets` follow the order of the prompt's own map, and `list`
and `review` follow the order of `one_of`. A key that names a property or a value the
schema does not hold raises an error when the text is rendered.
"""
import json
import re
from pathlib import Path
from typing import List, Optional, Union, get_args, get_origin

SCHEMA_FILE = Path(__file__).resolve().parent.parent / "neo4j" / "schema.json"
SCHEMA = json.loads(SCHEMA_FILE.read_text(encoding="utf-8"))
VERSION = SCHEMA["version"]
KEY = re.compile(r"\{\{(list|values|bullets|value|review|text) ([^{}]+?)\}\}")


class TermError(LookupError):
    """The code or a prompt names a property or a value the schema does not hold."""


def _property(path):
    """The schema's entry for one property, named 'Owner.property'."""
    owner, _, name = path.partition(".")
    held = SCHEMA["nodes"].get(owner) or SCHEMA["relationships"].get(owner)
    if not held or name not in held.get("properties", {}):
        raise TermError(f"Schema {VERSION} holds no property '{path}'.")
    return held["properties"][name]


def values(path):
    """The values the property is restricted to, in the schema's order."""
    held = _property(path).get("one_of")
    if not held:
        raise TermError(f"The property '{path}' has no one_of list in schema {VERSION}.")
    return list(held)


def value(path, name):
    """The value itself, after checking the schema holds it. For a value the code names."""
    if name not in values(path):
        raise TermError(f"'{name}' is not a value of '{path}' in schema {VERSION}. Its values are {', '.join(values(path))}.")
    return name


def texts(path):
    """What the model is told about each value of the property: {value: text}, in the prompt's order."""
    prompt = _property(path).get("extensions", {}).get("custom", {}).get("prompt", {})
    if "same_as" in prompt:
        if values(prompt["same_as"]) != values(path):
            raise TermError(f"'{path}' takes its prompt text from '{prompt['same_as']}', and the two lists differ.")
        return texts(prompt["same_as"])
    held = prompt.get("values")
    if not held:
        raise TermError(f"The property '{path}' has no prompt text for its values in schema {VERSION}.")
    if set(held) != set(values(path)):
        missing, extra = sorted(set(values(path)) - set(held)), sorted(set(held) - set(values(path)))
        raise TermError(f"The prompt text of '{path}' does not match its one_of list. Without text: {missing}. Not in the list: {extra}.")
    return dict(held)


def text(path):
    """What the model is told about a property that has no list."""
    held = _property(path).get("extensions", {}).get("custom", {}).get("prompt", {}).get("text")
    if not held:
        raise TermError(f"The property '{path}' has no prompt text in schema {VERSION}.")
    return held


def described(path):
    """What a reader of the schema is told about each value, for a property that keeps it apart from its description: {value: text}."""
    held = _property(path).get("extensions", {}).get("custom", {}).get("value_descriptions")
    if not held:
        raise TermError(f"The property '{path}' keeps no description of its values apart from its own in schema {VERSION}.")
    if list(held) != values(path):
        raise TermError(f"The value descriptions of '{path}' do not match its one_of list, value for value and in its order.")
    return dict(held)


def questions():
    """The questions a review of an ACR asks, as the schema names them: {id: {'source': ..., 'asks': ...}}."""
    return dict(SCHEMA.get("extensions", {}).get("custom", {}).get("review_questions", {}))


def report_counts():
    """The counts a reader's page prints for a report, in the schema's order: [{'id', 'group', 'counted', 'label', 'definition'}].

    The label and the definition are written for a person who reads the page and has not read the schema.
    """
    return [dict(entry) for entry in SCHEMA.get("extensions", {}).get("custom", {}).get("report_counts", [])]


def report_count_groups():
    """The headings the counts are printed under, in the schema's order: {id: {'label', 'definition'}}."""
    return dict(SCHEMA.get("extensions", {}).get("custom", {}).get("report_count_groups", {}))


def _custom(name, empty):
    return SCHEMA.get("extensions", {}).get("custom", {}).get(name, empty)


def report_row_marks():
    """The marks a reader's page puts on a criteria row that gives no level, in the schema's order: {id: {'label', 'definition'}}.

    A mark that stands for one of the report counts takes that count's definition, so the two cannot differ.
    """
    counts = {entry["id"]: entry for entry in report_counts()}
    marks = {}
    for entry in _custom("report_row_marks", []):
        if "count" in entry and entry["count"] not in counts:
            raise TermError(f"The row mark '{entry['id']}' names the count '{entry['count']}', which schema {VERSION} does not hold.")
        marks[entry["id"]] = {"label": entry["label"], "definition": counts[entry["count"]]["definition"] if "count" in entry else entry["definition"]}
    return marks


def report_labels(kind):
    """The words a reader's page uses for the values of one kind of schema list: {value: {'label', 'definition'}}.

    The kinds are 'basis', 'fit' and 'statement_kind'.
    """
    held = _custom("report_labels", {})
    if kind not in held:
        raise TermError(f"Schema {VERSION} holds no reader's labels for '{kind}'.")
    return {name: dict(entry) for name, entry in held[kind].items()}


def report_glossary():
    """The terms a reader's page defines, by group, in the schema's order: [{'id', 'label', 'entries': [{'term', 'definition'}]}]."""
    return [dict(group, entries=[dict(entry) for entry in group["entries"]]) for group in _custom("report_glossary", [])]


def review_use(path):
    """The review questions the property answers: {value: [question ids]} for a property with a list,
    and {None: [question ids]} for a property that answers them whatever its value. Empty when it answers none."""
    held = _property(path).get("extensions", {}).get("custom", {}).get("review_use") or {}
    use = dict(held.get("values", {}))
    if held.get("questions"):
        use[None] = list(held["questions"])
    named = sorted({q for asked in use.values() for q in asked} - set(questions()))
    if named:
        raise TermError(f"'{path}' answers review questions schema {VERSION} does not name: {named}.")
    outside = sorted(set(use) - {None} - set(_property(path).get("one_of") or []))
    if outside:
        raise TermError(f"The review use of '{path}' names values its list does not hold: {outside}.")
    return use


def reviewed(path):
    """The values of the property that answer a review question, in the schema's order."""
    use = review_use(path)
    return [name for name in values(path) if None in use or name in use]


def implied(path):
    """What each value of the property implies for another property: (the other property, {value: its value}).

    The implied value is one value, or a list of values when the other property holds a list.
    """
    held = _property(path).get("extensions", {}).get("custom", {}).get("implies")
    if not held:
        raise TermError(f"The property '{path}' implies no other property in schema {VERSION}.")
    if list(held["values"]) != values(path):
        raise TermError(f"What '{path}' implies does not match its one_of list, value for value and in its order.")
    given = [v for value in held["values"].values() for v in (value if isinstance(value, list) else [value])]
    outside = sorted(set(given) - set(values(held["property"])))
    if outside:
        raise TermError(f"'{path}' implies values '{held['property']}' does not hold: {outside}.")
    return held["property"], dict(held["values"])


def setting(path, name):
    """One number or word the schema keeps beside a property for the code, under extensions.custom."""
    held = _property(path).get("extensions", {}).get("custom", {})
    if name not in held:
        raise TermError(f"The property '{path}' keeps no '{name}' in schema {VERSION}.")
    return held[name]


def recognised(path):
    """The wordings each value of the property is recognised by in printed text: {value: [wordings]}."""
    held = _property(path).get("extensions", {}).get("custom", {}).get("recognised_by")
    if not held:
        raise TermError(f"The property '{path}' holds no wordings to recognise its values by in schema {VERSION}.")
    if list(held) != values(path):
        raise TermError(f"The wordings of '{path}' do not match its one_of list, value for value and in its order.")
    return {name: list(wordings) for name, wordings in held.items()}


def _phrase(names, last="or"):
    quoted = [f'"{name}"' for name in names]
    return quoted[0] if len(quoted) == 1 else ", ".join(quoted[:-1]) + f" {last} " + quoted[-1]


def listed(path):
    """The values as one phrase: "a", "b" or "c"."""
    return _phrase(values(path))


def _filled(form, argument):
    """The lines one key stands for."""
    if form == "list":
        return [listed(argument.strip())]
    if form == "text":
        return [text(argument.strip())]
    if form == "review":
        held = reviewed(argument.strip())
        if not held:
            raise TermError(f"No value of '{argument.strip()}' answers a review question in schema {VERSION}.")
        return [_phrase(held, "and")]
    if form == "values":
        return [f'"{name}": {text}' for name, text in texts(argument.strip()).items()]
    if form == "bullets":
        return [f"- `{name}`: {text}" for name, text in texts(argument.strip()).items()]
    path, _, name = argument.strip().partition(" ")
    return [value(path, name.strip())]


def render(text):
    """The text with each {{list ...}}, {{values ...}}, {{bullets ...}}, {{value ...}}, {{review ...}} and {{text ...}} key filled in from the schema.

    A key that stands alone on its line gives one line for each value, each
    with the indentation the key had.
    """
    def fill(match):
        lines = _filled(match.group(1), match.group(2))
        before = text[text.rfind("\n", 0, match.start()) + 1:match.start()]
        indent = before if not before.strip() else ""
        return ("\n" + indent).join(lines)
    return KEY.sub(fill, text or "")


def keys(text):
    """Every schema key the text holds, as (form, argument) pairs."""
    return [(form, argument.strip()) for form, argument in KEY.findall(text or "")]


def choice(path):
    """The type of a function argument that takes one value of the property.

    The argument stays a string, so a value outside the list still reaches the
    function, which refuses it in a sentence the model reads and the run logs.
    The list is added to the tool definition, so the model is shown it.
    """
    from typing import Annotated

    from pydantic import Field
    return Annotated[str, Field(json_schema_extra={"enum": values(path)})]


def _typed(held, new):
    """The annotation with str replaced by the new type: str, Optional[str] and Optional[List[str]]."""
    if held is str:
        return new
    if get_origin(held) is Union:
        return Optional[_typed(next(a for a in get_args(held) if a is not type(None)), new)]
    if get_origin(held) in (list, List):
        return List[_typed(get_args(held)[0], new)]
    raise TermError(f"Cannot put a schema list on an argument of type {held}.")


def from_schema(**arguments):
    """Decorate a write function whose docstring or arguments use the schema.

        @terms.from_schema(kind="View.kind")
        def record_view(db, report_id, printed_text: str, kind: Optional[str] = None) -> str:
            '''...
            Args:
                kind: What the document says the entry is. One of:
                    {{values View.kind}}
            '''

    The docstring's keys are filled in, and each named argument is given the
    property's list. The model is told about a function only through its
    docstring and its argument types, so both come from the schema this way.
    """
    def apply(function):
        function.__doc__ = render(function.__doc__)
        for name, path in arguments.items():
            function.__annotations__[name] = _typed(function.__annotations__[name], choice(path))
        return function
    return apply
