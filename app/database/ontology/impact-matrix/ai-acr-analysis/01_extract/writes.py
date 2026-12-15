"""The write functions of stage 01. Each one does one action with fixed Cypher.

Every function takes the graph file and the report id first, then the values
the document prints. The model is given the functions without those first two
arguments, so it can only write to the report it is reading.

One call writes one thing: one front page field, one standards row, one
heading, one reported result. A function returns a sentence saying what it
wrote, or why it wrote nothing. The model reads that sentence.

A function never takes Cypher, a label or a property name from the model. The
statements are the constants in this file.

The graph holds a catalog of every criterion any VPAT template asks for. A row
is looked up in the whole catalog, never only in the template the document
names, so a criterion from another standard is recorded against the real
criterion. finish_reading then marks each claim with its standing against the
template the document names.
"""
import re
import sys
from pathlib import Path
from typing import List, Optional

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "neo4j"))

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from acr_graph import run  # noqa: E402
import decisions  # noqa: E402
import terms  # noqa: E402

STAGE = "01_extract"
NOT_EVALUATED = "not evaluated"

# Every defined term comes from the schema, through terms. A value this file names is checked against the
# schema when the file is loaded, so a value the schema drops or renames stops the stage before it runs.
PARSING = terms.value("Report.read_status", "parsing")
PARSED = terms.value("Report.read_status", "parsed")
PARSED_WITH_GAPS = terms.value("Report.read_status", "parsed_with_gaps")
NOT_AN_ACR = terms.value("Report.read_status", "not_an_acr")
STANDING = "HAS_REPORTED_RESULT.standing"
UNSET = terms.value(STANDING, "no_template_declared")   # a claim's standing until finish_reading measures it
IN_TEMPLATE = terms.value(STANDING, "in_declared_template")
OUTSIDE_TEMPLATE = terms.value(STANDING, "outside_declared_template")
IN_CATEGORY = terms.value("HAS_REPORTED_RESULT.placement", "in_category")
OUT_OF_CATEGORY = terms.value("HAS_REPORTED_RESULT.placement", "out_of_category")
RESPONSE_ROW = terms.value("INCLUDES_CRITERION.row_kind", "response")
PROGRAM = terms.value("Decision.made_by", "program")
MODEL = terms.value("Decision.made_by", "model")
OMISSION_KINDS = terms.values("Omission.kind")
# The check that text passed as printed is in the document: the length of the runs it looks for, in letters and digits,
# and how often one value is refused before it is let through and noted.
PRINTED_RUN = terms.setting("Omission.kind", "printed_check")["shortest_run"]
PRINTED_REFUSALS = terms.setting("Omission.kind", "printed_check")["refusals"]
# The parts a reader declared unrecorded and was sent back to record, for each report, and the most that are sent back.
# A part is held as said until it is declared a second time. FINISH_ASKED holds the reports whose finish was held for them.
ASKED_AGAIN = {}
FINISH_ASKED = set()
ASK_AGAIN_MOST = terms.setting("Omission.kind", "ask_again_most")
# The arguments that hold the reader's own words. Every other argument whose name ends in _text holds printed text.
OWN_WORDS = ("what_text", "why_text")
NOT_IN_DOCUMENT = terms.value("Omission.kind", "text_not_in_document")
GAP_KINDS = terms.setting("Omission.kind", "gap_kinds")       # the kinds that leave a gap in the reading
MODEL_KINDS = terms.setting("Omission.kind", "model_kinds")   # the kinds the model may declare
ROWS_UNACCOUNTED = terms.value("Omission.kind", "rows_unaccounted")
MAX_REFUSALS = terms.setting("Report.finish_refusals", "maximum")   # how often finish_reading is refused over rows not recorded
# A criterion number at the start of a line, and what follows it on the line.
ROW_NUMBER = re.compile(r"^\s*(\d{1,3}(?:\.\d{1,2}){1,5})(?=\s|$)\s*(.*)$")
# A number joined to a second number, as in the "Also applies to" line "11.1.2.1.2.1 and 11.1.2.1.2.2 (Closed Software)".
JOINED_NUMBER = re.compile(r"^(and|or|&)\s+\d", re.I)
OTHER_NOTE = terms.value("ReadingNote.kind", "other")
EVALUATION_METHODS = terms.value("EvaluationItem.found_in", "evaluation_methods")
TESTED_WITH = terms.value("TestConfiguration.relation", "tested_with")
LISTED = terms.value("TestConfiguration.relation", "listed")
EDITION_FORMS = terms.values("Report.edition_printed_as")
IN_A_SENTENCE = terms.value("Report.edition_printed_as", "sentence")
RELATIONS = terms.values("TestConfiguration.relation")
# How a printed term that is not one of the template's relates to the template's five.
VARIANT = terms.value("ConformanceTerm.family", "variant")
LEGACY = terms.value("ConformanceTerm.family", "legacy")
VENDOR_OWN = terms.value("ConformanceTerm.family", "vendor_own")
# How a printed level was read as one of the template's five. Every claim points at a template level.
EXACT = terms.value("CLAIMS_CONFORMANCE.fit", "exact")
WORDING = terms.value("CLAIMS_CONFORMANCE.fit", "wording")
LEGACY_FIT = terms.value("CLAIMS_CONFORMANCE.fit", "legacy")
BY_READER = terms.value("CLAIMS_CONFORMANCE.fit", "reader")
# What the reader passes for text that states no level.
NO_FIT = terms.setting("CLAIMS_CONFORMANCE.fit", "no_fit")
# The wordings the code reads without asking: {fit: {the wording's letters: the template level}}.
READ_AS = {fit: {re.sub(r"[^a-z]", "", printed.lower()): level for printed, level in wordings.items()}
           for fit, wordings in terms.setting("CLAIMS_CONFORMANCE.fit", "read_as").items()}
# The template's components by the letters of their names, for a cell that answers for each one.
COMPONENT_IDS = {re.sub(r"[^a-z]", "", name.lower()): held
                 for name, held in zip(terms.values("Component.name"), terms.values("Component.id"))}
# What can stand between the answers of one cell, and the most words a component label has.
SEPARATORS = " \t\r\n;,/|"
LABEL_WORDS = 4
REPORT = f"MATCH (r:Report {{id: $p.report_id, read_status: '{PARSING}'}}) "

# The value lists of the schema. The database does not enforce them, so the functions do.
ITEM_KINDS = terms.values("EvaluationItem.kind")
FOUND_IN = terms.values("EvaluationItem.found_in")
PART_NAMES = {label: terms.values(f"{label}.name") for label in ("Environment", "UserAgent", "AssistiveTechnology")}
METHOD = terms.value("EvaluationItem.kind", "method")
METHODOLOGY = terms.value("EvaluationItem.kind", "methodology")
OTHER_METHODOLOGY = terms.value("EvaluationItem.methodology_name", "other")
PUBLISHED_METHODOLOGIES = [name for name in terms.values("EvaluationItem.methodology_name") if name != OTHER_METHODOLOGY]
SOURCE_KINDS = terms.values("EvaluationItem.methodology_source_kind")
STAGES = terms.values("EvaluationItem.methodology_stages")
STAGES_OF = terms.implied("EvaluationItem.methodology_name")[1]   # the stages each published methodology governs
STAGES_NEEDED = terms.setting("EvaluationItem.methodology_stages", "minimum_for_other")
WEB_ADDRESS = terms.value("EvaluationItem.methodology_source_kind", "web_address")
A_WEB_ADDRESS = re.compile(r"(https?://|www\.)\S+|\b[\w-]+(\.[\w-]+)+/\S*", re.I)
# The wordings a published methodology is recognised by in printed text, each as a pattern that matches it as whole words.
METHODOLOGY_WORDINGS = {name: [re.compile(r"(?<![A-Za-z0-9])" + r"[\s-]+".join(map(re.escape, re.split(r"[\s-]+", wording))) + r"(?![A-Za-z0-9])", re.I)
                               for wording in wordings]
                        for name, wordings in terms.recognised("EvaluationItem.methodology_name").items()}
EVALUATOR = terms.value("EvaluationItem.kind", "evaluator")
THIRD_PARTY = terms.value("Report.authorship", "third_party")
VENDOR_STAFF = terms.value("Report.authorship", "vendor_staff")
NOT_NAMED = terms.value("Report.authorship", "not_named")
# Words in a company name that do not tell one company from another.
COMPANY_WORDS = {"inc", "incorporated", "llc", "ltd", "limited", "corp", "corporation", "company", "co", "plc", "gmbh", "sa", "ag", "the"}
# An evaluator the document describes without a name, as the vendor's own people.
OWN_TEAM = re.compile(r"\b(in-house|internal|our (own )?(team|staff|engineers|developers|testers))\b", re.I)
METHOD_TYPES = terms.values("EvaluationItem.method_type")
AT_CATEGORIES = terms.values("AssistiveTechnology.category")
# What a product's name on the schema's list settles about it: the category of an assistive technology, the kind of a user agent.
PART_IMPLIES = {"assistive technology": ("category", terms.implied("AssistiveTechnology.name")[1]),
                "user agent": ("kind", terms.implied("UserAgent.name")[1])}
DEVIATION_KINDS = terms.values("Deviation.kind")
PRODUCT_KINDS = terms.values("DigitalProduct.kind")
VIEW_KINDS = terms.values("View.kind")
NOTE_KINDS = terms.values("ReadingNote.kind")
SELECTIONS = terms.values("INCLUDES.selection")
REASONS = terms.values("INCLUDES.reasons")

# ---- statements -----------------------------------------------------------

SET_REPORT_TEXT = REPORT + "SET r += $p.props RETURN count(r) AS n"
SET_REPORT_DATE = REPORT + "SET r.report_date = date($p.iso_date) RETURN count(r) AS n"
ADD_LABEL = REPORT + """
    SET r.labels_found = CASE WHEN $p.label IN coalesce(r.labels_found, []) THEN r.labels_found
                              ELSE coalesce(r.labels_found, []) + [$p.label] END
    RETURN count(r) AS n"""
SET_VENDOR = REPORT + "MATCH (r)-[:ISSUED_BY]->(v:ProductOwner) SET v.name = $p.name RETURN count(v) AS n"
SET_PRODUCT_DESCRIPTION = REPORT + "MATCH (r)-[:DESCRIBES]->(d:ProductName) SET d.description = $p.text RETURN count(d) AS n"

# Evaluation methods
METHODS = REPORT + """
    MERGE (m:EvaluationMethods {id: $p.report_id + ':evaluation-methods'})
    MERGE (r)-[:DISCLOSES]->(m) """
SET_EVALUATION_METHODS = METHODS + "SET m += $p.props RETURN count(m) AS n"
FIND_ITEM = REPORT + """
    MATCH (r)-[:DISCLOSES]->(:EvaluationMethods)-[:HAS_ITEM]->(i:EvaluationItem {kind: $p.kind})
    WHERE toLower(i.printed_text) = toLower($p.printed_text) RETURN i.id AS id"""
ADD_ITEM = METHODS + """
    WITH m, COUNT { (m)-[:HAS_ITEM]->(:EvaluationItem) } AS held
    CREATE (m)-[:HAS_ITEM]->(i:EvaluationItem {id: $p.report_id + '|evaluation-item|' + toString(held + 1), position: held + 1})
    SET i += $p.props RETURN i.position AS n"""
FIND_CONFIGURATION = REPORT + """
    MATCH (r)-[:DISCLOSES]->(:EvaluationMethods)-[:TESTED_IN]->(c:TestConfiguration)
    WHERE toLower(c.printed_text) = toLower($p.printed_text) AND coalesce(c.group_text, '') = $p.group_text RETURN c.id AS id"""
ADD_CONFIGURATION = METHODS + """
    WITH m, COUNT { (m)-[:TESTED_IN]->(:TestConfiguration) } AS held
    CREATE (m)-[:TESTED_IN]->(c:TestConfiguration {id: $p.report_id + '|configuration|' + toString(held + 1), position: held + 1})
    SET c += $p.props RETURN c.id AS id"""
# One part of a configuration: (label, the relationship to it, the word in its id). A part is held once for a report.
PARTS = {"environment": ("Environment", "RUNS_ON", "environment"),
         "user agent": ("UserAgent", "USES_USER_AGENT", "user-agent"),
         "assistive technology": ("AssistiveTechnology", "USES_ASSISTIVE_TECHNOLOGY", "assistive-technology")}
FIND_PART = {part: f"""
    MATCH (x:{label}) WHERE x.id STARTS WITH $p.report_id + '|{slug}|'
    RETURN count(x) AS held, head([y IN collect(x) WHERE toLower(y.printed_text) = toLower($p.printed_text) | y.id]) AS id"""
             for part, (label, _, slug) in PARTS.items()}
ADD_PART = {part: f"""
    MATCH (c:TestConfiguration {{id: $p.configuration_id}})
    MERGE (x:{label} {{id: $p.id}}) ON CREATE SET x += $p.props
    MERGE (c)-[:{rel}]->(x) RETURN count(x) AS n"""
            for part, (label, rel, _) in PARTS.items()}

# The catalog
STANDARDS = """
    MATCH (s:Standard) OPTIONAL MATCH (:Template)-[l:LISTS_STANDARD]->(s)
    RETURN s.id AS id, s.name AS name, s.family AS family, s.version AS version, s.has_levels AS has_levels,
           collect(DISTINCT l.row_name) AS row_names
    ORDER BY id"""
CATEGORIES = """
    MATCH (k:ConformanceCategory) OPTIONAL MATCH (:Template)-[i:INCLUDES_CATEGORY]->(k)
    RETURN k.id AS id, k.name AS name, k.family AS family, k.level AS level, k.position AS position,
           collect(DISTINCT i.heading) AS headings
    ORDER BY position"""
EDITIONS = "MATCH (e:Template) RETURN e.id AS id, e.code AS code, e.name AS name, e.template_version AS version ORDER BY id"
TEMPLATE_TERMS = "MATCH (t:ConformanceTerm {in_template: true}) RETURN t.name AS name"
TEMPLATE_TEXTS = """
    MATCH (e:Template)-[i:INCLUDES_CRITERION]->(:Criterion {id: $p.criterion_id})
    RETURN e.id AS edition, e.template_version AS version, i.template_text AS text"""
TEMPLATE_ROWS = f"""
    MATCH (e:Template)-[i:INCLUDES_CRITERION]->(:Criterion {{id: $p.criterion_id}})
    WHERE i.row_kind <> '{RESPONSE_ROW}' AND i.instruction IS NOT NULL
    RETURN i.row_kind AS row_kind, i.instruction AS instruction, max(e.template_version) AS version ORDER BY version DESC"""
ANSWER_ROWS = f"MATCH (:Template)-[i:INCLUDES_CRITERION {{row_kind: '{RESPONSE_ROW}'}}]->(:Criterion {{id: $p.criterion_id}}) RETURN count(i) AS n"
INSTRUCTIONS = """MATCH (e:Template)-[i:INCLUDES_CRITERION]->(:Criterion) WHERE i.instruction IS NOT NULL
                  RETURN i.instruction AS instruction, max(e.template_version) AS version ORDER BY version DESC"""
FIND_CRITERIA = REPORT + """
    MATCH (k:ConformanceCategory)-[:HAS_CRITERION]->(c:Criterion {number: $p.number})
    OPTIONAL MATCH (c)-[:HAS_REPORTED_RESULT]->(x:ReportedResult)<-[:REPORTS]-(r)
    OPTIONAL MATCH (r)-[d:DECLARES_NOT_EVALUATED]->(c)
    RETURN c.id AS criterion_id, c.name AS name, k.id AS category_id, k.name AS category, k.family AS family,
           x.id AS result_id, d IS NOT NULL AS declared, coalesce(x.page, d.page) AS recorded_page"""

# Standards rows and headings
ADD_COVERS = REPORT + """
    MATCH (s:Standard {id: $p.standard_id})
    MERGE (r)-[c:COVERS]->(s) ON CREATE SET c.standing = $p.standing
    SET c += $p.props RETURN count(c) AS n"""
