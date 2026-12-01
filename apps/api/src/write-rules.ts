import {
  type Recurrence,
  type TaskDraft,
  assertBatchSize,
  normalizeCompletionNote,
  normalizeName,
  normalizeNotes,
  normalizeRecurrence,
  normalizeTitle,
  validateDrafts,
} from '@todz/core';
import { type ProjectFailure, resultOf } from './project-result';

function failureOf(run: () => void): ProjectFailure | null {
  const result = resultOf(run);
  if (result.ok) return null;
  return result.failure;
}

export function draftsFailureOf(drafts: TaskDraft[]): ProjectFailure | null {
  return failureOf(() => validateDrafts(drafts));
}

export function fieldsFailureOf({
  title,
  notes,
  recurrence,
}: {
  title?: string;
  notes?: string | null;
  recurrence?: Recurrence | null;
}): ProjectFailure | null {
  return failureOf(() => {
    if (title !== undefined) normalizeTitle(title);
    if (notes !== undefined) normalizeNotes(notes);
    if (recurrence !== undefined) normalizeRecurrence(recurrence);
  });
}

export function nameFailureOf(name: string): ProjectFailure | null {
  return failureOf(() => normalizeName(name));
}

export function batchFailureOf(size: number): ProjectFailure | null {
  return failureOf(() => assertBatchSize(size));
}

export function completionFailureOf({ size, note }: { size: number; note: string | null }): ProjectFailure | null {
  return failureOf(() => {
    assertBatchSize(size);
    normalizeCompletionNote(note);
  });
}
