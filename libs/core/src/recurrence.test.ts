import { MONTH_DAY_MAX, RECURRENCE_INTERVAL_MAX, RecurrenceKind, RuleIssue, Weekday } from '@todz/types';
import { describe, expect, test } from 'vitest';
import { nextDueDate, normalizeRecurrence } from './recurrence';
import type { CalendarDate, Recurrence } from './task';
import { violationIssueOf } from './test-support';

const DAILY: Recurrence = { kind: RecurrenceKind.Daily };
const WEEKDAYS: Recurrence = { kind: RecurrenceKind.Weekdays };
const MONDAY_AND_THURSDAY: Recurrence = { kind: RecurrenceKind.Weekly, days: [Weekday.Monday, Weekday.Thursday] };

type NextCase = { name: string; recurrence: Recurrence; dueDate: string | null; today: string; expected: string };

function calendarDate(text: string): CalendarDate {
  return text as CalendarDate;
}

function next({ recurrence, dueDate, today }: { recurrence: Recurrence; dueDate: string | null; today: string }): string | null {
  return nextDueDate({ recurrence, dueDate: dueDate === null ? null : calendarDate(dueDate), today: calendarDate(today) });
}

describe('nextDueDate', () => {
  test.each<NextCase>([
    { name: 'daily, done on the day it is due', recurrence: DAILY, dueDate: '2026-12-01', today: '2026-12-01', expected: '2026-12-02' },
    { name: 'daily across a year end', recurrence: DAILY, dueDate: '2026-12-31', today: '2026-12-31', expected: '2027-01-01' },
    { name: 'weekdays on a Friday', recurrence: WEEKDAYS, dueDate: '2026-12-04', today: '2026-12-04', expected: '2026-12-07' },
    { name: 'weekdays on a Saturday', recurrence: WEEKDAYS, dueDate: '2026-12-05', today: '2026-12-05', expected: '2026-12-07' },
    { name: 'weekdays on a Tuesday', recurrence: WEEKDAYS, dueDate: '2026-12-01', today: '2026-12-01', expected: '2026-12-02' },
    {
      name: 'weekly on Monday and Thursday, done on Monday',
      recurrence: MONDAY_AND_THURSDAY,
      dueDate: '2026-11-30',
      today: '2026-11-30',
      expected: '2026-12-03',
    },
    {
      name: 'weekly on Monday and Thursday, done on Thursday',
      recurrence: MONDAY_AND_THURSDAY,
      dueDate: '2026-12-03',
      today: '2026-12-03',
      expected: '2026-12-07',
    },
    {
      name: 'weekly on Sunday alone',
      recurrence: { kind: RecurrenceKind.Weekly, days: [Weekday.Sunday] },
      dueDate: '2026-12-06',
      today: '2026-12-06',
      expected: '2026-12-13',
    },
    {
      name: 'monthly on the 15th, before it in the month',
      recurrence: { kind: RecurrenceKind.Monthly, day: 15 },
      dueDate: '2026-12-01',
      today: '2026-12-01',
      expected: '2026-12-15',
    },
    {
      name: 'monthly on the 15th, on it',
      recurrence: { kind: RecurrenceKind.Monthly, day: 15 },
      dueDate: '2026-12-15',
      today: '2026-12-15',
      expected: '2027-01-15',
    },
    {
      name: 'monthly on the 31st into February',
      recurrence: { kind: RecurrenceKind.Monthly, day: 31 },
      dueDate: '2026-01-31',
      today: '2026-01-31',
      expected: '2026-02-28',
    },
    {
      name: 'monthly on the 31st back from February',
      recurrence: { kind: RecurrenceKind.Monthly, day: 31 },
      dueDate: '2026-02-28',
      today: '2026-02-28',
      expected: '2026-03-31',
    },
    {
      name: 'monthly on the 29th in a leap year',
      recurrence: { kind: RecurrenceKind.Monthly, day: 29 },
      dueDate: '2028-01-29',
      today: '2028-01-29',
      expected: '2028-02-29',
    },
    {
      name: 'every 3 days, overdue',
      recurrence: { kind: RecurrenceKind.EveryNDays, interval: 3 },
      dueDate: '2026-12-01',
      today: '2026-12-05',
      expected: '2026-12-08',
    },
    {
      name: 'every 365 days',
      recurrence: { kind: RecurrenceKind.EveryNDays, interval: RECURRENCE_INTERVAL_MAX },
      dueDate: '2027-12-01',
      today: '2027-12-01',
      expected: '2028-11-30',
    },
    { name: 'daily, undated', recurrence: DAILY, dueDate: null, today: '2026-12-01', expected: '2026-12-02' },
    { name: 'daily, three days overdue', recurrence: DAILY, dueDate: '2026-11-28', today: '2026-12-01', expected: '2026-12-02' },
    { name: 'daily, done early', recurrence: DAILY, dueDate: '2026-12-10', today: '2026-12-01', expected: '2026-12-11' },
  ])('$name', ({ recurrence, dueDate, today, expected }) => {
    expect(next({ recurrence, dueDate, today })).toBe(expected);
  });
});

