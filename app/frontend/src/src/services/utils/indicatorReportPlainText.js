// Plain-text rendering of ONE single-indicator evidence report: the get_indicator_report
// payload that IndicatorReportView draws on screen. Every section, label, filter and
// empty state here follows that view and the blocks it renders (StatusSummary,
// CommunityOfPractice, PeopleTable, ImplementationCard, ArtifactTable, TaapEntry,
// PlansAccomplishments, AssetsTable). A change to what the view shows needs the same
// change here, or the copied report stops matching the page.
//
// Pure and UI-free. Used by the single-indicator copy (indicatorReportExport.js) and by
// the whole-report copy on the View Reports page (fullReportExport.js).

import { strengthConfig } from '../../components/graph_components/implementation/implementationConfig';
import { getPlanStatusLabel } from '../../styles/planStatusColors';

const isTrue = (v) => v === true || v === 'True';

// Managed uploads carry a root-relative download_url. Made absolute so a pasted link works.
const artifactHref = (node, origin) => {
    if (node?.file?.download_url) return `${origin || ''}${node.file.download_url}`;
    return node?.uri_path || node?.file_path || null;
};

const implHref = (type, uid, campus, origin) => ((campus && type && uid)
    ? `${origin || ''}/ati/${campus}/ati-explorer/implementations/${type}/${uid}`
    : null);

// "date · size KB" for an uploaded file, as ArtifactTable shows it.
const fileMeta = (file) => {
    if (!file) return null;
    const kb = file.size != null ? `${Math.max(1, Math.round(file.size / 1024))} KB` : null;
    return [file.uploaded_date, kb].filter(Boolean).join(' · ') || null;
};

const notDismissed = (x) => x.status !== 'dismissed';
const openFirst = (a, b) => (a.status === 'open' ? -1 : 1) - (b.status === 'open' ? -1 : 1);

/**
 * A small line writer. Multi-line authored text (summaries, notes, descriptions) keeps
 * its own line breaks, and each continuation line takes the same indent as the first.
 */
function writer() {
    const lines = [];
    const push = (indent, text = '') => {
        const pad = ' '.repeat(indent);
        String(text ?? '').split(/\r?\n/).forEach((ln) => lines.push(ln ? `${pad}${ln}` : ''));
    };
    return { lines, push, blank: () => lines.push('') };
}

function section(w, title, count) {
    w.blank();
    w.push(0, `${title.toUpperCase()}${count != null ? ` (${count})` : ''}`);
    w.push(0, '-'.repeat(60));
}

// ArtifactTable, one line per row: KIND  Item  (details).
function artifactLines(w, indent, o, origin, emptyText) {
    const before = w.lines.length;
    (o.documents || []).forEach((d) => {
        const href = artifactHref(d, origin);
        const details = [
            fileMeta(d.file),
            isTrue(d.is_administrative_review_documentation) ? 'Admin Review' : null,
            isTrue(d.is_milestone_and_measures_documentation) ? 'Milestones' : null,
            isTrue(d.depreciated) ? 'Deprecated' : null,
        ].filter(Boolean);
        w.push(indent, `${d.file?.download_url ? 'FILE' : 'URL'}  ${d.name || 'Document'}${details.length ? ` [${details.join(', ')}]` : ''}`);
        if (href) w.push(indent + 6, href);
    });
    (o.webpages || []).forEach((p) => {
        if (isTrue(p.no_longer_exists)) {
            w.push(indent, `GONE  ${p.name || p.url} [no longer available]`);
        } else {
            w.push(indent, `WEB   ${p.name || p.url}${isTrue(p.depreciated) ? ' [Deprecated]' : ''}`);
            if (p.url) w.push(indent + 6, p.url);
        }
    });
    (o.notes || []).forEach((n) => {
        const details = [isTrue(n.depreciated) ? 'Deprecated' : null, n.dateCreated || n.date_created].filter(Boolean);
        w.push(indent, `NOTE  ${details.length ? `(${details.join(', ')})` : ''}`.trimEnd());
        w.push(indent + 6, n.content);
    });
    (o.messages || []).forEach((m) => {
        const href = artifactHref(m, origin);
        const details = [isTrue(m.depreciated) ? 'Deprecated' : null, m.date_created].filter(Boolean);
        w.push(indent, `MSG   ${details.length ? `(${details.join(', ')})` : ''}`.trimEnd());
        w.push(indent + 6, m.content || m.name);
        if (href) w.push(indent + 6, `Attachment: ${href}`);
    });
    (o.metrics || []).forEach((m) => {
        const extra = [m.comment, m.academic_year].filter(Boolean).join(' · ');
        w.push(indent, `METRIC  ${m.name}: ${m.single_value ?? '-'}${extra ? ` (${extra})` : ''}`);
    });
    if (w.lines.length === before && emptyText) w.push(indent, emptyText);
}

