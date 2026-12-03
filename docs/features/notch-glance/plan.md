# Plan: Notch glance and overdue flag

**Spec:** spec.md
**Tier:** 🟡
**Seam:** `NotchMetrics` and `NotchPreference` (the ears), `ReminderAnnouncer` (the one wait, the overdue count and the moment), `ProactiveGate` (the `.overdue` surface), `RibbonContent` and `RibbonCoordinator` (the line), `MenuBarCountImage` (the dot), `NotchRoot` and `NotchPeek` (the ears and the peek), the Settings General section, the copy catalog, the docs tour.
**Assumptions (decided, owner can override):**
- The label's `colorScheme` follows the menu bar's appearance, so the ink drawn with it matches the template neighbours (ADR 0147; the release check proves it, the fallback is written down).
- The ledger lives in the app's own defaults beside the other preference keys; nothing syncs.
- The docs section sits in the tour, so `docs-refresh` may move it when it reshapes the tour; it keeps the text.

## File map

| Group | Paths owned | Developer sub-agent |
|-------|-------------|---------------------|
| G1 TodzKit | `apps/macos/TodzKit/Sources/TodzKit/`: new `NotchEars.swift`, `NotchAnnouncement.swift`, `OverdueKey.swift`, `OverdueCrossing.swift`, `OverdueBoard.swift`, `OverdueMoment.swift`, `OverdueFlagPreference.swift`, `OverdueDot.swift`, `OverdueDotImage.swift`, `AppModel+Overdue.swift`; changed `NotchMetrics.swift`, `NotchPreference.swift`, `NotchPresence.swift`, `ProactiveSurface.swift`, `ReminderAnnouncer.swift`, `ReminderMoment.swift`, `RibbonContent.swift`, `RibbonCoordinator.swift`. `apps/macos/TodzKit/Tests/TodzKitTests/`: new `NotchEarsTests.swift`, `OverdueBoardTests.swift`, `OverdueMomentTests.swift`, `OverdueFlagPreferenceTests.swift`, `OverdueDotImageTests.swift`, `ReminderAnnouncerOverdueTests.swift`, `AppModelTests+Overdue.swift`, `RibbonCoordinatorOverdueTests.swift`; changed `NotchPreferenceTests.swift`, `NotchReminderPeekTests.swift`, `ProactiveGateTests.swift`, `RibbonContentTests.swift`, `ReminderAnnouncerTests.swift` (init only), `ReminderFixtures.swift` | `developer-kit` (sonnet) |
| G2 App | `apps/macos/Todz/Notch/` (new `NotchEarsView.swift`; `NotchRoot.swift`, `NotchPeek.swift`, `NotchModel.swift`, `NotchController.swift`, `NotchLayout.swift`), `apps/macos/Todz/AppDelegate+Notch.swift`, `apps/macos/Todz/MenuBar/MenuBarLabel.swift`, `MenuBarCountImage.swift`, `MenuBarCountLabel.swift`, `MenuBarCountRollLabel.swift`, `MenuBarDayRing.swift`, `MenuBarMetrics.swift`, `apps/macos/Todz/AppDelegate.swift`, `AppDelegate+Reminders.swift`, `TodzApp.swift`, `apps/macos/Todz/Reminders/ReminderScheduler.swift`, `apps/macos/Todz/Settings/SettingsView.swift`, `apps/macos/Copy/SettingsCopy.swift`, `MenuBarCopy.swift`, `AccessibilityCopy.swift`, `Localizable.xcstrings` | `developer-app` (sonnet) |
| G3 Docs | `apps/docs/tour.mdx`, `apps/docs/due-times-and-reminders.mdx`, the same two pages under `apps/docs/{pt-br,es,de,fr,ja,ko,zh,ar,hi}/`, `apps/docs/images/notch-glance/` | `developer-app` after G2, or a third developer |
| G4 Renders | a scratch copy of `todz-loop/notes/mac-render` outside the repository, its render entry points; output PNGs to the scratchpad and the docs images of G3 | `developer-app` after G2 |

