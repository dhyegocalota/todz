import { RecurrenceKind, TaskState } from '@todz/types';
import { describe, expect, test } from 'vitest';
import { HttpStatus } from '../src/http-status';
import { MCP_COPY, McpToolName } from '../src/mcp-copy';
import { seedOwnerToken, seedProjectToken } from './directory-seed';
import { ClientEra, callTool, connectClient } from './mcp-client';
import { type OwnedProject, type SignedInOwner, ownerCall, projectCall, signInOwner } from './owner-client';

const DUE_DATE = '2099-01-05';
const DAILY = { kind: RecurrenceKind.Daily };
const NOT_FOUND = { error: 'not_found' };

type ProjectBody = { id: string; name: string; is_inbox: boolean };
type TaskBody = { number: number; title: string; notes: string | null; due_date: string | null; state: TaskState; recurrence: unknown };
type HistoryBody = { action: string; note: string | null };
type Account = { owner: SignedInOwner; workInbox: OwnedProject; website: OwnedProject; homeInbox: OwnedProject };

async function createdWorkspace({ owner, name }: { owner: SignedInOwner; name: string }): Promise<{ id: string; inbox: OwnedProject }> {
  const response = await ownerCall({ method: 'POST', path: '/owner/workspaces', token: owner.token, body: { name } });
  const { workspace } = await response.json<{ workspace: { id: string; projects: ProjectBody[] } }>();
  const [inbox] = workspace.projects;
  if (inbox === undefined) throw new Error('a workspace has an Inbox');
  return { id: workspace.id, inbox: { ...owner, projectId: inbox.id } };
}

async function account(): Promise<Account> {
  const owner = await signInOwner();
  const work = await createdWorkspace({ owner, name: 'Work' });
  const created = await ownerCall({
    method: 'POST',
    path: `/owner/workspaces/${work.id}/projects`,
    token: owner.token,
    body: { name: 'Website' },
  });
  const { project } = await created.json<{ project: ProjectBody }>();
  const home = await createdWorkspace({ owner, name: 'Home' });
  return { owner, workInbox: work.inbox, website: { ...owner, projectId: project.id }, homeInbox: home.inbox };
}

async function addTask({ project, task }: { project: OwnedProject; task: Record<string, unknown> }): Promise<void> {
  const response = await projectCall({ project, method: 'POST', path: '/tasks', body: { tasks: [task] } });
  expect(response.status).toBe(HttpStatus.Created);
}

function moveTask({ project, number, destination }: { project: OwnedProject; number: number; destination: string }): Promise<Response> {
  return projectCall({ project, method: 'POST', path: `/tasks/${number}/move`, body: { destination } });
}

async function openTasksOf(project: OwnedProject): Promise<TaskBody[]> {
  const response = await projectCall({ project, method: 'GET', path: '/changes?cursor=0' });
  return (await response.json<{ tasks: TaskBody[] }>()).tasks;
}

async function arrivalNoteOf({ project, number }: { project: OwnedProject; number: number }): Promise<string | null> {
  const response = await projectCall({ project, method: 'GET', path: `/tasks/${number}/history` });
  const [created] = (await response.json<{ history: HistoryBody[] }>()).history;
  if (created === undefined) throw new Error('a task has a created line');
  return created.note;
}

