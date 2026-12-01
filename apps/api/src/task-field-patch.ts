import type { Recurrence, TaskPatch } from '@todz/core';
import type { ReminderPreset } from '@todz/types';

type FieldArguments = {
  title?: string;
  notes?: string | null;
  due_date?: string | null;
  due_time?: string | null;
  reminders?: ReminderPreset[];
  recurrence?: Recurrence | null;
};

export function fieldPatchOf(fields: FieldArguments): TaskPatch {
  return {
    ...('title' in fields && { title: fields.title }),
    ...('notes' in fields && { notes: fields.notes }),
    ...('due_date' in fields && { dueDate: fields.due_date }),
    ...('due_time' in fields && { dueTime: fields.due_time }),
    ...('reminders' in fields && { reminders: fields.reminders }),
    ...('recurrence' in fields && { recurrence: fields.recurrence }),
  };
}
