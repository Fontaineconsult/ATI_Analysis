// curate_2026_11_25_web_1_2_evidence_review.cypher
// Date: 2026-11-25
// Runs AFTER curate_2026_11_25_web_1_2_reinstate_2025_2026.cypher, which creates the two YSEs.
// Rollback: rollback_2026_11_25_web_1_2_evidence_review.cypher
//
// WHY
// 1.2-web reads "Develop a process to inventory for all websites, applications (web or mobile)
// affiliated with the university, including those developed by contract vendors." The object is
// an inventory process. The companion bar asks for an office that keeps the inventory, budget for
// keeping the inventory, a procedure that makes departments and vendors register new sites and
// applications before launch, and a shared inventory that someone keeps current.
// While 1.2-web had no 2025-2026 YSE at SSU or CSUEB, inventory evidence landed on 1.4-web.
// This pass attaches that evidence to 1.2-web as well and leaves the 1.4-web links in place,
// because the 1.4-web summaries cite the missing application registry as an audit-scope gap.
//
// SEARCHES RUN (implementation-rectify, YSE mode)
//   1. Peer: SFSU wires only "SF State Web Accessibility Process", which is retired. No usable peer.
//   2. Siblings under Web Goal 1: Pope Tech services and Trackings on 1.4-web, routing on 1.19-web.
//   3. Subject: inventory, registry, website, application, domain, vendor, catalog, launch,
//      Pope Tech, Siteimprove, plus a Source Text and Note/Minutes search on inventory terms.
//   4. Orphans: none on the subject.
//   External read (ptq, read-only, 2026-11-25): Pope Tech lists 180 Sonoma State sites (178 hosts,
//   8 off sonoma.edu) and 287 CSU East Bay sites (all on csueastbay.edu).
//
// SECTIONS
//   1. Evidence links (2), rated 2 Partial on the user's decision: the Pope Tech site list
//      answers the Output element for public websites, though it holds no applications.
//   2. Inventory Recommendations and Notes attached to the 1.2-web YSEs (SSU, CSUEB).
//   3. OPTIONAL. The SF State inventory Recommendation and gap Note on 2025-2026-1.2-web-sfsu.
//      Delete this section if SFSU stays out of scope.
//   4. Status Not Started -> Initiated (SSU, CSUEB).
//   5. Evidence Summaries (admin_review_description). PUBLIC text, writing-style.md applies.
//
// REJECTED CANDIDATES
//   - SSU / CSUEB Pope Tech Scan Metrics (Tracking). They hold scan counts per date, not a site list.
//   - Pre-Release Pope Tech Scan (SFBRN Web, Sonoma State). It tests a build before release and
//     registers nothing.
//   - SFBRN Service Catalog Routing for Accessibility. It routes tickets.
//   - Siteimprove Training and Site Improve Work Divide. Sonoma State replaced Siteimprove in 2025-2026.
//   - Note "New websites are added to Siteimprove" (2.1-web-ssu, March 2026). It describes the tool
//     SSU dropped in 2025-2026, so it is left off the 2025-2026 1.2-web YSE.
//
// NOT DONE, AND WHY
//   - No new implementation for CSUEB's Cascade site list and vendor-site spreadsheet. The only
//     record is two campus-entered Notes. The Google Sheet linked in a third Note was not opened.
//   - CSUEB records disagree. A March 2026 note reports a drafted application list, and Ian Carlson
//     said in November 2026 that no registry exists. The user chose Ian Carlson's account.
//   - No satisfies claims. Neither Pope Tech list meets a bar requirement in full.
//   - accountable_community is untouched.

