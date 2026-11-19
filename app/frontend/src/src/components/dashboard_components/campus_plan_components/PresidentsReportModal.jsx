import React, { createContext, useContext, useId, useMemo, useRef, useState } from 'react';
import { Link as RouterLink } from 'react-router-dom';
import {
    Accordion,
    AccordionButton,
    AccordionIcon,
    AccordionItem,
    AccordionPanel,
    Alert,
    AlertIcon,
    Badge,
    Box,
    Button,
    Flex,
    FormControl,
    FormHelperText,
    FormLabel,
    Grid,
    GridItem,
    Heading,
    HStack,
    Link,
    Modal,
    ModalBody,
    ModalCloseButton,
    ModalContent,
    ModalFooter,
    ModalHeader,
    ModalOverlay,
    Table,
    Tbody,
    Td,
    Text,
    Textarea,
    Th,
    Thead,
    Tr,
    VisuallyHidden,
    VStack,
} from '@chakra-ui/react';

import { STATUS_LEVELS_ORDER, getStatusTextColor } from '../../../services/utils/statusColors';
import { getPlanStatusColorScheme, getPlanStatusLabel } from '../../../styles/planStatusColors';
import StatusProgression from './StatusProgression';
import { getTrajectoryColorScheme, getTrajectoryLabel, latestTrajectory } from './campusPlanConfig';
import {
    MAX_TOP_PRIORITIES,
    REPORT_AREAS,
    REPORT_FIELDS,
    fieldsForArea,
    plansForReport,
    prioritizedForReport,
    statusAtAGlance,
    wgpForArea,
    areaDraftKey,
    dirtyDraftKeys,
    draftsFromSummary,
    fieldsPayload,
    readShowIdeas,
    SOURCE_LABELS,
    suggestionsBySection,
    writeShowIdeas,
} from './presidentsReportConfig';
import { savePresidentsSummary } from '../../../services/api/post';

// How many rows a group shows before the rest move behind "Show N more".
const GROUP_CAP = 4;

// The campus abbreviation the plan links are built from.
const CampusContext = createContext(null);

/**
 * Link to a plan's detail view, the same /dashboard/plans/:planId route the
 * campus plan's indicator rows use (IndicatorRow companion plans).
 */
function PlanLink({ plan, children, ...rest }) {
    const campus = useContext(CampusContext);
    if (!campus || !plan?.unique_id) return <Text as="span" {...rest}>{children}</Text>;
    return (
        <Link
            as={RouterLink}
            to={`/${campus}/dashboard/plans/${plan.unique_id}`}
            color="teal.700"
            fontWeight="medium"
            _hover={{ textDecoration: 'underline' }}
            {...rest}
        >
            {children}
        </Link>
    );
}

/** A report section: the signature uppercase heading over a bordered block. */
function ReportSection({ title, accentColor = 'teal.500', children }) {
    const headingId = useId();
    return (
        <Box
            as="section"
            aria-labelledby={headingId}
            bg="white"
            borderWidth="1px"
            borderColor="gray.300"
            borderLeftWidth="4px"
            borderLeftColor={accentColor}
            borderRadius="lg"
            p={4}
        >
            <Heading as="h3" id={headingId} size="xs" color="teal.700" textTransform="uppercase" letterSpacing="wide" mb={3}>
                {title}
            </Heading>
            {children}
        </Box>
    );
}

// `hideLabel` keeps the label for assistive technology when the section heading already shows the same words.
// The report's ideas grouped by text box, plus whether the reader has them shown.
const IdeasContext = createContext({ bySection: {}, show: true });

/**
 * The ideas the /report-suggestions skill wrote for one text box. An idea is
 * something to pursue while writing, never text to paste, so each row shows the
 * idea, what it rests on, and a way to open the source.
 */
