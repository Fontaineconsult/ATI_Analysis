"""President's Summary Report: one campus, one academic year, as a Word document.

The document follows Appendix A of the Chancellor's Office template
(app/database/ontology/ATI_President_Summary_Report_25_26.docx, Guideline
"2025-2026 ATI President's Summary Report"): the header fields, Executive Summary,
Status at a Glance, one section per priority area, Support Requested from Leadership,
and the President's Acknowledgment.

Two layers, modelled on the annual_report package:

    model.py          builds the report model from the graph (the only layer that reads Neo4j)
    docx_renderer.py  turns a model into a .docx, with the annual report's theme and helpers

Run:
    python -m app.database.tools.report_export.presidents_summary --year 2025-2026 --campus csueb

The text comes from the same read path the report modal uses
(serialize_presidents_summary), so the document and the screen agree. The status
counts are derived at generation time, as the PresidentsSummaryReport node's docstring
specifies. Read-only.
"""
