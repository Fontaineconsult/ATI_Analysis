// 09_presidents_summary_report.cypher
// Describe the President's Summary Report classes so the graph can explain
// itself. Three node types (PresidentsSummaryReport, PriorityAreaSummary,
// SupportRequest), their fields, the need_type vocabulary, and their edges.
//
// Source for the report's shape: the Chancellor's Office template stored as the
// Guideline "2025-2026 ATI President's Summary Report". Text in single quotes
// inside a description is quoted from that template.
//
// Conventions follow README.md. New descriptors are MERGEd by handle with
// absolute SETs, so a re-run is a no-op. Prose added to a descriptor that
// already exists is appended under a guard. Every statement recomputes
// search_text and stamps last_updated.
//
// field_value handles are not scoped by label ('field_value:status.open' is one
// descriptor for every class with a status of open). Two status values here are
// shared with other classes. 'open' is also a status of Concern, Recommendation
// and Query, and 'draft' is also a status of FollowUp. Those two descriptors
// have no target_label and say what the value means on each class. The other
// six status values belong to one class each.

// ==== node types ========================================================
UNWIND [
  {label: "PresidentsSummaryReport", title: "President's Summary Report",
   short: "The yearly report a campus sends its president on ATI progress. One per campus plan. Holds the executive summary, the support requested prose, the submission and the president's acknowledgment.",
   full: "The Chancellor's Office asks each campus to email a President's Summary Report to its president each December, with ati@calstate.edu copied. The template describes the report as 'a short, high-level companion to the ATI Annual Report'. Two to three pages is the expected length.\n\nOne report exists per CampusPlan, reached by has_presidents_summary. Campus, academic year and executive sponsor are read through the plan and are not repeated on the report.\n\nThe node stores only what the graph does not already hold. That is the executive summary, the support requested prose, the submission date and the president's acknowledgment. The rest of the report is derived when the report is generated. Status at a Glance counts each area's YearSuccessEvidence by status level for the report year and the previous year. Nothing freezes those counts, so they follow the graph until the campus generates the report Document. Each priority area section is a PriorityAreaSummary. Structured requests to leadership are SupportRequest nodes linked by requests_support.\n\nThe generated file is a Document on the campus plan's has_presidents_report edge. The report node holds the parts the file is generated from.\n\nThe app creates the node the first time someone saves report text for a campus plan (get_or_create_presidents_summary in queries/committees/create.py). That function is the only sanctioned creation path, because the has_presidents_summary edge is required."},
  {label: "PriorityAreaSummary", title: "Priority Area Summary",
   short: "One priority area section (Web, Instructional Materials or Procurement) of a President's Summary Report. Holds the milestones, top priorities and testing prose, and points at the working group plan the section reports on.",
   full: "The template gives each of the three priority areas its own section. A PriorityAreaSummary is one of those sections for one report, so a report has at most three.\n\nThe summarizes edge points at the WorkingGroupPlan whose progress the section reports. Working group, campus and year are read through that plan. The template asks for 'key accomplishments this year against the ATI Campus Plan', which is why the section anchors on the plan and not on the working group.\n\nThree properties hold the prose the report prints. They are milestones_narrative, priorities_narrative and testing_statement. The testing statement exists for Web only.\n\nTwo edges are defined to record what the campus chose to show the president, and nothing writes them yet. highlights selects the Accomplishments and completed Plans printed as milestones. has_top_priority selects up to three SuccessIndicators below Established, with rank and next steps on the relationship.\n\nThe app creates the node the first time someone saves text for that area (get_or_create_priority_area_summary in queries/committees/create.py). An area nobody has written in has no node."},
  {label: "SupportRequest", title: "Support Request",
   short: "A request the campus ATI program addresses to campus leadership. It names what the program needs, why, and by when. Lifecycle: open, then granted, partially granted, declined or withdrawn.",
   full: "The template's last section is 'Support Requested from Leadership'. It asks for 'specific needs such as funding, staffing, policy, or coordination across divisions' and says to state, for each, 'what is needed, why it matters, and by when'. A SupportRequest is one such need as a record.\n\nThe distinction from its neighbours is who can close the request. A Concern is an issue with no defined path to resolution. A Recommendation is a change the program can make without leadership. A Query is a decision a working group owns. A SupportRequest is a need only leadership can meet.\n\nA support request stands alone. Someone can raise one in a meeting months before any report exists, and a later report includes the request through requests_support. Several years' reports can include the same node, which makes a request repeated across years queryable.\n\narose_from records provenance when a Concern or a Recommendation led to the request. The edge does not change the status of either source node, because leadership may decline the request and the concern would still stand.\n\nSupport requests are records. They resolve through status, response and date_resolved, and there is no delete path.\n\nThe class is defined in the schema and nothing creates the node yet. The for_campus edge is required, so the create function belongs in queries/committees/create.py when it is written."}
] AS row
MERGE (d:UniversalDescriptor {descriptor_handle: "node_type:" + row.label})
ON CREATE SET d.unique_id = replace(randomUUID(), "-", ""),
              d.descriptor_kind = "node_type",
              d.include_in_report = false
