# Tester briefing: Notch popover

Written by the developer when its steps are done. The developer does not run `test-plan.md` and does not declare the feature works.

## What changed

- `apps/macos/TodzKit/Sources/TodzKit/Notch*.swift` — the notch geometry (`NotchMetrics`, `NotchScreen`), the hover and close state machine (`NotchPresence`), full-screen hiding (`NotchVisibility`) and the off-by-default switch (`NotchPreference`).
- `MotionMoment`, `MotionSpec` — the moments `notchPeek`, `notchOpen`, `notchClose`.
- `apps/macos/Todz/Notch/*` — `NotchShape`, `NotchPanel`, `NotchController`, `NotchRoot`, `NotchContent`, `NotchLayout`, `NotchInputHold`, and `AppDelegate+Notch.swift` wiring it.
- `MenuBarPanel` — a `closeHandler` and `didOpenNotification`; `MenuBarPopover` posts the notification so the notch collapses when the menu bar popover opens; the notch expanding closes the menu bar popover.
- `AddTaskField` — reports held text through the `NotchInputHold` preference.
- `SettingsView`, `SettingsCopy`, `AccessibilityCopy`, `Localizable.xcstrings` — the switch, disabled without a notch display, in ten locales.

## How to run

```bash
swift test --package-path apps/macos/TodzKit
bash scripts/verify-macos.sh
```

Never launch the app on screen (lane rules). The offscreen renders are in the pull request.

## Red today, green after

The red commit is `84a33557`; its stubs return inert values instead of throwing, so the run reached the assertions.

| Test | Red before the change because | Green after because |
|------|--------------------------------|---------------------|
| `NotchMetricsTests` | `Expectation failed: NotchMetrics.frames(for: screen)` (stub returns no frames) | frames come from the safe-area inset and the auxiliary widths |
| `NotchPresenceTests` | `Expectation failed: peek.presence.stage == .peek` (stub ignores events) | the state machine implements the table of the design |
| `NotchVisibilityTests` | `Expectation failed: NotchVisibility.isShown(...)` (stub hides) | shown only with the switch on, a notch screen and no full-screen window |
| `NotchPreferenceTests` | the set value did not survive (stub reads off) | the stored boolean is read back |
| `MotionSpecTests` | `tokens == restingTokens` (stub mapped every notch moment to `snap`) | `settle`, `reveal`, `snap` |

Pins that were green in the red commit: no non-pointer event opens a collapsed notch, the no-notch screens, the off default, `notchClose`.

## Hypotheses to attack

1. Hypothesis: the panel never takes focus on hover. Break it by: reading `NotchPanel.canBecomeKey` (false until `NotchController` sets `isKeyAllowed` after a click) and every `makeKey` call.
2. Hypothesis: a pointer leaving never loses held text. Break it by: `NotchPresenceTests` hold cases; then check that `AddTaskField` reports `!title.isEmpty`. The destination step of the add-flow lane must report `true` through the same `NotchInputHold` key when it lands.
3. Hypothesis: no notch display means no panel and a disabled switch. Break it by: `NotchController.refresh` with a screen list that has no notch.
4. Hypothesis: opening one surface closes the other. Break it by: `MenuBarPopover.showPopover` posting `didOpenNotification`, and `renderStage` calling `menuBarPanel.close()`.

## Known gaps

- The live panel, the tracking area, the global mouse monitor and the full-screen detection through the window list are not exercised: the app is never launched on screen.
- The header is not split across the two ears; the popover content sits under the notch row.
- The popover content still shows the agent mark until the ui-comfort lane's removal (item 1) merges; the notch inherits it from the shared view.
- The popover width is 400 for the notch; the menu bar popover is 360 until ui-comfort lands its width.
