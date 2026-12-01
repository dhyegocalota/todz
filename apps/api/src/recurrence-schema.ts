import { RecurrenceKind, Weekday } from '@todz/types';
import { z } from 'zod';

export const RecurrenceSchema = z.discriminatedUnion('kind', [
  z.object({ kind: z.literal(RecurrenceKind.Daily) }),
  z.object({ kind: z.literal(RecurrenceKind.Weekdays) }),
  z.object({ kind: z.literal(RecurrenceKind.Weekly), days: z.array(z.enum(Weekday)) }),
  z.object({ kind: z.literal(RecurrenceKind.Monthly), day: z.number() }),
  z.object({ kind: z.literal(RecurrenceKind.EveryNDays), interval: z.number() }),
]);
