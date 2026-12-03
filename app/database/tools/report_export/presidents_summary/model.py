"""The report model: a campus-year President's Summary Report reduced to what the
document renders.

``build_presidents_summary`` reads the saved text through serialize_presidents_summary
(the read path behind the report modal), the people around the report, and the status
counts for this year and the previous one. Everything else here is pure and testable
without a database: ``short_year``, ``previous_year``, ``status_at_a_glance`` and
``assemble``.

Status counts follow the annual report's rule: the current year leaves out indicators
removed from the CSU set. The previous year counts every indicator that had evidence
that year, because a removal later does not change what was reported then.
"""
from __future__ import annotations

import re
from datetime import date
from typing import Iterable, Optional

from app.data_config import (
    WORKING_GROUP_DEFS,
    presidents_summary_indicator_prefixes,
    presidents_summary_status_notes,
    presidents_summary_areas,
    presidents_summary_area_descriptions,
    presidents_summary_area_fields,
    status_levels,
)

STATUS_ORDER: list[str] = list(status_levels)
UNSET = "Unset"
_WG_BY_NAME = {d["name"]: d for d in WORKING_GROUP_DEFS}
_WG_BY_ABBREV = {d["abbrev"]: d for d in WORKING_GROUP_DEFS}


# --------------------------------------------------------------------------- #
# Pure helpers                                                                 #
# --------------------------------------------------------------------------- #
def short_year(academic_year: str) -> str:
    """'2025-2026' -> '2025-26', the form the template uses."""
    start, _, end = academic_year.partition("-")
    return f"{start}-{end[-2:]}" if end else academic_year


def previous_year(academic_year: str) -> str:
    """'2025-2026' -> '2024-2025'."""
    start, _, end = academic_year.partition("-")
    return f"{int(start) - 1}-{int(end) - 1}"


_COMPOSITE_KEY = re.compile(
    r"\b(\d+\.\d+)-(" + "|".join(presidents_summary_indicator_prefixes) + r")\b"
)


def report_keys(text: str) -> str:
    """Rewrite every composite key in ``text`` to the report form: '1.6-ins' -> 'IM-1.6'."""
    return _COMPOSITE_KEY.sub(
        lambda m: f"{presidents_summary_indicator_prefixes[m.group(2)]}-{m.group(1)}", text or ""
    )


def area_name(abbrev: str) -> str:
    return (_WG_BY_ABBREV.get(abbrev) or {}).get("name", abbrev)


def status_at_a_glance(rows: Iterable[tuple], academic_year: str, prior_year: str) -> dict:
    """Count rows of (working group name, academic year, status level or None, count)
    into the Status at a Glance table.

    Returns {"areas": [{"abbrev", "name", "current": {level: n}, "previous": {level: n}}],
             "total": {"current": {...}, "previous": {...}}, "levels": [...],
             "unset": {"current": n, "previous": n}}
    Only the three report areas are counted. A YSE with no status counts under Unset,
    which the template has no column for, so the renderer reports it beneath the table.
    """
    def empty():
        return {lvl: 0 for lvl in STATUS_ORDER + [UNSET]}

    by_area = {a: {"current": empty(), "previous": empty()} for a in presidents_summary_areas}
    for wg_name, year, level, n in rows:
        abbrev = (_WG_BY_NAME.get(wg_name) or {}).get("abbrev")
        if abbrev not in by_area:
            continue
        which = "current" if year == academic_year else "previous" if year == prior_year else None
        if which is None:
            continue
        key = level if level in STATUS_ORDER else UNSET
        by_area[abbrev][which][key] += int(n)

    total = {"current": empty(), "previous": empty()}
    for counts in by_area.values():
        for which in ("current", "previous"):
            for lvl, n in counts[which].items():
                total[which][lvl] += n

    return {
        "levels": STATUS_ORDER,
        "areas": [
            {"abbrev": a, "name": area_name(a), **by_area[a]} for a in presidents_summary_areas
        ],
        "total": total,
        "unset": {w: total[w][UNSET] for w in ("current", "previous")},
    }


def _person(p) -> Optional[dict]:
    if p is None:
        return None
    return {
        "name": (getattr(p, "name", None) or "").strip(),
        "title": (getattr(p, "title", None) or "").strip(),
        "email": (getattr(p, "email", None) or "").strip(),
    }


