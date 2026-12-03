"""
Centralized vocabulary / choice constants for the ATI app.

This module holds pure string vocabularies and lookup maps. It must NOT import
from app.database.graph_schema (which would create a cycle, since graph_schema
imports from here). Class registries that map strings to neomodel classes live
in app/database/class_factory.py.
"""

# =============================================================================
# Working groups — THE single source of truth for the SET of ATI working groups.
# Everything below (the lookup maps, the evidence/report vocabulary, the campus-plan
# abbrev set, and the evidence-query gate) DERIVES from this list. Add a group here
# and it propagates; do not hand-edit the derived maps. seed_working_groups.py MERGEs
# one ATIWorkingGroup per entry (idempotent, keyed on `name`).
#   has_indicators — carries Goals/SuccessIndicators; appears in the evidence/report vocab
#     `working_groups` and in the evidence-query gate. Steering is coordination-only (False).
#   campus_plan    — gets a per-campus WorkingGroupPlan (create_campus_plan / AY rollover /
#     seed_working_groups --backfill-plans). ALL groups carry campus plans as of 2026-2027:
#     com/gov flipped True with their 2026-2027 indicator sets (existing years are NOT
#     backfilled — their WGPs first appear when a year is created after the flip);
#     Steering is True though it has no indicators.
# Order matters: the ordered derivations (`working_groups`, `working_group_abbrevs`)
# preserve registry order.
# =============================================================================
WORKING_GROUP_DEFS = [
    {"abbrev": "web", "name": "Web",                             "url_slug": "web",                     "has_indicators": True,  "campus_plan": True},
    {"abbrev": "pro", "name": "Procurement",                     "url_slug": "procurement",             "has_indicators": True,  "campus_plan": True},
    {"abbrev": "ins", "name": "Instructional Materials",         "url_slug": "instructional-materials", "has_indicators": True,  "campus_plan": True},
    {"abbrev": "com", "name": "Communication & Training",        "url_slug": "communication-training",  "has_indicators": True,  "campus_plan": True},
    {"abbrev": "gov", "name": "Governance, Planning & Policies", "url_slug": "governance",              "has_indicators": True,  "campus_plan": True},
    {"abbrev": "ste", "name": "Steering",                        "url_slug": "steering",                "has_indicators": False, "campus_plan": True},
]

# Indicator-carrying groups (evidence/report surfaces). Helper for the derivations below.
_INDICATOR_DEFS = [d for d in WORKING_GROUP_DEFS if d["has_indicators"]]

# Abbrev/name -> canonical ATIWorkingGroup.name (ALL groups; both key forms accepted).
# Derived from WORKING_GROUP_DEFS.
working_group_names = {
    **{d["abbrev"]: d["name"] for d in WORKING_GROUP_DEFS},
    **{d["name"]: d["name"] for d in WORKING_GROUP_DEFS},
}

# Abbrev/name -> 3-letter code, for building SuccessIndicator.composite_key. Only groups
# that carry indicators (Steering has none). Derived.
compsite_key_wg_names = {
    **{d["abbrev"]: d["abbrev"] for d in _INDICATOR_DEFS},
    **{d["name"]: d["abbrev"] for d in _INDICATOR_DEFS},
}

# Abbreviations that participate in per-campus WorkingGroupPlan creation (create_campus_plan,
# the AY rollover, seed_working_groups --backfill-plans). Mirrors WORKING_GROUP_ABBREVS in
# queries/committees/create.py. Derived from the `campus_plan` flag.
working_group_abbrevs = tuple(d["abbrev"] for d in WORKING_GROUP_DEFS if d["campus_plan"])

academic_years = [
    "2019-2020",
    "2020-2021",
    "2021-2022",
    "2022-2023",
    "2023-2024",
    "2024-2025",
    "2025-2026",
    "2026-2027",
]

implementation_types = [
    "Process",
    "Project",
    "Procedure",
    "Service",
    "Guidance",
    "Tracking",
    "InternalPolicy",
]

documentation_types = [
    "document",
    "webpage",
    "message",
    "note",
    "metric",
]

documentation_relationships = {
    "document": "supporting_documents",
    "webpage": "supporting_webpages",
    "message": "supporting_messages",
    "note": "supporting_notes",
    "Note": "supporting_notes",
    "metric": "supporting_metrics",
}

