// ============================================================================
// Ingest: 2026-08-20 — "Meeting Notes: SF State — Faculty Development, CEETL,
//         and Instructional Materials Accessibility"
// Source: MeetingMinutes uid d72a1344ff2f4595a0f6b9e14f040d3b, filed under
//         2025-2026-sfsu-ins. Guided interview run from
//         app/database/ontology/interviews/2026-08-20-sfsu-faculty-development.md
// Participants: Daniel Fontaine (SFBRN), Andrew Roderick (Academic Technology),
//         Anoshua Chaudhuri (CEETL).
//
// NOTE ON THE SOURCE: the transcript rendered CEETL as "CETL" throughout. The
//         MeetingMinutes node was corrected in place (21 occurrences, title and
//         body) before this ingest.
//
// ANCHORS: reporting year 2025-2026 (NOT the rolled 2026-2027), campus sfsu,
//         WGP 2025-2026-sfsu-ins.
//
// IDENTITY RESOLUTIONS
//   Resolved to existing nodes: Anoshua Chaudhuri, Andrew Roderick, Daniel
//     Fontaine, Cristian Alvarado, Amanda McGowan, and "Christina" ->
//     Christina Darleen Passmore (Director, DPRC).
//   CREATED: Julie Paulson (jpaulson@sfsu.edu) — Director of Disability Studies.
//     Load-bearing: she ran this year's New Faculty Foundation UDL session and
//     co-leads the Teaching Square, both of which are modeled here.
//   NOT CREATED, deliberately:
//     - Maisoon (DPRC) — the transcript's "my son" was an ASR mangling of her
//       name, resolved by the interviewer 2026-08-20. The resolution is recorded
//       in Note prose and in the NFF description so it is not lost, but no
//       Person node: first name only, no surname, title, or campus role, and
//       DPRC's NFF contribution is modeled on the Guidance node itself rather
//       than through her.
//     - "Naomi" / "Mayomi Haguevara" (Teaching Square co-lead). The minutes
//       themselves flag the two spellings as unverified. She is peripheral to
//       what is modeled — she co-leads a Plan, and the Plan needs no node for
//       her. A Person node under a probably-wrong name pollutes worse than an
//       omission. Carried in Note prose. VERIFY BEFORE CREATING.
//     - "Roberto" — Andrew's unconfirmed guess at last year's UDL guest
//       presenter, who has since left the university. Departed and peripheral.
//
// ROUTING CALLS WORTH DEFENDING
//   - New Faculty Foundation Orientation -> NEW Guidance (S1: "all new faculty
//     go through a Universal Design session as part of onboarding"). Typed as
//     Guidance rather than Process on the interviewer's call: what the node
//     carries is advisory/training material delivered to faculty, not a
//     workflow. This gives 8.11-ins its first implementation and its first
//     implementer — the indicator previously had ZERO people on it.
//   - Teaching Square -> Plan, NOT an implementation. "Rolling out this fall" is
//     committed intent (S2), not current practice.
//   - AT documentation catalog -> Plan, NOT an implementation. 6-8 weeks out.
//   - ~50 faculty completions -> Note, NOT a Metric. A number stated in passing
//     with no export or artifact in hand is description content.
//   - DesignPLUS one-pager -> Note action item, NOT a Plan. Recommendation
//     0f1578fa already tracks exactly this deliverable.
//   - Echo Labs -> prose only. A rejected option is not a Tool.
//   - CEETL best-practices page -> prose only. "Considering" is below S2.
//   - Andrew and Anoshua BOTH deferred their concerns/recommendations pending
//     review of these notes. Nothing is filed on their behalf.
//
// CONCERNS (2) — both fail the "someone named the fix" test, hence Concern
//   rather than Recommendation or Plan. See the manifest for full reasoning.
//
// QUERIES: 1 of 4 open sfsu queries settled (Verbit). The DPRC->AT notification
//   query stays OPEN with a progress Note — the source says the work is active,
//   not finished.
//
// Idempotent: MERGE on each label's unique key (Person.name, impl .title,
//   Note.name, Plan.description which is the unique_index, Concern via the
//   has_concern pattern). unique_id uses replace(randomUUID(),'-','') to match
//   neomodel's uuid4().hex format.
// ============================================================================


