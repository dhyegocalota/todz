# Notch glance and overdue flag

**Status:** Shipped 2026-12-03
**Tier:** 🟡
**Owner approval:** approved 2026-12-03 in the v1.4 block the owner approved on 2026-12-03 (loop PROMPT.md, v1.4 NOW), item 1: "quando ele tá fechado, ele não mostra nada… deveria mostrar alguma coisa ali, obviamente opcional… algo discreto das tasks que faltam… uma vez que uma task se torna overdue tanto o ícone do menubar, tanto o Notch deveria mostrar de forma proativa"; he picked A twice (an orange-red dot in the menu bar; two switches) and said "no more questions". Every other call is the loop's, recorded in the ADRs below.
**ADRs:** [0146](../../adr/0146-the-collapsed-notch-grows-two-ears-with-the-day-ring-and-what-is-left-for-owners-who-turn-them-on.md), [0147](../../adr/0147-the-overdue-dot-is-the-one-colour-in-the-menu-bar-outside-the-ribbon-system-red-on-an-image-inked-for-the-bar.md), [0148](../../adr/0148-a-timed-task-turning-overdue-is-announced-once-by-the-reminder-announcer-through-its-own-gate-surface-held-until-release.md); builds on [0036](../../adr/0036-the-menu-bar-icon-counts-today-s-open-tasks-behind-a-setting.md), [0065](../../adr/0065-the-day-temperature-steps-the-menu-bar-count-s-opacity-after-noon-and-washes-overdue-widget-rows-by-age-behind-a-setting.md), [0071](../../adr/0071-the-menu-bar-ribbon-unfolds-what-is-next-beside-the-glyph-for-a-few-seconds-as-template-frames-behind-a-setting-off-by-default.md), [0129](../../adr/0129-comfort-is-one-token-set-in-todzkit-with-targets-of-28-points-in-the-app-and-24-in-the-popover-and-one-step-up-the-type-ramp.md), [0131](../../adr/0131-the-ribbon-is-an-opaque-brand-accent-pill-drawn-as-a-colour-image-not-a-template.md), [0140](../../adr/0140-the-notch-panel-shows-the-popover-from-the-one-display-that-has-a-notch-and-nothing-elsewhere.md), [0142](../../adr/0142-a-change-in-the-menu-bar-count-rolls-the-digit-with-an-accent-pulse-in-timed-frames-and-a-burst-coalesces-into-one-roll.md), [0143](../../adr/0143-a-due-time-is-a-floating-wall-clock-time-beside-the-due-date-and-a-task-carries-up-to-two-calendar-reminder-presets.md), [0144](../../adr/0144-each-mac-schedules-its-own-reminder-notifications-from-the-synced-tasks-and-the-ribbon-and-the-notch-announce-them.md)
**Not changing:** the server, the wire, the sync and the schema; the Today rule and `DueRule`; the menu bar count's number, its 99+ cap and its switch; the ribbon's cadence, timeline and pill; the roll and its pulse; the reminder notifications and their Focus rule; the notch's peek, open and close rules, its full-screen hiding and its absence without a notch; the popover's content; the widgets; the MCP tools

## Problem

Collapsed, the notch panel is black on black and says nothing, so the owner has to hover to learn what is left. And nothing tells him, in the menu bar or the notch, that a task has just gone late: the red due words wait inside the popover and the window.

## Goals

