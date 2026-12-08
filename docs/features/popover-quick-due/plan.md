# Plan: Popover quick due

**Spec:** spec.md
**Tier:** 🟢
**Seam:** TodzKit (`DueDateChoice`) and the app's shared task menus and popover row.

## Steps

- [x] **Step 1:** red tests for `DueDateChoice` with a stub that throws; then the green model.
- [x] **Step 2:** ~~`TaskDueDateMenu` in `Shared/`~~ (written inside `TaskScheduleMenus`, as Due time and Remind me are), placed first in `TaskScheduleMenus`, with "Due date" and "Next week" in the String Catalog in ten languages.
- [x] **Step 3:** the popover row's double-click reveals the task in the window.
- [ ] **Step 4:** the README, the docs pages in ten languages and the 0.4.1 release notes; the app build, the tester briefing and the PR.

## Failure modes

| Step | What breaks | Signal | Back out |
|------|-------------|--------|----------|
| 2 | A catalog key misses a language | The String Catalog test fails | Add the language |
| 2 | The submenu does not open in the notch panel | The tester's walk | Revert the menu commit |
| 3 | The window opens without the task selected | The tester's walk | Revert the gesture commit |
