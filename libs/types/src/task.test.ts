import { describe, expect, test } from 'vitest';
import {
  ActorKind,
  CLIENT_NAME_MAX_LENGTH,
  COMPLETION_NOTE_MAX_LENGTH,
  DueWindow,
  HistoryAction,
  IDEMPOTENCY_KEY_MAX_LENGTH,
  INBOX_PROJECT_NAME,
  ORDER_KEY_MAX_LENGTH,
  LIST_LIMIT_MAX,
  REMINDER_ALL_DAY_TIME,
  ReminderKind,
  ReminderPreset,
  TASK_REMINDERS_MAX,
  MONTH_DAY_MAX,
  NAME_MAX_LENGTH,
  RECURRENCE_INTERVAL_MAX,
  RecurrenceKind,
  RuleIssue,
  SEARCH_TEXT_MAX_LENGTH,
  TASK_BATCH_MAX_SIZE,
  TASK_NOTES_MAX_LENGTH,
  TASK_SHORT_ID_PREFIX,
  TASK_TITLE_MAX_LENGTH,
  TaskField,
  TaskPlacement,
  TaskState,
  Weekday,
} from './index';

describe('task enums', () => {
  test('TaskState', () => {
    expect({ ...TaskState }).toEqual({ Open: 'open', Done: 'done' });
  });

  test('ActorKind', () => {
    expect({ ...ActorKind }).toEqual({ Owner: 'owner', Agent: 'agent' });
  });

  test('TaskField', () => {
    expect({ ...TaskField }).toEqual({
      Title: 'title',
      Notes: 'notes',
      DueDate: 'due_date',
      DueTime: 'due_time',
      Reminders: 'reminders',
      Order: 'order',
      Recurrence: 'recurrence',
    });
  });

  test('HistoryAction', () => {
    expect({ ...HistoryAction }).toEqual({
      Created: 'created',
      Updated: 'updated',
      Completed: 'completed',
      Reopened: 'reopened',
    });
  });

  test('DueWindow', () => {
    expect({ ...DueWindow }).toEqual({
      Overdue: 'overdue',
      Today: 'today',
      Upcoming: 'upcoming',
      Undated: 'undated',
    });
  });

  test('ReminderPreset', () => {
    expect(Object.values(ReminderPreset)).toEqual([
      'at_time',
      '5_minutes_before',
      '10_minutes_before',
      '15_minutes_before',
      '30_minutes_before',
      '1_hour_before',
      '2_hours_before',
      '1_day_before',
      '2_days_before',
      'on_the_day_at_9',
      '1_day_before_at_9',
      '2_days_before_at_9',
      '1_week_before_at_9',
    ]);
  });

  test('ReminderKind', () => {
    expect({ ...ReminderKind }).toEqual({ Timed: 'timed', AllDay: 'all_day' });
  });

  test('TaskPlacement', () => {
    expect({ ...TaskPlacement }).toEqual({ First: 'first', Last: 'last', Before: 'before', After: 'after' });
  });

  test('RuleIssue', () => {
    expect({ ...RuleIssue }).toEqual({
      TitleEmpty: 'title_empty',
      TitleTooLong: 'title_too_long',
      NotesTooLong: 'notes_too_long',
      CompletionNoteTooLong: 'completion_note_too_long',
      DueDateInvalid: 'due_date_invalid',
      DueTimeInvalid: 'due_time_invalid',
      RemindersInvalid: 'reminders_invalid',
      BatchEmpty: 'batch_empty',
      BatchTooLarge: 'batch_too_large',
      IdempotencyKeyInvalid: 'idempotency_key_invalid',
      ClientNameInvalid: 'client_name_invalid',
      TaskNumberInvalid: 'task_number_invalid',
      NothingToUpdate: 'nothing_to_update',
      PlacementAnchorInvalid: 'placement_anchor_invalid',
      SearchTextTooLong: 'search_text_too_long',
      LimitInvalid: 'limit_invalid',
      NameEmpty: 'name_empty',
      NameTooLong: 'name_too_long',
      TitleInvalid: 'title_invalid',
      NotesInvalid: 'notes_invalid',
      CompletionNoteInvalid: 'completion_note_invalid',
      NameInvalid: 'name_invalid',
      OrderKeyTooLong: 'order_key_too_long',
      ConfirmationMismatch: 'confirmation_mismatch',
      MoveConflict: 'move_conflict',
      TaskChanged: 'task_changed',
      DestinationGone: 'destination_gone',
      RecurrenceInvalid: 'recurrence_invalid',
    });
  });

  test('RecurrenceKind', () => {
    expect({ ...RecurrenceKind }).toEqual({
      Daily: 'daily',
      Weekdays: 'weekdays',
      Weekly: 'weekly',
      Monthly: 'monthly',
      EveryNDays: 'every_n_days',
    });
  });

  test('Weekday, Monday first', () => {
    expect(Object.values(Weekday)).toEqual(['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday']);
  });
});

describe('task constants', () => {
  test('every limit and name equals the spec', () => {
    expect({
      TASK_SHORT_ID_PREFIX,
      TASK_TITLE_MAX_LENGTH,
      TASK_NOTES_MAX_LENGTH,
      COMPLETION_NOTE_MAX_LENGTH,
      IDEMPOTENCY_KEY_MAX_LENGTH,
      CLIENT_NAME_MAX_LENGTH,
      TASK_BATCH_MAX_SIZE,
      LIST_LIMIT_MAX,
      SEARCH_TEXT_MAX_LENGTH,
      NAME_MAX_LENGTH,
      INBOX_PROJECT_NAME,
      ORDER_KEY_MAX_LENGTH,
      TASK_REMINDERS_MAX,
      REMINDER_ALL_DAY_TIME,
      RECURRENCE_INTERVAL_MAX,
      MONTH_DAY_MAX,
    }).toEqual({
      TASK_SHORT_ID_PREFIX: 'T-',
      TASK_TITLE_MAX_LENGTH: 500,
      TASK_NOTES_MAX_LENGTH: 20_000,
      COMPLETION_NOTE_MAX_LENGTH: 2_000,
      IDEMPOTENCY_KEY_MAX_LENGTH: 128,
      CLIENT_NAME_MAX_LENGTH: 64,
      TASK_BATCH_MAX_SIZE: 50,
      LIST_LIMIT_MAX: 100,
      SEARCH_TEXT_MAX_LENGTH: 200,
      NAME_MAX_LENGTH: 80,
      INBOX_PROJECT_NAME: 'Inbox',
      ORDER_KEY_MAX_LENGTH: 1_024,
      TASK_REMINDERS_MAX: 2,
      REMINDER_ALL_DAY_TIME: '09:00',
      RECURRENCE_INTERVAL_MAX: 365,
      MONTH_DAY_MAX: 31,
    });
  });
});
