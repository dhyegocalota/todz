import { HistoryAction, ORDER_KEY_MAX_LENGTH, TaskState } from '@todz/types';
import { findBatchTasks } from './find-batch-tasks';
import { orderKeyBetween } from './order-key';
import type { Clock, TaskStore } from './ports';
import { NO_EXCLUDED_TASK_NUMBER } from './project-tasks';
import { nextDueDate } from './recurrence';
import type { Actor, CalendarDate, Task } from './task';
import { normalizeCompletionNote } from './task-text';

export type CompletedTask = { task: Task; alreadyDone: boolean; nextOccurrence: Task | null };

function orderKeyAfter({ store, task }: { store: TaskStore; task: Task }): string {
  const after = store.orderKeyAfter({ orderKey: task.orderKey, excludingNumber: task.number });
  const orderKey = orderKeyBetween({ before: task.orderKey, after });
  if (orderKey.length <= ORDER_KEY_MAX_LENGTH) return orderKey;
  return orderKeyBetween({ before: store.lastOrderKey({ excludingNumber: NO_EXCLUDED_TASK_NUMBER }), after: null });
}

// NB ADR 0132: the next occurrence keeps the title, notes and recurrence, and stands right after the task it follows.
function occurrenceOf({
  store,
  task,
  actor,
  now,
  today,
}: {
  store: TaskStore;
  task: Task;
  actor: Actor;
  now: number;
  today: CalendarDate;
}): Task | null {
  if (task.recurrence === null) return null;
  const dueDate = nextDueDate({ recurrence: task.recurrence, dueDate: task.dueDate, today });
  if (dueDate === null) return null;
  const lastIssuedNumber = store.lastIssuedTaskNumber();
  if (lastIssuedNumber === null) throw new Error('a stored task was issued a number');
  return {
    number: lastIssuedNumber + 1,
    title: task.title,
    notes: task.notes,
    dueDate,
    dueTime: task.dueTime,
    reminders: task.reminders,
    state: TaskState.Open,
    orderKey: orderKeyAfter({ store, task }),
    idempotencyKey: null,
    createdBy: actor,
    createdAt: now,
    updatedAt: now,
    completedAt: null,
    recurrence: task.recurrence,
    nextOccurrenceNumber: null,
  };
}

function recordOccurrence({ store, occurrence, actor, now }: { store: TaskStore; occurrence: Task; actor: Actor; now: number }): void {
  store.insertTask(occurrence);
  store.appendHistory({ number: occurrence.number, entry: { at: now, actor, action: HistoryAction.Created, fields: [], note: null } });
}

export function completeTasks({
  store,
  clock,
  actor,
  numbers,
  note,
  today,
}: {
  store: TaskStore;
  clock: Clock;
  actor: Actor;
  numbers: number[];
  note: string | null;
  today: CalendarDate;
}): CompletedTask[] {
  const completionNote = normalizeCompletionNote(note);
  const tasks = findBatchTasks({ store, numbers });
  const now = clock.now();
  return tasks.map((task) => {
    if (task.state === TaskState.Done) return { task, alreadyDone: true, nextOccurrence: null };
    const nextOccurrence = occurrenceOf({ store, task, actor, now, today });
    const nextOccurrenceNumber = nextOccurrence === null ? null : nextOccurrence.number;
    const completedTask: Task = {
      ...task,
      state: TaskState.Done,
      completedAt: now,
      updatedAt: now,
      recurrence: null,
      nextOccurrenceNumber,
    };
    store.replaceTask(completedTask);
    store.appendHistory({
      number: task.number,
      entry: { at: now, actor, action: HistoryAction.Completed, fields: [], note: completionNote },
    });
    if (nextOccurrence !== null) recordOccurrence({ store, occurrence: nextOccurrence, actor, now });
    return { task: completedTask, alreadyDone: false, nextOccurrence };
  });
}