// ---------------------------------------------------------------------------
// 1. PEOPLE
// ---------------------------------------------------------------------------

MERGE (jp:Person {name: "Julie Paulson"})
  ON CREATE SET jp.unique_id = replace(randomUUID(), '-', ''),
                jp.active = true,
                jp.can_approve_yse = false,
                jp.non_committee_member_active = true
  SET jp.title = "Director of Disability Studies",
      jp.email = "jpaulson@sfsu.edu",
      jp.ati_role = "Runs the Universal Design session in New Faculty Foundation orientation. Co-leads the CEETL Teaching Square.";

MATCH (jp:Person {name: "Julie Paulson"})
MATCH (c:Campus {abbreviation: 'sfsu'})
MERGE (jp)-[:works_at_campus]->(c);


// ---------------------------------------------------------------------------
// 2. IMPLEMENTATIONS — new
// ---------------------------------------------------------------------------

MERGE (nff:Guidance {title: "New Faculty Foundation Orientation (CEETL)"})
  ON CREATE SET nff.unique_id = replace(randomUUID(), '-', ''),
                nff.retired = false
  SET nff.description = "CEETL's onboarding programme for incoming faculty. Every new faculty member goes through a Universal Design session as part of the orientation. The 2026 UDL session was delivered by Julie Paulson, Director of Disability Studies. The digital accessibility portion is delivered separately by instructional designers from Academic Technology rather than by CEETL. Prior years brought in an outside UDL presenter who has since left the university. DPRC participates in the orientation but did not deliver a formal presentation in 2026 - Maisoon greeted attendees and gave a tour that included the testing center, focused on accommodations support.";

MATCH (nff:Guidance {title: "New Faculty Foundation Orientation (CEETL)"})
MATCH (ac:Person {name: "Anoshua Chaudhuri"})
MERGE (nff)-[:owned_by]->(ac);

MATCH (nff:Guidance {title: "New Faculty Foundation Orientation (CEETL)"})
MATCH (jp:Person {name: "Julie Paulson"})
MERGE (jp)-[w:worked_on]->(nff)
  ON CREATE SET w.role_handle = "role:instructor-trainer",
                w.note = "Delivered the 2026 Universal Design session.",
                w.added_date = date('2026-08-20');

MATCH (nff:Guidance {title: "New Faculty Foundation Orientation (CEETL)"})
MATCH (y:YearSuccessEvidence)
WHERE y.year_identifier IN ['2025-2026-8.11-ins-sfsu', '2025-2026-6.3-web-sfsu', '2025-2026-8.12-ins-sfsu']
MERGE (nff)-[r:is_evidence_for]->(y)
  ON CREATE SET r.control = 'internal';


// ---------------------------------------------------------------------------
// 3. IMPLEMENTATIONS — enrich existing
// ---------------------------------------------------------------------------

MATCH (j {unique_id: '6d71107d0f0d410199999a222dcb2528'})
SET j.description = "CEETL's JEDI certificate programme for faculty. The current iteration is a substantial revision of the 2020 JEDI PIE certificate, rebuilt around culturally responsive pedagogy with disability justice as a core evidence-based component alongside gender and racial justice. UDL is framed as the practical classroom implementation of disability justice. The certificate has three parts: two asynchronous online courses faculty complete independently with discussion forums, followed by optional participation in a Teaching Square, the collaborative faculty-to-faculty component. The second course carries a practical module on Universal Design 3.0. Approximately 50 faculty had completed that course as of August 2026. Digital accessibility content is already embedded in the online coursework, sourced from SFBRN material and curated with the Teaching Square leads from ATI websites across the CSU system.";

MATCH (j {unique_id: '6d71107d0f0d410199999a222dcb2528'})
MATCH (ac:Person {name: "Anoshua Chaudhuri"})
MERGE (j)-[:owned_by]->(ac);

MATCH (dp {unique_id: '35047370-8694-40a6-8e99-f145e46dbd6b'})
SET dp.description = "Rollout of DesignPLUS, a Cidi Labs product and sister to UDOIT, reflecting the same interplay between accessibility detection (UDOIT) and remediation (DesignPLUS). DesignPLUS automates accessibility for the Canvas course content portion of remediation for faculty who adopt it, building accessibility in at the template level and detecting problems as content is entered. Adoption requires faculty to rebuild their courses into DesignPLUS templates, so this is a multi-year phased rollout likely organised in cohorts - faculty prepping fall courses during spring and vice versa. Purchased primarily to improve Canvas course quality and student interactivity, with accessibility as a strong secondary benefit.";

