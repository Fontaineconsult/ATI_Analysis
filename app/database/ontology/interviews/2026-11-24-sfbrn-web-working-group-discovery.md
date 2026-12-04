# Interview: SFBRN web developers · Web Working Group discovery
graph: 39081c71d69f4c01b43dfffd54fc403a
2026-11-24 · SFSU, SSU, CSUEB · Web working group · reporting year 2025-2026

## What this meeting is for

This is the first meeting of the Web Working Group across the three SFBRN campuses. It is
a discovery meeting. It grades nothing. The goal is to hear the web developers on each Web
goal: what they run today, what they think the indicators ask for, and where the gaps are.
The 2027 working group starts from what this meeting records.

Every gap heard in the room becomes one of three nodes on the 2025-2026 YSE it concerns.
The node type follows the resolution path, not the subject:

- **Query.** An open decision with a named decider. Tag it aloud: "Open question for
  <name>: ..."
- **Concern.** A problem someone raised that has no agreed fix yet. Tag it aloud:
  "Concern: ..."
- **Recommendation.** A stated change to make. Tag it aloud: "Recommendation: ..."

A commitment that is funded, approved or started is a Plan, not any of the three.
Ask "is that funded or started, or something you want?" each time.

Carry-forward risk: the 2026-2027 YSEs already exist, and the Recommendation rollover rule
is not wired into the rollover tooling yet. Nodes attached to 2025-2026 YSEs do not reach
2026-2027 by themselves. Settle the carry-forward step before ingest.

## Who is in the room

Paul Valderama answers for SFSU and Ian Carlson for SSU. Zach Oshri may attend for
CSUEB. Neither attendee builds CSUEB sites, so CSUEB answers on Goals 1 to 3 will be
second-hand at best. Record them as Queries for a CSUEB developer rather than as fact.

| Person | Title | Campus | Graph state |
|---|---|---|---|
| Paul Valderama | Web Developer III | SFSU (Web & Mobile Development, all three campuses) | active, member |
| Ian Carlson | Lead Web & Mobile Developer | SSU | active, contributor |
| Zach Oshri (maybe) | ATI Coordinator | CSUEB | active, member |
| Daniel Fontaine | Accessibility Lead | SFSU (all three) | active, member |

Not attending, but on this ground: Evelynne Lee (SFSU UX), Christine Hayes (SSU web
developer).

Identity round, settle on the recording:

- [ ] **Shawn Hicks**, Director of Web and Mobile Applications, is `active=false` but still
      listed as a community member. The 10/01 minutes refer to "Sean's departure" and
      "Sean's team". Confirm that Sean is Shawn Hicks, and ask who holds the director's
      authority now.
- [ ] **Ed Daranciang**, Web Accessibility Coordinator, is `active=false`. A 1.6-web plan
      still routes manual review requests to Ed by email. Ask who receives those requests now.
- [ ] **Alexis Cabrera vs. Alexis Lowry.** The 10/01 minutes name "Alexis Lowry (SF State
      web team)". The open governance-plan Query credits Alexis Cabrera. The graph has no
      Alexis Lowry. Get the full name and title.
- [ ] **CSUEB web developer.** The graph names no CSUEB developer. Notes say Web Services
      owns Cascade. Get a name, a title and the team.
- [ ] **Pierre Sagarminaga** (SFBRN ServiceNow) and **Montasha** (SFBRN ATI group) appear in
      the 6/26 minutes. Neither has a Person node. Get full names if either comes up.
- [ ] The **Web Content Contributors** and **Multimedia & Video Production** communities
      have no members. Ask each person which community they sit with.

Other stakeholders on this ground, not developers: Alexis Cabrera and Chloe Pearson (SFSU
web content, Marketing & Communications), Casey Kelly (SSU marketing), Vanessa Lopez (CSUEB
digital communications, owns the CSUEB accessibility statement), Sara Marquez (SSU, owns
the SSU accessibility statement), Amanda McGowan (SSU Deputy CIO, Information Technology).

## Follow-ups from last contact

From "Meeting Notes: SF State, Web Editor Training, Accessibility Module" (2026-10-01).
The new SF State site launched on November 9.

- [ ] Pope Tech could not scan the new site in staging. The password wall was the likely
      cause, but nobody confirmed it. Has anyone scanned the live site?
- [ ] Pope Tech scan groups need rebuilding for the new URL structure. Has anyone mapped
      the new permission tiers to scan responsibility?
- [ ] Gating Pope Tech accounts behind training completion: nobody has designed the
      workflow yet. Who builds the trigger?
- [ ] The editor-access limit is one editor per department, about 500 editors, down from
      about 1,000. Did the limit hold through launch?