# What counts as documentation when deciding whether an implementation is
# documented at all, per implementation type. Notes and messages are
# annotations and never count. A Tracking is a record kept over time, so the
# metrics it holds are its documentation too. Mirrored in the frontend by
# DOCUMENTATION_RULES in graph_components/implementation/implementationConfig.js.
DEFAULT_DOCUMENTATION_POOL = ("documents", "webpages")
documentation_pools = {
    "Tracking": ("documents", "webpages", "metrics"),
}


def documentation_pool(implementation_type):
    """The documentation kinds that count for this implementation type."""
    return documentation_pools.get(implementation_type, DEFAULT_DOCUMENTATION_POOL)


implementor_classes = {
    "Process": "implements_process",
    "Project": "implements_project",
    "Procedure": "implements_procedure",
    "Service": "implements_service",
    "Guidance": "implements_guidance",
    "Tracking": "implements_tracking",
}

status_levels = [
    "Not Started",
    "Initiated",
    "Defined",
    "Established",
    "Managed",
    "Optimizing",
]

message_types = [
    "e-mail",
    "voice mail",
    "text message",
    "letter",
    "memo",
    "report",
    "meeting minutes",
    "presentation",
]

metric_types = [
    "tabular",
    "graphical",
    "descriptive",
]

# URL-slug -> canonical name, for the evidence query endpoint (GET /evidence/<slug>/<ay>).
# The endpoint gate: a slug is queryable iff it's a key here. Only indicator-carrying groups
# (Steering has no evidence). Derived — registering a has_indicators group makes its slug
# queryable with no endpoint change.
working_group_names_web_query = {d["url_slug"]: d["name"] for d in _INDICATOR_DEFS}

# Flat list of indicator-carrying working-group names, in registry order — the evidence/
# report/export vocabulary iterated across the app. Derived.
working_groups = [d["name"] for d in _INDICATOR_DEFS]

# Plan lifecycle status. THE single source of truth — the write-path validator in
# queries/implementation/update.py and the frontend's planStatus.js both derive from
# this list, and nothing should re-declare it.
#
# "Completed" (not "Complete"): that is what every Plan in the graph carries, what the
# accomplishment auto-create branch in update_plan keys on, and what the campus-plan
# and Plans/Accomplishments views order by. The list said "Complete" while the
# validator said "Completed", so the Annotations-tab Plan form — which built its
# options from the wrong spelling — 500'd on every save at that status.
plan_statuses = [
    "Not Started",
    "In Progress",
    "Completed",
    "On Hold",
    "Abandoned",
]

evidence_descriptions = [
    "procedure",
    "resource",
    "documentation",
    "documentation_evidence",
]

# Trajectory: direction of travel on a ProgressUpdate, orthogonal to absolute StatusLevel.
# Stored values are dict keys; dict values are human-readable display labels.
trajectory_choices = {
    "improving": "Improving",
    "on_track":  "On Track",
    "stagnant":  "Stagnant",
    "at_risk":   "At Risk",
    "failing":   "Failing",
}

# Asset class: what kind of ICT the asset is — shorthand for which §508 stewardship
# capacities typically attach and to whom. Stored values are dict keys.
asset_classes = {
    "institutional_system": "Institutional System",
    "employee_content":     "Employee-Authored Content",
    "third_party_service":  "Third-Party Service",
    "infrastructure":       "Infrastructure",
}

# Asset scope: the level at which the asset is deployed/owned. Scope is part of asset
# identity (the same nominal system can resolve into assets at different scopes).
asset_scopes = {
    "systemwide": "Systemwide",
    "regional":   "Regional",
    "campus":     "Campus",
    "vendor":     "Vendor-Controlled",
}

# TAAP outcome: the equivalent-facilitation result when full conformance isn't achievable
# (Title II §35.205). Stored values are dict keys. The labels quote the "Process Outcome"
# section of the CSU TAAP form (template 3.2 051225); the keys predate the form and are
# kept stable because graph descriptors already define them.
#   equally_effective     = "Meets all six legal requirements: Equally Effective"
#   non_equal_alternative = "Meets some (1-5) legal requirements: Partially Equally Effective"
#   referral              = "Unable to provide alternative means of access: Need for
#                            Individualized Accommodation"
taap_outcomes = {
    "equally_effective":     "Equally Effective",
    "non_equal_alternative": "Partially Equally Effective",
    "referral":              "Individualized Accommodation",
}

