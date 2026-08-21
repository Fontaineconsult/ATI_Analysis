"""File the 2026-08-20 SFSU Faculty Development maturity review to the graph.

For each of the nine reviewed YSEs this writes:
  1. one admin reviewer note carrying the verdict + per-dimension reasoning
  2. one Recommendation per blocking gap (status 'open')

Both are attributed to Daniel Fontaine. Nothing here touches ``status_is``,
``ready_for_admin_review``, or the approve flow — status moves only through the
dashboard's admin-review workflow.

Re-runnable: existing notes are matched on the REVIEW_TAG marker and existing
recommendations on exact recommendation text, so a second run is a no-op.

Usage:
    PYTHONPATH=. python -m app.database.tools.file_faculty_dev_maturity_review [--dry-run]
"""

import sys

# Warm up the data_api package BEFORE importing the queries layer, or the
# latent circular import bites (see CLAUDE.md "Gotchas").
import app.endpoints.data_api  # noqa: F401

from app.database.graph_schema import set_connection, YearSuccessEvidence
from app.database.queries.evidence.update import (
    add_admin_reviewer_note,
    add_recommendation_to_yse,
)

REVIEWER_EMPLOYEE_ID = "913678186"  # Daniel Fontaine
REVIEW_TAG = "Maturity review 2026-08-20"
YEAR = "2025-2026"
CAMPUS = "sfsu"

# --------------------------------------------------------------------------- #
# The review blocks                                                           #
# --------------------------------------------------------------------------- #

