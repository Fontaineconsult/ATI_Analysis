// Sonoma State 2025-2026 President's Summary Report: Support Requested from Leadership.
// Approved by Daniel Fontaine on 2026-12-03.
// Twin of save_presidents_summary_text (queries/committees/update.py), which maps
// support_requested to PresidentsSummaryReport.support_requested_narrative.
//
// Sources
//   Item 1: minutes of 2026-11-24, "New ATI hire status": an Accessibility Specialist,
//           Level 3, approved and not yet posted, covering procurement and web. The Title II
//           date is in the report template.
//   Item 2: minutes of 2026-09-16 (the director left) and 2026-10-14 (the web group is
//           rebuilt "after a new director is in place").
//   Item 3: evidence summary on 2025-2026-5.11-ins-ssu (guidelines require manual review of
//           machine captions; CTET's student remediators correct captions by watching each
//           video; Disability Services holds two Verbit licenses); minutes of 2026-07-24 and
//           2026-09-03 (CTET has no captioning license). Daniel Fontaine set the ask as a
//           license for CTET.
// Not included: Sandra Ayala's sentence on needed resources, due 2026-12-04. If it arrives,
// item 3 is reviewed against it. An executive sponsor and committee ask was considered and
// dropped.
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-ssu-psr"})
SET r.support_requested_narrative = "1. Staffing for web and procurement. SFBRN has budget approval for an Accessibility Specialist (AT3) who will work on web and procurement accessibility for the three campuses. The position is not yet posted. Support for the hiring process is requested, so that the specialist is in place before the Title II deadline of April 26, 2027.\n2. Web leadership. The SFBRN web director position has been vacant since the previous director left. The web working group cannot be rebuilt until a director is in place. Support for filling the position is requested.\n3. A captioning license for CTET. Sonoma State's guidelines require a manual review of machine captions before course video is shared. CTET has no captioning license, so its student team does that review by watching each video. The campus's two Verbit licenses belong to Disability Services and cover accommodation requests. Funding for a captioning license for CTET is requested.";
