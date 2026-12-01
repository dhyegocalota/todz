# Plan: Rich notes, a task that opens in place, and Copy and Duplicate

**Spec:** spec.md
**Tier:** 🟡
**Seam:** `NotesEditor` and `NotesPreview` in the inspector, the list's `contextMenu(forSelectionType:primaryAction:)` in `TaskRows`, `MenuBarRow`, `WidgetSnapshotTask`, the Task menu, and the outbox's `.add`
**Assumptions (decided, owner can override):**
- swift-cmark is pinned by revision `924936d0` (its tag 0.8.0, the tag of the Swift 6.4 toolchain releases), since `Package.resolved` stays untracked.
- Mermaid 12.3.0 (published 2026-11-03) and `@highlightjs/cdn-assets` 11.12.0 (2026-08-12) are vendored from their npm tarballs; the npm `integrity` of each tarball matched the registry before extraction.
- The vendored files live in `apps/macos/Todz/Notes/NoteAssets/`, so only the app carries them, not the widget extension.

## File map

| Group | Paths owned | Developer sub-agent |
|-------|-------------|---------------------|
| G1 renderer | `apps/macos/TodzKit/Package.swift`, `TodzKit/Sources/TodzKit/Note*.swift`, their tests, `apps/macos/Todz/Notes/`, `Inspector/NotesEditor.swift`, `Inspector/NotesPreview.swift`, `tools/repository-shape/src/notes-assets.test.ts`, `.prettierignore`, `.gitleaks.toml` | lead |
| G2 task logic | `TodzKit/Sources/TodzKit/TaskExpansion.swift`, `TaskMarkdown.swift`, `AppModel+Duplicate.swift`, their tests | `developer-1` |
| G3 surfaces | `TaskList/OpenableTaskRow.swift`, `TaskList/ExpandedTaskRow.swift`, `TaskList/TaskRows.swift`, `Inspector/TitleField.swift`, `MainWindowState.swift`, `MainWindowFocus.swift`, `TaskMenuItems.swift`, `Shared/TaskActionButtons.swift`, `Shared/CopyButton.swift`, `Shared/FieldCaret.swift`, `MenuBar/MenuBarRow.swift`, `MenuBar/MenuBarExpandedRow.swift`, `MenuBar/MenuBarPopover.swift`, `MenuBarNavigation.swift` | lead |
| G4 widgets and copy | `WidgetSnapshotTask.swift`, `TodzWidgets/Views/WidgetTaskRow.swift`, `TodzWidgets/Views/NextUpTask.swift`, `Copy/Localizable.xcstrings` | `developer-2` |

## Sequencing

G1 and G2 run in parallel: they share no file. G3 waits for both, because it calls `NoteView`, `NoteExcerpt`, `TaskExpansion`, `TaskMarkdown` and `duplicate`. The String Catalog is edited once, at the end of G3, by one writer.

## Steps

### G1

- [x] **Step 1:** red: `NoteHTMLTests` (headings, task checkboxes, tables, fenced code with its language class, raw HTML dropped, `javascript:` emptied, `mermaid` kept as `language-mermaid`) and `NotePageTests` (CSP meta first, scripts only when needed, no remote URL); stubs throw `not implemented`.
- [x] **Step 2:** green: swift-cmark 0.8.0 in `Package.swift`; `NoteHTML`, `NotePage`, `NoteAsset`.
- [x] **Step 3:** red: `NoteExcerptTests` (syntax stripped, Mermaid as `.diagram`, raw HTML dropped, whitespace collapsed, 160-character bound, nil for blank notes).
- [x] **Step 4:** green: `NoteExcerpt` over the cmark tree.
- [x] **Step 5:** red: `notes-assets.test.ts` pins the SHA-256 of every vendored file and that the folder holds nothing else; then vendor the files, `.prettierignore` and the `.gitleaks.toml` path allowlist for the two minified files.
- [x] **Step 6:** `NoteView`, `NoteSchemeHandler`, `note.css`, `note.js`; `NotesEditor` renders through `NoteView` and shows a live preview while editing; `NotesPreview` deleted.

### G2

- [x] **Step 7:** red: `TaskExpansionTests`; green: `TaskExpansion`.
- [x] **Step 8:** red: `TaskMarkdownTests`; green: `TaskMarkdown`.
- [x] **Step 9:** red: `AppModelTests+Duplicate`; green: `AppModel.duplicate(task:)`.

### G3

- [x] **Step 10:** red: `WidgetSnapshotTests` for `notesExcerpt`; green: the field, decoded as absent from older snapshots.
- [x] **Step 11:** the window: `ExpandedTaskRow`, primary action opens in place, Esc and selection collapse, ⌘C through `onCopyCommand`, ⌘D, context menu and Task menu items.
- [x] **Step 12:** the popover: excerpt line, double-click opens `MenuBarExpandedRow`, ⌘C and ⌘D on a focused row, context menu items.
- [x] **Step 13:** the widgets: excerpt after the title in Today rows and under the title in Next Up.
- [x] **Step 14:** the copy in all ten languages; `mac-catalog.test.ts` green.
- [x] **Step 15:** offscreen renders before and after; `tester-briefing.md`.

## Failure modes

| Step | What breaks | How I notice (the concrete signal) | How I back out |
|------|-------------|------------------------------------|----------------|
| 2 | swift-cmark does not resolve on CI | `verify-macos.sh` fails at package resolution | pin the revision instead of the tag |
| 5 | gitleaks flags a minified vendor file | the `security` job or the `secrets` gate fails | allowlist by exact path; the checksum test pins the content |
| 6 | the page height never arrives, the note shows 0 points tall | the offscreen render shows no notes | fall back to measuring with `evaluateJavaScript` after `didFinish` |
| 6 | a web view swallows scroll in the list | wheel over a note does not scroll the list | forward `scrollWheel` to the next responder (done by design) |
| 11 | Space or ⌘D typed in the open title acts on the list | a title edit toggles done | every list key handler requires the list's focus |
| 12 | the popover single click feels slow | the window opens after the double-click interval | documented in ADR 0135 |

**Steps with no backout:** none; the change is app-only and ships with the next Mac release.

## Z. Prove and ship

- [x] **Tester briefing:** a developer wrote `tester-briefing.md`.
- [ ] **Tester run:** a fresh `tester` sub-agent executed `test-plan.md` and ticked every box with evidence.
- [ ] **Reviewer:** a fresh `reviewer` sub-agent returned a verdict; refutation of the three riskiest claims is recorded in `test-plan.md`.
- [ ] **/check-ui:** offscreen renders attached (no Playwright surface: the change is the Mac app).
- [ ] **/open-pr:** gates passed, learnings sweep stated, PR opened.
