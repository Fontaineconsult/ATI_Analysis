# Maturity review — SFSU Faculty Development targets, 2025-2026

Reviewed 2026-08-20 against the six-level Status Level rubric and each SI's companion bars.
Nine YSEs, all `-sfsu`, reporting year **2025-2026**. Evidence read after the athelp and CEETL
page ingests of the same date, so these grades reflect the enriched graph.

**Recommendations only. Nothing here writes `status_is`.**

| Indicator | Current | Recommended | Verdict | Confidence |
|---|---|---|---|---|
| `6.5-ins` course redesign | Defined | **Defined** | HOLD | high |
| `8.12-ins` accessibility in faculty development | Defined | **Defined** | HOLD | high |
| `8.11-ins` faculty orientations | Defined | **Initiated** | **LOWER** | medium |
| `7.5-ins` process + resources to create content | Defined | **Defined** | HOLD | high |
| `4.1-ins` promote LMS posting | Defined | **Defined** | HOLD | high |
| `8.14-ins` ongoing professional development for ATI staff | Not Started | **Not Started** | HOLD | medium |
| `8.3-ins` training materials process | Defined | **Defined** | HOLD | high |
| `7.3-ins` examples of accessible materials | Initiated | **Initiated** | HOLD | med-high |
| `6.3-web` web accessibility in onboarding | Initiated | **Initiated** | HOLD | medium |

**No indicator earns a raise, and one should come down.** That is not a bad-news finding so much as a
consistent one: the same three dimensions fail across all nine.

---

## Cross-cutting findings — these matter more than any single grade

### 1 · Zero `Metric` nodes exist on any of the nine

Not one. This is decisive, because it forecloses **Managed** everywhere and it directly fails the
**Established Output bar** on `6.5-ins`, whose companion guide names *"pre- and post-redesign metrics
or reports"* explicitly. Until a Metric node exists somewhere in this family, six of these nine cannot
move regardless of how much documentation is added.

### 2 · Ownership is nearly absent

Across nine indicators and roughly 25 evidence links, only **four** people own anything:
Cristian Alvarado, Andrew Roderick, Ash Klein, Anoshua Chaudhuri. Most implementations — including
`CEETL Courses Containing Accessibility Guidance`, `JEDI Faculty Training`, `Guidance for New Students
and Faculty`, `Accessible Syllabus Tool`, `Inclusion Pilot Project` — have **no owner at all**.
The rubric's Resources bar at Established requires resources *allocated*; at Defined it requires them
merely *identified*. Several of these fail even the Defined bar.

### 3 · Every `is_evidence_for` link in this set has `strength = None`

No link is rated 0–3, and none carries a `control` flag. The reviewer cannot tell peripheral evidence
from central evidence, so every grade here is necessarily coarser than the model allows. **Rating these
links is the single cheapest accuracy improvement available** and needs no new artifacts.

### 4 · The campus has already told the truth in its own notes

Four of the nine carry adverse self-testimony that caps the grade — and it is accurate:

- `4.1-ins` — *"SF State has a variety of public guidance about using the LMS, but no internal process documentation."*
- `7.3-ins` — *"Various guidance resources exist along with the automated conversion tool. However no specific processes exist."*
- `8.3-ins` — *"Accessible remediation information exists in various places on campus resources. But not formal process exists."*
- `8.14-ins` — *"Various free materials are available. No budget to support at this time."*

Per the rubric, adverse testimony caps; favorable testimony without a wired implementation does not raise.
These four notes are doing exactly the work they should.

### 5 · The `8.11-ins` / `6.3-web` inconsistency

These two indicators describe **nearly the same practice** — accessibility content delivered in new
faculty orientation — and they are graded two levels apart (Defined vs Initiated). The cause is not
practice, it is **note visibility**:

> *"DPRC Director speaks on accessibility at every New Faculty Orientation."*

That note is **report-visible on `6.3-web`** and **report-hidden on `8.11-ins`** (`include_in_report=false`).
The same fact is evidence on one indicator and invisible on the other. Whatever the room decides, these
two should be made consistent.

---

## 1 · `6.5-ins` — HOLD at Defined (high confidence)

*"Developed a process for faculty and instructional staff to incorporate accessibility at the time of course redesign."*
**Companion bar authored** — Position / Budget / Procedures / Output stated explicitly.

