# Tester briefing: Popover quick due

What changed:
- `DueDateChoice` (TodzKit): today, tomorrow and the coming Monday from the owner's today.
- `TaskScheduleMenus` gained a **Due date** submenu above Due time: Today, Tomorrow, Next week, a divider, No date. The entry equal to the current date is disabled; No date is disabled without a date. It shows in the popover's and the notch's row context menu, the window's context menu and the Task menu.
- `MenuBarRow`: a double-click reveals the task in the window (inspector shown) instead of opening it in place. Return and the VoiceOver default action still open in place.

Red first: `4e02c082` adds `DueDateChoiceTests` and a stub; the run stopped with `Fatal error: dueDate is not implemented` (the order test is a pin). Green in `93f7cdd0`.

Proof in hand: `bash scripts/verify-macos.sh` (2305 Swift tests green, Debug build succeeded) and `pnpm run test:unit` in `tools/repository-shape` (677 green, every catalog key in ten languages).

Hypotheses to check on the Debug build (bundle `dev.todz.Todz.debug`, from `apps/macos/build`):
- Due date → Tomorrow on a Today row removes it from Today and adds it to This week.
- Today is disabled for a task due today; No date is disabled for a task with no date.
- Next week sets the coming Monday, as the inspector shows.
- A double-click on a popover row closes the popover and opens the window on that task with the inspector.
- A single click only focuses; Return opens in place.
- The notch hosts the same view, so the same gestures work there when the switch is on and a notch display is attached.

Known limits: the notch needs a display with a notch.
