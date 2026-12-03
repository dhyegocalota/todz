# Tester briefing: notch glance and overdue flag

## G2 App (Steps 6 to 9)

### What changed and where

- Copy: `apps/macos/Copy/{Settings,MenuBar,Accessibility}Copy.swift` and the eleven new keys of `Localizable.xcstrings` in ten locales.
- Menu bar (`apps/macos/Todz/MenuBar/`): `MenuBarLabel` reads `ReminderAnnouncer.overdueCount` (environment) and the flag (`@AppStorage`), builds an `OverdueDotStyle` (the label colour resolved under the label's colour scheme) and passes it to `MenuBarCountLabel`, `MenuBarCountRollLabel` and the new `MenuBarGlyphLabel` (count switch off). `MenuBarCountImage` composites the dot with `OverdueDotImage.composite` on the template branch only; ribbon and pulse frames draw no dot. The accessibility label gains the overdue forms.
- Notch (`apps/macos/Todz/Notch/`): `NotchModel` (`ears`, `notchWidth`, `announcement: NotchAnnouncement?`, `overdueCount` read through the announcer), `NotchController` (frames and ears from `preference.showsEars` and the Today state, observation of the Today state, `announce(_:)` skips while the popover shows), `NotchEarsView` (ring and count at the slots of `NotchMetrics.ears`, left-to-right layout), `NotchRoot` (ears in `.collapsed`, contrast outline, glance accessibility label), `NotchPeek` (dot beside the count, overdue line with `clock.badge.exclamationmark.fill`), `OverdueDotMark`, `MenuBarDay+Notch` (the Today day shared by the peek, the ears and the controller). `MenuBarDayRing` takes a diameter and a line width.
- Wiring: `AppDelegate.reminderAnnouncer` is the one announcer (also in the menu bar label's environment); `AppDelegate+Reminders` builds it with the flag, the ledger and both announce closures; `ReminderScheduler` also tracks `model.overdueBoard`; `TodzApp` registers `OverdueFlagPreference`.
- Settings › General: "Flag overdue tasks" under "Show pending count in the menu bar"; "Show what's left in the notch" under "Notch popover", disabled while that switch is off or no display has a notch.

### How to run

- `bash scripts/verify-macos.sh` (or `xcodegen generate --spec apps/macos/project.yml` and `xcodebuild build -project apps/macos/Todz.xcodeproj -scheme Todz -configuration Debug -derivedDataPath <own path>`); build only, the app is never launched.
- `pnpm exec vitest run src/mac-catalog.test.ts` in `tools/repository-shape`.

### Red today, green after

- No app-target test exists in this repository; the behaviour tests live in TodzKit (G1). The String Catalog suite was green at the end of G2 (10 of 10).
- `menu-bar-count-image.test.ts` pins the exact `MenuBarCountLabel(...)` call text; it is red until its constant gains `, overdue: overdueDot` (not a G2 path).

### Hypotheses for the tester

- With both switches on and a notched display, the collapsed notch widens by 36 pt per side and shows the ring on the leading side and the count on the trailing side (swapped in Arabic); with Today empty or unknown it keeps its notch width.
- An overdue task of Today puts a red dot beside the menu bar count, beside the ear count and beside the peek count; with the count switch off the dot sits on the glyph; the flag switch off removes all three.
- A timed task running late says "Overdue: T-12 Review PR" once in the ribbon and in a 4-second peek, "N overdue" for several, never while the popover is visible.
- VoiceOver reads "todz, 3 left today, 1 overdue", "todz, 1 overdue" (count off) and, on the eared collapsed notch, "todz, Today: 3 left, 1 overdue".

### Gaps

- Nothing in the app target was run or rendered; the dot's position uses `OverdueDot.diameter`, `contrastDiameter`, `gap` and `ringWidth` directly (a top trailing overlay), not `OverdueDot.frame(besideContentOf:isContrastIncreased:)`.
- A count of three characters ("99+") plus the dot is wider than the 30 pt ear slot; the dot may overlap the ear flare.
- The controller refreshes whenever the Today state changes, even while the ears switch is off.