REPORT_LINES = REPORT + """
    RETURN r.edition_text AS edition, r.template_version_text AS version, COUNT { (r)-[:HAS_SECTION]->() } AS sections"""
FIND_SECTION = REPORT + """
    MATCH (r)-[:HAS_SECTION]->(s:PrintedSection {heading_text: $p.heading})
    OPTIONAL MATCH (s)-[:PRESENTS]->(k:ConformanceCategory)
    RETURN s.id AS id, s.position AS position, collect(k.id) AS categories ORDER BY position DESC"""
ADD_SECTION = REPORT + "CREATE (r)-[:HAS_SECTION]->(s:PrintedSection {id: $p.id}) SET s += $p.props RETURN count(s) AS n"
ADD_PRESENTS = """
    MATCH (s:PrintedSection {id: $p.id}), (k:ConformanceCategory) WHERE k.id IN $p.categories
    MERGE (s)-[:PRESENTS]->(k) RETURN count(k) AS n"""

# Claims
ADD_RESULT = REPORT + """
    MATCH (c:Criterion {id: $p.criterion_id})
    CREATE (r)-[:REPORTS]->(x:ReportedResult {id: $p.result_id})
    SET x += $p.props
    CREATE (c)-[k:HAS_REPORTED_RESULT {standing: $p.standing}]->(x)
    SET k += $p.claim
    WITH x
    OPTIONAL MATCH (s:PrintedSection {id: $p.section_id})
    FOREACH (_ IN CASE WHEN s IS NULL THEN [] ELSE [1] END | CREATE (x)-[:PRINTED_UNDER]->(s))
    RETURN count(x) AS n"""
ADD_NOT_EVALUATED = REPORT + """
    MATCH (c:Criterion {id: $p.criterion_id})
    CREATE (r)-[d:DECLARES_NOT_EVALUATED {standing: $p.standing, printed_text: $p.printed_text}]->(c)
    SET d += $p.props RETURN count(d) AS n"""
COUNT_UNMATCHED = REPORT + "MATCH (r)-[:REPORTS]->(x:ReportedResult) WHERE x.id STARTS WITH $p.prefix RETURN count(x) AS n"
ADD_UNMATCHED_RESULT = REPORT + """
    CREATE (r)-[:REPORTS]->(x:ReportedResult {id: $p.result_id})
    SET x += $p.props
    WITH x
    OPTIONAL MATCH (s:PrintedSection {id: $p.section_id})
    FOREACH (_ IN CASE WHEN s IS NULL THEN [] ELSE [1] END | CREATE (x)-[:PRINTED_UNDER]->(s))
    RETURN count(x) AS n"""
FIND_TERM = """MATCH (t:ConformanceTerm) WHERE toLower(t.name) = toLower($p.text)
               RETURN t.name AS name, t.in_template AS in_template, t.family AS family"""
ADD_TERM = """CREATE (t:ConformanceTerm {id: 'other:' + toLower($p.text), name: $p.text, in_template: false, family: $p.family})
              RETURN count(t) AS n"""
ADD_CLAIM = """
    MATCH (x:ReportedResult {id: $p.result_id}), (t:ConformanceTerm {name: $p.term, in_template: true})
    CREATE (x)-[k:CLAIMS_CONFORMANCE]->(t) SET k += $p.props RETURN count(k) AS n"""
SET_CONFORMANCE_TEXT = "MATCH (x:ReportedResult {id: $p.result_id}) SET x.conformance_text = $p.text RETURN count(x) AS n"

# Deviations
ADD_DEVIATION = REPORT + """
    MERGE (d:Deviation {id: $p.id})
    MERGE (r)-[:HAS_DEVIATION]->(d)
    SET d += $p.props
    WITH d
    OPTIONAL MATCH (c:Criterion {id: $p.criterion_id})
    FOREACH (_ IN CASE WHEN c IS NULL THEN [] ELSE [1] END | MERGE (d)-[:ABOUT_CRITERION]->(c))
    WITH d
    OPTIONAL MATCH (x:ReportedResult {id: $p.result_id})
    FOREACH (_ IN CASE WHEN x IS NULL THEN [] ELSE [1] END | MERGE (d)-[:ABOUT_RESULT]->(x))
    RETURN count(d) AS n"""
ADD_CANDIDATES = """
    MATCH (d:Deviation {id: $p.id}), (c:Criterion) WHERE c.id IN $p.criteria
    MERGE (d)-[:CANDIDATE_CRITERION]->(c) RETURN count(c) AS n"""
COUNT_UP_DEVIATION = "MATCH (d:Deviation {id: $p.id}) SET d.count = coalesce(d.count, 0) + 1 RETURN d.count AS n"

# The end
LINK_DECLARED = REPORT + "MATCH (e:Template {id: $p.edition_id}) MERGE (r)-[:DECLARES_TEMPLATE]->(e) RETURN count(e) AS n"
LINK_MATCHED = REPORT + "MATCH (e:Template {id: $p.edition_id}) MERGE (r)-[:MATCHES_TEMPLATE]->(e) RETURN count(e) AS n"
# What a row does for its criterion c. A criterion is claimed when a row claims a level for it or declares it not evaluated.
# A row that keeps the template's own text takes no answer. Any other row with no level is printed and not answered.
_CLAIMS = ("(EXISTS { (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult)-[:CLAIMS_CONFORMANCE]->(:ConformanceTerm) }"
           " OR EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) })")
_ANSWER_ROW = ("(EXISTS { (c)-[:HAS_REPORTED_RESULT]->(x:ReportedResult) WHERE x.template_row IS NULL }"
               " OR EXISTS { (r)-[:DECLARES_NOT_EVALUATED]->(c) })")
ROWS_FOR_CRITERIA = REPORT + f"""
    RETURN COUNT {{ (c:Criterion) WHERE {_CLAIMS} }} AS claimed,
           COUNT {{ (c:Criterion) WHERE {_ANSWER_ROW} AND NOT {_CLAIMS} }} AS not_answered,
           COUNT {{ (c:Criterion)-[:HAS_REPORTED_RESULT]->(x:ReportedResult) WHERE x.template_row IS NOT NULL }} AS template_text"""
# A template is fitted on the rows the document prints for an answer, whether or not each one gives an answer.
FIT = REPORT + f"""
    MATCH (e:Template)
    RETURN e.id AS id, e.code AS code, e.template_version AS version,
           COUNT {{ (e)-[:INCLUDES_CRITERION {{row_kind: '{RESPONSE_ROW}'}}]->(:Criterion) }} AS asked,
           COUNT {{ (e)-[:INCLUDES_CRITERION {{row_kind: '{RESPONSE_ROW}'}}]->(c:Criterion) WHERE {_ANSWER_ROW} }} AS answered"""
# The standing of a claim against the declared template e: asked for by it, or outside it.
_MEASURED = "CASE WHEN EXISTS {{ (e)-[:{asks}]->({thing}) }} THEN '" + IN_TEMPLATE + "' ELSE '" + OUTSIDE_TEMPLATE + "' END"
STANDING_OF_RESULTS = REPORT + """
    MATCH (r)-[:DECLARES_TEMPLATE]->(e:Template)
    MATCH (r)-[:REPORTS]->(:ReportedResult)<-[k:HAS_REPORTED_RESULT]-(c:Criterion)
    SET k.standing = """ + _MEASURED.format(asks="INCLUDES_CRITERION", thing="c") + """
    RETURN count(k) AS n"""
STANDING_OF_NOT_EVALUATED = REPORT + """
    MATCH (r)-[:DECLARES_TEMPLATE]->(e:Template)
    MATCH (r)-[k:DECLARES_NOT_EVALUATED]->(c:Criterion)
    SET k.standing = """ + _MEASURED.format(asks="INCLUDES_CRITERION", thing="c") + """
    RETURN count(k) AS n"""
STANDING_OF_STANDARDS = REPORT + """
    MATCH (r)-[:DECLARES_TEMPLATE]->(e:Template)
    MATCH (r)-[k:COVERS]->(s:Standard)
    SET k.standing = """ + _MEASURED.format(asks="LISTS_STANDARD", thing="s") + """
    RETURN count(k) AS n"""
STANDINGS = REPORT + """
    OPTIONAL MATCH (r)-[:REPORTS]->(:ReportedResult)<-[k:HAS_REPORTED_RESULT]-(:Criterion)
    WITH r, collect(k.standing) AS results
    OPTIONAL MATCH (r)-[d:DECLARES_NOT_EVALUATED]->(:Criterion)
    WITH results, collect(d.standing) AS declared
    RETURN results + declared AS standings"""
UNREPORTED = REPORT + f"""
    MATCH (e:Template {{id: $p.edition_id}})-[:INCLUDES_CRITERION {{row_kind: '{RESPONSE_ROW}'}}]->(c:Criterion)
    WHERE NOT {_CLAIMS}
    RETURN sum(CASE WHEN EXISTS {{ (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult) }} THEN 0 ELSE 1 END) AS no_row, count(c) AS n"""
# Each category of a template with the answer rows the document leaves out of it. A row is printed when the document
# has a result for its criterion or declares it not evaluated. 'headed' says the document prints the category's heading.
OMITTED = REPORT + f"""
    MATCH (e:Template {{id: $p.edition_id}})-[ik:INCLUDES_CATEGORY]->(k:ConformanceCategory)-[:HAS_CRITERION]->(c:Criterion)<-[i:INCLUDES_CRITERION {{row_kind: '{RESPONSE_ROW}'}}]-(e)
    WITH k.id AS category, ik.heading AS heading, ik.position AS position, c, i,
         EXISTS {{ (r)-[:HAS_SECTION]->(:PrintedSection)-[:PRESENTS]->(k) }} AS headed,
         (EXISTS {{ (c)-[:HAS_REPORTED_RESULT]->(:ReportedResult) }} OR EXISTS {{ (r)-[:DECLARES_NOT_EVALUATED]->(c) }}) AS printed
    RETURN category, heading, position, headed, sum(CASE WHEN printed THEN 1 ELSE 0 END) AS printed_rows,
           collect(CASE WHEN printed THEN null ELSE {{id: c.id, text: i.template_text}} END) AS missing
    ORDER BY position"""
# Each criterion a template asks an answer for that the report gives none for, with the cell of its row when one is printed.
UNCLAIMED = REPORT + f"""
    MATCH (e:Template {{id: $p.edition_id}})-[:INCLUDES_CRITERION {{row_kind: '{RESPONSE_ROW}'}}]->(c:Criterion)
    WHERE NOT {_CLAIMS}
    OPTIONAL MATCH (r)-[:REPORTS]->(x:ReportedResult)<-[:HAS_REPORTED_RESULT]-(c)
    RETURN c.id AS criterion_id, x IS NOT NULL AS printed, x.conformance_text AS cell"""
ADD_UNCLAIMED = REPORT + """
    UNWIND $p.rows AS row MATCH (c:Criterion {id: row.criterion_id})
    MERGE (r)-[u:LEAVES_UNCLAIMED]->(c) SET u.row = row.row
    RETURN count(u) AS n"""
# How the document prints one category, as a node of its own, linked to each heading the document prints for it.
ADD_LAYOUT = REPORT + """
    MATCH (k:ConformanceCategory {id: $p.category_id})
    MERGE (l:CategoryLayout {id: $p.report_id + '|layout|' + $p.category_id})
    SET l += $p.props
    MERGE (r)-[:HAS_CATEGORY_LAYOUT]->(l)
    MERGE (l)-[:LAYOUT_OF]->(k)
    WITH r, l, k
    OPTIONAL MATCH (r)-[:HAS_SECTION]->(s:PrintedSection)-[:PRESENTS]->(k)
    FOREACH (_ IN CASE WHEN s IS NULL THEN [] ELSE [1] END | MERGE (l)-[:PRINTED_AS_SECTION]->(s))
    RETURN count(DISTINCT l) AS n"""
FINISH = REPORT + "SET r.read_status = $p.status RETURN count(r) AS n"
ADD_OMISSION = REPORT + """
    WITH r, COUNT { (r)-[:HAS_OMISSION]->(:Omission) } AS held
    CREATE (r)-[:HAS_OMISSION]->(o:Omission {id: $p.report_id + '|omission|' + toString(held + 1), position: held + 1})
    SET o += $p.props RETURN o.position AS n"""
OMISSIONS = REPORT + "MATCH (r)-[:HAS_OMISSION]->(o:Omission) RETURN o.kind AS kind, o.what_text AS what_text ORDER BY o.position"
CATALOG_NUMBERS = "MATCH (c:Criterion) RETURN c.number AS number"
SET_ROWS_IN_TEXT = REPORT + "SET r.rows_in_text = $p.numbers RETURN count(r) AS n"
ROWS_STATE = REPORT + """
    RETURN coalesce(r.rows_in_text, []) AS in_text, coalesce(r.rows_dismissed, []) AS dismissed, coalesce(r.finish_refusals, 0) AS refusals,
           [(r)-[:REPORTS]->(:ReportedResult)<-[:HAS_REPORTED_RESULT]-(c:Criterion) | c.number]
             + [(r)-[:DECLARES_NOT_EVALUATED]->(c:Criterion) | c.number] AS answered,
           [(r)-[:HAS_DEVIATION]->(d:Deviation {kind: 'unmatched_row'}) | d.printed_text] AS unmatched"""
SET_ROWS_DISMISSED = REPORT + "SET r.rows_dismissed = $p.numbers RETURN count(r) AS n"
COUNT_REFUSAL = REPORT + "SET r.finish_refusals = coalesce(r.finish_refusals, 0) + 1 RETURN r.finish_refusals AS n"
EVALUATORS = REPORT + f"""
    MATCH (r)-[:DISCLOSES]->(:EvaluationMethods)-[:HAS_ITEM]->(i:EvaluationItem {{kind: '{EVALUATOR}'}})
    RETURN i.printed_text AS printed_text ORDER BY i.position"""
OWNER = REPORT + "MATCH (r)-[:ISSUED_BY]->(v:ProductOwner) RETURN v.name AS name"
ADD_EVALUATOR = REPORT + """
    MERGE (e:Evaluator {id: $p.report_id + ':evaluator'}) SET e.name = $p.name
    MERGE (r)-[:EVALUATED_BY]->(e) RETURN count(e) AS n"""


# ---- helpers ---------------------------------------------------------------

def _present(**values):
    """The values the document printed. Blank text is no value."""
    return {k: v.strip() if isinstance(v, str) else v for k, v in values.items()
            if v is not None and (not isinstance(v, str) or v.strip())}


def _key(text):
    """Text with spacing and capitals taken out, for telling a difference in wording from a difference in substance."""
    return "".join((text or "").split()).lower()


def _flat(text):
    return " ".join((text or "").split())


def _quoted(names):
    return ", ".join(f"'{name}'" for name in names)


def _already(number, found):
    where = f" on page {found['recorded_page']}" if found["recorded_page"] else ""
    return (f"Nothing written. A row for criterion {number} was already recorded{where}. "
            "If the document prints the criterion a second time, call record_unmatched_row for this row.")


def _deviation(db, report_id, kind, key, criterion_id=None, result_id=None, **props):
    terms.value("Deviation.kind", kind)   # a kind the schema does not hold is a fault in this file, not in the document
    run(db, ADD_DEVIATION, {"report_id": report_id, "id": f"{report_id}|deviation|{kind}|{key}",
                            "props": {"kind": kind, **_present(**props)},
                            "criterion_id": criterion_id, "result_id": result_id})
    return f"{report_id}|deviation|{kind}|{key}"


def _report_text(db, report_id, field, text, label=None):
    if label:
        run(db, ADD_LABEL, {"report_id": report_id, "label": label})
    if not (text or "").strip():
        return f"Nothing written for {field}: the text is blank." + (f" The label '{label}' is noted as printed." if label else "")
    run(db, SET_REPORT_TEXT, {"report_id": report_id, "props": {field: text.strip()}})
    return f"Recorded {field}."