describe('nextDueDate at the end of the calendar', () => {
  test.each<Recurrence>([
    DAILY,
    WEEKDAYS,
    MONDAY_AND_THURSDAY,
    { kind: RecurrenceKind.Monthly, day: 31 },
    { kind: RecurrenceKind.EveryNDays, interval: 3 },
  ])('%j has no date after 9999-12-31', (recurrence) => {
    expect(nextDueDate({ recurrence, dueDate: calendarDate('9999-12-31'), today: calendarDate('2026-12-01') })).toBeNull();
  });

  test('a monthly day still found in the last month answers it', () => {
    const recurrence: Recurrence = { kind: RecurrenceKind.Monthly, day: 31 };
    expect(nextDueDate({ recurrence, dueDate: calendarDate('9999-12-01'), today: calendarDate('2026-12-01') })).toBe('9999-12-31');
  });
});

describe('normalizeRecurrence', () => {
  test('null stays null', () => {
    expect(normalizeRecurrence(null)).toBeNull();
  });

  test('weekly days come back distinct and Monday first', () => {
    const recurrence: Recurrence = {
      kind: RecurrenceKind.Weekly,
      days: [Weekday.Sunday, Weekday.Thursday, Weekday.Monday, Weekday.Thursday],
    };
    expect(normalizeRecurrence(recurrence)).toEqual({
      kind: RecurrenceKind.Weekly,
      days: [Weekday.Monday, Weekday.Thursday, Weekday.Sunday],
    });
  });

  test('a kind keeps only its own fields', () => {
    const recurrence = { kind: RecurrenceKind.Daily, day: 3 } as Recurrence;
    expect(normalizeRecurrence(recurrence)).toEqual({ kind: RecurrenceKind.Daily });
  });

  test.each([
    { kind: RecurrenceKind.Weekly, days: [] },
    { kind: RecurrenceKind.Weekly, days: ['someday'] },
    { kind: RecurrenceKind.Monthly, day: 0 },
    { kind: RecurrenceKind.Monthly, day: MONTH_DAY_MAX + 1 },
    { kind: RecurrenceKind.Monthly, day: 1.5 },
    { kind: RecurrenceKind.EveryNDays, interval: 0 },
    { kind: RecurrenceKind.EveryNDays, interval: RECURRENCE_INTERVAL_MAX + 1 },
    { kind: RecurrenceKind.EveryNDays, interval: 1.5 },
    { kind: 'yearly' },
  ])('refuses %j', (recurrence) => {
    expect(violationIssueOf(() => normalizeRecurrence(recurrence as Recurrence))).toBe(RuleIssue.RecurrenceInvalid);
  });

  test.each([
    { kind: RecurrenceKind.Monthly, day: 1 },
    { kind: RecurrenceKind.Monthly, day: MONTH_DAY_MAX },
    { kind: RecurrenceKind.EveryNDays, interval: 1 },
    { kind: RecurrenceKind.EveryNDays, interval: RECURRENCE_INTERVAL_MAX },
  ])('accepts the bound %j', (recurrence) => {
    expect(normalizeRecurrence(recurrence as Recurrence)).toEqual(recurrence);
  });
});
