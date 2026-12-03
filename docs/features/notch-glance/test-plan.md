# Test plan: Notch glance and overdue flag

Every checkbox states the input and the exact expected outcome. A ticked box carries evidence after ` — evidence: ` (commit hash, log path, counts, screenshot path). Suites are Swift Testing in `apps/macos/TodzKit/Tests/TodzKitTests/`, run with `swift test` in `apps/macos/TodzKit`. Clocks are injected (`now`) and waits go through `HeldPause`; no test sleeps. The fixture screen is `NotchMetricsTests`' 1512 × 982 display with 656-pt auxiliary areas and a 32-pt notch row (notch 200 pt wide, x 656 to 856).

## The failing tests first

- [ ] `NotchEarsTests::theEarsWidenTheCollapsedFrameByThirtySixPointsOnEachSide` — input: the fixture screen, `showsEars: true`; expected: collapsed `CGRect(x: 620, y: 950, width: 272, height: 32)`; red on the stub
- [ ] `OverdueBoardTests::aTimedTaskCrossesAtTheFirstSecondOfTheMinuteAfterItsDueTime` — input: a task due 2026-12-03 14:30 in `America/Sao_Paulo`; expected: `crossesAt` 2026-12-03 14:31:00 −03:00; red on the stub
- [ ] `ReminderAnnouncerOverdueTests::aCrossingIsAnnouncedOnceAtItsMinute` — input: one crossing at 14:31, the clock released to it; expected: `announceOverdue` called once with `.task(T-12 Review PR)`; red on the stub
- [ ] `OverdueDotImageTests::theCompositeIsNeverATemplateAndCarriesTheRedDot` — input: a 40 × 22 template frame, dark bar; expected: `isTemplate == false`, the dot's centre pixel `#FF453A`; red on the stub
- [ ] Confirmed each fails for the right reason: the failure text the red run printed is recorded in `tester-briefing.md`, and the red commit precedes the implementation commit in `git log`

## Unit: preferences and defaults

- [ ] `NotchPreferenceTests::theEarsAreOffByDefault` — input: empty defaults; expected: `showsEars == false`, `NotchPreference.showsEarsByDefault == false`, key `showsNotchGlance` registered
- [ ] `NotchPreferenceTests::theEarsNeedTheNotchPopover` — input: `showsNotchGlance = true`, `showsNotchPopover = false`; expected: `showsEars == false`; with both true: `true`
- [ ] `OverdueFlagPreferenceTests::theFlagIsOnByDefault` — input: empty persistent domain; expected: `isOn == true`, key `flagsOverdueTasks`; stored `false` reads `false`
- [ ] `OverdueFlagPreferenceTests::aMarkedKeyIsRemembered` — input: `markAnnounced([T-12 2026-12-03T14:30], today: 2026-12-03)`, then a new preference over the same defaults; expected: `announced` contains `overdue.p1.12.2026-12-03T14:30`
- [ ] `OverdueFlagPreferenceTests::keysOlderThanYesterdayArePruned` — input: keys of 12-01, 12-02 and 12-03 marked, then a mark on 12-03; expected: 12-01 gone, 12-02 and 12-03 kept

## Unit: ear geometry

- [ ] `NotchEarsTests::withoutEarsTheFramesAreUnchanged` — input: `frames(for:showsEars: false)`; expected: equal to `frames(for:)`
- [ ] `NotchEarsTests::noNotchMeansNoEars` — input: the flat 1920 × 1080 screen, `showsEars: true`; expected: `nil`
- [ ] `NotchEarsTests::aNarrowAuxiliaryAreaClampsBothEars` — input: auxiliary widths 20 and 656; expected: collapsed widened by 20 on each side
- [ ] `NotchEarsTests::thePeekStillContainsTheEaredCollapsedFrame` — input: the fixture; expected: `peek.contains(collapsed)`
- [ ] `NotchEarsTests::theRingTakesTheLeftSlotAndTheCountTheRightInLeftToRight` — input: `ears(in:isRightToLeft: false)`; expected: ring `CGRect(x: 6, y: 0, width: 30, height: 32)`, count `CGRect(x: 236, y: 0, width: 30, height: 32)`
- [ ] `NotchEarsTests::rightToLeftSwapsTheSlots` — input: `isRightToLeft: true`; expected: ring at x 236, count at x 6
- [ ] `NotchReminderPeekTests` (renamed event) — input: `.announcementArrived` from collapsed; expected: peek, `isAnnouncing`, `.start(.announceHold)`; from expanded: `.keep`, stage unchanged

## Unit: the board and the moment

