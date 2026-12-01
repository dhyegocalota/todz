import { ReminderKind, ReminderPreset, RuleIssue, TASK_REMINDERS_MAX } from '@todz/types';
import { RuleViolation } from './errors';
import type { CalendarDate, WallTime } from './task';

const WALL_TIME_PATTERN = /^([01]\d|2[0-3]):[0-5]\d$/;
const PRESETS_IN_ORDER = Object.values(ReminderPreset);

const KIND_OF_PRESET: Record<ReminderPreset, ReminderKind> = {
  [ReminderPreset.AtTime]: ReminderKind.Timed,
  [ReminderPreset.FiveMinutesBefore]: ReminderKind.Timed,
  [ReminderPreset.TenMinutesBefore]: ReminderKind.Timed,
  [ReminderPreset.FifteenMinutesBefore]: ReminderKind.Timed,
  [ReminderPreset.ThirtyMinutesBefore]: ReminderKind.Timed,
  [ReminderPreset.OneHourBefore]: ReminderKind.Timed,
  [ReminderPreset.TwoHoursBefore]: ReminderKind.Timed,
  [ReminderPreset.OneDayBefore]: ReminderKind.Timed,
  [ReminderPreset.TwoDaysBefore]: ReminderKind.Timed,
  [ReminderPreset.OnTheDayAtNine]: ReminderKind.AllDay,
  [ReminderPreset.OneDayBeforeAtNine]: ReminderKind.AllDay,
  [ReminderPreset.TwoDaysBeforeAtNine]: ReminderKind.AllDay,
  [ReminderPreset.OneWeekBeforeAtNine]: ReminderKind.AllDay,
};

function remindersInvalid(): RuleViolation {
  return new RuleViolation({ issue: RuleIssue.RemindersInvalid });
}

export function parseWallTime(text: string): WallTime | null {
  if (!WALL_TIME_PATTERN.test(text)) return null;
  return text as WallTime;
}

export function reminderKindOf(dueTime: WallTime | null): ReminderKind {
  if (dueTime === null) return ReminderKind.AllDay;
  return ReminderKind.Timed;
}

export function normalizeDueTime({ dueTime, dueDate }: { dueTime: string | null; dueDate: CalendarDate | null }): WallTime | null {
  if (dueTime === null) return null;
  if (!WALL_TIME_PATTERN.test(dueTime)) throw new RuleViolation({ issue: RuleIssue.DueTimeInvalid });
  if (dueDate === null) throw new RuleViolation({ issue: RuleIssue.DueTimeInvalid });
  return dueTime as WallTime;
}

// NB ADR 0143: at most two distinct presets of the kind the due has, answered in the preset order.
export function normalizeReminders({
  reminders,
  dueDate,
  dueTime,
}: {
  reminders: ReminderPreset[];
  dueDate: CalendarDate | null;
  dueTime: WallTime | null;
}): ReminderPreset[] {
  const isEveryPresetKnown = reminders.every((preset) => PRESETS_IN_ORDER.includes(preset));
  if (!isEveryPresetKnown) throw remindersInvalid();
  const distinct = PRESETS_IN_ORDER.filter((preset) => reminders.includes(preset));
  if (distinct.length === 0) return [];
  if (dueDate === null) throw remindersInvalid();
  if (distinct.length > TASK_REMINDERS_MAX) throw remindersInvalid();
  const kind = reminderKindOf(dueTime);
  const isEveryPresetOfTheKind = distinct.every((preset) => KIND_OF_PRESET[preset] === kind);
  if (!isEveryPresetOfTheKind) throw remindersInvalid();
  return distinct;
}

export function isSameReminders({ left, right }: { left: ReminderPreset[]; right: ReminderPreset[] }): boolean {
  return left.length === right.length && left.every((preset, index) => preset === right[index]);
}
