# Docs refresh

**Status:** Shipped 2026-12-03
**Lane:** docs
**Tier:** 🟢 (docs text, site copy strings and the tests that pin them; no server behaviour, no app)
**Owner approval:** the v1.4 block the owner approved on 2026-12-03 (loop PROMPT.md, v1.4 NOW): "atualiza as docs… muitos screenshots atrasados nas docs, no ReadMe… coisas na docs, no site, que daria pra reformular ou remover… já faz tudo aí" (2026-12-03)
**Not changing:** the notch and overdue flag section and its shots, which follow in a second docs PR once `notch-glance` merges (`## Notch` after `## Menu bar` in the tour)

## Problem

The English docs, the site and the README lag 0.3.2: a page says the Connect an Agent screen is gone, sign-in never mentions the code, the shortcuts miss the task keys, the tour shows Settings one row at a time in shots from before Language and Appearance, two pages hold a paragraph each, and the site promises Cursor, which cannot sign in.

## Change

| Page | Call | Why |
| --- | --- | --- |
| index | rewrite | Agentic-first, names what a task carries, the history names who changed it |
| quickstart | rewrite | Sign in with the link or the six-digit code; shorter notes |
| install-on-mac | rewrite | Absorbs Updates (§4) and Uninstall (§6); download steps in order |
| connect-an-agent | rewrite | The setups first; the key removal as one note; the app screen still exists |
| tour | rewrite | Two Settings shots and a list; This week strip; dark only for Today ([ADR 0150](../../adr/0150-updates-and-uninstall-fold-into-install-on-mac-and-the-tour-shows-settings-in-two-shots.md)) |
| workspaces | rewrite | Drops the stale Connect an Agent line and the lock section that repeats Workspace privacy |
| keyboard-shortcuts | rewrite | Adds the task keys (⌘↩, ⌥⌘↑↓, ⌘C, ⌘D, in-place editing) and the popover's Return, ⌘K, D/T/N |
| troubleshooting | rewrite | The code, Cursor as the refused client, the merged update anchor |
| releases | rewrite | One link to the merged update section |
| updates | merge into install-on-mac | Eight lines; redirected |
| uninstall | merge into install-on-mac | Ten lines; redirected |
| recurring-tasks, move-tasks, markdown-notes, add-many-tasks, due-times-and-reminders, workspace-privacy | keep | Shipped this week and true to 0.3.2 |
| privacy, open-source, use-these-docs-from-your-agent, fair-use, self-host, mcp-tools | keep | True today; mcp-tools and self-host are pinned to the source |
| README, landing, `llms.txt` | rewrite | Name Claude Code, Claude.ai and Codex, not Cursor; Touch ID "can guard a switch to the others" ([ADR 0151](../../adr/0151-public-copy-names-only-the-mcp-clients-that-can-sign-in-today.md)) |
| sign-in, consent, cloud line pages | keep | Short and current |
| Every page, nine languages | carry | Each change above in pt-BR, es, de, fr, ja, ko, zh, ar and hi, with the app's own labels from its String Catalog |
| Screenshots | retake | Every shot still shown in the README, the docs and the site, rendered offscreen from 0.3.2 with fictional data; the 14 tour shots no longer shown are deleted |