From "Accessibilty Meeting Ticket Types" (2026-06-26, SSU):

- [ ] Do the three ServiceNow catalog items (digital access barrier, digital accessibility
      training, procurement) exist in production for all three campuses?
- [ ] Do the accessibility statements carry the service request form?

## Open asks already on file (settle or confirm live)

- [ ] **Query, 3.1-web SFSU:** "Will the web team share its finalized governance plan,
      including the three-strikes rule that removes editing access?" Alexis Cabrera offered.
      Settling this Query also gives 3.1-web a Procedures artifact.
- [ ] **Recommendation, 1.19-web SSU:** Update the Sonoma statement with the CO template,
      or write an SFBRN generic statement and link to it. This decides 1.21-web for 2026-2027.
- [ ] **Recommendation, 5.5-web SFSU:** The editor training names Equidox and Pope Tech and
      records completion. The web team owns the course.
- [ ] **Recommendations, 6.3-web SFSU (two):** Assign an owner for web accessibility content
      in new faculty onboarding. Reconcile the grade with 8.11-ins.

## Reporting exposures (say these in the room)

A grader discards evidence that is retired, deprecated or excluded from the report. These
statuses rest on evidence of that kind, or on a person who has left.

- **2.9-web SFSU, Established.** One note carries the status: "Under the authority of the
  Director of Web & Mobile applications, all new web & mobile development ... includes ATI
  reviews." No implementation is wired. The director is inactive in the graph. Ask whether
  the review still happens, and under whose authority.
- **3.2-web SSU, Established.** The evidence is the retired SSU Site Improve Reports and
  SFBRN Pope Tech Training with no strength rating. Notes describe Siteimprove scans every
  three days. Ask whether SSU still runs Siteimprove or moved to Pope Tech.
- **1.4-web, Established at all three campuses.** The live evidence is a Pope Tech scan
  tracking per campus at strength 2, external control. SFSU also has two retired processes.
  SSU's note describes Siteimprove. CSUEB's notes describe monthly Level Access scans set
  up in early 2025. Ask which tool each campus runs today, and how often.
- **The retired "SF State Web Accessibility Process"** is still wired to 1.1, 1.6, 1.19,
  2.1 and 3.2 at SFSU and to many other web indicators. A 1.4-web plan calls the process
  "out of date" and says to revisit it with OHO and SFBRN. Ask what replaces the process.

## Status across the three campuses (2025-2026)

NS Not Started · In Initiated · Def Defined · Est Established

| Goal | Indicator | SFSU | SSU | CSUEB |
|---|---|---|---|---|
| 1 Web Accessibility Evaluation Process | 1.1 authority for evaluation | Def | Def | In |
| | 1.4 scheduled audits | Est | Est | Est |
| | 1.6 manual evaluation, sites and apps | In | NS | In |
| | 1.7 distribute results, sites | In | Est | In |
| | 1.9 maintainers understand evaluation | In | NS | In |
| | 1.11 manual evaluation, documents | In | Def | In |
| | 1.12 manual evaluation, multimedia | In | In | In |
| | 1.14 distribute results, digital content | Def | In | Def |
| | 1.15 content maintainers familiar | In | In | In |
| | 1.19 application support and statements | Est | Def | In |
| 2 New Website / Web Application and Digital Content Design and Development Process | 2.1 new sites meet 508 | In | Def | NS |
| | 2.2 accessible coding techniques | In | Def | In |
| | 2.5 documents meet 508 before publishing | Def | In | In |
| | 2.6 video and audio before publishing | In | NS | Def |
| | 2.9 authority for new development | Est | Def | In |
| 3 Ongoing Monitoring Process | 3.1 authority for updates | In | Def | In |
| | 3.2 verify changes to sites and apps | NS | Est | NS |
| | 3.5 authority for content monitoring | In | NS | In |
| | 3.6 verify changes to documents | Def | NS | NS |
| 5 Training Process | 5.1 authority for developer training | In | Est | In |
| | 5.2 authority for content training | Def | In | In |
| | 5.4 developer and designer training | Def | NS | Def |
| | 5.5 content contributor training | In | Est | Def |
| | 5.6 document training | Est | NS | Def |
| | 5.7 video and audio publisher training | In | NS | Def |
| | 5.12 social media training | Def | NS | In |
| | 5.13 marketing materials training | Def | NS | In |
| | 5.14 ongoing professional development | NS | In | NS |
| 6 Communication Process | 6.1 authority for communication | Def | In | In |
| | 6.2 campus communication | In | In | In |
| | 6.3 new faculty onboarding | In | In | NS |
| | 6.4 new staff onboarding | Def | In | NS |
| | 6.5 student onboarding | In | NS | NS |
| | 6.7 who to contact, sites | Def | Def | Def |
| | 6.8 who to contact, digital content | Def | NS | Def |
| 7 ATI Web Accessibility Campus Plan | 7.5 steering reviews the Web plan | Est | NS | NS |
| | 7.6 web subcommittee informs the plan | NS | NS | NS |