- **Ears.** A Settings › General switch "Show what's left in the notch", off by default, under the notch popover switch, disabled while that switch is off or no display has a notch. When on, the collapsed notch grows about 30 points of black into each side: the leading ear holds the day ring of the popover header (done ÷ total of Today), the trailing ear holds Today's open count, the same number as the menu bar count with its 99+ cap.
- **Overdue dot.** A Settings › General switch "Flag overdue tasks", on by default. While any open task of Today is overdue by `DueRule.isOverdue`, an orange-red dot sits beside the menu bar count, beside the count in the notch's trailing ear and beside the count in the peek, until the task is completed or rescheduled. VoiceOver says "N overdue".
- **Overdue moment.** With the same switch on, at the minute a timed task becomes overdue, one line once per task and due instant: "Overdue: T-12 Review PR" in the ribbon's pill and in a 4-second notch peek; tasks that cross in the same minute become "3 overdue". Untimed tasks get the dot only. Through the proactive gate, held during Focus and shown once on release, never opening the popover, never repeated after a relaunch.
- Legible on light, dark and tinted bars; Increase Contrast and Reduce Motion respected; ten locales; the Arabic layout mirrored by leading and trailing.
- A docs.todz.app section on the notch glance and the overdue flag in ten languages.

## Non-goals

- Ears on a Mac without a notch, or a title in an ear.
- A dot or a moment in the widgets, the window, the Dock or a notification.
- A sound, a badge on the app icon, or a reminder-like snooze for overdue tasks.
- An overdue moment for untimed tasks, or a repeat of a moment already said.
- Any server, MCP or sync change: agents already read overdue tasks through `list` with `due: overdue`.

## Design

### Behaviour

**Ears geometry** ([ADR 0146](../../adr/0146-the-collapsed-notch-grows-two-ears-with-the-day-ring-and-what-is-left-for-owners-who-turn-them-on.md)).

- `NotchMetrics.frames(for:showsEars:)`. Without ears, the frames are today's, unchanged. With ears, `collapsed` widens by `earExtension` (36 pt) on each side, clamped to `min(earExtension, auxiliaryTopLeftWidth, auxiliaryTopRightWidth)`, centred on the notch, same top and height. `peek` and `expanded` are unchanged (the peek is 80 pt wider than the notch on each side, so it still contains the eared collapsed frame). No notch (`safeAreaTop == 0` or a missing auxiliary width): `nil`, as today.
- `NotchMetrics.ears(in:isRightToLeft:) -> NotchEars?`, taking the `NotchScreen` (the clamped extension needs the auxiliary widths) and `nil` without a notch. Two slots in the collapsed frame's own coordinates (origin top-left): the left slot starts after the collapsed ear flare (`radii(of: .collapsed).ear`, 6 pt) and is `earBody` wide (the extension minus the flare, 30 pt at full width), full height; the right slot mirrors it. `NotchEars.ring` is the left slot and `NotchEars.count` the right slot in left-to-right languages, swapped when `isRightToLeft`. The view draws the ears under `.environment(\.layoutDirection, .leftToRight)` and places each item at its slot, so SwiftUI never mirrors twice.
- The hover target is the collapsed frame, so it grows with the ears; every presence rule of ADR 0140 is unchanged.

**Ears content.**

| Today | Leading slot | Trailing slot |
|---|---|---|
| unknown (loading, failed, signed out, no workspace) | nothing: no ears, the panel keeps its notch width | nothing |
| nothing at all (no open, no done) | nothing: no ears | nothing |
| open tasks left | the ring at `MenuBarDay.progress`, 18 pt, 2.5 pt line | the count, `MenuBarBadge.text(openCount: model.todayHeadingCount, isEnabled: true)`, callout semibold (footnote for three glyphs such as "99+"), monospaced digits, white |
| open tasks left, one or more overdue, flag on | the ring | the count and the dot at its top trailing corner |
| all done | the closed ring with its check | nothing |

The ear count ignores the menu bar count switch (the ears are their own switch). The ring uses the header's ring (`MenuBarDayRing`) at the ear's size, its track drawn white at 0.25 opacity (0.45 under Increase Contrast) on the ears and the peek, which sit on black. Motion: the ears appear and leave with `.stageChange`, the count with `.countChange`, the ring with `.ringFill`, the dot with `.countChange`; Reduce Motion turns each into its crossfade, as the tokens already do. Increase Contrast: ADR 0140's 1-pt outline is drawn on the collapsed shape while the ears show; the dot takes its contrast colour and a 1-pt white ring.

