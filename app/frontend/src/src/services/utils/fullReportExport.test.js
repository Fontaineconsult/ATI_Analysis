/**
 * The whole-page plain-text export (fullReportExport) and the single-indicator plain text
 * it is built from (indicatorReportPlainText). Pure: no network, no React.
 */
import {
    buildFullReportPlainText,
    goalCacheKey,
    goalRequests,
    reportOutline,
} from './fullReportExport';
import { buildIndicatorPlainText } from './indicatorReportPlainText';

const ORIGIN = 'https://ati.example';

const report = (key, extra = {}) => ({
    indicator: {
        composite_key: key, goal_number: Number(key.split('.')[0]), goal_name: 'Accessible web presence',
        success_indicator: `Indicator ${key} text.`, working_group: 'Web',
    },
    year: '2025-2026',
    campus: { abbreviation: 'sfsu', name: 'San Francisco State University' },
    status: { status_level: 'Defined', previous_status_level: 'Initiated' },
    yse: {
        administrative_review_complete: false,
        admin_review_description: 'The campus audits its top pages.\nA second paragraph.',
    },
    people: { implementers: [] },
    implementations: [],
    ...extra,
});

// The working-group tree as DataContext holds it, deliberately out of order.
const TREE = {
    web: {
        workingGroup: 'Web',
        goals: [
            { goal: { properties: { goal_number: 2, name: 'Second goal', goal: 'Goal two text.' } },
              indicators: [{ indicator: { properties: { composite_key: '2.1-web' } } }] },
            { goal: { properties: { goal_number: 1, name: 'First goal', goal: 'Goal one text.' } },
              indicators: [
                  { indicator: { properties: { composite_key: '1.10-web' } } },
                  { indicator: { properties: { composite_key: '1.2-web' } } },
              ] },
        ],
    },
};

describe('reportOutline', () => {
    const outline = reportOutline(TREE);

    it('orders goals by number and indicators by indicator number, as the tables do', () => {
        expect(outline).toHaveLength(1);
        expect(outline[0].code).toBe('web');
        expect(outline[0].goals.map((g) => g.number)).toEqual([1, 2]);
        expect(outline[0].goals[0].keys).toEqual(['1.2-web', '1.10-web']);
    });

    it('lists each goal to fetch once', () => {
        expect(goalRequests(outline)).toEqual([
            { code: 'web', goalNumber: 1 },
            { code: 'web', goalNumber: 2 },
        ]);
    });

    it('returns nothing for a missing tree', () => {
        expect(reportOutline(null)).toEqual([]);
    });
});

describe('goalCacheKey', () => {
    it('matches the key SingleReportMasterContainer caches under', () => {
        expect(goalCacheKey('web', 1, '2025-2026', 'sfsu')).toBe('web|1|2025-2026|sfsu');
    });
});

describe('buildFullReportPlainText', () => {
    const payloads = {
        'web|1': { indicators: { '1.2-web': report('1.2-web'), '1.10-web': report('1.10-web') } },
        'web|2': new Error('Request failed with status code 500'),
    };
    const { text, indicatorCount, missing } = buildFullReportPlainText({
        outline: reportOutline(TREE),
        goalPayload: (code, n) => payloads[`${code}|${n}`] ?? null,
        campus: 'sfsu',
        campusName: 'San Francisco State University',
        year: '2025-2026',
        origin: ORIGIN,
        copiedOn: '2026-11-19',
    });

    it('opens with the campus, the year and a contents list', () => {
        expect(text.startsWith('ATI SUCCESS INDICATORS REPORT')).toBe(true);
        expect(text).toContain('San Francisco State University · 2025-2026');
        expect(text).toContain('Goal 1: First goal (2 indicators)');
    });

    it('writes each indicator as its full report, in page order', () => {
        expect(indicatorCount).toBe(2);
        expect(text.indexOf('Indicator 1.2-web text.')).toBeLessThan(text.indexOf('Indicator 1.10-web text.'));
        expect(text).toContain('GOAL 1: First goal');
        expect(text).toContain('Goal one text.');
    });

    it('marks a goal that failed to load instead of dropping its indicators', () => {
        expect(missing).toEqual(['2.1-web']);
        expect(text).toContain('2.1-web: the report could not be loaded (Request failed with status code 500).');
        expect(text).toContain('1 could not be loaded: 2.1-web.');
    });

    it('names the active filters when the page is narrowed', () => {
        const narrowed = buildFullReportPlainText({
            outline: reportOutline(TREE),
            goalPayload: () => null,
            campus: 'sfsu',
            year: '2025-2026',
            filterLabels: ['Status: Defined'],
            counts: { shown: 3, total: 120 },
        });
        expect(narrowed.text).toContain('Filtered: 3 of 120 indicators. Active filters: Status: Defined');
    });
});