SET d.target_label = row.label,
    d.title = row.title,
    d.description_short = row.short,
    d.description_full = row.full,
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));

// ==== node_type:CampusPlan: guarded append ==============================
MATCH (d:UniversalDescriptor {descriptor_handle: "node_type:CampusPlan"})
WHERE NOT coalesce(d.description_full, "") CONTAINS "has_presidents_summary"
SET d.description_full = trim(coalesce(d.description_full, "") + "\n\nPresident's Summary Report. A campus plan has two edges for the report. has_presidents_summary points at the PresidentsSummaryReport node, which holds the report's text. has_presidents_report points at the Document that is the generated file. The plan's own executive_summary property describes the plan for the year ahead. The report's executive summary is a separate property on the report node, because the report looks back on the year."),
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));

// ==== field descriptors =================================================
UNWIND [
  {label: "PresidentsSummaryReport", field: "unique_id", title: "Unique ID",
   short: "The node's generated identifier, used by the app to address one report.",
   full: "A 32-character hexadecimal string that neomodel generates when the app creates the node. It carries no meaning. The readable identity of a report is report_identifier. Cypher that creates a report outside the app sets unique_id to replace(randomUUID(), '-', ''), because the app reads a null id otherwise."},
  {label: "PriorityAreaSummary", field: "unique_id", title: "Unique ID",
   short: "The node's generated identifier, used by the app to address one area section.",
   full: "A 32-character hexadecimal string that neomodel generates when the app creates the node. It carries no meaning. The readable identity of a section is summary_identifier. Cypher that creates a section outside the app sets unique_id to replace(randomUUID(), '-', '')."},
  {label: "SupportRequest", field: "unique_id", title: "Unique ID",
   short: "The node's generated identifier, and the only identity a support request has.",
   full: "A 32-character hexadecimal string that neomodel generates when the app creates the node. A support request has no composite identifier, because the same need can be worded differently from year to year and one node is meant to persist across those years. A report, a follow-up or a batch file refers to a request by this id. Cypher that creates a request outside the app sets unique_id to replace(randomUUID(), '-', '')."},
  {label: "PresidentsSummaryReport", field: "report_identifier", title: "Report Identifier",
   short: "Composite identity: the campus plan identifier plus the suffix psr.",
   full: "Format '<year>-<campus_abbrev>-psr', for example '2025-2026-sfsu-psr'. Built by identifiers.make_presidents_summary_identifier(). The unique index is on this property."},
  {label: "PresidentsSummaryReport", field: "executive_summary", title: "Executive Summary",
   short: "The report's opening paragraph, written for the president.",
   full: "The template asks for 'three to five sentences: overall ATI status, the most significant accomplishment this year, the largest remaining gap or risk, and the main support requested'. It adds that a president should be able to read the executive summary in under a minute. Distinct from CampusPlan.executive_summary, which describes the plan for the year ahead."},
  {label: "PresidentsSummaryReport", field: "support_requested_narrative", title: "Support Requested from Leadership",
   short: "The support requested section as the campus wrote it.",
   full: "The template asks for 'specific needs such as funding, staffing, policy, or coordination across divisions. For each, state what is needed, why it matters, and by when.' This property is the prose the report prints. SupportRequest nodes linked by requests_support are the structured form of the same requests."},
  {label: "PresidentsSummaryReport", field: "status", title: "Status",
   short: "Where the report is in its lifecycle: draft, submitted or acknowledged.",
   full: "Values come from data_config.presidents_summary_statuses. A report moves in one direction, from draft to submitted to acknowledged. A draft report reads live graph data. Submitted means the campus emailed the generated document to the president. Acknowledged means the president signed the report. Nothing in the app changes the status yet, so every report is a draft until that path is built."},
  {label: "PresidentsSummaryReport", field: "date_submitted", title: "Date Submitted",
   short: "The day the campus emailed the report to the president.",
   full: "The template's header line 'Date submitted'. The 2025-26 report is due Tuesday, December 15, 2026."},
  {label: "PresidentsSummaryReport", field: "acknowledged_date", title: "Acknowledged Date",
   short: "The date beside the president's signature.",
   full: "From the template's President's Acknowledgment block, which has lines for 'Reviewed by', 'Signature' and 'Date'. The acknowledged_by edge records who signed."},
  {label: "PresidentsSummaryReport", field: "acknowledgment_comments", title: "Acknowledgment Comments",
   short: "The president's optional comments on the report.",
   full: "The 'Comments (optional)' line of the template's President's Acknowledgment block. Quoted material. Nobody edits the president's words on entry."},
  {label: "PriorityAreaSummary", field: "summary_identifier", title: "Summary Identifier",
   short: "Composite identity: the report identifier plus the working group abbreviation.",
   full: "Format '<year>-<campus_abbrev>-psr-<working_group_abbrev>', for example '2025-2026-sfsu-psr-web'. Built by identifiers.make_priority_area_summary_identifier(). The abbreviation is web, ins or pro. The unique index is on this property."},
  {label: "PriorityAreaSummary", field: "milestones_narrative", title: "Milestones Met",
   short: "The area's accomplishments this year against the campus plan.",
   full: "The template's 'Milestones met' line asks for 'key accomplishments this year against the ATI Campus Plan'. The area's completed Plans and its plans in progress are the material a writer draws on."},
  {label: "PriorityAreaSummary", field: "priorities_narrative", title: "Top Priorities Below Established",
   short: "The indicators the campus will work on next in this area, with planned next steps.",
   full: "The template's 'Top priorities below Established' line asks for 'up to three success indicators the campus will focus on next, with planned next steps'. Below Established means a status level of Not Started, Initiated or Defined. This property is the prose the report prints. The has_top_priority edges are the structured record of which indicators the prose is about."},
  {label: "PriorityAreaSummary", field: "testing_statement", title: "Automated and Manual Testing",
   short: "Web only. Whether key pages pass automated testing, and what the manual evaluation found.",
   full: "The template's Web section asks 'Do the campus homepage, website templates, and high-traffic pages pass automated accessibility testing? Name the tool used and summarize any remaining errors. Describe the manual evaluation completed and the plan to resolve the issues it found.' The save path rejects this field for Instructional Materials and Procurement. Scan counts are not linked to the summary. They are Metrics on the campus Tracking."},
  {label: "SupportRequest", field: "request", title: "Request",
   short: "What the program needs from leadership, in one sentence.",
   full: "The 'what is needed' part of the template's instruction. Required. A request names a specific thing a leader can grant or decline, such as a position, a budget line, a policy decision or a named division's cooperation."},
  {label: "SupportRequest", field: "rationale", title: "Rationale",
   short: "Why the need matters.",
   full: "The 'why it matters' part of the template's instruction. The template says requests that give what is needed, why it matters and by when 'are more likely to be acted on than a general description of challenges'."},
  {label: "SupportRequest", field: "needed_by", title: "Needed By",
   short: "The date by which the program needs an answer or the resource.",
   full: "The 'by when' part of the template's instruction."},
  {label: "SupportRequest", field: "need_type", title: "Need Type",
   short: "The kind of support: funding, staffing, policy or coordination across divisions.",
   full: "Values come from data_config.support_need_types. They are the four kinds of need the template names under Support Requested from Leadership."},
  {label: "SupportRequest", field: "status", title: "Status",
   short: "Where the request stands: open, granted, partially granted, declined or withdrawn.",
   full: "Values come from data_config.support_request_statuses. Open means leadership has not answered. Granted, partially granted and declined record leadership's answer. Withdrawn means the program stopped asking. A request that stays open across several years' reports is the pattern requests_support makes visible."},
  {label: "SupportRequest", field: "response", title: "Response",
   short: "What leadership answered.",
   full: "Free text recorded when the status leaves open. For a partial grant, the response says which part leadership granted."},
  {label: "SupportRequest", field: "date_raised", title: "Date Raised",
   short: "The day the program first made the request.",
   full: "The request can predate every report that includes it."},
  {label: "SupportRequest", field: "date_resolved", title: "Date Resolved",
   short: "The day the status left open.",
   full: "Stamped when leadership answers or the program withdraws the request."}
] AS row
MERGE (d:UniversalDescriptor {descriptor_handle: "field:" + row.label + "." + row.field})
ON CREATE SET d.unique_id = replace(randomUUID(), "-", ""),
              d.descriptor_kind = "field",
              d.include_in_report = false
