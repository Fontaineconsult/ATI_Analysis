// CSU East Bay 2025-2026: wording of the ATI Coordinator statement.
// Correction by Daniel Fontaine on 2026-12-04: "usually covers all three areas" is too weak.
// Before SFBRN the role was expected to cover all three priority areas. SFBRN assumed web
// and procurement, so the role needs a new definition from CSU East Bay leadership.
// Three places carry the statement: the executive summary, Support Requested item 4 and
// the Concern on 7.5-web, 7.6-web, 9.1-pro and 9.2-pro. Each statement replaces one
// sentence and changes nothing else. Twins of save_presidents_summary_text and update_concern.
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-csueb-psr"})
WHERE r.executive_summary CONTAINS "The campus's ATI Coordinator sits in Academic Technology and usually covers all three areas, which leaves the role undefined for the two SFBRN now holds."
SET r.executive_summary = replace(r.executive_summary,
      "The campus's ATI Coordinator sits in Academic Technology and usually covers all three areas, which leaves the role undefined for the two SFBRN now holds.",
      "Before SFBRN, the campus expected its ATI Coordinator to cover all three areas, so the role needs a new definition from campus leadership now that SFBRN holds two.");

MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-csueb-psr"})
WHERE r.support_requested_narrative CONTAINS "The role usually covers all three priority areas, two of which SFBRN now holds."
SET r.support_requested_narrative = replace(replace(r.support_requested_narrative,
      "The role usually covers all three priority areas, two of which SFBRN now holds.",
      "Before SFBRN, the campus expected the coordinator to cover all three priority areas. SFBRN now holds web and procurement accessibility."),
      "A decision on the coordinator's responsibilities for web and procurement is requested.",
      "A new definition of the role from campus leadership is requested.");

MATCH (c:Concern {concern: "The ATI Coordinator role at CSU East Bay has no defined scope now that SFBRN holds web and procurement accessibility."})
WHERE c.detail CONTAINS "The role usually covers all three priority areas."
SET c.detail = replace(replace(c.detail,
      "The role usually covers all three priority areas.",
      "Before SFBRN, the campus expected the coordinator to cover all three priority areas."),
      "No decision records how the coordinator's responsibilities change.",
      "The role needs a new definition from CSU East Bay leadership.");