# The CSU TAAP form (Temporary Alternative Access Plan, template "Version 3.2 051225") is a
# fixed instrument. Its checkbox sections are stored as arrays of the keys below so a plan
# can be queried by what was checked. Labels quote the form; keys are stable slugs.
TAAP_TEMPLATE_VERSION = "3.2 051225"

# "Affected User Groups" — choose all that apply.
taap_user_groups = {
    "blindness":                  "Blindness",
    "low_vision":                 "Low Vision",
    "deafness":                   "Deafness",
    "hard_of_hearing":            "Hard of Hearing",
    "limited_manual_dexterity":   "Limited Manual Dexterity",
    "cognitive_disability":       "Cognitive Disability",
    "speech_disabilities":        "Speech Disabilities",
    "photosensitivity":           "Photosensitivity",
    "limited_reach_and_strength": "Limited Reach and Strength",
}

# "Requirements Checklist" — the six legal requirements an alternative must meet to be
# equally effective. The form also lists "Saved the document in the ATI Systemwide ACR
# Repository" under this heading; that line is a distribution action, not a legal
# requirement, and lives in taap_distribution_actions instead.
taap_requirements = {
    "same_information":       "Allows access to the same information, engagement, and services.",
    "same_availability":      "Offers the same availability as the primary solution.",
    "independent_access":     "Can be accessed independently without additional assistance.",
    "no_disparate_burden":    "Does not result in disparate burden or impact on the user.",
    "equivalent_ease_of_use": "Has substantially equivalent ease of use.",
    "privacy_protected":      "Protects the privacy of the individuals affected.",
}

# "Institutional Risk" and "Accommodation Requirements" share one three-level scale. The
# form ties each level to the requirements count: high = 0 met, moderate = 1 to 5,
# low = all 6.
taap_risk_levels = {
    "high":     "High",
    "moderate": "Moderate",
    "low":      "Low",
}

# "Product Specific Accessibility Statement" — what the drafted statement includes.
taap_statement_elements = {
    "known_barriers":     "Known barriers in the product interface.",
    "impacted_groups":    "Impacted disability groups.",
    "link_to_plan":       "Link or reference to this document.",
    "disclaimer":         "Disclaimer: best effort was made, but unknown barriers may remain.",
    "assistance_contact": "Contact for further accessibility assistance.",
}

# "Communication and Distribution" — actions taken so the plan can be found.
taap_distribution_actions = {
    "syllabi":               "Posted the Accessibility Statement in course syllabi.",
    "point_of_access":       "Posted the Accessibility Statement where the product is accessed.",
    "requesting_department": "Provided copies of this document to Requesting Department/Area.",
    "disability_services":   "Provided copies of this document to Disability Services Office.",
    "human_resources":       "Provided copies of this document to Human Resources (ADA Coordinators).",
    "it_help_desk":          "Provided copies of this document to IT Help Desk.",
    "acr_repository":        "Saved the document in the ATI Systemwide ACR Repository.",
    "other":                 "Other",
}

# "Administrative Approval" — the role each signer signs in. SF State forms carry all
# three; Sonoma State forms carry the first two.
taap_signer_roles = {
    "department_head":    "Department Chair/Manager",
    "division_executive": "Dean/Division Vice President",
    "ada_coordinator":    "ADA Compliance Officer",
}

# "Referenced Documentation" — the four link slots at the top of the form. Each becomes a
# `references` edge from the TAAP to a Document or Webpage carrying this kind.
taap_reference_kinds = {
    "acr":             "Product Accessibility Conformance Report (ACR)",
    "vendor_demo":     "Vendor Accessibility Demonstration Results",
    "testing_results": "Manual or Automated Testing Results",
    "vendor_roadmap":  "Vendor Accessibility Roadmap",
}

# TAAP lifecycle. A plan is reviewed annually or at renewal of the ICT; a renewal is a new
# TAAP node that `supersedes` the old one, which moves to `renewed`. `retired` means the
# vendor resolved the barriers and no plan is needed. Stored values are dict keys.
taap_statuses = {
    "draft":              "Draft",
    "awaiting_signature": "Awaiting Signature",
    "signed":             "Signed",
    "under_review":       "Under Review",
    "renewed":            "Renewed",
    "expired":            "Expired",
    "retired":            "Retired",
}