7.6-web is Not Started everywhere. The 2027 working group is the "web accessibility
subcommittee" that indicator names. This meeting is that subcommittee's first record.

## Goal-by-goal sweep

For each goal: what is on file, the discovery questions, and the asks to listen for. Spend
the most time on Goals 1 to 3, which only developers can answer.

### Goal 1 · Web Accessibility Evaluation Process

Goal: "Identify and repair or replace inaccessible websites, web applications (web or mobile), and digital content."

Indicators: (1.1, 1.4, 1.6, 1.7, 1.9, 1.11, 1.12, 1.14, 1.15, 1.19)

On file: Pope Tech scan trackings per campus, with Metrics from 2026-10-12. SFBRN Pope
Tech Web Monitoring (SFSU). SFBRN Pope Tech Training (SFSU, SSU). A Manual Web Evaluation
Procedure (SFSU, no documentation linked). The DPRC WMES template is described in a note.
CSUEB uses its Level Access contract for manual consultations.

Ask:
- "Walk me through the last time a site's scan results reached the person who fixes the
  site. Who saw the scan first, and how did the results reach the fixer?" (1.7, 1.14)
- "When did someone last test a page with a screen reader or keyboard? Who tested it, and
  what record did the test leave?" (1.6)
- "What inventory of sites and apps do you keep? Does the inventory include vendor-built
  sites?" (1.2, new in 2026-2027)
- "How does an editor learn that the evaluation process exists?" (1.9, 1.15)

Listen for: no named owner of manual testing (Concern), a tool choice still open (Query,
decider named), and scan results that reach nobody (Recommendation).

### Goal 2 · New Website / Web Application and Digital Content Design and Development Process

Goal: "New website, application (web or mobile)New website/web application and digital content development complies with all Section 508 accessibility guidelines."
(Stored text, quoted as written. It repeats its opening words. Read aloud: "New website/web application and digital content development complies with all Section 508 accessibility guidelines.")

Indicators: (2.1, 2.2, 2.5, 2.6, 2.9)

On file: almost nothing wired. SSU notes describe theme-level controls that keep most
SSU sites accessible, with no written procedure. SFSU 2.9 rests on the departed director's
authority. CSUEB 2.1 has no evidence at all.

Ask:
- "The new SF State site launched November 9. Walk me through the accessibility checks
  between design and launch. Who signed off, and what did they sign?" (2.1, 2.2)
- "Where do accessibility defects go when QA finds them? Could you export a list of the
  defects from the new-site build?" (2.1 Output)
- "Which coding standard do you build to? Is the standard written down?" (2.2)
- "When a vendor builds a site for a campus, what does the contract say about WCAG?" (2.1)

Listen for: a release gate that exists in practice but not on paper (Recommendation:
write the gate down), and authority nobody holds after the director's departure (Concern).

### Goal 3 · Ongoing Monitoring Process

Goal: "Updating and maintenance of  websites, applications (web or mobile) and digital content comply with Section 508 Accessibility Standards"

Indicators: (3.1, 3.2, 3.5, 3.6)

On file: the SFSU governance plan with the three-strikes rule (Query open). SFBRN Drupal
PDF Accessibility Monitoring (SFSU). SSU release notes for Drupal updates. SSU Site Improve
Work Divide procedure.

Ask:
- "When a developer ships a change to a live site, which step checks accessibility?" (3.2)
- "What kind of change triggers a review, and what kind does not?" (3.2)
- "Who decides that an editor loses access under the three-strikes rule?" (3.1)

Listen for: 3.2 at SSU resting on Siteimprove if SSU no longer runs the tool (Concern).

### Goal 5 · Training Process

Goal: "Professional development training has incorporated Section 508 accessibility guidelines into website and application (web or mobile) development and digital content preparation."

Indicators: (5.1, 5.2, 5.4 to 5.7, 5.12 to 5.14)

On file: SF State Marcomm Training for Web Content Editors (Canvas course, required before
editing access). Web Accessibility Trainings. CCC Accessibility Center Courses. SSU Site
Improve Training. CSUEB ScreenSteps faculty guides.

Ask:
- "What accessibility training did each of you take in the last year? Who paid?" (5.4, 5.14)
- "What would a new developer on your team get handed on day one?" (5.4)

