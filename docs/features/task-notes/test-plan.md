# Test plan: Rich notes, a task that opens in place, and Copy and Duplicate

Every checkbox states the input and the exact expected outcome. A ticked box carries evidence after ` — evidence: ` (commit hash, log path, counts, screenshot path).

## The failing test first

- [x] `TaskExpansionTests` — red commit before `TaskExpansion` existed; expected failure: `Expectation failed: expansion.openTask == first` — evidence: ae491d04 checked out in a throwaway worktree, `--filter TaskExpansionTests`: 3 tests red with `expansion.openTask == first` (and `== second`), 2 pins green
- [x] `TaskMarkdownTests` — red commit; expected failure: `Fatal error: TaskMarkdown is not implemented` — evidence: a8135b64 throwaway worktree, `TaskMarkdown.swift:3: Fatal error: TaskMarkdown is not implemented`
- [x] `AppModelTests+Duplicate` — red commit; expected failure: `Fatal error: duplicate is not implemented` — evidence: c6fae37c throwaway worktree, `AppModel+Duplicate.swift:3: Fatal error: duplicate is not implemented`
- [x] `NoteHTMLTests` and `NotePageTests` — red commit; expected failure: `NoteHTML is not implemented` — evidence: 3363166e throwaway worktree, `NoteHTML.swift:3: Fatal error: NoteHTML is not implemented`
- [x] `NoteExcerptTests` — red commit; expected failure: `NoteExcerpt is not implemented` — evidence: 102c3c92 throwaway worktree, `NoteExcerpt.swift:12: Fatal error: NoteExcerpt is not implemented`
- [x] `notes-assets.test.ts` — red commit before the files were vendored; expected failure: `ENOENT` on the first vendored file — evidence: b9bf6c52 throwaway worktree, 6 failed, first `ENOENT … NoteAssets/highlight.min.js`
- [x] `WidgetSnapshotTests` excerpt cases — red commit; expected failure: the snapshot task has no excerpt — evidence: dedff52c throwaway worktree, `aTaskWithMarkdownNotesCarriesItsExcerpt` red on `snapshot.open.map(\.notesExcerpt) == [notesExcerpt]`, `settingTheStateKeepsTheExcerpt` red on `settled.notesExcerpt == notesExcerpt`
- [x] Confirmed each red commit fails for the right reason by checking it out in a throwaway worktree and running its suite — evidence: all eight commits of the briefing (also 9cf146c9 `MenuBarFocusTests`: `MenuBarNavigation.swift:8: Fatal error: focusedTask is not implemented`) reproduced the recorded text; worktree removed

## Unit