def assemble(
    academic_year: str,
    campus: dict,
    text: Optional[dict],
    glance: dict,
    *,
    sponsors: list[dict] = (),
    prepared_by: list[dict] = (),
    acknowledged_by: Optional[dict] = None,
) -> dict:
    """Pure assembly. ``text`` is serialize_presidents_summary's shape, or None when
    nobody has saved the report yet."""
    text = text or {}
    areas_text = text.get("areas") or {}
    areas = []
    for abbrev in presidents_summary_areas:
        fields = areas_text.get(abbrev) or {}
        areas.append({
            "abbrev": abbrev,
            "name": area_name(abbrev),
            "description": presidents_summary_area_descriptions.get(abbrev, ""),
            **{name: report_keys((fields.get(name) or "").strip())
               for name in presidents_summary_area_fields},
        })
    return {
        "academic_year": academic_year,
        "year_label": short_year(academic_year),
        "previous_year": previous_year(academic_year),
        "campus": {"abbreviation": campus.get("abbreviation", ""), "name": campus.get("name", "")},
        "generated": date.today().isoformat(),
        "report_identifier": text.get("report_identifier", ""),
        "status": text.get("status") or "draft",
        "date_submitted": text.get("date_submitted") or "",
        "executive_summary": report_keys((text.get("executive_summary") or "").strip()),
        "support_requested": report_keys((text.get("support_requested") or "").strip()),
        "areas": areas,
        "status_at_a_glance": glance,
        "status_note": presidents_summary_status_notes.get(academic_year, ""),
        "sponsors": list(sponsors),
        "prepared_by": list(prepared_by),
        "acknowledgment": {
            "by": acknowledged_by,
            "date": text.get("acknowledged_date") or "",
            "comments": (text.get("acknowledgment_comments") or "").strip(),
        },
    }


# --------------------------------------------------------------------------- #
# Graph access (neomodel; the app's own connection)                            #
# --------------------------------------------------------------------------- #
_STATUS_COUNTS = """
    MATCH (wg:ATIWorkingGroup)-[:responsible_for]->(:Goal)-[:supported_by]->(si:SuccessIndicator)
          <-[:tracks]-(y:YearSuccessEvidence)-[:evidence_at_campus]->(:Campus {abbreviation: $campus}),
          (y)-[:evidence_in_year]->(ay:AcademicYear)
    WHERE ay.name IN [$year, $previous]
      AND (ay.name = $previous OR coalesce(si.removed, false) = false)
    OPTIONAL MATCH (y)-[:status_is]->(sl:StatusLevel)
    RETURN wg.name AS working_group, ay.name AS year, sl.status_level AS level,
           count(DISTINCT y) AS n
"""


def load_status_rows(academic_year: str, campus_abbreviation: str) -> list[tuple]:
    from neomodel import db
    rows, _ = db.cypher_query(_STATUS_COUNTS, {
        "campus": campus_abbreviation,
        "year": academic_year,
        "previous": previous_year(academic_year),
    })
    return [tuple(r) for r in rows]


def build_presidents_summary(academic_year: str, campus_abbreviation: str) -> dict:
    """Build the model for one campus and year. Raises ValueError when the campus plan
    does not exist."""
    from app.database.graph_schema import CampusPlan
    from app.database.queries.committees.read import serialize_presidents_summary

    plan_identifier = f"{academic_year}-{campus_abbreviation}"
    plan = CampusPlan.nodes.get_or_none(plan_identifier=plan_identifier)
    if plan is None:
        raise ValueError(f"No CampusPlan {plan_identifier!r}.")
    campus_node = plan.campus.single()
    campus = {
        "abbreviation": campus_abbreviation,
        "name": getattr(campus_node, "name", None) or campus_abbreviation,
    }

    text = serialize_presidents_summary(plan)
    report = plan.presidents_summary.single()
    if text is not None and report is not None:
        text = {
            **text,
            "date_submitted": report.date_submitted.isoformat() if report.date_submitted else "",
            "acknowledged_date": report.acknowledged_date.isoformat() if report.acknowledged_date else "",
            "acknowledgment_comments": report.acknowledgment_comments,
        }

    glance = status_at_a_glance(
        load_status_rows(academic_year, campus_abbreviation),
        academic_year,
        previous_year(academic_year),
    )
    return assemble(
        academic_year,
        campus,
        text,
        glance,
        sponsors=[_person(p) for p in plan.executive_sponsors.all()],
        prepared_by=[_person(p) for p in report.prepared_by.all()] if report else [],
        acknowledged_by=_person(report.acknowledged_by.single()) if report else None,
    )