**Overdue dot** ([ADR 0147](../../adr/0147-the-overdue-dot-is-the-one-colour-in-the-menu-bar-outside-the-ribbon-system-red-on-an-image-inked-for-the-bar.md)).

- Shown while `overdueCount > 0` (published by the announcer, below) and the flag is on. 6 pt across, 7 pt under Increase Contrast, placed at the top trailing corner of the count with a 1.5 pt gap; in the menu bar with the count switch off, at the top trailing corner of the glyph.
- Colour tokens in TodzKit `OverdueDot` (sRGB): light bar `#FF3B30`, dark bar and notch `#FF453A`; Increase Contrast light `#D70015`, dark and notch `#FF6961`, each with a 1-pt ring in the ink (the bar's label colour, white in the notch).
- Menu bar: `OverdueDotImage.composite(template:ink:isDarkBar:isContrastIncreased:displayScale:)` returns a non-template image: the template frame's alpha filled with the ink, plus the dot. The ink is `NSColor.labelColor` resolved under the label's colour scheme (`@Environment(\.colorScheme)` in `MenuBarLabel`, which follows the bar). Without an overdue task, the frame stays the template image of ADR 0065. Ribbon frames and pulse frames of the roll draw no dot; non-pulse roll frames and the rest frame do. The day temperature dims the count, never the dot.
- VoiceOver: the item's label becomes "todz, 3 left today, 1 overdue" (count shown) or "todz, 1 overdue" (count switch off); the collapsed notch's label becomes "todz, Today: 3 left, 1 overdue" or "todz, Today: 3 left" while the ears show.

**Overdue moment** ([ADR 0148](../../adr/0148-a-timed-task-turning-overdue-is-announced-once-by-the-reminder-announcer-through-its-own-gate-surface-held-until-release.md)).

- A crossing is a timed open task of Today due today or yesterday: `crossesAt` = its due date at its due time in the Mac's zone (ADR 0144's wall-clock instant, a skipped time resolved the same way) plus 60 s, the first instant `DueRule.isOverdue` is true, computed by the one `OverdueInstant` the widget timeline shares. Yesterday's crossings exist so a task due 23:59 is still said when it crosses at midnight; they are only said inside the 5-minute missed-moment window. Its key is `overdue.<project>.<number>.<YYYY-MM-DD>T<HH:MM>` of its own due date.
- The notch peek, for a reminder and for an overdue moment alike, also skips while the menu bar popover is shown: a deliberate change to the peek of ADR 0144.
- `ReminderAnnouncer.refresh()` (one wait, already rearmed by `ReminderScheduler`) computes the `OverdueBoard` at the instant, publishes `overdueCount`, gathers the due crossings (`crossesAt <= now`, `now - crossesAt <= 5 min`, key not in the ledger) and waits for the sooner of the next reminder moment and the next crossing.
- Due crossings, gate open: `announceOverdue(OverdueMoment.of(crossings))` once (one crossing → `.task(RibbonTask)`, several → `.batch(count:)`), then the keys go to the ledger.
- Due crossings, gate quiet: `gate.admit(.overdue)` → held; the keys go to the ledger and to the in-memory held set. On `claimRelease(.overdue)` (the announcer observes `gate.released`), the held keys still present on the current board as overdue and open become one moment; the held set clears. A held moment is lost on relaunch; the dot stays.
- Surfaces: the app's closure calls `ribbon.announceOverdue(moment)` (skipped while the screen is locked or the popover is visible, as for a reminder; it replaces a ribbon already showing) and `notch.announce(.overdue(moment))` (skipped without the panel, while the menu bar popover is visible, or while the notch is open: `NotchPresence` only peeks from collapsed). Ribbon line "Overdue: T-12 Review PR" or "3 overdue" in the accent pill; peek line the same text after a `clock.badge.exclamationmark.fill` symbol in the notch's dot colour, 4 s, no focus.
- Untimed tasks: overdue from midnight (the `NSCalendarDayChanged` refresh), dot only.
- Flag off: `overdueCount` is 0, no crossing joins the wait, nothing is announced, the ledger is untouched.

