# Test plan: Popover quick due

The surface is native macOS: no browser, so no Playwright. The walk runs on a Debug build from the tester's own derived data, never `/Applications/Todz.app`, with few short popover openings.

## Unit (TodzKit)

- [ ] `DueDateChoiceTests` — input: today is a Wednesday; expected: today, Thursday, the next Monday
- [ ] `DueDateChoiceTests` — input: today is a Monday; expected: next week is seven days later
- [ ] `DueDateChoiceTests` — input: today is a Sunday; expected: next week is tomorrow
- [ ] `DueDateChoiceTests` — input: today is 2026-12-31 and 2028-02-28; expected: dates cross the year end and the leap day
- [ ] `DueDateChoiceTests` — input: today in the week of a clock change; expected: calendar days, never shifted
- [ ] `DueDateChoiceTests` — input: `allCases`; expected: today, tomorrow, next week in that order

## Build and catalog

- [ ] The Mac app builds as `scripts/verify-macos.sh` builds it
- [ ] `pnpm --filter @todz/repository-shape test` (every key in ten languages)

## Walk (Debug build)

- [ ] Right-click a popover row → Due date → Tomorrow; expected: the row leaves Today and shows in This week
- [ ] Right-click a task due today → Due date; expected: Today is disabled
- [ ] Right-click a task with no date → Due date; expected: No date is disabled; Due time and Remind me disabled as before
- [ ] Due date → No date on a dated task; expected: the date is gone in the inspector
- [ ] Due date → Next week; expected: the coming Monday in the inspector
- [ ] Double-click a popover row; expected: the popover closes, the window opens with that task selected and the inspector shown
- [ ] Return on a focused popover row; expected: it opens in place, as before
- [ ] A single click on a popover row; expected: focus only, no window
- [ ] The window's context menu and the Task menu show the same Due date submenu
- [ ] The notch (when the switch is on and the Mac has a notch): the same right-click and double-click; otherwise BLOCKED with the reason
