# 0140. The notch panel shows the popover from the one display that has a notch, and nothing elsewhere

- Status: Accepted (the loop's call), partly superseded by [0146](0146-the-collapsed-notch-grows-two-ears-with-the-day-ring-and-what-is-left-for-owners-who-turn-them-on.md) (N1, the invisible collapsed panel, for owners who turn the ears on)
- Date: 2026-12-01
- Deciders: Claude (the build loop's call, under the owner's request of 2026-12-01: "popover num notch-ui bem sexy (e opcional) nao atrapalha")
- Inspired by: the ui-comfort design, § 11, [0114](0114-one-motion-system-maps-each-moment-to-a-token-and-reduce-motion-turns-it-into-a-crossfade-or-an-instant-change.md)

## Context

macOS hides status items behind the notch on a crowded menu bar, and the notch is always there. The owner asked for an optional popover that springs out of it without ever getting in the way.

## Decision

The loop's call: an opt-in switch in Settings › General, off by default, adds a borderless non-activating panel flush with the top of the one display that has a notch, found from `safeAreaInsets` and the auxiliary top areas. Collapsed it is black on black over the notch. After 250 ms of hover it peeks one line; a click, or 400 ms more of hover, springs it open into the very content view the menu bar popover hosts. It becomes key only after a click. Esc, a click outside or the pointer leaving closes it, except while the add field holds text or the destination step is open. It hides in full-screen spaces, never opens by itself, shows no agent attribution and replaces the spring with a 150 ms crossfade under Reduce Motion. On a Mac with no notch it does nothing: the menu bar extra serves. Opening the notch closes the menu bar popover and the other way round. A display change moves the panel to the notch display or removes it.

## Alternatives considered

| Option | Pros | Cons | Why not |
|--------|------|------|---------|
| A pill at the top centre of any display | Works on every Mac | Covers long app menus and the bar's centre; reads as a mimic | A fake notch on a flat bar gets in the way |
| Expand after 300 ms of hover, no peek | The owner's words literally | A pointer crossing to a centred menu opens a 600 pt panel over the work | The peek keeps a passing pointer harmless |
| Replace the menu bar extra | One entry point | Takes the extra away from Macs and owners without a notch | The notch is a second way in, never the only one |

## Consequences

The panel's logic is pure and unit-tested in TodzKit (geometry, the hover state machine, the close rules, visibility); only the window and the tracking live in the app target. The menu bar extra stays the accessible way in, so the panel carries one label and nothing else for VoiceOver.

## Evidence

The unit tests of `NotchMetrics`, `NotchPresence`, `NotchVisibility`, `NotchPreference` and the three motion moments; offscreen renders of the three states in light and dark.

## Revisit when

An owner asks for the same panel on a Mac with no notch (a second switch, v1.4), or when the header should split across the two ears beside the camera.