// The evidence summary and the administrative review lead each indicator, ahead of
// the status block. The on-screen view puts them inside "Status & Administrative
// Review"; the copy puts them first because they are what a reader of the report needs.
function reviewSection(w, report) {
    const { yse } = report;
    const people = report.people || {};
    section(w, 'Evidence Summary & Administrative Review');

    if (yse?.admin_review_description && yse.admin_review_description !== 'No Review') {
        w.push(2, 'Evidence summary:');
        w.push(2, yse.admin_review_description);
    } else {
        w.push(2, 'Evidence summary: none written yet.');
    }

    w.blank();
    const completed = [
        yse?.administrative_review_completed_date ? `Completed ${yse.administrative_review_completed_date}` : null,
        people.admin_review_completed_by?.name ? `by ${people.admin_review_completed_by.name}` : null,
    ].filter(Boolean).join(' ');
    w.push(2, `Administrative review: ${yse?.administrative_review_complete ? 'Complete' : 'Pending'}${completed ? ` (${completed})` : ''}`);

    const reviewNotes = report.admin_review_notes || [];
    if (reviewNotes.length) {
        w.blank();
        w.push(2, 'Administrative review notes:');
        reviewNotes.forEach((n) => {
            const meta = [n.created_by?.name, n.dateCreated].filter(Boolean).join(', ');
            w.push(4, `* ${meta ? `(${meta}) ` : ''}${n.content}`);
        });
    }
}

