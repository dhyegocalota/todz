import { RecurrenceKind, RuleIssue, TASK_BATCH_MAX_SIZE, TaskField, TaskState, Weekday } from '@todz/types';
import { env } from 'cloudflare:workers';
import { describe, expect, test } from 'vitest';
import { HttpStatus } from '../src/http-status';
import { textBytesOf } from '../src/owner-write-quota';
import { ProjectFailureKind } from '../src/project-result';
import { MCP_COPY, McpToolName } from '../src/mcp-copy';
import { seedProjectToken } from './directory-seed';
import { ClientEra, callTool, connectClient } from './mcp-client';
import { type OwnedProject, createOwnedProject, projectCall } from './owner-client';
import { AGENT_ACTOR, TODAY, newProjectStub, unwrap } from './task-fixtures';

const DUE_DATE = '2099-01-05';
const DAILY = { kind: RecurrenceKind.Daily };
const MONDAY_AND_THURSDAY = { kind: RecurrenceKind.Weekly, days: [Weekday.Monday, Weekday.Thursday] };
const INVALID_REQUEST = { error: 'invalid_request' };

type RecurrenceBody = { kind: RecurrenceKind; days?: Weekday[]; day?: number; interval?: number } | null;
type TaskBody = {
  number: number;
  title: string;
  notes: string | null;
  due_date: string | null;
  state: TaskState;
  recurrence: RecurrenceBody;
};
type CompletedBody = { task: TaskBody; already_done: boolean; next_occurrence: TaskBody | null };

function addTasks({ project, tasks }: { project: OwnedProject; tasks: unknown[] }): Promise<Response> {
  return projectCall({ project, method: 'POST', path: '/tasks', body: { tasks } });
}

async function addedTasks({ project, tasks }: { project: OwnedProject; tasks: unknown[] }): Promise<TaskBody[]> {
  const response = await addTasks({ project, tasks });
  expect(response.status).toBe(HttpStatus.Created);
  return (await response.json<{ tasks: { task: TaskBody }[] }>()).tasks.map(({ task }) => task);
}

async function completed({ project, numbers }: { project: OwnedProject; numbers: number[] }): Promise<CompletedBody[]> {
  const response = await projectCall({ project, method: 'POST', path: '/tasks/complete', body: { numbers } });
  expect(response.status).toBe(HttpStatus.Ok);
  return (await response.json<{ tasks: CompletedBody[] }>()).tasks;
}

async function changesOf(project: OwnedProject): Promise<{ tasks: TaskBody[]; deleted_numbers: number[] }> {
  const response = await projectCall({ project, method: 'GET', path: '/changes?cursor=0' });
  return response.json();
}

describe('the owner API carries the recurrence', () => {
  test('an added task answers its recurrence, weekly days Monday first, and an absent one is null', async () => {
    const project = await createOwnedProject();
    const tasks = await addedTasks({
      project,
      tasks: [{ title: 'Water', recurrence: { kind: RecurrenceKind.Weekly, days: [Weekday.Thursday, Weekday.Monday] } }, { title: 'Once' }],
    });
    expect(tasks.map((task) => task.recurrence)).toEqual([MONDAY_AND_THURSDAY, null]);
  });

  test('an unknown kind is a bad request and a broken range is recurrence_invalid at its draft', async () => {
    const project = await createOwnedProject();
    const unknown = await addTasks({ project, tasks: [{ title: 'Water', recurrence: { kind: 'yearly' } }] });
    expect(unknown.status).toBe(HttpStatus.BadRequest);
    expect(await unknown.json()).toEqual(INVALID_REQUEST);
    const broken = await addTasks({
      project,
      tasks: [{ title: 'Fine' }, { title: 'Water', recurrence: { kind: RecurrenceKind.Weekly, days: [] } }],
    });
    expect(broken.status).toBe(HttpStatus.Unprocessable);
    expect(await broken.json()).toEqual({ error: 'rule_violated', issue: RuleIssue.RecurrenceInvalid, index: 1 });
    expect((await changesOf(project)).tasks).toEqual([]);
  });

  test('an update sets the recurrence, names it in the history, and null clears it', async () => {
    const project = await createOwnedProject();
    await addedTasks({ project, tasks: [{ title: 'Water' }] });
    const set = await projectCall({
      project,
      method: 'PATCH',
      path: '/tasks/1',
      body: { recurrence: { kind: RecurrenceKind.Monthly, day: 31 } },
    });
    expect((await set.json<{ task: TaskBody }>()).task.recurrence).toEqual({ kind: RecurrenceKind.Monthly, day: 31 });
    const history = await projectCall({ project, method: 'GET', path: '/tasks/1/history' });
    expect((await history.json<{ history: { fields: string[] }[] }>()).history.at(-1)?.fields).toEqual([TaskField.Recurrence]);
    const cleared = await projectCall({ project, method: 'PATCH', path: '/tasks/1', body: { recurrence: null } });
    expect((await cleared.json<{ task: TaskBody }>()).task.recurrence).toBeNull();
  });

  test('completing a recurring task answers the next occurrence and the feed lists both', async () => {
    const project = await createOwnedProject();
    await addedTasks({ project, tasks: [{ title: 'Water', notes: 'By the window', due_date: DUE_DATE, recurrence: DAILY }] });
    const [completion] = await completed({ project, numbers: [1] });
    expect(completion?.task).toMatchObject({ number: 1, state: TaskState.Done, recurrence: null });
    expect(completion?.next_occurrence).toMatchObject({
      number: 2,
      title: 'Water',
      notes: 'By the window',
      due_date: '2099-01-06',
      state: TaskState.Open,
      recurrence: DAILY,
    });
    expect((await changesOf(project)).tasks.map((task) => task.number)).toEqual([1, 2]);
  });

  test('a plain completion answers no next occurrence', async () => {
    const project = await createOwnedProject();
    await addedTasks({ project, tasks: [{ title: 'Once' }] });
    const [completion] = await completed({ project, numbers: [1] });
    expect(completion?.next_occurrence).toBeNull();
  });

  test('a reopen takes the untouched occurrence back and the feed lists it as deleted', async () => {
    const project = await createOwnedProject();
    await addedTasks({ project, tasks: [{ title: 'Water', due_date: DUE_DATE, recurrence: DAILY }] });
    await completed({ project, numbers: [1] });
    const reopened = await projectCall({ project, method: 'POST', path: '/tasks/reopen', body: { numbers: [1] } });
    expect((await reopened.json<{ tasks: { task: TaskBody }[] }>()).tasks[0]?.task).toMatchObject({
      state: TaskState.Open,
      recurrence: DAILY,
    });
    const changes = await changesOf(project);
    expect(changes.tasks.map((task) => task.number)).toEqual([1]);
    expect(changes.deleted_numbers).toEqual([2]);
  });
});

