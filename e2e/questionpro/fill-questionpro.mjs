// Fill an ATI annual report survey in QuestionPro from the graph, one page at a time.
//
// The script opens the survey link in a visible Chromium window. On each page it reads the
// success indicator, fetches that indicator's report from the ATI data API, selects the
// recorded status and pastes the text the app's "Copy report" button produces
// (buildIndicatorPlainText). It then HOLDS: it never clicks Next, Save or Submit. The person
// at the keyboard reviews the page and clicks Next, and the script fills the page that loads.
//
// Usage (from e2e/):
//   node questionpro/fill-questionpro.mjs --url "<survey link>" --campus sfsu --wg web --year 2025-2026
//   node questionpro/fill-questionpro.mjs --dry-run 1.1 --campus sfsu --wg web --year 2025-2026
// Options:
//   --api     data API base (default http://127.0.0.1:5000/ati/data-api/v1, the local Flask)
//   --auto    click Next after each clean page; hold on anything else; never click Submit
//   --origin  origin for links inside the copied text (default https://dprc-server.ad.sfsu.edu)
//   --contributors  JSON file of up to five [{first, last, title, email}] for the Contributors
//             page. The script fills the rows and holds there for review.
import { register } from 'node:module';
import { pathToFileURL } from 'node:url';
import path from 'node:path';

register(pathToFileURL(path.join(import.meta.dirname, 'frontend-hooks.mjs')).href);

const args = Object.fromEntries(process.argv.slice(2).reduce((acc, a, i, all) => {
    if (a.startsWith('--')) acc.push([a.slice(2), all[i + 1] && !all[i + 1].startsWith('--') ? all[i + 1] : true]);
    return acc;
}, []));
const API = args.api || 'http://127.0.0.1:5000/ati/data-api/v1';
const ORIGIN = args.origin || 'https://dprc-server.ad.sfsu.edu';
const { campus, wg, year } = args;
if (!campus || !wg || !year) {
    console.error('Need --campus, --wg and --year.');
    process.exit(2);
}

const builderPath = path.join(import.meta.dirname, '..', '..', 'app', 'frontend', 'src', 'src', 'services', 'utils', 'indicatorReportPlainText.js');
const { buildIndicatorPlainText } = await import(pathToFileURL(builderPath).href);

const norm = (s) => String(s || '').replace(/\s+/g, ' ').trim().replace(/[.\s]+$/, '').toLowerCase();
const cache = new Map();

async function reportFor(number) {
    const key = `${number}-${wg}`;
    if (!cache.has(key)) {
        const url = `${API}/report/indicator?composite_key=${encodeURIComponent(key)}&year=${encodeURIComponent(year)}&campus=${encodeURIComponent(campus)}`;
        const res = await fetch(url);
        if (!res.ok) throw new Error(`${key}: data API returned ${res.status}`);
        const body = await res.json();
        const report = body.data;
        cache.set(key, {
            key,
            report,
            status: report?.status?.status_level || 'Not Started',
            text: buildIndicatorPlainText(report, { origin: ORIGIN }),
        });
    }
    return cache.get(key);
}

// ---------------------------------------------------------------- dry run: print one text
if (args['dry-run']) {
    const r = await reportFor(String(args['dry-run']));
    console.log(`${r.key} ${campus} ${year}: status ${r.status}, ${r.text.length} characters\n`);
    console.log(r.text);
    process.exit(0);
}

// ---------------------------------------------------------------- live: hold each page
if (!args.url) {
    console.error('Need --url for a live run.');
    process.exit(2);
}
const { chromium } = await import('@playwright/test');
const browser = await chromium.launch({ headless: false });
const page = await (await browser.newContext({ viewport: null })).newPage();
await page.goto(String(args.url));

const UPLOAD_LEVELS = new Set(['Established', 'Managed', 'Optimizing']);
let lastQuestion = null;
let finished = false; // set once Final Comments or the accuracy page appears
let lastClean = false; // set only when a page filled with nothing left for a person to fix
const AUTO = Boolean(args.auto);

