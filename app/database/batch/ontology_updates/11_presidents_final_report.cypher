// 11_presidents_final_report.cypher
// The President's Summary Report's final file moves from the campus plan to the
// report: PresidentsSummaryReport -[:has_final_report]-> Document -[:has_file]-> StoredFile.
//
// The campus exports the report (app/database/tools/report_export/presidents_summary),
// edits it, and uploads the result on the Campus Plan page. CampusPlan.has_presidents_report
// is removed from the schema. It held no data on 2026-12-02, so its descriptor is deleted
// rather than kept to describe an edge that no longer exists.
//
// Conventions follow README.md. New descriptors are MERGEd by handle with absolute SETs.
// Existing prose is edited with replace() on exact sentences, so a re-run is a no-op.
// Every statement recomputes search_text and stamps last_updated.

// ==== rel_type:has_final_report =========================================
MERGE (d:UniversalDescriptor {descriptor_handle: "rel_type:has_final_report"})
ON CREATE SET d.unique_id = replace(randomUUID(), "-", ""),
              d.descriptor_kind = "rel_type",
              d.include_in_report = false
SET d.target_field = "has_final_report",
    d.title = "Has Final Report",
    d.description_short = "Connects a PresidentsSummaryReport to the Document that is the finished report file the campus sent.",
    d.description_full = "At most one per report. The Document holds the uploaded bytes through has_file, a .docx or a PDF. The campus exports the report from the graph, edits it, and uploads the result, so the file is what the president received. Later changes to the graph do not change the file. A second upload replaces the file on the same Document. attach_presidents_final_report in queries/committees/update.py is the only write path, and removing the file deletes the Document with the edge.",
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));

// ==== rel_type:has_presidents_report: removed from the schema ===========
MATCH (d:UniversalDescriptor {descriptor_handle: "rel_type:has_presidents_report"})
DETACH DELETE d;

// ==== node_type:PresidentsSummaryReport =================================
MATCH (d:UniversalDescriptor {descriptor_handle: "node_type:PresidentsSummaryReport"})
SET d.description_full = replace(replace(d.description_full,
        "they follow the graph until the campus generates the report Document.",
        "they follow the graph until the campus exports the report."),
        "The generated file is a Document on the campus plan's has_presidents_report edge. The report node holds the parts the file is generated from.",
        "The finished file is a Document on the report's has_final_report edge. The campus exports the report, edits it, and uploads the result, so the Document holds what the president received."),
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));

// ==== node_type:CampusPlan ==============================================
MATCH (d:UniversalDescriptor {descriptor_handle: "node_type:CampusPlan"})
SET d.description_full = replace(d.description_full,
        "A campus plan has two edges for the report. has_presidents_summary points at the PresidentsSummaryReport node, which holds the report's text. has_presidents_report points at the Document that is the generated file.",
        "has_presidents_summary points at the PresidentsSummaryReport node, which holds the report's text and, through has_final_report, the finished file."),
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));

// ==== rel_type:has_presidents_summary ===================================
MATCH (d:UniversalDescriptor {descriptor_handle: "rel_type:has_presidents_summary"})
SET d.description_full = replace(d.description_full,
        " Distinct from has_presidents_report, which points at the generated file.",
        " The finished file hangs off the report, on has_final_report."),
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));

// ==== field_value:status.submitted ======================================
MATCH (d:UniversalDescriptor {descriptor_handle: "field_value:status.submitted"})
SET d.description_full = replace(d.description_full,
        "A submitted report has a generated Document on the campus plan's has_presidents_report edge, and that file is what the president received.",
        "A submitted report has a Document on its has_final_report edge, and that file is what the president received."),
    d.last_updated = date()
WITH d
SET d.search_text = toLower(reduce(s = "", p IN [x IN [d.title, d.description_short, d.description_full, d.target_label, d.target_field, d.target_value] WHERE x IS NOT NULL AND trim(x) <> ""] | s + CASE WHEN s = "" THEN "" ELSE " " END + trim(p)));