**Scope coverage** — redesign stages: planning · development · review · publication.
Planning and development are covered (UDL micro-course, Equity 5, Bridging Canvas, CPaGE job aids);
review is partly covered (UDOIT/UFIXIT via `Public Guidance About Canvas Course Accessibility`);
publication is uncovered.

| Bar element | Earned | Findings |
|---|---|---|
| **Position** | Defined | Three named owners — Andrew Roderick (`DesignPLUS Rollout`, role handle `it-manager`), Ash Klein (`Internal CPaGE Processes`), Cristian Alvarado (`Public Guidance About Canvas Course Accessibility`). But the bar wants responsibility *"formally assigned and documented across instructional design and faculty support roles"* — no role holding carries `in_position_description`, and the CEETL-side node (`CEETL Courses Containing Accessibility Guidance`) has **no owner**, which is precisely the faculty-support half the bar names |
| **Budget** | **Unmet** | Nothing recorded. DesignPLUS was purchased (2026-08-03 minutes) but no budget note, no staff-time allocation |
| **Procedures** | Defined | `Internal CPaGE Processes For Accessibility On Canvas` is the strongest artifact — four job aids (Checking Quiz Accessibility, Narrating a PowerPoint, How to check for Accessibility in Canvas, How to Remediate Files) — but it is **CPaGE-scoped, not campus-wide**. Nothing states Section 508 / WCAG 2.1 AA alignment, which the bar requires by name. `DesignPLUS Rollout` carries **zero documentation** |
| **Output** | **Unmet** | No metrics. Footprint shows one asset — `Canvas LMS - SF State`, maintained by Cristian Alvarado — with no `remediates` wiring on this indicator |

**Blocking gaps to Established**
1. **Output** — no pre/post redesign data. *Closes with:* DesignPLUS issue-detection export, or UDOIT pre/post scores for redesigned courses.
2. **Budget** — *Closes with:* the DesignPLUS license line and a named ID staff-time allocation.
3. **Procedures scope** — *Closes with:* the CPaGE packet re-scoped campus-wide, with 508/WCAG 2.1 AA alignment stated.
4. **`DesignPLUS Rollout` has no documentation** — *Closes with:* Andrew's already-promised rollout and training documentation.

**Note:** this remains the closest of the nine to Established, and gained real ground from the CEETL
ingest (Equity 5's *"Accessible, Equitable, Engaging Course Redesigns"* is a direct hit on the redesign
scope). Two of four bar elements are nonetheless entirely unmet, so Defined is the honest grade.

---

## 2 · `8.12-ins` — HOLD at Defined (high confidence)

*"Developed a process that integrates accessibility information into faculty development."*
No companion authored — generic rubric applies.

| Dimension | Earned | Findings |
|---|---|---|
| **Procedures** | Defined | A report-visible note describes a genuinely rigorous professional-development course process — *"All PD courses developed by AT, CEETL, and collaborative SMEs go through a rigorous development process that strives to meet all CSU, 508 and 504, and WCAG 2.2 standards… All images have appropriate ALT text, text size and contrast meet standards, all videos have at least auto-generated and reviewed closed captioning. Materials are appropriately chunked and are reviewed by multiple SMEs."* That is a described standard practice with **no stored artifact behind it** |
| **Resources** | Defined | **Anoshua Chaudhuri owns** `Public CEETL Guidance Regarding Disability and Accessibility` — a real named owner. The other three implementations are unowned. No budget: CEETL micro-course stipends ended 2022-04-25, and CEETL's published roster carries no accessibility or instructional-design role |
| **Documentation** | Defined | Much stronger after the CEETL ingest — 20 wired webpages including the UDL micro-course (live in Canvas), the JEDI PIE Institute page, Bridging Canvas, Equity 5, the Disability Solidarity statement, and the Zoom accessibility document. But these document **the content CEETL teaches**, not **the process by which accessibility gets integrated into faculty development**, which is what the SI asks for |

**The graph names its own gap.** The plan `Document AT/CEETL Proceedures for Course Accessibility` is
**On Hold**, and its description reads: *"To rasie to established, we need prove with documentation."*
A hidden note from **2024-12-13** says the same: *"Without stored documentation, can't raise to
established. We will locate documentation in 25."* Twenty months on, nothing is attached. Plans never
advance a grade — they name the gap they would close, and this one names it exactly.

