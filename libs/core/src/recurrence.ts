import { MILLISECONDS_PER_DAY, MONTH_DAY_MAX, RECURRENCE_INTERVAL_MAX, RecurrenceKind, RuleIssue, Weekday } from '@todz/types';
import { daysInMonth, parseCalendarDate } from './calendar-date';
import { RuleViolation } from './errors';
import type { CalendarDate, Recurrence } from './task';

const ISO_DATE_LENGTH = 10;
const ONE_DAY = 1;
const FIRST_COUNT = 1;
const DAYS_PER_WEEK = 7;
const NEXT_MONTH = 1;
const FIRST_DAY_OF_MONTH = 1;
const MONTH_NUMBER_OFFSET = 1;
const WEEKDAY_OF_UTC_DAY: Weekday[] = [
  Weekday.Sunday,
  Weekday.Monday,
  Weekday.Tuesday,
  Weekday.Wednesday,
  Weekday.Thursday,
  Weekday.Friday,
  Weekday.Saturday,
];
const WORKING_DAYS: Weekday[] = [Weekday.Monday, Weekday.Tuesday, Weekday.Wednesday, Weekday.Thursday, Weekday.Friday];
const MONDAY_FIRST: Weekday[] = Object.values(Weekday);

function invalidRecurrence(): RuleViolation {
  return new RuleViolation({ issue: RuleIssue.RecurrenceInvalid });
}

function isCountWithin({ value, max }: { value: number; max: number }): boolean {
  return Number.isInteger(value) && value >= FIRST_COUNT && value <= max;
}

function normalizedCount({ value, max }: { value: number; max: number }): number {
  if (!isCountWithin({ value, max })) throw invalidRecurrence();
  return value;
}

function normalizedDays(days: Weekday[]): Weekday[] {
  const isEveryDayKnown = Array.isArray(days) && days.every((day) => MONDAY_FIRST.includes(day));
  const hasDays = isEveryDayKnown && days.length > 0;
  if (!hasDays) throw invalidRecurrence();
  return MONDAY_FIRST.filter((day) => days.includes(day));
}

export function normalizeRecurrence(recurrence: Recurrence | null): Recurrence | null {
  if (recurrence === null) return null;
  if (recurrence.kind === RecurrenceKind.Daily) return { kind: recurrence.kind };
  if (recurrence.kind === RecurrenceKind.Weekdays) return { kind: recurrence.kind };
  if (recurrence.kind === RecurrenceKind.Weekly) return { kind: recurrence.kind, days: normalizedDays(recurrence.days) };
  if (recurrence.kind === RecurrenceKind.Monthly) {
    return { kind: recurrence.kind, day: normalizedCount({ value: recurrence.day, max: MONTH_DAY_MAX }) };
  }
  if (recurrence.kind === RecurrenceKind.EveryNDays) {
    return { kind: recurrence.kind, interval: normalizedCount({ value: recurrence.interval, max: RECURRENCE_INTERVAL_MAX }) };
  }
  throw invalidRecurrence();
}

function calendarDateOf(date: Date): CalendarDate {
  const calendarDate = parseCalendarDate(date.toISOString().slice(0, ISO_DATE_LENGTH));
  if (calendarDate === null) throw new RuleViolation({ issue: RuleIssue.DueDateInvalid });
  return calendarDate;
}

function addDays({ date, days }: { date: CalendarDate; days: number }): CalendarDate {
  return calendarDateOf(new Date(Date.parse(date) + days * MILLISECONDS_PER_DAY));
}

function weekdayOf(date: CalendarDate): Weekday {
  const weekday = WEEKDAY_OF_UTC_DAY[new Date(Date.parse(date)).getUTCDay()];
  if (weekday === undefined) throw new Error('a date falls on one of seven days');
  return weekday;
}

function firstMatchAfter({ base, isMatch }: { base: CalendarDate; isMatch: (date: CalendarDate) => boolean }): CalendarDate {
  const match = Array.from({ length: DAYS_PER_WEEK }, (_, offset) => addDays({ date: base, days: offset + ONE_DAY })).find(isMatch);
  if (match === undefined) throw new Error('a rule on days of the week matches within a week');
  return match;
}

function clampedDayOf({ year, monthIndex, day }: { year: number; monthIndex: number; day: number }): CalendarDate {
  const date = new Date(0);
  date.setUTCFullYear(year, monthIndex, FIRST_DAY_OF_MONTH);
  const lastDay = daysInMonth({ year: date.getUTCFullYear(), month: date.getUTCMonth() + MONTH_NUMBER_OFFSET });
  date.setUTCDate(Math.min(day, lastDay));
  return calendarDateOf(date);
}

function monthlyAfter({ base, day }: { base: CalendarDate; day: number }): CalendarDate {
  const baseDate = new Date(Date.parse(base));
  const year = baseDate.getUTCFullYear();
  const monthIndex = baseDate.getUTCMonth();
  const inBaseMonth = clampedDayOf({ year, monthIndex, day });
  if (inBaseMonth > base) return inBaseMonth;
  return clampedDayOf({ year, monthIndex: monthIndex + NEXT_MONTH, day });
}

export function isSameRecurrence({ left, right }: { left: Recurrence | null; right: Recurrence | null }): boolean {
  return JSON.stringify(left) === JSON.stringify(right);
}

// NB ADR 0132: the next due date is the first date the rule matches strictly after the later of the due date and today.
export function nextDueDate({
  recurrence,
  dueDate,
  today,
}: {
  recurrence: Recurrence;
  dueDate: CalendarDate | null;
  today: CalendarDate;
}): CalendarDate {
  const isDueAfterToday = dueDate !== null && dueDate > today;
  const base = isDueAfterToday ? dueDate : today;
  if (recurrence.kind === RecurrenceKind.Daily) return addDays({ date: base, days: ONE_DAY });
  if (recurrence.kind === RecurrenceKind.Weekdays)
    return firstMatchAfter({ base, isMatch: (date) => WORKING_DAYS.includes(weekdayOf(date)) });
  if (recurrence.kind === RecurrenceKind.Weekly)
    return firstMatchAfter({ base, isMatch: (date) => recurrence.days.includes(weekdayOf(date)) });
  if (recurrence.kind === RecurrenceKind.Monthly) return monthlyAfter({ base, day: recurrence.day });
  return addDays({ date: base, days: recurrence.interval });
}
