// 2025-2026 President's Summary Reports, three campuses: executive summaries.
// Decisions by Daniel Fontaine on 2026-12-04.
//   - The SFBRN Accessibility Lead did the reassessment (through the status review he
//     defined), and each summary says so.
//   - Sonoma State: the summary takes the shape used for SF State and CSU East Bay.
//     "Assumed", not "held". The lever beside the hire is the web director position. The
//     instructional materials paragraph calls out the leadership group.
// Twins of save_presidents_summary_text (queries/committees/update.py). No individual is named.
// Sources for Sonoma State: the saved boxes of the report, report_inputs_indicators for
// 2025-2026 against 2024-2025 (44 lower, 9 higher, 37 the same, one web indicator with no
// earlier status), Pope Tech scans of 2026-10-12 and 2026-12-01.

// SF State: the subject of the reassessment sentence.
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-sfsu-psr"})
WHERE r.executive_summary CONTAINS "SFBRN reassessed every web and procurement indicator"
SET r.executive_summary = replace(r.executive_summary,
      "SFBRN reassessed every web and procurement indicator",
      "The SFBRN Accessibility Lead reassessed every web and procurement indicator");

// CSU East Bay: the reassessment sentence gains its actor.
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-csueb-psr"})
WHERE r.executive_summary CONTAINS "Under the stricter evidence requirements of the Chancellor's Office companion guide, 18 of the 91 indicators carry a lower status than in 2024-25, including all 13 that stood at Established or higher, while 25 rose."
SET r.executive_summary = replace(r.executive_summary,
      "Under the stricter evidence requirements of the Chancellor's Office companion guide, 18 of the 91 indicators carry a lower status than in 2024-25, including all 13 that stood at Established or higher, while 25 rose.",
      "The SFBRN Accessibility Lead reassessed all 91 indicators under the stricter evidence requirements of the Chancellor's Office companion guide, which left 18 at a lower status than in 2024-25, including all 13 that stood at Established or higher, while 25 rose.");

// Sonoma State: the full summary.
MATCH (:CampusPlan {plan_identifier: "2025-2026-ssu"})-[:has_presidents_summary]->(r:PresidentsSummaryReport {report_identifier: "2025-2026-ssu-psr"})
SET r.executive_summary = "In 2025-26, the San Francisco Bay Regional Network (SFBRN) assumed responsibility for web and procurement accessibility at Sonoma State, while the campus kept responsibility for instructional materials. The SFBRN Accessibility Lead reassessed all 91 indicators against the Chancellor's Office companion guide, which recalibrated the baseline and left 44 at a lower status than in 2024-25 because of the guide's stricter evidence requirements.\nInstructional materials is the furthest along. The area has a standing leadership group, the Instructional Materials Subcommittee, which meets on a recurring schedule with Disability Services and the bookstore. A student remediation team in the Center for Teaching and Educational Technology (CTET) completed 37 Fall 2026 courses and raised their average accessibility score from 58.4 to 99.0 percent.\nProcurement is in transition. Sonoma State purchases go through CSUBuy under one SFBRN review procedure, in a queue the three campuses share, but SFBRN has yet to publish its procedure for reviewing vendor accessibility reports.\nWeb carries the highest risk. With the Americans with Disabilities Act Title II deadline set for April 26, 2027, the campus homepage passes automated testing, but no Sonoma State website had a manual evaluation in 2025-26. The October 12, 2026 scan found 19,924 errors across campus sites, and no process checks that content owners act on scan results.\nNext year SFBRN will write the manual evaluation procedure and the procedure that assigns scan results to content owners. Filling the approved Accessibility Specialist (AT3) position gives SFBRN the staff to write and run those procedures. Filling the vacant SFBRN web director position allows SFBRN to rebuild the web working group. With the Title II deadline approaching, Sonoma State has clear ownership, an evidence-based baseline and a plan for digital accessibility, but not yet the resources and legitimacy to meet it.";