// ---------------------------------------------------------------- 1 evidence links
UNWIND [
  {impl: "377dacb9fef54ee79f4d3f23892705c1", y: "2025-2026-1.2-web-ssu", s: 2, c: "external",
   r: "SFBRN keeps Sonoma State's websites in Pope Tech as scan targets. On 2026-11-25 the Pope Tech account listed 180 Sonoma State sites, eight of them on outside domains such as sonomastatestar.com and ssualumni.org. The list covers public websites only and holds no web or mobile applications. No procedure requires a department or vendor to add a new site to the list."},
  {impl: "56c7610ae5c14becb4bcac7969ea1f3d", y: "2025-2026-1.2-web-csueb", s: 2, c: "internal",
   r: "CSU East Bay's Pope Tech account lists the campus websites as scan targets, one site group per office or program. On 2026-11-25 the account listed 287 sites, all on csueastbay.edu. The list holds no vendor-hosted sites and no web or mobile applications. No procedure requires a department or vendor to add a new site to the list."}
] AS l
MATCH (i:Service {unique_id: l.impl})
MATCH (y:YearSuccessEvidence {year_identifier: l.y})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = l.s, e.control = l.c, e.rationale = l.r;

// ---------------------------------------------------------------- 2 recommendations and notes (SSU, CSUEB)
UNWIND [
  {y: "2025-2026-1.2-web-ssu",   rec: "c532022b9b224d118d2840cfa130be8c",
   notes: ["c23a5ccd70354c71947403cee37a4487"]},
  {y: "2025-2026-1.2-web-csueb", rec: "2271d7bf501d4bab87f61b999198b52e",
   notes: ["c23a5ccd70354c71947403cee37a4487", "7cb1c49868254005a239f5c54d8f522b",
           "f2d61e4ec4b64f67abe44609eb1fd9ee", "bcb300158bbe4ca98414cd32fd4379f6"]}
] AS a
MATCH (y:YearSuccessEvidence {year_identifier: a.y})
MATCH (r:Recommendation {unique_id: a.rec})
MERGE (y)-[:has_recommendation]->(r)
WITH y, a
UNWIND a.notes AS nid
MATCH (n:Note {unique_id: nid})
MERGE (y)-[:has_note]->(n);

// ---------------------------------------------------------------- 3 OPTIONAL: SF State
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.2-web-sfsu"})
MATCH (r:Recommendation {unique_id: "3e62670fb81b42108747af0e61705805"})
MATCH (n:Note {unique_id: "c23a5ccd70354c71947403cee37a4487"})
MERGE (y)-[:has_recommendation]->(r)
MERGE (y)-[:has_note]->(n);

// ---------------------------------------------------------------- 4 status
UNWIND ["2025-2026-1.2-web-ssu", "2025-2026-1.2-web-csueb"] AS yid
MATCH (y:YearSuccessEvidence {year_identifier: yid})-[old:status_is]->(:StatusLevel {status_level: "Not Started"})
MATCH (new:StatusLevel {status_level: "Initiated"})
DELETE old
MERGE (y)-[:status_is]->(new);

// ---------------------------------------------------------------- 5 evidence summaries (PUBLIC)
// Mirrors update_admin_reviewer_description: a plain SET, no side effects.
UNWIND [
  {y: "2025-2026-1.2-web-ssu", d: "SFBRN keeps a list of Sonoma State websites in Pope Tech, the scanning service that replaced Siteimprove in 2025-2026. The list holds 180 sites, among them eight on outside domains such as sonomastatestar.com and ssualumni.org. No registry lists the web applications the campus websites serve. The status for 2025-2026 is Initiated because Pope Tech holds a list of public websites, but no procedure requires departments or vendors to register a new site or application."},
  {y: "2025-2026-1.2-web-csueb", d: "CSU East Bay Web Services lists the csueastbay.edu sites in Cascade and keeps a spreadsheet of external and vendor sites. Pope Tech lists 287 CSU East Bay sites, all on the campus domain. No registry lists the web applications the campus websites serve. The status for 2025-2026 is Initiated because Web Services keeps lists of campus and vendor sites, but no procedure requires departments or vendors to register a new site or application."}
] AS s
MATCH (y:YearSuccessEvidence {year_identifier: s.y})
SET y.admin_review_description = s.d;