- [ ] `OverdueBoardTests::theCountIsTodaysOpenTasksOverdueByTheDueRule` — input at 14:31: due yesterday untimed, due today 14:30, due today 15:00, due today untimed, a done task due yesterday; expected: `overdueCount == 2`
- [ ] `OverdueBoardTests::anUntimedTaskHasNoCrossing` — input: due today, no time; expected: `crossings` empty; due yesterday untimed: counted, no crossing
- [ ] `OverdueBoardTests::theNextCrossingIsTheSoonestAfterTheInstant` — input: 14:30 and 16:00 tasks, instant 14:31:00; expected: 16:01:00; at 16:01:00: `nil`
- [ ] `OverdueBoardTests::aSpringForwardGapCrossesAtTheNextTimeThatExists` — input: due 02:30 on a day `America/New_York` skips 02:00 to 03:00; expected: `crossesAt` 03:31 local, matching `ReminderMoment`'s resolution plus 60 s
- [ ] `OverdueBoardTests::dueAtIsWithinFiveMinutesAndSkipsTheLedger` — input: crossings at 14:31 and 14:20, instant 14:33, ledger holding nothing; expected: only 14:31; with the 14:31 key in the ledger: empty
- [ ] `OverdueBoardTests::aRescheduledTaskHasANewKey` — input: the same task due 14:30, then 16:00; expected: two different key texts
- [ ] `OverdueBoardTests::stillOverdueDropsACompletedOrRescheduledTask` — input: held keys of T-12 and T-13, T-13 completed, T-12 still due 14:30; expected: only T-12
- [ ] `OverdueMomentTests::oneCrossingIsTheTaskAndSeveralAreABatch` — input: one, three, none; expected: `.task(T-12 Review PR)`, `.batch(count: 3)`, `nil`
- [ ] `AppModelTests+Overdue::theBoardIsNilWhileTodayIsUnknown` — input: a model before its first pull; expected: `overdueBoard == nil`; after a pull with one overdue task: `overdueCount == 1`
- [ ] `AppModelTests+Overdue::completingTheOverdueTaskClearsTheCount` — input: complete T-12 through the model; expected: `overdueBoard?.overdueCount == 0`

## Unit: the announcer, the ledger and the gate

- [ ] `ReminderAnnouncerOverdueTests::theOneWaitArmsTheSoonerOfReminderAndCrossing` — input: a reminder at 14:45, a crossing at 14:31; expected: one pending wait of the 14:31 delta
- [ ] `ReminderAnnouncerOverdueTests::crossingsInTheSameMinuteAreOneBatch` — input: three tasks due 14:30; expected: one call, `.batch(count: 3)`
- [ ] `ReminderAnnouncerOverdueTests::theCountIsPublishedOnEveryRefresh` — input: refresh at 14:29 then 14:31; expected: `overdueCount` 0 then 1
- [ ] `ReminderAnnouncerOverdueTests::aRelaunchDoesNotRepeatTheMoment` — input: announced at 14:31, a new announcer over the same defaults refreshed at 14:33; expected: no call
- [ ] `ReminderAnnouncerOverdueTests::aQuietGateHoldsAndReleasesOnce` — input: gate quiet at 14:31, Focus ends at 15:10; expected: no call at 14:31, `admit(.overdue)` held, one call at 15:10 with `.task(T-12 Review PR)`; a second release: no call
- [ ] `ReminderAnnouncerOverdueTests::aHeldTaskCompletedBeforeReleaseIsDropped` — input: held T-12 and T-13, T-13 completed, release; expected: `.task(T-12 …)`; both completed: no call
- [ ] `ReminderAnnouncerOverdueTests::theOverdueHoldDoesNotStealTheRibbonsRelease` — input: `.ribbon` and `.overdue` both held, release; expected: `claimRelease(.ribbon)` and `claimRelease(.overdue)` each true once
- [ ] `ReminderAnnouncerOverdueTests::withTheFlagOffNothingIsCountedOrAnnounced` — input: `overdue` returns nil; expected: `overdueCount == 0`, no call, the wait only on reminders
- [ ] `ReminderAnnouncerOverdueTests::remindersKeepTheirOwnRules` — input: a reminder during a quiet gate; expected: dropped, never replayed (ADR 0144), while an overdue crossing at the same minute is held
- [ ] `ProactiveGateTests::theOverdueSurfaceIsHeldAndReleasedLikeAnyOther` — input: quiet, `admit(.overdue)`, quiet ends; expected: `.held`, then `claimRelease(.overdue) == true` once

## Unit: the line and the dot