Listen for: no developer-specific training at any campus (Concern on 5.4 and 5.14).

### Goal 6 · Communication Process

Goal: "In general, the campus community is aware of Section 508 guidelines to make web-based information available to everyone (students, staff, faculty and the general public) regardless of disability."

Indicators: (6.1 to 6.5, 6.7, 6.8)

Developers answer only 6.7. Keep this goal short. Onboarding (6.3 to 6.5) belongs to HR
and Student Affairs.

Ask: "When an editor has a question about accessibility, who do they contact? Where is that
contact written down?" (6.7)

### Goal 7 · ATI Web Accessibility Campus Plan

Goal: "Annually review and update the ATI Web Accessibility Plan."

Indicators: (7.5, 7.6)

Ask:
- "What should the 2027 Web Working Group own? Who should sit on the group?"
- "How often should the group meet, and who reports to the Steering Committee?" (7.6)

Listen for: membership and cadence decisions (Query with a decider). The answers seed
7.6-web at all three campuses.

## Deep bar targets

Six indicators get an element-by-element check, ranked by distance to Established. The
companion guide supplies the bar for all six except 2.9-web, which uses the generic rubric.
Each table lists the evidence on file at SFSU / SSU / CSUEB.

### 2.1-web · In / Def / NS · Established needs 4 of 4
"Developed a process to ensure that new websites and applications (web or mobile) are
developed to meet Section 508 accessibility standards."
Bar source: companion guide. 2.2-web travels with 2.1-web.

| Element | On file today | Ask | Would evidence it |
|---|---|---|---|
| Position | none at any campus | "Which position descriptions name accessibility?" | developer and tech-lead PDs |
| Budget | none | "Who pays for developer accessibility training?" | training budget line |
| Procedures | SFSU: retired process only. SSU: theme controls, unwritten | "What would a new hire follow for a launch?" | documented SDLC with accessibility checkpoints |
| Output | none | "Could you export the defects from the new-site build?" | defect tickets, QA sign-off |

Promoted because the new SF State site launched November 9. One build record could
evidence Procedures and Output for SFSU. Do not claim Procedures because a developer
describes the launch checks well. The bar needs a written process.

### 1.6-web · In / NS / In · Established needs 4 of 4
"Developed a process to conduct manual accessibility evaluations on campus-affiliated
websites and applications (web or mobile)."

| Element | On file today | Ask | Would evidence it |
|---|---|---|---|
| Position | SFSU: Ed Daranciang, inactive | "Who does manual testing now?" | named tester, qualifications (WAS, Trusted Tester) |
| Budget | SSU note: position eliminations | "Which AT licenses and contracts are funded?" | JAWS licences, Level Access contract |
| Procedures | SFSU: Manual Web Evaluation Procedure, no document linked | "When does manual testing happen?" | written test procedure, checklist |
| Output | SFSU: WMES template described | "Show me the last manual report." | completed WMES reports |

### 3.2-web · NS / Est / NS · Established needs 4 of 4
"Developed a process to verify that any changes made to existing websites and applications
(web or mobile) comply with Section 508 accessibility standards."

| Element | On file today | Ask | Would evidence it |
|---|---|---|---|
| Position | none | "Who checks a change before it ships?" | role in change process |
| Budget | none | "Is review time in anyone's workload?" | workload allocation |
| Procedures | SSU: release notes. SFSU: abandoned plan | "What change triggers a review?" | change-management checkpoint, trigger criteria |
| Output | SSU: retired Siteimprove tracking | "What record does each release leave?" | release tickets with accessibility step |

SSU is Established and the others are Not Started. Ask Ian Carlson to describe SSU's step.
SFSU and CSUEB may adopt SSU's step for 2027. Do not let SSU's Established stand on
the retired tracking.

### 2.9-web · Est / Def / In · generic rubric (no companion authored)
"Assigned authority and responsibility for the new web/mobile development process to a body
(person(s) or business entity)."

| Element | On file today | Ask | Would evidence it |
|---|---|---|---|
| Position | SFSU: departed director. SSU: Google Doc, no formal procedure. CSUEB: Web Services owns Cascade only | "Whose job is this now, by name?" | PD or org chart naming the role |
| Resources | none | "Is the authority staffed?" | allocation record |
| Documentation | SSU: Google Doc | "Is the assignment written down?" | signed assignment |
| Doc-evidence | none | "Who was told?" | communication to developers |

1.1, 3.1, 3.5, 5.1 and 5.2 are authority indicators of the same kind. One written
assignment of web authority at each campus would close the Position element of all six.