- [x] `NoteHTMLTests` — input: `# Plan`, `- [ ] a`, `- [x] b`, a two-column table, a `swift` fence; expected: `<h1>Plan</h1>`, `<input type="checkbox" disabled="" />`, `checked=""` on the second, `<table>` with `<th>`, `<code class="language-swift">` — evidence: NoteHTMLTests suite green at 250bc6fc; throwaway output also shows `<input type="checkbox" disabled="" />` and a `th`/`td` table
- [x] Edge: raw HTML — input: `<script>alert(1)</script>` and `<img src=x onerror=alert(1)>`; expected: neither tag nor attribute in the output, `<!-- raw HTML omitted -->` instead — evidence: NoteHTMLTests green; throwaway case at head: svg onload, iframe plus style give only the omitted-HTML comment; an img onerror in a table cell gives the comment inside the td
- [x] Edge: unsafe links — input: `[a](javascript:alert(1))`, `[b](file:///etc/hosts)`, `[c](vbscript:x)`; expected: `href=""` for each; `[d](https://todz.app)` keeps its `href` — evidence: NoteHTMLTests unsafeLinks (javascript, file, vbscript, data) green; throwaway case at head: JaVaScRiPt, leading space, numeric-entity javascript, autolink angle javascript and a reference-style javascript link all give href empty; an image with javascript src gives src empty
- [x] Edge: Mermaid — input: a `mermaid` fence with `A --> B`; expected: `<code class="language-mermaid">` with `A --&gt; B` — evidence: throwaway case at head: code class language-mermaid, A[img onerror] label stays escaped text, a click directive stays inert text
- [x] `NotePageTests` — input: a note with no code; expected: the first element of `<head>` after the charset is the CSP meta whose content is exactly ADR 0134's policy, a no-referrer meta, `note.css`, `note.js`, and neither `highlight.min.js` nor `mermaid.min.js` — evidence: NotePageTests suite green at 250bc6fc
- [x] `NotePageTests` — input: a note with a `swift` fence and a `mermaid` fence; expected: both scripts, highlight before Mermaid before `note.js` — evidence: NotePageTests suite green at 250bc6fc
- [x] `NotePageTests` — every `src` and `href` the page itself adds starts with `todz-note:` — evidence: NotePageTests suite green at 250bc6fc
- [x] `NoteExcerptTests` — input: `# Plan\n\nShip **today**.\n\n- [ ] Draft`; expected text `Plan Ship today. Draft` — evidence: NoteExcerptTests green (same shape with Review); popover render shows "Launch plan Ship the 0.3 bui…"
- [x] Edge: Mermaid only — input: a `mermaid` fence; expected parts `[.diagram]`, text with word "Diagram" → `Diagram` — evidence: NoteExcerptTests green; popover render row "Map the agent flow" shows Diagram
- [x] Edge: nil, empty and whitespace-only notes; expected: `nil` — evidence: NoteExcerptTests blankNotes green; throwaway case: a lone hash, hashes with spaces, a thematic break, an empty image, a backtick pair of spaces and an HTML comment all give nil
- [x] Edge: a 500-character paragraph; expected: text of 160 characters ending with `…` — evidence: throwaway case at head: 500 letters give count 160 ending with the ellipsis; 161 accented letters and a 200-emoji tail also give 160
- [x] Edge: raw HTML only — input: `<div>x</div>`; expected: `nil` — evidence: throwaway case at head: nil; `<div>x</div>` then `text` gives `text`
- [x] `TaskExpansionTests` — opened, re-opened, title submitted, escaped, selection of another task, of nil and of the open task, each with the exact `openTask` and `isEditingTitle` — evidence: TaskExpansionTests green at 250bc6fc
- [x] `TaskMarkdownTests` — with and without due date, notes and workspace name; Markdown in title and notes kept verbatim — evidence: TaskMarkdownTests green at 250bc6fc
- [x] `AppModelTests+Duplicate` — one `addTasks` call carrying the original's title, notes and due date into the same project; the copy selected after the flush; a missing task sends nothing; an outbox title edit is the title copied — evidence: AppModelTests suite green at 250bc6fc
- [x] `WidgetSnapshotTests` — a task with notes carries their excerpt; a snapshot JSON without the field decodes with `nil` — evidence: WidgetSnapshotTests green at 250bc6fc
- [x] `notes-assets.test.ts` — each vendored file's SHA-256 equals the pinned sum; the folder holds exactly the pinned files plus `note.css` and `note.js` — evidence: vitest run of notes-assets and mac-catalog, 2 files, 16 tests passed
- [x] `mac-catalog.test.ts` — every new key in all ten languages, state translated — evidence: same vitest run, 16 passed; Arabic and Japanese renders show translated copy
- [x] Whole TodzKit suite green: `swift test --package-path apps/macos/TodzKit` — evidence: 1938 tests in 168 suites passed, exit 0 at 250bc6fc
- [x] App builds: `scripts/verify-macos.sh` (Debug, own derived data, never launched) — evidence: the script is swift test, xcodegen, xcodebuild Debug; ran the same steps with CODE_SIGNING_ALLOWED=NO, BUILD SUCCEEDED, app never launched

## E2E (Playwright specs)

None: the change is the Mac app; the site and the API are untouched.

## Prove it for real — offscreen in-process renderer

The app is never launched and the popover never opened (lane rules). Every image comes from the offscreen renderer that compiles the app's views into a scratch target.

