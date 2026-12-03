/**
 * RTL tests for the v2 single-page CampusPlanContainer.
 *
 * Isolation strategy:
 *  - Service layer mocked: fetchCampusPlan (get) drives the whole page;
 *    createCampusPlan (post) drives the 404 → create flow. The remaining post
 *    mutators are bare jest.fn()s (only fired on interaction, never on render).
 *  - SettingsContext mocked to a fixed campus/year and a small campus list.
 *  - The two self-loading footer sections (Queries / Meeting Minutes) are stubbed
 *    so this test doesn't pull in their independent fetch machinery — they have
 *    their own suites (QueriesPanel / MeetingMinutesPanel).
 *  - axios is neutralized with the inline factory (CLAUDE.md) so any transitively
 *    imported service module loads without the ESM SyntaxError.
 *  - No DataProvider is rendered: useCampusPlans degrades to a direct-fetch
 *    no-cache path, which is exactly what we want to exercise here.
 */
import React from 'react';
import { render, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { ChakraProvider } from '@chakra-ui/react';
import { MemoryRouter } from 'react-router-dom';

jest.mock('axios', () => ({
    __esModule: true,
    default: {
        get: jest.fn(), post: jest.fn(), put: jest.fn(), delete: jest.fn(),
        defaults: { withCredentials: false, headers: { common: {} } },
        interceptors: { request: { use: jest.fn() }, response: { use: jest.fn() } },
    },
}));

jest.mock('../../../services/api/get', () => ({
    fetchCampusPlan: jest.fn(),
    fetchCommunitiesByWorkingGroup: jest.fn(),
}));
jest.mock('../../../services/api/post', () => ({
    createCampusPlan: jest.fn(),
    assignExecutiveSponsor: jest.fn(),
    unassignExecutiveSponsor: jest.fn(),
    assignGroupLead: jest.fn(),
    unassignGroupLead: jest.fn(),
    addProgressUpdate: jest.fn(),
    addPrioritizedIndicator: jest.fn(),
    savePresidentsSummary: jest.fn(),
    uploadFile: jest.fn(),
    attachPresidentsFinalReport: jest.fn(),
    removePresidentsFinalReport: jest.fn(),
}));
jest.mock('../../../context/SettingsContext', () => ({
    useSettings: () => ({
        currentCampus: 'sfsu',
        currentAcademicYear: '2025-2026',
        campuses: [
            { abbreviation: 'sfsu', name: 'San Francisco State University' },
            { abbreviation: 'sjsu', name: 'San José State University' },
        ],
    }),
}));
// The footer sections self-load queries/minutes — irrelevant to the shell test.
jest.mock('./WgQueriesSection', () => ({ __esModule: true, default: () => null }));
jest.mock('./WgMinutesSection', () => ({ __esModule: true, default: () => null }));

import { fetchCampusPlan, fetchCommunitiesByWorkingGroup } from '../../../services/api/get';
import { uploadFile, attachPresidentsFinalReport } from '../../../services/api/post';
import { createCampusPlan, savePresidentsSummary } from '../../../services/api/post';
import CampusPlanContainer from './CampusPlanContainer';


const wgp = (identifier, working_group, extra = {}) => ({
    plan_identifier: identifier,
    working_group,
    prioritized_success_indicators: [],
    available_indicators: [],
    group_leads: [],
    plans: [],
    ...extra,
});

const priorSi = (unique_id, composite_key, success_indicator) => ({
    unique_id,
    composite_key,
    success_indicator,
    status_level: null,
    previous_status_level: null,
    companion_plans: [],
    progress: { yse_identifier: null, update_count: 0, updates: [] },
});

// Four working-group plans, including an empty Steering — the coordination group
// that carries no indicators but still gets a card.
const PLAN_FIXTURE = {
    plan_identifier: '2025-2026-sfsu',
    academic_year: '2025-2026',
    campus: { abbreviation: 'sfsu', name: 'San Francisco State University' },
    executive_summary: null,
    executive_sponsors: [
        { unique_id: 's1', name: 'Dana Sponsor', title: 'VP, IT' },
    ],
    working_group_plans: [
        wgp('2025-2026-sfsu-web', 'Web'),
        wgp('2025-2026-sfsu-pro', 'Procurement', {
            prioritized_success_indicators: [
                priorSi('si1', '5.2-pro', 'ICT procurement processes'),
                priorSi('si2', '8.1-pro', 'EEAAP coverage'),
            ],
            group_leads: [{ unique_id: 'p1', name: 'Lee Lead', title: 'Buyer' }],
        }),
        wgp('2025-2026-sfsu-ins', 'Instructional Materials'),
        wgp('2025-2026-sfsu-ste', 'Steering'),
    ],
};

const renderPage = () => render(
    <ChakraProvider>
        <MemoryRouter>
            <CampusPlanContainer />
        </MemoryRouter>
    </ChakraProvider>,
);

beforeEach(() => {
    fetchCampusPlan.mockReset();
    createCampusPlan.mockReset();
    savePresidentsSummary.mockReset();
    fetchCommunitiesByWorkingGroup.mockReset();
    fetchCommunitiesByWorkingGroup.mockResolvedValue({ status: 'success', data: { items: [] } });
});


describe('CampusPlanContainer (v2 single-page shell)', () => {
    it('shows a loading spinner while the fetch is in flight', () => {
        fetchCampusPlan.mockReturnValueOnce(new Promise(() => {})); // never resolves
        renderPage();
        expect(screen.getByText(/loading campus plan/i)).toBeInTheDocument();
    });

    it('renders the plan header, sponsors, presidents-report empty state, and four working-group cards', async () => {
        fetchCampusPlan.mockResolvedValueOnce({ status: 'success', data: PLAN_FIXTURE });
        renderPage();

        // Title + plan identifier.
        expect(await screen.findByRole('heading', { name: /^campus plan$/i })).toBeInTheDocument();
        expect(screen.getByText('2025-2026-sfsu')).toBeInTheDocument();

        // Executive Sponsors card (title is a Card heading) with name + title.
        expect(screen.getByRole('heading', { name: /executive sponsors/i })).toBeInTheDocument();
        expect(screen.getByText('Dana Sponsor')).toBeInTheDocument();
        expect(screen.getByText(/VP, IT/)).toBeInTheDocument();

        // President's Report card: no final report yet, plus the report-input chips.
        expect(screen.getByText(/no final report uploaded for 2025-2026/i)).toBeInTheDocument();
        const chips = screen.getByRole('list', { name: /what the graph holds toward the report/i });
        expect(within(chips).getByText('Executive sponsors')).toBeInTheDocument();
        expect(within(chips).getByText('Priorities below Established')).toBeInTheDocument();

        // The Executive Summary card is gone from the profile band.
        expect(screen.queryByRole('heading', { name: /executive summary/i })).not.toBeInTheDocument();

        // All four working groups render — names are Text, not headings (v2).
        ['Steering', 'Web', 'Instructional Materials', 'Procurement'].forEach((name) => {
            expect(screen.getByText(name)).toBeInTheDocument();
        });

        // Procurement's indicators render via IndicatorRow, plus its lead.
        expect(screen.getByText('ICT procurement processes')).toBeInTheDocument();
        expect(screen.getByText('EEAAP coverage')).toBeInTheDocument();
        expect(screen.getByText('Lee Lead')).toBeInTheDocument();
    });

    it('renders working-group cards in the canonical Steering-first order', async () => {
        fetchCampusPlan.mockResolvedValueOnce({ status: 'success', data: PLAN_FIXTURE });
        renderPage();

        await screen.findByRole('heading', { name: /^campus plan$/i });

        // Each card emits a "Prioritized Indicators" heading with a count pill — one per card.
        const cardLabels = screen.getAllByRole('heading', { level: 4, name: /prioritized indicators/i });
        expect(cardLabels).toHaveLength(4);
        // Steering (empty) leads; Procurement (the indicator-bearing group) trails.
        expect(cardLabels[0].textContent).toMatch(/0$/);   // Steering
        expect(cardLabels[3].textContent).toMatch(/2$/);   // Procurement
    });

    it('shows the empty-indicator state for the Steering card', async () => {
        fetchCampusPlan.mockResolvedValueOnce({ status: 'success', data: PLAN_FIXTURE });
        renderPage();

        await screen.findByText('Steering');
        // Web, Instructional Materials, and Steering are all empty here.
        expect(screen.getAllByText(/no indicators prioritized yet/i).length).toBeGreaterThanOrEqual(1);
    });

    it('renders a download link when the report has a final report file', async () => {
        const withReport = {
            ...PLAN_FIXTURE,
            presidents_summary: {
                report_identifier: '2025-2026-sfsu-psr',
                status: 'draft',
                executive_summary: null,
                support_requested: null,
                areas: {},
                suggestions: [],
                final_report: {
                    unique_id: 'd1',
                    name: 'psr-sfsu.docx',
                    file: {
                        storage_key: 'abc',
                        original_filename: 'psr-sfsu.docx',
                        size: 40960,
                        uploaded_date: '2026-12-02',
                        download_url: '/ati/data-api/v1/files/abc?name=psr-sfsu.docx',
                    },
                },
            },
        };
        fetchCampusPlan.mockResolvedValueOnce({ status: 'success', data: withReport });
        renderPage();

        const link = await screen.findByRole('link', { name: /download psr-sfsu\.docx/i });
        expect(link).toHaveAttribute('href', '/ati/data-api/v1/files/abc?name=psr-sfsu.docx&download=1');
        expect(screen.getByRole('button', { name: /replace final report/i })).toBeInTheDocument();
    });

    it('uploads a final report and records it on the report', async () => {
        fetchCampusPlan.mockResolvedValueOnce({ status: 'success', data: PLAN_FIXTURE });
        uploadFile.mockResolvedValueOnce({ key: 'k1', filename: 'psr.docx', content_type: 'x', size: 10 });
        attachPresidentsFinalReport.mockResolvedValueOnce({
            status: 'success',
            data: {
                report_identifier: '2025-2026-sfsu-psr', status: 'draft', areas: {}, suggestions: [],
                final_report: { unique_id: 'd1', name: 'psr.docx',
                    file: { download_url: '/ati/data-api/v1/files/k1?name=psr.docx', size: 10 } },
            },
        });
        renderPage();

        expect(await screen.findByText(/no final report uploaded for 2025-2026/i)).toBeInTheDocument();
        const input = screen.getByLabelText(/final report file/i);
        await userEvent.upload(input, new File(['x'], 'psr.docx'));

        await waitFor(() => expect(attachPresidentsFinalReport).toHaveBeenCalledWith(
            '2025-2026-sfsu', { key: 'k1', filename: 'psr.docx', content_type: 'x', size: 10 }));
        expect(await screen.findByRole('link', { name: /download psr\.docx/i })).toBeInTheDocument();
    });

    it('opens the report modal with the template text fields and the linked nodes', async () => {
        const withInputs = {
            ...PLAN_FIXTURE,
            working_group_plans: [
                wgp('2025-2026-sfsu-web', 'Web', {
                    available_indicators: [
                        { unique_id: 'w1', composite_key: '1.1-web', status_level: 'Defined', previous_status_level: 'Initiated' },
                        { unique_id: 'w2', composite_key: '1.2-web', status_level: null, previous_status_level: null },
                    ],
                    prioritized_success_indicators: [
                        { ...priorSi('w1', '1.1-web', 'Web accessibility audit'), status_level: 'Defined', previous_status_level: 'Initiated' },
                    ],
                    plans: [
                        { unique_id: 'pl1', name: 'Template remediation', plan_status: 'Completed', completed_year: '2025-2026' },
                        { unique_id: 'pl2', name: 'Scan rollout', description: 'Roll the scanner out to every site', plan_status: 'In Progress' },
                        { unique_id: 'pl3', name: 'Vendor outreach', plan_status: 'Not Started' },
                    ],
                }),
                wgp('2025-2026-sfsu-pro', 'Procurement'),
                wgp('2025-2026-sfsu-ins', 'Instructional Materials'),
            ],
        };
        fetchCampusPlan.mockResolvedValueOnce({ status: 'success', data: withInputs });
        renderPage();

        await userEvent.click(await screen.findByRole('button', { name: /open report/i }));
        const dialog = await screen.findByRole('dialog');

        // Template text fields: one executive summary, one support request, a
        // milestones and a priorities field per area, and testing for Web only.
        expect(within(dialog).getByRole('textbox', { name: 'Executive Summary' })).toBeInTheDocument();
        expect(within(dialog).getByRole('textbox', { name: 'Support Requested from Leadership' })).toBeInTheDocument();
        expect(within(dialog).getAllByRole('textbox', { name: 'Milestones met' })).toHaveLength(3);
        expect(within(dialog).getAllByRole('textbox', { name: 'Top priorities below Established' })).toHaveLength(3);
        expect(within(dialog).getAllByRole('textbox', { name: 'Automated and manual testing' })).toHaveLength(1);

        // Linked nodes: completed and in-progress plans show, and so does the
        // prioritized indicator below Established.
        const web = within(dialog).getByRole('region', { name: 'Web' });
        expect(within(web).getByText('Template remediation')).toBeInTheDocument();
        expect(within(web).getByText('Scan rollout')).toBeInTheDocument();
        expect(within(web).getAllByText('Web accessibility audit').length).toBeGreaterThanOrEqual(1);

        // A Not Started plan sits in the collapsed "Other plans" group until opened.
        expect(within(web).queryByText('Vendor outreach')).not.toBeInTheDocument();
        await userEvent.click(within(web).getByRole('button', { name: 'Show all 1' }));
        expect(within(web).getByText('Vendor outreach')).toBeInTheDocument();

        // Each plan name routes to the plan's detail view inside the app.
        const planLink = within(web).getByRole('link', { name: 'Scan rollout' });
        expect(planLink).toHaveAttribute('href', '/sfsu/dashboard/plans/pl2');
        expect(planLink).not.toHaveAttribute('target');

        // A row expands to its secondary detail.
        const planRow = within(web).getByRole('button', { name: /details for scan rollout/i });
        expect(planRow).toHaveAttribute('aria-expanded', 'false');
        await userEvent.click(planRow);
        expect(planRow).toHaveAttribute('aria-expanded', 'true');
        await waitFor(() => expect(within(web).getByText('Roll the scanner out to every site')).toBeVisible());

        // Status at a glance: Web has one Defined this year and none last year.
        const row = within(dialog).getByRole('row', { name: /^Web/ });
        expect(within(row).getByText('1 (0)')).toBeInTheDocument();
        expect(within(dialog).getByText(/1 of 2 success indicators have no status level/i)).toBeInTheDocument();

    }, 20000);

    it('loads saved report text, saves a box when it loses focus, and sends only what changed', async () => {
        const savedSummary = {
            report_identifier: '2025-2026-sfsu-psr',
            status: 'draft',
            executive_summary: 'Saved summary.',
            support_requested: null,
            areas: {
                web: { milestones: 'Saved web milestones.', testing: null, priorities: null },
                ins: { milestones: null, testing: null, priorities: null },
                pro: { milestones: null, testing: null, priorities: null },
            },
        };
        fetchCampusPlan.mockResolvedValueOnce({
            status: 'success',
            data: { ...PLAN_FIXTURE, presidents_summary: savedSummary },
        });
        savePresidentsSummary.mockResolvedValue({ status: 'success', data: savedSummary });
        renderPage();

        await userEvent.click(await screen.findByRole('button', { name: /open report/i }));
        const dialog = await screen.findByRole('dialog');

        // Saved text fills the boxes and nothing is dirty.
        const summaryBox = within(dialog).getByRole('textbox', { name: 'Executive Summary' });
        expect(summaryBox).toHaveValue('Saved summary.');
        const web = within(dialog).getByRole('region', { name: 'Web' });
        const milestonesBox = within(web).getByRole('textbox', { name: 'Milestones met' });
        expect(milestonesBox).toHaveValue('Saved web milestones.');
        expect(within(dialog).getByRole('status')).toHaveTextContent('All text saved');
        expect(within(dialog).getByRole('button', { name: 'Save' })).toBeDisabled();

        // Typing marks the box unsaved. Leaving the box saves that box alone.
        await userEvent.type(milestonesBox, ' More.');
        expect(within(dialog).getByRole('status')).toHaveTextContent('1 unsaved text box');
        await userEvent.tab();
        await waitFor(() => expect(savePresidentsSummary).toHaveBeenCalledTimes(1));
        expect(savePresidentsSummary).toHaveBeenCalledWith('2025-2026-sfsu', {
            areas: { web: { milestones: 'Saved web milestones. More.' } },
        });
        await waitFor(() => expect(within(dialog).getByRole('status')).toHaveTextContent('All text saved'));

        // A failed save keeps the text and says so. The Save button retries.
        savePresidentsSummary.mockRejectedValueOnce(new Error('offline'));
        await userEvent.type(summaryBox, ' Edited.');
        await userEvent.tab();
        await waitFor(() => expect(within(dialog).getByRole('status')).toHaveTextContent(/could not save/i));
        expect(summaryBox).toHaveValue('Saved summary. Edited.');
        await userEvent.click(within(dialog).getByRole('button', { name: 'Save' }));
        await waitFor(() => expect(savePresidentsSummary).toHaveBeenLastCalledWith('2025-2026-sfsu', {
            executive_summary: 'Saved summary. Edited.',
        }));
        await waitFor(() => expect(within(dialog).getByRole('status')).toHaveTextContent('All text saved'));
    }, 20000);

    it('lists ideas under the text box they belong to and hides them all with one toggle', async () => {
        const summary = {
            report_identifier: '2025-2026-sfsu-psr',
            status: 'draft',
            executive_summary: null,
            support_requested: null,
            areas: {
                web: { milestones: null, testing: null, priorities: null },
                ins: { milestones: null, testing: null, priorities: null },
                pro: { milestones: null, testing: null, priorities: null },
            },
            suggestions: [
                {
                    unique_id: 'sg1', section: 'web.milestones', idea: 'The template remediation.', basis: null,
                    sources: [{ label: 'Plan', unique_id: 'pl9', name: 'Remediate campus templates', date: '2026-03-04' }],
                },
                {
                    unique_id: 'sg2', section: 'support_requested', idea: 'A second remediation position.',
                    basis: 'Raised when the group discussed the backlog.',
                    sources: [{ label: 'MeetingMinutes', unique_id: 'mm1', name: 'Web working group', date: '2026-10-07' }],
                },
            ],
        };
        fetchCampusPlan.mockResolvedValueOnce({
            status: 'success',
            data: { ...PLAN_FIXTURE, presidents_summary: summary },
        });
        window.localStorage.clear();
        renderPage();

        await userEvent.click(await screen.findByRole('button', { name: /open report/i }));
        const dialog = await screen.findByRole('dialog');

        // The Web milestones idea sits in the Web section and links to its plan.
        const web = within(dialog).getByRole('region', { name: 'Web' });
        const webIdeas = within(web).getByRole('list', { name: 'Ideas for Milestones met' });
        expect(within(webIdeas).getByText('The template remediation.')).toBeInTheDocument();
        expect(within(webIdeas).getByRole('link', { name: 'Remediate campus templates' }))
            .toHaveAttribute('href', '/sfsu/dashboard/plans/pl9');

        // The minutes idea shows its basis and names the meeting, with no link.
        const support = within(dialog).getByRole('list', { name: 'Ideas for Support Requested from Leadership' });
        expect(within(support).getByText('A second remediation position.')).toBeInTheDocument();
        expect(within(support).getByText('Raised when the group discussed the backlog.')).toBeInTheDocument();
        expect(within(support).getByText(/Web working group \(2026-10-07\)/)).toBeInTheDocument();
        expect(within(support).queryByRole('link')).not.toBeInTheDocument();

        // A box with no ideas shows no ideas list.
        expect(within(dialog).queryByRole('list', { name: 'Ideas for Executive Summary' })).not.toBeInTheDocument();

        // One toggle hides every idea, and the choice is remembered.
        await userEvent.click(within(dialog).getByRole('button', { name: 'Hide ideas (2)' }));
        expect(within(dialog).queryByText('The template remediation.')).not.toBeInTheDocument();
        expect(within(dialog).queryByText('A second remediation position.')).not.toBeInTheDocument();
        expect(window.localStorage.getItem('ati.presidentsReport.showIdeas')).toBe('false');
        await userEvent.click(within(dialog).getByRole('button', { name: 'Show ideas (2)' }));
        expect(within(dialog).getByText('The template remediation.')).toBeInTheDocument();
    }, 20000);

    it('shows the Create Campus Plan button when the GET returns 404', async () => {
        const err = new Error('Request failed with status code 404');
        err.response = { status: 404 };
        fetchCampusPlan.mockRejectedValueOnce(err);

        renderPage();

        expect(await screen.findByRole('button', { name: /create campus plan/i })).toBeInTheDocument();
        expect(screen.getByText(/no plan exists yet for sfsu in 2025-2026/i)).toBeInTheDocument();
    });

    it('shows a generic error message for non-404 failures', async () => {
        fetchCampusPlan.mockRejectedValueOnce(new Error('Network unreachable'));
        renderPage();

        expect(await screen.findByText(/error: network unreachable/i)).toBeInTheDocument();
    });

    it('clicking Create Campus Plan POSTs and re-fetches, then renders the new plan', async () => {
        const notFoundErr = new Error('not found');
        notFoundErr.response = { status: 404 };
        fetchCampusPlan
            .mockRejectedValueOnce(notFoundErr)
            .mockResolvedValueOnce({ status: 'success', data: PLAN_FIXTURE });
        createCampusPlan.mockResolvedValueOnce({
            status: 'success',
            data: { plan_identifier: '2025-2026-sfsu' },
        });

        renderPage();

        const createButton = await screen.findByRole('button', { name: /create campus plan/i });
        await userEvent.click(createButton);

        await waitFor(() => expect(createCampusPlan).toHaveBeenCalledWith('sfsu', '2025-2026'));
        // The re-fetched plan renders — Steering (and every other) card is present.
        expect(await screen.findByText('Steering')).toBeInTheDocument();
        expect(fetchCampusPlan).toHaveBeenCalledTimes(2);
    });

    it('renders the community-of-practice stack in each card people band, leads area on top', async () => {
        fetchCampusPlan.mockResolvedValueOnce({ status: 'success', data: PLAN_FIXTURE });
        fetchCommunitiesByWorkingGroup.mockResolvedValue({
            status: 'success',
            data: {
                items: [
                    {
                        working_group: 'Procurement',
                        abbreviation: 'pro',
                        communities: [
                            {
                                name: 'Procurement Community',
                                stake_count: 15,
                                leads: [
                                    { name: 'Sam Steward', title: 'Buyer II', campus: 'sfsu', active_campuses: ['sfsu'], note: null },
                                    { name: 'Kris Peer', title: 'Analyst', campus: 'csueb', active_campuses: ['csueb'], note: null },
                                    // Membership scoped to BOTH campuses — visible here at sfsu.
                                    { name: 'Dual Duty', title: 'SFBRN', campus: 'csueb', active_campuses: ['sfsu', 'csueb'], note: null },
                                    // No effective scope at all: a data gap stays visible.
                                    { name: 'Gap Case', title: 'Unlinked', campus: null, active_campuses: [], note: null },
                                ],
                            },
                            { name: 'Disability Services', stake_count: 2, leads: [] },
                            {
                                name: 'Library Community',
                                stake_count: 1,
                                leads: [{ name: 'Far Member', title: 'Librarian', campus: 'csueb', active_campuses: ['csueb'], note: null }],
                            },
                        ],
                        working_group_members: [],
                    },
                ],
            },
        });

        renderPage();
        await screen.findByRole('heading', { name: /^campus plan$/i });

        // The Procurement card's people band: COP boxes with stake chips + members.
        expect(await screen.findByText('Procurement Community')).toBeInTheDocument();
        expect(screen.getByText('15 stakes')).toBeInTheDocument();
        expect(screen.getByText(/Sam Steward/)).toBeInTheDocument();
        // Campus context: members not ACTIVE here are filtered out entirely —
        // a campus plan shows its own campus's roster, not the cross-campus community.
        expect(screen.queryByText(/Kris Peer/)).not.toBeInTheDocument();
        expect(screen.queryByText('csueb')).not.toBeInTheDocument();
        // A membership scoped to sfsu+csueb IS active here, home campus notwithstanding.
        expect(screen.getByText(/Dual Duty/)).toBeInTheDocument();
        // Empty effective scope = data gap, stays visible.
        expect(screen.getByText(/Gap Case/)).toBeInTheDocument();
        // Leaderless community shows the derive-via-working-group empty state.
        expect(screen.getByText('Disability Services')).toBeInTheDocument();
        expect(screen.getByText(/people derive from the working group/i)).toBeInTheDocument();
        // A community whose members are ALL elsewhere says so instead of listing them.
        expect(screen.getByText('Library Community')).toBeInTheDocument();
        expect(screen.queryByText(/Far Member/)).not.toBeInTheDocument();
        expect(screen.getByText(/no members at this campus/i)).toBeInTheDocument();
        // The leads area is its own labeled region (one per card), still showing Lee Lead.
        expect(screen.getAllByText('Leads')).toHaveLength(4);
        expect(screen.getByText('Lee Lead')).toBeInTheDocument();
    });
});
