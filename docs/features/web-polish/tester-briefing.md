# Tester briefing: Web polish

Written by the lane lead when the build ended. Every "it works" below is a hypothesis for the tester.

## What changed

- `apps/api/src/oauth/oauth-pages.ts` — the consent page: return host in a chip, held line as a notice, two cards (Choose, a script-only button; Your whole account, the `owner` checkbox), a picker with Select all, workspace rows with a project count and a chevron toggle, project rows with a hidden workspace prefix, the summary inside the sticky decision bar.
- `apps/api/src/oauth/oauth-consent-script.ts` — the script anchors on the summary; Choose shows the picker and clears the whole account, the whole account clears the selection and hides the picker; workspace and Select all boxes go indeterminate; a restored page keeps its mode.
- `apps/api/src/site/site-style.ts` — the consent block rewritten (no new tokens); the consent card is 40rem wide through `:has(.consent-form)`, the other OAuth cards are unchanged.
- `apps/api/src/oauth/oauth-copy*.ts` — `chooseTitle`, `chooseBody` in ten languages.
- `apps/api/scripts/emails/*` and the generated module — the three code mails carry the code in the subject and once per part after "Your sign-in code is"; every link sits on its own line in the text part.
- `apps/api/src/emails/filled-email.ts` — a template subject's slots are filled.

## How to run

```bash
pnpm --filter @todz/api exec vitest run test/oauth test/emails test/sign-in-code-mails.test.ts
pnpm --filter @todz/api exec playwright test e2e/oauth.spec.ts --workers 2
pnpm --filter @todz/api dev:email   # then connect an MCP client to http://localhost:8787/mcp
```

## Red today, green after

| Test | Red at | Green at |
|------|--------|----------|
| 8 consent markup tests in `oauth-authorize.test.ts` | cdd4f6b5 | b1177b9f |
| 2 consent E2E tests in `e2e/oauth.spec.ts` | cdd4f6b5 (no Choose button) | b1177b9f |
| 120 tests in `sign-in-code-mails.test.ts` and 5 subject pins | a9acfbb2 | 44cf8b23 |
| 2 pins on what the form posts | pin, green throughout | 8e45c88c |

## Hypotheses to walk

1. At 375 and 1280, light and dark, en and ar, the page reads who → where → what → decide, and the decision bar stays at the bottom of the viewport while the tree scrolls.
2. Ticking one project makes its workspace and Select all show a dash; ticking every project of a workspace one by one never ticks the workspace.
3. The whole account and Choose exclude each other; nothing hidden is ever posted.
4. With JavaScript off, the page shows the whole-account box and the full tree, and Approve posts what is ticked.
5. A real sign-in mail in Gmail shows "482913 is your todz sign-in code" and the Copy code chip; the text part shows the code once, after the phrase.

## Known gaps

- With the default worker count the OAuth E2E timed out on a loaded machine (8 of 14 at 30 s); with two workers all 14 pass, and each passes alone.
- Arabic counts use the existing one/many words ("2 مشاريع"); dual forms are a v1.4 item.
