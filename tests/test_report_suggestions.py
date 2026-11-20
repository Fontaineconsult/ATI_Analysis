"""
Tests for ReportSuggestion: the create function the /report-suggestions skill
mirrors in Cypher, and the read that puts suggestions on the campus plan payload.

Every node these tests create is removed by cleanup_plan_family. Reports and
suggestions carry the sentinel academic year in their identifiers, and the
source Plans carry it at the start of their description.
"""
import uuid

import pytest
from neomodel import db

from app.database.graph_schema import Plan, ReportSuggestion
from app.database.identifiers import make_presidents_summary_identifier
from app.database.queries.committees.create import create_campus_plan, create_report_suggestion
from app.endpoints.data_api.errors.custom_exceptions import NotFoundError, ValidationError
from tests.conftest import TEST_ACADEMIC_YEAR_NAME

URL_PREFIX = "/ati/data-api/v1"
CAMPUS_ABBREV = "sfsu"
PLAN_ID = f"{TEST_ACADEMIC_YEAR_NAME}-{CAMPUS_ABBREV}"
REPORT_ID = make_presidents_summary_identifier(TEST_ACADEMIC_YEAR_NAME, CAMPUS_ABBREV)


def _source_plan(name: str) -> Plan:
    """A sentinel Plan to point a suggestion at. The description prefix is what
    cleanup_plan_family matches."""
    plan = Plan(name=name, description=f"{TEST_ACADEMIC_YEAR_NAME}-suggestion-source-{uuid.uuid4()}")
    plan.save()
    return plan


def _suggestions(flask_client):
    resp = flask_client.get(f"{URL_PREFIX}/campus-plans/{CAMPUS_ABBREV}/{TEST_ACADEMIC_YEAR_NAME}")
    assert resp.status_code == 200
    summary = resp.get_json()["data"]["presidents_summary"]
    return summary["suggestions"] if summary else None


def _source_ids(suggestion_identifier: str) -> set:
    rows, _ = db.cypher_query(
        "MATCH (:ReportSuggestion {suggestion_identifier: $sid})-[:drawn_from]->(n) RETURN n.unique_id",
        {"sid": suggestion_identifier},
    )
    return {row[0] for row in rows}


@pytest.mark.integration
@pytest.mark.api
def test_create_wires_report_and_sources_and_get_returns_the_suggestion(
    flask_client, sentinel_academic_year, cleanup_plan_family
):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)
    plan = _source_plan("Captioning contract")

    suggestion = create_report_suggestion(
        PLAN_ID, "ins.milestones", "captioning-contract",
        idea="The expanded captioning contract.", source_unique_ids=[plan.unique_id],
    )

    assert suggestion.suggestion_identifier == f"{REPORT_ID}--ins.milestones--captioning-contract"
    # The report did not exist before. The create function made it.
    assert suggestion.report.single().report_identifier == REPORT_ID

    listed = _suggestions(flask_client)
    assert len(listed) == 1
    assert listed[0]["section"] == "ins.milestones"
    assert listed[0]["idea"] == "The expanded captioning contract."
    # basis is optional. A suggestion that points at a plan needs none.
    assert listed[0]["basis"] is None
    assert listed[0]["sources"] == [
        {"label": "Plan", "unique_id": plan.unique_id, "name": "Captioning contract", "date": None}
    ]


@pytest.mark.integration
def test_same_section_and_slug_improves_in_place_and_replaces_sources(
    sentinel_academic_year, cleanup_plan_family
):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)
    first, second = _source_plan("First source"), _source_plan("Second source")

    original = create_report_suggestion(
        PLAN_ID, "web.priorities", "manual-evaluation", idea="Manual evaluation.",
        source_unique_ids=[first.unique_id],
    )
    improved = create_report_suggestion(
        PLAN_ID, "web.priorities", "manual-evaluation", idea="Manual evaluation of the campus templates.",
        source_unique_ids=[second.unique_id], basis="  Raised at the October meeting.  ",
    )

    # One node, improved in place.
    assert improved.unique_id == original.unique_id
    assert len(ReportSuggestion.nodes.filter(suggestion_identifier=improved.suggestion_identifier)) == 1
    assert improved.idea == "Manual evaluation of the campus templates."
    assert improved.basis == "Raised at the October meeting."
    # The source set was replaced, not added to.
    assert _source_ids(improved.suggestion_identifier) == {second.unique_id}


@pytest.mark.integration
@pytest.mark.api
def test_suggestions_are_listed_in_text_box_order(flask_client, sentinel_academic_year, cleanup_plan_family):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)
    plan = _source_plan("Shared source")
    for section, slug in [("pro.milestones", "b"), ("web.milestones", "a"), ("executive_summary", "c")]:
        create_report_suggestion(PLAN_ID, section, slug, idea="Idea.", source_unique_ids=[plan.unique_id])

    assert [s["section"] for s in _suggestions(flask_client)] == [
        "executive_summary", "web.milestones", "pro.milestones",
    ]


@pytest.mark.integration
@pytest.mark.parametrize("kwargs", [
    {"section": "ste.milestones"},        # Steering has no report section
    {"section": "pro.testing"},           # the testing box exists for Web only
    {"slug": "Not Kebab"},
    {"slug": "two--segments"},
    {"idea": "   "},
    {"source_unique_ids": []},            # every suggestion needs a source
])
def test_invalid_input_raises_and_creates_nothing(sentinel_academic_year, cleanup_plan_family, kwargs):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)
    plan = _source_plan("Valid source")
    args = {
        "section": "web.milestones", "slug": "valid-slug", "idea": "An idea.",
        "source_unique_ids": [plan.unique_id], **kwargs,
    }

    with pytest.raises(ValidationError):
        create_report_suggestion(PLAN_ID, **args)
    assert len(ReportSuggestion.nodes.filter(suggestion_identifier__startswith=TEST_ACADEMIC_YEAR_NAME)) == 0


@pytest.mark.integration
def test_unknown_source_raises_not_found_and_creates_nothing(sentinel_academic_year, cleanup_plan_family):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)

    with pytest.raises(NotFoundError):
        create_report_suggestion(
            PLAN_ID, "web.milestones", "ghost", idea="An idea.", source_unique_ids=["no-such-node"],
        )
    assert len(ReportSuggestion.nodes.filter(suggestion_identifier__startswith=TEST_ACADEMIC_YEAR_NAME)) == 0


@pytest.mark.integration
@pytest.mark.api
def test_report_with_text_and_no_suggestions_returns_an_empty_list(
    flask_client, sentinel_academic_year, cleanup_plan_family
):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)
    resp = flask_client.post(
        f"{URL_PREFIX}/campus-plans",
        json={"action": "save_presidents_summary", "plan_identifier": PLAN_ID,
              "fields": {"executive_summary": "Text."}},
    )
    assert resp.status_code == 200
    assert resp.get_json()["data"]["suggestions"] == []
    assert _suggestions(flask_client) == []
