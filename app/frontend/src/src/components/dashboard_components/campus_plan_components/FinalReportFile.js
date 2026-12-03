import React, { useRef, useState } from 'react';
import { Alert, AlertIcon, Button, HStack, Link, Text, VisuallyHidden, VStack } from '@chakra-ui/react';

import {
    attachPresidentsFinalReport,
    removePresidentsFinalReport,
    uploadFile,
} from '../../../services/api/post';

// The finished President's Summary Report as the campus sends it: the exported .docx
// or the PDF made from it. Bytes go to the file store (POST /files), then the returned
// key is recorded on the report (has_final_report). The server checks the type too.
export const FINAL_REPORT_ACCEPT = '.docx,.pdf';

/** The stored file's download URL, forced to download instead of opening in the tab. */
export function downloadHref(file) {
    if (!file?.download_url) return null;
    const url = file.download_url;
    return `${url}${url.includes('?') ? '&' : '?'}download=1`;
}

function formatSize(bytes) {
    if (bytes == null) return null;
    if (bytes < 1024) return `${bytes} B`;
    if (bytes < 1024 * 1024) return `${Math.round(bytes / 1024)} KB`;
    return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

/**
 * Upload, download, replace or remove the final report file of one campus plan.
 *
 * Props:
 *   planIdentifier  the CampusPlan identifier
 *   academicYear    shown in the empty state
 *   finalReport     presidents_summary.final_report (a Document with `file`), or null
 *   onChange        called with the updated presidents_summary after a write
 */
export default function FinalReportFile({ planIdentifier, academicYear, finalReport, onChange }) {
    const inputRef = useRef(null);
    const [busy, setBusy] = useState(false);
    const [error, setError] = useState(null);
    const file = finalReport?.file;

    const pick = () => inputRef.current?.click();

    const onFile = async (event) => {
        const chosen = event.target.files?.[0];
        event.target.value = '';           // picking the same file again still fires
        if (!chosen) return;
        setBusy(true);
        setError(null);
        try {
            const uploaded = await uploadFile(chosen);
            const res = await attachPresidentsFinalReport(planIdentifier, uploaded);
            onChange?.(res.data);
        } catch (e) {
            setError(e?.response?.data?.error || 'The file could not be uploaded.');
        } finally {
            setBusy(false);
        }
    };

    const onRemove = async () => {
        setBusy(true);
        setError(null);
        try {
            const res = await removePresidentsFinalReport(planIdentifier);
            onChange?.(res.data);
        } catch (e) {
            setError(e?.response?.data?.error || 'The file could not be removed.');
        } finally {
            setBusy(false);
        }
    };

    return (
        <VStack align="stretch" spacing={2}>
            <VisuallyHidden>
                <input
                    ref={inputRef}
                    type="file"
                    accept={FINAL_REPORT_ACCEPT}
                    onChange={onFile}
                    aria-label="Final report file (.docx or .pdf)"
                    tabIndex={-1}
                />
            </VisuallyHidden>

            {file ? (
                <HStack spacing={3} wrap="wrap">
                    <Link href={downloadHref(file)} color="teal.700" fontSize="sm" fontWeight="semibold"
                          download={file.original_filename || undefined}>
                        Download {finalReport.name || file.original_filename || 'final report'}
                    </Link>
                    <Text fontSize="xs" color="gray.600">
                        {[formatSize(file.size), file.uploaded_date && `uploaded ${file.uploaded_date}`]
                            .filter(Boolean).join(' · ')}
                    </Text>
                </HStack>
            ) : (
                <Alert status="warning" borderRadius="md" fontSize="sm" py={2}>
                    <AlertIcon />
                    No final report uploaded for {academicYear}.
                </Alert>
            )}

            <HStack spacing={2}>
                <Button size="xs" variant="outline" colorScheme="teal" onClick={pick} isLoading={busy}
                        loadingText="Uploading">
                    {file ? 'Replace final report' : 'Upload final report'}
                </Button>
                {file && (
                    <Button size="xs" variant="ghost" colorScheme="red" onClick={onRemove} isDisabled={busy}>
                        Remove
                    </Button>
                )}
                <Text fontSize="xs" color="gray.600">.docx or .pdf</Text>
            </HStack>

            {error && (
                <Alert status="error" borderRadius="md" fontSize="sm" py={2} role="alert">
                    <AlertIcon />
                    {error}
                </Alert>
            )}
        </VStack>
    );
}
