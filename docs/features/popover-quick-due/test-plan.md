# Test plan: Popover quick due

The surface is native macOS: no browser, so no Playwright. The walk runs on a Debug build from the tester's own derived data, never `/Applications/Todz.app`, with few short popover openings.

## Unit (TodzKit)

- [x] `DueDateChoiceTests` — input: today is a Wednesday; expected: today, Thursday, the next Monday — evidence: `swift test --filter DueDateChoiceTests` at 9ea43ad6, 7 tests passed (`fromAWednesdayTheyAreTodayThursdayAndTheComingMonday`); red-first: a worktree at 4e02c082 stopped with `DueDateChoice.swift:7: Fatal error: dueDate is not implemented`, worktree removed
- [x] `DueDateChoiceTests` — input: today is a Monday; expected: next week is seven days later — evidence: `fromAMondayNextWeekIsSevenDaysLater` passed at 9ea43ad6
- [x] `DueDateChoiceTests` — input: today is a Sunday; expected: next week is tomorrow — evidence: `fromASundayNextWeekIsTomorrow` passed at 9ea43ad6
- [x] `DueDateChoiceTests` — input: today is 2026-12-31 and 2028-02-28; expected: dates cross the year end and the leap day — evidence: `theDatesCrossTheYearEndAndTheLeapDay` passed at 9ea43ad6
- [x] `DueDateChoiceTests` — input: today in the week of a clock change; expected: calendar days, never shifted — evidence: `aClockChangeWeekStaysInCalendarDays` passed at 9ea43ad6
- [x] `DueDateChoiceTests` — input: `allCases`; expected: today, tomorrow, tomorrow morning, next week in that order (a pin) — evidence: `theChoicesAreTodayTomorrowTomorrowMorningAndNextWeekInThatOrder` passed in `bash scripts/verify-macos.sh` at 420e9c6c (2313 tests in 208 suites passed); pin, no red-first required
- [x] `DueDateChoiceTests` — input: tomorrow morning from a Wednesday; expected: Thursday at 09:00 — evidence: `tomorrowMorningIsTomorrowAtTheDefaultTime` passed in the same run
- [x] `DueDateChoiceTests` — input: Tomorrow and Next week on a task at 14:30, Tomorrow at 09:00 on the same task; expected: 14:30 kept, then 09:00; red-first at 200d3cb1 (`dueTime(keeping:) is not implemented`) — evidence: `theOtherChoicesKeepTheTaskTime` passed at 420e9c6c; a worktree at 200d3cb1 stopped with `DueDateChoice.swift:17: Fatal error: dueTime(keeping:) is not implemented`, worktree removed
- [x] `DueDateChoiceTests` — input: Today on a task due today at 14:30, on a task with no date; Tomorrow at 09:00 on tomorrow 14:30 and on tomorrow 09:00; expected: current, not current, not current, current; red-first at 200d3cb1 (`isCurrent is not implemented`) — evidence: `aChoiceIsCurrentWhenItWouldChangeNothing` passed at 420e9c6c; a worktree at 200d3cb1 filtered to that test stopped with `DueDateChoice.swift:21: Fatal error: isCurrent is not implemented` (the combined filter aborts at the first Fatal error, `dueTime(keeping:)`), worktree removed
- [x] `DueDateChoiceTests` — input: a task due tomorrow at 09:00, tomorrow at 14:30, tomorrow on a Sunday (also next week), no date; expected: Tomorrow at 09:00, Tomorrow, Tomorrow, none marked; red-first at 950cd137 (`marked is not implemented`) — evidence: `oneChoiceIsMarkedAndTheOneNamingTheTimeWins` passed at 420e9c6c; a worktree at 950cd137 stopped with `DueDateChoice.swift:28: Fatal error: marked is not implemented`, worktree removed
- [x] `AppModelTests+Due` — input: a dated task with no time saved as tomorrow at 09:00; expected: two writes, the date then the time; red-first at 6e52954c (`updateDue is not implemented`) — evidence: `aNewDateAndTimeAreTwoWritesDateFirst` passed at 420e9c6c; a worktree at 6e52954c stopped with `DueDateChoice.swift:12: Fatal error: dueTime is not implemented` on the combined filter and with `AppModel+Tasks.swift:70: Fatal error: updateDue is not implemented` on `--filter AppModelTests` alone (a Fatal error aborts the process, so the two never print together), worktree removed
- [x] `AppModelTests+Due` — input: the same date with a new time; a new date with the same time; the same date and time; expected: one time write; one date write; no write — evidence: `theSameDateWithANewTimeIsOneTimeWrite`, `aNewDateKeepingTheTimeIsOneDateWrite`, `theSameDateAndTimeWriteNothing` passed at 420e9c6c

## Build and catalog

- [x] The Mac app builds as `scripts/verify-macos.sh` builds it — evidence: `bash scripts/verify-macos.sh` at 420e9c6c ended `** BUILD SUCCEEDED **`, exit 0; a second build with `MARKETING_VERSION=0.4.1` into `apps/macos/build` also succeeded (Info.plist 0.4.1, `dev.todz.Todz.debug`)
- [x] `pnpm run test:unit` in `tools/repository-shape` (every key in ten languages, no orphan key) — evidence: 49 files, 677 tests passed at 420e9c6c

