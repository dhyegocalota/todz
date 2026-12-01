import type { Client } from '@modelcontextprotocol/client';
import { DueWindow, ReminderPreset, RuleIssue, TASK_REMINDERS_MAX, TaskState } from '@todz/types';
import { describe, expect, test } from 'vitest';
import { MCP_COPY, McpToolName } from '../src/mcp-copy';
import { calendarDateInTimeZone, wallTimeInTimeZone } from '../src/owner-today';
import { seedProjectWithToken } from './directory-seed';
import { ClientEra, callTool, connectClient } from './mcp-client';

const OWNER_TIME_ZONE = 'UTC';
const DUE_DAY = '2027-01-02';
const FIRST_MINUTE = '00:00';
const LAST_MINUTE = '23:59';

async function connectedClient(): Promise<Client> {
  const { token } = await seedProjectWithToken({ timeZone: OWNER_TIME_ZONE });
  return connectClient({ era: ClientEra.Modern, token });
}

function timedLine({ dueDate, dueTime, reminders }: { dueDate: string; dueTime: string; reminders: ReminderPreset[] }): string {
  const labels = reminders.map((preset) => MCP_COPY.reminderLabel[preset]);
  return `T-1 Call the bank${MCP_COPY.dueAt({ dueDate, dueTime })}${MCP_COPY.remindersOn(labels)}`;
}

describe('due time and reminders through MCP', () => {
  test('add takes a time and reminders and answers them in the preset order', async () => {
    const client = await connectedClient();
    const added = await callTool({
      client,
      name: McpToolName.Add,
      args: {
        tasks: [
          { title: 'Call the bank', due_date: DUE_DAY, due_time: '14:30', reminders: [ReminderPreset.OneDayBefore, ReminderPreset.AtTime] },
        ],
      },
    });
    const line = timedLine({ dueDate: DUE_DAY, dueTime: '14:30', reminders: [ReminderPreset.AtTime, ReminderPreset.OneDayBefore] });
    expect(added).toEqual({ text: `${MCP_COPY.added} ${line}`, isError: undefined });
  });

  test('update moves the time, show and list print it, and clearing the date clears both', async () => {
    const client = await connectedClient();
    await callTool({ client, name: McpToolName.Add, args: { tasks: [{ title: 'Call the bank', due_date: DUE_DAY }] } });
    const updated = await callTool({
      client,
      name: McpToolName.Update,
      args: { id: 'T-1', due_time: '09:15', reminders: [ReminderPreset.FifteenMinutesBefore] },
    });
    const line = timedLine({ dueDate: DUE_DAY, dueTime: '09:15', reminders: [ReminderPreset.FifteenMinutesBefore] });
    expect(updated.text).toBe(`${MCP_COPY.updated} ${line}`);
    expect((await callTool({ client, name: McpToolName.Show, args: { id: 'T-1' } })).text).toBe(
      `${line}\n\n${MCP_COPY.stateLine(TaskState.Open)}`,
    );
    expect((await callTool({ client, name: McpToolName.List, args: {} })).text).toContain(line);
    const cleared = await callTool({ client, name: McpToolName.Update, args: { id: 'T-1', due_date: null } });
    expect(cleared.text).toBe(`${MCP_COPY.updated} T-1 Call the bank`);
  });

  test('a task due today at a minute already past in the owner zone lists as overdue', async () => {
    const client = await connectedClient();
    const now = Date.now();
    const today = calendarDateInTimeZone({ timeZone: OWNER_TIME_ZONE, now });
    const isFirstMinuteOfTheDay = wallTimeInTimeZone({ timeZone: OWNER_TIME_ZONE, now }) === FIRST_MINUTE;
    await callTool({
      client,
      name: McpToolName.Add,
      args: {
        tasks: [
          { title: 'Early', due_date: today, due_time: FIRST_MINUTE },
          { title: 'Late', due_date: today, due_time: LAST_MINUTE },
        ],
      },
    });
    const overdue = (await callTool({ client, name: McpToolName.List, args: { due: [DueWindow.Overdue] } })).text;
    const dueToday = (await callTool({ client, name: McpToolName.List, args: { due: [DueWindow.Today] } })).text;
    expect(overdue.includes('T-1 Early')).toBe(!isFirstMinuteOfTheDay);
    expect(overdue).not.toContain('T-2 Late');
    expect(dueToday).toContain('T-2 Late');
  });

  test('an unknown preset is an argument error and adds nothing', async () => {
    const client = await connectedClient();
    const answer = await callTool({
      client,
      name: McpToolName.Add,
      args: { tasks: [{ title: 'Call the bank', due_date: DUE_DAY, reminders: ['3_minutes_before'] }] },
    });
    expect(answer.isError).toBe(true);
    expect((await callTool({ client, name: McpToolName.List, args: {} })).text).not.toContain('Call the bank');
  });

  test('more reminders than a task holds is an argument error on add and update, before any dedupe', async () => {
    const client = await connectedClient();
    const reminders = Array.from({ length: TASK_REMINDERS_MAX + 1 }, () => ReminderPreset.AtTime);
    const added = await callTool({
      client,
      name: McpToolName.Add,
      args: { tasks: [{ title: 'Call the bank', due_date: DUE_DAY, due_time: '14:30', reminders }] },
    });
    expect(added.isError).toBe(true);
    await callTool({ client, name: McpToolName.Add, args: { tasks: [{ title: 'Pay the rent', due_date: DUE_DAY, due_time: '14:30' }] } });
    expect((await callTool({ client, name: McpToolName.Update, args: { id: 'T-1', reminders } })).isError).toBe(true);
    expect((await callTool({ client, name: McpToolName.List, args: {} })).text).not.toContain('Call the bank');
  });

  test('a reminder on an undated task answers the rule sentence', async () => {
    const client = await connectedClient();
    await callTool({ client, name: McpToolName.Add, args: { tasks: [{ title: 'Call the bank' }] } });
    expect(await callTool({ client, name: McpToolName.Update, args: { id: 'T-1', reminders: [ReminderPreset.OnTheDayAtNine] } })).toEqual({
      text: MCP_COPY.ruleIssue[RuleIssue.RemindersInvalid],
      isError: true,
    });
  });
});
