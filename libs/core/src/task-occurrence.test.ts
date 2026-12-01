import { HistoryAction, ORDER_KEY_MAX_LENGTH, RecurrenceKind, ReminderPreset, TaskState, Weekday } from '@todz/types';
import { describe, expect, test } from 'vitest';
import { OWNER_ACTOR, agentActor } from './actor';
import { addTasks } from './add-tasks';
import { completeTasks } from './complete-tasks';
import { InMemoryTaskStore } from './in-memory-task-store';
import { reopenTasks } from './reopen-tasks';
import type { CalendarDate, Recurrence, Task, TaskDraft } from './task';
import { CLOCK_NOW, fixedClock } from './test-support';
import { updateTask } from './update-task';

const LATER = CLOCK_NOW + 60_000;
const MUCH_LATER = CLOCK_NOW + 120_000;
const TODAY = '2026-12-01' as CalendarDate;
const DAILY: Recurrence = { kind: RecurrenceKind.Daily };
const MONDAY_AND_THURSDAY: Recurrence = { kind: RecurrenceKind.Weekly, days: [Weekday.Monday, Weekday.Thursday] };
const CODEX = 'Codex';

function draftOf(overrides: Partial<TaskDraft>): TaskDraft {
  return {
    title: 'Water the plants',
    notes: 'The ones by the window',
    dueDate: null,
    dueTime: null,
    reminders: [],
    idempotencyKey: null,
    recurrence: null,
    ...overrides,
  };
}

function setup(drafts: TaskDraft[]) {
  const store = new InMemoryTaskStore();
  addTasks({ store, clock: fixedClock(CLOCK_NOW), actor: OWNER_ACTOR, drafts });
  function complete({ numbers, at = LATER }: { numbers: number[]; at?: number }) {
    return completeTasks({ store, clock: fixedClock(at), actor: agentActor(CODEX), numbers, note: null, today: TODAY });
  }
  function reopen(numbers: number[]) {
    return reopenTasks({ store, clock: fixedClock(MUCH_LATER), actor: OWNER_ACTOR, numbers });
  }
  function taskOf(number: number): Task {
    const task = store.findTask(number);
    if (task === null) throw new Error(`T-${number} should exist`);
    return task;
  }
  function openNumbers(): number[] {
    return store
      .listTasksInState(TaskState.Open)
      .sort((left, right) => (left.orderKey < right.orderKey ? -1 : 1))
      .map((task) => task.number);
  }
  return { store, complete, reopen, taskOf, openNumbers };
}