describe('POST /owner/projects/:projectId/tasks/:number/move', () => {
  test('moves a task to a project of another workspace with its notes, due date and recurrence', async () => {
    const { website, homeInbox } = await account();
    await addTask({ project: website, task: { title: 'Renew the domain', notes: '## Steps', due_date: DUE_DATE, recurrence: DAILY } });
    const response = await moveTask({ project: website, number: 1, destination: homeInbox.projectId });
    expect(response.status).toBe(HttpStatus.Ok);
    const { task } = await response.json<{ task: TaskBody }>();
    expect(task).toMatchObject({
      number: 1,
      title: 'Renew the domain',
      notes: '## Steps',
      due_date: DUE_DATE,
      state: TaskState.Open,
      recurrence: DAILY,
    });
    expect(await openTasksOf(website)).toEqual([]);
    expect(await arrivalNoteOf({ project: homeInbox, number: 1 })).toBe(MCP_COPY.movedFromAnotherWorkspace);
  });

  test('a move inside one workspace names the source project', async () => {
    const { workInbox, website } = await account();
    await addTask({ project: workInbox, task: { title: 'Draft the copy' } });
    const response = await moveTask({ project: workInbox, number: 1, destination: website.projectId });
    expect(response.status).toBe(HttpStatus.Ok);
    expect(await arrivalNoteOf({ project: website, number: 1 })).toBe(MCP_COPY.movedFrom('Inbox'));
  });

  test('a done task arrives done', async () => {
    const { website, homeInbox } = await account();
    await addTask({ project: website, task: { title: 'Shipped' } });
    await projectCall({ project: website, method: 'POST', path: '/tasks/complete', body: { numbers: [1] } });
    const response = await moveTask({ project: website, number: 1, destination: homeInbox.projectId });
    expect((await response.json<{ task: TaskBody }>()).task.state).toBe(TaskState.Done);
  });

  test("another owner's project, the source itself and an unknown task are refused and nothing moves", async () => {
    const { website } = await account();
    const stranger = await account();
    await addTask({ project: website, task: { title: 'Stay' } });
    const foreign = await moveTask({ project: website, number: 1, destination: stranger.homeInbox.projectId });
    expect(foreign.status).toBe(HttpStatus.NotFound);
    expect(await foreign.json()).toEqual(NOT_FOUND);
    const itself = await moveTask({ project: website, number: 1, destination: website.projectId });
    expect(itself.status).toBe(HttpStatus.NotFound);
    expect(await itself.json()).toEqual(NOT_FOUND);
    const unknown = await moveTask({ project: website, number: 9, destination: stranger.homeInbox.projectId });
    expect(unknown.status).toBe(HttpStatus.NotFound);
    expect((await openTasksOf(website)).map((task) => task.title)).toEqual(['Stay']);
    expect(await openTasksOf(stranger.homeInbox)).toEqual([]);
  });

  test("a task in another owner's project cannot be moved out of it", async () => {
    const { homeInbox } = await account();
    const stranger = await account();
    await addTask({ project: stranger.website, task: { title: 'Theirs' } });
    const response = await moveTask({
      project: { ...homeInbox, projectId: stranger.website.projectId },
      number: 1,
      destination: homeInbox.projectId,
    });
    expect(response.status).toBe(HttpStatus.NotFound);
    expect((await openTasksOf(stranger.website)).map((task) => task.title)).toEqual(['Theirs']);
  });

  test('a body without a destination is a bad request', async () => {
    const { website } = await account();
    await addTask({ project: website, task: { title: 'Stay' } });
    const response = await projectCall({ project: website, method: 'POST', path: '/tasks/1/move', body: {} });
    expect(response.status).toBe(HttpStatus.BadRequest);
  });
});

describe('the MCP move across workspaces', () => {
  test('an owner grant moves a task to a project of another workspace', async () => {
    const { owner, website, homeInbox } = await account();
    const client = await connectClient({ era: ClientEra.Modern, token: await seedOwnerToken({ ownerId: owner.ownerId }) });
    await callTool({ client, name: McpToolName.Add, args: { project: website.projectId, tasks: [{ title: 'Renew', recurrence: DAILY }] } });
    const moved = await callTool({
      client,
      name: McpToolName.Move,
      args: { project: website.projectId, id: 'T-1', destination: homeInbox.projectId },
    });
    expect(moved).toEqual({ text: 'Moved T-1 Renew · repeats every day to Inbox as T-1', isError: undefined });
    const shown = await callTool({ client, name: McpToolName.Show, args: { project: homeInbox.projectId, id: 'T-1' } });
    expect(shown.text).toContain(MCP_COPY.movedFromAnotherWorkspace);
    expect(shown.text).toContain('repeats every day');
  });

  test("an owner grant cannot reach another owner's project", async () => {
    const { owner, website } = await account();
    const stranger = await account();
    const client = await connectClient({ era: ClientEra.Modern, token: await seedOwnerToken({ ownerId: owner.ownerId }) });
    await callTool({ client, name: McpToolName.Add, args: { project: website.projectId, tasks: [{ title: 'Stay' }] } });
    const refused = await callTool({
      client,
      name: McpToolName.Move,
      args: { project: website.projectId, id: 'T-1', destination: stranger.homeInbox.projectId },
    });
    expect(refused).toEqual({ text: MCP_COPY.accountNotFound, isError: true });
  });

  test('a project grant still moves only inside its workspace', async () => {
    const { website, homeInbox } = await account();
    const client = await connectClient({ era: ClientEra.Modern, token: await seedProjectToken({ projectId: website.projectId }) });
    await callTool({ client, name: McpToolName.Add, args: { tasks: [{ title: 'Stay' }] } });
    const refused = await callTool({ client, name: McpToolName.Move, args: { id: 'T-1', project: homeInbox.projectId } });
    expect(refused).toEqual({ text: MCP_COPY.projectNotInWorkspace, isError: true });
  });
});
