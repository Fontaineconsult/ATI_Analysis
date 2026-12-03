#
# COMMITTEE UPDATE QUERIES
#
import os

from neomodel import db

from app.data_config import (
    trajectory_choices,
    presidents_summary_areas,
    presidents_summary_area_fields,
    presidents_summary_web_only_fields,
    presidents_summary_final_report_types,
)
from app.database.graph_schema import *
from app.database.queries.committees.create import (
    get_or_create_presidents_summary,
    get_or_create_priority_area_summary,
)
from app.database.queries.files.create import register_stored_file, link_file_to_node
from app.endpoints.data_api.errors.custom_exceptions import (
    CrudError,
    NotFoundError,
    ValidationError,
)


def add_prioritized_indicator(working_group_plan_identifier: str, indicator_composite_key: str) -> bool:
    """
    Add a `prioritizes_success_indicator` edge from the WorkingGroupPlan
    identified by `working_group_plan_identifier` to the SuccessIndicator
    identified by `indicator_composite_key`.

    Idempotent: re-adding the same edge is a no-op (uses MERGE under the hood).

    Raises NotFoundError if either node is missing, CrudError on failure.
    """
    # Verify both endpoints exist first so we raise NotFoundError with a clear
    # message rather than silently MERGE'ing nothing.
    try:
        WorkingGroupPlan.nodes.get(plan_identifier=working_group_plan_identifier)
    except WorkingGroupPlan.DoesNotExist:
        raise NotFoundError(
            f"WorkingGroupPlan {working_group_plan_identifier!r} not found"
        )

    try:
        si = SuccessIndicator.nodes.get(composite_key=indicator_composite_key)
    except SuccessIndicator.DoesNotExist:
        raise NotFoundError(
            f"SuccessIndicator {indicator_composite_key!r} not found"
        )
    if si.removed:
        # A retired indicator is not a valid NEW prioritization target (the
        # backstop behind the picker filter). An edge that already exists —
        # prioritized before the removal — stays re-addable so the MERGE keeps
        # its idempotence for history.
        rows, _ = db.cypher_query(
            """
            MATCH (:WorkingGroupPlan {plan_identifier: $wgp_id})
                  -[r:prioritizes_success_indicator]->(:SuccessIndicator {composite_key: $si_key})
            RETURN count(r)
            """,
            {"wgp_id": working_group_plan_identifier, "si_key": indicator_composite_key},
        )
        if rows[0][0] == 0:
            raise ValidationError(
                f"SuccessIndicator {indicator_composite_key!r} is removed; a retired indicator cannot be newly prioritized."
            )

    try:
        db.cypher_query(
            """
            MATCH (wgp:WorkingGroupPlan {plan_identifier: $wgp_id})
            MATCH (si:SuccessIndicator {composite_key: $si_key})
            MERGE (wgp)-[:prioritizes_success_indicator]->(si)
            """,
            {
                "wgp_id": working_group_plan_identifier,
                "si_key": indicator_composite_key,
            },
        )
        return True
    except Exception as e:
        raise CrudError(
            f"Failed to prioritize {indicator_composite_key!r} on {working_group_plan_identifier!r}: {e}"
        )


def remove_prioritized_indicator(working_group_plan_identifier: str, indicator_composite_key: str) -> bool:
    """
    Remove the `prioritizes_success_indicator` edge from the WorkingGroupPlan to the
    SuccessIndicator. The inverse of `add_prioritized_indicator`.

    Idempotent: removing an edge that isn't there is a no-op. Only the priority edge is
    deleted — any ProgressUpdates or companion Plans tied to the indicator are left intact
    (re-prioritizing surfaces them again).

    Raises NotFoundError if the WorkingGroupPlan is missing, CrudError on failure.
    """
    try:
        WorkingGroupPlan.nodes.get(plan_identifier=working_group_plan_identifier)
    except WorkingGroupPlan.DoesNotExist:
        raise NotFoundError(
            f"WorkingGroupPlan {working_group_plan_identifier!r} not found"
        )

    try:
        db.cypher_query(
            """
            MATCH (wgp:WorkingGroupPlan {plan_identifier: $wgp_id})
                  -[r:prioritizes_success_indicator]->
                  (si:SuccessIndicator {composite_key: $si_key})
            DELETE r
            """,
            {
                "wgp_id": working_group_plan_identifier,
                "si_key": indicator_composite_key,
            },
        )
        return True
    except Exception as e:
        raise CrudError(
            f"Failed to un-prioritize {indicator_composite_key!r} on {working_group_plan_identifier!r}: {e}"
        )


