import { textBytesOf } from './owner-write-quota';
import type { ProjectStore } from './project-store';

// NB ADR 0132: completing a recurring task charges the title and notes its next occurrence stores.
export async function occurrenceBytesOf({
  project,
  numbers,
}: {
  project: DurableObjectStub<ProjectStore>;
  numbers: number[];
}): Promise<number> {
  const tasks = await project.readRecurringOpenTasks({ numbers });
  return textBytesOf(tasks.flatMap((task) => [task.title, task.notes]));
}
