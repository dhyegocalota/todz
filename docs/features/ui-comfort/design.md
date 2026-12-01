# Design: ui-comfort

**Status:** Approved: the v1.3 list the owner approved on 2026-12-01 (loop PROMPT.md, v1.3 NOW), item 9, plus items 1 and 4. Every pick below marked **Recommended** is the loop's call and is built without asking.
**The ask:** "em geral, tô achando o design do app, menubar e widgets tudo muito pequeno, hard to click, nada friendly… make sure que todo o UI/UX tá mais amigável e mais sexy".
**Sources:** `todz-loop/notes/v1-3-brief.md`, the views on this branch (`apps/macos/Todz`, `apps/macos/TodzWidgets`, `apps/macos/TodzKit/Sources/TodzKit`), the before renders in `todz-loop/notes/mac-renders/` (window, popover, settings; light, dark, `ar`, `ja`, `pt-BR`), [menubar-redesign](../menubar-redesign/design.md), [menu-bar-ribbon](../menu-bar-ribbon/design.md), [widgets](../widgets/design.md), ADR 0071, 0077, 0104, 0112, 0114.
**ADRs this lands:** 0129 (this system), 0130 (no agent attribution in the menu bar and widgets), 0131 (the ribbon in the brand accent, superseding ADR 0071 §3's template image).
**Extends, never replaces:** system text styles, semantic colours, the one accent `#2F5BFF` (`AccentColor` asset), system materials, SF Symbols, `MotionToken` / `MotionMoment`, `FormMetrics`, `FieldChrome`, `GlassSurface`, `TaskCheckbox`, `todzPress`.
**Mockup key:** `◯` open checkbox, `●` done, `◌` pending, `◔` day ring, `↻` recurrence (`repeat`), `✦` agent (`sparkle`), `↗` open window, `…` More, `▦` project (`folder`), `›` the path separator (`chevron.forward`), `⧉` Copy, `⊕` Duplicate, `➜` Move to…, `⌫` Delete. Popover frames are the new 400 pt width (one character ≈ 7.7 pt).

## 0. Why it feels small today

| # | Measured in code | Where |
|---|---|---|
| S1 | The checkbox is a bare `circle` at the row's font, about 14 pt, and its hit area is the glyph: below every target size. | `Todz/Shared/TaskCheckbox.swift`, `TodzWidgets/Views/WidgetCheckbox.swift` |
| S2 | Titles are `.body` (13 pt) and every meta line `.subheadline` (11 pt), in the window, the popover and the widgets. | `TaskRowTitle`, `TaskRowSubline`, `MenuBarRowMetaLine`, `WidgetTaskRow` |
| S3 | Popover rows are 13 pt text in 7 pt padding, about 30 pt tall, in a 360 pt popover. | `MenuBarRow.padded`, `TodzApp.popoverWidth` |
| S4 | Hover is `.fill.quaternary` (about 5 % on light): it barely reads. Window rows have no hover and no pressed state at all. | `MenuBarRow`, `TaskRow` |
| S5 | Empty states are grey text with no symbol colour and no action. | `TaskListBody`, `MenuBarTodayBody`, `WidgetEmptyToday` |
| S6 | Projects in the sidebar are bare text beside icon labels; the sidebar follows the system's default row size. | `SidebarView`, `ProjectRow` |
| S7 | The ring widget's ring is 54 pt in a 170 pt tile; the Next up title fights a checkbox for 126 pt of width. | `TodayRing`, `NextUpTask` |

## 1. Tokens

### 1.1 Where they live

| Option | Trade-offs |
|---|---|
| A. Grow `FormMetrics` (app target) | One enum; the widgets extension cannot read it, so widget sizes drift again. |
| **B. New `ComfortMetrics` in TodzKit, beside `MotionToken` (Recommended)** | One source for the app, the popover and the widgets (all link TodzKit); unit-testable floors (`≥ 28`, `≥ 24`). `FormMetrics` keeps the four form values of ADR 0104, retuned in § 1.8. |
| C. Private constants per view | Today's pattern; it is how sizes drifted to 13/11 pt. |

`apps/macos/TodzKit/Sources/TodzKit/ComfortMetrics.swift`, `// NB ADR 0129: hit targets are at least 28 points in the app and 24 in the popover.` on the enum. Paddings and heights are read through `@ScaledMetric(relativeTo:)`, as `FieldChrome` already does, so they grow with text if the system scales it.

### 1.2 Spacing scale (`ComfortMetrics.Spacing`, points)

| Token | Value | Use |
|---|---|---|
| `extraSmall` | 4 | glyph to text inside a chip, hover inset |
| `small` | 8 | checkbox to title, between meta parts, between action buttons |
| `medium` | 12 | row horizontal padding, card padding (popover), title to fields in the expanded task |
| `large` | 16 | screen edge (window list, popover sides), card padding (window), section gap |
| `extraLarge` | 24 | empty-state stack, popover header to composer, expanded-task section gap |

### 1.3 Hit targets and row heights (`ComfortMetrics.HitTarget`, `ComfortMetrics.RowHeight`, minimums)

| Token | Old (measured) | New |
|---|---|---|
| `HitTarget.window` (checkbox, icon buttons, chips) | ≈ 14 | **28** |
| `HitTarget.popover` | ≈ 14 | **24** (header buttons use 28) |
| `HitTarget.widget` | ≈ 14 | **28** |
| `RowHeight.windowRow` (one line) | ≈ 34 | **44**; two lines ≈ 60 |
| `RowHeight.popoverRow` | ≈ 30 | **40** |
| `RowHeight.popoverCard` (Up next) | ≈ 60 | **72** |
| `RowHeight.composer` (add field, both surfaces) | ≈ 30 | **40** |
| `RowHeight.strip` (destination step, offline strip, Done today) | ≈ 28 | **32** |
| `RowHeight.widgetMediumRow` / `widgetLargeRow` | ≈ 22 | **32** / **40** (3 and 7 rows still fit: medium 20 + 8 + 3×32 + 2 = 126 of 138; large 20 + 8 + 7×40 + 6 = 314 of 350) |

Applied with `.frame(minHeight:)` on the row content and `.frame(width:height:)` + `.contentShape(.rect)` (or `Circle()`) on every hit target.

### 1.4 Corner radii (`ComfortMetrics.Radius`)

| Token | Value | Use |
|---|---|---|
| `row` | 8 (= `FormMetrics.fieldCornerRadius`) | hover and pressed fills, focus ring, chips |
| `card` | 12 | Up next card, All done card, expanded task, drop target |
| `panel` | 18 (= `FormMetrics.panelCornerRadius`) | composer capsule, form panel |

All `RoundedRectangle(cornerRadius:style: .continuous)`.

### 1.5 Type ramp (SwiftUI text styles; macOS sizes in brackets)

| Role | Old | New |
|---|---|---|
| Window list title | `.title` bold [22] | `.largeTitle` bold [26] |
| Section header (Overdue, Today, Tomorrow…) | list default [11] | `.headline` [13 semibold], count `.headline` `.secondary` |
| Task title: window rows, popover rows, add field, widget list rows | `.body` [13] | `.title3` [15] |
| Meta line, ids, keycaps, captions | `.subheadline` [11] | `.callout` [12] |
| Up next card title, expanded task title | `.headline` [13] | `.title2` semibold [17] |
| Popover count | `.title3` semibold [15] | `.title2` semibold [17] |
| Popover workspace name, widget headers | `.body` / `.headline` | `.headline` [13 semibold] |
| Rendered notes body (expanded task) | `.body` [13] | `.title3` [15], `.lineSpacing(4)`; h1 `.title2` bold, h2 `.title3` semibold, h3 `.headline`, code `.callout.monospaced()` |
| Popover notes excerpt | – | `.callout` [12], 4 lines |
| Empty-state title / body | system / `.subheadline` | `.title3` semibold / `.callout` (popover, widgets); `ContentUnavailableView` defaults in the window |

| Option | Trade-offs |
|---|---|
| **A. One step up the text-style ladder (Recommended)** | Stays on text styles, so any system text scaling flows; no point size in code. |
| B. `.dynamicTypeSize(.xLarge)` on each root | One line; macOS 14 and 15 do not reliably scale text styles from it, so the result is unproven on the deployment target. |
| C. Custom point sizes | Exact; breaks the text-style rule and every future scaling. |

### 1.6 Colour (semantic only; dark mode is the system switch)

| Use | Token |
|---|---|
| Titles | `.primary`; done `.secondary` + strikethrough (unchanged) |
| Meta, ids, keycaps | `.secondary` (never `.tertiary` for text) |
| Brand: checkbox fill, checkbox hover ring, ring arc, focus ring, `+` in the composer (was `.secondary`), empty-state symbols (`.symbolRenderingMode(.hierarchical)`), drop target, destination chip glyph, the ribbon pill | `Color.accentColor` (`#2F5BFF`); `NSColor(named: "AccentColor")` in AppKit drawing |
| Hover / pressed / card / chip fills | `.fill.tertiary` / `.fill.secondary` / `.fill.quaternary` / `.fill.quaternary` |
| Expanded task surface | `.background` + 1 pt `Color(nsColor: .separatorColor)` stroke + `ComfortMetrics.cardShadow` (black, opacity 0.08, radius 12, y 4) |
| Overdue | `.red` with its word and `exclamationmark.circle.fill` (unchanged rule: never colour alone) |
| Agent mark (window only) | `.secondary` `sparkle` + client name |

### 1.7 Materials

Unchanged rules from ADR 0104: glass once per surface, never on scrolling content. The composer stays `GlassSurface`; the popover keeps the system window material of `MenuBarExtra(.window)`; cards and the expanded task are opaque fills; widgets keep `.containerBackground(.background, for: .widget)`. Reduce Transparency makes the material and glass opaque through the system; nothing here draws translucency by hand.

### 1.8 States (one modifier: `RowHighlight`, new in `Todz/Shared/RowHighlight.swift`)

`RowHighlight(isHovered:isPressed:isFocused:)` draws the fill and the focus ring in `ComfortMetrics.Radius.row`, replacing the duplicated ring code in `MenuBarRow` and `MenuBarDoneToday`.

| State | Window row | Popover row / card | Checkbox | Icon button / chip |
|---|---|---|---|---|
| Rest | clear | clear; card `.fill.quaternary` | `circle`, `.secondary` | glyph `.secondary` |
| Hover | `.fill.tertiary`, inset 4 pt | `.fill.tertiary` (card: `.fill.tertiary`) | ring `Color.accentColor`, ghost check (`CheckmarkMark` at 0.35 opacity, accent) | `.fill.tertiary` circle / capsule, glyph `.primary` |
| Pressed | native selection | `.fill.secondary` | `todzPress` (scale 0.92, unchanged) | `.fill.secondary` + `todzPress` |
| Selected | native List selection | – | – | – |
| Focused (keyboard) | native List focus | 2 pt accent ring (`FormMetrics.focusRingWidth`) | system focus ring | 2 pt accent ring |
| Disabled | – | – | – | `FormMetrics.disabledOpacity` (0.5) + `.help` with the reason |
| Drop target (item 3) | – | – | – | sidebar row: accent at 0.15 fill + 2 pt accent ring, `Radius.row` |
| Increase Contrast | fills step one darker (tertiary → secondary); rings +1 pt (existing `increasedContrastRingWidth`) | same | same | same |

Hover uses `.onHover` with `todzMotion(.hover, value:)` (existing). Window rows suppress hover while selected.

### 1.9 Motion (existing tokens; one new moment)

| Moment | Token | Reduce Motion |
|---|---|---|
| Hover, pressed, focus | `.hover`, `.press`, `.focus` (existing) | crossfade / opacity dim (existing) |
| **`expand` (new `MotionMoment`)**: a row opens in place or closes | `.reveal` (340 ms spring) | 150 ms crossfade |
| Destination step and multi-line preview appear | `.disclosure` (existing) | crossfade |
| Copy → Copied | `.busySwap` + `todzSymbolTransition()` (the `CopyButton` pattern) | crossfade |
| Duplicate / Move: row arrives, leaves | `.listInsert`, `.listRemove` (existing) | crossfade |
| Ribbon pill | the ribbon timeline of ADR 0071, the pill width grows with the reveal | jumps in, holds, jumps out (existing) |

Nothing exceeds ADR 0077's 350 ms; `MotionMomentTests` gains the `expand` row.

### 1.10 Constants to change (old → new)

| File | Constant | Old | New |
|---|---|---|---|
| `Todz/TodzApp.swift` | `popoverWidth` | 360 | 400 |
| `Todz/MenuBar/MenuBarToday.swift` | `maximumPopoverHeight` | 520 | 600 |
| `Todz/MenuBar/MenuBarMetrics.swift` | `dayRingDiameter` / `dayRingLineWidth` / `updateDotDiameter` | 22 / 3 / 6 | 26 / 3.5 / 7 |
| `Todz/Shared/FormMetrics.swift` | `fieldHorizontalPadding` / `fieldVerticalPadding` | 10 / 7 | 12 / 9 (a 13 pt field becomes 31 pt tall, over the 28 floor) |
| `Todz/Shared/TaskCheckbox.swift` | `checkLineWidth` | 1.6 | 2 |
| `Todz/MainWindow/MainWindow.swift` | `sidebarMinimumWidth` / `sidebarIdealWidth` / `listMinimumWidth` / `inspectorIdealWidth` | 180 / 224 / 320 / 320 | 200 / 248 / 380 / 340 |
| `TodzWidgets/Views/TodayRing.swift` | `ringDiameter` / `ringLineWidth` | 54 / 6 | 72 / 8 |
| `TodzKit/MenuBarLayout.swift` | new `ribbonPillHeight`, `ribbonPillInset`, `increasedContrastDarkening` | – | 18, 6, 0.2 |
| `Todz/MainWindow/TaskList/RefreshButton.swift` | `.controlSize(.small)` | small | removed (regular) |

## 2. Main window

```
┌ sidebar 248 ─────────────┬ list ──────────────────────────────────────────────── [+] ≈ ⟳ ▤ ┐
│ Acme ⌄                   │ Today                                       Monday, 1 December│
│ ☀ Today              4   │ ╭────────────────────────────────────────────────────────────╮│
│ ▤ Inbox              2   │ │ +  Add a task                                          ⌘N  ││
│ ◷ Upcoming               │ ╰────────────────────────────────────────────────────────────╯│
│ ✓ Done                   │ Overdue 1                                                     │
│ PROJECTS                 │  ◯  Call the bank                                       T-3   │
│ ▦ Website relaunch   3   │     ! Overdue · 26 November                                   │
│ ▦ Launch             1   │ Today 3                                                       │
│                          │  ◯  Review the sync conflict PR                         T-12  │
│ ⌁ Connect an agent       │     ↻ Weekdays · ✦ Claude Code                                │
│ ⊕ New project            │  ◯  Draft the launch post                               T-14  │
└──────────────────────────┴───────────────────────────────────────────────────────────────┘
```

### 2.1 Sidebar (`SidebarView`, `ProjectRow`, `NewProjectButton`)

- Row size: **one step above the person's System Settings sidebar size** (small → medium, medium → large, large stays), via `@Environment(\.sidebarRowSize)` read and `.environment(\.sidebarRowSize, …)` written on the `List`; the step is a pure `SidebarRowSize.comfortable(from:)` in TodzKit, unit-tested. Options: force `.large` (ignores a person who chose Small) / follow the system (today; the owner's complaint) / **one step up (Recommended)**.
- Projects become `Label(name, systemImage: "folder")` so they align with the view icons; badges stay `.badge(count)`.
- `WorkspaceSwitcher` (main window): `.headline`, at least 28 pt tall.
- Drop target (item 3, lane task-add-flow): `ProjectRow` takes `.dropDestination(for: TaskKey.self)`; `isTargeted` draws § 1.8's drop state; a project in another visible workspace accepts too. VoiceOver path is Move to…, not drag.

