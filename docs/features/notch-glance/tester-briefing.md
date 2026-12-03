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
