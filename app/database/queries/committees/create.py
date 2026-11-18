#
# COMMITTEE CREATE QUERIES
#
from app.database.graph_schema import *
from app.database.identifiers import (
    make_campus_plan_identifier,
    make_presidents_summary_identifier,
    make_priority_area_summary_identifier,
    make_working_group_plan_identifier,
)
from app.data_config import working_group_names, working_group_abbrevs, presidents_summary_areas
from app.endpoints.data_api.errors.custom_exceptions import (
    CrudError,
    NotFoundError,
    ValidationError,
)


# Working-group abbreviations that get a per-campus WorkingGroupPlan (web/pro/ins mirror the
# SuccessIndicator.composite_key suffix; `ste` (Steering) carries no indicators but gets a plan
# so oversight leads/queries/minutes have an anchor). Sourced from data_config so the campus-plan
# scaffolding set has one home — add com/gov there to have campus plans carry them.
WORKING_GROUP_ABBREVS = working_group_abbrevs


def create_working_group_plan(campus_abbrev: str, year_name: str, working_group_abbrev: str) -> WorkingGroupPlan:
    """
    Create a single WorkingGroupPlan for (campus, year, working_group).

    Connects the required edges:
      - working_group -> ATIWorkingGroup

    The CampusPlan -> WorkingGroupPlan edge is the responsibility of the caller
    (typically `create_campus_plan` below), since this function does not know
    which CampusPlan it should attach to.

    Raises ValidationError on bad inputs, NotFoundError if the working group
    or campus or year is missing, CrudError on a create failure.
    """
    if working_group_abbrev not in WORKING_GROUP_ABBREVS:
        raise ValidationError(
            f"working_group_abbrev must be one of {WORKING_GROUP_ABBREVS}; got {working_group_abbrev!r}"
        )

    try:
        wg_full_name = working_group_names[working_group_abbrev]
    except KeyError:
        raise ValidationError(f"Unknown working group abbreviation: {working_group_abbrev!r}")

    try:
        wg_node = ATIWorkingGroup.nodes.get(name=wg_full_name)
    except ATIWorkingGroup.DoesNotExist:
        raise NotFoundError(f"ATIWorkingGroup '{wg_full_name}' not found")

    plan_identifier = make_working_group_plan_identifier(year_name, campus_abbrev, working_group_abbrev)

    existing = WorkingGroupPlan.nodes.filter(plan_identifier=plan_identifier)
    if existing:
        raise ValidationError(f"WorkingGroupPlan with plan_identifier {plan_identifier!r} already exists")

    try:
        wgp = WorkingGroupPlan(plan_identifier=plan_identifier)
        wgp.save()
        wgp.working_group.connect(wg_node)
        return wgp
    except Exception as e:
        raise CrudError(f"Failed to create WorkingGroupPlan {plan_identifier!r}: {e}")


def create_campus_plan(campus_abbrev: str, year_name: str) -> CampusPlan:
    """
    Create a CampusPlan and its child WorkingGroupPlans — one per campus-plan-carrying
    group in WORKING_GROUP_ABBREVS (registry-derived; web/pro/ins/com/gov/ste as of
    2026-2027).

    Connects the required edges:
      - campus -> Campus
      - academic_year -> AcademicYear
      - working_group_plans -> WorkingGroupPlan (one per group in WORKING_GROUP_ABBREVS)

    Raises ValidationError if a plan already exists for (campus, year),
    NotFoundError if the campus or year node is missing, CrudError on save failure.

    Note: this is the only sanctioned creation path for CampusPlan. Calling
    `CampusPlan(...).save()` directly bypasses the required-relationship wiring
    and the working-group-plan stubs — use this function instead.
    """
    try:
        campus_node = Campus.nodes.get(abbreviation=campus_abbrev)
    except Campus.DoesNotExist:
        raise NotFoundError(f"Campus with abbreviation {campus_abbrev!r} not found")

    try:
        year_node = AcademicYear.nodes.get(name=year_name)
    except AcademicYear.DoesNotExist:
        raise NotFoundError(f"AcademicYear {year_name!r} not found")

    plan_identifier = make_campus_plan_identifier(year_name, campus_abbrev)

    existing = CampusPlan.nodes.filter(plan_identifier=plan_identifier)
    if existing:
        raise ValidationError(f"CampusPlan with plan_identifier {plan_identifier!r} already exists")

    try:
        plan = CampusPlan(plan_identifier=plan_identifier)
        plan.save()
        plan.campus.connect(campus_node)
        plan.academic_year.connect(year_node)
    except Exception as e:
        raise CrudError(f"Failed to create CampusPlan {plan_identifier!r}: {e}")

    for wg_abbrev in WORKING_GROUP_ABBREVS:
        wgp = create_working_group_plan(campus_abbrev, year_name, wg_abbrev)
        plan.working_group_plans.connect(wgp)

    return plan


