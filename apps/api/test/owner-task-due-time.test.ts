import { ReminderPreset, RuleIssue, TASK_REMINDERS_MAX, TaskField } from '@todz/types';
import { describe, expect, test } from 'vitest';
import { HttpStatus } from '../src/http-status';
import { type OwnedProject, createOwnedProject, projectCall } from './owner-client';

const DUE_DAY = '2026-12-04';
const INVALID_REQUEST = { error: 'invalid_request' };

type TaskBody = { number: number; due_date: string | null; due_time: string | null; reminders: string[] };

function addTasks({ project, tasks }: { project: OwnedProject; tasks: unknown[] }): Promise<Response> {
  return projectCall({ project, method: 'POST', path: '/tasks', body: { tasks } });
}

async function addedTask({ project, task }: { project: OwnedProject; task: unknown }): Promise<TaskBody> {
  const response = await addTasks({ project, tasks: [task] });
  expect(response.status).toBe(HttpStatus.Created);
  const { tasks } = await response.json<{ tasks: { task: TaskBody }[] }>();
  const [added] = tasks;
  if (added === undefined) throw new Error('the add answered no task');
  return added.task;
}

function updateTask({ project, number, body }: { project: OwnedProject; number: number; body: unknown }): Promise<Response> {
  return projectCall({ project, method: 'PATCH', path: `/tasks/${number}`, body });
}

async function updatedTask({ project, number, body }: { project: OwnedProject; number: number; body: unknown }): Promise<TaskBody> {
  const response = await updateTask({ project, number, body });
  expect(response.status).toBe(HttpStatus.Ok);
  return (await response.json<{ task: TaskBody }>()).task;
}

async function timedTask(project: OwnedProject): Promise<TaskBody> {
  return addedTask({
    project,
    task: { title: 'Call the bank', due_date: DUE_DAY, due_time: '14:30', reminders: [ReminderPreset.OneDayBefore, ReminderPreset.AtTime] },
  });
}

describe('due time and reminders on the owner API', () => {
  test('an add answers the time and the reminders in the preset order', async () => {
    const project = await createOwnedProject();
    expect(await timedTask(project)).toMatchObject({
      due_date: DUE_DAY,
      due_time: '14:30',
      reminders: [ReminderPreset.AtTime, ReminderPreset.OneDayBefore],
    });
  });

  test('an add without either field answers no time and no reminders', async () => {
    const project = await createOwnedProject();
    expect(await addedTask({ project, task: { title: 'Plain' } })).toMatchObject({ due_date: null, due_time: null, reminders: [] });
  });

  test('a patch moves the time and keeps the reminders, and history names the field', async () => {
    const project = await createOwnedProject();
    const { number } = await timedTask(project);
    expect(await updatedTask({ project, number, body: { due_time: '16:00' } })).toMatchObject({
      due_time: '16:00',
      reminders: [ReminderPreset.AtTime, ReminderPreset.OneDayBefore],
    });
    const history = await projectCall({ project, method: 'GET', path: `/tasks/${number}/history` });
    const entries = (await history.json<{ history: { fields: string[] }[] }>()).history;
    expect(entries.at(-1)?.fields).toEqual([TaskField.DueTime]);
  });

  test('clearing the date clears the time and the reminders', async () => {
    const project = await createOwnedProject();
    const { number } = await timedTask(project);
    expect(await updatedTask({ project, number, body: { due_date: null } })).toMatchObject({
      due_date: null,
      due_time: null,
      reminders: [],
    });
  });

  test('the change feed carries the time and the reminders', async () => {
    const project = await createOwnedProject();
    await timedTask(project);
    const response = await projectCall({ project, method: 'GET', path: '/changes?cursor=0' });
    const { tasks } = await response.json<{ tasks: TaskBody[] }>();
    expect(tasks).toMatchObject([{ due_time: '14:30', reminders: [ReminderPreset.AtTime, ReminderPreset.OneDayBefore] }]);
  });

  test.each([
    ['an unknown preset on an add', { tasks: [{ title: 'x', due_date: DUE_DAY, reminders: ['3_minutes_before'] }] }],
    ['reminders that are not a list', { tasks: [{ title: 'x', due_date: DUE_DAY, reminders: 'at_time' }] }],
    ['a time that is not text', { tasks: [{ title: 'x', due_date: DUE_DAY, due_time: 1430 }] }],
  ])('%s answers 400 invalid_request', async (_name, body) => {
    const project = await createOwnedProject();
    const response = await projectCall({ project, method: 'POST', path: '/tasks', body });
    expect(response.status).toBe(HttpStatus.BadRequest);
    expect(await response.json()).toEqual(INVALID_REQUEST);
  });

  test('a time without a date is due_time_invalid at its index and nothing is added', async () => {
    const project = await createOwnedProject();
    const response = await addTasks({ project, tasks: [{ title: 'Fine' }, { title: 'Timed', due_time: '14:30' }] });
    expect(response.status).toBe(HttpStatus.Unprocessable);
    expect(await response.json()).toEqual({ error: 'rule_violated', issue: RuleIssue.DueTimeInvalid, index: 1 });
  });

  test('an all-day preset on a timed task is reminders_invalid', async () => {
    const project = await createOwnedProject();
    const { number } = await timedTask(project);
    const response = await updateTask({ project, number, body: { reminders: [ReminderPreset.OnTheDayAtNine] } });
    expect(response.status).toBe(HttpStatus.Unprocessable);
    expect(await response.json()).toEqual({ error: 'rule_violated', issue: RuleIssue.RemindersInvalid, index: null });
  });

  test('an add with more reminders than a task holds answers 400 before any dedupe', async () => {
    const project = await createOwnedProject();
    const reminders = Array.from({ length: TASK_REMINDERS_MAX + 1 }, () => ReminderPreset.AtTime);
    const response = await addTasks({ project, tasks: [{ title: 'Call', due_date: DUE_DAY, due_time: '14:30', reminders }] });
    expect(response.status).toBe(HttpStatus.BadRequest);
    expect(await response.json()).toEqual(INVALID_REQUEST);
  });

  test('a patch with more reminders than a task holds answers 400 before any dedupe', async () => {
    const project = await createOwnedProject();
    const { number } = await timedTask(project);
    const reminders = Array.from({ length: TASK_REMINDERS_MAX + 1 }, () => ReminderPreset.AtTime);
    const response = await updateTask({ project, number, body: { reminders } });
    expect(response.status).toBe(HttpStatus.BadRequest);
    expect(await response.json()).toEqual(INVALID_REQUEST);
  });
});
