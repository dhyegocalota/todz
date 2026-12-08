# Tester briefing: Popover quick due

What changed (second build, after the owner asked for one Slack-like picker):
- `DueDateChoice` (TodzKit): today, tomorrow, tomorrow at 09:00 and the coming Monday; a preset without a time keeps the task's time; `isCurrent` says when a preset would change nothing.
- `AppModel.updateDue(task:dueDate:dueTime:)`: writes the date, then the time, each only when it changes.
- Every task menu (popover, notch, window, Task menu) has one **Due date** submenu: Today, Tomorrow, Tomorrow at 09:00, Next week, Custom…, Remove time, No date. The separate Due time submenu is gone.
- `DuePicker`: the presets as rows with their day and a check on the current one, a calendar, Add time or a time field with Remove time, No date, Cancel, Save. The inspector's due chip shows it in a popover; Custom… shows it as a sheet on the main window (from the popover or the notch it first opens the window on the task).
- `MenuBarRow`: a double-click reveals the task in the window. The window is now asked for through `MainWindowState.isMainWindowRequested`, which the menu bar label opens (the Dock-click path), instead of the SwiftUI environment action, so the notch can open it too. Return and the VoiceOver default action still open in place.

Red first:
- 4e02c082 `DueDateChoiceTests` stopped with `Fatal error: dueDate is not implemented` (green 93f7cdd0).
- 6e52954c stopped with `Fatal error: dueTime is not implemented` and `Fatal error: updateDue is not implemented` (green e066f861).
- 200d3cb1 stopped with `Fatal error: dueTime(keeping:) is not implemented` and `Fatal error: isCurrent is not implemented` (green 312439d6).

Proof in hand: `bash scripts/verify-macos.sh` at ab7a9c01: 2312 Swift tests green, Debug build succeeded; `pnpm run test:unit` in `tools/repository-shape`: 677 green.

Hypotheses to check on the Debug build (bundle `dev.todz.Todz.debug`, from `apps/macos/build`, built with `MARKETING_VERSION=0.4.1` so the local server accepts it): every Walk box in `test-plan.md`.

Known limits: this Mac has no notch display today; the menu bar panel cannot host a calendar, so Custom… goes through the window.