### 2.2 Header and toolbar (`TaskListHeader`, `TaskListView`)

Title `.largeTitle` bold; the Today date `.title3` `.secondary`; padding `Spacing.large` sides, `Spacing.medium` bottom. Toolbar adds a **New Task** button (`plus`, label `MainWindowCopy.newTask`, ⌘N already bound) before `SyncStatusItem`, `RefreshButton` (regular size), `InspectorToggle`.

### 2.3 Add field (`Todz/Shared/AddTaskField.swift`, both surfaces)

Font `.title3`; `+` in `Color.accentColor`; height ≥ `RowHeight.composer`; `TextField(axis: .vertical)` with `.lineLimit(1...6)` so pasted lines show (item 7). States: rest (glass, separator ring), hover (ring `.secondary`), focused (2 pt accent), multi-line (grows to 6 lines, then scrolls), confirming (§ 2.4), refused (`ValidationLine` in red under it, existing), disabled (no destination: 0.5 opacity, `.help` names why), offline (adds still queue as `PendingTaskRow`, unchanged).

### 2.4 The destination step and the "Add 5 tasks" preview (items 2 and 7, lane task-add-flow)

Shown under the field after the first Return when more than one workspace is visible, or whenever the text holds two or more non-empty lines. One visible workspace and one line: Return adds at once, as today.