describe('completing a recurring task charges the bytes of the copy it stores', () => {
  const LONG_NOTES = 'n'.repeat(4_000);

  async function storedBytesOf(ownerId: string): Promise<number> {
    const row = await env.DIRECTORY.prepare('SELECT COALESCE(SUM(bytes), 0) AS total FROM owner_usage WHERE owner_id = ?')
      .bind(ownerId)
      .first<{ total: number }>();
    if (row === null) throw new Error('a sum answers one row');
    return row.total;
  }

  test('the owner route charges the title and notes of each occurrence it creates, and nothing for a plain task', async () => {
    const project = await createOwnedProject();
    await addedTasks({
      project,
      tasks: [
        { title: 'Water', notes: LONG_NOTES, recurrence: DAILY },
        { title: 'Once', notes: LONG_NOTES },
      ],
    });
    const before = await storedBytesOf(project.ownerId);
    await completed({ project, numbers: [1, 2, 1] });
    expect((await storedBytesOf(project.ownerId)) - before).toBe(textBytesOf(['Water', LONG_NOTES]));
  });

  test('the MCP done charges the same, beside its completion note', async () => {
    const project = await createOwnedProject();
    const client = await connectClient({ era: ClientEra.Modern, token: await seedProjectToken({ projectId: project.projectId }) });
    await callTool({ client, name: McpToolName.Add, args: { tasks: [{ title: 'Water', notes: LONG_NOTES, recurrence: DAILY }] } });
    const before = await storedBytesOf(project.ownerId);
    await callTool({ client, name: McpToolName.Done, args: { ids: ['T-1'], note: 'watered' } });
    expect((await storedBytesOf(project.ownerId)) - before).toBe(textBytesOf(['Water', LONG_NOTES, 'watered']));
  });
});

describe('bulk add on the owner API', () => {
  test('one request adds the most tasks a batch takes, in order', async () => {
    const project = await createOwnedProject();
    const titles = Array.from({ length: TASK_BATCH_MAX_SIZE }, (_, index) => `Line ${index + 1}`);
    const tasks = await addedTasks({ project, tasks: titles.map((title) => ({ title })) });
    expect(tasks.map((task) => task.title)).toEqual(titles);
  });

  test('one task more is batch_too_large and adds nothing', async () => {
    const project = await createOwnedProject();
    const tasks = Array.from({ length: TASK_BATCH_MAX_SIZE + 1 }, (_, index) => ({ title: `Line ${index + 1}` }));
    const response = await addTasks({ project, tasks });
    expect(response.status).toBe(HttpStatus.Unprocessable);
    expect(await response.json()).toEqual({ error: 'rule_violated', issue: RuleIssue.BatchTooLarge, index: null });
    expect((await changesOf(project)).tasks).toEqual([]);
  });
});

