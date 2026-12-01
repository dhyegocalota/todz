# Test plan: Popover week

The surface is native macOS: no browser, so no Playwright. Visual proof comes from the offscreen renderer only.

## Unit (TodzKit)

- [ ] `WeekAheadTests` — input: tasks from yesterday to day 9; expected: only tomorrow through day 7, in order
- [ ] `WeekAheadTests` — input: 12 tasks; expected: 8 shown, 4 hidden, total 12; cut inside a day drops later days
- [ ] `WeekAheadTests` — input: the same instant in Tokyo and Los Angeles; expected: different windows
- [ ] `WeekAheadTests` — input: weeks across the autumn and spring clock changes and a year end; expected: seven calendar days
- [ ] `AppModelTests` — input: two workspaces, one hidden, then All, then lock on; expected: only shown workspaces' tasks
- [ ] `WeekAheadPreferenceTests` — input: fresh defaults; expected: collapsed, an owner choice survives registering
- [ ] `MenuBarDayTests` — input: each screen with and without upcoming tasks; expected: shown on active, all done and empty, hidden when closing the day, loading, failed or nothing upcoming
- [ ] `MenuBarNavigationTests` — input: strip collapsed and expanded; expected: strip and rows follow Done today
- [ ] `AppModelTests` — input: reveal in Upcoming; expected: Upcoming selected with the task

## Build and catalog

- [ ] The Mac app builds as `scripts/verify.sh` builds it
- [ ] `pnpm --filter @todz/repository-shape test`

## Offscreen renders

- [ ] Collapsed, expanded and capped, light, dark and Arabic, match the ui-comfort popover
