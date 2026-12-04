// SF State 2025-2026 President's Summary Report: the Pope Tech plan for the new website.
// Decision by Daniel Fontaine on 2026-12-03: Pope Tech is not yet configured for the new
// SF State website, the work needs a plan, and the report raises it.
// The plan already exists ("Prepare Popetech for new SFSU Website", In Progress), so this
// file updates it instead of adding a second one.
// Twin of update_plan (queries/committees/update.py). Name, description and the campus-plan
// flag change. The status stays In Progress, so update_plan would write no side effect.
// The plan also gains a furthers_yse link to 1.4-web, the indicator on scanning the sites.
//
// Sources: the web editor training meeting of 2026-10-01 (the staging scan failed and the
// new URL structure requires reconfiguration), the web working group check-in of 2026-11-24
// (the site has launched), and the plan's note "PopeTech Can't get through auth".
MATCH (p:Plan {unique_id: "9f79b21f9f7e47de9227269996ce2a77"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.4-web-sfsu"})
SET p.name = "SFSU: Configure Pope Tech for the new SF State website",
    p.is_campus_plan = true,
    p.description = "Configure Pope Tech to scan the new SF State website, which launched in November 2026. Pope Tech could not scan the site before launch because the scanner could not pass the site's sign-in, and no scan of the new site is on record. SFBRN will rebuild the scan groups for the new URL structure, assign each group to match the site's permission tiers and record a first scan of the homepage. Done when scheduled scans run against the live site, each scan group has a named owner and the first results are recorded as a Metric."
MERGE (p)-[:furthers_yse]->(y);