## Sequencing

G1 Step 1 lands first: the red tests and the public stubs (each throwing `<name> is not implemented`), so every signature G2 calls exists. Then G1 Steps 2 to 5 and G2 Steps 6 to 9 run in parallel; G2 builds against the stubs and runs only once G1 is green. G4 runs when G1 and G2 are green. G3's prose runs any time after Step 1; its images wait for G4. The tester briefing comes last.

## Steps

Author this list with every box empty. A sub-agent ticks its own line. A wrong step is struck through with the reason, not deleted.

### G1 TodzKit

- [x] **Step 1 (red):** write the suites of test-plan.md "The failing tests first" and "Unit"; add the public types and members of spec.md Interfaces as stubs that throw `<name> is not implemented` (or return an inert value where a throw cannot compile); run `swift test` in `apps/macos/TodzKit`, record each failure text in `tester-briefing.md`, commit the red tests and stubs alone. Evidence: 8da9300b.
- [x] **Step 2:** the ears. `NotchPreference.showsEars` and its key and default; `NotchMetrics.frames(for:showsEars:)` (36 pt, clamped, unchanged without ears, nil without a notch); `NotchEars` and `NotchMetrics.ears(in:isRightToLeft:)` (slots after the 6 pt flare, swapped in RTL); the ring constants. `NotchEvent.reminderArrived` renamed `.announcementArrived`; `NotchAnnouncement`. Green: `NotchEarsTests`, `NotchPreferenceTests`, `NotchMetricsTests`, `NotchReminderPeekTests`. Evidence: b3fb6f5f.
- [x] **Step 3:** the board. `OverdueKey`, `OverdueCrossing`, `OverdueBoard` (count by `DueRule.isOverdue`; crossings of timed open tasks due today at `ReminderMoment.wallClockInstant` + 60 s, made internal; `nextCrossing(after:)`; `due(at:excluding:)` within ADR 0144's `catchUpWindow`; `stillOverdue(_:)`), `OverdueMoment.of(_:)`, `AppModel.overdueBoard` over `taskViews.today.open`. Green: `OverdueBoardTests`, `OverdueMomentTests`, `AppModelTests+Overdue`. Evidence: b3fb6f5f.
- [x] **Step 4:** the ledger and the announcer. `OverdueFlagPreference` (default on read through `PersistentDomain`, `announced`, `markAnnounced` storing `[key text: due date text]` and keeping yesterday and today); `ProactiveSurface.overdue`; `ReminderAnnouncer` takes `overdue`, `ledger`, `announceOverdue`, publishes `overdueCount`, arms its one wait on `min(plan.nextMoment, board.nextCrossing)`, announces due crossings once or holds them through `admit(.overdue)`, observes `gate.released` and claims `.overdue` (the `RibbonCoordinator.observeReleases` pattern). `// NB ADR 0148:` on the hold. Green: `ReminderAnnouncerOverdueTests`, `OverdueFlagPreferenceTests`, `ProactiveGateTests`, and the untouched `ReminderAnnouncerTests`. Evidence: b3fb6f5f.
- [x] **Step 5:** the line and the dot. `RibbonContent.overdue(OverdueMoment)`; `RibbonCoordinator.announceOverdue(_:)` (the reminder's skips and replace); `OverdueDot` tokens and frame; `OverdueDotImage.composite` (CoreGraphics, `RibbonPillImage`'s bitmap context pattern; `// NB ADR 0147:` on it). Green: `RibbonContentTests`, `RibbonCoordinatorOverdueTests`, `OverdueDotImageTests`. Then the whole `swift test`. Evidence: b3fb6f5f.

### G2 App

- [x] **Step 6:** the menu bar. `MenuBarCountImage.render` and the template branch of `renderRoll` take `overdue: OverdueDotStyle?` (nil = template as today; set = `OverdueDotImage.composite` with the ink of the label's colour scheme); `MenuBarLabel` reads `ReminderAnnouncer.overdueCount` and the flag from the environment, passes the style, draws the dot on the glyph when the count is off, and builds the accessibility label from the new keys. The ribbon and pulse frames are untouched. Done in 6afa0f11.
- [x] **Step 7:** the notch. `NotchModel` gains `showsEars`, `overdueCount` and `announcement: NotchAnnouncement?`; `NotchController.refresh` reads `preference.showsEars` into `frames(for:showsEars:)`, `announce(_ announcement: NotchAnnouncement)` skips while the menu bar popover is visible and sends `.announcementArrived`; `NotchEarsView` draws the ring and the count with the dot at the slots of `NotchMetrics.ears(in:isRightToLeft:)` under a left-to-right layout, with the motion moments of the spec; `NotchRoot` shows it in `.collapsed` when the ears are on and Today allows, draws the contrast outline on the eared collapsed shape and names the panel with the glance label; `NotchPeek` draws the dot beside its count and the overdue line with its symbol; `MenuBarDayRing` takes a diameter and a line width. Done in 6afa0f11.
- [x] **Step 8:** the wiring. `AppDelegate+Reminders` keeps the announcer as a property, passes `overdue: { flag on ? model.overdueBoard : nil }`, the ledger and `announceOverdue: { ribbon.announceOverdue($0); notch.announce(.overdue($0)) }`; `ReminderScheduler.observePlan` also tracks `model.overdueBoard`; `TodzApp` registers `OverdueFlagPreference` and puts the announcer in the menu bar label's environment; `AppDelegate+Notch` passes what the notch needs. Done in 6afa0f11.
- [x] **Step 9:** Settings and copy. The two rows in `SettingsView` (the ears row disabled while the notch switch is off or no notch display), the keys of spec.md Copy keys in `SettingsCopy`, `MenuBarCopy` (and the two `RibbonContent.overdue` cases in `ribbon(_:)`), `AccessibilityCopy` (and `menuBarRibbon(_:)`), all ten locales in `Localizable.xcstrings`. Build the app target (Debug, own derived data, never launched); run `scripts/verify.sh` for the Mac gates. Done in a3d0ed40 and df359f3f; Debug build succeeded (own derived data, not launched), mac-catalog.test.ts 10 of 10.

### G3 Docs

- [ ] **Step 10:** in `apps/docs/tour.mdx`, after the "Menu bar" section, add this section, then carry it to the nine translations (natively, from the glossaries; Arabic in leading and trailing terms), and add one line to "On the Mac" in each `due-times-and-reminders.mdx` linking to it:

  ```mdx
  ## Notch and overdue tasks

  On a MacBook with a notch, turn on **Notch popover** and then **Show what's left in the notch** in Settings › General. The notch grows a little on each side: the day's ring on one, the number of tasks left today on the other. Rest the pointer on it to peek, click to open Today.

  ![The notch with the day's ring and three tasks left, on a light and a dark menu bar](/images/notch-glance/01-ears.png)

  **Flag overdue tasks** is on from the start. While a task of Today is overdue, a red dot sits beside the menu bar count and the notch's count. When a task with a due time runs late, the menu bar and the notch say so once: "Overdue: T-12 Review PR", or "3 overdue" when several run late in the same minute. A task with a date and no time turns overdue at midnight and gets the dot only. With Respect Focus on, the line waits for Focus to end and shows once.

  ![The menu bar count and the notch with the red dot, and the line a late task brings](/images/notch-glance/02-overdue.png)

  Agents read the same list: [`list`](/mcp-tools) with `due: overdue` returns what is late.
  ```

  The "On the Mac" line (en): `- While a task is overdue, a red dot sits beside the menu bar count, and a task with a time that runs late is said once in the menu bar and the notch ([Notch and overdue tasks](/tour#notch-and-overdue-tasks)).` Run the docs tests in `tools/repository-shape` (`docs-pages`, `docs-languages`, `product-screenshots`) and the docs walk (`apps/docs` Playwright) at 375 px, desktop and `/ar/`.

### G4 Renders

- [ ] **Step 11:** copy `todz-loop/notes/mac-render` to the scratchpad, repoint `project.yml` at this worktree's `apps/macos`, regenerate with XcodeGen, and add render entry points that draw each shot of test-plan.md "Renders" in process with `ImageRenderer` over a fake bar strip (a light and a dark wallpaper, the template frames tinted as the bar would) and fictional seeded data; never launch the app, never show the live panel or popover. Save the PNGs to the scratchpad; compose `01-ears.png` and `02-overdue.png` (light and dark side by side) into `apps/docs/images/notch-glance/`; keep the before shots (no ears, count without dot) for the PR body.

## Failure modes

| Step | What breaks | How I notice (the concrete signal) | How I back out |
|------|-------------|------------------------------------|----------------|
| 2 | The eared collapsed frame changes the frames without ears | `NotchMetricsTests` (unchanged suite) fails | revert Step 2's commit; the switch is off by default |
| 2 | RTL mirrors twice and the count lands on the right in Arabic | `NotchEarsTests` RTL case and the `ar` render | fix the layout direction in `NotchEarsView` |
| 3 | A crossing a minute early or late, or wrong across DST | `OverdueBoardTests` instants (14:30 → 14:31:00; spring-forward) | fix `crossesAt`; nothing persisted depends on it but the key, which holds no instant |
| 4 | The announcer's wait ignores a crossing or fires twice | `ReminderAnnouncerOverdueTests` with `HeldPause` (one wait, one announce) | revert Step 4; the dot then stays at 0 and reminders keep working |
| 4 | The ledger grows without bound | `OverdueFlagPreferenceTests` prune case | clear the key; it is a cache of what was said |
| 4 | A held moment never shows or shows twice | the held-then-released case and the second release case | revert Step 4 |
| 5 | The dot image turns the count into colour without an overdue task | `OverdueDotImageTests` and the "no overdue keeps the template" render | the render path returns the template when the style is nil |
| 6 | The inked glyph differs from template neighbours on the owner's bar | the post-release look at the menu bar item (deploy runbook) | ADR 0147's fallback: a template dot in the menu bar |
| 6 | The label redraws every second | the label reads only `overdueCount`, which changes at crossings and board changes | revert to reading the count once per board change |
| 7 | The ears steal the hover from a status item beside the notch | the tester's code read of the hover target; accepted by ADR 0146 | turn the switch off |
| 8 | The announcer is built twice (lazy property and scheduler) | the app build and a code read: one `ReminderAnnouncer` instance | keep the one property |
| 9 | A locale misses a key | the Mac strings check in `scripts/verify.sh` | add the entries |
| 10 | A translated anchor differs and the "On the Mac" link breaks | `mint broken-links` and the docs walk | link the translated heading's anchor |
| 11 | A render shows the owner's real data | a look at every PNG before it leaves the scratchpad | re-render with the seeded fixtures |

**Steps with no backout:** none. Every step is a revert of its commit; the ledger key is a cache.

## Z. Prove and ship

- [ ] **Tester briefing:** a developer wrote `tester-briefing.md`.
- [ ] **Tester run:** a fresh `tester` sub-agent executed `test-plan.md` and ticked every box with evidence.
- [ ] **Reviewer:** a fresh `reviewer` sub-agent returned a verdict; refutation of the three riskiest claims is recorded in `test-plan.md`.
- [ ] **Renders:** before and after shots in the PR body through `scripts/pr-media.sh`, light and dark (the live app is never launched).
- [ ] **/open-pr:** gates passed, learnings sweep stated, PR opened.
