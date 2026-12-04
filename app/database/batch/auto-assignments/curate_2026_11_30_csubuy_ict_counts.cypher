// =====================================================================================
// curate_2026_11_30_csubuy_ict_counts.cypher
// Date: 2026-11-30
//
// WHY
// Daniel Fontaine asked for the 2025-2026 CSUBuy counts on each campus tracker. The six
// Trackings and their placeholder Metrics already exist (one Tracking per campus per
// measure), so this file fills the Metrics and creates no new Tracking.
//
// SOURCE
// CSUBuy requisition search, read 2026-11-30 by Claude with Daniel Fontaine signed in.
// Filter "Submitted Date: Previous Fiscal Year", which is 2025-07-01 to 2026-06-30.
//
// 8.8 ICT PURCHASES
// Form Type = IT Request and Requisition Status = Completed, counted per business unit.
// single_value is the campus P2P unit. Auxiliary units (UCorp, Sonoma State Enterprises)
// are listed in value_dict and left out of the headline count.
//
// 8.9 ICT REVIEWS
// CSUBuy records who approved a requisition, not the workflow step they approved it at.
// The count is every 2025-2026 requisition approved by the named reviewers at the campus.
// It may include approvals at other steps, and at CSU East Bay the two approvers also
// prepare IT requisitions. The reviewers are the accessibility review group named in the
// September 2026 procurement meeting notes. Amanda McGowan approves requisitions in an
// IT review role, separate from the accessibility review, so her 73 Sonoma State
// approvals are left out of the count.
// Daniel Fontaine and Bradley Starkey-Owens approved no requisitions in the period.
//
// NOT DONE
// - SFSU BuyIT (Purchases) stays empty. BuyIT does not report purchases.
// - The 8.10 TAAP Metrics stay empty.
// =====================================================================================


// ---- 8.8 ICT purchases ----------------------------------------------------------------

MATCH (:Tracking {unique_id: "a5130b342c9d4984b1004414632fb303"})-[:has_metric]->(m:Metric {unique_id: "7a412062a50d4aa4b24f1c2eff0fb664"})
SET m.description = "CSU East Bay completed 144 IT Request purchases through CSUBuy in 2025-2026, out of 197 IT Requests submitted.",
    m.single_value = "144",
    m.value_schema = "csubuy-it-request-status/1",
    m.value_dict = '{"schema": "csubuy-it-request-status/1", "campus": "csueb", "academic_year": "2025-2026", "as_of": "2026-11-30", "source": "CSUBuy requisition search, Form Type IT Request, submitted 2025-07-01 to 2026-06-30", "business_unit": "EBXMP", "completed": 144, "submitted": 197, "auxiliary_units": {}}',
    m.measured_on = date("2026-11-30"),
    m.include_in_report = true;

MATCH (:Tracking {unique_id: "679149b8bfbf47728f00b95de2f36daf"})-[:has_metric]->(m:Metric {unique_id: "1cdddd1895e74557a53ad6493879d1a7"})
SET m.description = "SF State completed 69 IT Request purchases through CSUBuy in 2025-2026, out of 96 IT Requests submitted. The University Corporation completed 5 more.",
    m.single_value = "69",
    m.value_schema = "csubuy-it-request-status/1",
    m.value_dict = '{"schema": "csubuy-it-request-status/1", "campus": "sfsu", "academic_year": "2025-2026", "as_of": "2026-11-30", "source": "CSUBuy requisition search, Form Type IT Request, submitted 2025-07-01 to 2026-06-30", "business_unit": "SFXMP", "completed": 69, "submitted": 96, "auxiliary_units": {"SFXDN": {"completed": 5, "submitted": 7}}}',
    m.measured_on = date("2026-11-30"),
    m.include_in_report = true;

