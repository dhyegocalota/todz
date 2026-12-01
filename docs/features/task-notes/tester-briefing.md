# Tester briefing: Rich notes, a task that opens in place, and Copy and Duplicate

Written by the lead and the two developer sub-agents when the build ended. Nobody here declares the feature works.

## What changed

- `TodzKit/Package.swift` — swift-cmark 0.8.0 (exact) for `cmark-gfm` and its extensions.
- `NoteParser`, `NoteHTML`, `NotePage`, `NoteAsset` — Markdown to safe HTML, wrapped in a page under the ADR 0134 policy; scripts only when the note has code or a Mermaid block.
- `NoteExcerpt`, `NoteExcerptCollector` — the plain one-line excerpt, Mermaid as a `.diagram` part, 160 characters at most.
- `TaskExpansion`, `TaskMarkdown`, `AppModel+Duplicate`, `MenuBarFocus.openTitle` and `focusedTask`, `WidgetSnapshotTask.notesExcerpt`.
- `apps/macos/Todz/Notes/` — `NoteView`, `NoteWebView` (scroll passes through), `NotePageCoordinator` (navigation and height), `NoteSchemeHandler`, `NoteAssets/` (vendored highlight.js 11.12.0, Mermaid 12.3.0, licences, `note.css`, `note.js`).
- `NotesEditor` — rendered notes with Edit Notes; while editing, a live preview 300 ms after the last keystroke. `NotesPreview` deleted.
- Window: `OpenableTaskRow`, `ExpandedTaskRow`, `TaskRows` (primary action opens in place, Esc collapses, ⌘C via `onCopyCommand`, ⌘D, context menu items, key handlers ignore keys while a field inside the list has focus), `TaskMenuItems`, generic `TitleField`, `FieldCaret`, `TaskActionButtons`, `CopyButton` moved to Shared.
- Popover: `MenuBarRow` (excerpt line, double-click opens, ⌘C, ⌘D, context menu), `MenuBarExpandedRow`, `MenuBarPopover` collapses on hide.
- Widgets: `WidgetTaskRow` excerpt after the title, `NextUpTask` excerpt under the title.
- After the first tester run (e392e760, f21e5204, 6690bfa8): the ui-comfort system: the window's open task is a card that never shows the selection highlight, it opens on the new `expand` motion moment, notes render at 15 pt, one 28 pt `TaskActionButtonStyle` for Copy, Duplicate, Edit and Open in todz; the popover's click focuses a row, double-click or Return opens it in place (meta line, four-line excerpt, actions), ↗ or ⌘O opens the window; Copy writes plain text and `net.daringfireball.markdown`; footnote jumps stay within the page.
- Copy: five keys in ten languages. `.prettierignore` and `.gitleaks.toml` skip the two minified files by exact path; `notes-assets.test.ts` pins their bytes.

## How to run

```bash
swift test --package-path apps/macos/TodzKit
pnpm --filter @todz/repository-shape exec vitest run src/notes-assets.test.ts src/mac-catalog.test.ts
scripts/verify-macos.sh CODE_SIGNING_ALLOWED=NO
```

Never launch the app, never open the popover, never touch `/Applications`. Visual proof comes from the offscreen in-process renderer in the lead's scratchpad (`render/` for the window, inspector and popover, `render-before/` built from `origin/main`, `WidgetRender` for the widgets); its images are in the PR body.

## Red today, green after

| Test | Red before the change because | Green after because |
|------|--------------------------------|---------------------|
| `TaskExpansionTests` (ae491d04) | `Expectation failed: expansion.openTask == first`: the stub `apply` did nothing | `TaskExpansion` (81d19920) |
| `TaskMarkdownTests` (a8135b64) | `Fatal error: TaskMarkdown is not implemented` | c4951128 |
| `AppModelTests+Duplicate` (c6fae37c) | `Fatal error: duplicate is not implemented` | 32a9077d |
| `NoteHTMLTests`, `NotePageTests` (3363166e) | `Fatal error: NoteHTML is not implemented` / `NotePage is not implemented` | 738be46b |
| `NoteExcerptTests` (102c3c92) | `Fatal error: NoteExcerpt is not implemented` | 97263c6d |
| `notes-assets.test.ts` (b9bf6c52) | `ENOENT … NoteAssets/highlight.min.js` | c74e3b33 |
| `WidgetSnapshotTests` excerpt (dedff52c) | `Expectation failed: snapshot.open.map(\.notesExcerpt) == [notesExcerpt]`; the older-snapshot decode case is a pin | d635123d |
| `MenuBarFocusTests` (9cf146c9) | `Fatal error: focusedTask is not implemented`; the navigation case is a pin | 7ac69d30 |

## Hypotheses to attack

1. Hypothesis: no note can run a script of its own. Break it by: raw `<script>`, `<img onerror>`, `<svg onload>`, `javascript:` and `data:text/html` links, a Mermaid label with `<img src=x onerror=…>` and a `click` directive, through `NoteHTML.body` and the page's policy.
2. Hypothesis: a clicked link never navigates the view and opens only `http`/`https` in the browser. Break it by: reading `NotePageCoordinator.webView(_:decidePolicyFor:)` against `target=_blank`, a reload, a frame navigation.
3. Hypothesis: the scheme handler serves only the four named assets. Break it by: `todz-note:///../Info.plist`, `todz-note:///mermaid-LICENSE.txt`, an unknown name.
4. Hypothesis: Space, ⌫ and ⌘D typed into the open title or the notes editor never act on the list. Break it by: reading the focus guards in `TaskRows` and the popover row's collapsed-only handlers.
5. Hypothesis: ⌘C in the add field or a title copies text, not the task. Break it by: reading where `onCopyCommand` sits and when it returns nothing.
6. Hypothesis: the excerpt never shows Markdown syntax or HTML. Break it by: links with titles, nested emphasis, HTML entities, footnotes, a heading made of `#` only.
7. Hypothesis: an older widget snapshot without `notes_excerpt` still decodes.

## Known gaps

- The web view's runtime behaviour (policy enforcement, link interception, height, scroll pass-through) is proven by offscreen renders and reading, not by an automated test.
- The caret-at-end and key routing were not exercised on screen: the app is never launched.
- In the offscreen popover render the open note overflows the scroll clip, because the composite draws each web view's snapshot unclipped; the real popover clips it.
- The popover's single click waits for the double-click interval before opening the window.
