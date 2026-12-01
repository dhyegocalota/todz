# Rich notes, a task that opens in place, and Copy and Duplicate

**Status:** Shipped 2026-12-01
**Tier:** 🟡
**Owner approval:** approved 2026-12-01 as items 5, 6 and 8 of the v1.3 list the owner approved on 2026-12-01 (loop PROMPT.md, v1.3 NOW): "cria cron, e só para com tudo pronto; tudo aprovado, me surpreenda. não quero aprovar nada, go."
**ADRs:** [0134](../../adr/0134-notes-render-as-github-markdown-in-a-locked-down-web-view-with-bundled-highlighting-and-mermaid.md), [0135](../../adr/0135-a-double-click-opens-a-task-in-place-with-its-title-in-edit-mode.md), [0136](../../adr/0136-copy-puts-a-task-on-the-clipboard-as-markdown-and-duplicate-adds-a-copy-through-the-add-path.md)
**Not changing:** the notes' wire format and length limit (`TaskLimits.notesMaxLength`), the server and the MCP tools, the add field, Move to…, recurrence (lanes `task-add-flow` and `task-recurrence`), the row's layout tokens (lane `ui-comfort`)

## Problem

The owner's words: "o notes tem que aceitar markdown e inclusive mermaid diagrams renderizados pra ficar bem rich; daí tenho que poder clicar duas vezes na task pra expandir e ver tudo", "quando eu clicar duas vezes na task, tem que entrar em modo edição de título" and "também quero poder ter botão de copiar uma task".

Notes are written mostly by agents, in GitHub-flavoured Markdown, often with a checklist, a code block or a Mermaid diagram. The inspector renders inline Markdown only (`AttributedString` with `inlineOnlyPreservingWhitespace`): headings, lists, tables, code blocks and diagrams show as raw text. The popover and the widgets show no notes at all. A task can be read in full only in the inspector, a double-click on a row only moves the focus to the inspector's title, and nothing copies a task to hand it to an agent.

## Goals

- Notes render full GitHub-flavoured Markdown: headings, emphasis, lists, task checkboxes, fenced code with syntax highlighting, tables, links, images by URL, strikethrough, autolinks, and Mermaid diagrams drawn as diagrams. Rendering is offline: the parser, the highlighter and Mermaid ship inside the app, pinned by version and checksum.
- Notes are untrusted. Raw HTML is dropped, `javascript:` and other unsafe links are emptied, the page runs only the app's own scripts under a strict Content Security Policy, loads no remote script, style, font or frame, keeps no cookies, never navigates, and opens a clicked link in the default browser when its scheme is openable (`NoteLink`). Images by `https` URL load, with no referrer and no cookies.
- The rendered notes follow light and dark appearance and the system accent colour, and re-render when either changes.
- Editing stays plain text: the notes editor shows a live preview under the text while the owner types.
- The popover rows and every widget that lists tasks show a one-line plain-text excerpt of the notes: Markdown syntax stripped, a Mermaid block shown as the word "Diagram" in the app's language.
- A double-click (or Return) on a row in the main window opens the task in place as a card with the rendered notes and every field; the title is in edit mode with the caret at the end. Return saves the title and leaves the task open; Esc collapses it and drops an unsaved title. A single click still selects; arrows, Space, ⌘↩ and ⌘⌫ keep working. In the popover a click focuses a row, a double-click or Return opens it in place with its meta line and a four-line excerpt, and ↗ Open in todz or ⌘O opens the window (ADR 0135, the ui-comfort design § 3 option B).
- The open task follows the ui-comfort system: the card surface, the `expand` motion moment, rendered notes at 15 pt with 4 pt of extra line spacing, and one 28 pt action style for Copy, Duplicate, Edit and Open in todz in the window and the popover.
- **Copy as Markdown** puts the task on the clipboard: title as a heading, the task's id, project and due date as a list, then the notes. It is in the open task, the row's context menu (window and popover) and the Task menu, and ⌘C on a selected row copies it. ⌘C in a text field still copies its text.
- **Duplicate** (⌘D on a selected row, the context menu, the Task menu and the open task) adds a copy of the task, with its title, notes and due date, to the same project through the existing add path, and selects the copy once it is saved.

## Non-goals

- Rich text editing (WYSIWYG) and toggling a checkbox from the rendered notes: the rendered checkboxes are read-only.
- Rendering notes inside a widget or the popover: widgets cannot host a web view, and the popover shows an excerpt, with ↗ Open in todz for the rendered page.
- Images from `http`, `file` or app-local URLs.
- Copying several tasks at once, and copying in any other format.
- Duplicating the done state, history or creator of a task: the copy is a new open task by the owner.

## Design

### Data flow

