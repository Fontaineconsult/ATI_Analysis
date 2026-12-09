"""Record a choice a stage made, as a Decision node on the report.

    import decisions
    decisions.record(db, report_id, "00_initialize", "skeleton", decided="vpat-508-2.4.stub.rl",
                     reason="The document prints version 2.3. ...", made_by="program")

A Decision says what was chosen and the facts the choice rests on. It is the
analysis's own, never the vendor's. cypher_queries/decisions.cypher lists them.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "neo4j"))

from acr_graph import run  # noqa: E402

RECORD = """
    MATCH (r:Report {id: $p.report_id})
    MERGE (d:Decision {id: $p.id})
    SET d += $p.props
    MERGE (r)-[:HAS_DECISION]->(d)
    RETURN count(d) AS n"""
FIND = "MATCH (:Report {id: $p.report_id})-[:HAS_DECISION]->(d:Decision {stage: $p.stage, about: $p.about}) RETURN d.decided AS decided, d.reason AS reason"


def record(db, report_id, stage, about, decided, reason, made_by, printed_text=None):
    """Write one decision. made_by is 'program' for a rule in the code and 'model' for a judgement the model made."""
    props = {"stage": stage, "about": about, "decided": decided, "reason": reason, "made_by": made_by}
    if printed_text and printed_text.strip():
        props["printed_text"] = printed_text.strip()
    run(db, RECORD, {"report_id": report_id, "id": f"{report_id}|decision|{stage}|{about}", "props": props})


def find(db, report_id, stage, about):
    """The decision a stage made about one thing, as {'decided', 'reason'}, or None."""
    rows = run(db, FIND, {"report_id": report_id, "stage": stage, "about": about})
    return rows[0] if rows else None
