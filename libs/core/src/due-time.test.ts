import { ReminderPreset, RuleIssue } from '@todz/types';
import { describe, expect, test } from 'vitest';
import { normalizeDueTime, normalizeReminders } from './due-time';
import type { CalendarDate, WallTime } from './task';
import { violationIssueOf } from './test-support';

const DUE_DAY = '2026-12-04' as CalendarDate;
const HALF_PAST_TWO = '14:30' as WallTime;

describe('normalizeDueTime', () => {
  test('null stays null, with or without a date', () => {
    expect(normalizeDueTime({ dueTime: null, dueDate: DUE_DAY })).toBeNull();
    expect(normalizeDueTime({ dueTime: null, dueDate: null })).toBeNull();
  });

  test.each(['14:30', '00:00', '23:59', '09:05'])('keeps %j on a dated task', (text) => {
    expect(normalizeDueTime({ dueTime: text, dueDate: DUE_DAY })).toBe(text);
  });

  test.each(['7:30', '24:00', '14:60', '14:30:00', '', 'noon', ' 14:30'])('rejects %j as DueTimeInvalid', (text) => {
    expect(violationIssueOf(() => normalizeDueTime({ dueTime: text, dueDate: DUE_DAY }))).toBe(RuleIssue.DueTimeInvalid);
  });

  test('a time without a date is DueTimeInvalid', () => {
    expect(violationIssueOf(() => normalizeDueTime({ dueTime: '14:30', dueDate: null }))).toBe(RuleIssue.DueTimeInvalid);
  });
});

describe('normalizeReminders', () => {
  test('none stays none, even undated', () => {
    expect(normalizeReminders({ reminders: [], dueDate: null, dueTime: null })).toEqual([]);
  });

  test('a timed task takes timed presets, answered in the preset order', () => {
    const reminders = [ReminderPreset.OneDayBefore, ReminderPreset.AtTime];
    expect(normalizeReminders({ reminders, dueDate: DUE_DAY, dueTime: HALF_PAST_TWO })).toEqual([
      ReminderPreset.AtTime,
      ReminderPreset.OneDayBefore,
    ]);
  });

  test('a repeated preset counts once', () => {
    const reminders = [ReminderPreset.FifteenMinutesBefore, ReminderPreset.FifteenMinutesBefore];
    expect(normalizeReminders({ reminders, dueDate: DUE_DAY, dueTime: HALF_PAST_TWO })).toEqual([ReminderPreset.FifteenMinutesBefore]);
  });

  test('a dated task without a time takes the all-day presets', () => {
    const reminders = [ReminderPreset.OneWeekBeforeAtNine, ReminderPreset.OnTheDayAtNine];
    expect(normalizeReminders({ reminders, dueDate: DUE_DAY, dueTime: null })).toEqual([
      ReminderPreset.OnTheDayAtNine,
      ReminderPreset.OneWeekBeforeAtNine,
    ]);
  });

  test.each([
    { name: 'an all-day preset on a timed task', reminders: [ReminderPreset.OnTheDayAtNine], dueDate: DUE_DAY, dueTime: HALF_PAST_TWO },
    { name: 'a timed preset on an all-day task', reminders: [ReminderPreset.AtTime], dueDate: DUE_DAY, dueTime: null },
    { name: 'a reminder on an undated task', reminders: [ReminderPreset.OneDayBeforeAtNine], dueDate: null, dueTime: null },
    {
      name: 'three distinct presets',
      reminders: [ReminderPreset.AtTime, ReminderPreset.FiveMinutesBefore, ReminderPreset.OneHourBefore],
      dueDate: DUE_DAY,
      dueTime: HALF_PAST_TWO,
    },
    { name: 'a name outside the list', reminders: ['3_minutes_before' as ReminderPreset], dueDate: DUE_DAY, dueTime: HALF_PAST_TWO },
  ])('$name is RemindersInvalid', ({ reminders, dueDate, dueTime }) => {
    expect(violationIssueOf(() => normalizeReminders({ reminders, dueDate, dueTime }))).toBe(RuleIssue.RemindersInvalid);
  });
});
