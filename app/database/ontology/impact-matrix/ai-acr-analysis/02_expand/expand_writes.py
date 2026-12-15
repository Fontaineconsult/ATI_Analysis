"""The write statements of stage 02. Each one is fixed Cypher that takes rows.

Stage 02 writes connections between things stage 01 recorded. Everything it
writes carries a 'basis': 'resolved' when the document points at something and
the stage found what it points at, 'inferred' when the stage concluded it from
the whole. What stage 01 wrote has no basis: it is what the document states.

clear() removes everything the stage wrote, so a run can be repeated.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "neo4j"))

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from acr_graph import run  # noqa: E402
import terms  # noqa: E402

RESOLVED = terms.value("CarriedClaim.basis", "resolved")

REPORT = "MATCH (r:Report) RETURN r.id AS id, r.read_status AS status"
CLEAR = [
    "MATCH (:ReportedResult)-[k:NAMES_VIEW]->(:View) DELETE k",
    "MATCH (:ReportedResult)-[k:REFERS_TO]->(:Criterion) DELETE k",
    "MATCH (t:SectionStatement) DETACH DELETE t",   # the statements of both sources, with every edge they hold
    "MATCH (k:CarriedClaim) DETACH DELETE k",
    "MATCH (:ReadingNote)-[k:EXTENDS_TO_CATEGORY]->(:ConformanceCategory) DELETE k",
    "MATCH (:ReadingNote)-[k:EXTENDS_TO_CRITERION]->(:Criterion) DELETE k",
    "MATCH (:Report)-[u:LEAVES_UNCLAIMED]->(:Criterion) REMOVE u.outcome, u.basis",
]
NAMES_VIEW = """
    UNWIND $p.rows AS row MATCH (x:ReportedResult {id: row.result_id}), (v:View {id: row.view_id})
    MERGE (x)-[k:NAMES_VIEW]->(v) SET k.quote = row.quote, k.basis = row.basis"""
REFERS_TO = """
    UNWIND $p.rows AS row MATCH (x:ReportedResult {id: row.result_id}), (c:Criterion {id: row.criterion_id})
    MERGE (x)-[k:REFERS_TO]->(c) SET k.quote = row.quote, k.basis = row.basis"""
STATEMENT = """
    UNWIND $p.rows AS row MATCH (s:PrintedSection {id: row.section_id})
    CREATE (s)-[:HAS_STATEMENT]->(t:SectionStatement {id: row.section_id + '|statement'}) SET t += row.props"""
SCOPE_STATEMENT = """
    UNWIND $p.rows AS row MATCH (r:Report), (k:ConformanceCategory {id: row.category_id})
    CREATE (r)-[:HAS_SCOPE_STATEMENT]->(t:SectionStatement {id: row.id}) SET t += row.props
    CREATE (t)-[:ABOUT_CATEGORY]->(k)"""
RESTS_ON = """
    UNWIND $p.rows AS row MATCH (t:SectionStatement {id: row.statement_id}), (s:Standard {id: row.standard_id})
    MERGE (t)-[:RESTS_ON_STANDARD]->(s)"""
ACCOUNTS = """
    UNWIND $p.rows AS row
    MATCH (l:CategoryLayout)-[:LAYOUT_OF]->(:ConformanceCategory {id: row.category_id}), (t:SectionStatement {id: row.statement_id})
    MERGE (l)-[a:ACCOUNTED_FOR_BY]->(t) SET a.basis = '""" + RESOLVED + """'"""
NAMES_PROVISION = """
    UNWIND $p.rows AS row MATCH (t:SectionStatement {id: row.statement_id}), (c:Criterion {id: row.criterion_id})
    MERGE (t)-[a:NAMES_PROVISION]->(c) SET a.basis = row.basis, a.excepted = row.excepted"""
COVERS = """
    UNWIND $p.rows AS row MATCH (t:SectionStatement {id: row.statement_id}), (c:Criterion {id: row.criterion_id})
    MERGE (t)-[k:COVERS_CRITERION]->(c) SET k.basis = row.basis"""
EXTENDS_TO_CATEGORY = """
    UNWIND $p.rows AS row MATCH (n:ReadingNote {id: row.note_id}), (k:ConformanceCategory {id: row.category_id})
    MERGE (n)-[e:EXTENDS_TO_CATEGORY]->(k) SET e.quote = row.quote, e.basis = row.basis"""
EXTENDS_TO_CRITERION = """
    UNWIND $p.rows AS row MATCH (n:ReadingNote {id: row.note_id}), (c:Criterion {id: row.criterion_id})
    MERGE (n)-[e:EXTENDS_TO_CRITERION]->(c) SET e.quote = row.quote, e.basis = row.basis"""
CARRIED = """
    UNWIND $p.rows AS row
    MATCH (t:Criterion {id: row.target_id}), (x:ReportedResult {id: row.result_id}), (w:Criterion {id: row.through_id}),
          (n:ReadingNote {id: row.note_id})
    CREATE (t)-[:HAS_CARRIED_CLAIM]->(k:CarriedClaim {id: row.id, basis: row.basis, not_evaluated: false, lines_from: row.lines_from})
    SET k.components = row.components
    CREATE (k)-[:CARRIES]->(x) CREATE (k)-[:THROUGH]->(w) CREATE (k)-[:LICENSED_BY]->(n)"""
CARRIED_NOT_EVALUATED = """
    UNWIND $p.rows AS row
    MATCH (t:Criterion {id: row.target_id}), (w:Criterion {id: row.through_id}), (n:ReadingNote {id: row.note_id})
    CREATE (t)-[:HAS_CARRIED_CLAIM]->(k:CarriedClaim {id: row.id, basis: row.basis, not_evaluated: true, lines_from: row.lines_from})
    CREATE (k)-[:THROUGH]->(w) CREATE (k)-[:LICENSED_BY]->(n)"""
CONFLICT = """
    UNWIND $p.rows AS row MATCH (t:SectionStatement {id: row.statement_id}), (n:ReadingNote {id: row.note_id})
    MERGE (t)-[x:CONTRADICTS_COVERAGE_NOTE]->(n) SET x.claims_withheld = row.claims_withheld, x.basis = '""" + RESOLVED + """'"""
# What else in the document speaks to each criterion the report leaves unclaimed. This is the one place the order is set:
# a heading's note, then the standards table, then the report's text, then a carried claim. Every count and the reader's page read the result.
OUTCOMES = """
    MATCH (r:Report)-[u:LEAVES_UNCLAIMED]->(c:Criterion)
    WITH u, c, r, CASE WHEN EXISTS { (:PrintedSection)-[:HAS_STATEMENT]->(:SectionStatement)-[:COVERS_CRITERION]->(c) } THEN $p.note
                 WHEN EXISTS { (r)-[:HAS_SCOPE_STATEMENT]->(:SectionStatement {source: $p.from_table})-[:COVERS_CRITERION]->(c) } THEN $p.table
                 WHEN EXISTS { (r)-[:HAS_SCOPE_STATEMENT]->(:SectionStatement {source: $p.from_text})-[:COVERS_CRITERION]->(c) } THEN $p.text
                 WHEN EXISTS { (c)-[:HAS_CARRIED_CLAIM]->(:CarriedClaim) } THEN $p.carried
                 ELSE $p.none END AS outcome
    WITH u, c, r, outcome
    SET u.outcome = outcome,
        u.basis = CASE WHEN outcome = $p.none THEN $p.inferred
                       WHEN outcome = $p.note AND NOT EXISTS { (:PrintedSection)-[:HAS_STATEMENT]->(:SectionStatement)-[k:COVERS_CRITERION]->(c) WHERE k.basis = $p.resolved } THEN $p.inferred
                       WHEN outcome IN [$p.table, $p.text] AND NOT EXISTS { (r)-[:HAS_SCOPE_STATEMENT]->(:SectionStatement)-[k:COVERS_CRITERION]->(c) WHERE k.basis = $p.resolved } THEN $p.inferred
                       ELSE $p.resolved END
    RETURN outcome, count(u) AS n"""
CHUNK = 100


def report(db):
    """The one report of the graph file, as {'id', 'status'}."""
    return run(db, REPORT)[0]


def clear(db):
    for statement in CLEAR:
        run(db, statement)


def outcomes(db):
    """Set the outcome of every unclaimed criterion. Returns the number of each outcome."""
    found = run(db, OUTCOMES, {"note": terms.value("LEAVES_UNCLAIMED.outcome", "answered_by_heading_note"),
                               "table": terms.value("LEAVES_UNCLAIMED.outcome", "left_out_by_standards_table"),
                               "text": terms.value("LEAVES_UNCLAIMED.outcome", "answered_in_report_text"),
                               "from_table": terms.value("SectionStatement.source", "standards_table"),
                               "from_text": terms.value("SectionStatement.source", "report_text"),
                               "carried": terms.value("LEAVES_UNCLAIMED.outcome", "claimed_through_another_row"),
                               "none": terms.value("LEAVES_UNCLAIMED.outcome", "not_reported"),
                               "resolved": RESOLVED, "inferred": terms.value("LEAVES_UNCLAIMED.basis", "inferred")})
    return {row["outcome"]: row["n"] for row in found}


def write(db, statement, rows):
    """Run one statement over the rows, a chunk at a time. Returns the number of rows."""
    for at in range(0, len(rows), CHUNK):
        run(db, statement, {"rows": rows[at:at + CHUNK]})
    return len(rows)
