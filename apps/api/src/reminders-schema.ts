import { ReminderPreset, TASK_REMINDERS_MAX } from '@todz/types';
import { z } from 'zod';

export const RemindersSchema = z.array(z.enum(ReminderPreset)).max(TASK_REMINDERS_MAX);