```
╭──────────────────────────────────────────────────────────────╮
│ +  - Call the bank                                           │
│    - Book the photo shoot                                    │
│    - [ ] Renew the licence                                   │
╰──────────────────────────────────────────────────────────────╯
   ◌ Call the bank
   ◌ Book the photo shoot
   ◌ Renew the licence
   Add to  [ ▦ Acme › Website relaunch ⌄ ]          [ Add 3 tasks ↩ ]
```

| Option | Trade-offs |
|---|---|
| **A. Inline strip under the field (Recommended)** | The text and the destination stay in view; one extra Return; same shape in the window and the 400 pt popover. |
| B. A list anchored to the field (Spotlight-like) | Every destination visible at once; a popover inside the menu bar popover misbehaves (focus, dismissal). |
| C. A sheet | Heavy for a Return-Return flow; covers the list. |

Spec of A: a new `AddTaskConfirmStrip` beside `AddTaskField`. Height `RowHeight.strip`; `Add to` `.callout` `.secondary`; the chip is a `Menu` (`.menuStyle(.button)`, `.buttonStyle(.bordered)`) labelled `workspace` `chevron.forward` `project` in `.callout`, preselected to the surface's remembered destination; its menu holds one `Section` per visible workspace with its projects, the current one checked. The confirm button is `.borderedProminent`, `.keyboardShortcut(.defaultAction)`, label `Add task` or `Add N tasks`. The preview lists at most 5 cleaned lines (`◌`, `.callout`, the `PendingTaskRow` symbol) then `and N more`. Keys: ↑ ↓ step through the flattened workspace › project list (pure TodzKit, unit-tested), Return confirms, Esc returns to editing with the text kept, a second Esc clears. Too many lines for one batch: the button is disabled and the refusal line shows in red.

### 2.5 Task row (`TaskRow`, `TaskRowTitle`, `TaskRowSubline`, `TaskRowDetails`, `PendingTaskRow`, `TaskRows`)

```
│  ◯  Review the sync conflict PR                                     T-12  │ 44 pt min
│     ↻ Weekdays · Today · Website relaunch · ✦ Claude Code                 │
```

| Option (list look) | Trade-offs |
|---|---|
| A. Bigger rows, separators kept | Least change; separators make a 44 pt list look like a form. |
| **B. Bigger rows, no separators, hover fills (Recommended)** | Airy and premium (`.listRowSeparator(.hidden)`); hover and selection carry the row edge. |
| C. A card per row | Strongest affordance; heavy at 50 tasks and fights native selection. |

