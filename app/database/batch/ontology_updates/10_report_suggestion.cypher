// 10_report_suggestion.cypher
// Describe ReportSuggestion, the ideas the /report-suggestions skill writes for
// a President's Summary Report. One node type, its fields, and its two edges.
//
// Conventions follow README.md. Descriptors are MERGEd by handle with absolute
// SETs, so a re-run is a no-op. Every statement recomputes search_text and
// stamps last_updated.

// ==== node type =========================================================
UNWIND [
  {label: "ReportSuggestion", title: "Report Suggestion",
   short: "One idea for one text box of a President's Summary Report, pointing at the nodes it came from. An idea to pursue while writing, never report prose.",
   full: "People write every sentence of the President's Summary Report. A ReportSuggestion gives the writer somewhere to start. The /report-suggestions skill reads the graph for one campus and year and writes these, and the report modal lists each one under the text box it belongs to.\n\nA suggestion names one thing worth saying. 'The expanded captioning contract' is a suggestion. A finished sentence about the contract is prose, and prose is the writer's work. The app never copies an idea into a text box.\n\nEvery suggestion points at one or more nodes already in the graph through drawn_from. The source can be structured work, such as a finished Plan or an indicator's evidence. The source can also be a MeetingMinutes node, when the idea came from something said in a meeting that no structured node holds. A reader can open the source to see what the idea rests on.\n\nSuggestions have no status. They are working notes and not records, which is why the skill may delete one. A re-run of the skill reads the existing suggestions first. It improves one that already covers the same thing, adds one that is new, and proposes deleting one whose source no longer supports it. The same idea never exists twice in one text box. The modal has one toggle that hides every idea for a reader who wants only the text boxes.\n\ncreate_report_suggestion in queries/committees/create.py is the app's creation path, and the skill writes the Cypher twin of that function. Both require the has_suggestion edge from the report and one drawn_from edge at minimum."}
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

// ==== field descriptors =================================================
UNWIND [
  {field: "unique_id", title: "Unique ID",
   short: "The node's generated identifier.",
   full: "A 32-character hexadecimal string. The readable identity of a suggestion is suggestion_identifier. Cypher that creates a suggestion outside the app sets unique_id to replace(randomUUID(), '-', ''), because the app reads a null id otherwise."},
  {field: "suggestion_identifier", title: "Suggestion Identifier",
   short: "Composite identity: the report, the text box, and a short name for the idea.",
   full: "Format '<report_identifier>--<section>--<slug>', for example '2025-2026-sfsu-psr--ins.milestones--verbit-contract'. Built by identifiers.make_report_suggestion_identifier(). The slug is lowercase kebab-case and names what the idea is about. The skill MERGEs on this property, so a re-run that reaches the same idea lands on the same node. An improved suggestion keeps its identifier when its wording changes. The unique index is on this property."},
  {field: "section", title: "Section",
   short: "The text box of the report the idea belongs to.",
   full: "A key from data_config.presidents_summary_sections. The report-level boxes are executive_summary and support_requested. An area box is '<area>.<field>', where the area is web, ins or pro and the field is milestones, priorities or testing. The testing box exists for web only. The modal lists a suggestion under the box whose key matches."},
  {field: "idea", title: "Idea",
   short: "The thing worth saying, in one short sentence or a noun phrase.",
   full: "Required. An idea names a specific plan, indicator, product or need. It is written plainly and is not phrased for the president, because the writer turns it into report prose."},
  {field: "basis", title: "Basis",
   short: "Optional detail the source does not carry, such as where in the minutes the idea came from.",
   full: "Null when the source says everything, as a completed Plan does. Filled when the source alone does not show why the idea is there. For an idea drawn from a meeting, the basis says where in the minutes the idea came from, or quotes the passage. A quoted passage is copied exactly."},
  {field: "date_generated", title: "Date Generated",
   short: "The day the skill last wrote or improved the idea.",
   full: "Set on creation and again on every improvement. A suggestion older than the latest run of the skill is one the run kept unchanged."}
] AS row
MERGE (d:UniversalDescriptor {descriptor_handle: "field:ReportSuggestion." + row.field})
ON CREATE SET d.unique_id = replace(randomUUID(), "-", ""),
              d.descriptor_kind = "field",
              d.include_in_report = false
SET d.target_label = "ReportSuggestion",
    d.target_field = row.field,
    d.title = row.title,
    d.description_short = row.short,
    d.description_full = row.full,
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));

// ==== relationship-type descriptors =====================================
UNWIND [
  {rel: "has_suggestion", title: "Has Suggestion",
   short: "Connects a PresidentsSummaryReport to an idea the /report-suggestions skill wrote for the report.",
   full: "Required on every ReportSuggestion. The suggestion's section says which of the report's text boxes the idea is for."},
  {rel: "drawn_from", title: "Drawn From",
   short: "Connects a ReportSuggestion to a node the idea came from.",
   full: "Every suggestion has one or more. The target can be a Plan, an Accomplishment, a YearSuccessEvidence, a SuccessIndicator, a Concern, a Recommendation, a Query, a Metric, a Tracking, a MeetingMinutes or a Note. The allowed labels are data_config.report_suggestion_source_labels. The targets are heterogeneous, so the edge is written and read in Cypher and is not declared on the neomodel class. A suggestion with no drawn_from edge is a defect, usually a source id that did not match."}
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
