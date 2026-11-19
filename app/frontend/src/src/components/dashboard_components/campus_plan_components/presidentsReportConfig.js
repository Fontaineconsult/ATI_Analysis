/**
 * President's Summary Report config and derivations (design-sense §1.4).
 *
 * The report follows the Chancellor's Office template stored in the graph as the
 * Guideline "2025-2026 ATI President's Summary Report". Field labels and help
 * text below quote that template.
 *
 * Every derivation reads the campus plan payload the page already loaded
 * (fetch_campus_plan). Nothing here is stored, so the counts follow the graph.
 */
import { STATUS_LEVELS_ORDER } from '../../../services/utils/statusColors';
import { getPlanStatusLabel } from '../../../styles/planStatusColors';
import { WORKING_GROUP_IDENTITY } from '../../../styles/workingGroupIdentity';

// The three priority areas the template names, in template order. The 2026-2027
// groups (Communication & Training, Governance) have no section in the template.
export const REPORT_AREAS = [
    WORKING_GROUP_IDENTITY.web,
    WORKING_GROUP_IDENTITY['instructional-materials'],
    WORKING_GROUP_IDENTITY.procurement,
];

// The template caps "Top priorities below Established" at three per area.
export const MAX_TOP_PRIORITIES = 3;

const ESTABLISHED_RANK = STATUS_LEVELS_ORDER.indexOf('Established');

// Text fields of the report. `areaOnly` limits a field to one area's slug.
export const REPORT_FIELDS = {
    executiveSummary: {
        label: 'Executive Summary',
        help: 'Three to five sentences: overall ATI status, the most significant accomplishment this year, '
            + 'the largest remaining gap or risk, and the main support requested.',
        rows: 5,
    },
    supportRequested: {
        label: 'Support Requested from Leadership',
        help: 'Specific needs such as funding, staffing, policy, or coordination across divisions. '
            + 'For each, state what is needed, why it matters, and by when.',
        rows: 5,
    },
};

export const AREA_FIELDS = [
    {
        key: 'milestones',
        label: 'Milestones met',
        help: 'Key accomplishments this year against the ATI Campus Plan.',
        rows: 4,
    },
    {
        key: 'testing',
        label: 'Automated and manual testing',
        help: 'Do the campus homepage, website templates, and high-traffic pages pass automated accessibility '
            + 'testing? Name the tool used and summarize any remaining errors. Describe the manual evaluation '
            + 'completed and the plan to resolve the issues it found.',
        rows: 4,
        areaOnly: 'web',
    },
    {
        key: 'priorities',
        label: 'Top priorities below Established',
        help: 'Up to three success indicators the campus will focus on next, with planned next steps.',
        rows: 4,
    },
];

export function fieldsForArea(area) {
    return AREA_FIELDS.filter((f) => !f.areaOnly || f.areaOnly === area.slug);
}

// --- Draft text <-> API shape ------------------------------------------------
// The modal holds every text box in one flat object. Report-level boxes use the
// API field name as the key. Area boxes use '<working-group code>.<field key>',
// e.g. 'web.milestones'. The codes (web / ins / pro) and field keys match
// data_config.presidents_summary_areas and presidents_summary_area_fields.

export const REPORT_DRAFT_KEYS = ['executive_summary', 'support_requested'];

export const areaDraftKey = (area, field) => `${area.code}.${field.key}`;

export const ALL_DRAFT_KEYS = [
    ...REPORT_DRAFT_KEYS,
    ...REPORT_AREAS.flatMap((area) => fieldsForArea(area).map((field) => areaDraftKey(area, field))),
];

/** Flat drafts from the saved summary on the plan payload. Null text becomes ''. */
export function draftsFromSummary(summary) {
    const drafts = {};
    for (const key of REPORT_DRAFT_KEYS) drafts[key] = summary?.[key] || '';
    for (const area of REPORT_AREAS) {
        for (const field of fieldsForArea(area)) {
            drafts[areaDraftKey(area, field)] = summary?.areas?.[area.code]?.[field.key] || '';
        }
    }
    return drafts;
}

// --- Suggestions ---------------------------------------------------------------
// Ideas the /report-suggestions skill wrote for the report (ReportSuggestion
// nodes). Each one names the text box it belongs to in `section`, with the same
// key the drafts use, so a box finds its ideas by its own draft key.

/** The report's suggestions grouped by text box: { 'web.milestones': [...] }. */
export function suggestionsBySection(summary) {
    const grouped = {};
    for (const suggestion of summary?.suggestions || []) {
        (grouped[suggestion.section] = grouped[suggestion.section] || []).push(suggestion);
    }
    return grouped;
}

// Display names for a suggestion's source labels (data_config.report_suggestion_source_labels).
export const SOURCE_LABELS = {
    Plan: 'Plan',
    Accomplishment: 'Accomplishment',
    YearSuccessEvidence: 'Indicator evidence',
    SuccessIndicator: 'Indicator',
    Concern: 'Concern',
    Recommendation: 'Recommendation',
    Query: 'Query',
    Metric: 'Metric',
    Tracking: 'Tracking',
    MeetingMinutes: 'Minutes',
    Note: 'Note',
};

// Whether the modal shows ideas is a per-browser view setting, not report data.
const SHOW_IDEAS_KEY = 'ati.presidentsReport.showIdeas';

export function readShowIdeas() {
    try {
        return window.localStorage.getItem(SHOW_IDEAS_KEY) !== 'false';
    } catch (err) {
        return true;
    }
}

