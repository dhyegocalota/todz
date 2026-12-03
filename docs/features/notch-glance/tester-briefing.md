# Tester briefing: Notch glance and overdue flag

## G1 TodzKit

### What changed and where

- Ears: `NotchPreference.showsEars`, `NotchMetrics.frames(for:showsEars:)` and `NotchMetrics.ears(in:isRightToLeft:)` (takes the screen and returns an optional, so the clamped ear width is known), `NotchEars`, `NotchAnnouncement`, `NotchEvent.announcementArrived` (replaces `reminderArrived`).
- Board: `OverdueKey`, `OverdueCrossing`, `OverdueBoard`, `OverdueMoment`, `AppModel.overdueBoard`, `ReminderMoment.wallClockInstant` now internal.
- Ledger and announcer: `OverdueFlagPreference`, `ProactiveSurface.overdue`, `ReminderAnnouncer` (one wait for the sooner of reminder and crossing, `overdueCount`, hold and release through `releaseTaking`).
- Line and dot: `RibbonContent.overdue`, `RibbonCoordinator.announceOverdue`, `OverdueDot`, `OverdueDotImage`.

### How to run

`swift test` in `apps/macos/TodzKit` (foreground).

### Red today, green after

Red commit 8da9300b: 2295 tests, 58 issues. Failure texts the red run printed:

- `NotchEarsTests`: `Expectation failed: frames.collapsed == CGRect(x: 620, ...)`
- `OverdueBoardTests`: `Expectation failed: current.crossings.map(\.crossesAt) == [expected]`
- `ReminderAnnouncerOverdueTests`: `Expectation failed: bench.world.moments == [reviewPullRequest]`
- `OverdueDotImageTests`: `Expectation failed: !image.isTemplate`
- `OverdueFlagPreferenceTests`: `Expectation failed: ...isOn`
- `NotchReminderPeekTests`: `Expectation failed: arrived.presence.stage == .peek`

Green after the implementation commit: 2295 tests, 0 issues.

Pins (green when they landed): `ProactiveGateTests::theOverdueSurfaceIsHeldAndReleasedLikeAnyOther`, `RibbonContentTests::theOverdueLineCarriesItsMoment`, `NotchEarsTests::theEarConstantsAreThoseOfTheSpec`, `withoutEarsTheFramesAreUnchanged`, `noNotchMeansNoEars`, the locked and popover skips of `RibbonCoordinatorOverdueTests`, `aReminderSoonerThanTheCrossingKeepsTheWait`, `withTheFlagOffNothingIsCountedOrAnnounced`, `everyHeldTaskCompletedBeforeReleaseAnnouncesNothing`.

### Hypotheses for the tester

- A crossing is 60 s after the due minute in the Mac's zone, and a skipped spring-forward time resolves as the reminder does.
- A moment is said once per task and due instant across relaunch (ledger), held during Focus and shown once on release with only the tasks still overdue.
- A reminder and a crossing at the same instant both announce, reminder first.
- The ledger keeps yesterday and today only, and a stored value that is not a string dictionary reads as empty.
- The dot image is never a template, inks the glyph with the given ink and grows by the gap and the dot.

### Gaps

- The announcer's release observation is exercised through `releaseTaking`, not through the live app.
- `NotchMetrics.ears(in:isRightToLeft:)` differs from the spec signature (screen in, optional out); the spec text names a frame.
- The app target still has to switch to `.announcementArrived` and add `RibbonContent.overdue` to its switches (G2).

## G2 App (Steps 6 to 9)

### What changed and where

- Copy: `apps/macos/Copy/{Settings,MenuBar,Accessibility}Copy.swift` and the eleven new keys of `Localizable.xcstrings` in ten locales.
- Menu bar (`apps/macos/Todz/MenuBar/`): `MenuBarLabel` reads `ReminderAnnouncer.overdueCount` (environment) and the flag (`@AppStorage`), builds an `OverdueDotStyle` (the ink resolved under the status bar button's real `effectiveAppearance`, observed by `StatusBarAppearance` with KVO; no button found means the template image with no colour; app-side, so no unit test pins it) and passes it to `MenuBarCountLabel`, `MenuBarCountRollLabel` and the new `MenuBarGlyphLabel` (count switch off). `MenuBarCountImage` composites the dot with `OverdueDotImage.composite` on the template branch only; ribbon and pulse frames draw no dot. The accessibility label gains the overdue forms.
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

- Nothing in the app target was run or rendered. The ear and peek dots take their position from `OverdueDot.frame(besideContentOf:isContrastIncreased:)` (measured count size, top trailing); the menu bar uses `OverdueDotImage.composite`.
- Fit in the ear: with the dot, the count and the dot are shifted left together by half the dot's footprint so the pair is centred in the 30 pt slot, and a count of three characters ("99+") steps down from callout to footnote. The tester should check the pair clears the flare at "99+" on the render.
- The controller refreshes whenever the Today state changes, even while the ears switch is off.
