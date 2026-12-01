import { HistoryAction, TaskState } from '@todz/types';
import { findBatchTasks } from './find-batch-tasks';
import type { Clock, TaskStore } from './ports';
import type { Actor, Recurrence, Task } from './task';

export type ReopenedTask = { task: Task; alreadyOpen: boolean };

// NB ADR 0132: a reopen takes back the occurrence its completion created while that one is open and untouched.
function recurrenceTakenBack({ store, task, now }: { store: TaskStore; task: Task; now: number }): Recurrence | null {
  if (task.nextOccurrenceNumber === null) return task.recurrence;
  const occurrence = store.findTask(task.nextOccurrenceNumber);
  const isUntouchedOccurrence = occurrence !== null && occurrence.state === TaskState.Open && occurrence.updatedAt === occurrence.createdAt;
  if (!isUntouchedOccurrence) return task.recurrence;
  store.removeTask({ number: occurrence.number, at: now });
  return occurrence.recurrence;
}

export function reopenTasks({
  store,
  clock,
  actor,
  numbers,
}: {
  store: TaskStore;
  clock: Clock;
  actor: Actor;
  numbers: number[];
}): ReopenedTask[] {
  const tasks = findBatchTasks({ store, numbers });
  const now = clock.now();
  return tasks.map((task) => {
    if (task.state === TaskState.Open) return { task, alreadyOpen: true };
    const recurrence = recurrenceTakenBack({ store, task, now });
    const reopenedTask: Task = {
      ...task,
      state: TaskState.Open,
      completedAt: null,
      updatedAt: now,
      recurrence,
      nextOccurrenceNumber: null,
    };
    store.replaceTask(reopenedTask);
    store.appendHistory({
      number: task.number,
      entry: { at: now, actor, action: HistoryAction.Reopened, fields: [], note: null },
    });
    return { task: reopenedTask, alreadyOpen: false };
  });
}
