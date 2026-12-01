import type { ReminderPreset } from '@todz/types';
import type { CalendarDate, WallTime } from './task';

export function normalizeDueTime({ dueTime }: { dueTime: string | null; dueDate: CalendarDate | null }): WallTime | null {
  throw new Error(`normalizeDueTime is not implemented for ${dueTime}`);
}

export function normalizeReminders({
  reminders,
}: {
  reminders: ReminderPreset[];
  dueDate: CalendarDate | null;
  dueTime: WallTime | null;
}): ReminderPreset[] {
  throw new Error(`normalizeReminders is not implemented for ${reminders.length}`);
}