# Interface function: the institutional purpose a surface serves — what it is FOR.
# Identity-bearing (one of the four coordinates of the interface signature) and
# single-valued per interface. Program-shaped: aligns with how §504/Title II frame the
# institution's programs/activities. Kept small and uncontestable to minimize false
# splits. Stored values are dict keys; changing a key re-identifies interfaces, so the
# keys are stable.
functions = {
    "teaching-and-learning":            "Teaching & Learning",
    "information-and-communication":    "Information & Communication",
    "service-and-self-administration":  "Service & Self-Administration",
    "internal-operations":              "Internal Operations",
}

# Component kind: the functional role of a WCAG-grain element, defined by what kind of
# thing it is to interact with — NOT by the substrate behind it. A standalone PDF and a
# Canvas course file can be the same kind because they play the same role. Kind lives on
# the Component (where it is homogeneous and where WCAG attaches), NOT on the Interface
# (a single interface is kind-heterogeneous). Stored values are dict keys (neomodel
# `choices=` requires a dict; the labels are what an app surfaces).
component_kinds = {
    "web-surface":           "Web Surface",            # page or web/mobile application rendered in a browser/web runtime
    "structured-document":   "Structured Document",    # PDF, word-processor, presentation, spreadsheet — read/rendered docs
    "time-based-media":      "Time-Based Media",       # video, audio
    "interactive-component": "Interactive Component",   # forms, widgets, embedded tools (LTIs)
    "static-non-text":       "Static Non-Text",        # standalone image or graphic
}

# Coverage domain: the declared "what we track" — institution-chosen domains of ATI
# attention. Orthogonal to function (purpose) and provenance (how it became known).
coverage_domains = {
    "library-assets":               "Library Assets",
    "social-media":                 "Social Media",
    "marketing-communications":     "Marketing & Communications",
    "publisher-content":            "Publisher Content",
    "course-content":               "Course Content",
    "emerging-instructional-tech":  "Emerging Instructional Tech",
    "administrative-systems":        "Administrative Systems",
    "academic-services":              "Academic Services",
    'human-resource-services':        "Human Resource Services",
    'campus-map':                    "Campus Map",
    'public-webpages':                "Public Webpages",

}

# Audience: who encounters the interface. The label carries the governing legal basis,
# because the duty and its accommodation population differ by audience.
audiences = {
    "students":                  "Students",                   # enrolled students — §504 + Title II (DPRC accommodation population)
    "employees":                 "Employees",                  # faculty & staff — Title I + §504 (HR accommodation population; FEHA in CA)
    "applicants-for-employment": "Applicants for Employment",  # job applicants — Title I reaches hiring
    "prospective-students":      "Prospective Students",       # recruitment/admissions audience — Title II + §504
    "general-public":            "General Public",             # community, visitors, non-affiliated users — Title II + §504
}

# Provenance: how an interface became known to the ATI. The declared-vs-enacted gap is
# diagnostic (it is NOT meant to be eliminated): declared = the ATI named it up front;
# enacted = it emerged from where remediation actually clustered; both = surfaced both ways.
interface_provenances = {
    "declared": "Declared",
    "enacted":  "Enacted",
    "both":     "Both",
}


# Descriptor kind: what flavor of ontology element a UniversalDescriptor describes. Drives
# which factory helper builds its handle (make_node_type_handle / make_field_handle /
# make_field_value_handle in identifiers.py) and which target_* coordinates are required.
# Stored values are dict keys.
descriptor_kinds = {
    "node_type":   "Node Type",
    "field":       "Field",
    "field_value": "Field Value",
    "rel_type":    "Relationship Type",  # a relationship type in our schema (e.g. 'develops')
}


# Query category: the KIND of decision a pending question needs — framed by question
# TYPE, not subject. A Query is raised under a WorkingGroupPlan and drives campus plans
# and YSE. Stored values are dict keys; values are display labels.
query_categories = {
    "policy_decision":         "Policy Decision",
    "resource_request":        "Resource Request",
    "technical_clarification": "Technical Clarification",
    "risk_compliance":         "Risk / Compliance",
    "information_gap":          "Information Gap",
    # Someone in the room OFFERED a document and it has not arrived — an agenda,
    # an attendance list, a slide deck, a policy text. Distinct from an
    # information gap: the answer is not unknown, the artifact is simply not in
    # hand yet, and the ask is "please send it" rather than "please find out".
    # These are what a post-meeting follow-up chases.
    "artifact_request":        "Artifact Request",
}