1. Markdown to HTML happens in Swift: `NoteHTML.body(markdown:)` in TodzKit runs `cmark-gfm` (swift-cmark 0.8.0) with the table, strikethrough, autolink, tasklist and tagfilter extensions and footnotes, in its safe mode. `NotePage.html(markdown:)` wraps the body in a document whose first element is the CSP meta tag, then the stylesheet, then the scripts the body needs (`highlight.min.js` when it has a code block, `mermaid.min.js` when it has a Mermaid block, `note.js` always).
2. `NoteView` (app) hosts one `WKWebView` per shown note with a non-persistent data store, a `todz-note:` scheme handler that serves only the bundled assets by name, a navigation delegate that allows only the page's own load and hands every link to `NSWorkspace` after `NoteLink.isOpenable`, and one script message, the page height, which sizes the view. Scrolling passes through to the list or inspector around it.
3. `note.js` highlights code blocks, turns `language-mermaid` blocks into diagrams with `securityLevel: 'strict'` and the light or dark theme, reports the height on every resize, and re-renders the diagrams when the appearance changes.
4. `NoteExcerpt.of(markdown:)` walks the same cmark tree and keeps text: headings, paragraphs, list items, table cells, image alt text and code; a Mermaid block becomes a `.diagram` part; raw HTML is dropped; footnote markers are dropped; whitespace collapses; its text stops at 160 characters, a diagram word not counted. The widget snapshot carries the excerpt, so the extension never parses Markdown; views turn `.diagram` into the localized word.
5. `TaskExpansion` (TodzKit) is the open-in-place state: which task is open and whether its title is being edited, driven by events (opened, title submitted, escaped, selection changed). `MainWindowState` holds the window's; the popover holds its own.
6. `TaskMarkdown.of(task:)` builds the clipboard text; `AppModel.duplicate(task:)` builds a `TaskDraft` from the board task and enqueues `.add` like the add field does.

### Interfaces

- TodzKit: `NoteHTML`, `NotePage`, `NoteAsset`, `NoteExcerpt`, `NoteExcerptPart`, `TaskExpansion`, `TaskMarkdown`, `AppModel.duplicate(task:)`, `WidgetSnapshotTask.notesExcerpt`, the `expand` motion moment.
- TodzKit also: `MenuBarFocus.openTitle(_:)` and `focusedTask`.
- App: `NoteView`, `NoteWebView`, `NotePageCoordinator`, `NoteSchemeHandler`, the `NoteAssets` folder (vendored `highlight.min.js` 11.12.0 and `mermaid.min.js` 12.3.0 with their licences, `note.css`, `note.js`), `OpenableTaskRow`, `ExpandedTaskRow`, `MenuBarExpandedRow`, `TaskActionButtons`, `FieldCaret`, a generic `TitleField`, `CopyButton` moved to Shared, Task menu and context menu items.
- Copy: "Diagram", "Copy as Markdown", "Duplicate", "Edit", "Preview", "Open in todz", "Add notes. Markdown and Mermaid work." in all ten languages.

### Failure handling

| Failure | What happens |
|---------|--------------|
| The notes fail to parse | cmark never fails on text; invalid UTF-8 is replaced (`CMARK_OPT_VALIDATE_UTF8`). |
| A Mermaid block is invalid | Mermaid's own error drawing replaces that block; the rest of the note renders. |
| A script, style, frame or fetch the page did not ship | The CSP blocks it; nothing loads. |
| A link to `javascript:`, `file:` or `data:` | cmark empties it; the delegate would refuse it anyway. |
| An image URL is unreachable | The image shows its broken state; the note renders. |
| The web process crashes | `webViewWebContentProcessDidTerminate` reloads the page once per page, so a note that crashes it every time stays blank instead of looping. |
| A duplicate fails to send | The outbox retries it like any add; a rule issue (title too long) shows like the add field's. |
| ⌘C or ⌘D while a text field has focus | The field gets the command; the list's handlers run only while the list has focus. |

## Open questions → answers

| Question | Options | Owner's answer | Date |
|----------|---------|----------------|------|
| Renderer | one web view for everything; native Markdown plus a web view for diagrams; JavaScript Markdown parser | The loop's call: Swift cmark-gfm to HTML, one locked-down web view with bundled highlight.js and Mermaid (ADR 0134) | 2026-12-01 |
| Remote images | load; click to load; never | The loop's call: load `https` images with no referrer and no cookies (ADR 0134) | 2026-12-01 |
| What Return does on a row | open in place; focus the inspector title as before | The loop's call: Return is the list's primary action, the same as a double-click, so it opens in place (ADR 0135) | 2026-12-01 |
| What a click does in the popover | open the window; focus the row; open in place | The loop's call with the ui-comfort design: a click focuses, double-click or Return opens in place, ↗ or ⌘O opens the window (ADR 0135) | 2026-12-01 |
| The clipboard format's labels | the app's language; English | The loop's call: English labels and an ISO date, because the reader is an agent (ADR 0136) | 2026-12-01 |

## Test strategy summary

Swift Testing in TodzKit for every rule: HTML generation and its safety (raw HTML dropped, unsafe links emptied, the CSP first, scripts only when needed), the excerpt, the clipboard Markdown, the expansion state machine, the duplicate through the outbox and the widget snapshot's excerpt. A repository-shape test pins the vendored files' SHA-256. The app build runs in `scripts/verify-macos.sh`. Visual proof through the offscreen in-process renderer: a row before and after, the open task with a rich note, the popover excerpt and a widget excerpt, light and dark.