function IdeasList({ sectionKey, label }) {
    const { bySection, show } = useContext(IdeasContext);
    const ideas = bySection[sectionKey] || [];
    if (!show || ideas.length === 0) return null;
    return (
        <Box mt={2} borderWidth="1px" borderColor="purple.200" bg="purple.50" borderRadius="md" px={3} py={2}>
            <HStack spacing={2} mb={1.5}>
                <GroupLabel>Ideas</GroupLabel>
                <CountBadge count={ideas.length} />
            </HStack>
            <VStack as="ul" role="list" aria-label={`Ideas for ${label}`} listStyleType="none" m={0} p={0} align="stretch" spacing={2}>
                {ideas.map((idea) => (
                    <Box as="li" key={idea.unique_id}>
                        <Text fontSize="sm" color="gray.800" fontWeight="medium" lineHeight="1.4">{idea.idea}</Text>
                        {idea.basis && (
                            <Text fontSize="xs" color="gray.700" lineHeight="1.45" mt={0.5}>{idea.basis}</Text>
                        )}
                        <Flex as="ul" role="list" aria-label="Sources" listStyleType="none" m={0} p={0} mt={0.5}
                              columnGap={3} rowGap={0.5} flexWrap="wrap">
                            {(idea.sources || []).map((source) => (
                                <Text as="li" key={source.unique_id} fontSize="xs" color="gray.700">
                                    <Text as="span" fontWeight="bold">{SOURCE_LABELS[source.label] || source.label} </Text>
                                    {source.label === 'Plan'
                                        ? <PlanLink plan={source}>{source.name}</PlanLink>
                                        : source.name}
                                    {source.date ? ` (${source.date})` : ''}
                                </Text>
                            ))}
                        </Flex>
                    </Box>
                ))}
            </VStack>
        </Box>
    );
}

function ReportTextField({ field, value, onChange, onBlur, inputRef, hideLabel = false, rows, sectionKey }) {
    return (
        <FormControl>
            <FormLabel fontSize="sm" color="gray.700" fontWeight="semibold" mb={1} srOnly={hideLabel}>{field.label}</FormLabel>
            <Textarea
                ref={inputRef}
                size="sm"
                bg="white"
                rows={rows || field.rows}
                value={value}
                onChange={(e) => onChange(e.target.value)}
                onBlur={onBlur}
            />
            <FormHelperText fontSize="xs" color="gray.700" mt={1}>{field.help}</FormHelperText>
            {sectionKey && <IdeasList sectionKey={sectionKey} label={field.label} />}
        </FormControl>
    );
}

function GroupLabel({ children }) {
    return (
        <Text fontSize="xs" fontWeight="bold" color="gray.700" textTransform="uppercase" letterSpacing="wide">
            {children}
        </Text>
    );
}

function CountBadge({ count, redAtZero = false }) {
    return (
        <Badge
            colorScheme={redAtZero && count === 0 ? 'red' : 'teal'}
            variant="outline"
            bg="white"
            borderRadius="full"
            px={2}
            fontSize="2xs"
        >
            {count}
        </Badge>
    );
}

/** One line of secondary detail inside an expanded row. */
function DetailLine({ label, children }) {
    return (
        <Text fontSize="xs" color="gray.800" lineHeight="1.45">
            <Text as="span" fontWeight="bold" color="gray.700">{label} </Text>
            {children}
        </Text>
    );
}

/**
 * A graph node as an expandable row. The header carries what the report needs
 * at a glance and the panel carries the rest.
 *
 * `lead` is a title that is itself a link. It sits before the expand button,
 * outside it, because a link cannot nest in a button. The button then holds
 * only the rest of the header and the chevron.
 */
function NodeRow({ header, lead, children }) {
    return (
        <AccordionItem bg="gray.100" borderWidth="1px" borderColor="gray.300" borderRadius="md" overflow="hidden">
            <Flex as="h4" align="stretch">
                {lead && (
                    <Box flex="1" minW="0" pl={2.5} py={1.5} fontSize="sm">{lead}</Box>
                )}
                <AccordionButton
                    flex={lead ? '0 0 auto' : '1'}
                    w={lead ? 'auto' : undefined}
                    minW="0"
                    px={2.5}
                    py={1.5}
                    gap={2}
                    alignItems="flex-start"
                    textAlign="left"
                    _expanded={{ bg: 'gray.200' }}
                >
                    {header}
                    <AccordionIcon mt={0.5} color="gray.700" />
                </AccordionButton>
            </Flex>
            <AccordionPanel px={2.5} pt={2} pb={2.5} bg="white" borderTopWidth="1px" borderColor="gray.300">
                <VStack align="stretch" spacing={1.5}>{children}</VStack>
            </AccordionPanel>
        </AccordionItem>
    );
}