# Query status: lifecycle of a pending question from raised to answered. Settling is
# independent of any meeting. Stored values are dict keys; values are display labels.
query_statuses = {
    "open":        "Open",
    "in_progress": "In Progress",
    "settled":     "Settled",
}


# ---------------------------------------------------------------------------
# Person involvement — how a person takes part in the ATI (graph_schema.Person
# .ati_involvement). Independent of Person.active, which says only whether the
# person is still in their role. A member sits on a committee or working group;
# a contributor does ATI work without a seat; a contact appears in ATI records
# (signs a TAAP, maintains a page, works for a vendor) without taking part.
# Imports create contacts and never promote anyone. People pickers offer members
# and contributors; contacts stay reachable from the records they appear on.
# ---------------------------------------------------------------------------
ati_involvement_levels = {
    "member":      "Member",
    "contributor": "Contributor",
    "contact":     "Contact",
}
PARTICIPANT_INVOLVEMENT = ("member", "contributor")


# ---------------------------------------------------------------------------
# Recommendation lifecycle — improvements identified at the end of a review
# cycle for one YSE (graph_schema.Recommendation). Recommendations are records:
# they resolve via status + resolution prose, never deletion.
# ---------------------------------------------------------------------------
recommendation_statuses = {
    "open":      "Open",
    "addressed": "Addressed",
    "dismissed": "Dismissed",
}


# ---------------------------------------------------------------------------
# FollowUp lifecycle — the post-meeting message that chases the gaps a meeting
# left open (graph_schema.FollowUp). One per community-of-practice x campus
# slice, because that is the audience that shares the ground being chased.
# ---------------------------------------------------------------------------
followup_statuses = {
    "draft": "Draft",
    "sent":  "Sent",
}


# ---------------------------------------------------------------------------
# Concern lifecycle — an issue raised against one YSE for which no path to
# resolution has been defined yet (graph_schema.Concern). A concern is a
# deliberately unstable state: it exists to LEAVE, by becoming a Recommendation
# (something should change) or a Plan (someone will do something), or by being
# dismissed. Like recommendations, concerns are records — they never delete,
# and a converted concern keeps an edge to whatever it became.
# ---------------------------------------------------------------------------
concern_statuses = {
    "open":      "Open",
    "converted": "Converted",
    "dismissed": "Dismissed",
}


# ---------------------------------------------------------------------------
# President's Summary Report lifecycle (graph_schema.PresidentsSummaryReport).
# The report reads live graph data while it is a draft. "submitted" means the
# campus emailed the generated document to the president, and "acknowledged"
# means the president signed it.
# ---------------------------------------------------------------------------
presidents_summary_statuses = {
    "draft":        "Draft",
    "submitted":    "Submitted",
    "acknowledged": "Acknowledged",
}

# The three priority areas the template gives a section to, as working-group
# abbreviations in template order. One PriorityAreaSummary exists per area.
presidents_summary_areas = ["web", "ins", "pro"]

# Text fields of one area section. Keys are the API names and values are the
# PriorityAreaSummary properties that store them. The template asks for the
# testing statement under Web only.
presidents_summary_area_fields = {
    "milestones": "milestones_narrative",
    "testing":    "testing_statement",
    "priorities": "priorities_narrative",
}
presidents_summary_web_only_fields = ["testing"]

# File types accepted as a report's final file (PresidentsSummaryReport.has_final_report):
# the exported Word document, or the PDF made from it. Extension -> content type.
presidents_summary_final_report_types = {
    ".docx": "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
    ".pdf": "application/pdf",
}

# How the report names a success indicator. The graph's composite key ("1.6-ins") is
# internal; the report prints the area prefix first ("IM-1.6"). The exporter rewrites
# every composite key in the saved text when it renders, so writers may use either form.
presidents_summary_indicator_prefixes = {
    "web": "WEB",
    "ins": "IM",
    "pro": "PRO",
    "com": "CT",
    "gov": "GOV",
}

