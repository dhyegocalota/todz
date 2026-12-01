# 0145. The popover shows the next seven days as a collapsed strip capped at eight rows

- Status: Accepted (the loop's call)
- Date: 2026-12-01
- Deciders: Claude (the build loop's call, under the owner's order of 2026-12-01: "tambem no menu bar eu quero poder ver de forma minimzada/colapsada as upcoming tasks da semana")
- Inspired by: [0129](0129-comfort-is-one-token-set-in-todzkit-with-targets-of-28-points-in-the-app-and-24-in-the-popover-and-one-step-up-the-type-ramp.md)

The loop's call: under Today's rows the popover (and the notch that hosts it) shows a "N this week" strip, collapsed by default and remembered in the app's defaults. Expanded it lists the open tasks due tomorrow through the seventh day, grouped by day, in the popover's own rows, at most eight rows deep, then a "Show all in todz" link to the window's Upcoming list; today and overdue stay with Today, and it hides when nothing is upcoming, while closing the day and on the loading and failed screens; it does show under the empty Today state, when the week matters most. Expanding scrolls the strip's header to the top with the disclosure motion (instantly under Reduce Motion), and "Show all in todz" is a keyboard target that Return activates. The window is counted in calendar days (`CalendarDate`), so a clock change never shortens it. Rejected: a pinned section that is always open (it pushes Today down), counting pending adds (a row would flicker in and out), and a separate view model per surface (the notch reuses the popover's view). Reopen it if the owner wants more than a glance.