function statusSection(w, report) {
    const { status, yse } = report;
    section(w, 'Status');

    // StatusSummary
    w.push(2, `Maturity: ${status?.status_level || 'Not Started'}`);
    if (status?.previous_status_level) {
        w.push(2, `Year over year: ${status.previous_status_level} -> ${status?.status_level || 'Not Started'}`);
    }
    const chips = [
        yse?.priority_level ? `Priority: ${yse.priority_level}` : null,
        yse?.worked_on_in_current_year ? 'Worked on this year' : null,
        yse?.will_work_on_next_year ? 'Continuing next year' : null,
        yse?.ready_for_admin_review ? 'Ready for admin review' : null,
        yse?.documentation_status ? `Docs: ${yse.documentation_status}` : null,
        yse?.resources_status ? `Resources: ${yse.resources_status}` : null,
        yse?.implementation_plan_status ? `Plan: ${yse.implementation_plan_status}` : null,
    ].filter(Boolean);
    if (chips.length) w.push(2, chips.join(' · '));

    // CommunityOfPractice: accountable is the union over live implementations only.
    const accountable = [...new Set(
        (report.implementations || [])
            .filter((im) => !isTrue(im.retired))
            .flatMap((im) => im.accountable_communities || []),
    )].sort();
    const stakeholders = (report.community_stakeholders || []).map((c) => c.name).filter(Boolean);
    w.blank();
    w.push(2, 'Community of practice');
    w.push(4, `Accountable: ${accountable.length ? accountable.join(', ') : 'No community answers for the evidenced work yet.'}`);
    w.push(4, `Stakeholders: ${stakeholders.length ? stakeholders.join(', ') : 'No community holds a stake in this indicator.'}`);

    const concerns = (report.concerns || []).filter(notDismissed).sort(openFirst);
    if (concerns.length) {
        w.blank();
        w.push(2, `Concerns (${concerns.length})`);
        concerns.forEach((c) => {
            w.push(4, `* [${(c.status || 'open').toUpperCase()}] ${c.concern}`);
            if (c.detail) w.push(8, c.detail);
            const raised = [c.date_raised, c.raised_by?.name && `by ${c.raised_by.name}`].filter(Boolean).join(' ');
            if (raised) w.push(8, `Raised: ${raised}`);
            const outcome = c.became ? `Became ${c.became.kind}: ${c.became.text}` : c.resolution;
            if (outcome) w.push(8, `Outcome: ${outcome}`);
        });
    }

    const recs = (report.recommendations || []).filter(notDismissed).sort(openFirst);
    if (recs.length) {
        w.blank();
        w.push(2, `Recommendations (${recs.length})`);
        recs.forEach((r) => {
            w.push(4, `* [${(r.status || 'open').toUpperCase()}] ${r.recommendation}`);
            if (r.detail) w.push(8, r.detail);
            const raised = [r.date_created, r.created_by?.name && `by ${r.created_by.name}`].filter(Boolean).join(' ');
            if (raised) w.push(8, `Raised: ${raised}`);
            if (r.resolution) w.push(8, `Resolution: ${r.resolution}`);
        });
    }

    // EvidenceCoverage: the companion bar, requirement first.
    const requirements = report.evidence_coverage?.requirements || [];
    if (requirements.length) {
        const { scored_total: total = 0, scored_satisfied: satisfied = 0 } = report.evidence_coverage.summary || {};
        const hasUnscored = requirements.some((r) => !r.implementation_evidenced);
        w.blank();
        w.push(2, 'Companion bar coverage');
        w.push(4, `${satisfied} of ${total} requirements answered by an implementation.`
            + (hasUnscored ? ' Position and Budget are listed but not counted, because position descriptions and allocation records normally evidence them.' : ''));
        requirements.forEach((r) => {
            w.push(4, `* [${r.level}] ${r.satisfied ? 'Satisfied' : 'Not satisfied'}: ${r.requirement}`);
            if (r.element) w.push(8, r.element);
            if (r.satisfied_by?.length) {
                w.push(8, `Satisfied by: ${r.satisfied_by.map((im) => `${im.title}${im.retired ? ' (retired)' : ''}`).join('; ')}`);
            }
        });
    }
}

function peopleSection(w, report) {
    const implementers = report.people?.implementers || [];
    section(w, 'People', implementers.length);
    if (!implementers.length) { w.push(2, 'No people assigned.'); return; }
    implementers.forEach((p) => {
        const roles = (p.roles || []).map((r) => r.name).filter(Boolean);
        w.push(2, `* ${p.name}${p.title ? `, ${p.title}` : ''}${p.email ? ` <${p.email}>` : ''}${roles.length ? ` [${roles.join(', ')}]` : ''}`);
    });
}

function implementationSection(w, report, campus, origin) {
    const impls = report.implementations || [];
    section(w, 'Implementation Evidence', impls.length);
    if (!impls.length) {
        w.push(2, report.indicator?.override_implementation_requirement
            ? 'This indicator is exempt from implementation evidence.'
            : 'No implementation evidence recorded for this year.');
        return;
    }
    if (impls.every((im) => isTrue(im.retired))) {
        w.push(2, 'WARNING: ALL IMPLEMENTATIONS RETIRED. No active work addresses this indicator.');
    }
    impls.forEach((im, i) => {
        if (i > 0) w.blank();
        const strength = strengthConfig(im.strength);
        const tags = [
            strength ? `Strength ${strength.value}: ${strength.label}` : null,
            (im.satisfies || []).length ? `Satisfies ${im.satisfies.length}` : null,
            im.control === 'external' ? 'External' : null,
            isTrue(im.retired) ? `RETIRED${im.retired_date ? ` ${im.retired_date}` : ''}` : null,
            isTrue(im.no_active_documents) ? 'No active documentation' : null,
            isTrue(im.undocumented) ? 'Undocumented' : null,
        ].filter(Boolean);
        w.push(2, `[${im.type}] ${im.title}${tags.length ? `  (${tags.join(' | ')})` : ''}`);
        const href = implHref(im.type, im.unique_id, campus, origin);
        if (href) w.push(6, href);
        if (im.description) w.push(6, im.description);

        const accountable = (im.accountable_communities || []).length
            ? im.accountable_communities.join(', ')
            : im.accountable_working_group;
        if (im.owner?.name) w.push(6, `Owner: ${im.owner.name}`);
        if (accountable) w.push(6, `Accountable: ${accountable}`);
        const dims = (im.dimensions || []).map((d) => d.name).filter(Boolean);
        if (dims.length) w.push(6, `Dimensions: ${dims.join(', ')}`);
        const remediates = (im.remediates_interfaces || []).map((x) => x.title).filter(Boolean);
        if (remediates.length) w.push(6, `Remediates: ${remediates.join(', ')}`);

        const participants = im.participants || [];
        if (participants.length) {
            w.push(6, 'Worked on by:');
            participants.forEach((p) => {
                const role = p.role_handle ? `, ${p.role_handle.replace(/^role:/, '')}` : '';
                w.push(8, `* ${p.person?.name || 'Unknown'}${role}${p.note ? ` (${p.note})` : ''}`);
            });
        }
        w.push(6, 'Evidence:');
        artifactLines(w, 8, im, origin, 'No evidence recorded.');
    });
}