# A note under Status at a Glance for a year whose statuses were measured differently
# from the year before. Printed with a "**" mark, after the "*" note on the previous-year
# counts. Keyed by academic year; a year with no entry prints no note.
presidents_summary_status_notes = {
    "2025-2026": "Some statuses are lower than in 2024-25 because the Chancellor's Office "
                 "provided Bar Coverage: specific examples of the evidence each status level "
                 "requires for each indicator. Each status was measured against those examples, "
                 "which made the assessment more exact.",
}

# One sentence under each area heading of the report, saying what the area is
# responsible for. The report's readers are not ATI members.
presidents_summary_area_descriptions = {
    "web": "The Web area is responsible for the accessibility of campus websites and web "
           "applications, from design and testing through repair.",
    "ins": "The Instructional Materials area is responsible for the accessibility of course "
           "content, including textbooks, Canvas materials, captioned media and alternate "
           "formats for students with disabilities.",
    "pro": "The Procurement area is responsible for reviewing the accessibility of information "
           "and communication technology before the campus buys or renews it.",
}

# Every text box of the report, as one flat key list. Report-level boxes use
# their API field name. Area boxes use '<area>.<field>', e.g. 'web.milestones'.
# A ReportSuggestion names the box it belongs to with one of these keys, and
# the frontend's draft keys (presidentsReportConfig.ALL_DRAFT_KEYS) match them.
presidents_summary_sections = ["executive_summary", "support_requested"] + [
    f"{area}.{field}"
    for area in presidents_summary_areas
    for field in presidents_summary_area_fields
    if area == "web" or field not in presidents_summary_web_only_fields
]

# Labels a ReportSuggestion may point at through drawn_from. An idea can rest
# on structured work (a Plan, an Accomplishment, an indicator's evidence) or on
# something said in a meeting that no structured node holds (MeetingMinutes,
# Note). The list is the allowlist create_report_suggestion checks, and the
# order is the order the modal lists an idea's sources in.
report_suggestion_source_labels = [
    "Plan", "Accomplishment", "YearSuccessEvidence", "SuccessIndicator",
    "Concern", "Recommendation", "Query", "Metric", "Tracking",
    "MeetingMinutes", "Note",
]


# ---------------------------------------------------------------------------
# SupportRequest (graph_schema.SupportRequest). A request the campus ATI
# program addresses to campus leadership. The need types are the four the
# Chancellor's Office template names under "Support Requested from Leadership".
# Support requests are records. They resolve through status and `response`,
# never deletion.
# ---------------------------------------------------------------------------
support_need_types = {
    "funding":      "Funding",
    "staffing":     "Staffing",
    "policy":       "Policy",
    "coordination": "Coordination across divisions",
}

support_request_statuses = {
    "open":              "Open",
    "granted":           "Granted",
    "partially_granted": "Partially Granted",
    "declined":          "Declined",
    "withdrawn":         "Withdrawn",
}


# ---------------------------------------------------------------------------
# Evidence strength — how strongly an implementation's is_evidence_for link
# addresses the requirements of the success indicator it evidences. Stored as
# an integer 0-3 on the relationship itself (graph_schema.IsEvidenceForRel);
# an absent value means "unrated". Ordered: higher = stronger evidence.
# ---------------------------------------------------------------------------
evidence_strength_levels = {
    0: "No Contribution",
    1: "Indirect Support",
    2: "Partial",
    3: "Full",
}

# ---------------------------------------------------------------------------
# Evidence control — who operates the practice behind an evidence link,
# RELATIVE to that evidence's owners (the same implementation can be internal
# to one campus/WG's evidence and external to another's). Absent/None =
# unspecified. External makes a dependency visible: the owners rely on a
# practice they don't directly control (another unit, SFBRN-shared, the
# Chancellor's Office, or a vendor) — maturity reviews grade their INTERFACE
# to it, not the practice itself.
# ---------------------------------------------------------------------------
evidence_control_choices = {
    "internal": "The evidence owners operate this practice themselves.",
    "external": "The owners rely on a practice they don't directly control (another unit, SFBRN, the CO, a vendor).",
}

# --- Evidence requirements ---------------------------------------------------------------
# The STRUCTURE of a companion-guide bar. The requirement TEXT itself is graph-resident
# (EvidenceRequirement nodes hanging off the SuccessIndicator) — deliberately not here,
# because it is authored content that curators edit, not a controlled vocabulary.