**Settings › General.** "Flag overdue tasks" sits right under "Show pending count in the menu bar"; "Show what's left in the notch" sits right under "Notch popover". Both are `SettingsRow`s with a switch, as their neighbours.

### Data flow

```
board, outbox, workspace selection ─▶ AppModel.overdueBoard (Today's open, today, wall time, zone)
                                                   │
ReminderScheduler (board, lock, wake, clock, day, zone, defaults) ─▶ ReminderAnnouncer.refresh()
                                                   │  one wait: min(next reminder, next crossing)
                       ┌───────────────────────────┼─────────────────────────────┐
                       ▼                           ▼                             ▼
             overdueCount (observable)   reminder due → announce        crossings due → gate.admit(.overdue)
                       │                  (ribbon + notch, ADR 0144)        │ show          │ held
         ┌─────────────┴──────────────┐                                     ▼               ▼
         ▼                            ▼                          announceOverdue(moment)   claimRelease(.overdue)
 MenuBarLabel: OverdueDotImage   NotchRoot: ears + dot                 │                       │
 + accessibility label           + peek count dot              ribbon.announceOverdue   notch.announce(.overdue)
                                                                       └──── OverdueFlagPreference ledger ────┘
```

### Interfaces

TodzKit (`apps/macos/TodzKit/Sources/TodzKit/`):

- `NotchPreference`: `showsEarsStorageKey = "showsNotchGlance"`, `showsEarsByDefault = false`, registered in `registerDefaults(in:)`; `showsEars: Bool` (true only while `isOn` and the stored value is true).
- `NotchMetrics.frames(for:showsEars:) -> NotchFrames?` (the one-argument form stays, meaning no ears), `NotchMetrics.ears(in:isRightToLeft:) -> NotchEars`; constants `earExtension` 36, `earRingDiameter` 18, `earRingLineWidth` 2.5.
- `NotchEars: Equatable, Sendable` — `ring: CGRect`, `count: CGRect`.
- `NotchAnnouncement: Equatable, Sendable` — `.reminder(ReminderAnnouncement)`, `.overdue(OverdueMoment)`; `NotchEvent.reminderArrived` becomes `.announcementArrived` (same behaviour).
- `OverdueFlagPreference`: `isOnStorageKey = "flagsOverdueTasks"`, `isOnByDefault = true`, `announcedStorageKey = "announcedOverdueMoments"`; `registerDefaults(in:)`; `isOn: Bool` (absent → the default); `announced: Set<String>`; `markAnnounced(_ keys: [OverdueKey], today: CalendarDate)` (writes the union, keeping only keys of yesterday and today).
- `OverdueKey: Hashable, Sendable` — `taskKey: TaskKey`, `dueDate: CalendarDate`, `dueTime: WallTime`; `text` (`overdue.<project>.<number>.<date>T<time>`).
- `OverdueCrossing: Equatable, Sendable` — `key: OverdueKey`, `task: RibbonTask`, `crossesAt: Date`.
- `OverdueBoard: Equatable, Sendable` — `init(open: [BoardTask], today: CalendarDate, wallTime: WallTime, timeZone: TimeZone)`; `overdueCount: Int`; `crossings: [OverdueCrossing]` (sorted by `crossesAt`, then key text); `nextCrossing(after: Date) -> Date?`; `due(at: Date, excluding: Set<String>) -> [OverdueCrossing]`; `stillOverdue(_ keys: Set<OverdueKey>) -> [OverdueCrossing]`.
- `OverdueMoment: Equatable, Sendable` — `.task(RibbonTask)`, `.batch(count: Int)`; `static func of(_ crossings: [OverdueCrossing]) -> OverdueMoment?` (nil when empty).
- `OverdueDot` — the four colour tokens, `diameter` 6, `contrastDiameter` 7, `ringWidth` 1, `gap` 1.5, `static func color(isDark: Bool, isContrastIncreased: Bool) -> NSColor`, `static func frame(besideContentOf size: CGSize, isContrastIncreased: Bool) -> CGRect`.
- `OverdueDotImage.composite(template: NSImage, ink: NSColor, isDarkBar: Bool, isContrastIncreased: Bool, displayScale: CGFloat) -> NSImage` (never a template).
- `ProactiveSurface.overdue`.
- `ReminderAnnouncer`: new init parameters `overdue: () -> OverdueBoard?` (nil while the flag is off or Today is unknown), `ledger: OverdueFlagPreference`, `announceOverdue: (OverdueMoment) -> Void`; `public private(set) var overdueCount: Int`.
- `RibbonContent.overdue(OverdueMoment)`; `RibbonCoordinator.announceOverdue(_:)`.
- `AppModel.overdueBoard: OverdueBoard?` (`AppModel+Overdue.swift`; nil whenever `todayHeadingCount` is nil).
- `ReminderMoment.wallClockInstant(day:time:timeZone:)` becomes internal so `OverdueBoard` reuses it.