Spec of B: `HStack(alignment: .firstTextBaseline, spacing: Spacing.small)`; `TaskCheckbox` glyph `.title3` + `.imageScale(.large)` (≈ 20 pt) in a `HitTarget.window` square with `.contentShape(Circle())`; title `.title3`, 2 lines then tail truncation (unchanged limit); subline `.callout` `.secondary`, parts joined by ` · ` in this order: recurrence `↻` + rule (item 3, `Image(systemName: "repeat")`), due (`DueLabel`), project tag (plain text, the `.fill.quaternary` block removed), agent `✦` + client (window only). `T-n` `.callout.monospacedDigit()` `.secondary`, always shown in the window. Row insets: `.listRowInsets(EdgeInsets(top: 4, leading: 8, bottom: 4, trailing: 8))`, content padding `Spacing.medium` × `Spacing.small`, `RowHighlight` for hover. Long titles: 2 lines, full title in `.help` and VoiceOver. Pending rows: same metrics, `◌`, no hover.

### 2.6 Expanded task in place (items 5, 6, 8 and 3; lanes task-notes and task-add-flow)

Double-click or Return on a row (the List `primaryAction`, which today opens the inspector title) expands that row into a card; the title is a focused `TextField` with the caret at the end; Return saves the title, Esc collapses. One row is expanded at a time; `.selectionDisabled(true)` on the expanded row so the native highlight never shows behind the card, and ⌘C / ⌘D / Move act on the expanded task.

```
╭────────────────────────────────────────────────────────────────────╮
│  ◯  Review the onboarding copy|                              T-12  │  .title2 semibold, editing
│                                                                    │
│     [ ▦ Acme › Website relaunch ⌄ ]  [ ◷ Fri 5 Dec ⌄ ]  [ ↻ Weekdays ⌄ ] │  chips, 28 pt
│     Added via Claude Code · 1 Dec, 10:42                           │  .callout .secondary
│  ────────────────────────────────────────────────────────────────  │
│     ## Launch checklist                                            │  rendered Markdown, .title3
│     ☑ Hero copy   ☐ Pricing table                                  │
│     ┌ mermaid ───────────────┐                                     │
│     │  draft → review → ship │                                     │
│     └────────────────────────┘                          [ Edit ]   │
│  ────────────────────────────────────────────────────────────────  │
│     ⧉ Copy   ⊕ Duplicate   ➜ Move to…   ⌫ Delete           Done ⎋ │  28 pt
╰────────────────────────────────────────────────────────────────────╯
```