MATCH (dp {unique_id: '35047370-8694-40a6-8e99-f145e46dbd6b'})
MATCH (t:Tool {tool_identifier: 'designplus'})
MERGE (dp)-[:uses_tool]->(t);


// ---------------------------------------------------------------------------
// 4. PLANS
// ---------------------------------------------------------------------------

MERGE (p1:Plan {description: "Academic Technology is building a catalog of faculty-facing support documentation covering two needs: remediating existing course materials, and authoring new materials that are accessible from creation. It includes practical format guidance, such as whether a new document should be a PDF, a Word file, or a Canvas page, and which is most resilient for accessibility. The catalog is designed for scale as point-of-need reference material rather than something faculty internalise proactively, and will be delivered through workshops once built. It replaces whatever prior remediation documentation existed. The driver is the last 5-10 percent of UDOIT-flagged material, which involves instructional judgement calls AT will not make unilaterally on a faculty member's behalf."})
  ON CREATE SET p1.unique_id = replace(randomUUID(), '-', ''),
                p1.is_key_plan = false,
                p1.is_campus_plan = false,
                p1.abandoned = false
  SET p1.name = "SFSU: AT accessibility documentation catalog",
      p1.plan_status = "In Progress";

MERGE (p2:Plan {description: "CEETL is rolling out a Teaching Square this fall so faculty can collaboratively apply what they learned in the JEDI certificate coursework. It is co-led by two faculty who separately hold a grant with CSU Stanislaus focused on neurodivergence and general course-redesign accessibility. CEETL receives none of that grant funding and does not pay the two leads, who are compensated through the grant. The grant covers stipends for 12 faculty participants and CEETL is funding approximately 8 more to reach a target cohort of 20. The stipend supports course design training broadly rather than digital accessibility specifically, and CEETL intends to fold in digital accessibility material provided by Academic Technology so the coverage is built in rather than an ad hoc add-on."})
  ON CREATE SET p2.unique_id = replace(randomUUID(), '-', ''),
                p2.is_key_plan = false,
                p2.is_campus_plan = false,
                p2.abandoned = false
  SET p2.name = "SFSU: CEETL Teaching Square rollout",
      p2.plan_status = "Not Started";

MERGE (p3:Plan {description: "CEETL intends to publish course-redesign accessibility guidance to a CEETL YouTube channel, and is weighing a CEETL-hosted page of best-practice course-redesign guidelines drawn from what the Teaching Squares learn, as a way of sharing findings back to the broader campus."})
  ON CREATE SET p3.unique_id = replace(randomUUID(), '-', ''),
                p3.is_key_plan = false,
                p3.is_campus_plan = false,
                p3.abandoned = false
  SET p3.name = "SFSU: CEETL course-redesign guidance publishing",
      p3.plan_status = "Not Started";

MATCH (wgp:WorkingGroupPlan {plan_identifier: '2025-2026-sfsu-ins'})
MATCH (ay:AcademicYear {name: '2025-2026'})
MATCH (p:Plan)
WHERE p.name IN ["SFSU: AT accessibility documentation catalog",
                 "SFSU: CEETL Teaching Square rollout",
                 "SFSU: CEETL course-redesign guidance publishing"]
MERGE (wgp)-[:includes_plan]->(p)
MERGE (p)-[:in_academic_year]->(ay);

MATCH (p:Plan {name: "SFSU: AT accessibility documentation catalog"})
MATCH (y:YearSuccessEvidence)
WHERE y.year_identifier IN ['2025-2026-7.5-ins-sfsu', '2025-2026-8.3-ins-sfsu']
MERGE (p)-[:furthers_yse]->(y);

MATCH (p:Plan {name: "SFSU: CEETL Teaching Square rollout"})
MATCH (y:YearSuccessEvidence)
WHERE y.year_identifier IN ['2025-2026-6.5-ins-sfsu', '2025-2026-8.12-ins-sfsu']
MERGE (p)-[:furthers_yse]->(y);