evidence_requirement_levels = {
    "established": "The bar a campus must clear to claim Established for this indicator.",
    "managed":     "Additional bar for Managed — tracking procedures and collected success data.",
    "optimizing":  "Additional bar for Optimizing — regular administrative review of that data.",
}

# The bar elements as the companion guides actually write them. `element` is optional on an
# EvidenceRequirement: eight indicators state their Established bar as unlabelled prose
# bullets, and an unlabelled requirement is left unlabelled rather than guessed at.
evidence_requirement_elements = {
    "Position":              "Who is responsible, and whether that responsibility is documented.",
    "Budget":                "Staff time, tooling and funding allocated to the work.",
    "Procedures":            "The documented process that makes the work repeatable.",
    "Output":                "The records or artifacts the practice leaves behind.",
    "Metrics":               "What is measured to manage the practice (Managed level).",
    "Administrative Review": "Regular review of the collected data (Optimizing level).",
}

# Which rubric dimension each element grades against, so an EvidenceRequirement can roll up
# to the same three dimensions the generic Status Level rubric uses.
evidence_requirement_rubric_dimensions = {
    "Position":              "resources",
    "Budget":                "resources",
    "Procedures":            "procedures",
    "Output":                "documentation_evidence",
    "Metrics":               "documentation_evidence",
    "Administrative Review": "procedures",
}


evidence_strength_descriptions = {
    0: "Does not address any requirement of the success indicator — review whether the link belongs at all.",
    1: "Supports the success indicator indirectly — enabling or adjacent work that does not itself address the indicator's requirements.",
    2: "Directly addresses some, but not all, of the success indicator's requirements.",
    3: "Directly and completely addresses the success indicator's requirements.",
}


# ---------------------------------------------------------------------------
# Public vocabularies surfaced to the frontend (read-only).
#
# This is the single source of truth: the frontend fetches these over
# GET /ati/data-api/v1/settings (see endpoints/data_api/settings.py) instead of
# hardcoding its own copies. To expose a NEW vocabulary, define it above and add
# one line here — that is the only file to edit.
#
# Only display vocabularies belong here. The structural maps that drive dispatch
# logic (implementor_classes, documentation_relationships, working_group_names,
# implementation_types, documentation_types, compsite_key_wg_names,
# working_group_names_web_query, evidence_descriptions) are deliberately NOT
# exposed — they are code, not settings.
# ---------------------------------------------------------------------------
PUBLIC_VOCABULARIES = {
    # interfaces
    "functions":             functions,
    "coverage_domains":      coverage_domains,
    "audiences":             audiences,
    "interface_provenances": interface_provenances,
    # components
    "component_kinds":       component_kinds,
    # assets / TAAPs
    "asset_classes":         asset_classes,
    "asset_scopes":          asset_scopes,
    "taap_outcomes":         taap_outcomes,
    "taap_user_groups":          taap_user_groups,
    "taap_requirements":         taap_requirements,
    "taap_risk_levels":          taap_risk_levels,
    "taap_statement_elements":   taap_statement_elements,
    "taap_distribution_actions": taap_distribution_actions,
    "taap_signer_roles":         taap_signer_roles,
    "taap_reference_kinds":      taap_reference_kinds,
    "taap_statuses":             taap_statuses,
    # plans / progress
    "trajectory_choices":    trajectory_choices,
    "plan_statuses":         plan_statuses,
    # evidence / indicators / reference
    "status_levels":         status_levels,
    "evidence_strength_levels":       evidence_strength_levels,
    "evidence_strength_descriptions": evidence_strength_descriptions,
    "evidence_control_choices":       evidence_control_choices,
    "evidence_requirement_levels":    evidence_requirement_levels,
    "evidence_requirement_elements":  evidence_requirement_elements,
    "working_groups":        working_groups,
    "message_types":         message_types,
    "metric_types":          metric_types,
    "academic_years":        academic_years,
    # ontology descriptions
    "descriptor_kinds":      descriptor_kinds,
    # queries (pending questions)
    "query_categories":      query_categories,
    "query_statuses":        query_statuses,
    "recommendation_statuses": recommendation_statuses,
    "concern_statuses":        concern_statuses,
    "followup_statuses":       followup_statuses,
    # people
    "ati_involvement_levels":  ati_involvement_levels,
}

yse_priority_level = {
    "top": "Top",
    "high": "High",
    "neutral": "Neutral",
    "low": "Low",

}