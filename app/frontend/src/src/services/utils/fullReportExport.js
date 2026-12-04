// Plain-text export of the WHOLE View Reports page: every working group, goal and
// indicator the page lists, each indicator written out as its full single-indicator
// report (indicatorReportPlainText.js, which follows IndicatorReportView).
//
// It replaces the old /dashboard/report-overview page, which drew its text from the
// working-group evidence tree. That tree is not the payload the View report renders, so
// the old copy and the page disagreed. This export reads the same /report/goal payload
// the View report reads, so the copy shows what the page shows.
//
// Two pure steps, so both can be tested without a network:
//   reportOutline(data)          the page's tree, in the order the tables draw it
//   buildFullReportPlainText()   the text, from the outline and the fetched goal payloads
// The component (CopyFullReportButton) does the fetching between them.

import { WORKING_GROUP_LIST } from '../../styles/workingGroupIdentity';
import { buildIndicatorPlainText } from './indicatorReportPlainText';

const indicatorNumber = (compositeKey) =>
    parseInt(String(compositeKey || '').split('-')[0].split('.')[1] || 0, 10);

/**
 * The page's tree as an outline, in SuccessIndicatorReportTables' order: working groups
 * in canonical order, goals by number, indicators by indicator number.
 *
 * Give it the tree the tables receive (ReportMasterList's filteredData), and the outline
 * holds exactly the indicators on screen.
 *
 * @returns {Array<{name, code, slug, goals: Array<{number, name, text, keys: string[]}>}>}
 */
export function reportOutline(data) {
    if (!data) return [];
    return WORKING_GROUP_LIST
        .filter((w) => data[w.dataKey])
        .map((w) => {
            const goals = [...(data[w.dataKey].goals || [])]
                .sort((a, b) => (a.goal?.properties?.goal_number || 0) - (b.goal?.properties?.goal_number || 0))
                .map((g) => ({
                    number: g.goal?.properties?.goal_number,
                    name: g.goal?.properties?.name || '',
                    text: g.goal?.properties?.goal || '',
                    keys: (g.indicators || [])
                        .map((i) => i?.indicator?.properties?.composite_key)
                        .filter(Boolean)
                        .sort((a, b) => indicatorNumber(a) - indicatorNumber(b)),
                }))
                .filter((g) => g.number != null);
            return {
                name: data[w.dataKey].workingGroup || w.name,
                code: w.code,
                slug: w.slug,
                goals,
            };
        });
}

/** The DataContext report-cache key for one goal, shared with SingleReportMasterContainer. */
export const goalCacheKey = (code, goalNumber, year, campus) =>
    `${code}|${goalNumber}|${year}|${campus || ''}`;

/** Every goal the outline needs, once each. */
export const goalRequests = (outline) => outline.flatMap((wg) =>
    wg.goals.filter((g) => g.keys.length).map((g) => ({ code: wg.code, goalNumber: g.number })));

const RULE = '='.repeat(72);
const THIN = '-'.repeat(72);

/**
 * @param {object} args
 * @param {Array}  args.outline      reportOutline(...)
 * @param {(code:string, goalNumber:number) => (object|Error|null)} args.goalPayload
 *        the fetched /report/goal payload for a goal, an Error when its fetch failed, or
 *        null when it was not fetched
 * @param {string} args.campus       campus abbreviation
 * @param {string} [args.campusName]
 * @param {string} args.year
 * @param {string} [args.origin]     for absolute links
 * @param {string[]} [args.filterLabels]  the active filter chips, when the page is narrowed
 * @param {{shown:number,total:number}} [args.counts]
 * @param {string} [args.copiedOn]   YYYY-MM-DD; defaults to today
 * @returns {{ text: string, indicatorCount: number, missing: string[] }}
 */
export function buildFullReportPlainText({
    outline,
    goalPayload,
    campus,
    campusName,
    year,
    origin,
    filterLabels = [],
    counts,
    copiedOn,
}) {
    const L = [];
    const missing = [];
    let indicatorCount = 0;
    // Local date: toISOString is UTC, which reads as tomorrow on a Pacific evening.
    const now = new Date();
    const date = copiedOn || [
        now.getFullYear(),
        String(now.getMonth() + 1).padStart(2, '0'),
        String(now.getDate()).padStart(2, '0'),
    ].join('-');

    L.push('ATI SUCCESS INDICATORS REPORT');
    L.push([campusName || String(campus || '').toUpperCase(), year].filter(Boolean).join(' · '));
    L.push(`Copied ${date} from the View Reports page.`);
    if (filterLabels.length) {
        const of = counts ? `${counts.shown} of ${counts.total} indicators. ` : '';
        L.push(`Filtered: ${of}Active filters: ${filterLabels.join('; ')}`);
    }

    // Contents: what follows, so a reader can see the scope before scrolling.
    L.push('');
    L.push('CONTENTS');
    outline.forEach((wg) => {
        L.push(`  ${wg.name}`);
        wg.goals.forEach((g) => {
            L.push(`    Goal ${g.number}: ${g.name} (${g.keys.length} indicator${g.keys.length === 1 ? '' : 's'})`);
        });
    });

    outline.forEach((wg) => {
        L.push('', '', RULE, wg.name.toUpperCase(), RULE);
        if (!wg.goals.length) {
            L.push('', 'No goals available for this working group.');
            return;
        }
        wg.goals.forEach((g) => {
            L.push('', THIN, `GOAL ${g.number}: ${g.name}`);
            if (g.text) L.push(g.text);
            L.push(THIN);
            if (!g.keys.length) {
                L.push('', 'No indicators available for this goal.');
                return;
            }
            const payload = goalPayload(wg.code, g.number);
            g.keys.forEach((key) => {
                L.push('');
                if (payload instanceof Error || !payload) {
                    missing.push(key);
                    L.push(`${key}: the report could not be loaded${payload instanceof Error ? ` (${payload.message})` : ''}.`);
                    return;
                }
                const report = payload.indicators?.[key];
                if (!report) {
                    missing.push(key);
                    L.push(`${key}: no report data for ${year}${campus ? ` at ${campus}` : ''}.`);
                    return;
                }
                L.push(buildIndicatorPlainText(report, { origin }));
                L.push('', '. . .');
                indicatorCount += 1;
            });
        });
    });

    L.push('', `End of report. ${indicatorCount} indicator report${indicatorCount === 1 ? '' : 's'}.`
        + (missing.length ? ` ${missing.length} could not be loaded: ${missing.join(', ')}.` : ''));

    return { text: L.join('\n'), indicatorCount, missing };
}

export default buildFullReportPlainText;
