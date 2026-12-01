# Test plan: UI comfort

Every checkbox states the input and the exact expected outcome. A ticked box carries evidence after ` — evidence: ` (commit hash, log path, counts, render path).

The surface is native macOS: there is no browser surface, so there is no Playwright spec. Visual proof comes from the offscreen in-process renderer only; the app is never launched on screen, the popover is never opened and `/Applications` is never touched.

## The failing test first

- [x] `ComfortMetricsTests`, `SidebarRowSizeTests`, `MotionSpecTests`, `MenuBarRowMetaTests`, `MenuBarLayoutTests`, `RibbonContentTests`, `CountRollTests`, `CountRollCoordinatorTests` — input: the test commits before any source change; expected: a compile failure naming the missing symbols — evidence: commits b1aff229, 578265ab, 8dbc8f78
- [x] Confirmed each red commit precedes the green commit that satisfies it in `git log`

## Unit (TodzKit)

- [x] `ComfortMetricsTests` — input: the tokens; expected: window and widget targets at least 28, popover at least 24, every row at least its surface's target, radii row < card < panel, the spacing scale strictly growing, the popover 400 by 600
- [x] `SidebarRowSizeTests` — input: small, medium, large; expected: medium, large, large
- [x] `MotionSpecTests` — input: the `expand` moment; expected: the `reveal` token at rest, a crossfade under Reduce Motion, at most 350 ms
- [x] `MenuBarRowMetaTests` — input: an agent task and a human task; expected: equal metas, no agent in the subline or the empty check
- [x] `RibbonContentTests` — input: an agent task and a human task; expected: the same ribbon content
- [x] `MenuBarLayoutTests` — input: the pill constants and `ribbonPillWidth`; expected: 18 high, 6 inset, the width growing one for one with the reveal, a darkening of 0.2
- [x] `RibbonPillImageTests` — input: a synthetic white strip at three reveals; expected: never a template, the pill pixel is the accent, glyph and text pixels white, the corner transparent, the Increase Contrast pill darker
- [x] `CountRollTests` — input: the frames of an increase, a decrease and Reduce Motion; expected: up rises and down sinks, the pulse peaks mid-roll and is zero at the end, the total under the 350 ms ceiling and, with the coalescing window, under 600 ms, a crossfade without movement or pulse, direction read from the counts with no count as zero
- [x] `CountRollCoordinatorTests` — input: a held pause; expected: the window first, then every frame; a burst of changes plays one roll from the first count to the last; a burst back to its start plays nothing; a decrease rolls down; a change after the roll starts a fresh burst; Reduce Motion plays crossfade frames

## Build and catalog

- [ ] The Mac app builds the way `scripts/verify.sh` builds it — expected: `** BUILD SUCCEEDED **`
- [x] `pnpm --filter @todz/repository-shape test:unit` — expected: the String Catalog holds every new key in ten locales and no unused key

## Prove it for real — offscreen renders

- [ ] Before and after of the window (list, empty), the popover (today, empty, all done), the ribbon on light and dark bars, and each widget family, in `en` and `ar` — expected: the after images show the larger targets, type and states of design.md; the composer's leading cap is not clipped