**Blocking gaps to Established**
1. **Process documentation** — the rigorous process exists only as testimony. *Closes with:* the On-Hold plan delivered — a written AT/CEETL standard for building accessibility into PD courses.
2. **"Communicated to the campus"** — the Established documentation bar requires it, and `/udl` and `/jedi-pie-institute-course` are **orphaned from CEETL's site navigation**, reachable only by direct URL or search engine.
3. **Budget** — no funded accessibility capacity since the 2022 stipend cutoff.
4. **Output** — no completion records, rosters, or SME-review sign-offs. Zero metrics.

---

## 3 · `8.11-ins` — LOWER to Initiated (medium confidence)

*"Campus has integrated accessibility into faculty orientations."*

**This is a recording defect, not a real regression — but the record cannot currently support Defined.**

| Dimension | Earned | Findings |
|---|---|---|
| **Procedures** | Defined | `Guidance for New Students and Faculty` carries real artifacts — *DPRC New Faculty Orientation*, *DPRC Department of Philosophy Presentation*. `JEDI Faculty Training` adds the UDL and Neurodivergence workshops |
| **Resources** | **Not Started** | **Zero owners. Zero people `implement` this YSE.** Nothing identified — this fails even the Defined bar, which asks only that resources be *firmly identified* |
| **Documentation** | Defined | The orientation deck exists and is stored |

**Adverse condition — both notes on this YSE are `include_in_report = false`**, so the grader sees
**no notes at all**:
- *"DPRC Director speaks at each New Faculty and New Lecturer Orientation and does a presentation on accessibility and accommodations"*
- *"Instructional Materials working group meets twice a year to update and provide input on ATI plan for IM."*

A level is earned only when **every** dimension meets it. Resources meets nothing, so the honest
as-recorded grade is Initiated.

**What restores Defined immediately** — and it is all recording hygiene, not new work:
1. Flip the two notes to report-visible. The recurring-practice fact is real and currently invisible.
2. Name an owner and wire `implements` — DPRC, CEETL, or AT.
3. Anoshua's **"new faculty foundation"** program is named on `8.12-ins` but not wired here at all.

**Established** is then within one artifact: an orientation agenda showing a standing accessibility slot,
plus an attendance roster.

---

## 4 · `7.5-ins` — HOLD at Defined (high confidence)

*"Developed a process and provide resources for faculty and instructional staff to create accessible instructional content."*
No companion authored.

**Scope decomposes into two halves, and they grade very differently.**

- **"provide resources" — strongly met.** Live and rich: `Accessible Media Quick Converter`,
  `Accessible Syllabus Tool`, `Guidance on Producing Accessible Instructional Materials` (4 pages),
  `CEETL Courses Containing Accessibility Guidance` (5 pages incl. the UDL micro-course),
  `Public Guidance About Canvas Course Accessibility` (UDOIT, UFIXIT, Canvas Studio captions).
- **"a process" — weak.** `SFSU AT Canvas Remediation` (owner Cristian Alvarado) is remediation performed
  *by AT*, not a process *faculty follow* to create accessible content. No documented faculty pathway exists.

| Dimension | Earned | Findings |
|---|---|---|
| **Procedures** | Defined | Resources are standard practice; the process half is undocumented |
| **Resources** | Defined | Only 2 of 8 implementations owned, both by Cristian Alvarado |
| **Documentation** | Defined | Substantial and live, but it documents tools, not a process |

**Adverse testimony** — the only note is *"Planning this through the JEDI course and workshops in
collaboration with AT — AC."* Intent, not practice. Plans never advance a grade.

**Retired-node exposure:** `General Guidance on Document Accessibility` and `Public Instructions and
Checklists about Digital Course Accessibility` are both `retired: true` and still carrying evidence here.
Unlike some cases, removing them does **not** collapse the grade — enough live evidence remains — but
they should be replaced or unwired.

**Blocking gaps to Established:** a documented faculty-facing pathway ("which resource, when") · owners
on the six unowned implementations · usage data for the converter and syllabus tool · the two retired
nodes resolved.

---

## 5 · `4.1-ins` — HOLD at Defined (high confidence)

*"Develop a process to promote the posting of instructional materials to the university approved LMS and other platforms."*
**Companion bar authored** (bullet form).