async function fillCurrentPage() {
    const span = page.locator('span.question-text-span[id^="question_"]').first();
    if (!(await span.count())) {
        const btns = (await page.locator('button, input[type=submit]').allInnerTexts()).map((t) => t.trim()).filter(Boolean);
        // A goal introduction ("Goal 2: ...") has no fields at all. That is the only page
        // without an indicator that auto mode may pass.
        const fields = await page.locator('input:not([type=hidden]), textarea, select').count();
        const intro = (await page.locator('.survey-question-wrapper').allInnerTexts()).join(' ').trim();
        if (/Final Comments|Accuracy of Report Data/i.test(intro)) finished = true;
        if (fields === 0 && /^Goal \d+:/.test(intro)) {
            lastClean = true;
            console.log(`\n[goal introduction, no fields] ${intro.split('\n')[0].slice(0, 100)}`);
            if (AUTO) console.log('  Clean. Clicking Next.');
            return null;
        }
        const dump = path.join(process.env.TEMP || '.', `questionpro-page-noindicator-${Date.now()}.html`);
        const { writeFile } = await import('node:fs/promises');
        await writeFile(dump, await page.content(), 'utf-8');
        console.log(`\n[no indicator on this page] buttons: ${btns.join(' | ') || 'none'}. Waiting for you. Page saved to ${dump}`);
        return null;
    }
    const qid = (await span.getAttribute('id')).replace('question_', '');
    const shown = (await span.innerText()).trim();
    const m = shown.match(/^(\d+\.\d+)\s+([\s\S]*)$/);
    if (!m && /^Row \d+$/.test(shown)) return fillContributors(qid);
    if (!m) {
        const dump = path.join(process.env.TEMP || '.', `questionpro-page-other-${Date.now()}.html`);
        const { writeFile } = await import('node:fs/promises');
        await writeFile(dump, await page.content(), 'utf-8');
        console.log(`\n[cannot read an indicator number] "${shown.slice(0, 80)}". Not filled. Page saved to ${dump}`);
        return qid;
    }
    const [, number, siText] = m;
    // Once the closing pages have been reached, an indicator page coming back means the
    // survey restarted after Submit. Fill nothing on a fresh copy.
    if (finished) {
        console.log(`\n[${number}] shown again after the closing pages. The survey has probably restarted. Nothing filled.`);
        return qid;
    }
    let r;
    try {
        r = await reportFor(number);
    } catch (e) {
        console.log(`\n[${number}] ${e.message}. Not filled.`);
        return qid;
    }
    const graphText = r.report?.indicator?.success_indicator;
    const textMatches = norm(graphText) === norm(siText);

    // Status radio: the accessible name is "<Level> response for <number> <indicator text>".
    // Page type B: "status selected last year" plus "Do you want to update the status for
    // this year?" Select last year's level from the graph and answer Yes. No text goes on
    // this page.
    const sectionText = await page.locator(`#QuestionSection_${qid}`).innerText().catch(() => '');
    if (/status selected last year/i.test(sectionText)) {
        const prev = r.report?.status?.previous_status_level;
        console.log(`\n=== ${r.key} ${campus.toUpperCase()} ${year} (last-year page) ===`);
        console.log(`  Indicator text matches graph: ${textMatches ? 'yes' : `NO\n    form:  ${siText}\n    graph: ${graphText}`}`);
        if (!prev) {
            console.log('  The graph holds no previous-year status. Nothing selected. Answer this page by hand.');
            return qid;
        }
        const prevRadio = page.locator(`input[name="u_${qid}"][aria-label^="${prev} response for "]`);
        if ((await prevRadio.count()) !== 1) {
            console.log(`  No single "${prev}" option for last year. Nothing selected.`);
            return qid;
        }
        await page.locator(`label[for="${await prevRadio.getAttribute('id')}"]`).click();
        // Every indicator gets this year's status and text, so the answer is always Yes,
        // even when the level is unchanged (user decision, 2026-11-25).
        const upd = page.locator('.survey-question-wrapper', { hasText: 'update the status for this year' });
        const answer = 'Yes';
        const choice = upd.locator('label.control-selection', { hasText: new RegExp(`^\\s*${answer}\\s*$`) });
        let answered = false;
        if ((await choice.count()) === 1) {
            await choice.click();
            answered = true;
        }
        console.log(`  Last year selected: ${prev}`);
        console.log(`  This year in the graph: ${r.status}`);
        console.log(`  Update this year? ${answered ? answer : `NOT answered (could not find a single "${answer}" option)`}`);
        lastClean = answered;
        console.log(AUTO && answered ? '  Clean. Clicking Next.' : '  Review the page, then click Next yourself.');
        return qid;
    }

    // Match on the level name alone: the indicator wording inside the label varies by page.
    const radio = page.locator(`input[name="u_${qid}"][aria-label^="${r.status} response for "]`);
    if ((await radio.count()) !== 1) {
        const labels = await page.locator(`input[name="u_${qid}"]`).evaluateAll((els) => els.map((e) => e.getAttribute('aria-label')));
        console.log(`\n[${r.key}] no single "${r.status}" option on this page. Not filled. Options seen:\n    ${labels.join('\n    ') || 'none'}`);
        return qid;
    }
    const before = await page.locator(`input[name="u_${qid}"]:checked`).getAttribute('aria-label').catch(() => null);
    await page.locator(`label[for="${await radio.getAttribute('id')}"]`).click();

    let filled = 'no explain box';
    if (!UPLOAD_LEVELS.has(r.status)) {
        // The explain box tied to the option usually opens; on some pages it is another box
        // in the same question. Take whichever explain box in this question is visible.
        const own = page.locator(`textarea[name="de_${qid}_${await radio.getAttribute('value')}"]`);
        const anyVisible = page.locator(`textarea[name^="de_${qid}_"]:visible`);
        let box = null;
        for (let i = 0; i < 20 && !box; i += 1) {
            if (await own.isVisible().catch(() => false)) box = own;
            else if ((await anyVisible.count()) === 1) box = anyVisible.first();
            else await page.waitForTimeout(250);
        }
        if (!box) {
            const seen = await page.locator('textarea').evaluateAll((els) => els.map((e) => `${e.name} ${e.offsetParent ? 'visible' : 'hidden'}`));
            const dump = path.join(process.env.TEMP || '.', `questionpro-page-${r.key}.html`);
            const { writeFile } = await import('node:fs/promises');
            await writeFile(dump, await page.content(), 'utf-8');
            console.log(`\n=== ${r.key} ===\n  Status selected: ${r.status}, but no explain box opened. Text NOT pasted.\n  Text boxes on the page:\n    ${seen.join('\n    ') || 'none'}\n  Page saved to ${dump}`);
            return qid;
        }
        const prior = await box.inputValue();
        // Clear first, then fill, then compare the whole value. On 2026-11-30 the 9.1
        // CSUEB box ended up holding 4,220 characters for a 2,971-character text, so a
        // length check alone is not enough: any difference holds the page.
        await box.fill('');
        await box.fill(r.text);
        let stored = await box.inputValue();
        if (stored.replace(/\r\n/g, '\n') !== r.text) {
            await box.fill('');
            await box.fill(r.text);
            stored = await box.inputValue();
        }
        const same = stored.replace(/\r\n/g, '\n') === r.text;
        filled = `${stored.length}/${r.text.length} characters`
            + (same ? '' : (stored.length < r.text.length ? '  ** TRUNCATED **' : '  ** TEXT MISMATCH **'))
            + (prior && prior !== r.text ? '  (replaced earlier text)' : '');
    }
    console.log(`\n=== ${r.key} ${campus.toUpperCase()} ${year} ===`);
    console.log(`  Indicator text matches graph: ${textMatches ? 'yes' : `NO\n    form:  ${siText}\n    graph: ${graphText}`}`);
    console.log(`  Status selected: ${r.status}${before ? `  (was already: ${before.split(' response')[0]})` : ''}`);
    console.log(`  Explain box: ${filled}`);
    if (UPLOAD_LEVELS.has(r.status)) console.log('  ** Status needs an upload. Attach the evidence by hand before Next. **');
    lastClean = !UPLOAD_LEVELS.has(r.status) && !filled.includes('TRUNCATED') && !filled.includes('MISMATCH');
    console.log(AUTO && lastClean ? '  Clean. Clicking Next.' : '  Review the page, then click Next yourself.');
    return qid;
}

