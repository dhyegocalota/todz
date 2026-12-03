---
name: docs-sweep
description: Uncompiled-artifact gate — finds every document, screenshot, translation and site page that describes what the branch changed, updates each one in the same branch or states why it still holds, and prints the sweep table for the PR body. Run before every /open-pr, after any change the owner or an agent can see, and whenever the owner says "update the docs", "the screenshots are stale" or "atualiza as docs".
argument-hint: [<base ref>]
allowed-tools: Bash(git:*), Bash(rg:*), Bash(ls:*), Bash(pnpm:*), Read, Edit, Write, Agent
---

Nothing below is compiled, so no test catches it going stale: this sweep does. Base: the first token of `$ARGUMENTS`, else `origin/main` after `git fetch origin`. The changed paths are `git diff --name-only <base>...HEAD` plus the uncommitted ones.

## 1. Map each changed path to the surfaces that describe it

| Surface | Lives in | Affected when the diff changes |
|---|---|---|
| Package READMEs | the nearest `README.md` of each path | a package's purpose, or a folder it links |
| Agent guide | `AGENTS.md` (Layout and the shared helper list), `.claude/HARNESS.md`, `.agents/skills/`, `.agents/roles/` | a root entry, an app or library, a shared helper, a process step, a skill or a role |
| Product docs | `apps/docs/*.mdx` and the same page in `apps/docs/{ar,de,es,fr,hi,ja,ko,pt-br,zh}/`, navigation in `apps/docs/docs.json` | anything a person or an agent can see or call: a screen, a setting and its default, a shortcut, an MCP tool or field, a route, a limit, an error, an install or self-host step |
| Screenshots | `README.md` (the six shots of ADR 0085), `docs/screenshots/<slug>/`, `apps/docs/images/<slug>/`, `apps/api/public/landing/` | a pixel of a surface one of them shows: the window, the popover, the notch, the menu bar, the widgets, Settings, a site or docs page |
| Website | `apps/api/src/site/` (the landing and discovery copy in ten languages, `llms.txt`) | a capability the site claims or leaves out, a price, a limit, a platform, a download |
| Runbooks | `docs/runbooks/` | a deploy, release, setup or self-host step, a command, a variable, an expected output |
| Release notes | `apps/docs/releases.mdx` and its nine translations | a Mac release or a Worker deploy that ships what the branch changed |

For each surface, `rg` the old wording, the old setting labels, the old identifiers, commands and routes the diff renamed or removed, across every language folder. A hit that is now false is affected even when no row above names it.

## 2. Update every affected surface in this branch

- Copy: the English page first, then the same change in all nine translations, natively, with `dir` and right-to-left rules kept for `ar`. Product, tool, command and code names stay untranslated. A page that no longer earns its place is removed, with its navigation entry and a redirect in `docs.json`.
- Screenshots: retake each stale shot from the current build, same file name, framing and size, light and dark wherever the page shows both. The Mac app, popover, notch and widgets come from the offscreen renderer or a seeded Debug build, never from the owner's screen or the owner's real workspaces and task names; web pages come from Playwright. A shot that shows nothing true any more is deleted with every reference to it (`product-screenshots.test.ts` fails on an unshown PNG).
- A surface that cannot change in this branch (its feature is not merged yet) is named in the table with the branch or PR that will change it. "Later" without a named owner is a failure.

## 3. Prove it and report

- Run `/verify`. The `shape` gate checks links, anchors, indexes and shown screenshots; the docs E2E runs when `apps/docs` changed.
- Print this table and paste it into the PR body under `## Docs sweep`; `/open-pr` gate 5 stops without it:

```
| Surface | Affected | Action |
|---|---|---|
| <surface> | yes / no | <paths updated> / <one line on why it still holds> |
```

Every row of the map appears once. A `yes` row names the paths it changed; a `no` row says why the diff leaves it true. The sweep fails while any affected surface is neither updated nor assigned to a named branch or PR.
