# Tester briefing: Popover week

What changed: a collapsed "N this week" strip under Today's rows in the popover (the notch hosts the same view). Expanded it lists tasks due tomorrow through day 7 under day headers, at most eight rows and then "Show all in todz". The Done today strip now shares the same disclosure view.

Proof already in hand: `swift test` in `apps/macos/TodzKit` (1933 tests green before the docs), the Debug app build as `scripts/verify-macos.sh` builds it, and offscreen renders (collapsed, expanded, capped; light, dark, Arabic, pt-BR).

Hypotheses to check (never launch the app on screen; use the renderer and tests):
- The strip count equals the tasks due in the window across shown workspaces only.
- Collapsed by default on a fresh defaults store; an expanded choice is remembered.
- Completing a week row (checkbox) removes it; clicking a row opens the window on Upcoming with the task selected.
- With nothing upcoming, while closing the day, and on the empty screen the strip is absent.

Known limits: no due time shown (the model has none until item 14); "Show all in todz" is not a keyboard target; expanding does not auto-scroll the popover to the strip; pending adds are not listed. `pnpm verify` stops at its doctor (chromium missing); the Swift tests and `pnpm --filter @todz/repository-shape test` were run directly.