/**
 * A labelled group of rows. A group the report depends on shows its first
 * GROUP_CAP rows. A `collapsed` group shows none until the reader opens it.
 * Either way a disclosure button reveals the rest.
 */
function NodeGroup({ label, items, renderItem, emptyText, collapsed = false, redAtZero = false, noun = 'more' }) {
    const [open, setOpen] = useState(false);
    const panelId = useId();
    const visibleCount = collapsed ? 0 : GROUP_CAP;
    const shown = open ? items : items.slice(0, visibleCount);
    const hidden = items.length - visibleCount;

    // A collapsed group with nothing in it has nothing to disclose.
    if (collapsed && items.length === 0) return null;

    return (
        <Box>
            <HStack spacing={2} mb={1.5}>
                <GroupLabel>{label}</GroupLabel>
                <CountBadge count={items.length} redAtZero={redAtZero} />
            </HStack>
            {items.length === 0 && (
                <Text fontSize="sm" color="gray.700" fontStyle="italic">{emptyText}</Text>
            )}
            <Accordion allowMultiple id={panelId} display="flex" flexDirection="column" gap={1.5}>
                {shown.map(renderItem)}
            </Accordion>
            {hidden > 0 && (
                <Button
                    size="xs"
                    variant="outline"
                    colorScheme="teal"
                    bg="white"
                    mt={shown.length > 0 ? 1.5 : 0}
                    aria-expanded={open}
                    aria-controls={panelId}
                    onClick={() => setOpen((v) => !v)}
                >
                    {open && (collapsed ? 'Hide' : 'Show fewer')}
                    {!open && (collapsed ? `Show all ${hidden}` : `Show ${hidden} ${noun}`)}
                </Button>
            )}
        </Box>
    );
}

function PlanRow({ plan }) {
    const status = getPlanStatusLabel(plan);
    const title = plan.name || plan.description;
    return (
        <NodeRow
            lead={<PlanLink plan={plan}>{title}</PlanLink>}
            header={(
                <>
                    <Badge colorScheme={getPlanStatusColorScheme(plan)} fontSize="2xs" flexShrink={0} mt={0.5}>{status}</Badge>
                    <VisuallyHidden>Details for {title}</VisuallyHidden>
                </>
            )}
        >
            {plan.name && plan.description && <DetailLine label="Description">{plan.description}</DetailLine>}
            {plan.academic_year && <DetailLine label="Plan year">{plan.academic_year}</DetailLine>}
            {(plan.completed_date || plan.completed_year) && (
                <DetailLine label="Completed">{plan.completed_date || plan.completed_year}</DetailLine>
            )}
            {plan.completion_notes && <DetailLine label="Completion notes">{plan.completion_notes}</DetailLine>}
            {plan.abandoned_notes && <DetailLine label="Abandoned notes">{plan.abandoned_notes}</DetailLine>}
        </NodeRow>
    );
}