MATCH (:Tracking {unique_id: "b11a05337e804856a019300bdda85768"})-[:has_metric]->(m:Metric {unique_id: "161708ac127547a89a71d5a801f94c5d"})
SET m.description = "Sonoma State completed 205 IT Request purchases through CSUBuy in 2025-2026, out of 357 IT Requests submitted. Sonoma State Enterprises completed 4 more.",
    m.single_value = "205",
    m.value_schema = "csubuy-it-request-status/1",
    m.value_dict = '{"schema": "csubuy-it-request-status/1", "campus": "ssu", "academic_year": "2025-2026", "as_of": "2026-11-30", "source": "CSUBuy requisition search, Form Type IT Request, submitted 2025-07-01 to 2026-06-30", "business_unit": "SOXMP", "completed": 205, "submitted": 357, "auxiliary_units": {"SOXSE": {"completed": 4, "submitted": 7}}}',
    m.measured_on = date("2026-11-30"),
    m.include_in_report = true;


// ---- 8.9 ICT reviews ------------------------------------------------------------------

MATCH (:Tracking {unique_id: "a6e199d176fd46e2b6cb1df572cebd1a"})-[:has_metric]->(m:Metric {unique_id: "0eee723356fd4674816f09e74bf6dd5f"})
SET m.description = "Margaret Price and Jonathan Hale approved 249 CSU East Bay requisitions in CSUBuy in 2025-2026. CSUBuy does not record the approval step, so the count may include approvals other than accessibility reviews.",
    m.single_value = "249",
    m.value_schema = "csubuy-reviewer-approvals/1",
    m.value_dict = '{"schema": "csubuy-reviewer-approvals/1", "campus": "csueb", "academic_year": "2025-2026", "as_of": "2026-11-30", "source": "CSUBuy requisition search, Approved By, submitted 2025-07-01 to 2026-06-30", "reviewers_confirmed": true, "by_reviewer": {"Margaret Price": 159, "Jonathan Hale": 90}, "total": 249}',
    m.measured_on = date("2026-11-30"),
    m.include_in_report = true;

MATCH (:Tracking {unique_id: "833624f0ba7c448985909386418f000d"})-[:has_metric]->(m:Metric {unique_id: "0c5f7ffd2f9f441fbaac7f4ff35677a9"})
SET m.description = "Mantasha Lakdawala approved 70 SF State requisitions in CSUBuy in 2025-2026, 67 for the campus and 3 for the University Corporation. CSUBuy does not record the approval step, so the count may include approvals other than accessibility reviews.",
    m.single_value = "70",
    m.value_schema = "csubuy-reviewer-approvals/1",
    m.value_dict = '{"schema": "csubuy-reviewer-approvals/1", "campus": "sfsu", "academic_year": "2025-2026", "as_of": "2026-11-30", "source": "CSUBuy requisition search, Approved By, submitted 2025-07-01 to 2026-06-30", "reviewers_confirmed": true, "by_reviewer": {"Mantasha Lakdawala": 70, "Daniel Fontaine": 0}, "by_business_unit": {"SFXMP": 67, "SFXDN": 3}, "total": 70}',
    m.measured_on = date("2026-11-30"),
    m.include_in_report = true;

MATCH (:Tracking {unique_id: "128541d391c24db2b4146e6cf3af4e7a"})-[:has_metric]->(m:Metric {unique_id: "f91f9dc966b64b68b16b39b01f03dbef"})
SET m.description = "Sara Marquez approved 299 Sonoma State requisitions in CSUBuy in 2025-2026, 287 for the campus and 12 for auxiliary units. CSUBuy does not record the approval step, so the count may include approvals other than accessibility reviews.",
    m.single_value = "299",
    m.value_schema = "csubuy-reviewer-approvals/1",
    m.value_dict = '{"schema": "csubuy-reviewer-approvals/1", "campus": "ssu", "academic_year": "2025-2026", "as_of": "2026-11-30", "source": "CSUBuy requisition search, Approved By, submitted 2025-07-01 to 2026-06-30", "reviewers_confirmed": true, "by_reviewer": {"Sara Marquez": 299, "Bradley Starkey-Owens": 0}, "by_business_unit": {"SOXMP": 287, "SOXSE": 6, "SOXSI": 5, "SOXDN": 1}, "excluded": {"Amanda McGowan": {"approvals": 73, "reason": "IT review role, separate from the accessibility review"}}, "total": 299}',
    m.measured_on = date("2026-11-30"),
    m.include_in_report = true;