MATCH (p:Plan {name: "SFSU: CEETL course-redesign guidance publishing"})
MATCH (y:YearSuccessEvidence)
WHERE y.year_identifier IN ['2025-2026-7.3-ins-sfsu', '2025-2026-8.12-ins-sfsu']
MERGE (p)-[:furthers_yse]->(y);


// ---------------------------------------------------------------------------
// 5. QUERY SETTLED — Verbit
// ---------------------------------------------------------------------------

MATCH (q:Query {unique_id: '39c02230-a4d9-43cb-af97-dc5389efaa17'})
MATCH (ar:Person {name: "Andrew Roderick"})
SET q.status = 'settled',
    q.date_settled = date('2026-08-20'),
    q.answer = "Verbit. The decision is settled and has gone to Cabinet-level approval. Christina Passmore indicated a renewal is already in place on the DPRC side, and a Verbit representative on the 2026-08-20 ATI call indicated SF State has a full contract. Andrew Roderick expected Verbit access by the end of the following week. Echo Labs is off the table, pending final confirmation from Christina if there is any dispute. The signoff authority was not confirmed in the meeting - Andrew was uncertain whether Academic Affairs, the Provost, or the VP formally signed."
MERGE (q)-[:query_settled_by]->(ar);


// ---------------------------------------------------------------------------
// 6. CONCERNS
// ---------------------------------------------------------------------------

MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-8.12-ins-sfsu'})
MATCH (ar:Person {name: "Andrew Roderick"})
MERGE (y)-[:has_concern]->(c:Concern {concern: "Responsibility for accessibility in course redesign and faculty development is unsettled between Academic Technology, CEETL, and DPRC."})
  ON CREATE SET c.unique_id = replace(randomUUID(), '-', ''),
                c.status = 'open',
                c.date_raised = date('2026-08-20')
  SET c.detail = "Academic Technology is building capacity in an area it has not historically owned. DPRC is stepping back from practices it previously ran. The SFBRN accessibility lead role is new enough that its boundaries are not settled. No unit has been named as accountable for the overlap, no decision-maker has been identified, and no timeline exists for resolving it. The documentation therefore records a before-and-going-forward transition rather than a settled process, which is a risk to how this evidence reads."
MERGE (c)-[:raised_by]->(ar);

MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-8.11-ins-sfsu'})
MATCH (ac:Person {name: "Anoshua Chaudhuri"})
MERGE (y)-[:has_concern]->(c2:Concern {concern: "DPRC's role in New Faculty Foundation orientation is undefined, and DPRC did not formally present in 2026."})
  ON CREATE SET c2.unique_id = replace(randomUUID(), '-', ''),
                c2.status = 'open',
                c2.date_raised = date('2026-08-20')
  SET c2.detail = "In prior years the DPRC Director delivered an accessibility and accommodations presentation at every New Faculty and New Lecturer Orientation, and that recurring practice is the main evidence this indicator rests on. In 2026 DPRC greeted attendees and gave a tour including the testing center, focused on accommodations support, with no structured presentation. DPRC is still working out what its message and positioning in this venue should be. No owner, decision, or agreed change has been named."
MERGE (c2)-[:raised_by]->(ac);