function IndicatorRow({ si }) {
    const companionPlans = si.companion_plans || [];
    const updates = si.progress?.updates || [];
    const latest = updates[0];
    const trajectory = latestTrajectory(si);
    return (
        <NodeRow
            header={(
                <>
                    <Box flex="1" minW="0">
                        <Text fontSize="xs" fontFamily="mono" color="gray.700">{si.composite_key}</Text>
                        <Text fontSize="sm" color="gray.800" noOfLines={2}>{si.success_indicator}</Text>
                    </Box>
                    <StatusProgression previousStatusLevel={si.previous_status_level} currentStatusLevel={si.status_level} />
                </>
            )}
        >
            <DetailLine label="Indicator">{si.success_indicator}</DetailLine>
            {companionPlans.length === 0 ? (
                <Text fontSize="xs" color="red.700" fontWeight="bold">No plan furthers this indicator.</Text>
            ) : (
                <Box>
                    <Text fontSize="xs" fontWeight="bold" color="gray.700" mb={1}>Plans</Text>
                    <VStack as="ul" role="list" listStyleType="none" m={0} p={0} align="stretch" spacing={1}>
                        {companionPlans.map((p) => (
                            <HStack as="li" key={p.unique_id} align="flex-start" spacing={2}>
                                <Box flex="1" fontSize="xs">
                                    <PlanLink plan={p} color="teal.700">{p.name || p.description}</PlanLink>
                                </Box>
                                <Badge colorScheme={getPlanStatusColorScheme(p)} fontSize="2xs" flexShrink={0}>
                                    {getPlanStatusLabel(p)}
                                </Badge>
                            </HStack>
                        ))}
                    </VStack>
                </Box>
            )}
            {latest ? (
                <Box>
                    <HStack spacing={2} mb={0.5}>
                        <Text fontSize="xs" fontWeight="bold" color="gray.700">
                            Latest of {updates.length} progress update{updates.length === 1 ? '' : 's'}
                        </Text>
                        {trajectory && (
                            <Badge colorScheme={getTrajectoryColorScheme(trajectory)} fontSize="2xs" textTransform="none">
                                {getTrajectoryLabel(trajectory)}
                            </Badge>
                        )}
                    </HStack>
                    <Text fontSize="xs" color="gray.800" lineHeight="1.45">
                        {latest.update_date}{latest.author_name ? `, ${latest.author_name}` : ''}. {latest.note}
                    </Text>
                </Box>
            ) : (
                <Text fontSize="xs" color="gray.700" fontStyle="italic">No progress updates.</Text>
            )}
        </NodeRow>
    );
}

function HeaderFact({ label, children }) {
    return (
        <Box minW="160px">
            <GroupLabel>{label}</GroupLabel>
            <Box fontSize="sm" color="gray.800">{children}</Box>
        </Box>
    );
}

function StatusGlanceTable({ plan }) {
    const { rows, total } = statusAtAGlance(plan);
    const cell = (current, previous) => `${current} (${previous})`;
    return (
        <Box>
            <Text fontSize="xs" color="gray.700" mb={2}>
                Number of success indicators at each status level this year, with the previous year in parentheses.
                The counts follow the graph until the report document is generated.
            </Text>
            <Box overflowX="auto">
                <Table size="sm" variant="simple">
                    <Thead>
                        <Tr>
                            <Th scope="col" color="gray.700">Priority area</Th>
                            {STATUS_LEVELS_ORDER.map((level) => (
                                <Th key={level} scope="col" isNumeric color={getStatusTextColor(level)}>{level}</Th>
                            ))}
                        </Tr>
                    </Thead>
                    <Tbody>
                        {rows.map((row) => (
                            <Tr key={row.area.slug}>
                                <Th scope="row" textTransform="none" fontSize="sm" color="gray.800" letterSpacing="normal">
                                    {row.area.name}
                                </Th>
                                {STATUS_LEVELS_ORDER.map((level) => (
                                    <Td key={level} isNumeric>{cell(row.current[level], row.previous[level])}</Td>
                                ))}
                            </Tr>
                        ))}
                        <Tr>
                            <Th scope="row" textTransform="none" fontSize="sm" color="gray.800" letterSpacing="normal">Total</Th>
                            {STATUS_LEVELS_ORDER.map((level) => (
                                <Td key={level} isNumeric fontWeight="bold">{cell(total.current[level], total.previous[level])}</Td>
                            ))}
                        </Tr>
                    </Tbody>
                </Table>
            </Box>
            {total.ungraded > 0 && (
                <Alert status="warning" borderRadius="md" fontSize="sm" py={2} mt={3}>
                    <AlertIcon />
                    {total.ungraded} of {total.indicatorCount} success indicators have no status level this year.
                    The table leaves them out.
                </Alert>
            )}
        </Box>
    );
}

