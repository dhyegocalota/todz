# Plan: Popover week

**Spec:** spec.md
**Tier:** 🟡
**Seam:** TodzKit (`WeekAhead`, `WeekAheadPreference`, `MenuBarDay`, `MenuBarNavigation`, `AppModel`) and the popover views.

## Steps

- [ ] **Step 1:** red tests for `WeekAhead`, the preference, `AppModel.weekAhead` and the navigation; then the green model.
- [ ] **Step 2:** red tests for `reveal(task:in:)` and `MenuBarDay.showsWeekAhead`; then the green change.
- [ ] **Step 3:** the shared disclosure strip, the week views, the copy in ten locales and the hook in Today's rows.
- [ ] **Step 4:** the app build, the offscreen renders, the tester briefing and the PR.

## Failure modes

| Step | What breaks | Signal | Back out |
|------|-------------|--------|----------|
| 3 | The Done today strip regresses after the extraction | Done today render differs | Revert the strip extraction commit |
| 3 | A catalog key is missing a locale | The String Catalog test fails | Add the locale |