def _campus_and_year_of(plan: CampusPlan):
    """(campus_abbrev, year_name) read through a CampusPlan's required edges."""
    campus_node = plan.campus.single()
    year_node = plan.academic_year.single()
    if campus_node is None or year_node is None:
        raise CrudError(f"CampusPlan {plan.plan_identifier!r} is missing its campus or academic year edge")
    return campus_node.abbreviation, year_node.name


def get_or_create_presidents_summary(plan_identifier: str) -> PresidentsSummaryReport:
    """
    Return the PresidentsSummaryReport of the CampusPlan `plan_identifier`,
    creating the report on first use.

    Connects the required edge:
      - CampusPlan -[:has_presidents_summary]-> PresidentsSummaryReport

    The report is created lazily because a campus plan exists for months before
    anyone drafts the report. This is the only sanctioned creation path.

    Raises NotFoundError if the CampusPlan is missing, CrudError on a create failure.
    """
    try:
        plan = CampusPlan.nodes.get(plan_identifier=plan_identifier)
    except CampusPlan.DoesNotExist:
        raise NotFoundError(f"CampusPlan {plan_identifier!r} not found")

    existing = plan.presidents_summary.single()
    if existing is not None:
        return existing

    campus_abbrev, year_name = _campus_and_year_of(plan)
    report_identifier = make_presidents_summary_identifier(year_name, campus_abbrev)
    try:
        # A report node can exist without its edge if an earlier create failed
        # between save and connect. Reuse the node so the identifier stays unique.
        report = PresidentsSummaryReport.nodes.get_or_none(report_identifier=report_identifier)
        if report is None:
            report = PresidentsSummaryReport(report_identifier=report_identifier)
            report.save()
        plan.presidents_summary.connect(report)
        return report
    except Exception as e:
        raise CrudError(f"Failed to create PresidentsSummaryReport {report_identifier!r}: {e}")


def get_or_create_priority_area_summary(plan_identifier: str, working_group_abbrev: str) -> PriorityAreaSummary:
    """
    Return the PriorityAreaSummary for one priority area of a campus plan's
    President's Summary Report, creating the summary (and the report) on first use.

    Connects the required edges:
      - PresidentsSummaryReport -[:has_priority_area_summary]-> PriorityAreaSummary
      - PriorityAreaSummary -[:summarizes]-> WorkingGroupPlan

    Raises ValidationError for an abbreviation outside presidents_summary_areas,
    NotFoundError if the CampusPlan or its WorkingGroupPlan is missing, CrudError
    on a create failure.
    """
    if working_group_abbrev not in presidents_summary_areas:
        raise ValidationError(
            f"working_group_abbrev must be one of {presidents_summary_areas}; got {working_group_abbrev!r}"
        )

    report = get_or_create_presidents_summary(plan_identifier)
    plan = CampusPlan.nodes.get(plan_identifier=plan_identifier)
    campus_abbrev, year_name = _campus_and_year_of(plan)

    summary_identifier = make_priority_area_summary_identifier(year_name, campus_abbrev, working_group_abbrev)
    existing = PriorityAreaSummary.nodes.get_or_none(summary_identifier=summary_identifier)
    if existing is not None and report.priority_area_summaries.is_connected(existing):
        return existing

    wgp_identifier = make_working_group_plan_identifier(year_name, campus_abbrev, working_group_abbrev)
    wgp = WorkingGroupPlan.nodes.get_or_none(plan_identifier=wgp_identifier)
    if wgp is None:
        raise NotFoundError(f"WorkingGroupPlan {wgp_identifier!r} not found")

    try:
        summary = existing
        if summary is None:
            summary = PriorityAreaSummary(summary_identifier=summary_identifier)
            summary.save()
        report.priority_area_summaries.connect(summary)
        if not summary.working_group_plan.is_connected(wgp):
            summary.working_group_plan.connect(wgp)
        return summary
    except Exception as e:
        raise CrudError(f"Failed to create PriorityAreaSummary {summary_identifier!r}: {e}")
