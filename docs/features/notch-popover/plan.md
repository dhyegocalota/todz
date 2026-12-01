# Plan: Notch popover

**Spec:** spec.md
**Tier:** 🟡
**Seam:** `MenuBarPanel` (a close handler), the Settings General section, `AddTaskField` (one preference value), `AppDelegate` (one controller), the motion moments.
**Assumptions (decided, owner can override):**
- The notch row stays empty and the popover content sits under it; the header split across the ears is left for a later change.
- The destination step of the add-flow lane contributes to the same input-hold preference when it lands.

## File map

| Group | Paths owned | Developer sub-agent |
|-------|-------------|---------------------|
| G1 | `apps/macos/TodzKit/Sources/TodzKit/Notch*.swift`, `MotionMoment.swift`, `MotionSpec.swift`, the matching tests | lead |
| G2 | `apps/macos/Todz/Notch/*`, `MenuBarPanel.swift`, `AddTaskField.swift`, `AppDelegate.swift`, `SettingsView.swift`, `TodzApp.swift` | lead |
| G3 | `apps/macos/Copy/SettingsCopy.swift`, `AccessibilityCopy.swift`, `Localizable.xcstrings` | lead |

## Sequencing

G1 first, red then green. G2 after G1. G3 with G2.

## Steps

### G1

- [x] **Step 1:** failing tests for `NotchPreference`, `NotchMetrics`, `NotchPresence`, `NotchVisibility` and the three motion moments, with stubs that return inert values.
- [x] **Step 2:** implement the pure types until the suites are green.

### G2

- [x] **Step 3:** `NotchShape`, `NotchPanel`, `NotchController` and the hosting content in `apps/macos/Todz/Notch`.
- [x] **Step 4:** the Settings row, the app delegate wiring, the close handler on `MenuBarPanel` and the input-hold preference in `AddTaskField`.

### G3

- [x] **Step 5:** the copy keys and all ten locales.
- [x] **Step 6:** the offscreen renders, the tester briefing, `pnpm verify`.

## Failure modes

| Step | What breaks | How I notice (the concrete signal) | How I back out |
|------|-------------|------------------------------------|----------------|
| 3 | The panel steals focus on hover | the tester's code review of `canBecomeKey` and the state machine tests | revert the controller commit; the switch is off by default |
| 3 | The panel stays on a screen that lost its notch | the display-change test on `NotchMetrics` | the switch turns the panel off |
| 4 | The close handler leaves the menu bar popover unable to close | `MenuBarPanel` keeps its status item path when no handler is set | revert the one line |
| 5 | A locale misses the new keys | the Mac strings check in `pnpm verify` | add the entries |
