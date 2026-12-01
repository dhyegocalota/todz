import { DueWindow, TaskState } from '@todz/types';
import { dueWindowOf } from './calendar-date';
import type { TaskStore } from './ports';
import type { CalendarDate, WallTime } from './task';

export type DueNow = { count: number; overdue: number };

export function dueNow({ store, today, time }: { store: TaskStore; today: CalendarDate; time: WallTime }): DueNow {
  const windows = store
    .listTasksInState(TaskState.Open)
    .map((task) => dueWindowOf({ dueDate: task.dueDate, dueTime: task.dueTime, today, time }));
  const overdue = windows.filter((window) => window === DueWindow.Overdue).length;
  const dueToday = windows.filter((window) => window === DueWindow.Today).length;
  return { count: overdue + dueToday, overdue };
}
