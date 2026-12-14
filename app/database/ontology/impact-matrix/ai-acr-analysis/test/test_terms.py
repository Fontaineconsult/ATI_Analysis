"""Check that neo4j/schema.json is the one place a term is defined.

    pytest test_terms.py
    python test_terms.py

Needs no model and no graph file. It reads the schema, the prompt files and the
program files, and fails when:

- a value has no prompt text, or prompt text names a value the list does not hold;
- a key in a prompt file or in a write function's docstring does not resolve;
- a write function's docstring still holds an unfilled key;
- an argument that takes a schema value does not carry the schema's list in its tool definition;
- a file the stages run holds its own copy of one of the schema's lists;
- a description is longer than the database accepts;
- a property answers a review question the schema does not name, or the schema names one the review matrix does not hold.

The copy check covers this folder and neo4j/acr_graph.py, which the stages
write through. It does not cover neo4j/build_stub.py, which builds the catalog
and holds the catalog's own data, or the older readers beside it.
"""
import importlib.util
import inspect
import re
import sys
from pathlib import Path

CORE = Path(__file__).resolve().parent.parent
GRAPH = CORE.parent / "neo4j"
for folder in (CORE, CORE / "01_extract", CORE / "02_expand"):
    if str(folder) not in sys.path:
        sys.path.insert(0, str(folder))

import terms  # noqa: E402

# A copy of a list is at least COPY_SIZE of its values, and at least half of them, quoted within COPY_WINDOW lines.
# A few values of a long list are a selection, such as the three kinds of deviation a query filters on.
# A value passed to terms.value is checked against the schema where it stands, so it is not a copy.
COPY_SIZE = 3
COPY_WINDOW = 4   # lines
# Files that may hold several values of one list: the schema's reader, and this test.
NOT_SCANNED = {CORE / "terms.py", Path(__file__).resolve()}


def _properties():
    """Every property of the schema with a one_of list, as 'Owner.property'."""
    for group in ("nodes", "relationships"):
        for owner, held in terms.SCHEMA[group].items():
            for name, prop in held.get("properties", {}).items():
                if prop.get("one_of"):
                    yield f"{owner}.{name}", prop


def _load(folder, module):
    spec = importlib.util.spec_from_file_location(f"checked_{module}", CORE / folder / f"{module}.py")
    loaded = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(loaded)
    return loaded


def test_prompt_text_matches_its_list():
    """Each value of a list with prompt text has an entry, and no entry names a value outside the list."""
    with_text = [path for path, prop in _properties() if prop.get("extensions", {}).get("custom", {}).get("prompt")]
    assert with_text, "no property of the schema holds prompt text"
    for path in with_text:
        assert set(terms.texts(path)) == set(terms.values(path))


def test_value_descriptions_match_their_list():
    """Where the reader's text for each value is kept apart from the description, it has one entry for each value, in the list's order."""
    apart = [path for path, prop in _properties() if "value_descriptions" in prop.get("extensions", {}).get("custom", {})]
    for path in apart:
        assert list(terms.described(path)) == terms.values(path)


def test_keys_in_prompt_files_resolve():
    """Every schema key in a prompt file is filled in without an error."""
    prompt_files = sorted(CORE.glob("*/*.prompt.md"))
    assert prompt_files
    for path in prompt_files:
        rendered = terms.render(path.read_text(encoding="utf-8"))
        assert not terms.keys(rendered), f"{path.name} holds a key that renders to another key"


def test_keys_in_docstrings_resolve():
    """Every schema key in a write function's docstring was filled in when the function was defined."""
    writes = _load("01_extract", "writes")
    source = (CORE / "01_extract" / "writes.py").read_text(encoding="utf-8")
    assert terms.keys(source), "writes.py refers to no schema list"
    for function in writes.FUNCTIONS:
        assert "{{" not in (function.__doc__ or ""), f"{function.__name__} has an unfilled key. Decorate it with terms.from_schema."


def test_arguments_carry_the_schema_list():
    """An argument whose docstring line was filled from a list is typed with that list, so the tool definition holds it."""
    writes = _load("01_extract", "writes")
    source = (CORE / "01_extract" / "writes.py").read_text(encoding="utf-8")
    for function in writes.FUNCTIONS:
        body = source[source.index(f"def {function.__name__}("):]
        docstring = body[:body.index('"""', body.index('"""') + 3)]
        # An Args line is 'name: text'. A key on that line, or on the indented lines under it, belongs to that argument.
        argument = None
        for line in docstring.splitlines():
            named = re.match(r"\s{8}(\w+): ", line)
            argument = named.group(1) if named else argument
            for form, path in terms.keys(line):
                if form == "value" or argument is None:
                    continue
                annotation = repr(inspect.signature(function).parameters[argument].annotation)
                assert "enum" in annotation, f"{function.__name__}({argument}) is described from {path} and is not typed with it"