def _letters(text):
    return re.sub(r"[^a-z]", "", (text or "").lower())


def _fit(text, template_terms):
    """The template level a printed level reads as, and how: (level, fit). None when the code cannot tell.

    The rule reads letters only. The template's own term is an exact fit when only its letter case differs,
    and a wording when its punctuation or spacing differs. The other wordings come from the schema.
    """
    letters = _letters(text)
    for term in template_terms:
        if letters == _letters(term):
            return term, EXACT if text.strip().lower() == term.lower() else WORDING
    for fit in (WORDING, LEGACY_FIT):
        if letters in READ_AS[fit]:
            return READ_AS[fit][letters], fit
    return None


def _family(text, template_terms):
    """How a term the document defines, and the template does not, relates to the template's terms."""
    fitted = _fit(text, template_terms)
    return VENDOR_OWN if not fitted else LEGACY if fitted[1] == LEGACY_FIT else VARIANT


def _level_then_label(text, template_terms):
    """Split what stands between two colons of a cell, such as 'Supports Electronic Docs', into the level and the next label.

    The longest run of opening words that reads as a level is the level. A level left blank before a separator is
    allowed, for 'Web: ; Software: Supports'. Where no opening words read as a level, a closing run that names a
    component of the template is the label. None when neither rule divides the text.
    """
    words = text.split()
    cuts = [(at, " ".join(words[:at]).strip(SEPARATORS), " ".join(words[at:]).strip(SEPARATORS)) for at in range(len(words) - 1, -1, -1)]
    cuts = [(at, level, label) for at, level, label in cuts if label and len(label.split()) <= LABEL_WORDS]
    for at, level, label in cuts:
        if _fit(level, template_terms) if level else at:
            return level, label
    for at, level, label in cuts:
        if _letters(label) in COMPONENT_IDS:
            return level, label
    return None


def _split_cell(text, template_terms):
    """The answers one conformance cell holds, as (component label or None, level as printed) pairs.

    A cell that answers once gives one pair with no label. A cell such as 'Web: Supports Electronic Docs: Partially Supports'
    gives a pair for each label. A cell whose colons do not divide it into labels and levels is kept as one answer.
    """
    whole = [(None, text.strip())]
    parts = text.split(":")
    first = parts[0].strip(SEPARATORS)
    if len(parts) < 2 or not first or len(first.split()) > LABEL_WORDS or _fit(first, template_terms):
        return whole
    labels, levels = [first], []
    for between in parts[1:-1]:
        cut = _level_then_label(between, template_terms)
        if not cut:
            return whole
        levels.append(cut[0])
        labels.append(cut[1])
    levels.append(parts[-1].strip(SEPARATORS))
    return list(zip(labels, levels))


def _read_cell(db, conformance_text, best_fit=None):
    """Read a conformance cell as the levels it claims: (answers, refusal).

    Each answer holds the component label or None, the level as printed, the template level it reads as and how the
    fit was found. A level the code cannot read is fitted by the reader, who passes best_fit. The refusal is the
    sentence that asks for it, and None when every level is read. An answer whose level is None fits no level.
    """
    text = (conformance_text or "").strip()
    if not text or _template_text(db, text):
        return [], None
    template_terms = [row["name"] for row in run(db, TEMPLATE_TERMS)]
    answers = [{"component": label, "printed_text": level, "level": None, "fit": None}
               for label, level in _split_cell(text, template_terms) if level]
    unread = []
    for answer in answers:
        fitted = _fit(answer["printed_text"], template_terms)
        if fitted:
            answer["level"], answer["fit"] = fitted
        else:
            unread.append(answer)
    if not unread:
        return answers, None
    by_lower = {term.lower(): term for term in template_terms}
    chosen = [(value or "").strip().lower() for value in best_fit or []]
    if len(chosen) != len(unread) or any(value not in by_lower and value != NO_FIT for value in chosen):
        asked = "; ".join(f"'{a['printed_text']}'" + (f" for {a['component']}" if a["component"] else "") for a in unread)
        return answers, (f"Nothing written. The conformance cell prints {asked}. The template's levels are {_quoted(template_terms)}. "
                         "Make the same call again with best_fit set to the template level that says the same thing, "
                         f"{len(unread)} in all, in that order. Pass '{NO_FIT}' for text that states no conformance level.")
    for answer, value in zip(unread, chosen):
        answer["level"], answer["fit"] = by_lower.get(value), BY_READER
    return answers, None


def _claim(db, report_id, result_id, conformance_text, answers):
    """Link a result to each level its cell claims, and keep the cell as printed. Returns notes on departures from the template."""
    text = (conformance_text or "").strip()
    if not text:
        return " The conformance cell is blank, so no level is claimed."
    run(db, SET_CONFORMANCE_TEXT, {"result_id": result_id, "text": text})
    instruction = _template_text(db, text)
    if instruction:
        # The template prints this text in rows that take no answer. This row takes one, so it is printed and not answered.
        run(db, COUNT_UP_DEVIATION, {"id": _deviation(db, report_id, "template_text_as_answer", text, printed_text=text,
                                                      expected_text=instruction)})
        return (f" The conformance cell prints '{_flat(text)}', which the template prints in rows that take no answer. This row takes "
                "an answer, so no level is claimed and it is noted as a deviation (template_text_as_answer).")
    said = []
    for answer in answers:
        printed, level, label = answer["printed_text"], answer["level"], answer["component"]
        component_id = COMPONENT_IDS.get(_letters(label)) if label else None
        if label and not component_id:
            run(db, COUNT_UP_DEVIATION, {"id": _deviation(db, report_id, "component_outside_template", label, printed_text=label)})
        if not level:
            run(db, COUNT_UP_DEVIATION, {"id": _deviation(db, report_id, "term_outside_template", printed, printed_text=printed)})
            said.append(f"'{printed}' states no level, so none is claimed" + (f" for {label}" if label else ""))
            continue
        run(db, ADD_CLAIM, {"result_id": result_id, "term": level,
                            "props": _present(printed_text=printed, fit=answer["fit"], component=label, component_id=component_id)})
        if answer["fit"] in (LEGACY_FIT, BY_READER):
            run(db, COUNT_UP_DEVIATION, {"id": _deviation(db, report_id, "term_outside_template", printed, printed_text=printed,
                                                          expected_text=level)})
        elif printed != level:
            run(db, COUNT_UP_DEVIATION, {"id": _deviation(db, report_id, "term_wording", printed, printed_text=printed, expected_text=level)})
        if printed != level or label:
            said.append((f"{label}: " if label else "") + (f"'{printed}' read as '{level}'" if printed != level else level))
    if not said:
        return ""
    return " Levels read from the conformance cell: " + "; ".join(said) + ". The cell is kept as printed."


def _same_text(printed, instruction):
    """Whether a cell prints a template instruction, whole or its first line. The match is on letters only, because a dash,
    a line break or a version number ('See WCAG 2.x section', 'See WCAG 2.2 section') can differ from the template's."""
    letters = _letters(printed or "").replace("x", "")
    return bool(letters) and letters in (_letters(instruction).replace("x", ""), _letters(instruction.split("\n")[0]).replace("x", ""))


def _wording(text):
    """A text as its letters and digits only, in lower case, to tell a real difference of wording from a typographic one.
    A dash the file's text lost, a line break and letter case are not differences. 'See WCAG 2.2 section' for '2.x' is."""
    return "".join(ch for ch in (text or "").lower() if ch.isalnum())


def _as_printed(printed, instruction):
    """Whether a cell prints a template instruction word for word, whole or its first line."""
    return _wording(printed) in (_wording(instruction), _wording(instruction.split("\n")[0]))


def _template_row(db, criterion_id, conformance_text):
    """The template row whose own text the conformance cell prints: (its kind, such as 'heading', its text). (None, None) for an answer.

    A template prints 'Heading cell - no response required' or 'See WCAG 2.x section' in the rows that take no answer.
    A vendor who leaves that text in place has claimed nothing. Templates word a row differently from version to
    version. The text returned is the one the cell prints word for word, or else the newest template's.
    """
    rows = [row for row in run(db, TEMPLATE_ROWS, {"criterion_id": criterion_id}) if _same_text(conformance_text, row["instruction"])]
    if not rows:
        return None, None
    exact = [row for row in rows if _as_printed(conformance_text, row["instruction"])]
    return (exact or rows)[0]["row_kind"], (exact or rows)[0]["instruction"]


def _template_text(db, conformance_text):
    """The template instruction a cell prints, whichever row the template prints it in, or None."""
    rows = [row["instruction"] for row in run(db, INSTRUCTIONS) if _same_text(conformance_text, row["instruction"])]
    return next((text for text in rows if _as_printed(conformance_text, text)), rows[0] if rows else None)


def _instruction_check(db, report_id, found, conformance_text, answers, page, result_id):
    """Note an answer on a row no template takes an answer for, unless the row's own instruction allows that answer."""
    rows = run(db, TEMPLATE_ROWS, {"criterion_id": found["criterion_id"]})
    levels = sorted({answer["level"] for answer in answers if answer["level"]})
    if not rows or not levels or run(db, ANSWER_ROWS, {"criterion_id": found["criterion_id"]})[0]["n"]:
        return ""
    instruction = rows[0]["instruction"]
    if all(_letters(level) in _letters(instruction) for level in levels):
        return ""
    _deviation(db, report_id, "instruction_not_followed", found["criterion_id"], criterion_id=found["criterion_id"], result_id=result_id,
               page=page, printed_text=conformance_text.strip(), expected_text=instruction)
    return (f" The template prints '{_flat(instruction)}' in this row and takes no answer for it. The answer is kept and noted "
            "as a deviation (instruction_not_followed).")


def _declared(db, report_id):
    """The template the document names so far: (edition row or None, the lines it prints).

    The edition line names an edition when it holds exactly one edition's name.
    The version is the same when the two differ only in spacing or capitals.
    """
    lines = run(db, REPORT_LINES, {"report_id": report_id})[0]
    editions = run(db, EDITIONS)
    names = {e["name"] for e in editions if _key(e["name"]) in _key(lines["edition"])}
    found = [e for e in editions if len(names) == 1 and e["name"] in names and _key(e["version"]) == _key(lines["version"])]
    return (found[0] if found else None), lines


def _cell_check(db, report_id, found, criterion_text, page, result_id=None):
    """Compare the printed Criteria cell with the template's. The template is the one the document names, where it asks for the criterion.

    The comparison reads letters and digits only. A list mark, a line break or a dash the file sets differently is not a difference.
    """
    printed = _flat(criterion_text)
    texts = run(db, TEMPLATE_TEXTS, {"criterion_id": found["criterion_id"]})
    if not printed or not texts:
        return ""
    declared, _ = _declared(db, report_id)
    own = [t for t in texts if declared and t["edition"] == declared["id"]]
    if own:
        expected, whose = own[0]["text"], f"The {declared['id']} template"
    elif any(_plain(t["text"]) == _plain(printed) for t in texts):
        return ""
    else:
        newest = sorted(texts, key=lambda t: (t["version"], t["edition"]))[-1]
        expected, whose = newest["text"], f"No template prints the cell that way. The {newest['edition']} template"
    if _plain(printed) == _plain(expected):
        return ""
    _deviation(db, report_id, "criterion_cell_differs", found["criterion_id"], criterion_id=found["criterion_id"],
               result_id=result_id, page=page, printed_text=criterion_text.strip(), expected_text=expected)
    return (f" The criteria cell prints '{printed}'. {whose} prints '{_flat(expected)}'. "
            "The difference is noted as a deviation (criterion_cell_differs).")


def _standards_named(db, name):
    """The catalog standards a printed standards row names, and whether it names them in a template's own words."""
    held = run(db, STANDARDS)
    key = _key(name)
    exact = [s for s in held if _key(s["name"]) == key or key in {_key(n) for n in s["row_names"]}]
    if exact:
        return exact, True
    text = name.lower()
    if "301 549" in text:
        releases = re.findall(r"\d+\.\d+\.\d+", text)
        return [s for s in held if s["family"] == "EN 301 549" and any(release in s["version"] for release in releases)], False
    if "wcag" in text or "web content accessibility guidelines" in text:
        versions = re.findall(r"\b\d\.\d\b", text)
        return [s for s in held if s["family"] == "WCAG" and s["version"] in versions], False
    if "508" in text:
        return [s for s in held if s["family"] == "Revised Section 508"], False
    return [], False


HEADING_NUMBER = re.compile(r"^\s*(?:table|chapter|clause|section)\s+(\d+)\s*[:.\-–]?\s*(.*)$", re.IGNORECASE)


def _numbered(heading):
    """A heading as (number, title key): 'Chapter 5: Software' gives ('5', 'software'). The number is None when it prints none."""
    match = HEADING_NUMBER.match(heading or "")
    return (match.group(1), _key(match.group(2))) if match else (None, _key(heading))


def _categories_named(db, heading):
    """The ids of the catalog categories a printed heading names. Empty when it names none."""
    held = run(db, CATEGORIES)
    key = _key(heading)
    exact = [k["id"] for k in held if key == _key(k["name"]) or key in {_key(h) for h in k["headings"]}]
    if exact:
        return exact
    number, title = _numbered(heading)
    if number and title:
        # The same number, and a title that is the template's or the start of it: 'Clause 9: Web' for 'Clause 9: Web (see WCAG 2.x section)'.
        same = [k["id"] for k in held if k["family"] != "WCAG" and any(
            n == number and (t == title or t.startswith(title) or title.startswith(t)
                             or (t.split("(")[0] and t.split("(")[0] == title.split("(")[0]))   # 'Web (see WCAG 2.2 section)' for '... 2.x section)'
            for n, t in {_numbered(h) for h in k["headings"] + [k["name"]]} if t)]
        if same:
            return same
    if title and not number:
        same = [k["id"] for k in held if k["family"] != "WCAG" and title in {_numbered(h)[1] for h in k["headings"] + [k["name"]]}]
        if len(same) == 1:
            return same
    # A WCAG heading names its levels after the word 'Level', as in 'Success Criteria, Level A and AA'.
    after = re.split(r"\blevels?\b", heading or "", maxsplit=1, flags=re.IGNORECASE)
    if len(after) == 2:
        levels = set(re.findall(r"\b(AAA|AA|A)\b", after[1]))
        return [k["id"] for k in held if k["level"] in levels]
    return []


def _section(db, report_id, heading_text):
    """The recorded heading a row is printed under, as {'id', 'categories'}, or None."""
    heading = (heading_text or "").strip()
    found = run(db, FIND_SECTION, {"report_id": report_id, "heading": heading}) if heading else []
    return found[0] if found else None


def _settle(db, report_id, number, section, criterion_text):
    """The criterion a printed number names: (the criterion, every criterion with that number).

    A number alone does not settle it when two standards use it. Then the
    heading the row is printed under decides, and after that the criterion's
    name in the printed cell. The criterion is None when neither decides.
    """
    held = run(db, FIND_CRITERIA, {"report_id": report_id, "number": (number or "").strip().rstrip(".")})
    if len(held) <= 1:
        return (held[0] if held else None), held
    under = [c for c in held if section and c["category_id"] in section["categories"]]
    if len(under) == 1:
        return under[0], held
    named = [c for c in held if _key(c["name"]) in _key(criterion_text)]
    return (named[0] if len(named) == 1 else None), held


def _placement(section, found):
    """Whether the row sits under a heading for the criterion's own category, as (the property, a note for the reply)."""
    if not section or not section["categories"]:
        return {}, ""
    if found["category_id"] in section["categories"]:
        return {"placement": IN_CATEGORY}, ""
    return {"placement": OUT_OF_CATEGORY}, (f" The criterion belongs to '{found['category']}' ({found['family']}), which is not the "
                                             "heading it is printed under. It is recorded against the real criterion and marked as printed out of its category.")


