import React, { createContext, useState, useEffect, useRef, useCallback } from 'react';
import {fetchPrimaryData, fetchCurrentYearIndicator, fetchTrends, fetchAllImplementations} from '../services/api/get';
import { useToast } from '@chakra-ui/react';
import {year_difference} from "../services/utils/tools";
import { useSettings } from './SettingsContext';
import { WORKING_GROUP_LIST, SLUG_TO_DATAKEY, makeInitialWgState } from '../styles/workingGroupIdentity';
import { createResourceStore } from './resourceStore';

// Slug -> DataContext state key, derived from the WG single-source-of-truth. Keeps the
// passthrough fallback so an unknown slug maps to itself, exactly as before.
const transformWorkingGroup = (workingGroup) => SLUG_TO_DATAKEY[workingGroup] || workingGroup;

// Create a context
export const DataContext = createContext();

// DataProvider component to wrap the app
export const DataProvider = ({ children }) => {
    const { currentCampus } = useSettings();

    const [data, setData] = useState({
        ...makeInitialWgState(),   // { web: null, instructionalMaterials: null, procurement: null }
        indicators: null,
        implementations: {}
    });
    const [loading, setLoading] = useState(true);
    const [updating, setUpdating] = useState(false);
    const [error, setError] = useState(null);
    const [selectedYear, setSelectedYear] = useState('2025-2026');

    // Add a simple version counter to force re-renders
    const [dataVersion, setDataVersion] = useState(0);

    // ----------------------------------------------------------------- //
    // Shared resource cache                                              //
    // ----------------------------------------------------------------- //
    //
    // ONE keyed store behind every cached read in the app (see resourceStore.js).
    // It exists because fetched data held in a component's useState dies with
    // the route: the Documentation index (2.6 MB) was refetched on every visit
    // to the area, and twice per visit in development, because StrictMode
    // double-invokes effects.
    //
    // The store lives in a ref, so it survives route unmounts and writing to it
    // re-renders nobody. `resourceVersion` is the only state: bumped on
    // invalidation — which is rare, since it follows a mutation — and it is what
    // tells mounted subscribers to re-read.
    //
    // Keys are namespaced ('report:...', 'plan:...', 'documentation:...'). The
    // report and campus-plan helpers below are thin views over this one store.
    // They used to be two hand-rolled copies of it, which is how the
    // Documentation area came to have neither.
    const storeRef = useRef(null);
    if (storeRef.current === null) storeRef.current = createResourceStore();
    const store = storeRef.current;

    const [resourceVersion, setResourceVersion] = useState(0);
    const bump = useCallback(() => setResourceVersion((v) => v + 1), []);

    /** Synchronous read. undefined means "not cached", which is deliberately
     *  distinct from a cached null — subscribers use it to paint immediately on
     *  a revisit instead of flashing a spinner. */
    const peekResource = useCallback((key) => store.peek(key), [store]);
    const setResource = useCallback((key, value) => store.set(key, value), [store]);
    const getOrFetchResource = useCallback(
        (key, fetcher) => store.getOrFetch(key, fetcher), [store],
    );
    const invalidateResource = useCallback((key) => {
        store.invalidate(key);
        bump();
    }, [store, bump]);
    const invalidateResourcePrefix = useCallback((prefix) => {
        store.invalidatePrefix(prefix);
        bump();
    }, [store, bump]);

    // The activity surface, for useIsFetching. Passed through as the store's own
    // functions rather than mirrored into state: a subscriber that wants to know
    // about in-flight requests subscribes to them directly, so the rest of the
    // context does not re-render every time one starts or finishes.
    const subscribeResources = useCallback((listener) => store.subscribe(listener), [store]);
    const inflightCount = useCallback((prefix) => store.inflightCount(prefix), [store]);

    // --- Report cache: a view over the store, keyed report:<group|goal|year|campus>.
    // Names and signatures are unchanged from when this was its own pair of refs,
    // because ApprovalPage, SingleReportMasterContainer and their tests bind to them.
    const getCachedReport = useCallback((key) => peekResource(`report:${key}`), [peekResource]);
    const setCachedReport = useCallback(
        (key, value) => setResource(`report:${key}`, value), [setResource],
    );
    const invalidateReport = useCallback(
        (key) => invalidateResource(`report:${key}`), [invalidateResource],
    );
    const clearReportCache = useCallback(
        () => invalidateResourcePrefix('report:'), [invalidateResourcePrefix],
    );
    const getOrFetchReport = useCallback(
        (key, fetcher) => getOrFetchResource(`report:${key}`, fetcher), [getOrFetchResource],
    );

    // --- Campus-plan cache: same, keyed plan:<abbrev|year>.
    const getCachedCampusPlan = useCallback((key) => peekResource(`plan:${key}`), [peekResource]);
    const setCachedCampusPlan = useCallback(
        (key, value) => setResource(`plan:${key}`, value), [setResource],
    );
    const invalidateCampusPlan = useCallback(
        (key) => invalidateResource(`plan:${key}`), [invalidateResource],
    );
    const getOrFetchCampusPlan = useCallback(
        (key, fetcher) => getOrFetchResource(`plan:${key}`, fetcher), [getOrFetchResource],
    );

    const toast = useToast();

    useEffect(() => {
        // Don't load data until campus is set
        if (currentCampus) {
            loadData();
        }
    }, [selectedYear, currentCampus]);

    // Run every fetch at once and keep the ones that succeed. Promise.all failed the
    // whole load when any one request failed, which left the dashboard empty. Each
    // request is { key, label, run, pick, empty }: pick turns a response into the state
    // value, and empty is the value the key starts with.
    //
    // onFailure says what a failed key gets. 'reset' sets it to empty, for a full load
    // after a campus or year change, so the page never shows one campus's data next to
    // another's. 'keep' leaves the key out of the update, for a refresh of the same
    // campus and year, so the last good value stays on screen.
    const settleRequests = async (requests, onFailure) => {
        const outcomes = await Promise.allSettled(requests.map((r) => r.run()));
        const update = {};
        const failures = [];
        outcomes.forEach((outcome, i) => {
            const { key, label, pick, empty } = requests[i];
            if (outcome.status === 'fulfilled') {
                update[key] = pick(outcome.value);
            } else {
                failures.push({ label, message: outcome.reason?.message || String(outcome.reason) });
                if (onFailure === 'reset') update[key] = empty;
            }
        });
        return { update, failures };
    };

    const reportFailures = (title, failures) => {
        if (failures.length === 0) return;
        const description = failures.map((f) => `${f.label}: ${f.message}`).join('\n');
        setError(description);
        toast({
            title,
            description: `${failures.length} of the dashboard requests failed. ${description}`,
            status: "error",
            duration: 6000,
            isClosable: true,
        });
    };

    const pickImplementations = (res) => res.status?.data || res.data || {};

    const workingGroupRequests = () => WORKING_GROUP_LIST.map((w) => ({
        key: w.dataKey,
        label: w.name,
        run: () => fetchPrimaryData(w.slug, selectedYear, currentCampus),
        pick: (res) => res.data,
        empty: null,
    }));

    const implementationsRequest = () => ({
        key: 'implementations',
        label: 'Implementations',
        run: () => fetchAllImplementations(),
        pick: pickImplementations,
        empty: {},
    });

    const loadData = async () => {
        setLoading(true);
        try {
            const { update, failures } = await settleRequests([
                ...workingGroupRequests(),
                { key: 'indicators', label: 'Indicators', run: () => fetchCurrentYearIndicator(selectedYear), pick: (res) => res.data, empty: null },
                { key: 'yoyTrends', label: 'Trends', run: () => fetchTrends(year_difference(selectedYear), selectedYear, currentCampus), pick: (res) => res.data, empty: undefined },
                implementationsRequest(),
            ], 'reset');

            setData((prevData) => ({ ...prevData, ...update }));
            if (failures.length === 0) setError(null);
            reportFailures("Some dashboard data did not load.", failures);

            // Increment version to trigger re-renders
            setDataVersion(v => v + 1);
        } finally {
            setLoading(false);
        }
    };

    const loadSingleWorkingGroupData = async (workingGroup) => {
        const dataKey = transformWorkingGroup(workingGroup);
        try {
            setUpdating(true);
            const groupData = await fetchPrimaryData(workingGroup, selectedYear, currentCampus);

            setData((prevData) => ({
                ...prevData,
                [dataKey]: groupData.data,
            }));

            // A mutation just happened — drop cached reports so the next View refetches.
            clearReportCache();

            // Increment version to trigger re-renders
            setDataVersion(v => v + 1);

        } catch (err) {
            setError(err.message);
            toast({
                title: `Error updating ${workingGroup} data.`,
                description: err.message,
                status: "error",
                duration: 3000,
                isClosable: true,
            });
        } finally {
            setUpdating(false);
        }
    };

    const refreshIndicators = async () => {
        try {
            setUpdating(true);
            const indicatorsData = await fetchCurrentYearIndicator(selectedYear);

            setData((prevData) => ({
                ...prevData,
                indicators: indicatorsData.data,
            }));

            // Increment version to trigger re-renders
            setDataVersion(v => v + 1);
        } catch (err) {
            toast({
                title: "Error refreshing indicators data.",
                description: err.message,
                status: "error",
                duration: 3000,
                isClosable: true,
            });
        } finally {
            setUpdating(false);
        }
    };

    const updateYear = (newYear) => {
        setSelectedYear(newYear);
        toast({
            title: `Year changed to ${newYear}`,
            status: "info",
            duration: 2000,
            isClosable: true,
        });
    };

    const refreshImplementations = async () => {
        try {
            setUpdating(true);
            const { update, failures } = await settleRequests([
                ...workingGroupRequests(),
                implementationsRequest(),
            ], 'keep');

            setData((prevData) => ({ ...prevData, ...update }));

            // A mutation just happened, so drop cached reports and the next View refetches.
            clearReportCache();

            // Increment version to trigger re-renders
            setDataVersion(v => v + 1);
            reportFailures("Some implementation data did not refresh.", failures);
        } finally {
            setUpdating(false);
        }
    };

    return (
        <DataContext.Provider value={{
            data,
            loading,
            updating,
            error,
            selectedYear,
            updateYear,
            loadSingleWorkingGroupData,
            refreshIndicators,
            refreshImplementations,
            dataVersion,
            peekResource,
            getOrFetchResource,
            invalidateResource,
            invalidateResourcePrefix,
            subscribeResources,
            inflightCount,
            resourceVersion,
            getCachedReport,
            setCachedReport,
            invalidateReport,
            clearReportCache,
            getOrFetchReport,
            getCachedCampusPlan,
            setCachedCampusPlan,
            invalidateCampusPlan,
            getOrFetchCampusPlan
        }}>
            {children}
        </DataContext.Provider>
    );
}

export default DataProvider;
