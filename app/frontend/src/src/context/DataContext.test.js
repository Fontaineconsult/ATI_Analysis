// DataProvider loads the dashboard with Promise.allSettled. These tests pin the two
// failure rules: a full load resets a failed key to its empty value, and a refresh of
// the same campus and year keeps the last good value of a failed key.
import React, { useContext } from 'react';
import { render, screen, waitFor, act } from '@testing-library/react';

jest.mock('axios', () => ({
    __esModule: true,
    default: { get: jest.fn(), post: jest.fn() },
}));

jest.mock('../services/api/get', () => ({
    fetchPrimaryData: jest.fn(),
    fetchCurrentYearIndicator: jest.fn(),
    fetchTrends: jest.fn(),
    fetchAllImplementations: jest.fn(),
}));

jest.mock('./SettingsContext', () => ({
    useSettings: jest.fn(),
}));

const mockToast = jest.fn();
jest.mock('@chakra-ui/react', () => ({
    ...jest.requireActual('@chakra-ui/react'),
    useToast: () => mockToast,
}));

import {
    fetchPrimaryData, fetchCurrentYearIndicator, fetchTrends, fetchAllImplementations,
} from '../services/api/get';
import { useSettings } from './SettingsContext';
import { DataContext, DataProvider } from './DataContext';
import { WORKING_GROUP_LIST } from '../styles/workingGroupIdentity';

let ctx;
const Probe = () => {
    ctx = useContext(DataContext);
    return <div data-testid="loading">{String(ctx.loading)}</div>;
};

const renderProvider = () => render(<DataProvider><Probe /></DataProvider>);

const [FAILING_WG, OTHER_WG] = WORKING_GROUP_LIST;

beforeEach(() => {
    ctx = undefined;
    useSettings.mockReturnValue({ currentCampus: 'sfsu' });
    fetchPrimaryData.mockImplementation((slug) => Promise.resolve({ data: { slug, round: 1 } }));
    fetchCurrentYearIndicator.mockResolvedValue({ data: ['indicator'] });
    fetchTrends.mockResolvedValue({ data: { Web: [] } });
    fetchAllImplementations.mockResolvedValue({ status: { data: { Tool: [] } } });
});

test('one failed request leaves the rest of the dashboard loaded', async () => {
    fetchPrimaryData.mockImplementation((slug) => (
        slug === FAILING_WG.slug
            ? Promise.reject(new Error('Network Error'))
            : Promise.resolve({ data: { slug, round: 1 } })
    ));

    renderProvider();
    await waitFor(() => expect(screen.getByTestId('loading')).toHaveTextContent('false'));

    expect(ctx.data[FAILING_WG.dataKey]).toBeNull();
    expect(ctx.data[OTHER_WG.dataKey]).toEqual({ slug: OTHER_WG.slug, round: 1 });
    expect(ctx.data.indicators).toEqual(['indicator']);
    expect(ctx.data.implementations).toEqual({ Tool: [] });
    expect(ctx.error).toContain(FAILING_WG.name);
    expect(mockToast).toHaveBeenCalledTimes(1);
    expect(mockToast.mock.calls[0][0].status).toBe('error');
});

test('a full load with no failures raises no error', async () => {
    renderProvider();
    await waitFor(() => expect(screen.getByTestId('loading')).toHaveTextContent('false'));

    WORKING_GROUP_LIST.forEach((w) => {
        expect(ctx.data[w.dataKey]).toEqual({ slug: w.slug, round: 1 });
    });
    expect(ctx.error).toBeNull();
    expect(mockToast).not.toHaveBeenCalled();
});

test('a failed refresh keeps the last good value', async () => {
    renderProvider();
    await waitFor(() => expect(screen.getByTestId('loading')).toHaveTextContent('false'));

    fetchPrimaryData.mockImplementation((slug) => (
        slug === FAILING_WG.slug
            ? Promise.reject(new Error('Network Error'))
            : Promise.resolve({ data: { slug, round: 2 } })
    ));
    fetchAllImplementations.mockRejectedValue(new Error('Network Error'));

    await act(async () => { await ctx.refreshImplementations(); });

    expect(ctx.data[FAILING_WG.dataKey]).toEqual({ slug: FAILING_WG.slug, round: 1 });
    expect(ctx.data[OTHER_WG.dataKey]).toEqual({ slug: OTHER_WG.slug, round: 2 });
    expect(ctx.data.implementations).toEqual({ Tool: [] });
    expect(mockToast).toHaveBeenCalledTimes(1);
});
