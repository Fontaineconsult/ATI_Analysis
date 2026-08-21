// ============================================================================
// Ingest: 2026-08-20 — Documentation for Guidance node
//         "Public Guidance About Canvas Course Accessibility"
//         (Guidance, unique_id 5f4e7f0c4c2e479e94f6ebd21c57dcc0)
//
// Source: crawl of the SF State AT help center Canvas category
//         https://athelp.sfsu.edu/hc/en-us/categories/4849607361683-Canvas
//         Performed 2026-08-20 via the Zendesk Help Center API (the rendered
//         HTML returns HTTP 403 to fetchers; the API is open and authoritative).
//         All 75 articles across 12 sections enumerated; candidate article
//         BODIES were read before inclusion rather than matching on title.
//
// Why body-level verification: Zendesk full-text search stems "access", so a
//         query for "accessibility" returns 27 hits including pure noise
//         ("Favoriting a Canvas course", "Accessing your group's home page").
//         Title/search matching alone would have produced false positives.
//
// The target Guidance node had ZERO documentation before this ingest. Its own
//         description scopes it to public, faculty-facing, SELF-SERVICE
//         instructions about using built-in Canvas features/plugins to make
//         courses accessible — explicitly NOT internal services or procedures.
//         That scope drove every include/exclude below.
//
// INCLUDED (3), per the approved decision manifest (2026-08-20):
//   - "Scanning your course with UDOIT"          — Accessibility section
//   - "Fix accessibility issues with UFIXIT"     — Accessibility section
//     Both Webpage nodes ALREADY EXIST (attached to Process 'SFSU AT Canvas
//     Remediation'). REUSED, not duplicated: this ingest adds only the
//     is_documented_by edge from the Guidance node. A public self-service
//     article can legitimately document both the internal Process and the
//     public Guidance.
//   - "Add or generate captions in Canvas Studio" — Canvas Studio section
//     NEW Webpage node. Faculty-facing self-service captioning through a
//     Canvas plugin; body confirms instructor audience and a review step
//     ("they are not always 100% correct").
//
// EXCLUDED after reading the body (no accessibility content whatsoever):
//   - "Canvas Studio Overview", "Start of semester checklist",
//     "Getting Started with Canvas".
//
// EXCLUDED as out-of-scope judgment calls (user decision, 2026-08-20 — take
// the three clear articles only):
//   - "Guidelines for adopting publisher and other third party content":
//     carries real accessibility requirements (vendor accessibility policy,
//     captions/transcripts, VPAT / WCAG 2.1 AA, cites SF State ATI) and would
//     have fit 8.3-ins ("selecting, adopting"), but it governs third-party
//     ADOPTION rather than using Canvas features. Left unattached — a genuine
//     future candidate if a procurement/adoption implementation wants it.
//   - "Giving a student extra time or attempts for Quizzes": a DPRC
//     accommodation workflow ("a memo from the Disability Programs and
//     Resource Center"). Individual accommodation, not instructional-materials
//     accessibility; none of the five YSEs this node evidences cover it.
//
// REPORT VISIBILITY (user decision, 2026-08-20): new node created visible, and
//     the two pre-existing nodes are FLIPPED include_in_report false -> true.
//     Both are live, public, faculty-facing pages that were invisible to the
//     grader — the same exposure pattern flagged on 8.11-ins. This is a
//     deliberate, re-runnable SET.
//
// The Guidance node evidences these 2025-2026 SFSU YSEs (unchanged here):
//     4.3-ins, 6.5-ins, 7.3-ins, 7.5-ins, 8.3-ins.
//
// Idempotent: MERGE on Webpage.url (unique_index). unique_id follows the
//     neomodel UniqueIdProperty format — uuid4().hex, 32 chars, NO dashes —
//     hence replace(randomUUID(),'-',''). Re-running is safe.
// ============================================================================


// ---------------------------------------------------------------------------
// 1. NEW WEBPAGE — Canvas Studio captions
// ---------------------------------------------------------------------------

MERGE (w:Webpage {url:'https://athelp.sfsu.edu/hc/en-us/articles/18537685812627-Add-or-generate-captions-in-Canvas-Studio'})
  ON CREATE SET w.unique_id = replace(randomUUID(), '-', ''),
                w.name = 'Add or generate captions in Canvas Studio',
                w.description = 'SF State AT help center article for faculty: the two ways to caption a Canvas Studio video — requesting automatically generated captions and uploading a caption file (e.g. a .vtt exported from Zoom). Instructs faculty to review generated captions before publishing, noting they are not always accurate for domain-specific vocabulary, proper names, or other languages.',
                w.no_longer_exists = false,
                w.depreciated = false
  SET w.include_in_report = true;


// ---------------------------------------------------------------------------
// 2. REPORT VISIBILITY FIX — pre-existing Accessibility-section articles
//    Both were include_in_report = false, making live public evidence
//    invisible to the report/grader.
// ---------------------------------------------------------------------------

MATCH (w:Webpage)
WHERE w.url IN [
  'https://athelp.sfsu.edu/hc/en-us/articles/49898703826195-Scanning-your-course-with-UDOIT',
  'https://athelp.sfsu.edu/hc/en-us/articles/49899670439571-Fix-accessibility-issues-with-UFIXIT'
]
SET w.include_in_report = true;


// ---------------------------------------------------------------------------
// 3. ATTACH ALL THREE TO THE GUIDANCE NODE
//    MERGE on the edge so re-running does not duplicate relationships.
// ---------------------------------------------------------------------------

MATCH (g {unique_id:'5f4e7f0c4c2e479e94f6ebd21c57dcc0'})
MATCH (w:Webpage)
WHERE w.url IN [
  'https://athelp.sfsu.edu/hc/en-us/articles/49898703826195-Scanning-your-course-with-UDOIT',
  'https://athelp.sfsu.edu/hc/en-us/articles/49899670439571-Fix-accessibility-issues-with-UFIXIT',
  'https://athelp.sfsu.edu/hc/en-us/articles/18537685812627-Add-or-generate-captions-in-Canvas-Studio'
]
MERGE (g)-[:is_documented_by]->(w);