// Contributors page: five rows of First Name, Last Name, Title and Email text boxes, each
// labelled "<Field> response for Row <n>". Fills from --contributors and holds for review.
async function fillContributors(qid) {
    console.log('\n=== Contributors ===');
    if (!args.contributors) {
        console.log('  No --contributors file given. Type the names yourself.');
        return qid;
    }
    const { readFile } = await import('node:fs/promises');
    const people = JSON.parse(await readFile(String(args.contributors), 'utf-8')).slice(0, 5);
    const fields = [['first', 'First Name'], ['last', 'Last Name'], ['title', 'Title'], ['email', 'Email']];
    for (const [i, p] of people.entries()) {
        for (const [key, label] of fields) {
            const box = page.locator(`input[aria-label="${label} response for Row ${i + 1}"]`);
            if ((await box.count()) !== 1) {
                console.log(`  Row ${i + 1}: no single "${label}" box. Stopped filling.`);
                return qid;
            }
            await box.fill(String(p[key] ?? ''));
        }
        console.log(`  Row ${i + 1}: ${p.first} ${p.last}, ${p.title}, ${p.email}`);
    }
    console.log('  Review the names, then click Next yourself.');
    return qid; // lastClean stays false, so auto mode holds here
}

page.on('dialog', (d) => console.log(`[dialog shown, left for you] ${d.message()}`));