function ictSection(w, report) {
    const { assets = [], interfaces = [], tools = [], vendors = [] } = report;
    const footprint = report.ict_footprint || {};
    const footprintAssets = footprint.assets || [];
    section(w, 'ICT Footprint');
    if (!assets.length && !interfaces.length && !tools.length && !vendors.length && !footprintAssets.length) {
        w.push(2, 'None recorded for this year.');
        return;
    }
    if (footprintAssets.length) {
        const remediatedIds = new Set(assets.map((a) => a.asset_identifier));
        const units = (footprint.units || []).map((u) => u.name).filter(Boolean);
        w.push(2, `Unit portfolio (${footprintAssets.length})${units.length ? `: ${units.join(', ')}` : ''}`);
        w.push(4, "The §508 register of the responsible unit(s) behind this indicator's internally-controlled evidence. \"No work wired\" means answered for, but untouched by this indicator's implementations.");
        footprintAssets.forEach((a) => {
            const stewards = (a.stewards || []).map((s) => `${s.name} (${(s.capacities || []).join(', ')})`).join('; ');
            w.push(4, `* ${a.title} [${a.asset_identifier}]: ${remediatedIds.has(a.asset_identifier) ? 'remediated' : 'no work wired'}`);
            if (a.scope) w.push(8, `Scope: ${a.scope}`);
            if (stewards) w.push(8, `Stewarded by: ${stewards}`);
        });
    }
    if (assets.length) {
        w.push(2, `Assets (${assets.length})`);
        assets.forEach((a) => {
            w.push(4, `* ${a.title} [${a.asset_identifier}]`);
            const facts = [
                a.asset_class ? `Class: ${a.asset_class.replace(/_/g, ' ')}` : null,
                a.scope ? `Scope: ${a.scope}` : null,
                (a.reached_via || []).length ? `Reached via: ${a.reached_via.join(', ')}` : null,
            ].filter(Boolean);
            if (facts.length) w.push(8, facts.join(' · '));
            if (a.description) w.push(8, a.description);
        });
    }
    if (interfaces.length) {
        w.push(2, `Interfaces (${interfaces.length})`);
        interfaces.forEach((x) => {
            w.push(4, `* ${x.title} [${x.interface_identifier}]`);
            const coverage = [...(x.coverage_domains || []), ...(x.audience || [])];
            const facts = [x.function ? `Function: ${x.function}` : null, coverage.length ? `Coverage / Audience: ${coverage.join(', ')}` : null].filter(Boolean);
            if (facts.length) w.push(8, facts.join(' · '));
            if (x.description) w.push(8, x.description);
        });
    }
    if (tools.length) {
        w.push(2, `Tools (${tools.length})`);
        tools.forEach((t) => {
            w.push(4, `* ${t.title}${t.tool_identifier ? ` [${t.tool_identifier}]` : ''}`);
            if (t.description) w.push(8, t.description);
        });
    }
    if (vendors.length) {
        w.push(2, `Vendors (${vendors.length})`);
        vendors.forEach((v) => {
            const contacts = [
                v.sales_contact_email ? `Sales: ${v.sales_contact_email}` : null,
                v.technical_contact_email ? `Tech: ${v.technical_contact_email}` : null,
            ].filter(Boolean);
            w.push(4, `* ${v.name}${v.location ? `, ${v.location}` : ''}${contacts.length ? ` (${contacts.join('; ')})` : ''}`);
        });
    }
}

