// CSU East Bay 2025-2026: the ATI Coordinator role has no defined scope under SFBRN.
// Raised by Daniel Fontaine on 2026-12-04 (his statement, no meeting or document behind it).
// He asked for the concern on every Procurement goal 9 indicator and every Web goal 7
// indicator, the administrative indicators for ATI reporting.
//
// Twin of add_concern_to_yse (queries/evidence/update.py): a Concern with status "open",
// date_raised, a generated unique_id, has_concern from the YSE and raised_by to the person.
// A Concern hangs off one YSE (graph_schema.Concern), so each YSE gets its own node with
// the same text. The MERGE makes a re-run safe.
//
// Bind-check before --execute:
//   MATCH (y:YearSuccessEvidence) WHERE y.year_identifier =~ "2025-2026-9\.[0-9]+-pro-csueb"
//      OR y.year_identifier =~ "2025-2026-7\.[0-9]+-web-csueb" RETURN y.year_identifier
//   MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"}) RETURN p.name
MATCH (y:YearSuccessEvidence)
WHERE y.year_identifier =~ "2025-2026-9\.[0-9]+-pro-csueb"
   OR y.year_identifier =~ "2025-2026-7\.[0-9]+-web-csueb"
MATCH (who:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (y)-[:has_concern]->(c:Concern {concern: "The ATI Coordinator role at CSU East Bay has no defined scope now that SFBRN holds web and procurement accessibility."})
ON CREATE SET c.unique_id = replace(randomUUID(), "-", ""),
              c.status = "open",
              c.date_raised = date("2026-12-04"),
              c.detail = "CSU East Bay has an ATI Coordinator position in Academic Technology, held by Zach Oshri. The role usually covers all three priority areas. SFBRN assumed responsibility for web and procurement accessibility in 2025-26. No decision records how the coordinator's responsibilities change. Zach Oshri works on the campus websites without an assignment that makes that work part of the role."
MERGE (c)-[:raised_by]->(who);
