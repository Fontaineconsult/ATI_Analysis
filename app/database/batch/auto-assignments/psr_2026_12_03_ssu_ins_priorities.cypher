// Sonoma State 2025-2026 President's Summary Report: Instructional Materials priorities.
// Approved by Daniel Fontaine on 2026-12-03 as the fallback set, in case the Sonoma State
// committee does not send its own three picks. Sandra Ayala agreed on 2026-12-02 to send
// them by 2026-12-04. If her picks differ, this text and these marks are replaced.
//
// Twins of app functions, with their side effects reproduced:
//   add_prioritized_indicator / remove_prioritized_indicator -> the edge only
//   save_presidents_summary_text -> priorities_narrative on the existing area summary
//
// Why these three: each is below Established and already has a plan with a next step.
//   7.3-ins  Plan "SSU: Publish a before-and-after PDF remediation example" (Not Started,
//            proposed and owned by Tim Hensel, minutes of 2026-09-03).
//   8.1-ins  Plans "SSU: Publish the ATI communication plan" (In Progress) and "SSU: Agree a
//            communication plan for the software available to students and faculty" (set
//            for the January 2027 meeting, minutes of 2026-12-02).
//   9.2-ins  Evidence summary: the spring 2026 plan was sent to the executive sponsor and
//            the minutes of 2026-06-25 record it as not yet approved.
// Marks removed: 6.8-ins is Established, so it is not a priority below Established.
// 4.3-ins has no plan and no one has committed to a next step.

// 1. Priority marks.
MATCH (w:WorkingGroupPlan {plan_identifier: "2025-2026-ssu-ins"})-[r:prioritizes_success_indicator]->(si:SuccessIndicator)
WHERE si.composite_key IN ["4.3-ins", "6.8-ins"]
DELETE r;

MATCH (w:WorkingGroupPlan {plan_identifier: "2025-2026-ssu-ins"})
MATCH (si:SuccessIndicator) WHERE si.composite_key IN ["7.3-ins", "8.1-ins", "9.2-ins"]
MERGE (w)-[:prioritizes_success_indicator]->(si);

// 2. Priorities text.
MATCH (a:PriorityAreaSummary {summary_identifier: "2025-2026-ssu-psr-ins"})
SET a.priorities_narrative = "1. 7.3-ins: CTET will publish a before-and-after example of a remediated PDF where faculty can reach it. Tim Hensel proposed the example and owns the work.\n2. 8.1-ins: The ATI committee will finish its written communication plan and assign each part to a named member. In January 2027 the committee will also agree how students and faculty learn what accessibility software the campus provides.\n3. 9.2-ins: The Instructional Materials Subcommittee will document the review and approval of its annual plan. The spring 2026 plan was sent to the executive sponsor, but no approval is on record.";