App (`apps/macos/`): `Todz/Notch/NotchEars.swift` (the view), `NotchRoot`, `NotchPeek`, `NotchModel`, `NotchController`, `NotchLayout`, `AppDelegate+Notch.swift`; `Todz/MenuBar/MenuBarLabel.swift`, `MenuBarCountImage.swift`, `MenuBarCountLabel.swift`, `MenuBarCountRollLabel.swift`, `MenuBarDayRing.swift` (a diameter and line width parameter, the header's by default); `AppDelegate.swift`, `AppDelegate+Reminders.swift`, `TodzApp.swift` (the announcer in the environment, both preferences registered); `Reminders/ReminderScheduler.swift` (also observes `model.overdueBoard`); `Settings/SettingsView.swift`; `Copy/SettingsCopy.swift`, `MenuBarCopy.swift`, `AccessibilityCopy.swift`, `Localizable.xcstrings`.

### Copy keys

English is exact; the developer translates the other nine (`pt-BR`, `es`, `de`, `fr`, `ja`, `ko`, `zh`, `ar`, `hi`) from `todz-loop/notes/glossary-<lang>.md`, with plural variants where the language needs them.

| Swift | Key (en) | Example |
|---|---|---|
| `SettingsCopy.notchGlance` | `Show what's left in the notch` | |
| `SettingsCopy.notchGlanceDetail` | `The day's ring and the count of what's left, on each side of the notch. Works while the notch popover is on.` | |
| `SettingsCopy.flagOverdue` | `Flag overdue tasks` | |
| `SettingsCopy.flagOverdueDetail` | `A red dot beside the count while a task is overdue, and one line in the menu bar and the notch when a task with a time runs late.` | |
| `MenuBarCopy.overdueTask(_:)` | `Overdue: %@` | Overdue: T-12 Review PR |
| `MenuBarCopy.overdueBatch(count:)` | `%lld overdue` | 3 overdue |
| `AccessibilityCopy.menuBarCount(count:overdue:)` | `todz, %lld left today, %lld overdue` | todz, 3 left today, 1 overdue |
| `AccessibilityCopy.menuBarOverdue(count:)` | `todz, %lld overdue` | todz, 1 overdue (count off; also the ribbon's batch line) |
| `AccessibilityCopy.menuBarOverdueTask(_:)` | `todz, overdue: %@` | todz, overdue: T-12 Review PR |
| `AccessibilityCopy.notchGlance(left:)` | `todz, Today: %lld left` | todz, Today: 3 left |
| `AccessibilityCopy.notchGlance(left:overdue:)` | `todz, Today: %lld left, %lld overdue` | todz, Today: 3 left, 1 overdue |

The task in `Overdue: %@` is `MenuBarCopy.ribbonTask(_:)` ("T-12 Review PR").

### Docs

A section "Notch and overdue tasks" in `apps/docs/tour.mdx`, right after "Menu bar", and one line in the "On the Mac" list of `apps/docs/due-times-and-reminders.mdx`, in all ten languages, with offscreen renders under `apps/docs/images/notch-glance/`. The English text is in [plan.md](plan.md) Step 10. The `docs-refresh` lane retakes the shots after this lane merges.

### Failure handling

| Case | Behaviour |
|---|---|
| No display has a notch | no panel, no ears (ADR 0140); the ears switch is disabled; the dot and the ribbon line still work |
| An auxiliary area narrower than 36 pt | the ears clamp to the narrower area on both sides |
| An app menu or a status item within 36 pt of the notch | covered by the ear while the ears show; accepted, off by default (ADR 0146) |
| Today unknown or empty | no ears, no dot, no moment |
| The flag turned off mid-day | the dot leaves at the next label render, no crossing joins the wait, the ledger stays |
| The flag turned on after crossings passed | the dot shows at once; crossings older than 5 minutes are never announced |
| The Mac slept over a crossing | announced at wake within 5 minutes, otherwise dot only (ADR 0144's catch-up) |
| A relaunch within 5 minutes of a crossing already said | not repeated (the ledger) |
| Focus quiet with Respect Focus on | held under `.overdue`, shown once on release with the held tasks still overdue; a held task completed or rescheduled meanwhile is dropped |
| A held moment and a relaunch | lost; the dot stays |
| The task is rescheduled after its moment | a new key: its next crossing is said once more |
| The task is completed | it leaves the count; the dot leaves when the count reaches zero |
| Several crossings in one minute | one line, "N overdue" |
| The popover or the notch is open, or the screen is locked | the peek or the ribbon skips; the key is still written; the dot stays |
| A ribbon is showing | the overdue line replaces it, as a reminder does (ADR 0144) |
| A reminder and a crossing at the same instant | both are announced in order, the reminder first; the later replaces the earlier in the ribbon |
| A time zone change | the board and the wait are rebuilt; floating due times keep their wall-clock meaning (ADR 0143) |
| The label's colour scheme does not follow the bar | caught by the release check; ADR 0147's fallback: a template dot in the menu bar |
| The ledger holds a value that is not a dictionary of strings | read as empty (no repeat beyond one, accepted), and overwritten at the next mark |

## Open questions → answers

| Question | Options | Owner's answer | Date |
|----------|---------|----------------|------|
| Something in the collapsed notch? | ears with ring and count; nothing | ears, optional (v1.4 block) | 2026-12-03 |
| How to flag overdue in the menu bar? | A orange-red dot; B accent pill; C template mark | A (v1.4 block) | 2026-12-03 |
| One switch or two? | A two switches; B one | A (v1.4 block) | 2026-12-03 |
| Ear width, ring size, unknown and zero states | | the loop's call, ADR 0146 | 2026-12-03 |
| The red, the contrast variant, how the item draws colour | | the loop's call, ADR 0147 | 2026-12-03 |
| Second scheduler or the reminder announcer; which gate surface; held or dropped in Focus | | the loop's call, ADR 0148 | 2026-12-03 |
| A dot in the peek's count too? | yes; no | the loop's call: yes, the same count everywhere | 2026-12-03 |
| The ears' count follows the menu bar count switch? | yes; no | the loop's call: no, the ears are their own switch | 2026-12-03 |

## Test strategy summary

Red-first `swift test` in TodzKit for the ear geometry (notch present, absent, narrow, RTL), the preferences and their defaults, the board (count, crossing instants, DST, untimed), the moment (one, batch), the ledger (once, prune, reschedule), the announcer (next crossing in the one wait, batch, once across a relaunch, gate held then released once, completion and flag off), the gate's new surface, the ribbon content and the dot image's pixels. Offscreen in-process renders, light and dark, of the ears, the ears with the dot, the overdue peek, the menu bar count with and without the dot, the ribbon's overdue line and Settings; the live app is never launched. See [test-plan.md](test-plan.md).