| Companion bullet | Earned | Findings |
|---|---|---|
| Clear guidance on the LMS as primary platform | partial | `LMS Promotional Materials` + Academic Senate **Online and Distance Education Policy #S23-264**. Whether the policy *requires* or merely *encourages* LMS posting is unverified |
| Accessibility expectations communicated and reinforced | **weak** | The carrier is `Public Instructions and Checklists about Digital Course Accessibility` — **RETIRED**. The live `Support for Teaching with Canvas` page was crawled on 2026-08-20 and contains **zero accessibility content** |
| Training and support readily available | met | JEDI training, CEETL courses, Canvas support pages |
| **Templates / starter shells with accessibility enabled** | **missing wiring, not missing practice** | DesignPLUS is exactly this bullet and is wired only to `6.5-ins` |
| Monitoring or reporting on LMS usage trends | **unmet** | No adoption data anywhere |
| Process reviewed periodically | **unmet** | No review cadence evidenced |

**Adverse testimony (decisive):** *"SF State has a variety of public guidance about using the LMS, but
no internal process documentation."* The SI asks for a *process*; the campus states it has none.

**Blocking gaps to Established:** live accessibility expectations for LMS content (the current carrier is
retired — cross-linking AT's UDOIT/UFIXIT articles would close it cheaply) · Canvas adoption share
across courses · a review cadence · owners (all four implementations are unowned) · wire DesignPLUS here.

---

## 6 · `8.14-ins` — HOLD at Not Started (medium confidence)

*"Developed a process to provide ongoing professional development for employees with ATI accessible instructional materials responsibilities."*

**Zero implementations.** The single note is decisive: *"Various free materials are available. **No budget
to support at this time.**"* The plan `Include ATI-related training in onboarding for instructional
designers with ATI responsibilities` is **On Hold**.

Initiated is arguable on two of three dimensions — Resources are *tentatively identified* (free materials)
and the rubric's Initiated documentation bar credits *"a proposed implementation plan,"* which exists.
But **Procedures is the binding dimension and there is no practice at all**: no professional-development delivery to employees
is evidenced anywhere. Conservative reading holds at Not Started.

**The live question for the meeting:** if Andrew confirms that the **student-assistant training model**
and **DesignPLUS training** reach employees with ATI responsibilities, this indicator does not move to
Initiated — it jumps toward **Defined**, because the practice would already exist and simply be unwired.
That is worth ten minutes of the room's time.

---

## 7 · `8.3-ins` — HOLD at Defined (high confidence)

*"Develop a process including various training materials, both in content and modality, for creating, selecting, adopting, and remediating instructional materials."*

**Scope coverage — two of four verbs have no evidence at all:**

| Verb | Covered? |
|---|---|
| **creating** | ✓ `Guidance on Producing Accessible Instructional Materials` (4 pages) |
| **selecting** | ✗ **GAP** |
| **adopting** | ✗ **GAP** |
| **remediating** | ✓ `Public Guidance About Canvas Course Accessibility` — UDOIT, UFIXIT |

*"various training materials, both in content and modality"* is partly met: JEDI workshops (synchronous),
UDL micro-course (asynchronous), written guidance. No video-modality training is wired.

**The cheapest available fix, already identified.** The athelp article **"Guidelines for adopting publisher
and other third party content"** — surfaced in the 2026-08-20 athelp crawl and deliberately left unattached —
covers **both** missing verbs: it requires a vendor accessibility policy document, asks *"Are the videos
captioned and audio transcribed?"* and *"Does the vendor have a VPAT or WCAG 2.1 AA compliance statement?"*,
and cites SF State ATI. One link closes two scope holes on this indicator.

**Adverse testimony:** *"Accessible remediation information exists in various places on campus resources.
But not formal process exists."*

**Blocking gaps to Established:** the selecting/adopting verbs · a formal documented process · owners
(only Cristian Alvarado, on one node) · Output records.

---

## 8 · `7.3-ins` — HOLD at Initiated (med-high confidence)

*"Developed a process to create, distribute, and update examples of accessible instructional materials."*

**Scope verbs:** create · distribute · **update**.

- **create** — partial. `Accessible Syllabus Tool` produces accessible syllabi; Equity 5 builds template courses.
- **distribute** — impaired. Resources are public, but the UDL micro-course and Bridging Canvas pages are **orphaned from CEETL's navigation**.
- **update** — **no evidence**, and there is counter-evidence: the graph's `Designing for an Online Course` and `Renovate & Elevate in Canvas` appear nowhere in CEETL's current published catalog.

`Campus Processes for reviewing Instructional Materials Accessibility for Publishing` (owner **Anoshua
Chaudhuri**) is the node that should carry this indicator, and its **only documentation is the CEETL
homepage** — which evidences nothing about reviewing instructional materials for publishing. The node
claims considerably more than its documentation shows.

**Why not raise to Defined**, despite genuinely more evidence than before: the SI asks specifically for a
*process*, and the report-visible note states *"no specific processes exist."* Documentation now exceeds
the Initiated bar, but **Procedures is pinned at ad hoc by the campus's own testimony**, and a level is
earned only when every dimension meets it.

**What would defend Defined:** name the create/distribute/update practice behind Equity 5's template
courses — those are, on their face, examples of accessible instructional materials being created and
distributed. Probe this in the meeting.

---

## 9 · `6.3-web` — HOLD at Initiated (medium confidence)

*"Developed a process that integrates web accessibility information into the on-boarding/orientation process for new faculty."*

| Dimension | Earned | Findings |
|---|---|---|
| **Procedures** | Defined | Report-visible note: *"DPRC Director speaks on accessibility at every New Faculty Orientation."* Recurring, attested practice — not ad hoc |
| **Resources** | **Not Started** | No owners, nothing identified |
| **Documentation** | Defined | *DPRC New Faculty Orientation* deck stored; *CSU-Serving Students with Disabilities: Introduction* |

The plan *"Verify current CEETL/AT presentations include web accessibility information"* is **Completed** —
one of the few completed plans in this set.

Two of three dimensions clearly reach Defined; **Resources drags it to Initiated**. Per the rubric's
all-dimensions rule and the conservative bias, Initiated stands — but this is a near miss, and **naming
an owner is the entire distance**.

**Forward-looking, not yet evidence:** *"All content editors with access to drupal after the OHO refresh
must take a course that will include accessibility. Total editors will be limited to around 50."* Future
tense — a Plan, not Output.

**See cross-cutting finding 5:** this indicator and `8.11-ins` describe nearly the same practice and are
graded two levels apart purely because of note-visibility flags.

---

## Two data-integrity defects found while grading

### A · `yse_maturity_evidence` cannot see Webpage titles — **this degrades every review**

The registry query reads `w2.title` for Webpage nodes:

```
webpages: [(impl)-[:is_documented_by]->(w2:Webpage) WHERE … | w2.title]
```

but the `Webpage` schema property is **`name`**, not `title` (`app/database/graph_schema.py:2217`).
**Every webpage in every maturity review renders as `null`.** On `8.12-ins` that meant 20 pieces of live
documentation displayed as twenty nulls. I regraded using a corrected query, but the registry entry
should be fixed — and `documents_for_indicator_in_year` and the report queries are worth checking for
the same mistake.

### B · Report visibility flipped on 10 pages mid-session

The ten CEETL pages under `Public CEETL Guidance Regarding Disability and Accessibility` were written and
**verified** at `include_in_report = true`, then observed at `false` a few minutes later, with no write
of mine in between. Four `app/application.py` Flask servers are running (started 09:45). The flip hit
exactly the pages under that one implementation, which is consistent with a UI save using replace
semantics on that node's document set.

**Left as-is deliberately** — it may have been an intentional edit. It does **not** affect these grades
(`yse_maturity_evidence` filters webpages on `depreciated`/`no_longer_exists`, not `include_in_report`;
only *notes* are filtered that way), but it does affect what the published report shows.

---

## Suggested next actions

Nothing here has been filed. On request I can:

1. File each block as **admin reviewer feedback** (`add_admin_reviewer_note`).
2. File each blocking gap as a **Recommendation** (`add_recommendation`) — the durable home for
   improvement tracking, so next cycle's review starts by checking this cycle's recommendations.

The highest-value non-status actions, all cheap:

- **Rate the `is_evidence_for` links** (strength 0–3) across these nine. No new artifacts required, and
  it improves every future grade.
- **Fix the `w2.title` → `w2.name` bug** in `yse_maturity_evidence`.
- **Reconcile `8.11-ins` and `6.3-web`** — same practice, two levels apart, because of note visibility.
- **Wire DesignPLUS to `4.1-ins`** — it is the companion guide's "starter shells" bullet verbatim.
- **Attach the athelp third-party adoption article to `8.3-ins`** — closes two uncovered scope verbs.
