"""
API tests for saving and reading the President's Summary Report text.

Every node these tests create carries the sentinel academic year in its
identifier (CampusPlan, WorkingGroupPlan, PresidentsSummaryReport,
PriorityAreaSummary), and cleanup_plan_family removes them by that prefix.
"""
import pytest

from app.database.graph_schema import PresidentsSummaryReport, PriorityAreaSummary
from app.database.identifiers import (
    make_presidents_summary_identifier,
    make_priority_area_summary_identifier,
)
from app.database.queries.committees.create import create_campus_plan
from tests.conftest import TEST_ACADEMIC_YEAR_NAME

URL_PREFIX = "/ati/data-api/v1"
CAMPUS_ABBREV = "sfsu"
PLAN_ID = f"{TEST_ACADEMIC_YEAR_NAME}-{CAMPUS_ABBREV}"


def _save(flask_client, fields, plan_identifier=PLAN_ID):
    return flask_client.post(
        f"{URL_PREFIX}/campus-plans",
        json={"action": "save_presidents_summary", "plan_identifier": plan_identifier, "fields": fields},
    )


def _get_summary(flask_client):
    resp = flask_client.get(f"{URL_PREFIX}/campus-plans/{CAMPUS_ABBREV}/{TEST_ACADEMIC_YEAR_NAME}")
    assert resp.status_code == 200
    return resp.get_json()["data"]["presidents_summary"]


@pytest.mark.integration
@pytest.mark.api
def test_fresh_plan_has_no_presidents_summary(flask_client, sentinel_academic_year, cleanup_plan_family):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)
    assert _get_summary(flask_client) is None


@pytest.mark.integration
@pytest.mark.api
def test_save_creates_report_and_area_summaries_and_get_returns_them(
    flask_client, sentinel_academic_year, cleanup_plan_family
):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)

    resp = _save(flask_client, {
        "executive_summary": "Overall status improved.",
        "support_requested": "One remediation position by July.",
        "areas": {
            "web": {"milestones": "Template remediated.", "testing": "Pope Tech, 12 errors.", "priorities": "1.6-web"},
            "pro": {"milestones": "Intake form live."},
        },
    })
    assert resp.status_code == 200
    saved = resp.get_json()["data"]
    assert saved["report_identifier"] == make_presidents_summary_identifier(TEST_ACADEMIC_YEAR_NAME, CAMPUS_ABBREV)
    assert saved["status"] == "draft"

    # The GET returns the same text the save returned.
    summary = _get_summary(flask_client)
    assert summary == saved
    assert summary["executive_summary"] == "Overall status improved."
    assert summary["support_requested"] == "One remediation position by July."
    assert summary["areas"]["web"] == {
        "milestones": "Template remediated.", "testing": "Pope Tech, 12 errors.", "priorities": "1.6-web",
    }
    assert summary["areas"]["pro"] == {"milestones": "Intake form live.", "testing": None, "priorities": None}
    # An area nobody wrote in is present with null fields and has no node.
    assert summary["areas"]["ins"] == {"milestones": None, "testing": None, "priorities": None}
    ins_id = make_priority_area_summary_identifier(TEST_ACADEMIC_YEAR_NAME, CAMPUS_ABBREV, "ins")
    assert PriorityAreaSummary.nodes.get_or_none(summary_identifier=ins_id) is None

    # Required edges: the area summary points at its working group plan.
    web_id = make_priority_area_summary_identifier(TEST_ACADEMIC_YEAR_NAME, CAMPUS_ABBREV, "web")
    web = PriorityAreaSummary.nodes.get(summary_identifier=web_id)
    assert web.working_group_plan.single().plan_identifier == f"{PLAN_ID}-web"
    assert web.report.single().report_identifier == saved["report_identifier"]


@pytest.mark.integration
@pytest.mark.api
def test_partial_save_leaves_other_fields_alone_and_creates_no_duplicates(
    flask_client, sentinel_academic_year, cleanup_plan_family
):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)
    _save(flask_client, {"executive_summary": "First.", "areas": {"web": {"milestones": "M1", "priorities": "P1"}}})

    resp = _save(flask_client, {"areas": {"web": {"milestones": "M2"}}})
    assert resp.status_code == 200

    summary = _get_summary(flask_client)
    assert summary["executive_summary"] == "First."
    assert summary["areas"]["web"]["milestones"] == "M2"
    assert summary["areas"]["web"]["priorities"] == "P1"

    report_id = make_presidents_summary_identifier(TEST_ACADEMIC_YEAR_NAME, CAMPUS_ABBREV)
    web_id = make_priority_area_summary_identifier(TEST_ACADEMIC_YEAR_NAME, CAMPUS_ABBREV, "web")
    assert len(PresidentsSummaryReport.nodes.filter(report_identifier=report_id)) == 1
    assert len(PriorityAreaSummary.nodes.filter(summary_identifier=web_id)) == 1


@pytest.mark.integration
@pytest.mark.api
def test_blank_text_is_stored_as_null(flask_client, sentinel_academic_year, cleanup_plan_family):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)
    _save(flask_client, {"executive_summary": "Something."})

    resp = _save(flask_client, {"executive_summary": "   "})
    assert resp.status_code == 200
    assert _get_summary(flask_client)["executive_summary"] is None


@pytest.mark.integration
@pytest.mark.api
@pytest.mark.parametrize("fields", [
    {"areas": {"ste": {"milestones": "x"}}},          # Steering has no report section
    {"areas": {"pro": {"testing": "x"}}},             # testing belongs to Web only
    {"areas": {"web": {"summary": "x"}}},             # unknown area field
    {"headline": "x"},                                # unknown report field
    {"executive_summary": 42},                        # not a string
])
def test_invalid_fields_return_400_and_write_nothing(
    flask_client, sentinel_academic_year, cleanup_plan_family, fields
):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)

    resp = _save(flask_client, {"executive_summary": "Valid part.", **fields} if "executive_summary" not in fields else fields)
    assert resp.status_code == 400
    # Validation runs before the first write, so the valid part was not saved.
    assert _get_summary(flask_client) is None


@pytest.mark.integration
@pytest.mark.api
def test_save_for_unknown_plan_returns_404(flask_client, sentinel_academic_year, cleanup_plan_family):
    resp = _save(flask_client, {"executive_summary": "x"}, plan_identifier=f"{TEST_ACADEMIC_YEAR_NAME}-nope")
    assert resp.status_code == 404


@pytest.mark.integration
@pytest.mark.api
def test_save_without_fields_returns_400(flask_client, sentinel_academic_year, cleanup_plan_family):
    resp = flask_client.post(
        f"{URL_PREFIX}/campus-plans",
        json={"action": "save_presidents_summary", "plan_identifier": PLAN_ID},
    )
    assert resp.status_code == 400
