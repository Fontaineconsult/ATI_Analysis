// Sonoma State 2025-2026 President's Summary Report: Procurement priority 2 (1.11-pro).
// Decision by Daniel Fontaine on 2026-12-03: the priority is about applying the Impact
// Matrix in practice, so the sentence on the reviewer, approver and urgent path is replaced
// by what the matrix gives the ACR review.
// Twin of save_presidents_summary_text (queries/committees/update.py). One sentence of
// priorities_narrative changes and nothing else.
//
// Source: the description of the Process "SFBRN Impact Matrix" (Exposure rated low, medium
// or high; Severity rated by a barrier's effect on an essential function; the two map to a
// risk grade; each review ends in Approve, Approve with TAAP or Deny).
MATCH (a:PriorityAreaSummary {summary_identifier: "2025-2026-ssu-psr-pro"})
WHERE a.priorities_narrative CONTAINS "The procedure assigns the reviewer and the approver for each request and sets an expedited path for urgent requests."
SET a.priorities_narrative = replace(a.priorities_narrative,
      "The procedure assigns the reviewer and the approver for each request and sets an expedited path for urgent requests.",
      "The procedure applies the SFBRN Impact Matrix to each ACR. The matrix gives every reviewer one rule for turning a product's exposure and the severity of its barriers into a decision to approve, approve with a TAAP, or deny.");