def update_campus_plan_summary(plan_identifier: str, executive_summary) -> bool:
    """
    Set the CampusPlan's `executive_summary` (the plan-level narrative shown in the header).
    An empty/blank string clears it (stored as None).

    Raises NotFoundError if the CampusPlan is missing, CrudError on failure.
    """
    try:
        plan = CampusPlan.nodes.get(plan_identifier=plan_identifier)
    except CampusPlan.DoesNotExist:
        raise NotFoundError(f"CampusPlan {plan_identifier!r} not found")

    summary = executive_summary.strip() if isinstance(executive_summary, str) else executive_summary
    try:
        plan.executive_summary = summary or None
        plan.save()
        return True
    except Exception as e:
        raise CrudError(
            f"Failed to update executive summary for {plan_identifier!r}: {e}"
        )


def add_progress_update(
    working_group_plan_identifier: str,
    yse_identifier: str,
    note: str,
    trajectory: str = None,
    author_unique_id: str = None,
) -> ProgressUpdate:
    """
    Create a ProgressUpdate node connected to:
      - WorkingGroupPlan (predicate: has_progress_update)
      - YearSuccessEvidence (predicate: about_yse)
      - Person, if author_unique_id given (predicate: authored_by)

    update_date is set server-side to today.

    Raises NotFoundError if the WGP, YSE, or author Person can't be found.
    Raises CrudError on save failure (incl. neomodel `choices` validation
    failures on `trajectory`).
    """
    from datetime import date

    if trajectory is not None and trajectory not in trajectory_choices:
        raise ValidationError(
            f"Invalid trajectory {trajectory!r}; must be one of {list(trajectory_choices.keys())}"
        )

    try:
        wgp = WorkingGroupPlan.nodes.get(plan_identifier=working_group_plan_identifier)
    except WorkingGroupPlan.DoesNotExist:
        raise NotFoundError(f"WorkingGroupPlan {working_group_plan_identifier!r} not found")

    try:
        yse = YearSuccessEvidence.nodes.get(year_identifier=yse_identifier)
    except YearSuccessEvidence.DoesNotExist:
        raise NotFoundError(f"YearSuccessEvidence {yse_identifier!r} not found")

    author = None
    if author_unique_id:
        try:
            author = Person.nodes.get(unique_id=author_unique_id)
        except Person.DoesNotExist:
            raise NotFoundError(f"Person {author_unique_id!r} not found")

    try:
        pu = ProgressUpdate(
            update_date=date.today(),
            note=note,
            trajectory=trajectory,
        )
        pu.save()
        wgp.progress_updates.connect(pu)
        pu.about_yse.connect(yse)
        if author:
            pu.author.connect(author)
        return pu
    except Exception as e:
        raise CrudError(f"Failed to create ProgressUpdate: {e}")


def _connect_person(node, relationship_attr, person_unique_id, *, what_for):
    """
    Idempotently connect a Person (by unique_id) to `node` via the
    given neomodel relationship attribute name.

    `what_for` is a human-readable noun used in error messages
    (e.g. "executive sponsor", "group lead").
    """
    try:
        person = Person.nodes.get(unique_id=person_unique_id)
    except Person.DoesNotExist:
        raise NotFoundError(f"Person {person_unique_id!r} not found")

    rel = getattr(node, relationship_attr)
    try:
        if not rel.is_connected(person):
            rel.connect(person)
        return True
    except Exception as e:
        raise CrudError(f"Failed to assign {what_for}: {e}")


def _disconnect_person(node, relationship_attr, person_unique_id, *, what_for):
    """Idempotent inverse of `_connect_person`."""
    try:
        person = Person.nodes.get(unique_id=person_unique_id)
    except Person.DoesNotExist:
        raise NotFoundError(f"Person {person_unique_id!r} not found")

    rel = getattr(node, relationship_attr)
    try:
        if rel.is_connected(person):
            rel.disconnect(person)
        return True
    except Exception as e:
        raise CrudError(f"Failed to unassign {what_for}: {e}")


def assign_executive_sponsor_to_campus_plan(plan_identifier: str, person_unique_id: str) -> bool:
    """Connect a Person as an executive sponsor on a CampusPlan. Idempotent."""
    try:
        plan = CampusPlan.nodes.get(plan_identifier=plan_identifier)
    except CampusPlan.DoesNotExist:
        raise NotFoundError(f"CampusPlan {plan_identifier!r} not found")
    return _connect_person(plan, 'executive_sponsors', person_unique_id, what_for='executive sponsor')


