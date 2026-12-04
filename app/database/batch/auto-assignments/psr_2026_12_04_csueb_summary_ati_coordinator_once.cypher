// CSU East Bay 2025-2026 President's Summary Report: executive summary.
// Decision by Daniel Fontaine on 2026-12-04: the summary states the ATI Coordinator issue
// once and broadly. With the SFBRN transition, CSU East Bay leadership needs to redefine
// the ATI Coordinator role. The sentence in the first paragraph goes, and the sentence in
// the last paragraph carries the statement. Support Requested item 4 keeps the detail.
// Twin of save_presidents_summary_text (queries/committees/update.py).
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-csueb-psr"})
WHERE r.executive_summary CONTAINS " Before SFBRN, the campus expected its ATI Coordinator to cover all three areas, so the role needs a new definition from campus leadership now that SFBRN holds two."
  AND r.executive_summary CONTAINS "The campus must also define the ATI Coordinator's responsibilities for web and procurement."
SET r.executive_summary = replace(replace(r.executive_summary,
      " Before SFBRN, the campus expected its ATI Coordinator to cover all three areas, so the role needs a new definition from campus leadership now that SFBRN holds two.", ""),
      "The campus must also define the ATI Coordinator's responsibilities for web and procurement.",
      "The SFBRN transition also requires campus leadership to redefine the ATI Coordinator role.");