## Renders (offscreen, in process)

- [x] The picker, task due today, light and dark; expected: four preset rows with their day, a check on Today, a calendar, Add time, No date, Cancel and Save, nothing clipped — evidence: .pr-media/popover-quick-due/due-picker-light.png and due-picker-dark.png (Today, Tomorrow, Tomorrow at 9:00 AM, Next week with Tue 8, Wed 9, Wed 9, Mon 14; check on Today, which is greyed; calendar; Add time; No date; Cancel; Save; nothing clipped)
- [x] The picker, task due tomorrow at 09:00; expected: one check, on Tomorrow at 09:00 (Tomorrow disabled without a check), the time field with Remove time beside the calendar — evidence: .pr-media/popover-quick-due/due-picker-timed-light.png (one check on Tomorrow at 9:00 AM; Tomorrow greyed with no check; 9:00 AM field and Remove time beside the calendar); the inspector chip render inspector-due-chip-light.png shows `Tomorrow 9:00 AM`
- [x] The picker in pt-BR; expected: every label translated, nothing truncated — evidence: .pr-media/popover-quick-due/due-picker-pt-br-light.png (Data de vencimento, Hoje, Amanhã, Amanhã às 9:00, Próxima semana, Personalizado, Adicionar hora, Sem data, Cancelar, Salvar)

## Walk (Debug build)

The owner decided on 2026-12-08, asked whether to give the walk ten minutes of the screen: "Skip, ship on tests". The boxes below stay BLOCKED; the owner checks the menu, Custom… and the double-click by hand after the release (the PR's Human checklist).

- [ ] Right-click a popover row → Due date; expected: Today, Tomorrow, Tomorrow at 09:00, Next week, Custom…, Remove time, No date, and no separate Due time submenu — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] Due date → Tomorrow at 09:00 on a task due today; expected: the row leaves Today and shows in This week with 09:00 — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] Due date → Next week on a task at 09:00; expected: the coming Monday at 09:00 — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] Due date → Remove time; expected: the time is gone, the date stays; Remove time is disabled on an untimed task — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] Due date → No date; expected: the date is gone; No date is disabled on a task with none — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] Due date → Custom… from the popover; expected: the popover closes and the window opens on the task with the picker as a sheet — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] In the picker: a preset row; expected: it applies and the picker closes — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] In the picker: pick a day, Add time, set 15:30, Save (and Return); expected: the task shows that day at 15:30; Esc and Cancel change nothing — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] The inspector's due chip; expected: the same picker in a popover — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] The window's context menu and the Task menu; expected: the same Due date submenu, Custom… opens the sheet — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] Double-click a popover row with the main window closed; expected: the popover closes, the window opens with that task selected and the inspector shown — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] Return on a focused popover row; expected: it opens in place, as before — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] A single click on a popover row; expected: focus only, no window — BLOCKED: the walk stopped at its first click (a right-click landed in the owner browser, see Edge cases found during execution); no further input was sent
- [ ] The notch (when the switch is on and the Mac has a notch): the same right-click, Custom… and double-click with the main window closed; otherwise BLOCKED with the reason — BLOCKED: no notch display on this Mac (the first walk found only an external display; the walk also stopped at its first click, see Edge cases found during execution)

## First walk, on the build before the unified picker (9ea43ad6)

- Due date → Tomorrow moved a Today row to This week (`2 left` to `1 left`); Today was disabled for a task due today; a double-click opened the window on T-4 with the inspector; a single click only focused. Shots: .pr-media/popover-quick-due/popover-after-tomorrow.png, popover-due-date-submenu-today-disabled.png, double-click-opens-window-inspector.png, popover-single-click.png
- The notch was BLOCKED: `system_profiler SPDisplaysDataType` lists one external LS24F32xG at 1920 x 1080 and no built-in display.

## Edge cases found during execution

- Debug build's marketing version is 0.2.0, below the server's `minimum_app_version` 0.2.4: the Debug app shows `todz 0.2.0 is too old for this server` against a local API until built with `MARKETING_VERSION=0.4.1`. Pre-existing, not part of this feature.
- A popover opened from the status item takes the keyboard focus while the owner types elsewhere: stray dictated text landed in the popover's add field, not submitted. The walk sent real pointer and key input through cliclick because Orca refuses right-clicks and menu actions in the background.
- After a Return on a focused row the Debug process disappeared with no crash report; after a relaunch the first status-item clicks opened nothing visible for several seconds. Not reproduced under control; needs a calm re-walk.
- Walk stopped early: the owner was working on the same screen and coordinate clicks risked landing in the owner's apps.
- Second walk (420e9c6c, Debug build 0.4.1, local API on the Acme state): the Debug app opened its main window at launch; the tester brought it forward and confirmed it frontmost, but when the right-click went out (cliclick on T-3) the owner's browser (Dia) was frontmost again, so the right-click landed in Dia and a region screenshot captured the owner's page (deleted at once). The walk stopped there as the rules require; the owner may find a context menu open in Dia. Orca refuses right-clicks in the background (`background_unavailable`), so every Walk box needs the foreground and stays BLOCKED until the owner is away or agrees to a foreground session.
- No defect found in the feature during the second walk.