REVIEWS = {
    "6.5-ins": {
        "note": """{tag} — Current: Defined | Recommended: Defined | Verdict: HOLD | Confidence: high

Graded against this SI's authored companion bar (Position / Budget / Procedures / Output).

POSITION (Defined). Three named owners: Andrew Roderick (DesignPLUS Rollout, role handle
it-manager), Ash Klein (Internal CPaGE Processes For Accessibility On Canvas), Cristian
Alvarado (Public Guidance About Canvas Course Accessibility). The bar asks for responsibility
"formally assigned and documented across instructional design and faculty support roles" — no
role holding carries in_position_description, and CEETL Courses Containing Accessibility
Guidance, the faculty-support half the bar names, has no owner.

BUDGET (UNMET). Nothing recorded. DesignPLUS was purchased per the 2026-08-03 Instructional
Materials working group, but no license line and no staff-time allocation are on file.

PROCEDURES (Defined). Internal CPaGE Processes is the strongest artifact — four job aids —
but is CPaGE-scoped rather than campus-wide, and no document states the Section 508 / WCAG 2.1
AA alignment the bar requires by name. DesignPLUS Rollout carries zero documentation.

OUTPUT (UNMET). No Metric nodes. The ICT footprint returns one asset, Canvas LMS - SF State
(maintained_by Cristian Alvarado), with no remediates wiring on this indicator.

This is the closest of the nine reviewed indicators to Established, and it gained real ground
from the 2026-08-20 CEETL web ingest. Two of four bar elements remain entirely unmet.""",
        "recs": [
            ("Produce pre- and post-redesign accessibility data for redesigned courses.",
             "The authored companion bar requires 'pre- and post-redesign metrics or reports demonstrating that redesigned courses consistently incorporate accessibility best practices'. No Metric node exists on this or any neighbouring SFSU faculty-development YSE. Closes with a DesignPLUS issue-detection export, or UDOIT pre/post scores for a cohort of redesigned courses, filed as a Metric."),
            ("Record the funded resources behind accessibility in course redesign.",
             "The Budget element of the companion bar is entirely unmet. Closes with the DesignPLUS annual license line and a named instructional-designer staff-time allocation recorded against this YSE."),
            ("Re-scope the CPaGE accessibility job aids into a campus-wide documented redesign process.",
             "Internal CPaGE Processes For Accessibility On Canvas carries four job aids but applies to CPaGE courses only, and no document states Section 508 / WCAG 2.1 AA alignment. A unit practice is not a standard practice. Closes with a campus-wide process document covering all stages of course redesign with the standards named."),
            ("Attach rollout and training documentation to DesignPLUS Rollout (Academic Technology).",
             "The project is owned by Andrew Roderick and carries zero documentation. Andrew committed to sharing written DesignPLUS training and rollout documentation at the 2026-08-03 Instructional Materials working group. Closes when that material is filed and wired as documentation."),
        ],
    },

    "8.12-ins": {
        "note": """{tag} — Current: Defined | Recommended: Defined | Verdict: HOLD | Confidence: high

No companion guide authored for this SI, so the generic Status Level rubric applies.

PROCEDURES (Defined). A report-visible note describes a genuinely rigorous PD-course
development process — CSU / 508 / 504 / WCAG 2.2 standards, alt text on all images, text size
and contrast, reviewed closed captioning, chunked materials, multi-SME review, and a
feedback-and-revision cycle. No stored artifact backs any of it. A description is not a
procedure.

RESOURCES (Defined). Anoshua Chaudhuri owns Public CEETL Guidance Regarding Disability and
Accessibility. The other three implementations are unowned. No budget: CEETL micro-course
stipends ended 2022-04-25 with the CARES/HEERF funding, and CEETL's published roster carries
no accessibility or instructional-design role.

DOCUMENTATION (Defined). Materially stronger after the 2026-08-20 CEETL web ingest — 20 wired
pages including the still-live UDL micro-course, the JEDI PIE Institute page, Bridging Canvas,
Equity 5, the Disability Solidarity statement and the Zoom accessibility document. But these
document the CONTENT CEETL teaches, not the PROCESS by which accessibility is integrated into
faculty development, which is what this SI asks for.

The graph names its own gap. The plan "Document AT/CEETL Proceedures for Course Accessibility"
is On Hold, described as "To rasie to established, we need prove with documentation", and a
2024-12-13 note says "Without stored documentation, can't raise to established. We will locate
documentation in 25." Twenty months on nothing is attached. Plans never advance a grade.""",
        "recs": [
            ("Publish the AT/CEETL procedure for building accessibility into PD courses.",
             "The rigorous development process described in the 2024-12-05 note exists only as attested testimony. The plan 'Document AT/CEETL Proceedures for Course Accessibility' is On Hold and a 2024-12-13 note already identified this as the single blocker to Established. Closes with a stored, linkable process document that reflects the practice."),
            ("Restore the UDL micro-course and JEDI PIE Institute pages to CEETL site navigation.",
             "The Established documentation bar requires that the process be 'stored in a campus electronic location and communicated to the campus'. The 2026-08-20 crawl found /udl and /jedi-pie-institute-course orphaned from every CEETL menu — reachable only by direct URL or search engine. Orphaned-from-navigation fails the communicated half of the bar."),
            ("Identify funded capacity for accessibility in faculty development.",
             "CEETL micro-course stipends ended 2022-04-25 and CEETL's published staff roster contains no accessibility or instructional-design role, although the Bridging Canvas page references a CEETL instructional design team. Closes with a named funded role, or an allocated and recorded share of existing staff time."),
            ("Produce participation records for the accessibility-bearing PD courses.",
             "No Output evidence exists on this indicator. Closes with completion counts or cohort rosters for the UDL micro-course, JEDI PIE and Excellence in Online Pedagogies, filed as a Metric or Document."),
        ],
    },

    "8.11-ins": {
        "note": """{tag} — Current: Defined | Recommended: Initiated | Verdict: LOWER | Confidence: medium

This is a RECORDING defect, not a real regression — but the record as it stands cannot support
Defined.

PROCEDURES (Defined). Guidance for New Students and Faculty carries real artifacts: the DPRC
New Faculty Orientation deck and the DPRC Department of Philosophy Presentation. JEDI Faculty
Training adds the UDL and Neurodivergence workshops.

RESOURCES (Not Started). Zero owners on either implementation, and zero people implement this
YSE. This fails even the Defined bar, which asks only that resources be firmly identified.

DOCUMENTATION (Defined). The orientation deck is stored.

A level is earned only when every dimension meets it, so the honest as-recorded grade is
Initiated.

ADVERSE CONDITION: both notes on this YSE are include_in_report=false, so the grader sees no
notes at all — including "DPRC Director speaks at each New Faculty and New Lecturer Orientation
and does a presentation on accessibility and accommodations". That is a real recurring campus
practice which is currently invisible to the report.

INCONSISTENCY TO RESOLVE: the same DPRC-at-every-orientation fact IS report-visible on
6.3-web, which sits at Initiated. These two indicators describe nearly the same practice and
are graded two levels apart purely because of note-visibility flags.""",
        "recs": [
            ("Make the New Faculty Orientation accessibility notes visible to the report.",
             "Both notes on this YSE are include_in_report=false, so the grader sees no notes at all — including that the DPRC Director presents on accessibility at each New Faculty and New Lecturer Orientation. This single change is most of the distance back to Defined and requires no new work."),
            ("Assign an owner for accessibility content in faculty orientations.",
             "Zero owners and zero people implement this YSE, which fails even the Defined resources bar. Closes by naming the responsible office — DPRC, CEETL or Academic Technology — and wiring owned_by and implements."),
            ("Obtain the New Faculty and New Lecturer Orientation agenda and attendance records.",
             "Established requires the accessibility segment to be a standing agenda item and to leave records. Closes with the orientation agenda showing the standing slot, the slide deck, and an attendance roster for the most recent run."),
            ("Determine whether CEETL's 'new faculty foundation' programme belongs on this indicator.",
             "The programme is named in a 2025-11-13 note on 8.12-ins but is not wired to faculty orientations at all. Confirm with CEETL whether it carries accessibility content and wire it here if so."),
        ],
    },

    "7.5-ins": {
        "note": """{tag} — Current: Defined | Recommended: Defined | Verdict: HOLD | Confidence: high

No companion guide authored; generic rubric applies. The SI scope splits in two and the halves
grade very differently.

"PROVIDE RESOURCES" — strongly met. Live and genuinely rich: Accessible Media Quick Converter,
Accessible Syllabus Tool, Guidance on Producing Accessible Instructional Materials (4 pages),
CEETL Courses Containing Accessibility Guidance (5 pages including the UDL micro-course), and
Public Guidance About Canvas Course Accessibility (UDOIT, UFIXIT, Canvas Studio captions).

"A PROCESS" — weak. SFSU AT Canvas Remediation (owner Cristian Alvarado) is remediation
performed BY Academic Technology, not a process faculty follow to create accessible content.
No documented faculty-facing pathway exists.

RESOURCES (Defined). Only 2 of 8 implementations are owned, both by Cristian Alvarado.

ADVERSE TESTIMONY: the only report-visible note reads "Planning this through the JEDI course
and workshops in collaboration with AT". That is intent, not practice — the definition of a
Plan rather than evidence.

RETIRED-NODE EXPOSURE: General Guidance on Document Accessibility and Public Instructions and
Checklists about Digital Course Accessibility are both retired:true and still carrying evidence
here. Enough live evidence remains that removing them does not collapse the grade, but they
should be replaced or unwired.""",
        "recs": [
            ("Document a single faculty-facing pathway for creating accessible instructional content.",
             "Resources are rich but unrouted — eight implementations and no document telling a faculty member which to use when. The SI asks for a process as well as resources, and the process half is undocumented. Closes with a published pathway that sequences the existing tools and guidance."),
            ("Assign owners to the six unowned implementations on this indicator.",
             "Only SFSU AT Canvas Remediation and Public Guidance About Canvas Course Accessibility are owned, both by Cristian Alvarado. The Established resources bar requires resources identified AND allocated."),
            ("Replace or unwire the two retired implementations still carrying evidence here.",
             "General Guidance on Document Accessibility and Public Instructions and Checklists about Digital Course Accessibility are both retired:true and still linked as evidence. Identify what replaced them and wire the replacement, or remove the evidence links."),
            ("Collect usage data for the Accessible Media Quick Converter and Accessible Syllabus Tool.",
             "No Output evidence exists on this indicator. Closes with usage counts for a full academic year, filed as a Metric."),
        ],
    },

    "4.1-ins": {
        "note": """{tag} — Current: Defined | Recommended: Defined | Verdict: HOLD | Confidence: high

Graded against this SI's authored companion bullets.

CLEAR LMS GUIDANCE — partial. LMS Promotional Materials plus the Academic Senate Online and
Distance Education Policy #S23-264. Whether that policy requires or merely encourages LMS
posting is unverified and materially changes the strength of this bullet.

ACCESSIBILITY EXPECTATIONS COMMUNICATED — weak. The carrier is Public Instructions and
Checklists about Digital Course Accessibility, which is RETIRED. The live Support for Teaching
with Canvas page was crawled on 2026-08-20 and contains zero accessibility content — no UDOIT,
no UFIXIT, no captions, no alt text.

TRAINING AND SUPPORT AVAILABLE — met.

TEMPLATES / STARTER SHELLS — missing wiring rather than missing practice. DesignPLUS is this
bullet verbatim and is currently wired only to 6.5-ins.

LMS USAGE MONITORING — unmet. No adoption data anywhere.

PERIODIC REVIEW — unmet. No review cadence evidenced.

ADVERSE TESTIMONY (decisive): "SF State has a variety of public guidance about using the LMS,
but no internal process documentation." The SI asks for a process and the campus states it has
none. All four implementations on this indicator are unowned.""",
        "recs": [
            ("Publish live accessibility expectations for LMS-hosted content.",
             "The companion bullet 'accessibility expectations for LMS-hosted content are communicated and reinforced' currently rests on a RETIRED implementation, and the live Support for Teaching with Canvas page has no accessibility content at all. Cheapest close: cross-link Academic Technology's UDOIT and UFIXIT help-centre articles from the CEETL Canvas support page, in both directions."),
            ("Wire DesignPLUS Rollout to this indicator.",
             "The companion guide names 'templates or starter course shells with accessibility features enabled'. DesignPLUS is exactly that and is wired only to 6.5-ins. This is missing wiring rather than missing practice."),
            ("Report Canvas adoption across courses.",
             "The companion bullet 'monitoring or reporting on LMS usage trends' has no supporting evidence. Academic Technology holds this figure. Closes with an adoption share for the academic year, filed as a Metric."),
            ("Establish a periodic review of LMS adoption and accessibility outcomes.",
             "The companion bullet 'the process is reviewed periodically to improve adoption and accessibility outcomes' has no supporting evidence. Closes with a named review owner, a cadence, and the first review's record."),
            ("Assign owners to the four unowned implementations on this indicator.",
             "No implementation on this indicator has an owner, which weakens the Resources dimension at every level above Initiated."),
        ],
    },

    "8.14-ins": {
        "note": """{tag} — Current: Not Started | Recommended: Not Started | Verdict: HOLD | Confidence: medium

Zero implementations are wired to this indicator.

The single report-visible note is decisive: "Various free materials are available. No budget to
support at this time." The plan "Include ATI-related training in onboarding for instructional
designers with ATI responsibilities" is On Hold.

Initiated is arguable on two of three dimensions — Resources are tentatively identified (the
free materials), and the rubric's Initiated documentation bar credits "a proposed
implementation plan", which exists. But PROCEDURES is the binding dimension and there is no
practice at all: no professional development delivered to employees with ATI responsibilities
is evidenced anywhere. The conservative reading holds at Not Started.

LIVE QUESTION FOR THE STAKEHOLDERS: if the student-assistant training model and the DesignPLUS
training reach employees with ATI accessible-instructional-materials responsibilities, this
indicator does not move to Initiated — it jumps toward Defined, because the practice would
already exist and simply be unwired.""",
        "recs": [
            ("Determine whether existing AT training already satisfies this indicator.",
             "The student-assistant training model and the DesignPLUS training may already constitute ongoing professional development for employees with ATI responsibilities. If they do, the practice exists and is merely unwired, and this indicator moves well past Not Started. Closes with a decision from Academic Technology and, if affirmative, implementations wired here."),
            ("Record a funding decision for ongoing ATI professional development.",
             "The note 'No budget to support at this time' is the stated blocker and the plan is On Hold. Closes either with an allocation, or with an explicit recorded decision that this indicator stays Not Started for the year and why — which is itself defensible reporting."),
        ],
    },

    "8.3-ins": {
        "note": """{tag} — Current: Defined | Recommended: Defined | Verdict: HOLD | Confidence: high

SCOPE COVERAGE — two of the SI's four verbs have no evidence at all.
  creating    — covered by Guidance on Producing Accessible Instructional Materials (4 pages)
  selecting   — GAP, nothing wired
  adopting    — GAP, nothing wired
  remediating — covered by Public Guidance About Canvas Course Accessibility (UDOIT, UFIXIT)

"Various training materials, both in content and modality" is partly met: JEDI workshops
(synchronous), the UDL micro-course (asynchronous), and written guidance. No video-modality
training is wired.

CHEAPEST AVAILABLE FIX, already identified: the Academic Technology help-centre article
"Guidelines for adopting publisher and other third party content" covers BOTH missing verbs. It
requires the vendor to have an established accessibility policy document, asks "Are the videos
captioned and audio transcribed?" and "Does the vendor have a VPAT or WCAG 2.1 AA compliance
statement?", and cites the SF State ATI by name. It was surfaced in the 2026-08-20 athelp crawl
and deliberately left unattached pending this decision.

ADVERSE TESTIMONY: "Accessible remediation information exists in various places on campus
resources. But not formal process exists." """,
        "recs": [
            ("Attach the third-party content adoption guidelines to this indicator.",
             "The SI covers creating, selecting, adopting and remediating. The selecting and adopting verbs have zero evidence. The Academic Technology article 'Guidelines for adopting publisher and other third party content' (athelp.sfsu.edu, article 4401873234707) addresses both — vendor accessibility policy, captions and transcripts, VPAT / WCAG 2.1 AA — and closes two scope holes with one link."),
            ("Document the formal process for creating, selecting, adopting and remediating instructional materials.",
             "The report-visible note states 'no formal process exists'. Guidance exists in scattered places but nothing sequences it. Closes with a single stored process document covering all four verbs."),
            ("Add a video-modality training resource, or record why none is needed.",
             "The SI requires training materials varied 'both in content and modality'. Current coverage is synchronous workshops, one asynchronous course, and written guidance."),
        ],
    },

    "7.3-ins": {
        "note": """{tag} — Current: Initiated | Recommended: Initiated | Verdict: HOLD | Confidence: med-high

SCOPE VERBS — create, distribute, update.
  create     — partial. Accessible Syllabus Tool produces accessible syllabi; Equity 5 builds
               template courses focused on accessibility, equity and student engagement.
  distribute — impaired. Resources are public, but the 2026-08-20 crawl found the UDL
               micro-course and Bridging Canvas pages orphaned from CEETL site navigation.
  update     — NO evidence, with counter-evidence: the graph's Designing for an Online Course
               and Renovate & Elevate in Canvas appear nowhere in CEETL's current published
               course catalogue, which now lists Excellence in Online Pedagogies instead.

Campus Processes for reviewing Instructional Materials Accessibility for Publishing (owner
Anoshua Chaudhuri) is the node that should carry this indicator, and its only documentation is
the CEETL homepage — which evidences nothing about reviewing instructional materials for
publishing. The node claims considerably more than its documentation shows.

WHY NOT RAISE despite genuinely more evidence than before: the SI asks specifically for a
PROCESS, and the report-visible note states "Various guidance resources exist along with the
automated conversion tool. However no specific processes exist." Documentation now exceeds the
Initiated bar, but Procedures is pinned at ad hoc by the campus's own testimony, and a level is
earned only when every dimension meets it.

WHAT WOULD DEFEND DEFINED: name the create / distribute / update practice behind Equity 5's
template courses — on their face those are examples of accessible instructional materials being
created and distributed.""",
        "recs": [
            ("Establish and record an update cadence for the accessible-materials examples.",
             "The 'update' verb has no evidence and there is counter-evidence: two course documents wired here appear nowhere in CEETL's current published catalogue. Closes with a review cadence and a record of the first pass, including retiring or renaming what is stale."),
            ("Attach real documentation to Campus Processes for reviewing Instructional Materials Accessibility for Publishing.",
             "This Process node is owned by Anoshua Chaudhuri and its only documentation is the CEETL homepage, which evidences nothing about the process it names. Closes with the actual review procedure, or with the node's description corrected to match what exists."),
            ("Confirm whether Equity 5 template courses are the create-and-distribute practice for this indicator.",
             "Equity 5 builds template courses focused on accessibility, which on their face are examples of accessible instructional materials being created and distributed. If confirmed and wired, this is the strongest argument for raising this indicator to Defined."),
        ],
    },

    "6.3-web": {
        "note": """{tag} — Current: Initiated | Recommended: Initiated | Verdict: HOLD | Confidence: medium

PROCEDURES (Defined). The report-visible note "DPRC Director speaks on accessibility at every
New Faculty Orientation" is recurring, attested practice — not ad hoc. The plan "Verify current
CEETL/AT presentations include web accessibility information" is Completed, one of the few
completed plans in this family.

RESOURCES (Not Started). No owners, nothing identified.

DOCUMENTATION (Defined). The DPRC New Faculty Orientation deck is stored, alongside
CSU-Serving Students with Disabilities: Introduction.

Two of three dimensions clearly reach Defined and RESOURCES drags it to Initiated. This is a
near miss: naming an owner is the entire distance.

FORWARD-LOOKING, NOT YET EVIDENCE: "All content editors with access to drupal after the OHO
refresh must take a course that will include accessibility. Total editors will be limited to
around 50." Future tense — a Plan, not Output.

INCONSISTENCY TO RESOLVE: see 8.11-ins. The same DPRC-at-every-orientation fact is
report-hidden there and report-visible here, and the two indicators are graded two levels
apart while describing nearly the same practice.""",
        "recs": [
            ("Assign an owner for web accessibility content in new faculty onboarding.",
             "Resources is the only dimension holding this indicator below Defined — no owner is named and nothing is identified. Naming the responsible office and wiring owned_by is the entire distance to Defined."),
            ("Reconcile this indicator's grade with 8.11-ins.",
             "6.3-web and 8.11-ins describe nearly the same practice — accessibility content delivered in new faculty orientation — and are currently two levels apart because the DPRC-at-every-orientation note is report-visible on one and hidden on the other. Closes when note visibility and evidence wiring are consistent across both."),
        ],
    },
}


