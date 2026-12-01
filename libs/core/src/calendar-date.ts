import { DueWindow, RuleIssue } from '@todz/types';
import { RuleViolation } from './errors';
import type { CalendarDate, WallTime } from './task';

const CALENDAR_DATE_PATTERN = /^(\d{4})-(\d{2})-(\d{2})$/;
const YEAR_GROUP = 1;
const MONTH_GROUP = 2;
const DAY_GROUP = 3;
const FIRST_MONTH = 1;
const LAST_MONTH = 12;
const LAST_DAY_OF_PREVIOUS_MONTH = 0;
const FIRST_DAY = 1;

export function daysInMonth({ year, month }: { year: number; month: number }): number {
  const lastDayOfMonth = new Date(0);
  lastDayOfMonth.setUTCFullYear(year, month, LAST_DAY_OF_PREVIOUS_MONTH);
  return lastDayOfMonth.getUTCDate();
}

export function parseCalendarDate(text: string): CalendarDate | null {
  const match = CALENDAR_DATE_PATTERN.exec(text);
  if (!match) return null;
  const year = Number(match[YEAR_GROUP]);
  const month = Number(match[MONTH_GROUP]);
  const day = Number(match[DAY_GROUP]);
  const isRealMonth = month >= FIRST_MONTH && month <= LAST_MONTH;
  if (!isRealMonth) return null;
  const isRealDay = day >= FIRST_DAY && day <= daysInMonth({ year, month });
  if (!isRealDay) return null;
  return text as CalendarDate;
}

export function normalizeDueDate(text: string | null): CalendarDate | null {
  if (text === null) return null;
  const dueDate = parseCalendarDate(text);
  if (dueDate === null) throw new RuleViolation({ issue: RuleIssue.DueDateInvalid });
  return dueDate;
}

// NB ADR 0143: a timed task is overdue once its minute has passed in the owner's zone.
export function dueWindowOf({
  dueDate,
  dueTime,
  today,
  time,
}: {
  dueDate: CalendarDate | null;
  dueTime: WallTime | null;
  today: CalendarDate;
  time: WallTime;
}): DueWindow {
  if (dueDate === null) return DueWindow.Undated;
  if (dueDate < today) return DueWindow.Overdue;
  if (dueDate > today) return DueWindow.Upcoming;
  const isPastItsMinute = dueTime !== null && dueTime < time;
  if (isPastItsMinute) return DueWindow.Overdue;
  return DueWindow.Today;
}