def _no_heading(heading_text, section):
    if (heading_text or "").strip() and not section:
        return (f" No heading '{heading_text.strip()}' has been recorded, so the row is linked to no heading. "
                "Call record_criteria_heading for a heading before its rows.")
    return ""


def _unmatched_result(db, report_id, section, remarks_text, page, criterion_text=None):
    prefix = f"{report_id}|unmatched|"
    n = run(db, COUNT_UNMATCHED, {"report_id": report_id, "prefix": prefix})[0]["n"] + 1
    result_id = f"{prefix}{n}|all"
    run(db, ADD_UNMATCHED_RESULT, {"report_id": report_id, "result_id": result_id, "section_id": section["id"] if section else None,
                                   "props": _present(remarks_text=remarks_text, page=page,
                                                     criteria_cell_text=(criterion_text or "").strip() or None)})
    return result_id, n


def _ambiguous(db, report_id, number, held, section, criterion_text, conformance_text, remarks_text, page, answers):
    """Keep a row whose number two standards use, where nothing settles which one it is."""
    result_id, n = _unmatched_result(db, report_id, section, remarks_text, page, criterion_text)
    printed = (criterion_text or "").strip() or number
    deviation = _deviation(db, report_id, "ambiguous_row", str(n), result_id=result_id, page=page, printed_text=printed)
    run(db, ADD_CANDIDATES, {"id": deviation, "criteria": [c["criterion_id"] for c in held]})
    where = "; ".join(f"{c['family']}, {c['category']}: {c['name']}" for c in held)
    return (f"Recorded the row with no criterion of its own. The number '{number}' is used by more than one standard ({where}), and "
            "neither the heading the row is printed under nor the name in its cell settles which is meant. The row is kept and noted "
            "as a deviation (ambiguous_row) with those criteria as candidates." + _claim(db, report_id, result_id, conformance_text, answers))


# ---- front page ------------------------------------------------------------

@terms.from_schema()
def record_title(db, report_id, printed_text: str) -> str:
    """Record the report's title.

    {{text Report.title}}

    Args:
        printed_text: The title as printed, every line of it, joined into one line.
    """
    return _report_text(db, report_id, "title", _flat(printed_text))


@terms.from_schema(printed_as="Report.edition_printed_as")
def record_edition(db, report_id, printed_text: str, printed_as: str, sentence_text: Optional[str] = None,
                   page: Optional[int] = None) -> str:
    """Record the VPAT edition the document names.

    {{text Report.edition_text}}

    Args:
        printed_text: The edition in its own words, as printed, such as "WCAG Edition".
        printed_as: How the document prints it. One of:
            {{values Report.edition_printed_as}}
        sentence_text: The whole sentence, as printed, when the edition is inside one. Leave it out for a line of its own.
        page: The page it is printed on.
    """
    if printed_as not in EDITION_FORMS:
        return f"Nothing written: printed_as must be one of {_quoted(EDITION_FORMS)}, and '{printed_as}' is not."
    if not (printed_text or "").strip():
        return "Nothing written for the edition: the text is blank."
    sentence = (sentence_text or "").strip() if printed_as == IN_A_SENTENCE else ""
    if sentence and _key(printed_text) not in _key(sentence):
        return (f"Nothing written: the sentence does not hold the words '{printed_text.strip()}'. "
                "Pass the edition in the words the sentence uses.")
    run(db, SET_REPORT_TEXT, {"report_id": report_id, "props": _present(
        edition_text=printed_text, edition_printed_as=printed_as, edition_sentence=sentence, edition_page=page)})
    return f"Recorded the edition '{printed_text.strip()}', printed as a {printed_as}."


def record_template_version(db, report_id, printed_text: str) -> str:
    """Record the VPAT template version the document names.

    Args:
        printed_text: The version as printed after the word "Version", such as "2.5Rev".
    """
    return _report_text(db, report_id, "template_version_text", printed_text)


def record_name_of_product_version(db, report_id, printed_text: str, product_version: Optional[str] = None) -> str:
    """Record the text after the "Name of Product/Version" label, and the version it gives.

    Args:
        printed_text: The text after the label, whole. Pass an empty string when the label is printed with nothing after it.
        product_version: The version part of that text, as printed, such as "4.2" in "Acme Reader 4.2". Leave it out when the text names a product and no version.
    """
    said = _report_text(db, report_id, "name_of_product_version", printed_text, "Name of Product/Version")
    version = (product_version or "").strip()
    if not version or not (printed_text or "").strip():
        return said
    if _key(version) not in _key(printed_text):
        return said + f" The version '{version}' is not written: the text after the label does not print it."
    run(db, SET_REPORT_TEXT, {"report_id": report_id, "props": {"product_version": version}})
    return said + f" Recorded the product version '{version}'."


def record_report_date(db, report_id, printed_text: str, iso_date: Optional[str] = None) -> str:
    """Record the text after the "Report Date" label.

    Args:
        printed_text: The date exactly as printed. Pass an empty string when the label is printed with nothing after it.
        iso_date: The same date as YYYY-MM-DD. Give it only when the printed text states a day, a month and a year.
    """
    said = _report_text(db, report_id, "report_date_text", printed_text, "Report Date")
    if iso_date and (printed_text or "").strip():
        run(db, SET_REPORT_DATE, {"report_id": report_id, "iso_date": iso_date})
        said += f" Recorded the date {iso_date}."
    return said


def record_contact_information(db, report_id, printed_text: str) -> str:
    """Record the text after the "Contact Information" label.

    Args:
        printed_text: The text after the label. Pass an empty string when the label is printed with nothing after it.
    """
    return _report_text(db, report_id, "contact_information", printed_text, "Contact Information")


def record_notes(db, report_id, printed_text: str) -> str:
    """Record the text after the front page "Notes" label. Not for the notes under a criteria table.

    Args:
        printed_text: The text after the label. Pass an empty string when the label is printed with nothing after it.
    """
    return _report_text(db, report_id, "notes", printed_text, "Notes")


@terms.from_schema()
def record_legal_disclaimer(db, report_id, printed_text: str, heading_text: str) -> str:
    """Record the legal disclaimer.

    {{text Report.legal_disclaimer}}

    Args:
        printed_text: The disclaimer as printed.
        heading_text: The heading or label the document prints over it, as printed, such as "Legal Disclaimer (Company)".
    """
    if "disclaimer" not in (heading_text or "").lower():
        return ("Nothing written: the legal disclaimer is the text under a heading or label that says \"Disclaimer\", and "
                f"'{(heading_text or '').strip()}' does not. A paragraph with no such heading is not recorded as one.")
    return _report_text(db, report_id, "legal_disclaimer", printed_text)


def record_product_description(db, report_id, printed_text: str) -> str:
    """Record the text after the "Product Description" label.

    Args:
        printed_text: The text after the label. Pass an empty string when the label is printed with nothing after it.
    """
    run(db, ADD_LABEL, {"report_id": report_id, "label": "Product Description"})
    if not (printed_text or "").strip():
        return "Nothing written for the product description: the text is blank. The label is noted as printed."
    run(db, SET_PRODUCT_DESCRIPTION, {"report_id": report_id, "text": printed_text.strip()})
    return "Recorded the product description."


def record_evaluation_methods(db, report_id, printed_text: str, page: Optional[int] = None,
                              last_page: Optional[int] = None) -> str:
    """Record the whole text after the "Evaluation Methods Used" label, to its end, however many pages it runs.

    This is the testing the vendor says produced the results. Keep the line breaks and the list marks as printed.
    Then record what the text lists with record_test_configuration and record_evaluation_item.

    Args:
        printed_text: The text after the label, in full. Pass an empty string when the label is printed with nothing after it.
        page: The page the text starts on.
        last_page: The page the text ends on, when it runs past one page.
    """
    run(db, ADD_LABEL, {"report_id": report_id, "label": "Evaluation Methods Used"})
    if not (printed_text or "").strip():
        return "Nothing written for the evaluation methods: the text is blank. The label is noted as printed."
    run(db, SET_EVALUATION_METHODS, {"report_id": report_id,
                                     "props": _present(printed_text=printed_text.strip(), page=page, last_page=last_page)})
    return ("Recorded the evaluation methods. Now record each tested combination, and each operating system, browser and "
            "assistive technology listed alone, with record_test_configuration, and each other thing the text states "
            "with record_evaluation_item.")


def _found_in(found_in):
    """Why the place is refused, or None."""
    if found_in not in FOUND_IN:
        return f"Nothing written: found_in must be one of {_quoted(FOUND_IN)}, and '{found_in}' is not."
    return None


@terms.from_schema(kind="EvaluationItem.kind", found_in="EvaluationItem.found_in", method_type="EvaluationItem.method_type",
                   methodology_source_kind="EvaluationItem.methodology_source_kind",
                   methodology_stages="EvaluationItem.methodology_stages")
def record_evaluation_item(db, report_id, kind: str, printed_text: str, version_text: Optional[str] = None,
                           applied_text: Optional[str] = None, group_text: Optional[str] = None,
                           found_in: str = EVALUATION_METHODS, page: Optional[int] = None,
                           method_type: Optional[str] = None, methodology_source_text: Optional[str] = None,
                           methodology_source_kind: Optional[str] = None,
                           methodology_stages: Optional[List[str]] = None) -> str:
    """Record one thing the document states about how the product was evaluated. One call for each thing.

    Look for these anywhere in the document, not only under "Evaluation Methods Used". An evaluator is often named
    in the front page Notes. A claim of intent can sit in the product description, the notes or a remark.
    Record only what the document states. A kind the document says nothing of gets no call.
    A methodology is a procedure that governs the evaluation. It has a name or a heading of its own, a reader can
    find it and read it, and it sets out more than one stage of the evaluation. The function knows the published
    ones by name: {{list EvaluationItem.methodology_name}}. Any other procedure, such as the vendor's own, is recorded
    as "{{value EvaluationItem.methodology_name other}}", and only with the place the document gives for it and the
    stages that place sets out. Read the place before you answer for the stages, and pass only the stages it really
    sets out. Text with no such place, or that sets out one stage or none, is a method, even under a heading that
    says "Methodology".
    A combination the product was tested in, such as "Windows 11/Google Chrome/JAWS 2023", is not an item:
    it goes to record_test_configuration. A page, view, component or video that was tested is not an item either:
    it goes to record_view.

    Args:
        kind: One of:
            {{values EvaluationItem.kind}}
        printed_text: The item as printed: the name of the evaluator, the tool or the page, or the sentence that states it.
        version_text: The version as printed, for a tool or a technology. Leave out when none is printed.
        applied_text: How the item was applied, as printed, when the document says: what a tool was used for, or what a method was used to check.
        group_text: The label the item is printed under, such as "Webpages/Components" or "Videos".
        found_in: Where the document states it. One of:
            {{values EvaluationItem.found_in}}
        page: The page it is printed on.
        method_type: For a "{{value EvaluationItem.kind method}}" item only, what kind of method it is. Leave it out when none fits. One of:
            {{values EvaluationItem.method_type}}
        methodology_source_text: For a "{{value EvaluationItem.kind methodology}}" item only. Where the document says the procedure can be found and read, as printed. Needed for a procedure that is not one of the published methodologies listed above.
        methodology_source_kind: What kind of place that is. One of:
            {{values EvaluationItem.methodology_source_kind}}
        methodology_stages: For a procedure that is not a published methodology, each stage of the evaluation that place sets out. Leave out a stage it does not set out. Any of:
            {{values EvaluationItem.methodology_stages}}
    """
    if kind not in ITEM_KINDS:
        return f"Nothing written: kind must be one of {_quoted(ITEM_KINDS)}, and '{kind}' is not."
    if not (printed_text or "").strip():
        return "Nothing written: printed_text is blank."
    refused = _found_in(found_in)
    if refused:
        return refused
    printed = printed_text.strip()
    if run(db, FIND_ITEM, {"report_id": report_id, "kind": kind, "printed_text": printed}):
        return f"Nothing written: the {kind} item '{printed}' is already recorded."
    refused = _one_of("method_type", method_type, METHOD_TYPES)
    if refused:
        return refused
    refused = _one_of("methodology_source_kind", methodology_source_kind, SOURCE_KINDS)
    if refused:
        return refused
    stages = list(dict.fromkeys(methodology_stages or []))
    refused = next((_one_of("methodology_stages", stage, STAGES) for stage in stages if stage not in STAGES), None)
    if refused:
        return refused
    methodology_name, source, source_kind = None, None, None
    if kind == METHODOLOGY:
        source = (methodology_source_text or "").strip() or None
        source_kind = methodology_source_kind if source else None
        methodology_name = next((name for name, wordings in METHODOLOGY_WORDINGS.items() if any(w.search(printed) for w in wordings)), None)
        if not methodology_name and not source:
            return (f"Nothing written: '{_flat(printed)[:120]}' names none of the published methodologies {_quoted(PUBLISHED_METHODOLOGIES)}, "
                    "and no place is given where the procedure can be read. If the document states one, a web address, a cited "
                    "document or a section of this report that sets the procedure out, call again with methodology_source_text "
                    f"and methodology_source_kind. If it states none, this is a '{METHOD}': call again with kind '{METHOD}'.")
        if source and not source_kind:
            return f"Nothing written: say what kind of place '{source}' is with methodology_source_kind, one of {_quoted(SOURCE_KINDS)}."
        if source_kind == WEB_ADDRESS and not A_WEB_ADDRESS.search(source):
            return f"Nothing written: '{source}' is given as a web address and holds none. Pass the address as printed, or the kind of place it is."
        if methodology_name:
            stages = STAGES_OF[methodology_name]   # a published methodology's stages are the schema's, not the model's
        elif len(stages) < STAGES_NEEDED:
            return (f"Nothing written: a procedure that is not a published methodology is one only when the place it is set out "
                    f"covers at least {STAGES_NEEDED} of these stages: {_quoted(STAGES)}. "
                    f"{'None was' if not stages else _quoted(stages) + ' was'} given. If '{source}' sets out more, call again with "
                    f"each stage it sets out in methodology_stages. If it does not, this is a '{METHOD}': call again with kind '{METHOD}'.")
        methodology_name = methodology_name or OTHER_METHODOLOGY
    else:
        stages = []
    left_out = ""
    if method_type and kind != METHOD:
        left_out = f" The method type is not written: it belongs to a '{METHOD}' item, and this one is '{kind}'."
        method_type = None
    props = _present(kind=kind, printed_text=printed, version_text=version_text, applied_text=applied_text,
                     group_text=group_text, found_in=found_in, page=page, method_type=method_type,
                     methodology_name=methodology_name, methodology_source_text=source, methodology_source_kind=source_kind)
    if stages:
        props["methodology_stages"] = stages
    n = run(db, ADD_ITEM, {"report_id": report_id, "props": props})[0]["n"]
    named = ""
    if methodology_name == OTHER_METHODOLOGY:
        named = f" It is a procedure off the list, set out at '{source}', which governs {_quoted(stages)}."
    elif methodology_name:
        named = f" It names the published methodology '{methodology_name}', which governs {_quoted(stages)}."
    return f"Recorded evaluation item {n}, kind '{kind}': {printed}." + named + left_out


def _part(db, report_id, configuration_id, part, text, name, version, sort=None):
    """Link one part of a configuration, creating it when the report does not hold it yet. Returns what to say.

    A name on the schema's list settles the part's category or kind. `sort` is what the model gave for a part with no such name.
    """
    label = PARTS[part][0]
    said = ""
    if name and name not in PART_NAMES[label]:
        said = f" The {part} name '{name}' is not on the list, so it is kept as printed with no name."
        name = None
    more = {}
    if part in PART_IMPLIES:
        prop, by_name = PART_IMPLIES[part]
        if name:
            more[prop] = by_name[name]
        elif sort:
            more[prop] = sort
    found = run(db, FIND_PART[part], {"report_id": report_id, "printed_text": text})[0]
    part_id = found["id"] or f"{report_id}|{PARTS[part][2]}|{found['held'] + 1}"
    run(db, ADD_PART[part], {"configuration_id": configuration_id, "id": part_id,
                             "props": _present(printed_text=text, name=name, version_text=version, **more)})
    return f" {part.capitalize()}: {text}{' (already held)' if found['id'] else ''}." + said


