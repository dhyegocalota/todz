import { DueWindow, RuleIssue } from '@todz/types';
import { describe, expect, test } from 'vitest';
import { dueWindowOf, normalizeDueDate, parseCalendarDate } from './calendar-date';
import type { CalendarDate, WallTime } from './task';
import { violationIssueOf } from './test-support';

function calendarDate(text: string): CalendarDate {
  return text as CalendarDate;
}

describe('parseCalendarDate', () => {
  test.each(['2026-11-23', '2028-02-29', '2000-02-29', '2026-12-31'])('accepts %j', (text) => {
    expect(parseCalendarDate(text)).toBe(text);
  });

  test.each([
    '2026-02-29',
    '2026-13-01',
    '2026-11-31',
    '2026-1-5',
    '2026-11-23T00:00',
    '',
    '2100-02-29',
    '2026-00-10',
    '2026-11-00',
    ' 2026-11-23',
  ])('rejects %j', (text) => {
    expect(parseCalendarDate(text)).toBeNull();
  });
});

describe('normalizeDueDate', () => {
  test('null stays null', () => {
    expect(normalizeDueDate(null)).toBeNull();
  });

  test('a real day is kept', () => {
    expect(normalizeDueDate('2026-11-23')).toBe('2026-11-23');
  });

  test.each(['2026-02-30', '', 'tomorrow'])('rejects %j as DueDateInvalid', (text) => {
    expect(violationIssueOf(() => normalizeDueDate(text))).toBe(RuleIssue.DueDateInvalid);
  });
});

describe('dueWindowOf', () => {
  const today = calendarDate('2026-11-23');
  const time = '14:30' as WallTime;

  test('a task with no due date is undated', () => {
    expect(dueWindowOf({ dueDate: null, dueTime: null, today, time })).toBe(DueWindow.Undated);
  });

  test('a date before today is overdue', () => {
    expect(dueWindowOf({ dueDate: calendarDate('2026-11-22'), dueTime: null, today, time })).toBe(DueWindow.Overdue);
  });

  test('today is today', () => {
    expect(dueWindowOf({ dueDate: today, dueTime: null, today, time })).toBe(DueWindow.Today);
  });

  test.each([
    { dueTime: '14:29', expected: DueWindow.Overdue },
    { dueTime: '14:30', expected: DueWindow.Today },
    { dueTime: '14:31', expected: DueWindow.Today },
    { dueTime: '00:00', expected: DueWindow.Overdue },
  ])('due today at $dueTime is $expected at 14:30', ({ dueTime, expected }) => {
    expect(dueWindowOf({ dueDate: today, dueTime: dueTime as WallTime, today, time })).toBe(expected);
  });

  test('an untimed task due today stays today at 23:59', () => {
    expect(dueWindowOf({ dueDate: today, dueTime: null, today, time: '23:59' as WallTime })).toBe(DueWindow.Today);
  });

  test('a timed task due tomorrow is upcoming whatever the time now', () => {
    expect(dueWindowOf({ dueDate: calendarDate('2026-11-24'), dueTime: '00:00' as WallTime, today, time: '23:59' as WallTime })).toBe(
      DueWindow.Upcoming,
    );
  });

  test('a date after today is upcoming', () => {
    expect(dueWindowOf({ dueDate: calendarDate('2026-11-24'), dueTime: null, today, time })).toBe(DueWindow.Upcoming);
  });

  test.each([
    { today: '2026-12-31', dueDate: '2027-01-01', expected: DueWindow.Upcoming },
    { today: '2027-01-01', dueDate: '2026-12-31', expected: DueWindow.Overdue },
    { today: '2026-02-28', dueDate: '2026-03-01', expected: DueWindow.Upcoming },
  ])('month and year ends: today $today, due $dueDate is $expected', ({ today: todayText, dueDate, expected }) => {
    expect(dueWindowOf({ dueDate: calendarDate(dueDate), dueTime: null, today: calendarDate(todayText), time })).toBe(expected);
  });
});