describe('the MCP tools carry the recurrence', () => {
  async function connected(): Promise<{ project: OwnedProject; client: Awaited<ReturnType<typeof connectClient>> }> {
    const project = await createOwnedProject();
    const client = await connectClient({ era: ClientEra.Modern, token: await seedProjectToken({ projectId: project.projectId }) });
    return { project, client };
  }

  test('add takes a recurrence, show and list print it', async () => {
    const { client } = await connected();
    const added = await callTool({
      client,
      name: McpToolName.Add,
      args: { tasks: [{ title: 'Water', due_date: DUE_DATE, recurrence: MONDAY_AND_THURSDAY }] },
    });
    expect(added.text).toBe('Added T-1 Water · due 2099-01-05 · repeats every monday, thursday');
    expect((await callTool({ client, name: McpToolName.Show, args: { id: 'T-1' } })).text).toContain('repeats every monday, thursday');
    expect((await callTool({ client, name: McpToolName.List, args: {} })).text).toContain(
      'T-1 Water · due 2099-01-05 · repeats every monday, thursday',
    );
  });

  test('each kind reads as a phrase', async () => {
    const { client } = await connected();
    const recurrences = [
      DAILY,
      { kind: RecurrenceKind.Weekdays },
      { kind: RecurrenceKind.Monthly, day: 31 },
      { kind: RecurrenceKind.EveryNDays, interval: 3 },
    ];
    const added = await callTool({
      client,
      name: McpToolName.Add,
      args: { tasks: recurrences.map((recurrence) => ({ title: 'Repeat', recurrence })) },
    });
    expect(added.text.split('\n')).toEqual([
      'Added T-1 Repeat · repeats every day',
      'Added T-2 Repeat · repeats every weekday',
      'Added T-3 Repeat · repeats monthly on day 31',
      'Added T-4 Repeat · repeats every 3 days',
    ]);
  });

  test('update sets and clears it, and a broken one answers the rule', async () => {
    const { client } = await connected();
    await callTool({ client, name: McpToolName.Add, args: { tasks: [{ title: 'Water' }] } });
    expect((await callTool({ client, name: McpToolName.Update, args: { id: 'T-1', recurrence: DAILY } })).text).toBe(
      'Updated T-1 Water · repeats every day',
    );
    expect((await callTool({ client, name: McpToolName.Update, args: { id: 'T-1', recurrence: null } })).text).toBe('Updated T-1 Water');
    expect(
      await callTool({
        client,
        name: McpToolName.Update,
        args: { id: 'T-1', recurrence: { kind: RecurrenceKind.EveryNDays, interval: 0 } },
      }),
    ).toEqual({ text: MCP_COPY.ruleIssue[RuleIssue.RecurrenceInvalid], isError: true });
  });

  test('done names the next occurrence and reopen takes it back', async () => {
    const { project, client } = await connected();
    await callTool({ client, name: McpToolName.Add, args: { tasks: [{ title: 'Water', due_date: DUE_DATE, recurrence: DAILY }] } });
    expect((await callTool({ client, name: McpToolName.Done, args: { ids: ['T-1'] } })).text).toBe(
      'Done T-1 Water · due 2099-01-05\nNext T-2 Water · due 2099-01-06 · repeats every day',
    );
    expect((await callTool({ client, name: McpToolName.Reopen, args: { ids: ['T-1'] } })).text).toBe(
      'Reopened T-1 Water · due 2099-01-05 · repeats every day',
    );
    expect((await changesOf(project)).deleted_numbers).toEqual([2]);
  });
});

describe('the open task cap and the undo of a recurring completion', () => {
  test('a reopen that takes the occurrence back passes at the cap, because the open count stays the same', async () => {
    const stub = newProjectStub();
    const openTasksMax = 2;
    unwrap(
      await stub.addTasks({
        openTasksMax,
        actor: AGENT_ACTOR,
        drafts: [
          {
            title: 'Water',
            notes: null,
            dueDate: null,
            dueTime: null,
            reminders: [],
            idempotencyKey: null,
            recurrence: { kind: RecurrenceKind.Daily },
          },
          { title: 'Other', notes: null, dueDate: null, dueTime: null, reminders: [], idempotencyKey: null, recurrence: null },
        ],
      }),
    );
    unwrap(await stub.completeTasks({ actor: AGENT_ACTOR, numbers: [1], note: null, today: TODAY }));
    const [reopened] = unwrap(await stub.reopenTasks({ actor: AGENT_ACTOR, numbers: [1], openTasksMax }));
    expect(reopened?.task).toMatchObject({ state: TaskState.Open, recurrence: { kind: RecurrenceKind.Daily } });
  });

  test('a reopen that adds an open task is still refused at the cap', async () => {
    const stub = newProjectStub();
    const openTasksMax = 1;
    const draft = { notes: null, dueDate: null, dueTime: null, reminders: [], idempotencyKey: null, recurrence: null };
    unwrap(await stub.addTasks({ openTasksMax, actor: AGENT_ACTOR, drafts: [{ title: 'Done', ...draft }] }));
    unwrap(await stub.completeTasks({ actor: AGENT_ACTOR, numbers: [1], note: null, today: TODAY }));
    unwrap(await stub.addTasks({ openTasksMax, actor: AGENT_ACTOR, drafts: [{ title: 'Open', ...draft }] }));
    const refused = await stub.reopenTasks({ actor: AGENT_ACTOR, numbers: [1], openTasksMax });
    expect(refused).toMatchObject({ ok: false, failure: { kind: ProjectFailureKind.LimitReached } });
    expect(unwrap(await stub.readTask({ number: 1 })).state).toBe(TaskState.Done);
  });
});
