# Tester briefing: UI comfort

What changed: sizes, type, rows and states across the window, the popover (now 400 pt wide) and every widget family; no agent attribution in the popover, the ribbon or the widgets (the window keeps it); the ribbon is an opaque accent pill; the menu bar count rolls with an accent pulse when it changes.

Proof already in hand: `swift test` in `apps/macos/TodzKit` (all green, including `ComfortMetricsTests`, `RibbonPillImageTests` and the count roll suites), the shape tests, the Mac app build, and the before and after offscreen renders attached to the PR.

Walk (never launch the app on the owner's screen; this lane did not):
- Window: Today, Inbox and a project show 44 pt rows without separators, a hover fill, a 28 pt checkbox, `A clear day` style empty states with an accent symbol and a New Task button; the sidebar rows are large with folder icons; the toolbar has a New Task button.
- Popover: 400 pt wide, rows 40 pt, no agent name on any row, an All done card with its own body line.
- Widgets: the small ring is 72 pt, Next up has its title first and a Done capsule, the list rows are 32 and 40 pt.
- Ribbon (Settings, on): an accent pill with white text; with Increase Contrast a darker pill.
- Count: add, complete and delete a task from several places; the digit rolls up or down with a short pulse, a burst of adds rolls once, Reduce Motion crossfades.

Known limits: the offscreen renderer cannot draw the sidebar material or the toolbar, and its text is larger than a real widget's, so the Next up title may wrap tighter than shown; the README window shots (real captures) were not refreshed, only the popover and medium widget shots.