def test_descriptions_fit_the_database():
    """The database refuses an ontology document with a description over 1,024 characters, so the stub cannot be built from one."""
    limit = 1024
    held = []   # the model's own description is not held to the limit: the database takes it at 2,111 characters
    for group in ("nodes", "relationships"):
        for owner, entry in terms.SCHEMA[group].items():
            held.append((owner, entry))
            held += [(f"{owner}.{name}", prop) for name, prop in entry.get("properties", {}).items()]
    long = [f"{name}: {len(entry['description'])} characters" for name, entry in held if len(entry.get("description", "")) > limit]
    assert not long, f"Descriptions over {limit} characters:\n" + "\n".join(long)


def test_review_questions_are_the_review_matrix_s_own():
    """Each review question the schema names is a report check or a qualification of review-matrix.js, or a flag of apply_rules.js, and each use names one of them."""
    asked = terms.questions()
    assert asked, "the schema names no review question"
    matrix = (CORE.parent / "review-matrix.js").read_text(encoding="utf-8")
    checks = set(re.findall(r"\{ id: '(\w+)', scope: '(?:document|remarks)'", matrix))
    block = matrix[matrix.index("const ACR_QUALIFICATIONS = {"):]
    qualifications = set(re.findall(r"^  (\w+): \{", block[:block.index("\n};")], re.M))
    # The flags of vpat-analysis/apply_rules.js are named by the report field each one reads.
    rules = (CORE.parent / "vpat-analysis" / "apply_rules.js").read_text(encoding="utf-8")
    held = {"ACR_CHECKS": checks, "ACR_QUALIFICATIONS": qualifications, "apply_rules": set(re.findall(r"\brep\.(\w+)", rules))}
    assert all(held.values()), "review-matrix.js or apply_rules.js no longer holds its checks in the form this test reads"
    for name, question in asked.items():
        assert name in held[question["source"]], f"review question '{name}' is not in {question['source']} of review-matrix.js"
    used = set()
    for path, _ in _all_properties():
        for answered in terms.review_use(path).values():
            used.update(answered)
    assert used <= set(asked)


def test_implied_values_match_their_lists():
    """Where a list of names implies another property, it has one entry for each name, and each entry is a value of that property."""
    implying = [path for path, prop in _all_properties() if "implies" in prop.get("extensions", {}).get("custom", {})]
    assert implying, "no property of the schema implies another"
    for path in implying:
        other, held = terms.implied(path)
        given = {v for value in held.values() for v in (value if isinstance(value, list) else [value])}
        assert given <= set(terms.values(other))


def test_recognised_wordings_match_their_lists():
    """Where a list of names holds the wordings each is recognised by, it has an entry for each name, in the list's order."""
    recognising = [path for path, prop in _all_properties() if "recognised_by" in prop.get("extensions", {}).get("custom", {})]
    assert recognising, "no property of the schema holds wordings to recognise its values by"
    for path in recognising:
        held = terms.recognised(path)
        assert all(wordings for name, wordings in held.items() if name != "other"), f"a value of {path} has no wording"


def _all_properties():
    """Every property of the schema, as 'Owner.property'."""
    for group in ("nodes", "relationships"):
        for owner, held in terms.SCHEMA[group].items():
            for name, prop in held.get("properties", {}).items():
                yield f"{owner}.{name}", prop


def test_no_file_holds_a_copy_of_a_list():
    """No program file, query or prompt holds several values of one list as its own text."""
    lists = {path: [v for v in prop["one_of"]] for path, prop in _properties() if len(prop["one_of"]) >= COPY_SIZE}
    files = [p for pattern in ("*.py", "*/*.py", "*/*.cypher", "*/*.prompt.md", "*.md", "*/*.md") for p in CORE.glob(pattern)]
    files.append(GRAPH / "acr_graph.py")
    found = []
    for path in sorted(set(files) - NOT_SCANNED):
        lines = path.read_text(encoding="utf-8").splitlines()
        quoted = [set() if "terms.value(" in line else set(re.findall(r"[\"'`]([^\"'`\n]{1,40})[\"'`]", line)) for line in lines]
        for at in range(len(lines)):
            near = set().union(*quoted[at:at + COPY_WINDOW])
            for name, held in lists.items():
                copied = [v for v in held if v in near]
                if len(copied) >= COPY_SIZE and 2 * len(copied) >= len(held) and any(v in quoted[at] for v in copied):
                    found.append(f"{path.relative_to(CORE.parent)}:{at + 1} holds {copied} of {name}")
                    break
    assert not found, "A list is copied outside the schema:\n" + "\n".join(dict.fromkeys(found))


if __name__ == "__main__":
    failed = 0
    for name, check in sorted(globals().items()):
        if name.startswith("test_"):
            try:
                check()
                print(f"ok      {name}")
            except Exception as error:   # a script run reports every check, where pytest would stop at the first
                failed += 1
                print(f"FAILED  {name}\n        {error}")
    sys.exit(1 if failed else 0)