describe('completing a recurring task', () => {
  test('completes it without its recurrence and creates the next occurrence with the next due date', () => {
    const { store, complete, taskOf } = setup([draftOf({ dueDate: TODAY, recurrence: DAILY })]);
    const [result] = complete({ numbers: [1] });
    expect(result?.task).toMatchObject({ number: 1, state: TaskState.Done, recurrence: null, nextOccurrenceNumber: 2 });
    expect(result?.nextOccurrence).toEqual(taskOf(2));
    expect(taskOf(2)).toMatchObject({
      title: 'Water the plants',
      notes: 'The ones by the window',
      dueDate: '2026-12-02',
      state: TaskState.Open,
      recurrence: DAILY,
      nextOccurrenceNumber: null,
      idempotencyKey: null,
      createdBy: agentActor(CODEX),
      createdAt: LATER,
      updatedAt: LATER,
      completedAt: null,
    });
    expect(store.historyOf(2)).toEqual([{ at: LATER, actor: agentActor(CODEX), action: HistoryAction.Created, fields: [], note: null }]);
  });

  test('a task without recurrence creates nothing', () => {
    const { store, complete } = setup([draftOf({})]);
    const [result] = complete({ numbers: [1] });
    expect(result?.nextOccurrence).toBeNull();
    expect(result?.task.nextOccurrenceNumber).toBeNull();
    expect(store.allTasks()).toHaveLength(1);
  });

  test('an undated recurring task gets its first due date from today', () => {
    const { complete, taskOf } = setup([draftOf({ recurrence: MONDAY_AND_THURSDAY })]);
    complete({ numbers: [1] });
    expect(taskOf(2).dueDate).toBe('2026-12-03');
  });

  test('the occurrence takes the place of the completed task in the open order', () => {
    const { complete, openNumbers } = setup([draftOf({ title: 'First' }), draftOf({ recurrence: DAILY }), draftOf({ title: 'Third' })]);
    complete({ numbers: [2] });
    expect(openNumbers()).toEqual([1, 4, 3]);
  });

  test('a last task places its occurrence last', () => {
    const { complete, openNumbers } = setup([draftOf({ title: 'First' }), draftOf({ recurrence: DAILY })]);
    complete({ numbers: [2] });
    expect(openNumbers()).toEqual([1, 3]);
  });

  test('a replayed completion creates no second occurrence', () => {
    const { store, complete } = setup([draftOf({ recurrence: DAILY })]);
    complete({ numbers: [1] });
    const [replay] = complete({ numbers: [1] });
    expect(replay).toMatchObject({ alreadyDone: true, nextOccurrence: null });
    expect(store.allTasks()).toHaveLength(2);
  });

  test('a batch numbers the occurrences after every existing task, in the order of the batch', () => {
    const { complete, taskOf } = setup([draftOf({ title: 'A', recurrence: DAILY }), draftOf({ title: 'B', recurrence: DAILY })]);
    const results = complete({ numbers: [2, 1] });
    expect(results.map((result) => result.nextOccurrence?.number)).toEqual([3, 4]);
    expect([taskOf(3).title, taskOf(4).title]).toEqual(['B', 'A']);
  });

  test('the occurrence keeps the due time and the reminders', () => {
    const reminders = [ReminderPreset.FifteenMinutesBefore, ReminderPreset.OneDayBefore];
    const { complete, taskOf } = setup([draftOf({ dueDate: TODAY, dueTime: '14:30', reminders, recurrence: DAILY })]);
    complete({ numbers: [1] });
    expect(taskOf(2)).toMatchObject({ dueDate: '2026-12-02', dueTime: '14:30', reminders });
  });

  test('an untimed occurrence keeps its all-day reminders and no time, so the kinds never mix', () => {
    const reminders = [ReminderPreset.OnTheDayAtNine];
    const { complete, taskOf } = setup([draftOf({ dueDate: TODAY, reminders, recurrence: DAILY })]);
    complete({ numbers: [1] });
    expect(taskOf(2)).toMatchObject({ dueTime: null, reminders });
  });

  test('completing the occurrence creates the one after it', () => {
    const { complete, taskOf } = setup([draftOf({ dueDate: TODAY, recurrence: DAILY })]);
    complete({ numbers: [1] });
    complete({ numbers: [2] });
    expect(taskOf(3)).toMatchObject({ dueDate: '2026-12-03', recurrence: DAILY });
  });
});