export function writeShowIdeas(show) {
    try {
        window.localStorage.setItem(SHOW_IDEAS_KEY, show ? 'true' : 'false');
    } catch (err) {
        // Storage can be blocked. The toggle still works for this page view.
    }
}

/** The draft keys whose text differs from the last saved text. */
export function dirtyDraftKeys(drafts, saved) {
    return ALL_DRAFT_KEYS.filter((key) => (drafts[key] || '') !== (saved[key] || ''));
}

/** The partial `fields` payload save_presidents_summary expects, for the given draft keys. */
export function fieldsPayload(keys, drafts) {
    const fields = {};
    for (const key of keys) {
        if (REPORT_DRAFT_KEYS.includes(key)) {
            fields[key] = drafts[key] || '';
        } else {
            const [code, fieldKey] = key.split('.');
            fields.areas = fields.areas || {};
            fields.areas[code] = { ...(fields.areas[code] || {}), [fieldKey]: drafts[key] || '' };
        }
    }
    return fields;
}

/** The working-group plan for a report area, or null when the plan has none. */
export function wgpForArea(plan, area) {
    const wgps = Array.isArray(plan?.working_group_plans) ? plan.working_group_plans : [];
    return wgps.find((w) => w.working_group === area.name) || null;
}

export function isBelowEstablished(statusLevel) {
    const rank = STATUS_LEVELS_ORDER.indexOf(statusLevel);
    return rank !== -1 && rank < ESTABLISHED_RANK;
}

/** Plans the working group completed, the source for "Milestones met". */
export function completedPlans(wgp) {
    return (wgp?.plans || []).filter((p) => p.plan_status === 'Completed');
}

/** Prioritized indicators graded below Established, the candidates for top priorities. */
export function prioritiesBelowEstablished(wgp) {
    return (wgp?.prioritized_success_indicators || []).filter((si) => isBelowEstablished(si.status_level));
}

/**
 * A working group's plans split by how much the report needs them. Completed
 * plans are the milestones met and plans in progress are the work under way, so
 * both show in full. The modal collapses `other` (Not Started, On Hold, Abandoned).
 */
export function plansForReport(wgp) {
    const plans = wgp?.plans || [];
    const statusOf = (p) => getPlanStatusLabel(p);
    return {
        completed: plans.filter((p) => statusOf(p) === 'Completed'),
        inProgress: plans.filter((p) => statusOf(p) === 'In Progress'),
        other: plans.filter((p) => !['Completed', 'In Progress'].includes(statusOf(p))),
    };
}

/**
 * A working group's prioritized indicators split by how much the report needs
 * them. `needsWork` holds the indicators below Established plus the ungraded
 * ones, which are the candidates for the report's top priorities. The modal
 * collapses `atOrAbove` (Established, Managed, Optimizing).
 */
export function prioritizedForReport(wgp) {
    const indicators = wgp?.prioritized_success_indicators || [];
    const rank = (si) => STATUS_LEVELS_ORDER.indexOf(si.status_level);
    return {
        needsWork: indicators.filter((si) => rank(si) < ESTABLISHED_RANK),
        atOrAbove: indicators.filter((si) => rank(si) >= ESTABLISHED_RANK),
    };
}

const emptyCounts = () => Object.fromEntries(STATUS_LEVELS_ORDER.map((level) => [level, 0]));

function countByLevel(indicators, statusKey) {
    const counts = emptyCounts();
    let ungraded = 0;
    for (const si of indicators) {
        const level = si[statusKey];
        if (level in counts) counts[level] += 1;
        else ungraded += 1;
    }
    return { counts, ungraded };
}

/**
 * "Status at a Glance": per area, the number of success indicators at each
 * status level this year and the previous year, plus a total row.
 *
 * `ungraded` counts indicators with no status level this year. The template has
 * no column for them, so the report cannot be generated correctly while any exist.
 */
export function statusAtAGlance(plan) {
    const rows = REPORT_AREAS.map((area) => {
        const indicators = wgpForArea(plan, area)?.available_indicators || [];
        const current = countByLevel(indicators, 'status_level');
        const previous = countByLevel(indicators, 'previous_status_level');
        return {
            area,
            indicatorCount: indicators.length,
            current: current.counts,
            previous: previous.counts,
            ungraded: current.ungraded,
        };
    });
    const total = { current: emptyCounts(), previous: emptyCounts(), ungraded: 0, indicatorCount: 0 };
    for (const row of rows) {
        for (const level of STATUS_LEVELS_ORDER) {
            total.current[level] += row.current[level];
            total.previous[level] += row.previous[level];
        }
        total.ungraded += row.ungraded;
        total.indicatorCount += row.indicatorCount;
    }
    return { rows, total };
}

/**
 * What the graph holds toward the report today. Drives the readiness chips on
 * the President's Report card.
 */
export function summarizeReportInputs(plan) {
    let completed = 0;
    let inProgress = 0;
    let priorities = 0;
    for (const area of REPORT_AREAS) {
        const wgp = wgpForArea(plan, area);
        const plans = plansForReport(wgp);
        completed += plans.completed.length;
        inProgress += plans.inProgress.length;
        priorities += prioritiesBelowEstablished(wgp).length;
    }
    return {
        sponsors: (plan?.executive_sponsors || []).length,
        completedPlans: completed,
        plansInProgress: inProgress,
        priorities,
        ungraded: statusAtAGlance(plan).total.ungraded,
    };
}
