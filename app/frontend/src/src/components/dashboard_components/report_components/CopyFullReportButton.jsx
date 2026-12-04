import React, { useContext, useState } from 'react';
import { useParams } from 'react-router-dom';
import { Button, useToast } from '@chakra-ui/react';
import { CopyIcon } from '@chakra-ui/icons';

import { DataContext } from '../../../context/DataContext';
import { fetchGoalReport } from '../../../services/api/get';
import {
    buildFullReportPlainText,
    goalCacheKey,
    goalRequests,
    reportOutline,
} from '../../../services/utils/fullReportExport';
import { copyPlainText } from '../../../services/utils/copyToClipboard';
import { buildChips } from './ReportFilterBar';

// Goal fetches run a few at a time. Each /report/goal call builds a full payload for
// every indicator in the goal, and a burst of them is what reset HTTP/2 streams before.
const CONCURRENCY = 3;

async function runPool(items, worker) {
    let next = 0;
    const lanes = Array.from({ length: Math.min(CONCURRENCY, items.length) }, async () => {
        while (next < items.length) {
            const item = items[next];
            next += 1;
            // eslint-disable-next-line no-await-in-loop
            await worker(item);
        }
    });
    await Promise.all(lanes);
}

const NO_HANDLERS = {
    onSearch: () => {}, onToggleAttention: () => {}, onToggleStatus: () => {},
    onToggleTrend: () => {}, onToggleCommunity: () => {},
};

/**
 * Copies the whole View Reports page as plain text: every indicator the page lists,
 * each as its full report. Replaces the retired /dashboard/report-overview page.
 *
 * Reads the same /report/goal payloads the View report reads, through the same
 * DataContext cache, so goals already opened cost nothing and goals fetched here make
 * the View report open instantly afterwards.
 *
 * Props:
 *   data          the tree the tables render (filtered), so the copy matches the screen
 *   filterState   useReportFilters state, named in the copy's header when narrowed
 *   shown, total  indicator counts for the header
 */
export default function CopyFullReportButton({ data, filterState, shown, total, ...props }) {
    const toast = useToast();
    const { campus } = useParams();
    const { selectedYear, getOrFetchReport } = useContext(DataContext);
    const [busy, setBusy] = useState(false);

    const filterLabels = filterState ? buildChips(filterState, NO_HANDLERS).map((c) => c.label) : [];
    const filtered = filterLabels.length > 0;

    const handleCopy = async () => {
        const outline = reportOutline(data);
        const requests = goalRequests(outline);
        if (!requests.length) {
            toast({ title: 'Nothing to copy', description: 'No indicators are listed on the page.', status: 'info', duration: 3000, isClosable: true });
            return;
        }
        setBusy(true);
        const payloads = new Map();
        try {
            await runPool(requests, async ({ code, goalNumber }) => {
                const key = goalCacheKey(code, goalNumber, selectedYear, campus);
                try {
                    const goal = await getOrFetchReport(key, async () => {
                        const resp = await fetchGoalReport(goalNumber, code, selectedYear, campus);
                        return resp?.data || null;
                    });
                    payloads.set(`${code}|${goalNumber}`, goal);
                } catch (e) {
                    payloads.set(`${code}|${goalNumber}`, new Error(e?.response?.data?.error || e?.message || 'request failed'));
                }
            });

            const firstReport = [...payloads.values()]
                .filter((p) => p && !(p instanceof Error))
                .flatMap((p) => Object.values(p.indicators || {}))[0];

            const { text, indicatorCount, missing } = buildFullReportPlainText({
                outline,
                goalPayload: (code, goalNumber) => payloads.get(`${code}|${goalNumber}`) ?? null,
                campus,
                campusName: firstReport?.campus?.name,
                year: selectedYear,
                origin: window.location.origin,
                filterLabels,
                counts: filtered ? { shown, total } : undefined,
            });

            await copyPlainText(text);
            toast({
                title: missing.length ? 'Report copied with gaps' : 'Report copied',
                description: `${indicatorCount} indicator report${indicatorCount === 1 ? '' : 's'} copied as plain text.`
                    + (missing.length ? ` ${missing.length} could not be loaded and are marked in the text.` : ''),
                status: missing.length ? 'warning' : 'success',
                duration: missing.length ? 6000 : 3500,
                isClosable: true,
            });
        } catch (e) {
            toast({
                title: 'Copy failed',
                description: 'Could not write to the clipboard. Click the page and try again.',
                status: 'error', duration: 4000, isClosable: true,
            });
        } finally {
            setBusy(false);
        }
    };

    return (
        <Button
            size="sm"
            variant="outline"
            colorScheme="teal"
            leftIcon={<CopyIcon />}
            isLoading={busy}
            loadingText="Copying report…"
            onClick={handleCopy}
            title={filtered
                ? `Copy the ${shown} indicators the filters show, each as its full report, as plain text`
                : 'Copy every indicator on this page, each as its full report, as plain text'}
            {...props}
        >
            {filtered ? `Copy filtered report (${shown} of ${total})` : 'Copy full report'}
        </Button>
    );
}