describe('reopening a completed recurring task', () => {
  test('takes back the untouched occurrence and gives the recurrence back', () => {
    const { store, complete, reopen, taskOf } = setup([draftOf({ dueDate: TODAY, recurrence: DAILY })]);
    complete({ numbers: [1] });
    const [result] = reopen([1]);
    expect(result?.task).toMatchObject({ state: TaskState.Open, recurrence: DAILY, nextOccurrenceNumber: null, dueDate: TODAY });
    expect(store.findTask(2)).toBeNull();
    expect(store.removals).toEqual([{ number: 2, at: MUCH_LATER }]);
    expect(taskOf(1)).toEqual(result?.task);
  });

  test('then completing it again creates a fresh occurrence, never two', () => {
    const { store, complete, reopen } = setup([draftOf({ recurrence: DAILY })]);
    complete({ numbers: [1] });
    reopen([1]);
    complete({ numbers: [1], at: MUCH_LATER });
    expect(store.listTasksInState(TaskState.Open).map((task) => task.number)).toEqual([3]);
  });

  test('keeps an occurrence that was edited and reopens without recurrence', () => {
    const { store, complete, reopen, taskOf } = setup([draftOf({ recurrence: DAILY })]);
    complete({ numbers: [1] });
    updateTask({ store, clock: fixedClock(LATER + 1), actor: OWNER_ACTOR, number: 2, patch: { title: 'Water the cactus' } });
    const [result] = reopen([1]);
    expect(result?.task).toMatchObject({ state: TaskState.Open, recurrence: null, nextOccurrenceNumber: null });
    expect(taskOf(2)).toMatchObject({ state: TaskState.Open, recurrence: DAILY });
    complete({ numbers: [1], at: MUCH_LATER });
    expect(store.allTasks()).toHaveLength(2);
  });

  test('keeps an occurrence that was completed', () => {
    const { store, complete, reopen } = setup([draftOf({ recurrence: DAILY })]);
    complete({ numbers: [1] });
    complete({ numbers: [2], at: LATER + 1 });
    const [result] = reopen([1]);
    expect(result?.task.recurrence).toBeNull();
    expect(store.findTask(2)?.state).toBe(TaskState.Done);
    expect(store.removals).toEqual([]);
  });

  test('reopens without recurrence when the occurrence is gone', () => {
    const { store, complete, reopen } = setup([draftOf({ recurrence: DAILY })]);
    complete({ numbers: [1] });
    store.removeTask({ number: 2, at: LATER + 1 });
    const [result] = reopen([1]);
    expect(result?.task).toMatchObject({ state: TaskState.Open, recurrence: null, nextOccurrenceNumber: null });
  });
});

describe('the edges of an occurrence', () => {
  test('a task whose next date is past the calendar completes with no occurrence, and its batch completes too', () => {
    const { store, complete } = setup([draftOf({ dueDate: '9999-12-31', recurrence: DAILY }), draftOf({ title: 'Other' })]);
    const results = complete({ numbers: [1, 2] });
    expect(results.map((result) => [result.task.state, result.nextOccurrence])).toEqual([
      [TaskState.Done, null],
      [TaskState.Done, null],
    ]);
    expect(results[0]?.task).toMatchObject({ recurrence: null, nextOccurrenceNumber: null });
    expect(store.allTasks()).toHaveLength(2);
  });

  test('an occurrence whose place would pass the order key limit goes last', () => {
    const store = new InMemoryTaskStore();
    const longKey = `a0${'0'.repeat(ORDER_KEY_MAX_LENGTH - 2)}`;
    const base = {
      notes: null,
      dueDate: null,
      dueTime: null,
      reminders: [],
      idempotencyKey: null,
      createdBy: OWNER_ACTOR,
      createdAt: CLOCK_NOW,
      updatedAt: CLOCK_NOW,
    };
    const open = { state: TaskState.Open, completedAt: null, nextOccurrenceNumber: null };
    store.insertTask({ ...base, ...open, number: 1, title: 'Water', orderKey: longKey, recurrence: DAILY });
    store.insertTask({ ...base, ...open, number: 2, title: 'Next to it', orderKey: `${longKey}1`, recurrence: null });
    const [result] = completeTasks({ store, clock: fixedClock(LATER), actor: OWNER_ACTOR, numbers: [1], note: null, today: TODAY });
    const orderKey = result?.nextOccurrence?.orderKey;
    expect(orderKey !== undefined && orderKey.length <= ORDER_KEY_MAX_LENGTH).toBe(true);
    expect(orderKey !== undefined && orderKey > `${longKey}1`).toBe(true);
  });

  test('a recurrence set on a done task forgets the occurrence it had created, so a reopen keeps the one set', () => {
    const { store, complete, reopen, taskOf } = setup([draftOf({ recurrence: DAILY })]);
    complete({ numbers: [1] });
    updateTask({ store, clock: fixedClock(LATER + 1), actor: OWNER_ACTOR, number: 1, patch: { recurrence: MONDAY_AND_THURSDAY } });
    expect(taskOf(1).nextOccurrenceNumber).toBeNull();
    const [result] = reopen([1]);
    expect(result?.task.recurrence).toEqual(MONDAY_AND_THURSDAY);
    expect(taskOf(2)).toMatchObject({ state: TaskState.Open, recurrence: DAILY });
  });
});
