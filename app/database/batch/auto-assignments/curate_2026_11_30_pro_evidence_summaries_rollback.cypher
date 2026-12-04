// =====================================================================================
// curate_2026_11_30_pro_evidence_summaries_rollback.cypher
// Date: 2026-11-30
//
// WHY
// Restores admin_review_description on the 75 2025-2026 procurement entries to the
// values read before curate_2026_11_30_pro_evidence_summaries.cypher ran.
// =====================================================================================

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.1-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.10-pro-csueb"})
SET y.admin_review_description = "Vendors and campus members have a published route for help: the About ICT Purchases guidance, SFBRN Service Catalog routing for accessibility requests, and periodic Procurement training that points users to the ICT review request link. Established is accurate. Open plans move procurement guidance from the three campus sites to the SFBRN site and publish the accessible procurement guidance page.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.10-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.10-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.11-pro-csueb"})
SET y.admin_review_description = "Authority for the ICT procurement process is assigned: Jenifer Barnett (Senior Director, Procurement) on the campus side and Amanda McGowan (Deputy CIO, SFBRN) for accessibility review, documented in the About ICT Purchases guidance. Established is accurate.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.11-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.11-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.3-pro-csueb"})
SET y.admin_review_description = "Impact determination is a working, documented step: CSUEB reviewers run the campus VPAT Analysis (impact analysis) tool and attach the completed impact analysis to the P2P ticket so requesters see how the level was derived, following the SFBRN CSUBuy IT Accessibility Review Procedure and the About ICT Purchases guidance. Established is accurate. Risk to note: the impact tool was student-built, is unmaintained, and sits behind CSUEB NetID login, so Sonoma and SF State reviewers cannot use it; a ServiceNow rebuild has been requested.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.3-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.3-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.4-pro-csueb"})
SET y.admin_review_description = "The level of 508 evaluation required for a purchase or renewal is set through the SFBRN impact matrix as applied by reviewers, with the About ICT Purchases guidance for requesters. The official SFBRN Impact Matrix is still being formalized (open plan) along with a codified manual ACR review for products without a VPAT, which is why the status moved from Established to Defined this year. Path to Established: publish the matrix as a procedure document.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.4-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.4-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.5-pro-csueb"})
SET y.admin_review_description = "All IT-related procurements require a Section 508 review with an affirmative recommendation before Procurement starts any competitive or non-competitive bid process, documented on the About ICT Purchases guidance and operated through CSUBuy/P2P. The written SFBRN VPAT Review Procedure is still in draft, so the status moved from Established to Defined this year. Path to Established: finalize and publish the procedure.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.5-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.5-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.6-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.7-pro-csueb"})
SET y.admin_review_description = "Purchase card purchases are controlled by the CSUEB P-card Policy, which prohibits computers and software or subscription purchases on the card; exceptions require advance written approval from the Procurement Director or designee after a current ICT number is verified, and Accounts Payable audits submissions, with written warnings and loss of privileges for repeat violations. Established is accurate. The Pcard Purchase Process entry has no active documentation attached, and P-card administration is now centralized in SFBRN, so the policy is due for review.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.7-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.7-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.8-pro-csueb"})
SET y.admin_review_description = "Conformance claims are validated through two routes: the LTI Accessibility Review and Approval Gate (full strength), where the ATI Coordinator reviews vendor ACRs for every Canvas integration and at least twelve integrations were denied on accessibility grounds in the year to August 2026, and the SFBRN CSUBuy IT Accessibility Review Procedure for other ICT purchases, with Jonathan Hale entering the P2P questionnaire. Defined is accurate. Path to Established: the open plans to draft the official VPAT Review Procedure and codify manual ACR review for products without a VPAT.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.8-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.8-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.9-pro-csueb"})
SET y.admin_review_description = "Purchases made under systemwide or multi-campus agreements are evaluated through the same ICT review as campus-initiated purchases, and Canvas integrations arriving through such agreements still pass the LTI gate. No procedure specific to Master Enabling Agreements or shared adoptions is documented. Initiated is accurate. Path to Defined: the open plan to codify manual ACR review, with an MEA adoption step.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.9-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.9-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-2.2-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.1-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.2-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.3-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.4-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.6-pro-csueb"})
SET y.admin_review_description = "The TAAP (formerly EAP/EEAAP) process is documented in the SFBRN CSUBuy IT Accessibility Review Procedure and the SFBRN TAAP Authoring Process (both full strength, with procedure documents and templates on file); the older CSUEB Equal Access Plan form is retired. For Canvas tools the trigger runs through the ATI Coordinator's LTI review gate, with live cases this year. Established is accurate. Gap to address: Disability Services (Pamela Baird) has not been consulted on TAAPs under the new system, and the open plan to finalize the updated TAAP workflow should define that role.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.6-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.6-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.1-pro-csueb"})
SET y.admin_review_description = "Accessible procurement information is not part of new employee orientation, and no owner in Human Resources has been identified. Not Started is accurate.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.1-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.1-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.10-pro-csueb"})
SET y.admin_review_description = "ICT procurement awareness is maintained through periodic Procurement training and the About ICT Purchases guidance, reinforced operationally: a requisition without an ICT number is returned until one is obtained. There is no executive-sponsored communication campaign. Initiated is accurate.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.10-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.10-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.2-pro-csueb"})
SET y.admin_review_description = "Purchase requestors and administrative support staff learn the ICT review requirement through Procurement's P2P information webinars and the About ICT Purchases guidance. No accessibility-specific training process exists. Initiated is accurate.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.2-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.2-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.3-pro-csueb"})
SET y.admin_review_description = "No training process exists for technology support staff; IT staff who fulfill ICT requests received Level Access training in 2024-25 and attend ATI meetings on an ad hoc basis. Not Started is accurate as recorded; formalizing that practice would support Initiated next cycle.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.3-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.3-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.4-pro-csueb"})
SET y.admin_review_description = "Procurement staff are advised of ICT requirements, but there is no formal buyer training process. Not Started is accurate.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.4-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.4-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.5-pro-csueb"})
SET y.admin_review_description = "P-card holders complete required CSU Learn training before a card is issued and refresher training every two years, and the CSUEB P-card Policy explains the ICT requirements. The training does not specifically cover accessibility review, and the policy is due for review now that P-card administration is centralized in SFBRN. Initiated is accurate.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.5-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.5-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.6-pro-csueb"})
SET y.admin_review_description = "Ongoing professional development for staff with ATI procurement responsibilities is ad hoc: IT staff fulfilling ICT requests attend ATI meetings and received Level Access training, and the ATI Coordinator attends accessibility conferences. No PD plan or budget exists. Initiated is accurate.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.6-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.6-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.9-pro-csueb"})
SET y.admin_review_description = "Vendor collaboration happens case by case through the LTI Accessibility Review and Approval Gate, where the ATI Coordinator works through ACR gaps with vendors before a Canvas integration is approved or denied. Vendors frequently decline deeper collaboration, so results vary by vendor. Initiated is accurate. Path to Defined: the open plans to codify manual ACR review and publish the accessible procurement guidance.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.9-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.9-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.2-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.3-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.10-pro-csueb"})
SET y.admin_review_description = "Completed EEAAPs/TAAPs are tracked as a metric in the Evidence Graph (CSUEB Total SFBRN TAAPs; 9 reported at the March 2026 review). Established is accurate.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.10-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.10-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.8-pro-csueb"})
SET y.admin_review_description = "Total ICT purchases are tracked as a metric in the Evidence Graph (CSUEB Total CSUBuy ICT Purchases; approximately 700 reported at the March 2026 review). Established is accurate.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.8-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.8-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.9-pro-csueb"})
SET y.admin_review_description = "Total ICT reviews are tracked as a metric in the Evidence Graph (CSUEB Total CSUBuy ICT Reviews; 793 reported at the March 2026 review). Established is accurate.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.9-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.9-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.1-pro-csueb"})
SET y.admin_review_description = "Under the SFBRN network, plan review and approval runs through the documented Administrative Review Process rather than a campus ATI Steering Committee: evidence is prepared by the working groups, marked ready, and signed off by the campus executive approver (Gene Lim, Deputy Network CIO) in the Evidence Graph. Established is recorded on that basis. Carried notes from March 2026 say the campus plan review should be revisited once the network transition is entrenched.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.1-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.1-pro-ssu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.2-pro-csueb"})
SET y.admin_review_description = "The procurement working group's input to the annual plan runs through the SFBRN Administrative Review Process, with the SFBRN accessible procurement team (Amanda McGowan, Daniel Fontaine, Mantasha Lakdawala) coordinating implementation across the three campuses. Established is recorded on that basis. Carried notes from March 2026 say this should be revisited once the network transition is entrenched, and the open plan to assemble the campus ATI committee and support groups still applies.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.2-pro-sfsu"})
SET y.admin_review_description = null;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.2-pro-ssu"})
SET y.admin_review_description = null;