// Each text field sits beside the graph nodes it draws on. Milestones pair with
// plans and top priorities pair with prioritized indicators. A field with no
// linked nodes (Web's testing statement) spans the full width.
const AREA_GRID = { base: '1fr', lg: 'minmax(0, 3fr) minmax(0, 2fr)' };

function AreaSection({ plan, area, drafts, setDraft, onBlur }) {
    const wgp = wgpForArea(plan, area);
    const plans = plansForReport(wgp);
    const prioritized = prioritizedForReport(wgp);
    const renderPlan = (p) => <PlanRow key={p.unique_id} plan={p} />;
    const renderIndicator = (si) => <IndicatorRow key={si.unique_id} si={si} />;

    const linkedNodes = {
        milestones: (
            <VStack align="stretch" spacing={3}>
                <NodeGroup
                    label="Plans in progress"
                    items={plans.inProgress}
                    renderItem={renderPlan}
                    emptyText="No plans in progress."
                    noun="more in progress"
                />
                <NodeGroup
                    label="Completed plans"
                    items={plans.completed}
                    renderItem={renderPlan}
                    emptyText="No completed plans this year."
                    redAtZero
                    noun="more completed"
                />
                <NodeGroup label="Other plans" items={plans.other} renderItem={renderPlan} collapsed />
            </VStack>
        ),
        priorities: (
            <VStack align="stretch" spacing={3}>
                <NodeGroup
                    label="Prioritized, below Established"
                    items={prioritized.needsWork}
                    renderItem={renderIndicator}
                    emptyText="No prioritized indicators are below Established."
                    redAtZero
                    noun="more below Established"
                />
                {prioritized.needsWork.length > MAX_TOP_PRIORITIES && (
                    <Text fontSize="xs" color="gray.700">The report takes up to {MAX_TOP_PRIORITIES} per area.</Text>
                )}
                <NodeGroup
                    label="Prioritized, Established or above"
                    items={prioritized.atOrAbove}
                    renderItem={renderIndicator}
                    collapsed
                />
            </VStack>
        ),
    };

    return (
        <ReportSection title={area.name} accentColor={area.accent}>
            {!wgp && (
                <Alert status="error" borderRadius="md" fontSize="sm" py={2} mb={3}>
                    <AlertIcon />
                    This campus plan has no {area.name} working group plan.
                </Alert>
            )}
            <Grid templateColumns={AREA_GRID} columnGap={5} rowGap={4}>
                {fieldsForArea(area).map((field) => {
                    const nodes = linkedNodes[field.key];
                    return (
                        <React.Fragment key={field.key}>
                            <GridItem colSpan={nodes ? 1 : { base: 1, lg: 2 }}>
                                <ReportTextField
                                    field={field}
                                    rows={nodes ? 7 : field.rows}
                                    value={drafts[areaDraftKey(area, field)] || ''}
                                    onChange={(value) => setDraft(areaDraftKey(area, field), value)}
                                    onBlur={onBlur}
                                    sectionKey={areaDraftKey(area, field)}
                                />
                            </GridItem>
                            {nodes && <GridItem>{nodes}</GridItem>}
                        </React.Fragment>
                    );
                })}
            </Grid>
        </ReportSection>
    );
}

/**
 * The President's Summary Report workspace: every text field the Chancellor's
 * Office template asks for, beside the graph nodes each field draws on.
 *
 * Each text box saves when it loses focus, and the footer's Save button saves
 * on demand. The text is stored on the plan's PresidentsSummaryReport and its
 * PriorityAreaSummary nodes (save_presidents_summary). `onSaved` receives the
 * saved summary so the container can merge it into the loaded plan.
 */
