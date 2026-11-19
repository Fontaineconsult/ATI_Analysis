"""
Centralized identifier-format helpers for graph nodes that use composite string IDs
(e.g. YearSuccessEvidence.year_identifier, CampusPlan.plan_identifier).

The schema enforces uniqueness of these identifiers via `unique_index=True`. The
*format* is enforced only by the construction code — every code path that builds
one of these identifiers should call the matching helper here so the format stays
consistent across the migration script, factory functions, and any ad-hoc Cypher.

The constants below are also referenced by Cypher queries that slice identifiers
(e.g. the migration's `substring(year_identifier, YEAR_PREFIX_LENGTH)`) — pass
them as query parameters rather than inlining the magic numbers.
"""

# Length of a "YYYY-YYYY" academic-year prefix. Used by Cypher substring()
# operations that strip the year prefix off an existing identifier.
YEAR_PREFIX_LENGTH = 9

IDENTIFIER_SEPARATOR = "-"

# Separator BETWEEN identity coordinates in composite identifiers whose coordinates can
# themselves contain IDENTIFIER_SEPARATOR (e.g. an Interface's backing is an
# Asset.asset_identifier like 'canvas-sfsu'). A double hyphen keeps the coordinates
# parseable: split on SEGMENT_SEPARATOR to recover them, while within-segment slugs keep
# using IDENTIFIER_SEPARATOR.
SEGMENT_SEPARATOR = "--"


def previous_academic_year(year_name: str):
    """'2025-2026' -> '2024-2025'. Returns None if year_name doesn't parse.

    Shared by the campus-plan status read and the single-indicator evidence report,
    which both surface year-over-year status progression (previous -> current).
    """
    if not year_name:
        return None
    try:
        start, end = year_name.split("-")
        return f"{int(start) - 1}-{int(end) - 1}"
    except (ValueError, AttributeError):
        return None


def make_yse_identifier(academic_year: str, indicator_composite_key: str, campus_abbrev: str) -> str:
    """
    Build a YearSuccessEvidence.year_identifier.

    Format: '<year>-<indicator_composite_key>-<campus_abbrev>'
    Example: '2025-2026-5.2-pro-sfsu'
    """
    return IDENTIFIER_SEPARATOR.join([academic_year, indicator_composite_key, campus_abbrev])


def make_campus_plan_identifier(academic_year: str, campus_abbrev: str) -> str:
    """
    Build a CampusPlan.plan_identifier (the document-level parent node).

    Format:  '<year>-<campus_abbrev>'
    Example: '2025-2026-sfsu'
    """
    return IDENTIFIER_SEPARATOR.join([academic_year, campus_abbrev])


def make_working_group_plan_identifier(academic_year: str, campus_abbrev: str, working_group_abbrev: str) -> str:
    """
    Build a WorkingGroupPlan.plan_identifier (a per-group child of a CampusPlan).

    Format:  '<year>-<campus_abbrev>-<working_group_abbrev>'
    Example: '2025-2026-sfsu-web'

    The working_group_abbrev is the 3-letter code used elsewhere in the codebase
    (web / pro / ins), matching the SuccessIndicator composite_key suffix.
    """
    return IDENTIFIER_SEPARATOR.join([academic_year, campus_abbrev, working_group_abbrev])


PRESIDENTS_SUMMARY_SUFFIX = "psr"


def make_presidents_summary_identifier(academic_year: str, campus_abbrev: str) -> str:
    """
    Build a PresidentsSummaryReport.report_identifier. One report exists per
    CampusPlan, so the identifier is the plan identifier plus a fixed suffix.

    Format:  '<year>-<campus_abbrev>-psr'
    Example: '2025-2026-sfsu-psr'
    """
    return IDENTIFIER_SEPARATOR.join([academic_year, campus_abbrev, PRESIDENTS_SUMMARY_SUFFIX])


def make_priority_area_summary_identifier(academic_year: str, campus_abbrev: str, working_group_abbrev: str) -> str:
    """
    Build a PriorityAreaSummary.summary_identifier. One summary exists per report
    per indicator-carrying working group (web / pro / ins).

    Format:  '<year>-<campus_abbrev>-psr-<working_group_abbrev>'
    Example: '2025-2026-sfsu-psr-web'
    """
    return IDENTIFIER_SEPARATOR.join(
        [academic_year, campus_abbrev, PRESIDENTS_SUMMARY_SUFFIX, working_group_abbrev])


