# Test plan: Notch popover

Every checkbox states the input and the exact expected outcome. A ticked box carries evidence after ` — evidence: ` (commit hash, log path, counts, screenshot path).

## The failing test first

- [ ] `NotchPresenceTests`, `NotchMetricsTests`, `NotchVisibilityTests`, `NotchPreferenceTests`, `MotionSpecTests` — input: the stubs that throw `is not implemented`; expected: each named test fails
- [ ] Confirmed it fails for the right reason: the failure text is the stub's, not a broken test

## Unit

- [ ] `NotchMetricsTests` — a 1512 × 982 screen with a 32 pt top inset and 656 pt auxiliary areas on both sides; expected: a notch rect 200 wide, 32 tall, flush with the top, centred
- [ ] Edge: no notch — a screen with a zero inset and no auxiliary areas; expected: no frames
- [ ] Edge: a visible frame of 400 pt — expected: the expanded height is `32 + 0.6 × 400`, and 560 plus the notch height on a tall one
- [ ] `NotchMetricsTests` — three screens, one with a notch; expected: that one is chosen; none with a notch: none
- [ ] `NotchPresenceTests` — pointer in, the hover timer elapses; expected: peek and a dwell timer; the dwell elapses; expected: expanded, not key
- [ ] Edge: the hover timer elapses with the pointer out; expected: still collapsed
- [ ] Edge: any event without a pointer or click from collapsed (input hold change, Esc, timers); expected: still collapsed, never opens by itself
- [ ] Click on the collapsed notch and on the peek; expected: expanded and key
- [ ] Esc when key; expected: collapsed. Esc when not key; expected: nothing
- [ ] Pointer out of an expanded key panel while the input is held; expected: no timer, still expanded; the hold ends with the pointer out; expected: the grace timer starts
- [ ] Click outside from peek and from expanded, held or not; expected: collapsed
- [ ] Hiding event; expected: collapsed, no timer, not key
- [ ] `NotchVisibilityTests` — switch off, no notch screen, or a window that covers the whole notch display; expected: hidden; switch on, a notch screen and no full-screen window; expected: shown
- [ ] `NotchPreferenceTests` — a fresh domain after `registerDefaults`; expected: off; a stored true survives a new preference
- [ ] `MotionSpecTests` — the three moments; expected: tokens `settle`, `reveal`, `snap`, a crossfade under Reduce Motion, all at most 350 ms

## E2E (Playwright specs)

None: the surface is a native panel, never launched on screen (lane rules).

## Prove it for real

- [ ] Offscreen renders of collapsed, peek and expanded in light and dark; expected: black over the notch, one line at peek, the popover content when expanded
- [ ] App build the way `scripts/verify.sh` builds the Mac app; expected: succeeds
- [ ] Code review of `NotchPanel`: `canBecomeKey` is true only after a click; hover never calls `makeKey`; expected: confirmed by reading

## Edge cases found during execution

Empty on purpose.

## Adversarial review

- [ ] Claim 1: the panel never opens by itself — attack: feed every non-pointer event from collapsed; result:
- [ ] Claim 2: a pointer leaving never loses a pasted list — attack: hold the input, leave, re-enter, leave; result:
- [ ] Claim 3: no notch means no panel — attack: a screen list with one flat display; result:

## Coverage honesty

The live panel, the tracking area, the global event monitors and the real full-screen detection are not exercised: the lane rules forbid launching the app. They are covered by reading and by the pure types they call.