// Next is clicked only on request: the person clicks it, or asks for it and the agent
// creates the trigger file below. The script never decides to advance on its own.
const { existsSync, unlinkSync } = await import('node:fs');
const NEXT_FLAG = path.join(process.env.TEMP || '.', 'questionpro-next');
if (existsSync(NEXT_FLAG)) unlinkSync(NEXT_FLAG);
// Refill on request: the graph changed while a page was open (a status regraded mid-run),
// so the agent creates this file and the script fills the current page again from a fresh
// API read.
const REFILL_FLAG = path.join(process.env.TEMP || '.', 'questionpro-refill');
if (existsSync(REFILL_FLAG)) unlinkSync(REFILL_FLAG);

for (;;) {
    try {
        if (existsSync(REFILL_FLAG)) {
            unlinkSync(REFILL_FLAG);
            cache.clear();
            lastQuestion = null;
            console.log('\n[Refill requested. Reading the graph again for this page.]');
        }
        if (existsSync(NEXT_FLAG)) {
            unlinkSync(NEXT_FLAG);
            const next = page.getByRole('button', { name: /^\s*Next\s*$/ });
            if ((await next.count()) === 1) {
                console.log('\n[Next clicked on request]');
                await next.click();
            } else {
                console.log('\n[Next requested, but no single Next button on this page. Nothing clicked.]');
            }
        }
        await page.waitForLoadState('domcontentloaded');
        await page.waitForTimeout(800);
        const span = page.locator('span.question-text-span[id^="question_"]').first();
        const current = (await span.count()) ? await span.getAttribute('id') : `nopage:${page.url()}`;
        if (current !== lastQuestion) {
            lastQuestion = current;
            lastClean = false;
            await fillCurrentPage();
            // --auto advances only past a clean page, and only through a button named Next.
            // A final Submit is never clicked.
            if (AUTO && lastClean) {
                await page.waitForTimeout(1500);
                const next = page.getByRole('button', { name: /^\s*Next\s*$/ });
                if ((await next.count()) === 1) await next.click();
                else console.log('  No single Next button. Holding for you.');
            } else if (AUTO) {
                console.log('  ** HOLDING. Fix this page, click Next yourself, and auto mode carries on. **');
            }
        }
        await page.waitForTimeout(1000);
    } catch (e) {
        if (page.isClosed()) break;
        console.log(`[error] ${e.message.split('\n')[0]}`);
        await page.waitForTimeout(1500);
    }
}
await browser.close().catch(() => {});
console.log('Browser closed.');