def main():
    dry_run = "--dry-run" in sys.argv
    set_connection()

    notes_written = notes_skipped = 0
    recs_written = recs_skipped = 0

    for key, block in REVIEWS.items():
        yid = f"{YEAR}-{key}-{CAMPUS}"
        try:
            yse = YearSuccessEvidence.nodes.get(year_identifier=yid)
        except YearSuccessEvidence.DoesNotExist:
            print(f"  !! {yid} not found — skipped")
            continue

        # --- admin reviewer note (guard on the review tag) ------------------ #
        existing = [n for n in yse.admin_reviewer_note.all()
                    if n.content and REVIEW_TAG in n.content]
        note_body = block["note"].format(tag=REVIEW_TAG).strip()
        if existing:
            notes_skipped += 1
            print(f"  = {yid}: admin note already filed")
        elif dry_run:
            print(f"  + {yid}: WOULD file admin note ({len(note_body)} chars)")
        else:
            add_admin_reviewer_note(yid, note_body, REVIEWER_EMPLOYEE_ID)
            notes_written += 1
            print(f"  + {yid}: admin note filed")

        # --- recommendations (guard on exact text) -------------------------- #
        already = {r.recommendation for r in yse.recommendations.all()}
        for text, detail in block["recs"]:
            if text in already:
                recs_skipped += 1
                continue
            if dry_run:
                print(f"      + WOULD file rec: {text[:70]}")
            else:
                add_recommendation_to_yse(yid, text, detail, REVIEWER_EMPLOYEE_ID)
                recs_written += 1
                print(f"      + rec: {text[:70]}")

    print("\n" + "-" * 60)
    print(f"admin notes:     {notes_written} written, {notes_skipped} already present")
    print(f"recommendations: {recs_written} written, {recs_skipped} already present")
    if dry_run:
        print("(dry run — nothing was written)")


if __name__ == "__main__":
    main()
