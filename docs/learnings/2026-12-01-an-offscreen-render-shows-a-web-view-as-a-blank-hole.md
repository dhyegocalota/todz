# An offscreen render shows a web view as a blank hole, and a web view sized from its page never shrinks

- Date: 2026-12-01
- Inspired by: the task-notes lane (ADR 0134), rendering notes in a `WKWebView` inside the inspector, the open task and the popover, and proving it only through the offscreen in-process renderer
- Revisited: 2026-12-01 — still true

## Signal
The offscreen renderer's PNG shows every SwiftUI view, but the area of a `WKWebView` is empty (or the whole inspector column is empty when it sits in a `NavigationSplitView` inspector). Separately, a note sized from the page's reported height keeps a tall blank band under short content.

## Cause
`NSView.cacheDisplay(in:to:)` draws the view tree in process, but a `WKWebView` paints in its own web content process through layers that `cacheDisplay` does not capture. The split view's inspector column is drawn the same way. For the height, `document.documentElement.scrollHeight` is never smaller than the viewport, so once the web view grew to a value it reports at least that value forever.

## Do
Render a web view's content with `WKWebView.takeSnapshot(configuration:)` (it works in a borderless window that is never ordered on screen), then draw that image into the `cacheDisplay` bitmap at the web view's frame converted to the hosting view, flipping when the host is flipped. Render an inspector as its own scene instead of through the split view. Report a page's height from `document.body.getBoundingClientRect().height`, with body margins at zero.

## Anchor
`apps/macos/Todz/Notes/NoteAssets/note.js` (`reportHeight`), `apps/macos/Todz/Notes/NoteView.swift`, commit 2dad8f4d (the height fix), the renderer's `snapshot(view:size:isDark:to:)` in the lead's scratchpad copy of `todz-loop/notes/mac-render`.
