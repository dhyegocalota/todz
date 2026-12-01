# Plan: UI comfort

**Spec:** spec.md
**Tier:** 🟡
**Seam:** TodzKit (new `ComfortMetrics`, `RibbonPillImage`, the count roll), the SwiftUI views of the window, the popover and the widgets, the status item label, and the String Catalog.
**Assumptions (decided, owner can override):**
- The recommended picks of design.md §8 are built as written.
- The pulse of the count roll is drawn as a white count on an opaque accent pill, because a template image cannot carry colour; rest frames stay template.
- The sidebar reads the environment's row size from above the list, which is the default `.medium`, so it asks for `.large`.

## File map

| Group | Paths owned | Developer sub-agent |
|-------|-------------|---------------------|
| Lead | `apps/macos/TodzKit/**`, `apps/macos/Todz/Shared/**`, `apps/macos/Todz/MainWindow/**`, `apps/macos/Todz/MenuBar/MenuBar{Label,CountImage,CountRollLabel,RibbonImage,RibbonLabel}.swift`, `apps/macos/Copy/Localizable.xcstrings`, `apps/macos/Copy/MainWindowCopy.swift`, `docs/**` | the lead |
| G1 | `apps/macos/TodzWidgets/**`, `apps/macos/Copy/WidgetCopy.swift` | `developer-1` |
| G2 | `apps/macos/Todz/MenuBar/**` except the lead's files, `apps/macos/Todz/TodzApp.swift` (the popover width), `apps/macos/Copy/MenuBarCopy.swift` | `developer-2` |

## Sequencing

Tokens and their tests first (red, then green); then G1 and G2 in parallel on disjoint files; then the lead's window, ribbon, count roll, catalog and docs; then the app build, the renders, the tester briefing and the PR.

## Steps

- [x] **Step 1:** red tests for `ComfortMetrics`, `SidebarRowSize.comfortable`, the `expand` moment, the row model without an agent, the ribbon pill geometry, `CountRoll` and `CountRollCoordinator`; then the green TodzKit change.
- [x] **Step 2:** red `RibbonPillImageTests` over the pixels; then `RibbonPillImage` and the app's strip.
- [x] **Step 3 (G1):** widgets per design.md §5, no agent attribution.
- [x] **Step 4 (G2):** popover per design.md §3, no agent mark.
- [x] **Step 5:** window rows, header, sidebar, add field, empty states, loading skeleton and toolbar per design.md §2.
- [x] **Step 6:** the count roll label draws the pulse; the ribbon label passes Increase Contrast.
- [x] **Step 7:** copy in all ten locales; the catalog shape test stays green.
- [ ] **Step 8:** the app builds; before and after renders; README screenshots where a shot changes.
- [ ] **Step 9:** `pnpm verify`, tester briefing, the PR with its renders, hosted CI green.