def unassign_executive_sponsor_from_campus_plan(plan_identifier: str, person_unique_id: str) -> bool:
    """Disconnect a Person from a CampusPlan's executive sponsors. Idempotent."""
    try:
        plan = CampusPlan.nodes.get(plan_identifier=plan_identifier)
    except CampusPlan.DoesNotExist:
        raise NotFoundError(f"CampusPlan {plan_identifier!r} not found")
    return _disconnect_person(plan, 'executive_sponsors', person_unique_id, what_for='executive sponsor')


def assign_group_lead_to_working_group_plan(working_group_plan_identifier: str, person_unique_id: str) -> bool:
    """Connect a Person as a group lead on a WorkingGroupPlan. Idempotent."""
    try:
        wgp = WorkingGroupPlan.nodes.get(plan_identifier=working_group_plan_identifier)
    except WorkingGroupPlan.DoesNotExist:
        raise NotFoundError(f"WorkingGroupPlan {working_group_plan_identifier!r} not found")
    return _connect_person(wgp, 'group_leads', person_unique_id, what_for='group lead')


def unassign_group_lead_from_working_group_plan(working_group_plan_identifier: str, person_unique_id: str) -> bool:
    """Disconnect a Person from a WorkingGroupPlan's group leads. Idempotent."""
    try:
        wgp = WorkingGroupPlan.nodes.get(plan_identifier=working_group_plan_identifier)
    except WorkingGroupPlan.DoesNotExist:
        raise NotFoundError(f"WorkingGroupPlan {working_group_plan_identifier!r} not found")
    return _disconnect_person(wgp, 'group_leads', person_unique_id, what_for='group lead')


# Report-level text fields. Keys are the API names and values are the
# PresidentsSummaryReport properties that store them.
_PRESIDENTS_SUMMARY_REPORT_FIELDS = {
    "executive_summary": "executive_summary",
    "support_requested": "support_requested_narrative",
}


def _clean_report_text(name: str, value):
    """A text field's stored form. Blank text is stored as null, so an emptied
    box reads the same as one nobody filled in."""
    if value is None:
        return None
    if not isinstance(value, str):
        raise ValidationError(f"{name} must be a string or null")
    return value if value.strip() else None


def save_presidents_summary_text(plan_identifier: str, fields: dict) -> PresidentsSummaryReport:
    """
    Save text fields of a campus plan's President's Summary Report. The report
    and its per-area summaries are created on first save.

    `fields` is partial. Only the keys present are written, so one text box can
    be saved without sending the others.

      {
        "executive_summary": str | None,
        "support_requested": str | None,
        "areas": {"web": {"milestones": str | None, "testing": ..., "priorities": ...},
                  "ins": {...}, "pro": {...}},
      }

    The whole payload is validated before the first write, so a bad key cannot
    leave half of a save behind.

    Raises ValidationError on an unknown key, a non-string value, or a testing
    statement outside Web. Raises NotFoundError if the CampusPlan or an area's
    WorkingGroupPlan is missing, CrudError on a write failure.
    """
    if not isinstance(fields, dict):
        raise ValidationError("fields must be an object")

    areas = fields.get("areas") or {}
    if not isinstance(areas, dict):
        raise ValidationError("areas must be an object keyed by working-group abbreviation")

    unknown = set(fields) - set(_PRESIDENTS_SUMMARY_REPORT_FIELDS) - {"areas"}
    if unknown:
        raise ValidationError(f"Unknown report fields: {sorted(unknown)}")

    report_writes = {
        prop: _clean_report_text(name, fields[name])
        for name, prop in _PRESIDENTS_SUMMARY_REPORT_FIELDS.items()
        if name in fields
    }

    area_writes = {}
    for abbrev, area_fields in areas.items():
        if abbrev not in presidents_summary_areas:
            raise ValidationError(f"Unknown report area {abbrev!r}; expected one of {presidents_summary_areas}")
        if not isinstance(area_fields, dict):
            raise ValidationError(f"areas.{abbrev} must be an object")
        unknown = set(area_fields) - set(presidents_summary_area_fields)
        if unknown:
            raise ValidationError(f"Unknown fields for area {abbrev!r}: {sorted(unknown)}")
        for name in presidents_summary_web_only_fields:
            if name in area_fields and abbrev != "web":
                raise ValidationError(f"The {name} field belongs to the Web area only")
        if area_fields:
            area_writes[abbrev] = {
                presidents_summary_area_fields[name]: _clean_report_text(f"areas.{abbrev}.{name}", value)
                for name, value in area_fields.items()
            }

    report = get_or_create_presidents_summary(plan_identifier)
    try:
        if report_writes:
            for prop, value in report_writes.items():
                setattr(report, prop, value)
            report.save()
        for abbrev, writes in area_writes.items():
            summary = get_or_create_priority_area_summary(plan_identifier, abbrev)
            for prop, value in writes.items():
                setattr(summary, prop, value)
            summary.save()
    except (NotFoundError, ValidationError, CrudError):
        raise
    except Exception as e:
        raise CrudError(f"Failed to save the President's Summary Report for {plan_identifier!r}: {e}")
    return report


