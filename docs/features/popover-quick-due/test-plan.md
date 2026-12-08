# Test plan: Popover quick due

The surface is native macOS: no browser, so no Playwright. The walk runs on a Debug build from the tester's own derived data, never `/Applications/Todz.app`, with few short popover openings.

## Unit (TodzKit)

- [x] `DueDateChoiceTests` — input: today is a Wednesday; expected: today, Thursday, the next Monday — evidence: `swift test --filter DueDateChoiceTests` at 9ea43ad6, 7 tests passed (`fromAWednesdayTheyAreTodayThursdayAndTheComingMonday`); red-first: a worktree at 4e02c082 stopped with `DueDateChoice.swift:7: Fatal error: dueDate is not implemented`, worktree removed
- [x] `DueDateChoiceTests` — input: today is a Monday; expected: next week is seven days later — evidence: `fromAMondayNextWeekIsSevenDaysLater` passed at 9ea43ad6
- [x] `DueDateChoiceTests` — input: today is a Sunday; expected: next week is tomorrow — evidence: `fromASundayNextWeekIsTomorrow` passed at 9ea43ad6
- [x] `DueDateChoiceTests` — input: today is 2026-12-31 and 2028-02-28; expected: dates cross the year end and the leap day — evidence: `theDatesCrossTheYearEndAndTheLeapDay` passed at 9ea43ad6
- [x] `DueDateChoiceTests` — input: today in the week of a clock change; expected: calendar days, never shifted — evidence: `aClockChangeWeekStaysInCalendarDays` passed at 9ea43ad6
- [ ] `DueDateChoiceTests` — input: `allCases`; expected: today, tomorrow, tomorrow morning, next week in that order (a pin)
- [ ] `DueDateChoiceTests` — input: tomorrow morning from a Wednesday; expected: Thursday at 09:00
- [ ] `DueDateChoiceTests` — input: Tomorrow and Next week on a task at 14:30, Tomorrow at 09:00 on the same task; expected: 14:30 kept, then 09:00; red-first at 200d3cb1 (`dueTime(keeping:) is not implemented`)
- [ ] `DueDateChoiceTests` — input: Today on a task due today at 14:30, on a task with no date; Tomorrow at 09:00 on tomorrow 14:30 and on tomorrow 09:00; expected: current, not current, not current, current; red-first at 200d3cb1 (`isCurrent is not implemented`)
- [ ] `DueDateChoiceTests` — input: a task due tomorrow at 09:00, tomorrow at 14:30, tomorrow on a Sunday (also next week), no date; expected: Tomorrow at 09:00, Tomorrow, Tomorrow, none marked; red-first at 950cd137 (`marked is not implemented`)
- [ ] `AppModelTests+Due` — input: a dated task with no time saved as tomorrow at 09:00; expected: two writes, the date then the time; red-first at 6e52954c (`updateDue is not implemented`)
- [ ] `AppModelTests+Due` — input: the same date with a new time; a new date with the same time; the same date and time; expected: one time write; one date write; no write

## Build and catalog

- [ ] The Mac app builds as `scripts/verify-macos.sh` builds it
- [ ] `pnpm run test:unit` in `tools/repository-shape` (every key in ten languages, no orphan key)

## Renders (offscreen, in process)

- [ ] The picker, task due today, light and dark; expected: four preset rows with their day, a check on Today, a calendar, Add time, No date, Cancel and Save, nothing clipped
- [ ] The picker, task due tomorrow at 09:00; expected: one check, on Tomorrow at 09:00 (Tomorrow disabled without a check), the time field with Remove time beside the calendar
- [ ] The picker in pt-BR; expected: every label translated, nothing truncated

## Walk (Debug build)

- [ ] Right-click a popover row → Due date; expected: Today, Tomorrow, Tomorrow at 09:00, Next week, Custom…, Remove time, No date, and no separate Due time submenu
- [ ] Due date → Tomorrow at 09:00 on a task due today; expected: the row leaves Today and shows in This week with 09:00
- [ ] Due date → Next week on a task at 09:00; expected: the coming Monday at 09:00
- [ ] Due date → Remove time; expected: the time is gone, the date stays; Remove time is disabled on an untimed task
- [ ] Due date → No date; expected: the date is gone; No date is disabled on a task with none
- [ ] Due date → Custom… from the popover; expected: the popover closes and the window opens on the task with the picker as a sheet
- [ ] In the picker: a preset row; expected: it applies and the picker closes
- [ ] In the picker: pick a day, Add time, set 15:30, Save (and Return); expected: the task shows that day at 15:30; Esc and Cancel change nothing
- [ ] The inspector's due chip; expected: the same picker in a popover
- [ ] The window's context menu and the Task menu; expected: the same Due date submenu, Custom… opens the sheet
- [ ] Double-click a popover row with the main window closed; expected: the popover closes, the window opens with that task selected and the inspector shown
- [ ] Return on a focused popover row; expected: it opens in place, as before
- [ ] A single click on a popover row; expected: focus only, no window
- [ ] The notch (when the switch is on and the Mac has a notch): the same right-click, Custom… and double-click with the main window closed; otherwise BLOCKED with the reason

## First walk, on the build before the unified picker (9ea43ad6)

- Due date → Tomorrow moved a Today row to This week (`2 left` to `1 left`); Today was disabled for a task due today; a double-click opened the window on T-4 with the inspector; a single click only focused. Shots: .pr-media/popover-quick-due/popover-after-tomorrow.png, popover-due-date-submenu-today-disabled.png, double-click-opens-window-inspector.png, popover-single-click.png
- The notch was BLOCKED: `system_profiler SPDisplaysDataType` lists one external LS24F32xG at 1920 x 1080 and no built-in display.

## Edge cases found during execution

- Debug build's marketing version is 0.2.0, below the server's `minimum_app_version` 0.2.4: the Debug app shows `todz 0.2.0 is too old for this server` against a local API until built with `MARKETING_VERSION=0.4.1`. Pre-existing, not part of this feature.
- A popover opened from the status item takes the keyboard focus while the owner types elsewhere: stray dictated text landed in the popover's add field, not submitted. The walk sent real pointer and key input through cliclick because Orca refuses right-clicks and menu actions in the background.
- After a Return on a focused row the Debug process disappeared with no crash report; after a relaunch the first status-item clicks opened nothing visible for several seconds. Not reproduced under control; needs a calm re-walk.
- Walk stopped early: the owner was working on the same screen and coordinate clicks risked landing in the owner's apps.
