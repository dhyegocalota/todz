export enum TaskState {
  Open = 'open',
  Done = 'done',
}

export enum ActorKind {
  Owner = 'owner',
  Agent = 'agent',
}

export enum TaskField {
  Title = 'title',
  Notes = 'notes',
  DueDate = 'due_date',
  DueTime = 'due_time',
  Reminders = 'reminders',
  Order = 'order',
  Recurrence = 'recurrence',
}

export enum HistoryAction {
  Created = 'created',
  Updated = 'updated',
  Completed = 'completed',
  Reopened = 'reopened',
}

export enum DueWindow {
  Overdue = 'overdue',
  Today = 'today',
  Upcoming = 'upcoming',
  Undated = 'undated',
}

// NB ADR 0143: reminders are Calendar's presets, the timed ones first, then the all-day ones at REMINDER_ALL_DAY_TIME.
export enum ReminderPreset {
  AtTime = 'at_time',
  FiveMinutesBefore = '5_minutes_before',
  TenMinutesBefore = '10_minutes_before',
  FifteenMinutesBefore = '15_minutes_before',
  ThirtyMinutesBefore = '30_minutes_before',
  OneHourBefore = '1_hour_before',
  TwoHoursBefore = '2_hours_before',
  OneDayBefore = '1_day_before',
  TwoDaysBefore = '2_days_before',
  OnTheDayAtNine = 'on_the_day_at_9',
  OneDayBeforeAtNine = '1_day_before_at_9',
  TwoDaysBeforeAtNine = '2_days_before_at_9',
  OneWeekBeforeAtNine = '1_week_before_at_9',
}

export enum ReminderKind {
  Timed = 'timed',
  AllDay = 'all_day',
}

export enum TaskPlacement {
  First = 'first',
  Last = 'last',
  Before = 'before',
  After = 'after',
}

export enum RuleIssue {
  TitleEmpty = 'title_empty',
  TitleTooLong = 'title_too_long',
  NotesTooLong = 'notes_too_long',
  CompletionNoteTooLong = 'completion_note_too_long',
  DueDateInvalid = 'due_date_invalid',
  DueTimeInvalid = 'due_time_invalid',
  RemindersInvalid = 'reminders_invalid',
  BatchEmpty = 'batch_empty',
  BatchTooLarge = 'batch_too_large',
  IdempotencyKeyInvalid = 'idempotency_key_invalid',
  ClientNameInvalid = 'client_name_invalid',
  TaskNumberInvalid = 'task_number_invalid',
  NothingToUpdate = 'nothing_to_update',
  PlacementAnchorInvalid = 'placement_anchor_invalid',
  SearchTextTooLong = 'search_text_too_long',
  LimitInvalid = 'limit_invalid',
  NameEmpty = 'name_empty',
  NameTooLong = 'name_too_long',
  TitleInvalid = 'title_invalid',
  NotesInvalid = 'notes_invalid',
  CompletionNoteInvalid = 'completion_note_invalid',
  NameInvalid = 'name_invalid',
  OrderKeyTooLong = 'order_key_too_long',
  ConfirmationMismatch = 'confirmation_mismatch',
  MoveConflict = 'move_conflict',
  TaskChanged = 'task_changed',
  DestinationGone = 'destination_gone',
  RecurrenceInvalid = 'recurrence_invalid',
}

export enum RecurrenceKind {
  Daily = 'daily',
  Weekdays = 'weekdays',
  Weekly = 'weekly',
  Monthly = 'monthly',
  EveryNDays = 'every_n_days',
}

export enum Weekday {
  Monday = 'monday',
  Tuesday = 'tuesday',
  Wednesday = 'wednesday',
  Thursday = 'thursday',
  Friday = 'friday',
  Saturday = 'saturday',
  Sunday = 'sunday',
}

export const TASK_SHORT_ID_PREFIX = 'T-';
export const TASK_TITLE_MAX_LENGTH = 500;
export const TASK_NOTES_MAX_LENGTH = 20_000;
export const COMPLETION_NOTE_MAX_LENGTH = 2_000;
export const IDEMPOTENCY_KEY_MAX_LENGTH = 128;
export const CLIENT_NAME_MAX_LENGTH = 64;
export const TASK_BATCH_MAX_SIZE = 50;
export const LIST_LIMIT_MAX = 100;
export const SEARCH_TEXT_MAX_LENGTH = 200;
export const NAME_MAX_LENGTH = 80;
export const INBOX_PROJECT_NAME = 'Inbox';
export const ORDER_KEY_MAX_LENGTH = 1_024;
export const TASK_REMINDERS_MAX = 2;
export const REMINDER_ALL_DAY_TIME = '09:00';
export const RECURRENCE_INTERVAL_MAX = 365;
export const MONTH_DAY_MAX = 31;
