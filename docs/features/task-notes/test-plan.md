# Test plan: Rich notes, a task that opens in place, and Copy and Duplicate

Every checkbox states the input and the exact expected outcome. A ticked box carries evidence after ` — evidence: ` (commit hash, log path, counts, screenshot path).

## The failing test first

- [ ] `TaskExpansionTests` — red commit before `TaskExpansion` existed; expected failure: `Expectation failed: expansion.openTask == first`
- [ ] `TaskMarkdownTests` — red commit; expected failure: `Fatal error: TaskMarkdown is not implemented`
- [ ] `AppModelTests+Duplicate` — red commit; expected failure: `Fatal error: duplicate is not implemented`
- [ ] `NoteHTMLTests` and `NotePageTests` — red commit; expected failure: `NoteHTML is not implemented`
- [ ] `NoteExcerptTests` — red commit; expected failure: `NoteExcerpt is not implemented`
- [ ] `notes-assets.test.ts` — red commit before the files were vendored; expected failure: `ENOENT` on the first vendored file
- [ ] `WidgetSnapshotTests` excerpt cases — red commit; expected failure: the snapshot task has no excerpt
- [ ] Confirmed each red commit fails for the right reason by checking it out in a throwaway worktree and running its suite

## Unit

- [ ] `NoteHTMLTests` — input: `# Plan`, `- [ ] a`, `- [x] b`, a two-column table, a `swift` fence; expected: `<h1>Plan</h1>`, `<input type="checkbox" disabled="" />`, `checked=""` on the second, `<table>` with `<th>`, `<code class="language-swift">`
- [ ] Edge: raw HTML — input: `<script>alert(1)</script>` and `<img src=x onerror=alert(1)>`; expected: neither tag nor attribute in the output, `<!-- raw HTML omitted -->` instead
- [ ] Edge: unsafe links — input: `[a](javascript:alert(1))`, `[b](file:///etc/hosts)`, `[c](vbscript:x)`; expected: `href=""` for each; `[d](https://todz.app)` keeps its `href`
- [ ] Edge: Mermaid — input: a `mermaid` fence with `A --> B`; expected: `<code class="language-mermaid">` with `A --&gt; B`
- [ ] `NotePageTests` — input: a note with no code; expected: the first element of `<head>` after the charset is the CSP meta whose content is exactly ADR 0134's policy, a no-referrer meta, `note.css`, `note.js`, and neither `highlight.min.js` nor `mermaid.min.js`
- [ ] `NotePageTests` — input: a note with a `swift` fence and a `mermaid` fence; expected: both scripts, highlight before Mermaid before `note.js`
- [ ] `NotePageTests` — input: accent red 0.0, green 0.478, blue 1.0; expected: `--accent: #007AFF`
- [ ] `NotePageTests` — every `src` and `href` the page itself adds starts with `todz-note:`
- [ ] `NoteExcerptTests` — input: `# Plan\n\nShip **today**.\n\n- [ ] Draft`; expected text `Plan Ship today. Draft`
- [ ] Edge: Mermaid only — input: a `mermaid` fence; expected parts `[.diagram]`, text with word "Diagram" → `Diagram`
- [ ] Edge: nil, empty and whitespace-only notes; expected: `nil`
- [ ] Edge: a 500-character paragraph; expected: text of 160 characters ending with `…`
- [ ] Edge: raw HTML only — input: `<div>x</div>`; expected: `nil`
- [ ] `TaskExpansionTests` — opened, re-opened, title submitted, escaped, selection of another task, of nil and of the open task, each with the exact `openTask` and `isEditingTitle`
- [ ] `TaskMarkdownTests` — with and without due date, notes and workspace name; Markdown in title and notes kept verbatim
- [ ] `AppModelTests+Duplicate` — one `addTasks` call carrying the original's title, notes and due date into the same project; the copy selected after the flush; a missing task sends nothing; an outbox title edit is the title copied
- [ ] `WidgetSnapshotTests` — a task with notes carries their excerpt; a snapshot JSON without the field decodes with `nil`
- [ ] `notes-assets.test.ts` — each vendored file's SHA-256 equals the pinned sum; the folder holds exactly the pinned files plus `note.css` and `note.js`
- [ ] `mac-catalog.test.ts` — every new key in all ten languages, state translated
- [ ] Whole TodzKit suite green: `swift test --package-path apps/macos/TodzKit`
- [ ] App builds: `scripts/verify-macos.sh` (Debug, own derived data, never launched)

## E2E (Playwright specs)

None: the change is the Mac app; the site and the API are untouched.

## Prove it for real — offscreen in-process renderer

The app is never launched and the popover never opened (lane rules). Every image comes from the offscreen renderer that compiles the app's views into a scratch target.

- [ ] Row before and after (window, light and dark): a task with notes shows the same row; nothing moved
- [ ] The open task (window, light and dark): title field in edit mode, the rendered note with a heading, a checklist, a highlighted `swift` block, a table and a Mermaid flowchart, the fields, Copy as Markdown and Duplicate
- [ ] The notes editor while editing: plain text above, live preview below
- [ ] The popover with an excerpt under a title, and a Mermaid-only note showing "Diagram"
- [ ] The Today list and Next Up widgets with an excerpt
- [ ] Arabic popover: the excerpt aligns to the leading edge
- [ ] A note with `<script>` and a `javascript:` link renders the text without either
- [ ] Screenshots at `.pr-media/task-notes/`

## Edge cases found during execution

Empty on purpose. The tester adds one checkbox per new case (input, exact expected outcome) and a regression test for each.

## Adversarial review

The reviewer picks the three claims most likely to be wrong and tries to refute each.

- [ ] Claim 1: <claim> — attack: <how>; result: <refuted | held>
- [ ] Claim 2: <claim> — attack: <how>; result: <refuted | held>
- [ ] Claim 3: <claim> — attack: <how>; result: <refuted | held>

## Coverage honesty

- The web view's runtime behaviour (CSP enforcement, link interception, height reporting, scroll pass-through) is proven by offscreen renders and code review, not by an automated test: XCTest in the package has no app host and no web view.
- Key handling (⌘C in a text field, ⌘D, Space in the open title) is not driven by a test: the list's handlers are guarded by the list's focus in code, and the tester's walk is offscreen only.
- The popover's double-click timing is not tested.
