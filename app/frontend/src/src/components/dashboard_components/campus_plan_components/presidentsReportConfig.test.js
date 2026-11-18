import {
    completedPlans,
    dirtyDraftKeys,
    draftsFromSummary,
    fieldsForArea,
    fieldsPayload,
    isBelowEstablished,
    plansForReport,
    prioritiesBelowEstablished,
    prioritizedForReport,
    REPORT_AREAS,
    statusAtAGlance,
    summarizeReportInputs,
} from './presidentsReportConfig';

const si = (status_level, previous_status_level = null) => ({ status_level, previous_status_level });

const PLAN = {
    executive_sponsors: [],
    working_group_plans: [
        {
            working_group: 'Web',
            available_indicators: [si('Defined', 'Initiated'), si('Established', 'Established'), si(null, 'Defined')],
            prioritized_success_indicators: [si('Defined'), si('Established'), si(null)],
            plans: [{ plan_status: 'Completed' }, { plan_status: 'In Progress' }],
        },
        {
            working_group: 'Procurement',
            available_indicators: [si('Not Started', null)],
            prioritized_success_indicators: [si('Not Started')],
            plans: [],
        },
        // Steering carries no indicators and is not a report area.
        { working_group: 'Steering', available_indicators: [si('Managed')], plans: [{ plan_status: 'Completed' }] },
    ],
};

describe('presidentsReportConfig', () => {
    it('lists the three template areas in template order', () => {
        expect(REPORT_AREAS.map((a) => a.name)).toEqual(['Web', 'Instructional Materials', 'Procurement']);
    });

    it('gives the testing field to Web only', () => {
        const keys = (slug) => fieldsForArea(REPORT_AREAS.find((a) => a.slug === slug)).map((f) => f.key);
        expect(keys('web')).toEqual(['milestones', 'testing', 'priorities']);
        expect(keys('procurement')).toEqual(['milestones', 'priorities']);
    });

    it('treats only graded levels under Established as below Established', () => {
        expect(isBelowEstablished('Not Started')).toBe(true);
        expect(isBelowEstablished('Defined')).toBe(true);
        expect(isBelowEstablished('Established')).toBe(false);
        expect(isBelowEstablished(null)).toBe(false);
    });

    it('filters completed plans and prioritized indicators below Established', () => {
        const web = PLAN.working_group_plans[0];
        expect(completedPlans(web)).toHaveLength(1);
        expect(prioritiesBelowEstablished(web)).toHaveLength(1);
        expect(completedPlans(null)).toEqual([]);
    });

    it('counts indicators per level for this year and the previous year, with a total', () => {
        const { rows, total } = statusAtAGlance(PLAN);
        const web = rows[0];
        expect(web.current.Defined).toBe(1);
        expect(web.previous.Defined).toBe(1);
        expect(web.previous.Initiated).toBe(1);
        expect(web.ungraded).toBe(1);
        // An area with no working group plan still gets a zero row.
        expect(rows[1].indicatorCount).toBe(0);
        expect(total.current['Not Started']).toBe(1);
        expect(total.current.Managed).toBe(0);
        expect(total.indicatorCount).toBe(4);
        expect(total.ungraded).toBe(1);
    });

    it('splits plans and prioritized indicators by how much the report needs them', () => {
        const plans = plansForReport({
            plans: [
                { plan_status: 'Completed' },
                { plan_status: 'In Progress' },
                { plan_status: 'On Hold' },
                // The abandoned flag wins over a stale status.
                { plan_status: 'In Progress', abandoned: true },
            ],
        });
        expect(plans.completed).toHaveLength(1);
        expect(plans.inProgress).toHaveLength(1);
        expect(plans.other).toHaveLength(2);

        // An ungraded prioritized indicator needs work, like one below Established.
        const prioritized = prioritizedForReport(PLAN.working_group_plans[0]);
        expect(prioritized.needsWork).toHaveLength(2);
        expect(prioritized.atOrAbove).toHaveLength(1);
        expect(prioritizedForReport(null)).toEqual({ needsWork: [], atOrAbove: [] });
    });

    it('maps the saved summary to flat drafts and dirty drafts back to a partial payload', () => {
        const drafts = draftsFromSummary({
            executive_summary: 'Summary',
            support_requested: null,
            areas: { web: { milestones: 'M', testing: null, priorities: null } },
        });
        expect(drafts.executive_summary).toBe('Summary');
        expect(drafts.support_requested).toBe('');
        expect(drafts['web.milestones']).toBe('M');
        // Testing exists for Web only, so the other areas have no testing draft.
        expect('web.testing' in drafts).toBe(true);
        expect('pro.testing' in drafts).toBe(false);
        expect(Object.keys(draftsFromSummary(null))).toHaveLength(Object.keys(drafts).length);

        const edited = { ...drafts, 'web.milestones': 'M2', 'pro.priorities': 'P', support_requested: 'Funding' };
        const dirty = dirtyDraftKeys(edited, drafts);
        expect(dirty.sort()).toEqual(['pro.priorities', 'support_requested', 'web.milestones']);
        expect(fieldsPayload(dirty, edited)).toEqual({
            support_requested: 'Funding',
            areas: { web: { milestones: 'M2' }, pro: { priorities: 'P' } },
        });
        expect(dirtyDraftKeys(drafts, drafts)).toEqual([]);
    });

    it('summarizes the report inputs across the three areas', () => {
        expect(summarizeReportInputs(PLAN)).toEqual({
            sponsors: 0, completedPlans: 1, plansInProgress: 1, priorities: 2, ungraded: 1,
        });
        expect(summarizeReportInputs(null)).toEqual({
            sponsors: 0, completedPlans: 0, plansInProgress: 0, priorities: 0, ungraded: 0,
        });
    });
});