// ---------------------------------------------------------------------------
// 7. NOTES  (attached to the YSE and to the source minutes)
// ---------------------------------------------------------------------------

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-8.12-ins-sfsu'})
MERGE (n:Note {name: "sfsu-jedi-structure-and-reach-aug-2026-yse:2025-2026-8.12-ins-sfsu-a1c4e7b2"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = true,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "JEDI certificate structure and reach (2026-08-20, A. Chaudhuri): three parts - two asynchronous online courses faculty complete independently, then an optional Teaching Square. The second course carries a practical Universal Design 3.0 module, completed by approximately 50 faculty to date. Digital accessibility content is already embedded in the online coursework, sourced from SFBRN material and curated with the Teaching Square leads from CSU ATI websites. The current iteration is a substantial revision of the 2020 programme, built on culturally responsive pedagogy with disability justice as a core component alongside gender and racial justice. A. Chaudhuri offered screenshots or direct course access for evidence documentation."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-6.5-ins-sfsu'})
MERGE (n:Note {name: "sfsu-teaching-square-funding-aug-2026-yse:2025-2026-6.5-ins-sfsu-6d2f9a41"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = true,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "Teaching Square funding structure (2026-08-20, A. Chaudhuri): the two faculty co-leads separately hold a grant with CSU Stanislaus, reported as roughly one million dollars, focused on neurodivergence and general course-redesign accessibility rather than narrowly on digital or Title II accessibility. CEETL receives none of that funding and does not pay the leads. The grant funds stipends for 12 participants and CEETL is adding approximately 8 more to reach a cohort of 20. The stipend covers course design training broadly. A. Chaudhuri's position is that faculty who think through course design fundamentally will arrive at clearer digital accessibility decisions, and that CEETL should hand the specifically digital component to Academic Technology rather than chase faculty individually. One co-lead is Julie Paulson. The other was transcribed inconsistently as Naomi and as Mayomi Haguevara - NAME UNVERIFIED, no Person node created."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-7.5-ins-sfsu'})
MERGE (n:Note {name: "sfsu-single-faculty-access-point-aug-2026-yse:2025-2026-7.5-ins-sfsu-3b8e0c57"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = true,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "Single faculty-facing access point (2026-08-20, A. Roderick): SF State's existing accessibility page will serve as the central hub and entry point. Most materials will physically live in Academic Technology support documentation, with the accessibility page also surfacing progress reporting on AT's ongoing work. This is the same page currently hosting SF State's ATI content. CEETL will complement it by posting video content to a CEETL YouTube channel and is weighing a CEETL-hosted page of best-practice course-redesign guidelines drawn from the Teaching Squares."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-8.3-ins-sfsu'})
MERGE (n:Note {name: "sfsu-faculty-authoring-trajectory-aug-2026-yse:2025-2026-8.3-ins-sfsu-9f13d6ae"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = true,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "Faculty authoring training - current state and intent (2026-08-20, A. Roderick): the AT documentation catalog covers both remediating existing materials and authoring new ones accessibly, including format guidance on whether a document should be a PDF, a Word file, or a Canvas page. Academic Technology currently does the bulk of the work directly. The intended trajectory is a gradual shift toward shared responsibility, with faculty's share growing until this becomes standard faculty practice, though AT expects to keep trailing along to some degree. A. Roderick reports this scaffolded approach is landing better with departments anxious about Title II than an immediate compliance mandate would, giving them a path to grow into compliance past the deadline."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-8.11-ins-sfsu'})
MERGE (n:Note {name: "sfsu-nff-2026-composition-aug-2026-yse:2025-2026-8.11-ins-sfsu-c07a5e39"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = true,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "New Faculty Foundation 2026 composition (2026-08-20, A. Chaudhuri): all new faculty go through a Universal Design session as part of onboarding. The 2026 UDL session was delivered by Julie Paulson, Director of Disability Studies. The digital accessibility portion is covered by instructional designers from Academic Technology, distinct from CEETL's UDL and JEDI content. Last year's outside UDL presenter has left the university - name not recalled, and A. Roderick's guess of 'Roberto' was not confirmed. DPRC did not formally present in 2026 - Maisoon greeted attendees and gave a tour including the testing center, focused on accommodations support. A. Chaudhuri committed to sending the last two years of NFF agendas and confirmed this year's agenda already carries DPRC, digital accessibility, and UDL items."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-6.2-ins-sfsu'})
MERGE (n:Note {name: "sfsu-dprc-at-notification-progress-aug-2026-yse:2025-2026-6.2-ins-sfsu-24bd7f80"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = true,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "DPRC to AT remediation notification - status (2026-08-20, A. Roderick): the open question is still active and has not been dropped. Cristian Alvarado and Christina Passmore are working out the details. The core issue is that DPRC previously was not providing certain course information in a timely way. The intended outcome is for DPRC's documentation to give AT what it needs to prioritise remediation work. A complicating factor is that DPRC's accommodation documentation is broad, so part of the current work is determining which accommodation types are actually relevant to digital materials, so irrelevant categories can be filtered out of what is shared with AT."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-6.5-ins-sfsu'})
MERGE (n:Note {name: "sfsu-designplus-one-pager-action-aug-2026-yse:2025-2026-6.5-ins-sfsu-e5619c22"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = true,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "Action item (2026-08-20, A. Roderick): Academic Technology will produce a one-pager documenting DesignPLUS's accessibility value, with screenshots and an explanation of how it fits the broader picture, for ATI report purposes. This is the deliverable tracked by the open recommendation to attach rollout and training documentation to the DesignPLUS Rollout project, which currently carries no documentation."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-8.1-ins-sfsu'})
MERGE (n:Note {name: "sfsu-evidence-framing-drives-adoption-aug-2026-yse:2025-2026-8.1-ins-sfsu-70cf3d18"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = true,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "Faculty adoption framing (2026-08-20, A. Chaudhuri): faculty respond better to evidence-based rationale than to compliance mandates alone. Framing changes around equity outcomes, such as first-generation students and students with disabilities being better served, lands faster than stating that something is required. This informs how accessibility messaging is positioned in CEETL programming."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-8.12-ins-sfsu'})
MERGE (n:Note {name: "sfsu-workshops-finding-closed-aug-2026-yse:2025-2026-8.12-ins-sfsu-b8402fd6"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = true,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "Prior finding closed (2026-08-20): the earlier record that no accessibility-specific faculty workshops existed at SF State is closed out. The JEDI workshop series and the UDL sessions are counted as workshops that substantively include accessibility content, even though neither is framed as accessibility-only. Also recorded: A. Roderick and A. Chaudhuri will have a review window on the per-indicator report pages before anything is finalised and sent to Amanda McGowan for approval, and both deferred giving concerns or recommendations until they have reviewed these notes. Tracking system access is available to both on request."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);


// ---------------------------------------------------------------------------
// 7b. NOTES — forward-looking. These record things that are not evidence today
//     but shape what to ask, chase, or build next. Kept deliberately so the
//     next interview and the next review cycle start from them.
// ---------------------------------------------------------------------------

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-8.12-ins-sfsu'})
MERGE (n:Note {name: "sfsu-at-ceetl-coordination-dependency-aug-2026-yse:2025-2026-8.12-ins-sfsu-4e7ab310"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = true,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "Standing coordination dependency (2026-08-20): CEETL needs digital accessibility material from Academic Technology folded into the Teaching Square curriculum, and A. Chaudhuri wants it built in rather than added ad hoc, on the grounds that CEETL cannot chase individual faculty. The same need was raised separately in a department chairs' meeting. CEETL's stated plan is to hand the specifically digital component to AT while CEETL covers course-design accessibility broadly, including physical and invisible disability such as neurodivergence. This hand-off is the seam between the two units' work and is worth checking on at each future contact - it is the practical test of whether the AT/CEETL boundary is being resolved or just described."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-8.12-ins-sfsu'})
MERGE (n:Note {name: "sfsu-collaborative-infrastructure-model-aug-2026-yse:2025-2026-8.12-ins-sfsu-d1f9c485"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = true,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "Operating model as described by A. Roderick (2026-08-20): CEETL, Academic Technology and DPRC are to function as collaborative infrastructure rather than three units dividing an existing pie - his framing was a shared pie everyone contributes pieces to, aimed at an eventual seamless faculty experience. AT is coordinating with Christina Passmore so DPRC's accommodation-driven remediation stays consistent with what AT and CEETL produce. A. Roderick also asked for SFBRN input on documentation best practices and standard procedures as the AT catalog is built - an open invitation worth taking up while the catalog is still in draft rather than after it ships."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-6.5-ins-sfsu'})
MERGE (n:Note {name: "sfsu-interview-coverage-gap-aug-2026-yse:2025-2026-6.5-ins-sfsu-8c3e0d76"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = false,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "Interview coverage gap - start the follow-up session here (2026-08-20). The session ran out of time with planned questions unasked. NOT REACHED AT ALL: 4.1-ins in full, including the Canvas adoption share that Academic Technology holds and that the companion guide requires for the LMS usage monitoring bullet. 8.14-ins in full, including whether the student-assistant training model and DesignPLUS training count as ongoing professional development for employees with ATI responsibilities - an answer that could move that indicator well past Not Started. PROBED BUT EMPTY: 6.5-ins Output, where no pre- or post-redesign data exists and the approximately 50 JEDI completions remain the only number anywhere in this family. 8.11-ins Output, where the orientation agendas were promised but not delivered in the meeting. TOUCHED ONLY GLANCINGLY: 7.3-ins and 8.3-ins."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-8.12-ins-sfsu'})
MERGE (n:Note {name: "sfsu-evidence-commitments-outstanding-aug-2026-yse:2025-2026-8.12-ins-sfsu-f602b9a1"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = false,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "Evidence promised but not yet delivered (2026-08-20) - chase these before the November deadline. From A. Chaudhuri: screenshots or a snapshot of current JEDI course content, or direct course access, plus a self-enrolment link to the JEDI courses so the content can be reviewed first-hand. The last two years of New Faculty Foundation agendas and documentation. Additional supporting evidence to be sent separately. From A. Roderick: a one-pager documenting DesignPLUS's accessibility value with screenshots. Written DesignPLUS training and rollout documentation. The student-assistant training model documentation. An artifact promised and never delivered leaves its bar element unmet, so carry this list forward rather than assuming delivery."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-8.12-ins-sfsu'})
MERGE (n:Note {name: "sfsu-reporting-timeline-and-scope-aug-2026-yse:2025-2026-8.12-ins-sfsu-2a48f7c3"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = false,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "Reporting timeline and scope (2026-08-20): the current cycle is 2025-2026 with a November deadline for baseline documentation, now covering three campuses rather than one - which limits how much additional material can be acted on before that date. The cadence is expected to shift next year to align with the academic year, but November holds for this cycle. A. Chaudhuri confirmed this year's NFF materials should be sufficient for current purposes. Also recorded: tracking-system access is available to A. Roderick and A. Chaudhuri on request, and A. Roderick asked whether it would be sent - adoption is easier to drive when the ask has already been made."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
MATCH (df:Person {name: "Daniel Fontaine"})
MATCH (y:YearSuccessEvidence {year_identifier: '2025-2026-5.11-ins-sfsu'})
MERGE (n:Note {name: "sfsu-verbit-signoff-to-confirm-aug-2026-yse:2025-2026-5.11-ins-sfsu-b73d5e02"})
  ON CREATE SET n.unique_id = replace(randomUUID(), '-', ''),
                n.include_in_report = false,
                n.depreciated = false,
                n.date_created = date('2026-08-20')
  SET n.content = "Open verification item on the settled Verbit decision (2026-08-20): A. Roderick was not certain who formally signed the contract - Academic Affairs, the Provost, or the VP. Worth confirming for the record before the contract is cited as procurement evidence. Christina Passmore is the confirming party if there is any dispute about Echo Labs being off the table."
MERGE (y)-[:has_note]->(n)
MERGE (m)-[:has_note]->(n)
MERGE (n)-[:created_by]->(df);


// ---------------------------------------------------------------------------
// 8. STAMP THE SOURCE MINUTES
// ---------------------------------------------------------------------------

MATCH (m:MeetingMinutes {unique_id: 'd72a1344ff2f4595a0f6b9e14f040d3b'})
SET m.ontology_ingested = true,
    m.ontology_ingest_date = date('2026-08-20'),
    m.ontology_ingest_note = "Ingested 2026-08-20. 1 Person created (Julie Paulson, jpaulson@sfsu.edu). 1 new Guidance (New Faculty Foundation Orientation, CEETL) owned by Anoshua Chaudhuri, worked_on by Julie Paulson, wired to 8.11-ins / 6.3-web / 8.12-ins. 2 implementations enriched (JEDI Faculty Training - description plus owner Anoshua Chaudhuri, previously unowned; DesignPLUS Rollout - description plus uses_tool designplus). 3 Plans. 1 Query settled (Verbit). 2 Concerns (AT/CEETL/DPRC ownership boundary on 8.12-ins; DPRC role in NFF on 8.11-ins). 15 Notes, of which 6 are forward-looking working notes flagged include_in_report=false. Not created: Naomi/Mayomi Haguevara (name unverified), Maisoon (DPRC, first name only - resolution kept in prose), and 'Roberto' (unconfirmed, departed). CETL corrected to CEETL in title and body before ingest.";