- Surface: `Radius.card`, padding `Spacing.large`, § 1.6's opaque surface, sections separated by `Spacing.extraLarge` and a `Divider()`. The card's height follows its content; the List scrolls.
- Fields as chips (`.fill.quaternary` capsule, glyph `.secondary`, text `.callout`, ≥ 28 pt): project (the Move to… menu, same sections as § 2.4), due (`DueDatePopover`, existing), repeat (the recurrence editor: Never, Every day, Weekdays, Every week on…, Every month, Every N days…), then the read-only Added / Completed line (`TaskProperties`' copy).
- Notes: rendered (headings, lists, checkboxes, code with highlighting, tables, links, images by URL, Mermaid), theme-aware. Empty notes show the placeholder `Add notes. Markdown and Mermaid work.` as a button that opens the editor. `Edit` swaps in the plain editor (`NotesEditor`) with the live preview stacked beneath, `Spacing.medium` apart.
- Action bar: icon + label buttons, `.buttonStyle(.borderless)`, § 1.8 states, `.help` with the shortcut (⌘C, ⌘D, ⇧⌘M, ⌘⌫). Copy swaps to `checkmark` `Copied` for 2 s (reuse `CopyButton`'s pattern, announced). Done (Esc) trailing.
- Context menu on every row, in order: Copy (⌘C), Duplicate (⌘D), Move to… (submenu: workspace sections when more than one is visible, the current project checked and disabled), divider, Delete.
- States: editing title (accent focus ring on the field), saving (optimistic, no spinner), refused title (red `ValidationLine` under the field, the card stays open), task gone while open (the card collapses and `ErrorCopy.taskGone` posts as a banner), done task (title struck, fields still editable), offline (edits queue, unchanged).

### 2.7 Empty, loading and error

| State | Spec |
|---|---|
| Empty (each view) | `ContentUnavailableView { Label(title, systemImage:) } description: { Text(body) } actions: { Button(MainWindowCopy.newTask) }`, the symbol in `Color.accentColor` hierarchical; the action focuses the add field (absent in Done). Copy in § 6. |
| Loading | Three redacted placeholder rows at the new row metrics (`MenuBarSkeleton` moved to `Todz/Shared/SkeletonRows.swift` and shared), replacing the `ProgressView` spinner. Static: nothing moves under Reduce Motion. |
| Error | `FailureView` and `ErrorBanner` unchanged in shape; text `.title3` / `.callout`, buttons regular size. |

### 2.8 Settings

Sizes are right: a system grouped `Form` at standard control sizes (render `settings-en-light.png`). No change.

## 3. Menu bar popover (400 pt wide, up to 600 pt)

```
╭──────────────────────────────────────────────────────╮
│  Acme ⌄                       ◔ 4 left      ↗    …   │  header 44 pt, buttons 28 pt
│                                                      │
│  ╭────────────────────────────────────────────────╮  │
│  │ +  Add a task                               ⌘N │  │  40 pt, .title3
│  ╰────────────────────────────────────────────────╯  │
│                                                      │
│  Up next                                             │  .callout semibold .secondary
│  ╭────────────────────────────────────────────────╮  │
│  │  ◯   Call the bank                             │  │  72 pt, .title2 semibold
│  │      ! Overdue · 26 November                   │  │
│  ╰────────────────────────────────────────────────╯  │
│   ◯  Review the sync conflict PR                     │  40 pt, .title3, no agent mark
│   ◯  Draft the launch post                     T-14  │  id on hover / focus
│   ◯  Book the photo shoot                            │
│      Launch · ↻ Weekly                               │
│   ✓  1 done today                                 ⌄  │  32 pt
╰──────────────────────────────────────────────────────╯
```

| Part | Spec (files) |
|---|---|
| Header (`MenuBarHeader`) | Height 44; switcher `.headline`; ring 26 pt; count `.title2` semibold; ↗ and … in 28 pt frames with § 1.8 icon states; sides `Spacing.large`. |
| Composer (`AddTaskField`) | § 2.3; the destination step and preview of § 2.4 open under it at the same width; keycap `⌘N` `.callout`. |
| Rows (`MenuBarRow`, `MenuBarRowMetaLine`) | Padding `Spacing.medium` × `Spacing.small`, min `RowHeight.popoverRow`; checkbox `.title3` in a `HitTarget.popover` frame; title `.title3`; meta `.callout`: overdue, project (non-Inbox), workspace (several shown), recurrence `↻`. **No agent mark (item 1):** `MenuBarAgentMark.swift` is deleted and `MenuBarRowMeta.agentName` removed with its spoken part. `RowHighlight`. |
| Up next (`MenuBarUpNext`) | Card `Radius.card`, padding `Spacing.medium`, checkbox `.title2` + `.imageScale(.large)` in 28 pt, title `.title2` semibold, 2 lines. |
| Done today (`MenuBarDoneToday`) | `RowHeight.strip`, `.callout`, `RowHighlight`. |
| Footer | None (ADR 0112); `Spacing.medium` bottom padding. |
| Offline strip | Capsule `RowHeight.strip`, `.callout`. |
| Empty (`MenuBarTodayBody`) | `ContentUnavailableView` with `sun.max` in the accent, the Today empty copy, no action (the composer is right above). |
| All done (`MenuBarAllDone`) | Card `Radius.card`, `checkmark.circle.fill` `.title` accent, title `.title3` semibold, body `MenuBarCopy.allDoneBody`. |
| Day closed / signed out / naming / choosing | Unchanged layout; text one step up (§ 1.5). |
| Loading | Shared `SkeletonRows` at popover metrics. |
| Error | `FailureView` as today. |

**The click model (item 8 "same in the popover", lane task-notes).**

| Option | Trade-offs |
|---|---|
| A. Click opens the window (today), double-click expands | Keeps menu-bar O2; every single click waits out the double-click interval, so the popover feels laggy. |
| **B. Click focuses, double-click or Return expands, ↗ or ⌘O opens the window (Recommended)** | The same grammar as the window (click selects, double-click opens in place); no delay. Amends menu-bar O2 in ADR 0135. |
| C. Click expands | Fastest; a stray click reflows the popover. |

Expanded in the popover: the row becomes a `Radius.card` card at the row's place; title `TextField` `.title3` semibold with the caret at the end; the meta line; the notes as a plain-text excerpt (`.callout`, 4 lines, tail); a 24 pt icon bar ⧉ ⊕ ➜ and a trailing `↗ Open in todz`. Return saves the title, Esc collapses (a second Esc closes the popover, as today).

## 4. The ribbon in the brand accent (item 4, ADR 0131)

ADR 0071 draws the glyph and the line as one template image, so macOS paints it the bar's monochrome colour. The label is a single `NSImage` (SwiftUI alpha and colour inside the label are dropped, ADR 0071 §1), so colour must be baked into a non-template image.

| Option | Trade-offs |
|---|---|
| **A. An accent pill: white glyph and line on an opaque `#2F5BFF` capsule (Recommended)** | Legible on any bar because it carries its own background: white on the accent is 5.2:1 (AA); the pill edge is 4.6:1 on a light bar and 3.2:1 on a dark one (graphic 3:1 passes). Tinted wallpapers and Reduce Transparency cannot touch an opaque fill. Reads like the system's own coloured status pills. Emoji in titles now draw in colour instead of silhouettes. |
| B. Accent glyph, line in the bar colour | Subtler; one image cannot be partly template, so the line's colour must guess the bar's appearance, which follows the wallpaper: wrong on tinted bars. |
| C. Accent text straight on the bar | Loudest; 3.2:1 on a dark bar fails AA for text, unknowable on tinted bars. |

Spec of A, in `Todz/MenuBar/MenuBarRibbonImage.swift`:
- `strip(content:isMotionReduced:)`: the drawing uses `.foregroundStyle(.white)` and `.fontWeight(.medium)`; `image.isTemplate = false`.
- `frame(strip:frame:displayScale:)`: before drawing the glyph and the text crop, fill `NSBezierPath(roundedRect:xRadius:yRadius:)` of width `textOrigin + revealedWidth + 2 × ribbonPillInset`, height `ribbonPillHeight` (18), radius half the height, vertically centred, in `NSColor(named: "AccentColor")`; offset the glyph and text by `ribbonPillInset`; `image.isTemplate = false`. The pill grows with the reveal, so the unfold reads as the pill opening.
- Increase Contrast (`accessibilityDisplayShouldIncreaseContrast`, observed as `MenuBarLabel` already does): the fill is the accent `blended(withFraction: increasedContrastDarkening, of: .black)` (about 7.2:1 with white, AAA) and the text weight `.semibold`; no hand-picked colour.
- Reduce Motion: unchanged (the pill appears at full width, holds, goes). The count at rest stays a template image, untouched by this.
- VoiceOver: unchanged (the label reads the ribbon line). The line already names no agent (item 1): pinned by a `RibbonContent` / `RibbonTask` test.

## 5. Widgets (every family that ships)

`TodayRingWidget` (small), `NextUpWidget` (small), `TodayListWidget` (medium, large). All: content margins stay the system's; checkboxes are `WidgetCheckbox` with glyph `.title3`, a `HitTarget.widget` frame and `.contentShape(Circle())`; `.widgetAccentable()` on everything in the accent so the vibrant desktop rendering keeps the hierarchy; agent attribution removed (§ 8, O10).

**Today ring (small, `TodayRing`).** Ring 72 / 8; the open count inside the ring, `.title2` semibold `.monospacedDigit()`, `todzCountTransition()`; caption `.callout` under it ("2 of 5 done"). Empty: the track only, caption `A clear day`. Prompt: `WidgetPrompt`, text `.callout`.

**Next up (small, `NextUpView`, `NextUpTask`).**

| Option | Trade-offs |
|---|---|
| A. Today's layout, sizes bumped | Familiar; a 28 pt checkbox beside the title leaves about 90 pt for it, so a title wraps into four short lines. |
| **B. Title first, a Done capsule at the bottom (Recommended)** | The title gets the full 138 pt width; the Done button is the biggest target on the desktop and says what it does. |

```
┌──────────────────────┐
│ ◫ Next up            │  .headline
│                      │
│ Call the bank about  │  .title3 semibold, 3 lines
│ the replacement card │
│ ! Overdue · 26 Nov   │  .callout, red word + glyph
│                      │
│ ( ◯ Done )   3 left  │  capsule 28 pt, .callout medium
└──────────────────────┘
```

The capsule is `Button(intent: ToggleTaskIntent(…))`, label `circle` + `MainWindowCopy.done`, `.fill.tertiary` capsule, glyph in the accent, `.accessibilityLabel(AccessibilityCopy.checkboxOpen(title:))`. A pending task shows `PendingMarker` in its place. The notes excerpt (item 5) is one `.callout` `.secondary` line, shown through `ViewThatFits` only when the title takes two lines or fewer. All done: `checkmark.circle.fill` `.title` accent, `WidgetCopy.allDone` `.title3` semibold, the done count `.callout`.

**Today list (medium 3 rows, large 7 rows; `TodayListView`, `WidgetTaskRow`, `WidgetHeader`).** Header: glyph, title `.headline`, `N left` `.callout`. Rows: min `widgetMediumRow` / `widgetLargeRow`; title `.title3`, 1 line; overdue `.callout` red; project tag (large) `.callout` `.secondary`, the grey block removed; dividers inset to the title (`.padding(.leading, HitTarget.widget + Spacing.small)`). Empty (`WidgetEmptyToday`): `sun.max` `.title2` accent, `A clear day` `.headline`, body `.callout`.

## 6. Copy (English; the String Catalog carries the ten locales)

| Key | Old | New |
|---|---|---|
| `MainWindowCopy.todayEmptyTitle` | Nothing due today | A clear day |
| `MainWindowCopy.todayEmptyBody` | Tasks due today or earlier show up here. | Add a task above, or ask an agent to plan your day. |
| `MainWindowCopy.inboxEmptyTitle` | Inbox is empty | Inbox zero |
| `MainWindowCopy.inboxEmptyBody` | Add a task with ⌘N. | Tasks from you and your agents land here first. |
| `MainWindowCopy.upcomingEmptyTitle` / `Body` | Nothing upcoming / Tasks with a future due date show up here. | Nothing scheduled / Give a task a due date and it shows up here. |
| `MainWindowCopy.doneEmptyBody` | Completed tasks show up here. | Check a task off and it lands here. |
| `MainWindowCopy.projectEmptyTitle` / `Body` | No open tasks / Add a task with ⌘N. | All clear / Press ⌘N to add the next task. |
| `MenuBarCopy.allDoneBody` (new; All done stops reusing `dayClosedBody`) | – | That's everything for today. Nice work. |
| `MainWindowCopy.addTo` | – | Add to |
| `MainWindowCopy.addTask` / `addTasks(count:)` | – | Add task / Add \(count) tasks (inflected) |
| `MainWindowCopy.moreLines(count:)` | – | and \(count) more |
| `MainWindowCopy.copyTask` / `copiedTask` / `duplicateTask` / `moveTo` / `editNotes` / `openInTodz` | – | Copy / Copied / Duplicate / Move to… / Edit / Open in todz |
| `InspectorCopy.notesPlaceholder` | – | Add notes. Markdown and Mermaid work. |
| `AccessibilityCopy.destination(workspace:project:)` | – | Add to \(workspace), \(project) |
| `AccessibilityCopy.dropToMove(project:)` | – | Move to \(project) |
| `AccessibilityCopy.repeats(rule:)` | – | Repeats \(rule) |

The recurrence rule names belong to lane task-add-flow's copy. `Done` (the card's close button, the widget capsule) reuses the existing `MainWindowCopy.done`; `New Task` reuses `MainWindowCopy.newTask`.

## 7. Accessibility

- **VoiceOver.** Rows keep one element with the title as label and the spoken value; the value adds `Repeats weekdays` and, in the popover and widgets, no longer says `via Claude Code`. The checkbox, every icon button and every chip has a label (the visible word, or the `AccessibilityCopy` key). The expanded card is a container labelled with the title; its actions also appear as `.accessibilityActions` on the collapsed row (Copy, Duplicate, Move to…), so nothing needs a drag or a double-click. The destination chip reads `Add to Acme, Website relaunch`, the confirm button `Add 3 tasks`. Copied posts an announcement. Empty states read title then body.
- **Keyboard.** Window: ⌘N add field → Return (adds, or opens the step) → ↑ ↓ destination → Return confirms → Esc edits → Esc clears. List: ↑ ↓ select, Space done, Return or double-click expands with the title editing, Esc collapses, ⌘C, ⌘D, ⇧⌘M Move to…, ⌘⌫ delete, Tab inside the card: title → chips → notes → actions. Popover: § 3's option B plus the existing ⌘↩, ⌘1–9, D/T/N in day close. Every hover-only element (the `T-n` id in the popover) also shows on focus.
- **Contrast.** Accent fills on white 5.2:1, on the dark material 3.2:1 (graphic, passes 3:1); white on the ribbon pill 5.2:1, 7.2:1 under Increase Contrast; `.primary` and `.secondary` text are the system's (secondary ≈ 4:1, the known system gap, nothing set in `.tertiary`); system red on light 3.4:1, carried by the word and the glyph. Re-measured from the after renders and corrected here.
- **Increase Contrast.** Rings +1 pt (existing), hover fills one step darker, the ribbon pill darkened and its text semibold.
- **Reduce Motion / Reduce Transparency.** § 1.9 and § 1.7: every effect goes through `todzMotion` / `todzAnimation`, so nothing reads the setting by hand.
- **RTL (Arabic).** Leading and trailing only; the path separator is `chevron.forward`, which mirrors; `repeat`, `folder` and the checkbox do not; insets are symmetric. Renders in `ar` for the window, the popover and the widgets.

## 8. Every choice, and the pick

| # | Choice | Pick |
|---|---|---|
| O1 | Where tokens live | B, `ComfortMetrics` in TodzKit |
| O2 | How type grows | A, one step up the text styles |
| O3 | Popover width: 360 (tighter, truncates more at 15 pt) / **400** / 440 (crowds a 13-inch screen beside other popovers) | 400 |
| O4 | Window list look | B, no separators, hover fills |
| O5 | Sidebar size | one step above the system setting |
| O6 | Popover click model | B, click focuses, double-click or Return expands |
| O7 | Destination step | A, inline strip |
| O8 | Ribbon accent | A, accent pill |
| O9 | Next up widget | B, title first, Done capsule |
| O10 | Agent attribution in widgets: keep (the window and widgets match) / **drop (glance surfaces never attribute; the window keeps it)** | drop, inside ADR 0130 |
| O11 | Empty states: text only (today) / **`ContentUnavailableView` with an accent symbol and one action** / custom illustrations (new assets, a second visual language) | `ContentUnavailableView` |
| N1–N5 | The notch popover (§ 11.6) | collapsed invisible; hover peeks, click or dwell expands; notch display only; no fallback pill; hidden in full screen |

## 9. Build map

| Lane | Files it touches most |
|---|---|
| ui-comfort | new `TodzKit/ComfortMetrics.swift`, `TodzKit/MenuBarLayout.swift`, `TodzKit/MotionMoment.swift` (`expand`), `TodzKit/MenuBarRowMeta.swift`; `Todz/Shared/RowHighlight.swift` (new), `SkeletonRows.swift` (moved), `TaskCheckbox.swift`, `AddTaskField.swift`, `FormMetrics.swift`; `Todz/MainWindow/TaskList/TaskRow*.swift`, `TaskRows.swift`, `TaskListBody.swift`, `TaskListHeader.swift`, `TaskSectionHeader.swift`, `TaskListView.swift`, `RefreshButton.swift`, `MainWindow.swift`; `Sidebar/SidebarView.swift`, `ProjectRow.swift`; `Todz/MenuBar/MenuBarRow.swift`, `MenuBarRowMetaLine.swift`, `MenuBarHeader.swift`, `MenuBarUpNext.swift`, `MenuBarDoneToday.swift`, `MenuBarAllDone.swift`, `MenuBarTodayBody.swift`, `MenuBarToday.swift`, `MenuBarMetrics.swift`, `MenuBarRibbonImage.swift`, `MenuBarAgentMark.swift` (deleted); `TodzWidgets/Views/*`; `Copy/MainWindowCopy.swift`, `MenuBarCopy.swift`, `WidgetCopy.swift`, `Localizable.xcstrings`; `TodzApp.swift`. |
| task-notes | the expanded card, the notes renderer, Copy / Duplicate, the popover expansion, on the tokens above. |
| task-add-flow | `AddTaskConfirmStrip`, Move to…, the drop target, the recurrence chip and the `↻` part of the subline, on the tokens above. |

ui-comfort merges first so the other lanes build on `ComfortMetrics` and `RowHighlight`; until then they use the values in this document.

Tests (red first): `ComfortMetricsTests` (window targets ≥ 28, popover ≥ 24, every row height ≥ its surface's target, radii ordered row < card < panel); `MenuBarRowMetaTests` (an agent-created task yields no agent part, spoken or shown); `SidebarRowSizeTests` (the step-up table); `MotionMomentTests` (`expand` → `.reveal`, crossfade under Reduce Motion, ≤ 350 ms); ribbon: `MenuBarLayout` pill geometry, `MenuBarRibbonImage.frame` returns a non-template image whose centre pixel of the pill is the accent and whose text pixels are white, darker under Increase Contrast; `RibbonContent` holds no client name. Renders through the offscreen in-process renderer, before and after, light and dark, `en` and `ar`: the window (list, empty, expanded), the popover (today, empty, all done), each widget family, and three ribbon frames on light and dark backgrounds. Check in the after render that the composer's leading cap is no longer clipped (it reads cut in `notes/mac-renders/popover-pt-BR-dark.png` and `window-pt-BR-light.png`).

## 10. Owner decisions

The owner approved v1.3 in advance and asked the loop to decide (brief, 2026-12-01). The loop's calls, each reversible: O1 B, O2 A, O3 400, O4 B, O5 one step up, O6 B, O7 A, O8 A, O9 B, O10 drop, O11 `ContentUnavailableView`; the empty-state copy of § 6; the new tokens of § 1 and the constants of § 1.10. ADR 0129 records the system, 0130 the attribution rule (popover, ribbon and widgets), 0131 the ribbon pill. Item 13 (2026-12-01, later): N1 A, N2 B, N3 A, N4 A, N5 A, the tokens and copy of § 11; ADR 0140 records the notch panel and its absence without a notch.

## 11. Notch popover (optional, item 13)

The owner: "popover num notch-ui bem sexy (e opcional) nao atrapalha". An opt-in Settings switch, off by default, adds a second way into the same popover content: a black shape that grows out of the MacBook notch. It sits beside the menu bar extra and never replaces it. It also solves a real gap: on a crowded notched bar, macOS hides status items behind the notch, todz's included, and the notch is always there. Built by lane `notch-popover` after this document lands.

### 11.1 States

**Collapsed.** The panel covers exactly the hardware notch, black on black: invisible. No count, no dot, no hairline.

```
──────────────────────┐█████████████████┌────────────────────────
 Safari File Edit     │     (notch)     │          ◫ 4   ⌁   10:42
──────────────────────┘                 └────────────────────────
```

**Peek** (the pointer rests on the notch for the intent delay). The shape widens into the bar on both sides and drops one line. Nothing takes focus.

```
───────────────────╮███████████████████████╭─────────────────────
 Safari File Edit  │ ◔ 4      (notch)    ↗ │         ◫ 4   10:42
───────────────────╯ ╲  Next: Call the bank ╱ ───────────────────
                      ╰────────────────────╯
```

**Expanded** (a click on the notch or the peek, or the pointer staying on the peek for the dwell). The shape springs down into the popover content of § 3; the header splits across the two ears beside the camera.

```
            ╮████████████████████████████████████████████╭
            │ Acme ⌄  ◔ 4 left    (notch)         ↗   …  │  ears: notch height
            │ ╭────────────────────────────────────────╮ │
            │ │ +  Add a task                       ⌘N │ │  composer, § 2.3 / § 2.4
            │ ╰────────────────────────────────────────╯ │
            │ Up next                                    │
            │ ╭────────────────────────────────────────╮ │
            │ │ ◯  Call the bank                       │ │
            │ │    ! Overdue · 26 November             │ │
            │ ╰────────────────────────────────────────╯ │
            │  ◯  Review the sync conflict PR            │  no agent mark (item 1)
            │  ◯  Draft the launch post                  │
            │  ✓  1 done today                        ⌄  │
             ╲                                          ╱
              ╰────────────────────────────────────────╯
```

| State | Enters on | Leaves on |
|---|---|---|
| Collapsed | launch with the switch on; any close | pointer on the notch for `hoverIntentDelay` → Peek; click on the notch → Expanded |
| Peek | the intent delay | click → Expanded; pointer still on the peek for `peekDwell` → Expanded; pointer out for `exitGrace` → Collapsed |
| Expanded (not key) | the dwell | pointer out for `exitGrace` → Collapsed; click inside → Expanded (key); Esc does nothing (no focus) |
| Expanded (key) | any click inside | Esc → Collapsed and the app the owner was in keeps focus; click outside → Collapsed; pointer out does **not** close while the composer has text or the destination step is open, so a pasted list is never lost |

It never opens by itself: the ribbon, the morning glance, Close the day and agent changes keep the menu bar extra and never touch the notch. The menu bar popover and the notch never show together: opening one closes the other.

### 11.2 Tokens (`NotchMetrics`, TodzKit, pure and unit-tested)

| Token | Value |
|---|---|
| Notch rect | from the screen: height `safeAreaInsets.top`, width `frame.width − auxiliaryTopLeftArea.width − auxiliaryTopRightArea.width`, centred |
| Collapsed size, ear radius, bottom radius | the notch rect, 6, 8 |
| Peek size, ear radius, bottom radius | notch width + 2 × 80, notch height + 32; 8; 16 |
| Expanded size, ear radius, bottom radius | width 440 (the 400 pt popover + 2 × `expandedSideInset` 20, which clears the convex bottom corners), height notch height + content up to `min(560, 0.6 × visibleFrame.height)`; 12; 28 |
| Fill | `Color.black` (matches the hardware); content forced to `.environment(\.colorScheme, .dark)` |
| Shadow | expanded only: black at 0.35, radius 24, y 8 |
| Increase Contrast | a 1 pt stroke of white at 0.25 around peek and expanded |
| `hoverIntentDelay`, `peekDwell`, `exitGrace` | 250 ms, 400 ms, 300 ms |
| Motion | new `MotionMoment`s: `notchPeek` → `.settle`, `notchOpen` → `.reveal` (340 ms spring), `notchClose` → `.snap`; content fades in with `.crossfade` after the shape. Reduce Motion: no spring or size animation, a 150 ms crossfade between the three sizes (ADR 0114's rule). |

The shape is a `NotchShape: Shape` with animatable `earRadius` and `bottomRadius` (`animatableData` as an `AnimatablePair`): the top edge is flush with the screen, the two top corners are concave quarter circles of `earRadius` flaring out into the bar, the bottom corners convex of `bottomRadius`.

### 11.3 The panel (AppKit)

- `NotchPanel: NSPanel`, style `[.borderless, .nonactivatingPanel]`, `isOpaque = false`, `backgroundColor = .clear`, `hasShadow = false` (the shape draws its own), `level` = `.mainMenu` + 3 (a named constant), `collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]` (no `.fullScreenAuxiliary`, so it is absent from full-screen spaces), placed at `screen.frame` top (not `visibleFrame`), sized to the expanded frame with `ignoresMouseEvents` true outside the current shape.
- Focus: `canBecomeKey` returns true only after a click inside (`acceptsFirstMouse` true, so the first click acts); hover never calls `makeKey`, never activates the app. A click makes the panel key without activating todz (`.nonactivatingPanel`), so the composer takes typing and Esc returns the owner to the app they were in.
- Hover: one `NSTrackingArea` (`.mouseEnteredAndExited`, `.activeAlways`) on the current shape's rect, updated per state; a global `NSEvent` monitor for left mouse down closes it on a click outside.
- Screens: observe `NSApplication.didChangeScreenParametersNotification`; recompute the notch rect; tear down when no notch screen is attached (lid closed on a desk display).
- Content: the same `MenuBarToday` tree, with its environment. `MenuBarHeader` gets a split layout for the ears (`MenuBarHeader(…, notchWidth:)`, nil in the menu bar). The views read a presenter protocol for `close()` and `openMainWindow(_:)` so `MenuBarPanel` and `NotchPanel` both serve them.

### 11.4 Actions and content

Same as § 3: check off (Space or the checkbox), add with the destination step and the multi-line preview, double-click to expand in place, ⌘C / ⌘D / Move to…, ⌘1–9 workspaces. One click back to the real window: `↗` in the right ear (⌘O), and `Open in todz` in an expanded row. No agent attribution (item 1, ADR 0130). No per-event pulses or agent activity in v1.3: the notch shows Today, not a feed.

### 11.5 Settings, copy, accessibility

In General, after "Show pending count in the menu bar":

| Key | String |
|---|---|
| `SettingsCopy.notchPopover` | Notch popover |
| `SettingsCopy.notchPopoverDetail` | Rest the pointer on the notch to peek at Today. Click it to add or check off tasks. |
| `SettingsCopy.notchPopoverUnavailable` | None of this Mac's displays has a notch. (the switch is disabled; shown instead of the detail) |
| `AccessibilityCopy.notchPopover` | todz, Today (the panel's label) |

Off by default (`NotchPreference.registerDefaults`, the pattern of `RibbonPreference`). VoiceOver and Full Keyboard Access users reach the same content through the menu bar extra; the notch panel is labelled and its content is the popover's, element for element. Contrast on black: `.primary` 21:1, `.secondary` about 7:1, the accent 4.1:1 (graphic, passes 3:1), red passes. RTL: the ears swap through leading and trailing; the notch stays centred.

### 11.6 Options

| # | Choice | Options | Pick |
|---|---|---|---|
| N1 | Collapsed look | **A. Invisible, exactly the notch (Recommended):** nothing in front of work, the owner's "não atrapalha" / B. a 2 pt accent hairline under the notch: discoverable, but a permanent mark in the bar / C. the count in an ear: duplicates the menu bar count and takes bar width from menus | A |
| N2 | What hover does | A. Expand after 300 ms: the owner's words literally; a pointer crossing to a centred menu opens a 600 pt panel over the work / **B. Peek after 250 ms, expand on click or after 400 ms more (Recommended):** hover still opens it, but a passing pointer only ever sees one line / C. Click only: never in the way; loses the hover the owner asked for | B |
| N3 | Which display | **A. The display that has the notch, only (Recommended):** the only place the shape makes sense / B. the display under the pointer, with a fallback elsewhere / C. every display | A |
| N4 | No notch (Mac mini, iMac, a closed lid on an external display) | **A. Nothing; the menu bar extra serves (Recommended):** a fake notch on a flat bar covers long app menus and the bar's centre, and reads as a mimic / B. a top-centre pill behind a second switch: works everywhere; covers menus on narrow displays, and a second look to test. Revisit in v1.4 if asked. | A |
| N5 | Full-screen spaces | **A. Hidden (Recommended):** full screen is where the owner focuses (video, a talk, a single app), and the menu bar hides there too / B. shown: reachable everywhere, in front of the very work full screen protects | A |

### 11.7 Tests and renders (lane `notch-popover`)

Red first in TodzKit: `NotchMetricsTests` (notch rect from a fake screen's frame, safe-area top and auxiliary areas; nil without a notch; peek and expanded frames centred and flush with the top edge; expanded height capped); `NotchPresenceTests` (the § 11.1 table as a pure state machine over pointer, timer, click, Esc and outside-click events: no transition without a pointer or key event, no close on exit while the composer holds text, Esc only when key); `NotchPreferenceTests` (off by default); `MotionMomentTests` (the three moments, crossfade under Reduce Motion, ≤ 350 ms). Offscreen renders of `NotchShape` hosting the popover content in its three states on a black-topped background, `en` and `ar`; never the live panel on the owner's screen.