def make_report_suggestion_identifier(report_identifier: str, section: str, slug: str) -> str:
    """
    Build a ReportSuggestion.suggestion_identifier from its three identity coordinates.

      - report_identifier : the PresidentsSummaryReport the suggestion belongs to.
      - section           : the text box the suggestion is for, a key from
                            data_config.presidents_summary_sections ('web.milestones').
      - slug              : a short kebab-case name for the idea ('verbit-contract').
                            The /report-suggestions skill names the slug after the
                            thing the idea is about, so a re-run that reaches the
                            same idea MERGEs onto the same node.

    Coordinates are joined with SEGMENT_SEPARATOR because report_identifier
    already contains IDENTIFIER_SEPARATOR hyphens.

    Format:  '<report_identifier>--<section>--<slug>'
    Example: '2025-2026-sfsu-psr--web.milestones--verbit-contract'
    """
    return SEGMENT_SEPARATOR.join([report_identifier, section, slug])


def make_asset_identifier(title_slug: str, locus: str) -> str:
    """
    Build an Asset.asset_identifier.

    Scope is part of asset identity, so the locus (where remediation authority sits)
    disambiguates the same nominal system across scopes: the CSU-wide Canvas resolves
    into 'canvas-systemwide' vs the campus-scoped 'canvas-sfsu'. `title` alone cannot
    carry this, which is why the unique index lives on the composite identifier instead.

    `locus` is a campus abbreviation (campus scope), a vendor slug (vendor scope),
    or the literal 'systemwide' / 'regional'.

    Format:  '<title_slug>-<locus>'
    Example: 'canvas-sfsu', 'canvas-systemwide', 'popetech-instructure'
    """
    return IDENTIFIER_SEPARATOR.join([title_slug, locus])


def make_interface_identifier(backing: str, locus_slug: str, function: str, title_slug: str) -> str:
    """
    Build an Interface.interface_identifier from its four identity coordinates.

    An Interface's identity is a signature of where work converges:
      - backing    : the backing Asset.asset_identifier ('canvas-sfsu'), or the literal
                     'standalone' when no owned asset sits behind it.
      - locus_slug : the named structural zone within the backing ('course-shells'),
                     governed free text, slugified.
      - function   : the institutional purpose the interface serves
                     ('teaching-and-learning'); an identity-bearing controlled-vocab key.
      - title_slug : slug of the human title; title is part of identity.

    Coordinates are joined with SEGMENT_SEPARATOR (not IDENTIFIER_SEPARATOR), because
    `backing` already contains IDENTIFIER_SEPARATOR hyphens — the double-hyphen keeps the
    four coordinates parseable.

    Format:  '<backing>--<locus_slug>--<function>--<title_slug>'
    Example: 'canvas-sfsu--course-shells--teaching-and-learning--canvas-course-shells'
    """
    return SEGMENT_SEPARATOR.join([backing, locus_slug, function, title_slug])


def make_component_identifier(parent: str, title_slug: str) -> str:
    """
    Build a Component.component_identifier.

    A Component is a WCAG-grain element that is part_of an Interface. Its identity is the
    parent Interface's identifier (or the literal 'standalone' when not yet attached) plus
    the slug of its title. The parent prefix guarantees global uniqueness; the composite is
    reached via the part_of edge rather than parsed, so a SEGMENT_SEPARATOR collision with
    the parent's own separators is harmless.

    Format:  '<parent>--<title_slug>'
    Example: 'canvas-sfsu--course-shells--teaching-and-learning--canvas-course-shells--video-player'
    """
    return SEGMENT_SEPARATOR.join([parent, title_slug])


def make_tool_identifier(title_slug: str) -> str:
    """
    Build a Tool.tool_identifier.

    A Tool is an instrument of remediation work (Pope Tech, Equidox, an OCR engine).
    Unlike Asset/Interface it has no scope/locus dimension, so its identity is just the
    slug of its product name. Kept as a helper for consistency with the other composite
    identifiers — every code path that builds one should go through identifiers.py.

    Format:  '<title_slug>'
    Example: 'pope-tech', 'equidox'
    """
    return title_slug