function PresidentsReportModal({ isOpen, onClose, plan, onSaved }) {
    // `saved` is the text the server holds and `drafts` is the text in the boxes.
    // Both start from the summary on the plan payload. The container keys this
    // component by plan, so a campus or year switch starts over.
    const [saved, setSaved] = useState(() => draftsFromSummary(plan?.presidents_summary));
    const [drafts, setDrafts] = useState(saved);
    const [saveState, setSaveState] = useState('idle'); // 'idle' | 'saving' | 'error'
    const firstFieldRef = useRef(null);

    // Refs give the save routine the latest text. A blur fires in the same tick
    // as the last keystroke, before a re-render would refresh a closure.
    const draftsRef = useRef(drafts);
    const savedRef = useRef(saved);
    const inFlightRef = useRef(false);
    const rerunRef = useRef(false);

    const setDraft = (key, value) => {
        draftsRef.current = { ...draftsRef.current, [key]: value };
        setDrafts(draftsRef.current);
    };

    // Save every box whose text differs from the saved text. Each box calls this
    // on blur, so clicking a plan link (which blurs the box first) saves before
    // the route changes. One request runs at a time. A save asked for while one
    // is in flight runs after it, with whatever is dirty by then.
    const save = async () => {
        if (!plan) return;
        if (inFlightRef.current) { rerunRef.current = true; return; }
        const keys = dirtyDraftKeys(draftsRef.current, savedRef.current);
        if (keys.length === 0) return;
        const sent = Object.fromEntries(keys.map((key) => [key, draftsRef.current[key] || '']));
        inFlightRef.current = true;
        setSaveState('saving');
        try {
            const response = await savePresidentsSummary(plan.plan_identifier, fieldsPayload(keys, sent));
            savedRef.current = { ...savedRef.current, ...sent };
            setSaved(savedRef.current);
            setSaveState('idle');
            if (onSaved && response?.data) onSaved(response.data);
        } catch (err) {
            setSaveState('error');
        } finally {
            inFlightRef.current = false;
            if (rerunRef.current) { rerunRef.current = false; save(); }
        }
    };

    const dirtyCount = dirtyDraftKeys(drafts, saved).length;

    // Ideas come from the plan payload. Showing them is a per-browser view
    // setting, so a reader who wants only the text boxes can hide them all.
    const [showIdeas, setShowIdeas] = useState(readShowIdeas);
    const ideaCount = (plan?.presidents_summary?.suggestions || []).length;
    const ideas = useMemo(
        () => ({ bySection: suggestionsBySection(plan?.presidents_summary), show: showIdeas }),
        [plan, showIdeas],
    );
    const toggleIdeas = () => {
        setShowIdeas((prev) => { writeShowIdeas(!prev); return !prev; });
    };
    const handleClose = () => { save(); onClose(); };

    if (!plan) return null;
    const sponsors = plan.executive_sponsors || [];
    const reportDocument = plan.presidents_report;

    return (
        <Modal isOpen={isOpen} onClose={handleClose} size="6xl" scrollBehavior="inside" initialFocusRef={firstFieldRef}>
            <ModalOverlay />
            <ModalContent>
                <ModalHeader fontSize="md" color="teal.700">
                    President&apos;s Summary Report
                    <Text as="span" fontSize="sm" fontWeight="normal" color="gray.700" ml={2}>
                        {plan.campus?.name} · {plan.academic_year}
                    </Text>
                    {ideaCount > 0 ? (
                        <Button size="xs" variant="outline" colorScheme="purple" bg="white" ml={4}
                                aria-pressed={showIdeas} onClick={toggleIdeas}>
                            {showIdeas ? `Hide ideas (${ideaCount})` : `Show ideas (${ideaCount})`}
                        </Button>
                    ) : (
                        <Text as="span" fontSize="xs" fontWeight="normal" color="gray.700" ml={4}>
                            No ideas generated yet
                        </Text>
                    )}
                </ModalHeader>
                <ModalCloseButton />
                <ModalBody bg="gray.50" py={4}>
                    <IdeasContext.Provider value={ideas}>
                    <CampusContext.Provider value={plan.campus?.abbreviation || null}>
                    <VStack align="stretch" spacing={4}>
                        <ReportSection title="Report header">
                            <Flex gap={6} flexWrap="wrap">
                                <HeaderFact label="Campus">{plan.campus?.name || '—'}</HeaderFact>
                                <HeaderFact label="Reporting year">{plan.academic_year}</HeaderFact>
                                <HeaderFact label="ATI Executive Sponsor">
                                    {sponsors.length === 0 ? (
                                        <Text color="red.700" fontWeight="semibold">None assigned</Text>
                                    ) : sponsors.map((p) => (
                                        <Text key={p.unique_id}>{p.name}{p.title ? `, ${p.title}` : ''}</Text>
                                    ))}
                                </HeaderFact>
                                <HeaderFact label="Report document">
                                    {reportDocument ? (
                                        <Link href={reportDocument.uri_path || reportDocument.file_path} color="teal.700" isExternal>
                                            {reportDocument.name || 'View report'}
                                        </Link>
                                    ) : (
                                        <Text color="gray.700" fontStyle="italic">Not generated</Text>
                                    )}
                                </HeaderFact>
                            </Flex>
                        </ReportSection>

                        <ReportSection title="Executive Summary">
                            <ReportTextField
                                field={REPORT_FIELDS.executiveSummary}
                                value={drafts.executive_summary || ''}
                                onChange={(value) => setDraft('executive_summary', value)}
                                onBlur={save}
                                sectionKey="executive_summary"
                                inputRef={firstFieldRef}
                                hideLabel
                            />
                        </ReportSection>

                        <ReportSection title="Status at a Glance">
                            <StatusGlanceTable plan={plan} />
                        </ReportSection>

                        {REPORT_AREAS.map((area) => (
                            <AreaSection key={area.slug} plan={plan} area={area} drafts={drafts} setDraft={setDraft} onBlur={save} />
                        ))}

                        <ReportSection title="Support Requested from Leadership">
                            <Grid templateColumns={AREA_GRID} columnGap={5} rowGap={4}>
                                <GridItem>
                                    <ReportTextField
                                        field={REPORT_FIELDS.supportRequested}
                                        value={drafts.support_requested || ''}
                                        onChange={(value) => setDraft('support_requested', value)}
                                        onBlur={save}
                                        sectionKey="support_requested"
                                        hideLabel
                                    />
                                </GridItem>
                                <GridItem>
                                    <NodeGroup
                                        label="Support requests"
                                        items={[]}
                                        renderItem={() => null}
                                        emptyText="No support requests are linked."
                                        redAtZero
                                    />
                                </GridItem>
                            </Grid>
                        </ReportSection>
                    </VStack>
                    </CampusContext.Provider>
                    </IdeasContext.Provider>
                </ModalBody>
                <ModalFooter gap={3}>
                    <Text role="status" aria-live="polite" fontSize="sm" flex="1" fontWeight="medium"
                          color={saveState === 'error' ? 'red.700' : dirtyCount > 0 ? 'orange.800' : 'gray.700'}>
                        {saveState === 'saving' && 'Saving…'}
                        {saveState === 'error' && 'Could not save. Your text is still in the boxes.'}
                        {saveState === 'idle' && dirtyCount > 0
                            && `${dirtyCount} unsaved text box${dirtyCount === 1 ? '' : 'es'}`}
                        {saveState === 'idle' && dirtyCount === 0 && 'All text saved'}
                    </Text>
                    <Button
                        size="sm"
                        variant="outline"
                        colorScheme="teal"
                        bg="white"
                        onClick={save}
                        isDisabled={dirtyCount === 0 && saveState !== 'error'}
                        isLoading={saveState === 'saving'}
                        loadingText="Saving…"
                    >
                        Save
                    </Button>
                    <Button size="sm" colorScheme="teal" onClick={handleClose}>Done</Button>
                </ModalFooter>
            </ModalContent>
        </Modal>
    );
}

export default PresidentsReportModal;