SET d.target_label = row.label,
    d.target_field = row.field,
    d.title = row.title,
    d.description_short = row.short,
    d.description_full = row.full,
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));

// ==== field_value descriptors: need_type ================================
UNWIND [
  {value: "funding", title: "Funding",
   short: "Money the program does not control, such as a budget line or a one-time allocation."},
  {value: "staffing", title: "Staffing",
   short: "A position, a share of someone's time, or ATI duties added to a job description."},
  {value: "policy", title: "Policy",
   short: "A decision or a written policy that only leadership can issue."},
  {value: "coordination", title: "Coordination across divisions",
   short: "Cooperation from a division the program does not report to, which a leader has to arrange."}
] AS row
MERGE (d:UniversalDescriptor {descriptor_handle: "field_value:need_type." + row.value})
ON CREATE SET d.unique_id = replace(randomUUID(), "-", ""),
              d.descriptor_kind = "field_value",
              d.include_in_report = false
SET d.target_label = "SupportRequest",
    d.target_field = "need_type",
    d.target_value = row.value,
    d.title = row.title,
    d.description_short = row.short,
    d.description_full = row.short,
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));

// ==== field_value descriptors: status ===================================
// `label` is null for the two values other classes share.
UNWIND [
  {value: "draft", label: null, title: "Draft",
   short: "Written or being written, and not yet sent to its reader.",
   full: "A status of two classes. On a PresidentsSummaryReport, draft means the campus is still writing. The report reads live graph data in this state, so its status counts move as evidence is regraded. The report leaves draft when the campus emails the generated document to the president. On a FollowUp, draft means the message is saved and nobody has sent it."},
  {value: "submitted", label: "PresidentsSummaryReport", title: "Submitted",
   short: "The campus emailed the generated report to the president.",
   full: "Set together with date_submitted. The template says to email the report to the campus president and copy ati@calstate.edu. A submitted report has a generated Document on the campus plan's has_presidents_report edge, and that file is what the president received. Later changes to the graph do not change the file."},
  {value: "acknowledged", label: "PresidentsSummaryReport", title: "Acknowledged",
   short: "The president signed the report's acknowledgment block.",
   full: "The last state of a report. Set together with acknowledged_date and the acknowledged_by edge, and with acknowledgment_comments when the president wrote any. The template's acknowledgment block has lines for 'Reviewed by', 'Signature' and 'Date'."},
  {value: "open", label: null, title: "Open",
   short: "Raised and not yet resolved. The starting status of a Concern, a Recommendation, a Query and a SupportRequest.",
   full: "A status of four classes, and on each one it is the state a record is created in. An open SupportRequest is one leadership has not answered. A request still open across several years' reports shows how long the program has been asking. An open Concern has no defined path to resolution yet. An open Recommendation states a change nobody has made or dismissed. An open Query is a decision nobody has started on. What closes the record differs by class, so read the class's own status field for the states that follow."},
  {value: "granted", label: "SupportRequest", title: "Granted",
   short: "Leadership gave the program everything the request named.",
   full: "Set together with date_resolved, with response recording what leadership said. A granted request for a position or a budget line usually produces a Plan to fill or spend it. Nothing links the two automatically."},
  {value: "partially_granted", label: "SupportRequest", title: "Partially Granted",
   short: "Leadership gave part of what the request named.",
   full: "Set together with date_resolved. The response says which part leadership granted and which part it did not, because the status alone cannot. When the program still needs the remainder, the remainder is a new SupportRequest, and this one stays resolved."},
  {value: "declined", label: "SupportRequest", title: "Declined",
   short: "Leadership answered no.",
   full: "Set together with date_resolved, with response recording the reason given. A declined request stays in the graph as a record. A Concern or Recommendation the request arose from is unchanged by the decline and still stands."},
  {value: "withdrawn", label: "SupportRequest", title: "Withdrawn",
   short: "The program stopped asking before leadership answered.",
   full: "Set together with date_resolved, with response recording why. Typical reasons are that the need was met another way or that the program's priorities changed. Withdrawn is the program's decision. Declined is leadership's."}
] AS row
MERGE (d:UniversalDescriptor {descriptor_handle: "field_value:status." + row.value})
ON CREATE SET d.unique_id = replace(randomUUID(), "-", ""),
              d.descriptor_kind = "field_value",
              d.include_in_report = false