def make_taap_identifier(asset_identifier: str, requesting_unit_slug: str, year: str) -> str:
    """
    Build a TAAP.taap_identifier from its three identity coordinates.

    A Temporary Alternate Access Plan is written for one ICT asset, for one requesting
    unit, in one year. Title cannot carry identity: Sonoma State holds four separate
    Humanity plans, one per department, all titled "Humanity". The year is the calendar
    year of the form's creation date (an annual renewal is a new plan that `supersedes`
    the old one, so the same asset and unit recur across years).

      - asset_identifier     : the covered Asset.asset_identifier ('handshake-ssu').
      - requesting_unit_slug : slug of the requesting OrgUnit's name ('career-center').
      - year                 : 'YYYY' of the creation date.

    Coordinates are joined with SEGMENT_SEPARATOR because asset_identifier already
    contains IDENTIFIER_SEPARATOR hyphens.

    Format:  '<asset_identifier>--<requesting_unit_slug>--<YYYY>'
    Example: 'handshake-ssu--career-center--2026'
    """
    return SEGMENT_SEPARATOR.join([asset_identifier, requesting_unit_slug, year])


# Separator between a descriptor handle's kind prefix and its target coordinates. The
# kind prefix (`node_type:` / `field:` / `field_value:`) namespaces handles so they don't
# collide and so the app can tell a handle's kind from its prefix.
DESCRIPTOR_HANDLE_SEPARATOR = ":"


def make_node_type_handle(label: str) -> str:
    """
    Build a UniversalDescriptor.descriptor_handle for a node-type descriptor.

    Format:  'node_type:<Label>'
    Example: 'node_type:Interface'
    """
    return f"node_type{DESCRIPTOR_HANDLE_SEPARATOR}{label}"


def make_field_handle(label: str, field: str) -> str:
    """
    Build a UniversalDescriptor.descriptor_handle for a field descriptor (a field on a
    specific node type).

    Format:  'field:<Label>.<field>'
    Example: 'field:Interface.function'
    """
    return f"field{DESCRIPTOR_HANDLE_SEPARATOR}{label}.{field}"


def make_field_value_handle(field: str, value: str) -> str:
    """
    Build a UniversalDescriptor.descriptor_handle for a field-value descriptor (a single
    controlled-vocabulary value of a field, so each choice can be described on its own).

    Format:  'field_value:<field>.<value>'
    Example: 'field_value:function.teaching-and-learning'
    """
    return f"field_value{DESCRIPTOR_HANDLE_SEPARATOR}{field}.{value}"


# --- Meta-scaffold handles -----------------------------------------------------------------
# Principle.handle uses the same kind-prefix discipline as the descriptor handles above. The
# meta-graph anchors on UniversalDescriptor, so there is no separate SchemaElement handle —
# a relationship-type descriptor gets a `rel_type:` handle here (alongside node_type/field/
# field_value built above).

def make_rel_type_handle(rel_type: str) -> str:
    """
    UniversalDescriptor.descriptor_handle for a relationship-type descriptor.

    Format:  'rel_type:<rel>'
    Example: 'rel_type:develops'
    """
    return f"rel_type{DESCRIPTOR_HANDLE_SEPARATOR}{rel_type}"


def make_principle_handle(slug: str) -> str:
    """Principle handle. Format: 'principle:<slug>' (e.g. 'principle:closest-to-capacity')."""
    return f"principle{DESCRIPTOR_HANDLE_SEPARATOR}{slug}"


def make_evidence_requirement_handle(composite_key: str, level: str, seq: int) -> str:
    """
    EvidenceRequirement.handle — one bar element of a success indicator's companion
    guide, decomposed from the prose that used to live in
    SuccessIndicator.established_example / managed_example / optimizing_example.

    Format:  'evidence:<composite_key>:<level>:<seq>'
    Example: 'evidence:4.6-pro:established:4'

    Sequence-numbered rather than element-named ('...:output') on purpose. Element
    names are not unique by contract — nothing stops a curator adding a second
    Output requirement through the settings UI — and a handle that can collide is
    worse than one that reads less nicely. `element` stays a queryable property;
    the handle only has to be stable and unique.
    """
    return (f"evidence{DESCRIPTOR_HANDLE_SEPARATOR}{composite_key}"
            f"{DESCRIPTOR_HANDLE_SEPARATOR}{level}{DESCRIPTOR_HANDLE_SEPARATOR}{seq}")


def normalize_email(email):
    """Person.email is the identity key, so it is stored in one form: trimmed and
    lowercased. Returns None for a missing or blank value, so a person without an
    email carries no email property and stays clear of the uniqueness constraint.
    Raises ValueError for a value with no '@', such as a job title typed into the
    email field."""
    if email is None:
        return None
    value = str(email).strip().lower()
    if not value:
        return None
    if "@" not in value:
        raise ValueError(f"Not an email address: {email!r}")
    return value