- [x] Row before and after (window, light and dark): a task with notes shows the same row; nothing moved — evidence (lead, after the tester's run): `render-before` scene `expanded` on origin/main gives `.pr-media/task-notes/before-expanded-en-light.png`; T-1, T-3 and T-4 match the collapsed rows of `after-expanded-en-light.png` line for line. The tester's note: after, the collapsed window rows T-1, T-3 and T-4 show only their due line (shots/tester/expanded-en-light.png and expanded-en-dark.png), no excerpt, but no before image exists to compare
- [ ] The open task (window, light and dark): title field in edit mode, the rendered note with a heading, a checklist, a highlighted `swift` block, a table and a Mermaid flowchart, the fields, Copy as Markdown and Duplicate — PARTIAL: everything but the title edit mode is visible in shots/tester/expanded-en-light.png and expanded-en-dark.png (Launch plan heading, bold text, link, three checklist items with the first checked, Step/Owner/When table, red and blue swift code, Draft/Review/Ship flowchart, Project, Due Today, Added, Edit Notes, Copy as Markdown, Duplicate; dark theme adapts the table, code and diagram); the title renders larger and bold with no field outline and no caret, so edit mode cannot be told apart from a plain title; before shows the raw Markdown source as text (shots/tester-before/inspector-en-light.png), after shows it rendered (shots/tester/inspector-en-light.png and inspector-en-dark.png)
- [ ] The notes editor while editing: plain text above, live preview below — NOT PROVEN: no renderer scene of the editing state; `AppModel.unsavedNotes` cannot be set from outside TodzKit, and a launch is forbidden. Carried to Coverage honesty
- [x] The popover with an excerpt under a title, and a Mermaid-only note showing "Diagram" — evidence: shots/tester/popover-en-light.png and popover-en-dark.png: Ship the 0.3 release carries "Launch plan Ship the 0.3 bui…", Map the agent flow carries "Diagram", Book the photo shoot keeps its project line; before (shots/tester-before/popover-en-light.png) has no excerpt lines; the open task in the popover (shots/tester/popoverExpanded-en-light.png) shows title, Project, Due, Added and the flowchart, clipped by the known harness artifact
- [x] The Today list and Next Up widgets with an excerpt — evidence: shots/tester/widgets-en-light.png and widgets-en-dark.png: Next Up small widget shows "Launch plan Ship the 0.3 build once the c…" under the title; Today list shows "Ask about…", "Launch plan Ship the 0.…" and "Diagram" after each title, a task without notes shows none; shots/tester/widgets-ja-light.png also rendered
- [x] Arabic popover: the excerpt aligns to the leading edge — evidence: shots/tester/popover-ar-light.png: the layout is mirrored, the excerpt sits right-aligned under the title (the leading edge in a right-to-left layout), and the Mermaid-only excerpt reads in Arabic
- [x] A note with `<script>` and a `javascript:` link renders the text without either — evidence: shots/tester/inspector-en-light.png: "Raw alert(1) and a trap stay inert." with no script tag visible and no alert; the throwaway run at head gives the omitted-HTML comment and href empty
- [x] Screenshots at `.pr-media/task-notes/` — evidence: the lead copied the tester's renders there as `before-*.png` and `after-*.png` (21 files)

## Edge cases found during execution

Each case ran through a throwaway Swift Testing file in a throwaway worktree at 250bc6fc; no regression test is requested for the cases that held.

- [x] Held: `[a](java&#x09;script:alert(1))` — outcome: `href="java%09script:alert(1)"`, percent-encoded and not a script scheme; the coordinator only opens http and https anyway
- [x] Held: `[a](data:text/html,<script>alert(1)</script>)` and `![i](javascript:alert(1))` — outcome: `href=""` and `src=""`
- [x] Held: `[a](https://x.com "t" onmouseover="alert(1)")` and `[a](https://x.com/"onmouseover="alert(1))` — outcome: the quote is percent-encoded to `%22` inside the href, text escaped as `&quot;`; no attribute is injected
- [x] Held: `Footnote[^1]\n\n[^1]: <script>x</script>` — outcome: `<!-- raw HTML omitted -->` inside the footnote
- [x] Held: a `<a href` in a code span — outcome: `<code>&lt;a href=&quot;javascript:alert(1)&quot;&gt;x&lt;/a&gt;</code>`, escaped
- [x] Observed, not a security issue: `[a](//evil.com)`, `[a](mailto:x@y.z)`, `[a](todz-note:///x)`, `[a](#frag)` keep their href in the body; navigation is cancelled by `NotePageCoordinator.decidePolicyFor` and only http and https reach `NSWorkspace` (read, not driven), so a footnote jump `#fn-1` does nothing on click
- [x] Fixed: `x<br>y` — outcome: excerpt text `xy`; inline raw HTML is dropped without a separator, so `line one<br>line two` reads `line oneline two` in a row; expected a space — evidence: red 3b9f67d0 `keepsWordsApartAcrossInlineHTML`, green baa69710
- [x] Fixed: a note of a single zero-width space (U+200B) — outcome: excerpt is that invisible character (count 1) instead of `nil`, so the row shows an empty second line — evidence: red 3b9f67d0 `isNilForInvisibleFormatCharactersAlone`, green baa69710
- [x] Observed: two Mermaid fences in one note — outcome: `a Diagram Diagram`; an `[^1]` footnote reference with a titled link gives `a b c d foot`

## Adversarial review

The reviewer picks the three claims most likely to be wrong and tries to refute each.

- [x] Claim 1: Space, ⌫ and ⌘D typed into the open title or the notes editor never act on the list — attack: read the focus guards in `TaskRows` against the notes `TextEditor`, which has its own `FocusState`; result: held for the title, unproven for the notes, so `isListFocused` now also requires that no text view has the keyboard (250bc6fc); the reviewer's re-check at 5c4ae537 found no finding left
- [x] Claim 2: a web process crash reloads the page once — attack: read `webViewWebContentProcessDidTerminate`; result: refuted (it reloaded every time, a loop for a note that always crashes), fixed with a per-page flag (250bc6fc), held on re-check
- [x] Claim 3: the excerpt never shows Markdown syntax or HTML — attack: footnote syntax through cmark's grammar; result: refuted (`Ref^1` leaked), fixed by parsing footnotes (red 2b224926, green 250bc6fc); the tester's corpus then found two more excerpt cases, fixed red-first (3b9f67d0, baa69710). Re-check MINOR: footnote links did nothing; fragment jumps within the page now pass (e392e760)

## Coverage honesty

- The web view's runtime behaviour (CSP enforcement, link interception, height reporting, scroll pass-through) is proven by offscreen renders and code review, not by an automated test: XCTest in the package has no app host and no web view.
- Key handling (⌘C in a text field, ⌘D, Space in the open title) is not driven by a test: the list's handlers are guarded by the list's focus in code, and the tester's walk is offscreen only.
- The popover's double-click timing is not tested.
- The notes editor's editing state and its live preview have no render: the offscreen renderer cannot put a task into editing without changing product code for it. The preview reuses `NoteView`, which the inspector and open-task renders prove.
- The open title's edit mode and caret at the end are not visible offscreen: the render window is never key.