describe('buildIndicatorPlainText', () => {
    it('carries the evidence summary the view shows, with its line breaks', () => {
        const text = buildIndicatorPlainText(report('1.2-web'), { origin: ORIGIN });
        expect(text).toContain('Evidence summary:');
        expect(text).toContain('  The campus audits its top pages.\n  A second paragraph.');
        expect(text).toContain('Year over year: Initiated -> Defined');
    });

    it('puts the evidence summary and the administrative review before the status block', () => {
        const text = buildIndicatorPlainText(report('1.2-web', {
            admin_review_notes: [{ content: 'Needs a position description.', dateCreated: '2026-11-13', created_by: { name: 'Ann Admin' } }],
        }));
        const summary = text.indexOf('EVIDENCE SUMMARY & ADMINISTRATIVE REVIEW');
        const review = text.indexOf('Administrative review: Pending');
        const note = text.indexOf('(Ann Admin, 2026-11-13) Needs a position description.');
        const status = text.indexOf('\nSTATUS\n');
        expect(summary).toBeGreaterThan(-1);
        expect(summary).toBeLessThan(text.indexOf('The campus audits its top pages.'));
        expect(text.indexOf('The campus audits its top pages.')).toBeLessThan(review);
        expect(review).toBeLessThan(note);
        expect(note).toBeLessThan(status);
        expect(status).toBeLessThan(text.indexOf('Maturity: Defined'));
    });

    it('says so when no evidence summary is written', () => {
        const text = buildIndicatorPlainText(report('1.2-web', { yse: { admin_review_description: 'No Review' } }));
        expect(text).toContain('Evidence summary: none written yet.');
    });

    it('uses the view\'s empty states', () => {
        const text = buildIndicatorPlainText(report('1.2-web'));
        expect(text).toContain('No people assigned.');
        expect(text).toContain('No implementation evidence recorded for this year.');
        expect(text).toContain('No community answers for the evidenced work yet.');
    });

    it('lists the companion bar coverage requirement by requirement', () => {
        const text = buildIndicatorPlainText(report('1.2-web', {
            evidence_coverage: {
                summary: { scored_total: 2, scored_satisfied: 1 },
                requirements: [
                    { handle: 'h1', level: 'established', requirement: 'Procedures are documented.', implementation_evidenced: true,
                      satisfied: true, satisfied_by: [{ type: 'Process', unique_id: 'i1', title: 'Homepage audit' }] },
                    { handle: 'h2', level: 'established', requirement: 'Responsibility is assigned.', implementation_evidenced: false, satisfied: false },
                ],
            },
        }));
        expect(text).toContain('1 of 2 requirements answered by an implementation.');
        expect(text).toContain('[established] Satisfied: Procedures are documented.');
        expect(text).toContain('Satisfied by: Homepage audit');
        expect(text).toContain('[established] Not satisfied: Responsibility is assigned.');
    });

    it('leaves the generic status-level rubric out of the copy', () => {
        const text = buildIndicatorPlainText(report('1.2-web'));
        expect(text).not.toContain('Expected evidence at');
    });

    it('leaves out dismissed recommendations, as the view does', () => {
        const text = buildIndicatorPlainText(report('1.2-web', {
            recommendations: [
                { status: 'dismissed', recommendation: 'Hidden one' },
                { status: 'open', recommendation: 'Name an owner' },
            ],
        }));
        expect(text).toContain('Recommendations (1)');
        expect(text).toContain('[OPEN] Name an owner');
        expect(text).not.toContain('Hidden one');
    });
});