@terms.from_schema(environment_name="Environment.name", user_agent_name="UserAgent.name",
                   assistive_technology_name="AssistiveTechnology.name", found_in="TestConfiguration.found_in",
                   relation="TestConfiguration.relation", assistive_technology_category="AssistiveTechnology.category")
def record_test_configuration(db, report_id, printed_text: str,
                              environment_text: Optional[str] = None, environment_name: Optional[str] = None,
                              environment_version: Optional[str] = None,
                              user_agent_text: Optional[str] = None, user_agent_name: Optional[str] = None,
                              user_agent_version: Optional[str] = None,
                              assistive_technology_text: Optional[str] = None, assistive_technology_name: Optional[str] = None,
                              assistive_technology_version: Optional[str] = None,
                              group_text: Optional[str] = None, found_in: str = EVALUATION_METHODS,
                              page: Optional[int] = None, relation: str = TESTED_WITH,
                              assistive_technology_category: Optional[str] = None) -> str:
    """Record one entry the document gives for what the product was tested in: a combination, or one part listed alone.

    "Windows 11/Google Chrome/JAWS 2023" is one combination with three parts: the environment "Windows 11",
    the user agent "Google Chrome" and the assistive technology "JAWS 2023". Pass each part the line prints and
    leave out a part it does not print: "iOS Phone 17/VoiceOver" has no user agent.

    Many documents print a list of operating systems, a list of browsers and a list of assistive technologies,
    and pair none of them. Record every entry of every such list, one call for each entry, with that one part.
    Never join an entry of one list to an entry of another: the document did not say they were used together.
    When one line names two products, such as "NVDA and JAWS", make one call for each, and pass as printed_text
    the product's own words from the line, not the whole line.

    Say with relation when the document names the entry some other way than as tested with, such as one it
    recommends to users. An entry with one part is recorded as "{{value TestConfiguration.relation listed}}" whatever you pass.

    For each part give the text as printed, and its name from the list when it is one of the listed products.
    Leave the name out when the product is not on the list. Never pick the nearest name.

    Args:
        printed_text: The entry as printed, in one piece.
        environment_text: The operating system or device as printed, such as "Windows 11" or "MAC OS 14".
        environment_name: One of {{list Environment.name}}.
        environment_version: Its version as printed, such as "11".
        user_agent_text: The browser or other user agent as printed, such as "Google Chrome".
        user_agent_name: One of {{list UserAgent.name}}.
        user_agent_version: Its version as printed.
        assistive_technology_text: The assistive technology as printed, such as "JAWS 2023".
        assistive_technology_name: One of {{list AssistiveTechnology.name}}.
        assistive_technology_version: Its version as printed, such as "2023".
        group_text: The label the combination is printed under, such as "Desktop" or "Mobile App".
        found_in: Where the document states it. One of:
            {{values EvaluationItem.found_in}}
        page: The page it is printed on.
        relation: How the document relates the product to the combination. One of:
            {{values TestConfiguration.relation}}
        assistive_technology_category: What kind of assistive technology it is, only when its name is not on the list. A listed name settles it. One of:
            {{values AssistiveTechnology.category}}
    """
    if not (printed_text or "").strip():
        return "Nothing written: printed_text is blank."
    refused = _found_in(found_in)
    if refused:
        return refused
    if relation not in RELATIONS:
        return f"Nothing written: relation must be one of {_quoted(RELATIONS)}, and '{relation}' is not."
    refused = _one_of("assistive_technology_category", assistive_technology_category, AT_CATEGORIES)
    if refused:
        return refused
    parts = [(part, text.strip(), name, version) for part, text, name, version in (
        ("environment", environment_text, environment_name, environment_version),
        ("user agent", user_agent_text, user_agent_name, user_agent_version),
        ("assistive technology", assistive_technology_text, assistive_technology_name, assistive_technology_version),
    ) if (text or "").strip()]
    if not parts:
        return ("Nothing written: pass at least one of environment_text, user_agent_text and assistive_technology_text. "
                "A line with none of them is not a tested combination and goes to record_evaluation_item.")
    printed = printed_text.strip()
    group = (group_text or "").strip()
    if run(db, FIND_CONFIGURATION, {"report_id": report_id, "printed_text": printed, "group_text": group}):
        return f"Nothing written: the combination '{printed}' is already recorded."
    # A part by itself is listed, and parts printed together are a combination. The count of parts settles which.
    if relation == TESTED_WITH and len(parts) == 1:
        relation = LISTED
    elif relation == LISTED and len(parts) > 1:
        relation = TESTED_WITH
    props = _present(printed_text=printed, group_text=group, found_in=found_in, page=page, relation=relation)
    configuration_id = run(db, ADD_CONFIGURATION, {"report_id": report_id, "props": props})[0]["id"]
    said = f"Recorded '{printed}' as {'one part' if len(parts) == 1 else 'a combination'}, with the relation '{relation}'."
    for part, text, name, version in parts:
        sort = assistive_technology_category if part == "assistive technology" else None
        said += _part(db, report_id, configuration_id, part, text, name, version, sort)
    return said


def record_vendor_name(db, report_id, name: str) -> str:
    """Record the name of the vendor that issued the report.

    Args:
        name: The vendor's name as printed.
    """
    if not (name or "").strip():
        return "Nothing written for the vendor name: the text is blank."
    run(db, SET_VENDOR, {"report_id": report_id, "name": name.strip()})
    return "Recorded the vendor name."


# ---- standards and headings ------------------------------------------------

LEVEL_IN_CELL = re.compile(r"Levels?\s+(AAA|AA|A)\b[^A-Za-z0-9]*(yes|no)\b", re.IGNORECASE)   # 'Level AAA (No)', 'Levels AAA (NO)'
WHOLE_CELL = re.compile(r"[^A-Za-z0-9]*(yes|no)[^A-Za-z0-9]*", re.IGNORECASE)                        # '(Yes)', 'No'


# Levels named with no Yes or No: 'Level AA', 'Level A and AA', 'Levels A, AA'. The level letters are read as capitals only.
LEVELS_NAMED = re.compile(r"(?i:levels?)\s+((?:AAA|AA|A)\b(?:\s*(?:,|/|&|(?i:and|or))\s*(?:(?i:levels?)\s+)?(?:AAA|AA|A)\b)*)")
VERSION_AND_LEVEL = re.compile(r"\d\.\d,?\s+(AAA|AA|A)\b")                                         # 'WCAG 2.2 AA'
LEVEL_ORDER = terms.values("COVERS.highest_level_named")   # lowest first


def _highest_level_named(text):
    """The highest WCAG level a standards row names with no Yes or No beside it, or None. 'WCAG 2.2, Level AA' gives 'AA'."""
    rest = LEVEL_IN_CELL.sub(" ", text or "")
    named = [level for span in LEVELS_NAMED.findall(rest) for level in re.findall(r"AAA|AA|A", span)] + VERSION_AND_LEVEL.findall(rest)
    return max(named, key=LEVEL_ORDER.index) if named else None


def _standards_cell(included_text, has_levels, printed_name=None):
    """What a standards row says, as the properties of its COVERS edge.

    A standard with levels gets level_a, level_aa and level_aaa, each only when the cell names the level with a Yes or
    a No. It gets highest_level_named when the row names a level with neither. Any other standard gets 'included',
    only when the whole cell is a Yes or a No.
    """
    cell = included_text or ""
    if has_levels:
        return {**{f"level_{level.lower()}": answer.lower() == "yes" for level, answer in LEVEL_IN_CELL.findall(cell)},
                **_present(highest_level_named=_highest_level_named(f"{printed_name or ''} | {cell}"))}
    whole = WHOLE_CELL.fullmatch(cell)
    return {"included": whole.group(1).lower() == "yes"} if whole else {}


def _cell_said(read):
    """One sentence on how a standards cell was read, for the function's reply."""
    if not read:
        return " The cell states no Yes or No the program can read, so the row is kept as printed and nothing is concluded from it."
    names = {"level_a": "Level A", "level_aa": "Level AA", "level_aaa": "Level AAA", "included": "the standard"}
    highest = read.get("highest_level_named")
    said = [f"{names[k]} {'included' if v else 'not included'}" for k, v in read.items() if k in names]
    return " Read as: " + ", ".join(said + ([f"the row names Level {highest} with no Yes or No"] if highest else [])) + "."


def record_standard(db, report_id, standard_name: str, included_text: Optional[str] = None, page: Optional[int] = None) -> str:
    """Record one row of the applicable standards table.

    Args:
        standard_name: The standard as printed, with any level printed beside it, such as "Web Content Accessibility
            Guidelines 2.2" or "WCAG 2.2, Level AA".
        included_text: What the row's second column prints, word for word.
        page: The page the row is printed on.
    """
    name = (standard_name or "").strip()
    if not name:
        return "Nothing written: the standard name is blank."
    standards, exact = _standards_named(db, name)
    if not standards:
        _deviation(db, report_id, "unlisted_standard", name, page=page, printed_text=f"{name} | {included_text or ''}".strip(" |"))
        held = _quoted(s["name"] for s in run(db, STANDARDS))
        return (f"The document's standards row is '{name}'. The catalog holds {held}. The row names none of them, so it is kept "
                "and noted as a deviation (unlisted_standard).")
    for standard in standards:
        run(db, ADD_COVERS, {"report_id": report_id, "standard_id": standard["id"], "standing": UNSET,
                             "props": {**_present(printed_name=name, included_text=included_text, page=page),
                                       **_standards_cell(included_text, standard["has_levels"], name)}})
    said = f"Recorded the row for {_quoted(s['name'] for s in standards)}." + _cell_said(_standards_cell(included_text, standards[0]["has_levels"], name))
    if not exact:
        said += f" The document words the row '{name}', which no template prints that way. It was read as that standard."
    return said


def record_criteria_heading(db, report_id, heading_text: str, page: Optional[int] = None,
                            notes_label_printed: bool = False, notes: Optional[str] = None) -> str:
    """Record one heading the document prints over a group of criteria rows, and the notes printed under it.

    Call it before the rows under the heading. The rows may be set out as a table, a list or prose.

    Args:
        heading_text: The heading as printed, such as "Table 1: Success Criteria, Level A" or "Chapter 5: Software".
        page: The page the heading is printed on.
        notes_label_printed: True when a "Notes" label follows the heading, with or without text after it.
        notes: The text after that "Notes" label, when there is any.
    """
    heading = (heading_text or "").strip()
    if not heading:
        return "Nothing written: the heading is blank."
    if _section(db, report_id, heading):
        return f"Nothing written. The heading '{heading}' is already recorded. Pass the same heading_text with each row under it."
    n = run(db, REPORT_LINES, {"report_id": report_id})[0]["sections"] + 1
    section_id = f"{report_id}|section|{n}"
    props = {**_present(heading_text=heading, page=page, notes=notes), "position": n, "notes_label_found": bool(notes_label_printed)}
    run(db, ADD_SECTION, {"report_id": report_id, "id": section_id, "props": props})
    categories = _categories_named(db, heading)
    if not categories:
        return (f"Recorded the heading '{heading}'. It names no conformance category of the catalog. Rows under it are still "
                "looked up by their number across every standard.")
    run(db, ADD_PRESENTS, {"id": section_id, "categories": categories})
    held = {k["id"]: f"{k['name']} ({k['family']})" for k in run(db, CATEGORIES)}
    return f"Recorded the heading '{heading}'. It names {_quoted(held[c] for c in categories)}."


# ---- criteria rows ---------------------------------------------------------

def record_reported_result(db, report_id, number: str, criterion_text: str, conformance_text: Optional[str] = None,
                           remarks_text: Optional[str] = None, page: Optional[int] = None,
                           heading_text: Optional[str] = None, best_fit: Optional[List[str]] = None) -> str:
    """Record the result one criteria row reports for one criterion. One call writes one result.

    A cell that answers for each component, such as "Web: Supports Electronic Docs: Partially Supports", is still one row
    and one call. Pass the whole cell. The function reads each level from it.

    Args:
        number: The criterion number the row prints, such as "1.4.3" or "302.1".
        criterion_text: The whole criteria cell as printed.
        conformance_text: The conformance level cell as printed, whole. Never reword it.
        remarks_text: The remarks and explanations cell as printed. Leave it out when the cell is empty.
        page: The page the row starts on.
        heading_text: The heading the row is printed under, exactly as passed to record_criteria_heading.
        best_fit: Leave it out. Pass it only when this function answers that it cannot read a level and asks for it.
    """
    if (conformance_text or "").strip().lower() == NOT_EVALUATED:
        return "Nothing written. This row says the criterion was not evaluated. Call record_not_evaluated for it."
    section = _section(db, report_id, heading_text)
    found, held = _settle(db, report_id, number, section, criterion_text)
    if not held:
        return f"Nothing written. No standard in the catalog holds a criterion numbered '{number}'. Call record_unmatched_row for this row."
    if not found:
        answers, refusal = _read_cell(db, conformance_text, best_fit)
        return refusal or (_ambiguous(db, report_id, number, held, section, criterion_text, conformance_text, remarks_text, page, answers)
                           + _no_heading(heading_text, section))
    if found["result_id"] or found["declared"]:
        return _already(number, found)
    short = _shortened(db, report_id, found, criterion_text)
    if short:
        return short
    result_id = f"{report_id}|{found['criterion_id']}|all"
    claim, placed = _placement(section, found)
    template_row, instruction = _template_row(db, found["criterion_id"], conformance_text)
    answers, refusal = ([], None) if template_row else _read_cell(db, conformance_text, best_fit)
    if refusal:
        return refusal
    kept = _present(template_row=template_row, template_row_text=conformance_text.strip()) if template_row else {}
    run(db, ADD_RESULT, {"report_id": report_id, "criterion_id": found["criterion_id"], "result_id": result_id, "standing": UNSET,
                         "claim": claim, "section_id": section["id"] if section else None,
                         "props": {**_present(remarks_text=remarks_text, page=page,
                                              criteria_cell_text=(criterion_text or "").strip() or None), **kept}})
    if template_row:
        # The cell holds the template's own text for a row that takes no answer, so no conformance level is claimed.
        differs = ""
        if not _as_printed(conformance_text, instruction):
            run(db, COUNT_UP_DEVIATION, {"id": _deviation(db, report_id, "template_text_wording", conformance_text.strip(),
                                                          printed_text=conformance_text.strip(), expected_text=instruction)})
            differs = f" The template words it '{_flat(instruction)}', and that is noted as a deviation (template_text_wording)."
        return (f"Recorded the row for {number} ({found['family']}: {found['name']}). The conformance cell prints the template's own "
                f"text for a {template_row} row, so no conformance level is claimed." + differs + placed
                + _cell_check(db, report_id, found, criterion_text, page, result_id) + _no_heading(heading_text, section))
    return (f"Recorded the result for {number} ({found['family']}: {found['name']})." + placed
            + _claim(db, report_id, result_id, conformance_text, answers)
            + _instruction_check(db, report_id, found, conformance_text, answers, page, result_id)
            + _cell_check(db, report_id, found, criterion_text, page, result_id) + _no_heading(heading_text, section))