### 1.4-web · Est / Est / Est · hold the level
"Established a process to perform regularly scheduled accessibility audits using established
criteria to identify campus-affiliated websites and applications (web or mobile) that need
remediation."

| Element | On file today | Ask | Would evidence it |
|---|---|---|---|
| Position | Daniel Fontaine owns the trackings. SFSU plan "Make official the responsibility for web monitoring" not started | "Who is formally responsible for the scan schedule?" | written assignment |
| Budget | none on file | "Which budget pays for Pope Tech?" | licence record |
| Procedures | none linked | "What is the scan frequency, and how are content owners contacted?" | written schedule and contact procedure |
| Output | Pope Tech Metrics, 2026-10-12 | "Who reads the scan results?" | quarterly reports, issue log |

The level holds on Output alone. Position and Procedures have no documentation at any
campus. The new SFSU site also needs new scan groups.

### 1.19-web · Est / Def / In · Established needs 4 of 4
"Develop an application support process that includes published, specific accessibility
statement(s) and a method to both report and address issues."

| Element | On file today | Ask | Would evidence it |
|---|---|---|---|
| Position | Owners: SSU Sara Marquez, CSUEB Vanessa Lopez. SFSU statement has no owner | "Who updates each statement?" | named owner per campus |
| Budget | none | "Is statement upkeep in anyone's workload?" | allocation |
| Procedures | SFBRN Service Catalog Routing. TAAPs (strength 1) | "Does each statement link the ServiceNow form?" | posting procedure |
| Output | statements live at all three campuses | "Which sites carry the statement?" | inventory of sites with statements |

The SSU Recommendation and 1.21-web (new in 2026-2027) both ask for one decision:
three campus statements or one SFBRN template.

## On file · verify, don't re-elicit

- SFBRN Pope Tech Web Monitoring (SFSU; 1.4, 1.14, 3.5). Does the service cover the new site?
- SFBRN Pope Tech Training (SFSU, SSU; nine web indicators). Who has taken the training?
- SFBRN Drupal PDF Accessibility Monitoring (SFSU; 2.5, 3.5, 3.6). Has PDF scanning started?
- Content Standards for Drupal Webpages (SFSU InternalPolicy; six indicators). Does the
  policy apply to the new site?
- Drupal Footer Accessibility Page (SFSU; 1.19, 6.7). Is the footer page on the new site?
- SSU Site Improve Work Divide (SSU Procedure; 2.5, 3.6, 5.6). Is the procedure current?
- SSU Web Accessibility Statement, CSU Eastbay Public Accessibility Statement (1.19).
- General Web Accessibility Guidance (CSUEB; 1.15, 1.9, 2.2, 6.7, eleven pages).
- PopeTech Web Accessibility Scanning (CSUEB; 1.4, 1.7). Did Pope Tech replace Level Access?
- Equalify Reflow PDF Accessibility Pipeline (CSUEB; 1.11).

## Artifact wishlist (from examples_of_evidence)

- [ ] Documented SDLC with accessibility checkpoints → 2.1 Procedures
- [ ] Accessibility defects from the new SF State site build → 2.1 Output
- [ ] Coding standard that references WCAG → 2.2 Procedures
- [ ] Vendor development contract language on Section 508 or WCAG → 2.1
- [ ] Manual testing checklist or template, and one completed report → 1.6
- [ ] Evaluation schedule per campus → 1.4 Procedures
- [ ] Change-management step for accessibility, with trigger criteria → 3.2
- [ ] SF State web governance plan, including the three-strikes rule → 3.1 (Query on file)
- [ ] Inventory of sites that post an accessibility statement → 1.19, 1.21
- [ ] Position descriptions that name web accessibility → 2.9, 1.1, 3.1, 5.1

## New in 2026-2027 (no 2025-2026 YSE)

These five indicators start in 2026-2027. They matter most for the 2027 group. They have no
2025-2026 YSE, so asks about them must attach to the 2026-2027 YSE.

- 1.2-web · inventory of all websites and applications, including vendor-built
  (SFSU has a 2025-2026 YSE for 1.2-web anyway. Check this data anomaly separately.)
- 1.20-web · social media accounts and their content
- 1.21-web · accessibility statements "in alignment with CSU Chancellor's Office guidance"
- 2.10-web · editors request a review before publication
- 3.7-web · automated scanning combined with manual testing

## Protocol reminder
Identity round → walkthrough (the new SF State launch is the concrete instance) → goal
sweep → deep bar targets → commitments → pending decisions → artifacts → recap aloud.

Recap per goal: each Query and its decider, each Concern, each Recommendation, each
artifact promised and its owner.