SET d.target_label = row.label,
    d.target_field = "status",
    d.target_value = row.value,
    d.title = row.title,
    d.description_short = row.short,
    d.description_full = row.full,
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));

// ==== relationship-type descriptors =====================================
UNWIND [
  {rel: "has_presidents_summary", title: "Has President's Summary",
   short: "Connects a CampusPlan to its PresidentsSummaryReport, the node that holds the report's text.",
   full: "Required on every PresidentsSummaryReport and wired by get_or_create_presidents_summary. At most one per campus plan. Distinct from has_presidents_report, which points at the generated file."},
  {rel: "has_presidents_report", title: "Has President's Report",
   short: "Connects a CampusPlan to the Document that is the generated President's Summary Report file.",
   full: "At most one per campus plan. The file is generated from the PresidentsSummaryReport node reached by has_presidents_summary. A campus that wrote its report outside the app can attach that file here with no report node."},
  {rel: "has_priority_area_summary", title: "Has Priority Area Summary",
   short: "Connects a PresidentsSummaryReport to one of its priority area sections.",
   full: "Required on every PriorityAreaSummary and wired by get_or_create_priority_area_summary. A report has at most three, one each for Web, Instructional Materials and Procurement."},
  {rel: "summarizes", title: "Summarizes",
   short: "Connects a PriorityAreaSummary to the WorkingGroupPlan whose progress the section reports.",
   full: "Required on every PriorityAreaSummary. The section's working group, campus and year are read through this edge. The Steering working group plan is never a target, because the template has no Steering section."},
  {rel: "highlights", title: "Highlights",
   short: "Connects a PriorityAreaSummary to an Accomplishment or a completed Plan the campus chose to print as a milestone met.",
   full: "Records which milestones went in front of the president, separately from the prose in milestones_narrative. Defined in the schema. Nothing writes the edge yet."},
  {rel: "has_top_priority", title: "Has Top Priority",
   short: "Connects a PriorityAreaSummary to a SuccessIndicator the campus named as a top priority below Established.",
   full: "The template allows up to three per area. The relationship has a rank (1 to 3, the order the report lists them) and next_steps. The edge points at the SuccessIndicator, and the indicator's current status is read from the campus YearSuccessEvidence for the report year. Defined in the schema. Nothing writes the edge yet."},
  {rel: "requests_support", title: "Requests Support",
   short: "Connects a PresidentsSummaryReport to a SupportRequest the report includes.",
   full: "One SupportRequest can be the target of several years' reports. Counting the reports that include an open request shows how long the program has been asking."},
  {rel: "arose_from", title: "Arose From",
   short: "Connects a SupportRequest to the Concern or Recommendation that led to the request.",
   full: "Provenance only. The edge does not convert the Concern or resolve the Recommendation. A Concern converts through became_recommendation or became_plan, and a support request is neither."},
  {rel: "supports_success_indicator", title: "Supports Success Indicator",
   short: "Connects a SupportRequest to a SuccessIndicator the request would unblock.",
   full: "Absent on a request that spans the whole program, such as a coordinator position."},
  {rel: "follows_template", title: "Follows Template",
   short: "Connects a PresidentsSummaryReport to the Guideline that holds the Chancellor's Office template for the report year.",
   full: "The 2025-26 template is the Guideline titled '2025-2026 ATI President's Summary Report'. The Chancellor's Office reissues the template each year, so the edge records which year's instructions a report was written against."},
  {rel: "acknowledged_by", title: "Acknowledged By",
   short: "Connects a PresidentsSummaryReport to the Person who signed the President's Acknowledgment.",
   full: "The 'Reviewed by' line of the template's acknowledgment block. Normally the campus president."},
  {rel: "for_campus", title: "For Campus",
   short: "Scopes a record to one campus. Used by FollowUp and SupportRequest.",
   full: "A FollowUp is one message to one community of practice at one campus. A SupportRequest is addressed to one campus's leadership. The edge is required on a SupportRequest."},
  {rel: "raised_by", title: "Raised By",
   short: "Connects a Concern or a SupportRequest to the Person who raised it.",
   full: "On a Concern, the person who voiced the issue. On a SupportRequest, the person who made the request to leadership."}
] AS row
MERGE (d:UniversalDescriptor {descriptor_handle: "rel_type:" + row.rel})
ON CREATE SET d.unique_id = replace(randomUUID(), "-", ""),
              d.descriptor_kind = "rel_type",
              d.include_in_report = false
SET d.target_field = row.rel,
    d.title = row.title,
    d.description_short = row.short,
    d.description_full = row.full,
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));

// ==== rel_type:prepared_by: guarded append ==============================
// The descriptor already describes the TAAP use. PresidentsSummaryReport uses
// the same relationship type, so the existing prose is kept and extended.
MATCH (d:UniversalDescriptor {descriptor_handle: "rel_type:prepared_by"})
WHERE NOT coalesce(d.description_full, "") CONTAINS "PresidentsSummaryReport"
SET d.description_full = trim(coalesce(d.description_full, "") + "\n\nAlso used by PresidentsSummaryReport, where the edge points at the Person named on the template's 'Prepared by' line."),
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));