def record_not_evaluated(db, report_id, number: str, criterion_text: str, conformance_text: str,
                         remarks_text: Optional[str] = None, page: Optional[int] = None,
                         heading_text: Optional[str] = None) -> str:
    """Record that one criteria row says the criterion was not evaluated. Such a row reports no result.

    Args:
        number: The criterion number the row prints, such as "1.4.3".
        criterion_text: The whole criteria cell as printed.
        conformance_text: The conformance level cell as printed. It must say "Not Evaluated".
        remarks_text: The remarks and explanations cell as printed. Leave it out when the cell is empty.
        page: The page the row starts on.
        heading_text: The heading the row is printed under, exactly as passed to record_criteria_heading.
    """
    text = (conformance_text or "").strip()
    if text.lower() != NOT_EVALUATED:
        return f"Nothing written. '{text}' does not say 'Not Evaluated'. Call record_reported_result for this row."
    section = _section(db, report_id, heading_text)
    found, held = _settle(db, report_id, number, section, criterion_text)
    if not held:
        return f"Nothing written. No standard in the catalog holds a criterion numbered '{number}'. Call record_unmatched_row for this row."
    if not found:
        return (_ambiguous(db, report_id, number, held, section, criterion_text, conformance_text, remarks_text, page,
                           _read_cell(db, conformance_text)[0]) + _no_heading(heading_text, section))
    if found["result_id"] or found["declared"]:
        return _already(number, found)
    short = _shortened(db, report_id, found, criterion_text)
    if short:
        return short
    claim, placed = _placement(section, found)
    run(db, ADD_NOT_EVALUATED, {"report_id": report_id, "criterion_id": found["criterion_id"], "standing": UNSET, "printed_text": text,
                                "props": {**claim, **_present(remarks_text=remarks_text, page=page,
                                                              criteria_cell_text=(criterion_text or "").strip() or None,
                                                              heading_text=heading_text if section else None)}})
    said = f"Recorded that {number} ({found['family']}: {found['name']}) is declared not evaluated." + placed
    if text != "Not Evaluated":
        run(db, COUNT_UP_DEVIATION, {"id": _deviation(db, report_id, "term_wording", text, printed_text=text, expected_text="Not Evaluated")})
        said += (f" The conformance cell prints '{text}'. The template writes this level 'Not Evaluated'. "
                 "The printed wording is kept and noted as a deviation (term_wording).")
    return said + _cell_check(db, report_id, found, criterion_text, page) + _no_heading(heading_text, section)


def record_unmatched_row(db, report_id, criterion_text: str, conformance_text: Optional[str] = None,
                         remarks_text: Optional[str] = None, page: Optional[int] = None, number: Optional[str] = None,
                         heading_text: Optional[str] = None, best_fit: Optional[List[str]] = None) -> str:
    """Record one criteria row that has no criterion of its own in any standard.

    Use it for a row with no criterion number, a row whose number no standard holds, and a row that
    repeats a criterion already recorded. Call it only after record_reported_result or record_not_evaluated
    says to, or when the row prints no number.

    Args:
        criterion_text: The whole criteria cell as printed.
        conformance_text: The conformance level cell as printed, whole. Never reword it.
        remarks_text: The remarks and explanations cell as printed. Leave it out when the cell is empty.
        page: The page the row starts on.
        number: The criterion number the row prints, when it prints one.
        heading_text: The heading the row is printed under, exactly as passed to record_criteria_heading.
        best_fit: Leave it out. Pass it only when this function answers that it cannot read a level and asks for it.
    """
    section = _section(db, report_id, heading_text)
    found, held = _settle(db, report_id, number, section, criterion_text) if (number or "").strip() else (None, [])
    if found and not (found["result_id"] or found["declared"]):
        return (f"Nothing written. The catalog holds criterion {number} ({found['family']}: {found['name']}) and nothing is "
                "recorded for it yet. Call record_reported_result or record_not_evaluated for this row.")
    answers, refusal = _read_cell(db, conformance_text, best_fit)
    if refusal:
        return refusal
    result_id, n = _unmatched_result(db, report_id, section, remarks_text, page, criterion_text)
    printed = (criterion_text or "").strip() or (number or "").strip() or "(blank Criteria cell)"
    if found:
        _deviation(db, report_id, "repeated_criterion", f"{found['criterion_id']}|{n}", criterion_id=found["criterion_id"],
                   result_id=result_id, page=page, printed_text=printed)
        said = (f"Recorded the row. Criterion {number} already has a row, so this one is kept as a second row with no criterion "
                "of its own and noted as a deviation (repeated_criterion).")
    else:
        _deviation(db, report_id, "unmatched_row", str(n), result_id=result_id, page=page, printed_text=printed)
        said = (f"Recorded the row. No standard in the catalog holds a criterion for '{_flat(printed)[:120]}', so the row is kept "
                "with no criterion of its own and noted as a deviation (unmatched_row).")
    return said + _claim(db, report_id, result_id, conformance_text, answers) + _no_heading(heading_text, section)


# ---- is the text printed? ---------------------------------------------------

# The document's text for each report being read, as letters and digits only, and every run of PRINTED_RUN of them.
DOCUMENT = {}
# How often a value was refused, and the values let through after that, for each report.
REFUSED = {}
LET_THROUGH = {}


def _plain(text):
    """A text as its letters and digits only, in lower case. Spacing, punctuation, list marks and line breaks are set aside."""
    return "".join(ch for ch in (text or "").lower() if ch.isalnum())


def note_document_text(report_id, text):
    """Keep the document's text for the printed-text check. Stage 01 calls it before the model reads."""
    flat = _plain(re.sub(r"\[page \d+\]", "", text or ""))
    DOCUMENT[report_id] = (flat, {flat[at:at + PRINTED_RUN] for at in range(len(flat) - PRINTED_RUN + 1)})
    REFUSED[report_id], LET_THROUGH[report_id] = {}, set()


def _unprinted(report_id, value):
    """The words of a value the document does not print, as the value prints them. Empty when the document prints all of it.

    The value may join lines, cells or pages of the document. Every run of PRINTED_RUN letters and digits in it must be
    in the document. A shorter stretch between two such runs passes when the document holds it at all, so a short
    joining word the reader adds is not caught. A phrase the reader writes is.
    """
    if report_id not in DOCUMENT:
        return []
    flat, runs = DOCUMENT[report_id]
    at_in_value = [at for at, ch in enumerate(value) if ch.isalnum()]
    letters = _plain(value)
    if len(letters) < PRINTED_RUN:
        return [] if letters in flat else [value.strip()]
    covered = [False] * len(letters)
    for at in range(len(letters) - PRINTED_RUN + 1):
        if letters[at:at + PRINTED_RUN] in runs:
            covered[at:at + PRINTED_RUN] = [True] * PRINTED_RUN
    missing, at = [], 0
    while at < len(letters):
        if covered[at]:
            at += 1
            continue
        end = at
        while end < len(letters) and not covered[end]:
            end += 1
        if end - at >= PRINTED_RUN or letters[at:end] not in flat:
            # Widen the stretch to whole words of the value, so the reader is shown words and not pieces of them.
            first, last = at_in_value[at], at_in_value[end - 1]
            while first > 0 and not value[first - 1].isspace():
                first -= 1
            while last + 1 < len(value) and not value[last + 1].isspace():
                last += 1
            missing.append(_flat(value[first:last + 1]))
        at = end
    return missing


def not_printed(db, report_id, function_name, values):
    """Refuse a call that passes, as printed text, words the document does not print. None when the call may go on.

    A value refused PRINTED_REFUSALS times is let through, and an Omission says the graph holds words the text does not.
    """
    for name, value in values.items():
        if not name.endswith("_text") or name in OWN_WORDS or not isinstance(value, str) or not value.strip():
            continue
        key = _plain(value)
        if key in LET_THROUGH.get(report_id, ()):
            continue
        missing = _unprinted(report_id, value)
        if not missing:
            continue
        shown = "; ".join(f"'{part[:160]}'" for part in missing[:4]) + (f" and {len(missing) - 4} more" if len(missing) > 4 else "")
        count = REFUSED[report_id][key] = REFUSED[report_id].get(key, 0) + 1
        if count > PRINTED_REFUSALS:
            LET_THROUGH[report_id].add(key)
            note_omission(db, report_id, NOT_IN_DOCUMENT, f"{function_name}, {name}: {shown}",
                          f"The reader passed these words as printed {count} times and the document's text does not hold them.")
            continue
        return (f"Nothing written. {name} holds words the document does not print: {shown}. Pass the text as the document "
                "prints it, whole, with nothing added, summarised or left out. A '...' or a note of your own in place of "
                "printed text is refused.")
    return None


def _shortened(db, report_id, found, criterion_text):
    """Refuse a criteria cell passed short of what the document prints. None when the cell may go on.

    The cell is short when a template's cell starts with it and the document prints the template's next words right
    after it. A cell refused PRINTED_REFUSALS times is let through, and the difference is then noted as a deviation.
    """
    if report_id not in DOCUMENT:
        return None
    flat, _ = DOCUMENT[report_id]
    passed = _plain(criterion_text)
    for text in run(db, TEMPLATE_TEXTS, {"criterion_id": found["criterion_id"]}):
        whole = _plain(text["text"])
        more = whole[len(passed):len(passed) + 2 * PRINTED_RUN]
        if not passed or not whole.startswith(passed) or len(more) < PRINTED_RUN or passed + more not in flat:
            continue
        count = REFUSED[report_id][("cell", passed)] = REFUSED[report_id].get(("cell", passed), 0) + 1
        if count > PRINTED_REFUSALS:
            return None
        rest = _flat(text["text"][len(criterion_text.strip()):])[:80]
        return (f"Nothing written. The criteria cell is passed as '{_flat(criterion_text)}'. The document prints more in that cell, "
                f"starting '{rest}'. Pass the whole cell, with every line printed under the name.")
    return None


# ---- the end ---------------------------------------------------------------

def _matched(db, report_id, version_text):
    """The template whose response rows best fit the answer rows the document prints: (edition row, reason). None when it prints none."""
    rows = run(db, ROWS_FOR_CRITERIA, {"report_id": report_id})[0]
    claimed = rows["claimed"] + rows["not_answered"]
    if not claimed:
        return None, "The document prints no answer row for any criterion, so no template can be fitted to it."
    fits = run(db, FIT, {"report_id": report_id})
    same_version = [f for f in fits if _key(f["version"]) == _key(version_text)]
    if same_version:
        pool, among = same_version, f"the templates of version {same_version[0]['version']}, which the document prints"
    else:
        pool, among = fits, "every template, because the document prints no version the catalog holds"
    for f in pool:
        f["score"] = f["answered"] / (f["asked"] + claimed - f["answered"])
    best = sorted(pool, key=lambda f: (f["score"], f["version"], f["id"]))[-1]
    return best, (f"Of {among}, {best['id']} fits best. The document prints an answer row for {claimed} criteria. That template "
                  f"asks for {best['asked']} answers, and the document prints a row for {best['answered']} of them.")


def _name_words(text):
    return [word for word in re.findall(r"[a-z0-9]+", (text or "").lower()) if word not in COMPANY_WORDS]


def _authorship(db, report_id):
    """Who evaluated the product, from the evaluator items and the owner's name: (the value or None, the outside evaluator or None, the reason)."""
    evaluators = [row["printed_text"] for row in run(db, EVALUATORS, {"report_id": report_id})]
    if not evaluators:
        return NOT_NAMED, None, "The document names no evaluator."
    owner = (run(db, OWNER, {"report_id": report_id}) or [{}])[0].get("name")
    owner_words = _name_words(owner)
    outside, unsettled = [], []
    for printed in evaluators:
        if OWN_TEAM.search(printed) or (owner_words and set(owner_words) <= set(_name_words(printed))):
            continue
        (outside if owner_words else unsettled).append(printed)
    named = _quoted(evaluators)
    if outside:
        return THIRD_PARTY, outside[0], (f"The document names the evaluator {named}. The product's owner is '{owner}', "
                                         f"and '{outside[0]}' does not hold that name.")
    if unsettled:
        return None, None, (f"The document names the evaluator {named} and no owner of the product, so the two cannot be compared.")
    return VENDOR_STAFF, None, (f"The document names the evaluator {named}, which is the product's owner"
                                f"{f' {owner!r}' if owner else ''} or the owner's own team.")


ROW_BLANK = terms.value("LEAVES_UNCLAIMED.row", "blank")
ROW_TEMPLATE_TEXT = terms.value("LEAVES_UNCLAIMED.row", "template_text")
ROW_NO_LEVEL = terms.value("LEAVES_UNCLAIMED.row", "no_level_stated")
ROW_NOT_PRINTED = terms.value("LEAVES_UNCLAIMED.row", "not_printed")


def _unclaimed(db, report_id, template_id):
    """Record each criterion a template asks an answer for that the report gives none for, with what its row prints.

    A row is blank, holds the template's own text, holds other words that state no level, or is not printed. Stage 02
    adds what else in the document speaks to the criterion. Every count of unanswered criteria reads these edges.
    """
    rows = []
    for c in run(db, UNCLAIMED, {"report_id": report_id, "edition_id": template_id}):
        cell = (c["cell"] or "").strip()
        row = ROW_NOT_PRINTED if not c["printed"] else ROW_BLANK if not cell else ROW_TEMPLATE_TEXT if _template_text(db, cell) else ROW_NO_LEVEL
        rows.append({"criterion_id": c["criterion_id"], "row": row})
    for at in range(0, len(rows), 100):
        run(db, ADD_UNCLAIMED, {"report_id": report_id, "rows": rows[at:at + 100]})
    return len(rows)


TABLE = terms.value("CategoryLayout.printed_as", "table")
HEADING_ONLY = terms.value("CategoryLayout.printed_as", "heading_only")
NOT_PRINTED = terms.value("CategoryLayout.printed_as", "not_printed")


def _omitted(db, report_id, template_id):
    """Record how the document prints each category of a template, note each answer row it leaves out, and say how many.

    Each category gets a CategoryLayout: a table when the document prints any of its answer rows, a heading only when
    it prints the heading and no row, and not printed when it prints neither. The deviations are written from that.
    A row left out of a table is one deviation for its criterion. A heading printed with no row under it is one
    deviation for the category, and so is a category the document does not print at all. Each of the last two carries
    the number of rows it stands for.
    """
    rows = under_heading = in_parts = parts = 0
    for k in run(db, OMITTED, {"report_id": report_id, "edition_id": template_id}):
        missing = [m for m in k["missing"] if m]
        printed_as = TABLE if k["printed_rows"] else HEADING_ONLY if k["headed"] else NOT_PRINTED
        run(db, ADD_LAYOUT, {"report_id": report_id, "category_id": k["category"], "props": {
            "printed_as": printed_as, "rows_asked": k["printed_rows"] + len(missing), "rows_printed": k["printed_rows"]}})
        if not missing:
            continue
        if printed_as == TABLE:
            rows += len(missing)
            for m in missing:
                _deviation(db, report_id, "row_omitted", m["id"], criterion_id=m["id"], expected_text=m["text"])
        elif printed_as == HEADING_ONLY:
            under_heading += len(missing)
            _deviation(db, report_id, "row_omitted", k["category"], expected_text=k["heading"], count=len(missing))
        else:
            in_parts, parts = in_parts + len(missing), parts + 1
            _deviation(db, report_id, "section_omitted", k["category"], expected_text=k["heading"], count=len(missing))
    return (f" Of the criteria with no row, {rows} are left out of a table the document prints, {under_heading} are under a "
            f"heading printed with no rows, and {in_parts} are in {parts} part{'s' if parts != 1 else ''} of the template the "
            "document does not print. Each is noted as a deviation (row_omitted, section_omitted).")