def attach_presidents_final_report(
    plan_identifier: str,
    storage_key: str,
    original_filename: str,
    content_type: str = None,
    size: int = None,
) -> PresidentsSummaryReport:
    """
    Attach the finished report file to a campus plan's President's Summary Report.

    The bytes are already in the file store (POST /files returned `storage_key`).
    This registers the StoredFile and points the report's final-report Document at
    it, creating the report and the Document on first use:

      PresidentsSummaryReport -[:has_final_report]-> Document -[:has_file]-> StoredFile

    A second upload replaces the file on the same Document, so a report has one final
    file. The replaced blob stays in the store; gc_orphan_files reclaims it.

    The file must be a .docx or a .pdf (data_config.presidents_summary_final_report_types).

    Raises ValidationError on a missing key or another file type, NotFoundError if the
    CampusPlan is missing, CrudError on a write failure.
    """
    if not storage_key:
        raise ValidationError("storage_key is required")
    extension = os.path.splitext(original_filename or "")[1].lower()
    if extension not in presidents_summary_final_report_types:
        raise ValidationError(
            f"The final report must be one of {sorted(presidents_summary_final_report_types)}; "
            f"got {original_filename!r}"
        )

    report = get_or_create_presidents_summary(plan_identifier)
    try:
        document = report.final_report.single()
        if document is None:
            document = Document(
                name=original_filename,
                description=f"Final President's Summary Report {report.report_identifier}",
                include_in_report=False,
            ).save()
            report.final_report.connect(document)
        elif document.name != original_filename:
            document.name = original_filename
            document.save()

        stored_file = register_stored_file(
            storage_key,
            original_filename=original_filename,
            content_type=content_type or presidents_summary_final_report_types[extension],
            size=size,
        )
        link_file_to_node(document, stored_file)
    except (ValidationError, CrudError):
        raise
    except Exception as e:
        raise CrudError(f"Failed to attach the final report to {plan_identifier!r}: {e}")
    return report


def remove_presidents_final_report(plan_identifier: str) -> PresidentsSummaryReport:
    """
    Remove the final file from a campus plan's President's Summary Report.

    The Document was created for this edge alone, so it is deleted with the edge.
    The StoredFile and its blob stay: the same bytes may back another record, and
    gc_orphan_files reclaims them when nothing does. Idempotent.

    Raises NotFoundError if the CampusPlan or its report is missing, CrudError on a
    write failure.
    """
    try:
        plan = CampusPlan.nodes.get(plan_identifier=plan_identifier)
    except CampusPlan.DoesNotExist:
        raise NotFoundError(f"CampusPlan {plan_identifier!r} not found")
    report = plan.presidents_summary.single()
    if report is None:
        raise NotFoundError(f"CampusPlan {plan_identifier!r} has no President's Summary Report")
    try:
        document = report.final_report.single()
        if document is not None:
            document.delete()
    except Exception as e:
        raise CrudError(f"Failed to remove the final report from {plan_identifier!r}: {e}")
    return report


def add_person_to_committee(employee_id, committee_name):
    """
    Assigns a Person to an ATIWorkingGroup based on the provided person_id and committee_name.

    Parameters:
    - employee_id (str): The unique identifier of the Person to be added.
    - committee_name (str): The name of the ATIWorkingGroup to which the Person will be added.

    Returns:
    - str: A message indicating the success or failure of the operation.
    """
    try:
        # Retrieve the Person and ATIWorkingGroup nodes from the database
        person = Person.nodes.get(employee_id=employee_id)
        committee = ATIWorkingGroup.nodes.get(name=committee_name)

        # Create the relationship between the Person and the ATIWorkingGroup
        person.in_ati_working_group.connect(committee)

        return f"Person with ID {employee_id} has been successfully added to the committee '{committee_name}'."
    except Exception as e:
        return f"An error occurred: {str(e)}"