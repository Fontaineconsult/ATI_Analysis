// =====================================================================================
// curate_2026_11_30_sfsu_ssu_8_8_8_9_pro_defined.cypher
// Date: 2026-11-30
//
// WHY
// Daniel Fontaine lowered 8.8 and 8.9 at SF State and Sonoma State from Established to
// Defined, the same decision as CSU East Bay (curate_2026_11_30_csueb_8_8_8_9_pro_defined
// .cypher). Each campus has review trackers holding the 2025-2026 counts, but no CSUBuy or
// BuyIT report is on file to submit with the CSU report.
// Links are rated with rationales, summaries rewritten, approval kept.
// =====================================================================================

UNWIND [
  {t: "679149b8bfbf47728f00b95de2f36daf", y: "8.8-pro-sfsu", s: 3, r: "The SFSU Total CSUBuy ICT Purchases tracker holds the 2025-2026 count as a Metric, 69 IT Request purchases completed from July 2025 to June 2026 out of 96 submitted, taken from CSUBuy. The count is the total the indicator asks for. No CSUBuy report is on file to evidence the count."},
  {t: "afb5a9ddc5ad4eb9afff698399dc1d95", y: "8.8-pro-sfsu", s: 1, r: "The SFSU BuyIT (Purchases) tracker holds no 2025-2026 count. BuyIT is SF State's own purchase approval system, and a purchase count from it would answer the indicator."},
  {t: "cba9ac934905461494e815c09447cde0", y: "8.9-pro-sfsu", s: 2, r: "The SFSU BuyIT (Reviews) tracker holds 1,617 IT Review requests closed in BuyIT from July 2025 to June 2026. BuyIT IT Review covers requests the accessibility team did not review, so the count is wider than accessibility reviews. No BuyIT report is on file to evidence the count."},
  {t: "833624f0ba7c448985909386418f000d", y: "8.9-pro-sfsu", s: 2, r: "The SFSU Total CSUBuy ICT Reviews tracker holds 70 requisitions Mantasha Lakdawala approved in CSUBuy from July 2025 to June 2026. CSUBuy does not record which approval step a reviewer completed, so the count can include approvals other than accessibility reviews. No CSUBuy report is on file to evidence the count."},
  {t: "b11a05337e804856a019300bdda85768", y: "8.8-pro-ssu", s: 3, r: "The SSU Total CSUBuy ICT Purchases tracker holds the 2025-2026 count as a Metric, 205 IT Request purchases completed from July 2025 to June 2026 out of 357 submitted, taken from CSUBuy. The count is the total the indicator asks for. No CSUBuy report is on file to evidence the count."},
  {t: "128541d391c24db2b4146e6cf3af4e7a", y: "8.9-pro-ssu", s: 2, r: "The SSU Total CSUBuy ICT Reviews tracker holds 299 requisitions Sara Marquez approved in CSUBuy from July 2025 to June 2026, 287 for the campus and 12 for auxiliary units. CSUBuy does not record which approval step a reviewer completed, so the count can include approvals other than accessibility reviews. No CSUBuy report is on file to evidence the count."}
] AS x
MATCH (i:Tracking {unique_id: x.t})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-" + x.y})
SET r.strength = x.s, r.control = "external", r.rationale = x.r;

UNWIND [
  {y: "2025-2026-8.8-pro-sfsu", sum: "The SFSU Total CSUBuy ICT Purchases tracker in the ATI database records 69 IT Request purchases that SF State completed in CSUBuy, the CSU purchasing system, from July 2025 to June 2026, out of 96 IT Requests submitted. The status for 2025-2026 is Defined because SF State's ICT purchases are counted in a tracker, but no CSUBuy report is on file to evidence the count."},
  {y: "2025-2026-8.9-pro-sfsu", sum: "The SFSU Total CSUBuy ICT Reviews tracker in the ATI database records 70 SF State requisitions that Mantasha Lakdawala approved in CSUBuy, the CSU purchasing system, from July 2025 to June 2026. The SFSU BuyIT (Reviews) tracker records 1,617 IT Review requests closed over the same months in BuyIT, SF State's own purchase approval system, including requests the accessibility team did not review. The status for 2025-2026 is Defined because SF State's ICT reviews are counted in trackers, but no CSUBuy or BuyIT report is on file to evidence the counts."},
  {y: "2025-2026-8.8-pro-ssu", sum: "The SSU Total CSUBuy ICT Purchases tracker in the ATI database records 205 IT Request purchases that Sonoma State completed in CSUBuy, the CSU purchasing system, from July 2025 to June 2026, out of 357 IT Requests submitted. Sonoma State reported in March 2026 that Procurement assigns two designated buyers to technology purchases and contracts. The status for 2025-2026 is Defined because Sonoma State's ICT purchases are counted in a tracker, but no CSUBuy report is on file to evidence the count."},
  {y: "2025-2026-8.9-pro-ssu", sum: "The SSU Total CSUBuy ICT Reviews tracker in the ATI database records 299 Sonoma State requisitions that Sara Marquez approved in CSUBuy, the CSU purchasing system, from July 2025 to June 2026, 287 for the campus and 12 for auxiliary units. CSUBuy does not record which approval step a reviewer completed, so the count can include approvals other than accessibility reviews. The status for 2025-2026 is Defined because Sonoma State's ICT reviews are counted in a tracker, but no CSUBuy report is on file to evidence the count."}
] AS c
MATCH (y:YearSuccessEvidence {year_identifier: c.y})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
SET y.admin_review_description = c.sum
MERGE (n:Note {name: "Status changed to Defined (" + c.y + ", 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined (Daniel Fontaine, 2026-11-30). The review trackers hold the 2025-2026 counts, but no CSUBuy or BuyIT report is on file to submit, so the entry is Defined, not Established."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);