def _finish(db, report_id):
    """Say that the whole document has been read and recorded. Call it once, last.

    From then on, anything not recorded counts as something the document does not print.
    Do not call it if any part of the document could not be read.
    """
    declared, lines = _declared(db, report_id)
    printed = f"edition '{lines['edition'] or '(none recorded)'}', version '{lines['version'] or '(none recorded)'}'"
    said = "The report is marked as read in full."
    if declared:
        run(db, LINK_DECLARED, {"report_id": report_id, "edition_id": declared["id"]})
        reason = f"The document prints {printed}, which names the {declared['id']} template."
        if lines["edition"] != declared["name"] or lines["version"] != declared["version"]:
            _deviation(db, report_id, "edition_line_wording", "edition",
                       printed_text=f"{lines['edition']}, VPAT version {lines['version']}",
                       expected_text=f"{declared['name']}, VPAT version {declared['version']}")
            reason += " The template words it differently, and that is noted as a deviation (edition_line_wording)."
    else:
        reason = (f"The document prints {printed}. An edition line and a version that together name one template of the catalog "
                  "are needed, so no template is declared.")
    said += " " + reason
    decisions.record(db, report_id, STAGE, "declared_template", decided=declared["id"] if declared else "none", reason=reason,
                     made_by=PROGRAM, printed_text=" | ".join(t for t in (lines["edition"], lines["version"]) if t))

    best, why = _matched(db, report_id, lines["version"])
    if best:
        run(db, LINK_MATCHED, {"report_id": report_id, "edition_id": best["id"]})
    decisions.record(db, report_id, STAGE, "matched_template", decided=best["id"] if best else "none", reason=why, made_by=PROGRAM)
    said += " " + why

    # Each claim's standing is measured against the template the document names. With none named, it stays as written.
    for statement in (STANDING_OF_RESULTS, STANDING_OF_NOT_EVALUATED, STANDING_OF_STANDARDS):
        run(db, statement, {"report_id": report_id})
    standings = run(db, STANDINGS, {"report_id": report_id})[0]["standings"]
    if declared:
        inside, outside = standings.count(IN_TEMPLATE), standings.count(OUTSIDE_TEMPLATE)
        said += f" Rows printed for criteria: {len(standings)}, {inside} asked for by the declared template, {outside} outside it."
    rows = run(db, ROWS_FOR_CRITERIA, {"report_id": report_id})[0]
    said += (f" Criteria claimed: {rows['claimed']}. Criteria with a row that gives no answer: {rows['not_answered']}. "
             f"Rows that keep the template's own text and take no answer: {rows['template_text']}.")
    measured = declared or best
    if measured:
        unreported = run(db, UNREPORTED, {"report_id": report_id, "edition_id": measured["id"]})[0]
        said += (f" Measured against the {'declared' if declared else 'best fitting'} template {measured['id']}, "
                 f"{unreported['n']} criteria it asks an answer for have no claim: {unreported['no_row']} have no row, and "
                 f"{unreported['n'] - unreported['no_row']} have a row that gives no answer.")
        said += _omitted(db, report_id, measured["id"])
        _unclaimed(db, report_id, measured["id"])
    else:
        said += (" No template of the catalog fits the document, so the criteria it leaves out cannot be counted. Their number is "
                 "not known. It is not zero.")
    authorship, evaluator, why = _authorship(db, report_id)
    if authorship:
        run(db, SET_REPORT_TEXT, {"report_id": report_id, "props": {"authorship": authorship}})
    if evaluator:
        run(db, ADD_EVALUATOR, {"report_id": report_id, "name": evaluator})
    decisions.record(db, report_id, STAGE, "authorship", decided=authorship or "none", reason=why, made_by=PROGRAM)
    said += f" Authorship: {authorship or 'not settled'}. {why}"
    # A reading with a part left unrecorded is not a full reading: absence proves nothing for that part.
    omissions = run(db, OMISSIONS, {"report_id": report_id})
    gaps = [o for o in omissions if o["kind"] in GAP_KINDS]
    status = PARSED_WITH_GAPS if gaps else PARSED
    if gaps:
        said = said.replace("The report is marked as read in full.",
                            f"The report is marked as read with {len(gaps)} part{'s' if len(gaps) != 1 else ''} left unrecorded "
                            f"({status}). Nothing is concluded from the absence of those parts.", 1)
    if len(omissions) > len(gaps):
        said += f" {len(omissions) - len(gaps)} part{'s' if len(omissions) - len(gaps) != 1 else ''} of the document that no function takes {'are' if len(omissions) - len(gaps) != 1 else 'is'} noted."
    decisions.record(db, report_id, STAGE, "read_status", decided=status, made_by=PROGRAM,
                     reason=(f"The reader finished and declared {len(gaps)} part{'s' if len(gaps) != 1 else ''} left unrecorded: "
                             + "; ".join(_flat(o["what_text"])[:120] for o in gaps) + "." if gaps
                             else "The reader finished and declared no part left unrecorded that a function takes."))
    run(db, FINISH, {"report_id": report_id, "status": status})
    return said


# ---- the product, the terms, the reading notes and the sample ---------------

DIGITAL_PRODUCTS = REPORT + """
    MATCH (r)-[:DESCRIBES]->(:ProductName)-[:HAS_DIGITAL_PRODUCT]->(d:DigitalProduct)
    RETURN d.id AS id, d.printed_text AS printed_text ORDER BY d.position"""
ADD_DIGITAL_PRODUCT = REPORT + """
    MATCH (r)-[:DESCRIBES]->(n:ProductName)
    WITH n, COUNT { (n)-[:HAS_DIGITAL_PRODUCT]->(:DigitalProduct) } AS held
    CREATE (n)-[:HAS_DIGITAL_PRODUCT]->(d:DigitalProduct {id: $p.report_id + '|digital-product|' + toString(held + 1), position: held + 1})
    SET d += $p.props RETURN d.id AS id"""
TERM_TEXTS = """
    MATCH (e:Template)-[d:DEFINES_TERM]->(:ConformanceTerm {name: $p.name})
    RETURN e.id AS edition, e.template_version AS version, d.template_text AS text"""
STATE_TERM = REPORT + """
    MATCH (t:ConformanceTerm {name: $p.name})
    MERGE (r)-[s:STATES_TERM]->(t) SET s += $p.props RETURN count(s) AS n"""
TEMPLATE_NOTES = """
    MATCH (e:Template)-[:INCLUDES_NOTE]->(n:TemplateNote {kind: $p.kind})
    RETURN e.id AS edition, e.template_version AS version, n.id AS id, n.text AS text"""
READING_NOTES = REPORT + "MATCH (r)-[:HAS_READING_NOTE]->(n:ReadingNote) RETURN n.id AS id, n.printed_text AS printed_text"
ADD_READING_NOTE = REPORT + """
    WITH r, COUNT { (r)-[:HAS_READING_NOTE]->(:ReadingNote) } AS held
    CREATE (r)-[:HAS_READING_NOTE]->(n:ReadingNote {id: $p.report_id + '|reading-note|' + toString(held + 1), position: held + 1})
    SET n += $p.props RETURN n.id AS id"""
FOLLOW_NOTE = """
    MATCH (n:ReadingNote {id: $p.id}), (t:TemplateNote {id: $p.template_id})
    MERGE (n)-[:FOLLOWS_NOTE]->(t) RETURN count(t) AS n"""
SAMPLE_SET = METHODS + """
    MERGE (s:SampleSet {id: $p.report_id + ':sample-set'})
    MERGE (m)-[:EVALUATED]->(s) """
SET_SAMPLE_SET = SAMPLE_SET + "SET s += $p.props RETURN count(s) AS n"
VIEWS = REPORT + """
    MATCH (r)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(:SampleSet)-[:INCLUDES]->(v:View)
    RETURN v.id AS id, v.printed_text AS printed_text, v.group_text AS group_text"""
ADD_VIEW = SAMPLE_SET + """
    WITH s, COUNT { (s)-[:INCLUDES]->(:View) } AS held
    CREATE (s)-[i:INCLUDES {position: held + 1}]->(v:View {id: $p.report_id + '|view|' + toString(held + 1)})
    SET v += $p.props, i += $p.sample RETURN v.id AS id, i.position AS n"""
PLACE_VIEW = """
    MATCH (d:DigitalProduct {id: $p.product_id}), (v:View {id: $p.view_id})
    MERGE (d)-[:HAS_VIEW]->(v) RETURN count(v) AS n"""
PROCESSES = REPORT + """
    MATCH (r)-[:DISCLOSES]->(:EvaluationMethods)-[:EVALUATED]->(:SampleSet)-[:INCLUDES_PROCESS]->(x:Process)
    RETURN x.id AS id, x.printed_text AS printed_text"""
ADD_PROCESS = SAMPLE_SET + """
    WITH s, COUNT { (s)-[:INCLUDES_PROCESS]->(:Process) } AS held
    CREATE (s)-[:INCLUDES_PROCESS]->(x:Process {id: $p.report_id + '|process|' + toString(held + 1), position: held + 1})
    SET x += $p.props RETURN x.id AS id"""
ADD_STEP = """
    MATCH (x:Process {id: $p.process_id}), (v:View {id: $p.view_id})
    WITH x, v, COUNT { (x)-[:HAS_STEP]->(:View) } AS held
    CREATE (x)-[h:HAS_STEP {position: held + 1}]->(v) SET h += $p.props RETURN h.position AS n"""

def _words(text):
    """Text with everything but letters and digits taken out, for telling a difference in wording from one in list marks and spacing."""
    return re.sub(r"[^a-z0-9]+", "", (text or "").lower())


def _one_of(name, value, allowed):
    """Why the value is refused, or None. No value is no refusal."""
    if value is not None and value not in allowed:
        return f"Nothing written: {name} must be one of {_quoted(allowed)}, and '{value}' is not. Leave it out when the document does not say."
    return None


def _held(rows, text):
    """The row whose printed text is the same but for spacing and capitals, or None."""
    return next((row for row in rows if _key(row["printed_text"]) == _key(text)), None)


@terms.from_schema(kind="DigitalProduct.kind")
def record_digital_product(db, report_id, printed_text: str, kind: Optional[str] = None) -> str:
    """Record one version of the product that the document reports on as a thing of its own.

    A report that answers separately for "Web" and "Mobile App" has two. Call it once for each version the document
    names. Make no call when the document names no separate version: the product as a whole is then recorded for you.

    Args:
        printed_text: The version as the document names it, such as "Web" or "Mobile App".
        kind: What kind of product the document says it is: {{list DigitalProduct.kind}}. Leave it out when the document does not say. Do not work it out from the product's name.
    """
    if not (printed_text or "").strip():
        return "Nothing written: printed_text is blank."
    refused = _one_of("kind", kind, PRODUCT_KINDS)
    if refused:
        return refused
    if _held(run(db, DIGITAL_PRODUCTS, {"report_id": report_id}), printed_text):
        return f"Nothing written: the version '{printed_text.strip()}' is already recorded."
    run(db, ADD_DIGITAL_PRODUCT, {"report_id": report_id, "props": _present(printed_text=printed_text, kind=kind)})
    return f"Recorded the version '{printed_text.strip()}' of the product."


def record_term_definition(db, report_id, term: str, printed_text: str, page: Optional[int] = None) -> str:
    """Record how the document defines one conformance term, from its "Terms" section. One call for each term defined.

    Args:
        term: The term as printed, such as "Supports" or "Partially Supports".
        printed_text: The definition as printed, without the term and the colon before it.
        page: The page it is printed on.
    """
    if not (term or "").strip() or not (printed_text or "").strip():
        return "Nothing written: the term or its definition is blank."
    found = run(db, FIND_TERM, {"text": term.strip()})
    said = ""
    if not found:
        run(db, ADD_TERM, {"text": term.strip(), "family": _family(term, [row["name"] for row in run(db, TEMPLATE_TERMS)])})
        name = term.strip()
        said = f" '{name}' is not one of the template's terms, so it is added as a term of the document's own."
    else:
        name = found[0]["name"]
    run(db, STATE_TERM, {"report_id": report_id, "name": name, "props": _present(printed_text=printed_text, page=page)})
    texts = run(db, TERM_TEXTS, {"name": name})
    declared, _ = _declared(db, report_id)
    own = [t for t in texts if declared and t["edition"] == declared["id"]]
    if texts and not any(_words(t["text"]) == _words(printed_text) for t in (own or texts)):
        expected = (own or sorted(texts, key=lambda t: (t["version"], t["edition"])))[-1]
        _deviation(db, report_id, "term_definition_differs", _key(name), page=page, printed_text=printed_text.strip(),
                   expected_text=expected["text"])
        said += (f" The {expected['edition']} template defines it as '{expected['text']}'. "
                 "The difference is noted as a deviation (term_definition_differs).")
    return f"Recorded the definition of '{name}'." + said


@terms.from_schema(kind="ReadingNote.kind")
def record_reading_note(db, report_id, kind: str, printed_text: str, heading_text: Optional[str] = None,
                        page: Optional[int] = None) -> str:
    """Record one piece of text that tells the reader how to read the report. One call for each note.

    These sit outside the tables, often under a heading such as "WCAG 2.2 Report". They are not the "Notes" under a
    criteria heading, which go with record_criteria_heading, and not the front page "Notes".

    Args:
        kind: One of:
            {{values ReadingNote.kind}}
        printed_text: The note as printed, in full, with its list kept.
        heading_text: The heading the note is printed under, as printed.
        page: The page it is printed on.
    """
    refused = _one_of("kind", kind, NOTE_KINDS)
    if refused or kind is None:
        return refused or f"Nothing written: kind must be one of {_quoted(NOTE_KINDS)}."
    if not (printed_text or "").strip():
        return "Nothing written: printed_text is blank."
    if next((n for n in run(db, READING_NOTES, {"report_id": report_id}) if _words(n["printed_text"]) == _words(printed_text)), None):
        return "Nothing written: that note is already recorded."
    note_id = run(db, ADD_READING_NOTE, {"report_id": report_id, "props": _present(
        kind=kind, printed_text=printed_text, heading_text=heading_text, page=page)})[0]["id"]
    said = f"Recorded the {kind} note."
    templates = run(db, TEMPLATE_NOTES, {"kind": kind}) if kind != OTHER_NOTE else []
    declared, _ = _declared(db, report_id)
    own = [t for t in templates if declared and t["edition"] == declared["id"]]
    same = next((t for t in (own or templates) if _words(t["text"]) == _words(printed_text)), None)
    if same:
        run(db, FOLLOW_NOTE, {"id": note_id, "template_id": same["id"]})
        said += f" It is worded as the template's note is ({same['edition']})."
    elif own:
        run(db, FOLLOW_NOTE, {"id": note_id, "template_id": own[0]["id"]})
        _deviation(db, report_id, "reading_note_differs", note_id.split("|")[-1], page=page, printed_text=printed_text.strip(),
                   expected_text=own[0]["text"])
        said += (f" The {declared['id']} template words its {kind} note differently. "
                 "The difference is noted as a deviation (reading_note_differs).")
    return said


def record_sample_set(db, report_id, printed_text: Optional[str] = None, random_selection_text: Optional[str] = None,
                      page: Optional[int] = None) -> str:
    """Record the sentence that says what was sampled, such as "A representative set of 4 pages, 67 components and 3 videos".

    Then record each thing the sample lists with record_view.

    Args:
        printed_text: The sentence that states the sample, as printed.
        random_selection_text: What the document says about choosing samples at random, as printed. Leave it out when it says nothing.
        page: The page it is printed on.
    """
    props = _present(printed_text=printed_text, random_selection_text=random_selection_text, page=page)
    if not props:
        return "Nothing written: nothing was passed."
    run(db, SET_SAMPLE_SET, {"report_id": report_id, "props": props})
    return "Recorded the sample statement. Now record each page, view, component or video the sample lists with record_view."


