// 2025-2026 President's Summary Reports, three campuses: the closing sentence of each
// executive summary.
// Correction by Daniel Fontaine on 2026-12-04: the sentence ended on "to meet it" and
// opened on the deadline. His sentence for CSU East Bay is saved as written. SF State and
// Sonoma State take the same sentence without "defined roles", which is the CSU East Bay
// ATI Coordinator issue. The rule is now in writing-style.md ("End on the specific thing").
// Twins of save_presidents_summary_text (queries/committees/update.py).
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-csueb-psr"})
WHERE r.executive_summary CONTAINS "With the Title II deadline approaching, CSU East Bay has an evidence-based baseline and a plan for digital accessibility, but not yet the defined roles, resources and legitimacy to meet it."
SET r.executive_summary = replace(r.executive_summary,
      "With the Title II deadline approaching, CSU East Bay has an evidence-based baseline and a plan for digital accessibility, but not yet the defined roles, resources and legitimacy to meet it.",
      "CSU East Bay now has an evidence-based baseline and a clear plan for digital accessibility, but lacks the defined roles, resources, and institutional legitimacy to execute before the April 2027 deadline.");

MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-sfsu-psr"})
WHERE r.executive_summary CONTAINS "With the Title II deadline approaching, SF State has clear ownership, an evidence-based baseline and a plan for digital accessibility, but not yet the resources and legitimacy to meet it."
SET r.executive_summary = replace(r.executive_summary,
      "With the Title II deadline approaching, SF State has clear ownership, an evidence-based baseline and a plan for digital accessibility, but not yet the resources and legitimacy to meet it.",
      "SF State now has an evidence-based baseline and a clear plan for digital accessibility, but lacks the resources and institutional legitimacy to execute before the April 2027 deadline.");

MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-ssu-psr"})
WHERE r.executive_summary CONTAINS "With the Title II deadline approaching, Sonoma State has clear ownership, an evidence-based baseline and a plan for digital accessibility, but not yet the resources and legitimacy to meet it."
SET r.executive_summary = replace(r.executive_summary,
      "With the Title II deadline approaching, Sonoma State has clear ownership, an evidence-based baseline and a plan for digital accessibility, but not yet the resources and legitimacy to meet it.",
      "Sonoma State now has an evidence-based baseline and a clear plan for digital accessibility, but lacks the resources and institutional legitimacy to execute before the April 2027 deadline.");

// SF State: one more sentence ended on a stranded verb ("the system the other two SFBRN
// campuses share"). Same rule.
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-sfsu-psr"})
WHERE r.executive_summary CONTAINS "to CSUBuy, the system the other two SFBRN campuses share."
SET r.executive_summary = replace(r.executive_summary,
      "to CSUBuy, the system the other two SFBRN campuses share.",
      "to CSUBuy, the shared system of the other two SFBRN campuses.");
