/**
 * RTL test for CopyFullReportButton: it fetches each goal on the page through the
 * DataContext report cache, builds the plain text, and hands it to copyPlainText.
 */
import React from 'react';
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { ChakraProvider } from '@chakra-ui/react';
import { MemoryRouter, Route, Routes } from 'react-router-dom';

jest.mock('axios', () => ({
    __esModule: true,
    default: { get: jest.fn(), post: jest.fn(), put: jest.fn() },
}));

jest.mock('../../../services/utils/copyToClipboard', () => ({
    __esModule: true,
    copyPlainText: jest.fn(),
}));

import { copyPlainText } from '../../../services/utils/copyToClipboard';
import { DataContext } from '../../../context/DataContext';
import CopyFullReportButton from './CopyFullReportButton';

const TREE = {
    web: {
        workingGroup: 'Web',
        goals: [{
            goal: { properties: { goal_number: 1, name: 'First goal', goal: 'Goal text.' } },
            indicators: [{ indicator: { properties: { composite_key: '1.2-web' } } }],
        }],
    },
};

const GOAL_PAYLOAD = {
    indicators: {
        '1.2-web': {
            indicator: { composite_key: '1.2-web', goal_number: 1, goal_name: 'First goal', success_indicator: 'Top pages meet WCAG 2.1 AA.', working_group: 'Web' },
            year: '2025-2026',
            campus: { abbreviation: 'sfsu', name: 'San Francisco State University' },
            status: { status_level: 'Defined' },
            yse: {},
            people: { implementers: [] },
        },
    },
};

const renderButton = ({ getOrFetchReport, filterState, shown = 1, total = 1 }) => render(
    <ChakraProvider>
        <DataContext.Provider value={{ selectedYear: '2025-2026', getOrFetchReport }}>
                <MemoryRouter initialEntries={['/sfsu/dashboard/reports']}>
                    <Routes>
                        <Route
                            path="/:campus/dashboard/reports"
                            element={<CopyFullReportButton data={TREE} filterState={filterState} shown={shown} total={total} />}
                        />
                    </Routes>
                </MemoryRouter>
        </DataContext.Provider>
    </ChakraProvider>,
);

describe('CopyFullReportButton', () => {
    beforeEach(() => {
        // CRA's resetMocks wipes factory implementations between tests.
        copyPlainText.mockResolvedValue('text');
    });

    it('fetches each goal through the shared cache key and copies the full text', async () => {
        const getOrFetchReport = jest.fn().mockResolvedValue(GOAL_PAYLOAD);
        renderButton({ getOrFetchReport });

        await userEvent.click(screen.getByRole('button', { name: /copy full report/i }));

        await waitFor(() => expect(copyPlainText).toHaveBeenCalledTimes(1));
        expect(getOrFetchReport).toHaveBeenCalledWith('web|1|2025-2026|sfsu', expect.any(Function));
        const text = copyPlainText.mock.calls[0][0];
        expect(text).toContain('ATI SUCCESS INDICATORS REPORT');
        expect(text).toContain('San Francisco State University · 2025-2026');
        expect(text).toContain('Top pages meet WCAG 2.1 AA.');
    });

    it('labels itself as filtered and names the filters in the copy', async () => {
        const getOrFetchReport = jest.fn().mockResolvedValue(GOAL_PAYLOAD);
        renderButton({
            getOrFetchReport,
            filterState: { attention: [], status: ['Defined'], trend: [], community: [], q: '' },
            shown: 1,
            total: 40,
        });

        await userEvent.click(screen.getByRole('button', { name: /copy filtered report \(1 of 40\)/i }));

        await waitFor(() => expect(copyPlainText).toHaveBeenCalledTimes(1));
        expect(copyPlainText.mock.calls[0][0]).toContain('Filtered: 1 of 40 indicators. Active filters: Status: Defined');
    });

    it('still copies when a goal fails, marking the missing indicator', async () => {
        const getOrFetchReport = jest.fn().mockRejectedValue(new Error('Network Error'));
        renderButton({ getOrFetchReport });

        await userEvent.click(screen.getByRole('button', { name: /copy full report/i }));

        await waitFor(() => expect(copyPlainText).toHaveBeenCalledTimes(1));
        expect(copyPlainText.mock.calls[0][0]).toContain('1.2-web: the report could not be loaded (Network Error).');
    });
});
