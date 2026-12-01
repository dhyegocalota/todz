# Test plan: Web polish

Every checkbox states the input and the exact expected outcome. A ticked box carries evidence after ` — evidence: `.

## Pins before the redesign

- [x] `apps/api/test/oauth/oauth-authorize.test.ts::the consent form posts to authorize only its hidden fields, the choices and the decision` — input: the consent page of an owner with two projects; expected: the named controls inside the form are exactly its hidden fields, `choice` and `decision`, and every `choice` is a checkbox — evidence: 8e45c88c, green on main and after
- [x] `…::Deny and Approve are the only buttons that submit, each posting its decision, and only Deny skips validation` — expected: two submit buttons, `decision=deny` with `formnovalidate`, `decision=approve` without, every other button `type="button"` — evidence: 8e45c88c, green before and after
- [x] The existing CSRF, origin, form token, replay, scope and grant suites (`oauth-authorize`, `oauth-consent-selection`, `oauth-grant-scopes`) stay green unchanged — evidence: 80 tests green before the redesign, 87 after (b1177b9f)

## The failing tests first

- [x] Consent: 8 tests in `oauth-authorize.test.ts` (two cards above the picker, project-only without cards, owner-only alone with the summary, the summary in the bar, the project count and hidden prefix, the host chip, the icon toggles, the choice order with `owner` first) — evidence: red at cdd4f6b5, `Tests 8 failed | 55 passed (63)`, e.g. the project-only test fails because `class="consent-picker" data-consent-picker>` is absent
- [x] Mails: `apps/api/test/sign-in-code-mails.test.ts`, 120 tests (3 mails × 10 languages × subject, html, text, links) plus the moved subject pins — evidence: red at a9acfbb2, `Tests 122 failed | 14 passed (136)`, first failures `expected 'Your todz sign-in link' to be '482913 is your todz sign-in code'`, `expected [ 'Sign in to todz', '', … ] to include 'Your sign-in code is 482913'`

## Unit

- [x] Consent page markup, all of the above — evidence: green at b1177b9f, `oauth-authorize.test.ts` 63 passed
- [x] Every mail × language: the subject names the code; the code appears once in the html, inside `<span class="email-text">` right after the lead phrase in one paragraph; once in the text on the line `<lead> 482913`; the link only on lines of its own in the text and in its own paragraph in the html — evidence: green at 44cf8b23, 815 tests across `test/emails`, the mail, sign-in and OAuth suites
- [x] The generated module matches the templates — evidence: `pnpm emails:check` clean, `generated-emails.test.ts` green
- [x] The consent and code style rules name no physical side — evidence: `auth-styles-direction.test.ts` green

## E2E (Playwright specs)

- [x] `apps/api/e2e/oauth.spec.ts::the consent tree expands, selects everything and keeps a live summary` — steps: Choose, expand, tick a project, tick a workspace, Select all, tick the whole account, press Choose again; expected: the picker appears and hides, the workspace and Select all boxes go indeterminate then clear, the summary reads each state and its `data-state` follows, Choose unticks the whole account — evidence: green on desktop and mobile with `--workers 2`
- [x] `…::ticking every project of a workspace one by one leaves its box partly selected, never the whole workspace` — expected: the workspace box unchecked and indeterminate, the form posts only `project:` choices — evidence: green on desktop and mobile
- [x] The whole OAuth flow, two-project selection, bouncing redirect and double press — evidence: 14 of 14 green with `--workers 2`; with the default worker count 8 timed out at 30 s while other lanes loaded the machine, and each passed alone

## Prove it for real (tester, from tester-briefing.md)

- [ ] Happy path at 1280 and 375, light and dark: sign in, the cards, Choose, expand, tick, Approve; the client receives a code with the chosen scope
- [ ] Arabic at 375: the page mirrors, the host chip reads left to right, chevrons and guide line sit at inline-start
- [ ] Owner-only and project-only clients
- [ ] Keyboard only: Tab order cards → Select all → each workspace box and its toggle → Deny → Approve, Space toggles, the focused row is never under the sticky bar
- [ ] JavaScript off: every box visible and postable, Approve with one project grants that project
- [ ] The code mail in a real Gmail inbox shows Copy code (or the gap recorded)

## Edge cases found during execution

## Adversarial review

The lead runs one security review over this PR together with the SERVER one.

## Coverage honesty

- Gmail's Copy code chip is decided by Google's classifier; the tests pin the signals it reads (code in the subject, code right after the phrase, plain text, once per part), not the chip itself.
- Playwright MCP may lack its bundled Chromium on this machine; screenshots come from the repository's Playwright with the system Chrome.
- Arabic dual forms of the counts ("2 مشاريع" should be "مشروعان") are a v1.4 item.