@terms.from_schema(kind="View.kind", selection="INCLUDES.selection", reasons="INCLUDES.reasons")
def record_view(db, report_id, printed_text: str, kind: Optional[str] = None, locator_text: Optional[str] = None,
                group_text: Optional[str] = None, digital_product_text: Optional[str] = None,
                selection: Optional[str] = None, reasons: Optional[List[str]] = None, page: Optional[int] = None) -> str:
    """Record one thing the document lists as evaluated: a page, a screen, a document, a component or a video.

    One call for each entry, in the order printed. A list of 70 entries is 70 calls. Record an entry that is printed
    twice once. Say what kind of thing an entry is only when the document says so, for instance by listing it under
    "Videos". When pages and components are listed together with nothing to tell them apart, leave the kind out.

    Args:
        printed_text: The entry as printed, such as "Dashboard" or "Video: 7.2.1: Language Acquisition".
        kind: What the document says the entry is. Leave it out when the document does not say. One of:
            {{values View.kind}}
        locator_text: How the document identifies it, as printed: a web address, the path of actions that leads to it, or a file name.
        group_text: The label the entry is printed under, such as "Webpages/Components" or "Videos".
        digital_product_text: The version of the product the document says the entry belongs to, as you recorded it with record_digital_product. Leave it out when the document does not say.
        selection: How it came into the sample, when the document says: {{list INCLUDES.selection}}.
        reasons: Why it was chosen, when the document says. Any of {{list INCLUDES.reasons}}.
        page: The page it is printed on.
    """
    if not (printed_text or "").strip():
        return "Nothing written: printed_text is blank."
    refused = _one_of("kind", kind, VIEW_KINDS) or _one_of("selection", selection, SELECTIONS) or next(
        (_one_of("reasons", reason, REASONS) for reason in reasons or [] if reason not in REASONS), None)
    if refused:
        return refused
    product = None
    if (digital_product_text or "").strip():
        product = _held(run(db, DIGITAL_PRODUCTS, {"report_id": report_id}), digital_product_text)
        if not product:
            return (f"Nothing written: no version '{digital_product_text.strip()}' is recorded. "
                    "Record it with record_digital_product first, or leave digital_product_text out.")
    group = (group_text or "").strip()
    if next((v for v in run(db, VIEWS, {"report_id": report_id})
             if _key(v["printed_text"]) == _key(printed_text) and (v["group_text"] or "") == group), None):
        return f"Nothing written: '{printed_text.strip()}' is already recorded."
    made = run(db, ADD_VIEW, {"report_id": report_id,
                              "props": _present(printed_text=printed_text, kind=kind, locator_text=locator_text, group_text=group, page=page),
                              "sample": {**_present(selection=selection), **({"reasons": reasons} if reasons else {})}})[0]
    if product:
        run(db, PLACE_VIEW, {"product_id": product["id"], "view_id": made["id"]})
    return f"Recorded view {made['n']} of the sample: {printed_text.strip()}." + (f" It belongs to '{product['printed_text']}'." if product else "")


def record_process(db, report_id, printed_text: str, page: Optional[int] = None) -> str:
    """Record one complete process the document says was evaluated, such as "Checkout" or "Submitting an assignment".

    Only for a process the document names. Do not make one up from a run of entries that look like steps.
    Then record its steps, in order, with record_process_step.

    Args:
        printed_text: The process as the document names it.
        page: The page it is printed on.
    """
    if not (printed_text or "").strip():
        return "Nothing written: printed_text is blank."
    if _held(run(db, PROCESSES, {"report_id": report_id}), printed_text):
        return f"Nothing written: the process '{printed_text.strip()}' is already recorded."
    run(db, ADD_PROCESS, {"report_id": report_id, "props": _present(printed_text=printed_text, page=page)})
    return f"Recorded the process '{printed_text.strip()}'. Now record its steps in order with record_process_step."


def record_process_step(db, report_id, process_text: str, view_text: str, action_text: Optional[str] = None,
                        branch_text: Optional[str] = None) -> str:
    """Record the next step of a process: the view the user reaches. Call it for each step, in order.

    Args:
        process_text: The process, as you recorded it with record_process.
        view_text: The view of this step, as you recorded it with record_view.
        action_text: The action that leads to this view from the one before, as printed.
        branch_text: The branch the step belongs to, as printed, when it is not on the default sequence.
    """
    process = _held(run(db, PROCESSES, {"report_id": report_id}), process_text or "")
    if not process:
        return f"Nothing written: no process '{process_text}' is recorded. Record it with record_process first."
    view = _held(run(db, VIEWS, {"report_id": report_id}), view_text or "")
    if not view:
        return f"Nothing written: no view '{view_text}' is recorded. Record it with record_view first."
    n = run(db, ADD_STEP, {"process_id": process["id"], "view_id": view["id"],
                           "props": _present(action_text=action_text, branch_text=branch_text)})[0]["n"]
    return f"Recorded step {n} of '{process['printed_text']}': {view['printed_text']}."


def _by_number(numbers):
    return sorted(numbers, key=lambda number: [int(part) for part in number.split(".")])


def rows_in_text(text, catalog):
    """The catalog's criterion numbers that start a line of the text and are followed by a title, in the catalog's order.

    The title is on the same line, or on the next when the number stands alone. A number followed by a bracket, as in
    the "Also applies to" line "9.1.1.1 (Web)", is not a row, and neither is a number joined to a second one by "and".
    """
    lines = (text or "").splitlines()
    found = set()
    for at, line in enumerate(lines):
        match = ROW_NUMBER.match(line)
        if not match or match.group(1) not in catalog:
            continue
        rest = match.group(2).strip() or next((later.strip() for later in lines[at + 1:at + 3] if later.strip()), "")
        if rest[:1].isalpha() and not JOINED_NUMBER.match(rest):
            found.add(match.group(1))
    return _by_number(found)


def note_rows_in_text(db, report_id, text):
    """Find the rows the document's text holds and keep their numbers on the report. Stage 01 calls it before the model reads."""
    numbers = rows_in_text(text, {row["number"] for row in run(db, CATALOG_NUMBERS)})
    run(db, SET_ROWS_IN_TEXT, {"report_id": report_id, "numbers": numbers})
    return numbers


def _rows_unaccounted(db, report_id):
    """The numbers the text holds as rows that have no row recorded and were not dismissed, and how often finish was refused."""
    state = run(db, ROWS_STATE, {"report_id": report_id})[0]
    recorded = set(state["answered"])
    for printed in state["unmatched"]:
        match = ROW_NUMBER.match(printed or "")
        if match:
            recorded.add(match.group(1))
    return _by_number(set(state["in_text"]) - recorded - set(state["dismissed"])), state


ADD_OMISSION_AFTER = """
    MATCH (r:Report {id: $p.report_id})
    WITH r, COUNT { (r)-[:HAS_OMISSION]->(:Omission) } AS held
    CREATE (r)-[:HAS_OMISSION]->(o:Omission {id: $p.report_id + '|omission|' + toString(held + 1), position: held + 1})
    SET o += $p.props RETURN o.position AS n"""
DOWNGRADE = f"MATCH (r:Report {{id: $p.report_id, read_status: '{PARSED}'}}) SET r.read_status = '{PARSED_WITH_GAPS}' RETURN count(r) AS n"
CALL_FAILED = terms.value("Omission.kind", "call_failed")
# The argument that says which thing a call is for, in the order tried.
CALL_KEYS = ("number", "printed_text", "criterion_text", "heading_text", "term", "standard_name", "name", "what_text")


def call_key(function, values):
    """What tells one call of a function from another: the function and the first identifying value it was passed."""
    values = values if isinstance(values, dict) else {}
    found = next((str(values[key]).strip().lower() for key in CALL_KEYS if values.get(key) not in (None, "")), "")
    return function, found


def note_failed_calls(db, report_id, errors):
    """Write an Omission for each failed call that no later call made good, whatever the report's status.

    A report already marked 'parsed' becomes 'parsed_with_gaps': the call was for something the model meant to record.
    Stage 01 calls this after the loop, when the errors are known. Returns the number written.
    """
    left = [error for error in errors if not error.get("made_good")]
    # The model often tries a failing call again. One omission stands for every failed try at the same thing.
    tries = {}
    for error in left:
        tries.setdefault(call_key(error["name"] or "(no name)", error.get("input")), []).append(error)
    for (function, key), failed in tries.items():
        times = f"{len(failed)} calls" if len(failed) > 1 else "A call"
        props = _present(kind=CALL_FAILED, made_by=PROGRAM,
                         what_text=f"{times} to {function}{f' for {key!r}' if key else ''} ended in an error and wrote nothing.",
                         why_text=_flat(failed[-1]["error"])[:500])
        run(db, ADD_OMISSION_AFTER, {"report_id": report_id, "props": props})
    if left and run(db, DOWNGRADE, {"report_id": report_id})[0]["n"]:
        decisions.record(db, report_id, STAGE, "read_status", decided=PARSED_WITH_GAPS, made_by=PROGRAM,
                         reason=(f"The reader finished, and {len(left)} call{'s' if len(left) != 1 else ''} it made ended in an error "
                                 "that no later call made good."))
    return len(left)


def note_omission(db, report_id, kind, what_text, why_text=None, page=None, made_by=PROGRAM):
    """Write one Omission: a part of the document the reading left unrecorded. Returns its position."""
    terms.value("Omission.kind", kind)
    props = _present(kind=kind, what_text=_flat(what_text), why_text=_flat(why_text), page=page, made_by=made_by)
    return run(db, ADD_OMISSION, {"report_id": report_id, "props": props})[0]["n"]


@terms.from_schema(kind="Omission.kind")
def record_not_recorded(db, report_id, kind: str, what_text: str, why_text: str, page: Optional[int] = None) -> str:
    """Say that you are leaving one part of the document unrecorded. One call for each part.

    Call it before finish_reading, for everything you skip. A reading that ends with nothing declared here is
    taken to hold everything the document prints, and a reviewer will read each absence as the document's.
    Do not call it for text that says nothing about the product, such as an explanation of what a VPAT is.

    It is not a way to stop early. A document is read to its end, however long it is, over as many turns as it takes.
    Declare a part only when you cannot record it, never because you have not reached it yet.

    Args:
        kind: One of:
            {{values Omission.kind}}
        what_text: What you are leaving out and where it is, in a sentence, such as "The table of 28 tested pages on pages 6 and 7".
        why_text: Why you are leaving it out, in a sentence.
        page: The page it starts on.
    """
    if kind not in MODEL_KINDS:
        return f"Nothing written: kind must be one of {_quoted(MODEL_KINDS)}, and '{kind}' is not."
    if not (what_text or "").strip():
        return "Nothing written: what_text is blank. Say what is left out and where it is."
    if not (why_text or "").strip():
        return "Nothing written: why_text is blank. Say why it is left out."
    if kind in GAP_KINDS:
        # A gap is declared twice before it is taken. The first answer sends the reader back to record the part.
        asked = ASKED_AGAIN.setdefault(report_id, {})
        if _plain(what_text) in asked:
            asked[_plain(what_text)] = None   # declared a second time, so it is taken below
        elif len(asked) < ASK_AGAIN_MOST:
            asked[_plain(what_text)] = _flat(what_text)
            return ("Nothing written. Record this part now. Its length is not a reason to leave it out: a document is read "
                    "whole, over as many turns as it takes, and long text is passed whole. Text that says nothing about the "
                    "product needs no call at all. If something other than length stops you, make this same call again with "
                    "the same what_text, and say in why_text what stops you.")
    n = note_omission(db, report_id, kind, what_text, why_text, page, made_by=MODEL)
    if kind in GAP_KINDS:
        return (f"Noted omission {n}. The report will be marked as read with gaps, and nothing will be concluded from the absence "
                "of this part. If you can still record it, record it instead.")
    return f"Noted omission {n}: content no function takes. It does not count against the reading."


def record_not_an_acr(db, report_id, why_text: str) -> str:
    """Say that the file is not an accessibility conformance report, and end the reading. Call it instead of finish_reading.

    An accessibility conformance report says, criterion by criterion or section by section, how a product conforms to
    an accessibility standard. A slide deck, a policy, a marketing page or a general article about accessibility is not one.
    A report in an unusual form, with its own headings or an old template, still is one: read it.

    Args:
        why_text: What the file is, and why it is not a conformance report, in a sentence or two.
    """
    if not (why_text or "").strip():
        return "Nothing written: why_text is blank. Say what the file is."
    decisions.record(db, report_id, STAGE, "read_status", decided=NOT_AN_ACR, reason=_flat(why_text), made_by=MODEL)
    run(db, FINISH, {"report_id": report_id, "status": NOT_AN_ACR})
    return "The file is marked as not an accessibility conformance report. The reading is over. Make no more calls."


def finish_reading(db, report_id, not_rows: Optional[List[str]] = None) -> str:
    """Say that the whole document has been read and recorded. Call it last.

    From then on, anything not recorded counts as something the document does not print.
    Before you call it, call record_not_recorded for each part you left out.

    The function checks the rows first. It knows each criterion number that starts a line of the document, and it
    refuses to finish while one of them has no row recorded. It then lists the numbers. Record each of those rows
    and call it again.

    Args:
        not_rows: Numbers from that list that are not rows of the document, such as a line of a table of contents or a number that opens a sentence. Leave it out on the first call.
    """
    unaccounted, state = _rows_unaccounted(db, report_id)
    dismissed = [number for number in (not_rows or []) if number in unaccounted]
    if dismissed:
        run(db, SET_ROWS_DISMISSED, {"report_id": report_id, "numbers": _by_number(set(state["dismissed"]) | set(dismissed))})
        unaccounted = [number for number in unaccounted if number not in dismissed]
    if unaccounted:
        shown = ", ".join(unaccounted[:80]) + (f" and {len(unaccounted) - 80} more" if len(unaccounted) > 80 else "")
        if state["refusals"] < MAX_REFUSALS:
            run(db, COUNT_REFUSAL, {"report_id": report_id})
            return (f"Not finished. The document's text holds {len(unaccounted)} criterion number{'s' if len(unaccounted) != 1 else ''} "
                    f"at the start of a line with no row recorded: {shown}. Go back to the document and record each of those rows, "
                    "over as many turns as it takes, then call finish_reading again. If a number in the list is not a row of the "
                    "document, pass it in not_rows. A row you cannot record is declared with record_not_recorded and stays in this list.")
        note_omission(db, report_id, ROWS_UNACCOUNTED, f"{len(unaccounted)} row{'s' if len(unaccounted) != 1 else ''} with a criterion number the text holds: {shown}",
                      f"finish_reading was refused {state['refusals']} times and the rows were still not recorded.")
    # A part the reader declared unrecorded and was sent back for is either recorded by now or declared again.
    # Nothing can check which, so the finish is held once to ask, and what the reader then leaves standing is kept as a decision.
    sent_back = [part for part in ASKED_AGAIN.get(report_id, {}).values() if part]
    if sent_back:
        listed = "; ".join(f"'{part[:200]}'" for part in sent_back)
        if report_id not in FINISH_ASKED:
            FINISH_ASKED.add(report_id)
            return (f"Not finished. You declared these parts unrecorded and were sent back to record them: {listed}. For each one, "
                    "look at what you have recorded since. If the part is not recorded in full, record it now, or call "
                    "record_not_recorded again with the same what_text. Then call finish_reading again.")
        decisions.record(db, report_id, STAGE, "parts_sent_back", decided="recorded, by the reader's account",
                         reason=f"The reader declared these parts unrecorded, was sent back to record them, and did not declare "
                                f"them again: {listed}. Nothing checks that they were recorded.", made_by=MODEL)
    said = ""
    if not run(db, DIGITAL_PRODUCTS, {"report_id": report_id}):
        # Every report has at least one digital product. With no version named, one stands for the product as a whole.
        run(db, ADD_DIGITAL_PRODUCT, {"report_id": report_id, "props": {}})
        said = " The document names no separate version of the product, so one digital product stands for the whole."
    return _finish(db, report_id) + said


FUNCTIONS = [
    record_title, record_edition, record_template_version, record_name_of_product_version, record_report_date,
    record_contact_information, record_notes, record_legal_disclaimer, record_product_description,
    record_vendor_name, record_digital_product,
    record_evaluation_methods, record_test_configuration, record_evaluation_item,
    record_sample_set, record_view, record_process, record_process_step,
    record_standard, record_term_definition, record_reading_note,
    record_criteria_heading, record_reported_result, record_not_evaluated, record_unmatched_row,
    record_not_recorded, record_not_an_acr, finish_reading,
]
