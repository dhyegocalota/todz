# 0135. A double-click opens a task in place with its title in edit mode

- Status: Accepted (the loop's call)
- Date: 2026-12-01
- Deciders: Claude (the build loop's call, under the owner's v1.3 list of 2026-12-01: "tenho que poder clicar duas vezes na task pra expandir e ver tudo" and "quando eu clicar duas vezes na task, tem que entrar em modo edição de título")
- Inspired by: [task-notes spec](../features/task-notes/spec.md), [0134](0134-notes-render-as-github-markdown-in-a-locked-down-web-view-with-bundled-highlighting-and-mermaid.md), the ui-comfort design (§ 2.6 and § 3, option B of the popover's click model)
- Amends: the menu-bar redesign's click model O2, where a click on a popover row opened the main window

The loop's call: the owner's two wishes are one gesture. In the window, the list's primary action (a double-click or Return on the selected row) opens that row in place as a card: its title becomes a text field in edit mode with the caret at the end, and the card shows the project, the due date, when it was added, the task's id, the rendered notes, and Copy and Duplicate. Return saves the title and keeps the card open; Esc collapses it and drops an unsaved title; selecting another row collapses it; the card never shows the selection highlight behind it, and it opens and closes on the `expand` motion moment (reveal, a crossfade under Reduce Motion). The inspector still edits the title when clicked. In the popover a click now focuses a row, a double-click or Return opens it in place, and ↗ Open in todz (the button, the context menu and an accessibility action) or ⌘O opens the window on that task, so no click waits out the double-click interval. The open popover task shows its meta line and a four-line plain excerpt of the notes rather than the rendered page, which stays in the window. `TaskExpansion` in TodzKit holds the state and its events, so the rules are tested without a view; Space, ⌘↩, ⌘⌥↑, ⌘⌥↓, ⌘⌫ and ⌘D act only while the list or a row has the keyboard, never while a text field inside it does.

| Option for the popover click | Pros | Cons | Why not |
|---|---|---|---|
| Click focuses, double-click or Return opens in place, ↗ or ⌘O opens the window (chosen) | the window's grammar; no delay | a click no longer opens the window | — |
| Click opens the window, double-click opens in place | keeps O2 | every click waits out the double-click interval | the popover feels laggy |
| Click opens in place | fastest | a stray click reflows the popover | too jumpy |
