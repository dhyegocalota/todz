import type { CalendarDate, Recurrence } from './task';

export function normalizeRecurrence(recurrence: Recurrence | null): Recurrence | null {
  throw new Error(`normalizeRecurrence is not implemented for ${String(recurrence)}`);
}

export function nextDueDate({
  recurrence,
  dueDate,
  today,
}: {
  recurrence: Recurrence;
  dueDate: CalendarDate | null;
  today: CalendarDate;
}): CalendarDate {
  throw new Error(`nextDueDate is not implemented for ${String(recurrence)} ${String(dueDate)} ${today}`);
}
