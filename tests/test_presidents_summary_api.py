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


# --------------------------------------------------------------------------- #
# Final report file (has_final_report)                                         #
# --------------------------------------------------------------------------- #
import io
import uuid

from app.database.graph_schema import StoredFile


def _upload(flask_client, name, body):
    resp = flask_client.post(
        f"{URL_PREFIX}/files",
        data={"file": (io.BytesIO(body), name)},
        content_type="multipart/form-data",
    )
    assert resp.status_code == 201
    return resp.get_json()["data"]


def _attach(flask_client, uploaded, plan_identifier=PLAN_ID):
    return flask_client.post(f"{URL_PREFIX}/campus-plans", json={
        "action": "attach_presidents_final_report",
        "plan_identifier": plan_identifier,
        "storage_key": uploaded["key"],
        "original_filename": uploaded["filename"],
        "content_type": uploaded["content_type"],
        "size": uploaded["size"],
    })


@pytest.fixture
def uploaded_blobs(flask_client):
    """Keys uploaded during a test; their StoredFile nodes and blobs go afterwards."""
    keys = []
    yield keys
    for key in keys:
        stored = StoredFile.nodes.get_or_none(storage_key=key)
        if stored is not None:
            stored.delete()
        flask_client.delete(f"{URL_PREFIX}/files/{key}")


@pytest.mark.integration
@pytest.mark.api
def test_attach_final_report_then_download_and_replace(
    flask_client, sentinel_academic_year, cleanup_plan_family, uploaded_blobs
):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)
    first = _upload(flask_client, "psr.docx", f"{TEST_ACADEMIC_YEAR_NAME} first {uuid.uuid4()}".encode())
    uploaded_blobs.append(first["key"])

    # Attaching creates the report on first use and links Document -> StoredFile.
    resp = _attach(flask_client, first)
    assert resp.status_code == 200
    final = resp.get_json()["data"]["final_report"]
    assert final["name"] == "psr.docx"
    assert final["include_in_report"] is False
    assert final["file"]["storage_key"] == first["key"]

    # The GET carries it, and its download_url returns the uploaded bytes.
    assert _get_summary(flask_client)["final_report"]["unique_id"] == final["unique_id"]
    download = flask_client.get(final["file"]["download_url"] + "&download=1")
    assert download.status_code == 200
    assert download.data.startswith(TEST_ACADEMIC_YEAR_NAME.encode())

    # A second upload replaces the file on the same Document.
    second = _upload(flask_client, "psr-final.pdf", f"{TEST_ACADEMIC_YEAR_NAME} second {uuid.uuid4()}".encode())
    uploaded_blobs.append(second["key"])
    replaced = _attach(flask_client, second).get_json()["data"]["final_report"]
    assert replaced["unique_id"] == final["unique_id"]
    assert replaced["name"] == "psr-final.pdf"
    assert replaced["file"]["storage_key"] == second["key"]
    report = PresidentsSummaryReport.nodes.get(
        report_identifier=make_presidents_summary_identifier(TEST_ACADEMIC_YEAR_NAME, CAMPUS_ABBREV)
    )
    assert len(report.final_report.all()) == 1


@pytest.mark.integration
@pytest.mark.api
def test_remove_final_report_deletes_the_document(
    flask_client, sentinel_academic_year, cleanup_plan_family, uploaded_blobs
):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)
    up = _upload(flask_client, "psr.docx", f"{TEST_ACADEMIC_YEAR_NAME} rm {uuid.uuid4()}".encode())
    uploaded_blobs.append(up["key"])
    doc_id = _attach(flask_client, up).get_json()["data"]["final_report"]["unique_id"]

    resp = flask_client.post(f"{URL_PREFIX}/campus-plans", json={
        "action": "remove_presidents_final_report", "plan_identifier": PLAN_ID,
    })
    assert resp.status_code == 200
    assert resp.get_json()["data"]["final_report"] is None
    from app.database.graph_schema import Document
    assert Document.nodes.get_or_none(unique_id=doc_id) is None
    # The stored file stays; gc_orphan_files reclaims it.
    assert StoredFile.nodes.get_or_none(storage_key=up["key"]) is not None


@pytest.mark.integration
@pytest.mark.api
def test_attach_rejects_other_file_types_and_missing_fields(
    flask_client, sentinel_academic_year, cleanup_plan_family
):
    create_campus_plan(CAMPUS_ABBREV, TEST_ACADEMIC_YEAR_NAME)
    bad_type = _attach(flask_client, {"key": "0" * 64, "filename": "notes.txt", "content_type": "text/plain", "size": 1})
    assert bad_type.status_code == 400
    missing = flask_client.post(f"{URL_PREFIX}/campus-plans", json={
        "action": "attach_presidents_final_report", "plan_identifier": PLAN_ID,
    })
    assert missing.status_code == 400
    unknown = _attach(flask_client, {"key": "0" * 64, "filename": "psr.docx", "content_type": None, "size": 1},
                      plan_identifier="9999-9999-nope")
    assert unknown.status_code == 404
