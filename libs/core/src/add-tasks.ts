import { HistoryAction, TaskState } from '@todz/types';
import { assertBatchSize } from './batch-size';
import { normalizeDueDate } from './calendar-date';
import { normalizeDueTime, normalizeReminders } from './due-time';
import { atBatchIndex } from './errors';
import { orderKeyBetween } from './order-key';
import type { Clock, TaskStore } from './ports';
import { FIRST_TASK_NUMBER, NO_EXCLUDED_TASK_NUMBER } from './project-tasks';
import { normalizeRecurrence } from './recurrence';
import type { Actor, Task, TaskDraft } from './task';
import { normalizeIdempotencyKey, normalizeNotes, normalizeTitle } from './task-text';

export type AddedTask = { task: Task; replayed: boolean };

type ValidatedDraft = Pick<Task, 'title' | 'notes' | 'dueDate' | 'dueTime' | 'reminders' | 'idempotencyKey' | 'recurrence'>;
type BatchState = {
  results: AddedTask[];
  createdTasks: Task[];
  nextNumber: number;
  lastOrderKey: string | null;
};

function validatedDraftOf(draft: TaskDraft): ValidatedDraft {
  const dueDate = normalizeDueDate(draft.dueDate);
  const dueTime = normalizeDueTime({ dueTime: draft.dueTime, dueDate });
  return {
    title: normalizeTitle(draft.title),
    notes: normalizeNotes(draft.notes),
    dueDate,
    dueTime,
    reminders: normalizeReminders({ reminders: draft.reminders, dueDate, dueTime }),
    idempotencyKey: normalizeIdempotencyKey(draft.idempotencyKey),
    recurrence: normalizeRecurrence(draft.recurrence),
  };
}

function validateDraft({ draft, index }: { draft: TaskDraft; index: number }): ValidatedDraft {
  return atBatchIndex({ index, run: () => validatedDraftOf(draft) });
}

export function validateDrafts(drafts: TaskDraft[]): ValidatedDraft[] {
  assertBatchSize(drafts.length);
  return drafts.map((draft, index) => validateDraft({ draft, index }));
}

function findExistingTask({
  store,
  createdTasks,
  idempotencyKey,
}: {
  store: TaskStore;
  createdTasks: Task[];
  idempotencyKey: string | null;
}): Task | undefined {
  if (idempotencyKey === null) return undefined;
  const storedTask = store.findTaskByIdempotencyKey(idempotencyKey);
  if (storedTask) return storedTask;
  return createdTasks.find((task) => task.idempotencyKey === idempotencyKey);
}

function planDraft({
  state,
  draft,
  store,
  actor,
  now,
}: {
  state: BatchState;
  draft: ValidatedDraft;
  store: TaskStore;
  actor: Actor;
  now: number;
}): BatchState {
  const existingTask = findExistingTask({ store, createdTasks: state.createdTasks, idempotencyKey: draft.idempotencyKey });
  if (existingTask) return { ...state, results: [...state.results, { task: existingTask, replayed: true }] };
  const task: Task = {
    ...draft,
    number: state.nextNumber,
    state: TaskState.Open,
    orderKey: orderKeyBetween({ before: state.lastOrderKey, after: null }),
    createdBy: actor,
    createdAt: now,
    updatedAt: now,
    completedAt: null,
    nextOccurrenceNumber: null,
  };
  return {
    results: [...state.results, { task, replayed: false }],
    createdTasks: [...state.createdTasks, task],
    nextNumber: state.nextNumber + 1,
    lastOrderKey: task.orderKey,
  };
}

export function addTasks({
  store,
  clock,
  actor,
  drafts,
  arrivalNote = null,
}: {
  store: TaskStore;
  clock: Clock;
  actor: Actor;
  drafts: TaskDraft[];
  arrivalNote?: string | null;
}): AddedTask[] {
  const validatedDrafts = validateDrafts(drafts);
  const now = clock.now();
  const lastIssuedNumber = store.lastIssuedTaskNumber();
  const initialState: BatchState = {
    results: [],
    createdTasks: [],
    nextNumber: lastIssuedNumber === null ? FIRST_TASK_NUMBER : lastIssuedNumber + 1,
    lastOrderKey: store.lastOrderKey({ excludingNumber: NO_EXCLUDED_TASK_NUMBER }),
  };
  const { results, createdTasks } = validatedDrafts.reduce((state, draft) => planDraft({ state, draft, store, actor, now }), initialState);
  createdTasks.forEach((task) => {
    store.insertTask(task);
    store.appendHistory({ number: task.number, entry: { at: now, actor, action: HistoryAction.Created, fields: [], note: arrivalNote } });
  });
  return results;
}