function taapSection(w, report, origin) {
    const taaps = report.taaps || [];
    section(w, 'Temporary Alternate Access Plans', taaps.length);
    if (!taaps.length) { w.push(2, 'None recorded for this year.'); return; }
    taaps.forEach((t, i) => {
        if (i > 0) w.blank();
        const tags = [t.outcome ? t.outcome.replace(/_/g, ' ') : null, t.active === false ? 'Inactive' : null].filter(Boolean);
        w.push(2, `[TAAP] ${t.title}${tags.length ? `  (${tags.join(' | ')})` : ''}`);
        if (t.description) w.push(6, t.description);
        if (t.owner?.name) w.push(6, `Owner: ${t.owner.name}`);
        if ((t.signed_by || []).length) w.push(6, `Signed: ${t.signed_by.map((s) => s.name).join(', ')}`);
        if ((t.covers_assets || []).length) w.push(6, `Covers: ${t.covers_assets.map((a) => a.title).join(', ')}`);
        if (t.review_due) w.push(6, `Review due ${t.review_due}`);
        w.push(6, 'Evidence:');
        // TaapEntry passes no metrics to its artifact table.
        artifactLines(w, 8, { ...t, metrics: [] }, origin, 'No evidence recorded.');
    });
}

function plansSection(w, report) {
    const plans = report.plans || [];
    const accs = report.accomplishments || [];
    section(w, 'Plans & Accomplishments');
    if (!plans.length && !accs.length) { w.push(2, 'None recorded for this year.'); return; }
    if (plans.length) {
        w.push(2, `Plans (${plans.length})`);
        plans.forEach((p) => {
            const flags = [p.is_key_plan ? 'Key' : null, p.is_campus_plan ? 'Campus plan' : null].filter(Boolean);
            const statusText = p.plan_status ? getPlanStatusLabel(p) : '-';
            w.push(4, `* ${p.name}${flags.length ? ` [${flags.join(', ')}]` : ''}: ${statusText}`);
            if (p.description) w.push(8, p.description);
        });
    }
    if (accs.length) {
        w.push(2, `Accomplishments (${accs.length})`);
        accs.forEach((a) => {
            w.push(4, `* ${a.name}`);
            if (a.description) w.push(8, a.description);
        });
    }
}

/**
 * Plain text for one indicator report, in the order and wording of IndicatorReportView.
 *
 * @param {object} report  the get_indicator_report payload
 * The view's "Expected evidence at" rubric is left out of the copy on purpose: it is
 * the generic Status Level text, the same for every indicator at a level, not evidence.
 *
 * @param {{origin?:string}} opts
 * @returns {string}
 */
export function buildIndicatorPlainText(report, { origin } = {}) {
    if (!report || !report.indicator) return '';
    const campus = report.campus?.abbreviation || '';
    const campusName = report.campus?.name || campus.toUpperCase();
    const ind = report.indicator;
    const w = writer();

    // IndicatorIdentity
    w.push(0, [ind.composite_key, ind.working_group, campusName, report.year].filter(Boolean).join(' · '));
    w.push(0, ind.success_indicator);
    if (ind.goal_number) w.push(0, `Goal ${ind.goal_number}: ${ind.goal_name}`);

    reviewSection(w, report);
    statusSection(w, report);
    peopleSection(w, report);
    implementationSection(w, report, campus, origin);
    ictSection(w, report);
    taapSection(w, report, origin);
    plansSection(w, report);

    section(w, 'Notes, Messages & Metrics');
    artifactLines(w, 2, { notes: report.notes, messages: report.messages, metrics: report.metrics }, origin, 'None recorded for this year.');

    return w.lines.join('\n');
}

export default buildIndicatorPlainText;
