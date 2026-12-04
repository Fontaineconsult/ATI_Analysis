// =====================================================================================
// curate_2026_11_30_sfsu_old_procurement_retire.cypher
// Date: 2026-11-30
//
// WHY
// Daniel Fontaine decided on the final 2025-2026 procurement pass that only BuyIT items
// still hold for SF State, and that older SF State procurement processes and websites are
// to be marked gone or retired.
//
// PAGES
// On 2026-11-30 every access.sfsu.edu/ati/procurement page redirected to the DPRC home
// page, and both its.sfsu.edu pages redirected to the ITS home page. None of the original
// content is served any more. Each Webpage gets no_longer_exists = true. Saved raw_text
// stays as the record of what the pages said.
//
// GUIDANCE
// Four SF State Guidance implementations rest only on those pages and are retired, in the
// shape retire_implementation writes (retired, retired_date, retired_note). Their
// 2026-2027 is_evidence_for links are removed, as was done for the retired SF State
// processes earlier today. Their links for 2025-2026 and earlier stay as history;
// yse_maturity_evidence flags them as retired.
//
// NOT DONE
// - "Public TAR (BuyIT) Guidance" stays retired. Its BuyIT page redirects away, so it does
//   not support a BuyIT item. BuyIT itself holds through the BuyIT trackers and the P-card
//   handbooks.
// =====================================================================================

MATCH (w:Webpage)
WHERE w.unique_id IN ["126f6a9387a642d981307b66441f5839", "1a09e9eb2a7e4527b4212f6dfe387cdd",
                      "ae15bab420074b4987fd3c686ff3a182", "4375a8dc719e4fb5be9ab65c820abc07",
                      "abfe6a0d-e471-4fb2-8974-94f9413db043", "28885ee721034bad9e5000af99f7b137",
                      "86ad1195-06d9-4f73-939b-c9fac76fb729", "6eac301db20b40978a7ecf32100e45ca"]
SET w.no_longer_exists = true;

MATCH (i:Guidance)
WHERE i.unique_id IN ["10d0c173f6704f13bb8ff2e681ceaa28", "7157070a662043719724cdeb863b7fa9",
                      "5c557e1a-33dd-4f91-8e4f-bc723f7b1691", "80c8fd68-5181-4dd7-acd3-f295037856e4"]
SET i.retired = true,
    i.retired_date = date("2026-11-30"),
    i.retired_note = "Retired 2026-11-30. The SF State procurement pages this guidance rested on now redirect to the DPRC or ITS home page. SF State procurement review runs through BuyIT and SFBRN.";

MATCH (i:Guidance)-[r:is_evidence_for]->(y:YearSuccessEvidence)
WHERE i.unique_id IN ["10d0c173f6704f13bb8ff2e681ceaa28", "7157070a662043719724cdeb863b7fa9",
                      "5c557e1a-33dd-4f91-8e4f-bc723f7b1691", "80c8fd68-5181-4dd7-acd3-f295037856e4"]
  AND y.year_identifier STARTS WITH "2026-2027-"
DELETE r;