- [ ] `RibbonContentTests::theOverdueLineCarriesItsMoment` — input: `.overdue(.task(T-12 Review PR))`; expected: equal to itself and not to `.reminder`
- [ ] `RibbonCoordinatorOverdueTests::anOverdueLineReplacesARibbonAndSkipsALockedScreen` — input: a ribbon showing, then `announceOverdue`; expected: presentation content `.overdue(...)`; with `isScreenLocked` true: no presentation; with the popover visible: none
- [ ] `OverdueDotImageTests::theGlyphPixelsTakeTheInk` — input: a black template glyph, ink white (dark bar); expected: a glyph pixel is white at the template's alpha
- [ ] `OverdueDotImageTests::theLightBarUsesTheLightRed` — input: light bar; expected: dot centre `#FF3B30`
- [ ] `OverdueDotImageTests::increaseContrastDarkensTheRedGrowsTheDotAndRingsIt` — input: light bar, contrast on; expected: centre `#D70015`, diameter 7, an ink pixel on the ring
- [ ] `OverdueDotImageTests::theImageGrowsByTheGapAndTheDotOnly` — input: a 40-pt frame; expected: width 47.5 (40 + 1.5 + 6)

## E2E (Playwright specs)

- [ ] `apps/docs/e2e/pages.spec.ts` — steps: open `/tour` and each translation at 375 px and desktop; expected: the "Notch and overdue tasks" heading (translated) and its two images load
- [ ] `apps/docs/e2e/language.spec.ts` — steps: `/ar/tour`; expected: `dir="rtl"`, the section present
- [ ] `tools/repository-shape` — `docs-pages`, `docs-languages`, `product-screenshots`, `document-indexes`, `feature-status`: green

## Renders (offscreen, in process, never the live app)

Light and dark for each; fictional seeded data ("T-12 Review PR", "Pay the studio invoice"); saved to the scratchpad, attached to the PR. The tester compares each against the spec's table.

- [ ] Before: the collapsed notch today (invisible) — expected: a black notch only
- [ ] Collapsed with ears, 3 left, ring 40 % — expected: ring left, "3" right, black body ~30 pt past the notch
- [ ] Ears with the dot, 3 left, 1 overdue — expected: a red dot at the count's top trailing corner, `#FF453A`
- [ ] Ears all done — expected: the closed ring with its check, the right ear empty
- [ ] Ears with 120 left — expected: "99+" and the dot inside the 30-pt ear
- [ ] Ears in Arabic — expected: the count on the physical left, the ring on the right
- [ ] Ears under Increase Contrast — expected: the outline on the eared shape, the dot `#FF6961` with a white ring
- [ ] The overdue peek, one task — expected: "Overdue: T-12 Review PR" after the red clock symbol
- [ ] The overdue peek, batch — expected: "3 overdue"
- [ ] Menu bar count without the dot (before) — expected: the template count, unchanged pixels
- [ ] Menu bar count with the dot — expected: the glyph and "3" in the bar's ink, the red dot beside
- [ ] Menu bar glyph with the dot, count switch off — expected: the dot at the glyph's corner
- [ ] Menu bar with the dot under Increase Contrast — expected: the contrast red and the ink ring
- [ ] The ribbon's overdue line — expected: the accent pill reading "Overdue: T-12 Review PR"
- [ ] Settings › General — expected: "Flag overdue tasks" under the pending count row, "Show what's left in the notch" under "Notch popover", disabled while the notch switch is off; also in `ar`

## Edge cases found during execution

Empty on purpose. The tester adds one checkbox per new case (input, exact expected outcome) and a regression test for each.

## Adversarial review

The reviewer picks the three claims most likely to be wrong and tries to refute each.

- [ ] Claim 1: no second wait exists; the reminder announcer's one wait carries the crossings — attack: count `Task` creations in `ReminderAnnouncer` and search the app for another timer on due times; result:
- [ ] Claim 2: a moment is said once per task and due instant, across relaunch, Focus and sleep — attack: walk the ledger writes on every path (shown, skipped, held) and the 5-minute window; result:
- [ ] Claim 3: without an overdue task the menu bar item is byte-for-byte today's template image — attack: compare the render before and after with the flag on and zero overdue; result:

## Coverage honesty

- The live menu bar and the live notch are never shown: whether the inked glyph matches its template neighbours on the owner's bar, and whether the label's colour scheme follows a tinted bar, are proved only by the post-release look in the deploy runbook (ADR 0147 holds the fallback).
- Whether an ear covers a real status item depends on the owner's bar; accepted by ADR 0146.
- VoiceOver output is checked through the label strings, not a live VoiceOver session.
- The `NSCalendarDayChanged` refresh at midnight is the existing reminders trigger; the untimed dot at midnight is tested through the board, not through the notification.
