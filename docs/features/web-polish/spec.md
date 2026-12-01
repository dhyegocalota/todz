# Web polish: the OAuth consent page and the code mail

**Status:** Shipped 2026-12-01
**Tier:** 🟡
**Owner approval:** approved 2026-12-01, the v1.3 list the owner approved on 2026-12-01 (loop PROMPT.md, v1.3 NOW), items 11 and 12
**ADRs:** [0126](../../adr/0126-a-grant-holds-a-set-of-scopes-chosen-on-a-consent-tree-and-narrowed-in-settings.md), [0127](../../adr/0127-the-sign-in-mail-carries-a-six-digit-code-beside-the-link-and-guesses-are-capped-per-request-and-per-address.md), [0141](../../adr/0141-a-sign-in-mail-names-its-code-in-the-subject-and-once-in-each-part.md)
**Not changing:** what the consent form posts or authorizes (fields, choice values, decisions, form token, CSRF and origin checks, the grant rules of ADR 0126), the strict content security policy, the code's issue, lifetime, caps and storage (ADR 0127), every other mail.

## Problem

The owner, 2026-12-01: "a página de auth (de selecionar projetos, workspaces, whole account, etc) não tá sexy, tá esquisita.. deixa sexy" and "no email de código, faz o botão copy code do Gmail aparecer". The consent page is a column of glass bubbles with pill toggles as tall as their rows, the whole-account choice buried under the tree and a summary far from Approve. The code mail's subject never names the code, so Gmail does not offer its Copy code chip.

## Goals

1. The consent page reads who, where, what, decide: the client and its return host first, then two big cards (Choose workspaces and projects; Your whole account), a clean workspace › project tree with ≥ 44 px rows, native checkboxes that go indeterminate for a partly chosen workspace and for Select all, and a sticky bar with the live summary, Deny and one primary Approve. Both themes, ten languages, RTL for `ar`, 375 px to desktop, forced colours and reduced transparency and motion.
2. The sign-in, OAuth sign-in and admin sign-in mails name the code in the subject in ten languages and say it once in each part as plain text right after "Your sign-in code is", with every link on a line of its own in the text part.

## Non-goals

- Any change to the grant model, the scopes offered or the decision flow.
- Arabic dual and plural forms of the counts (the summary words keep their one/many pair; recorded for v1.4).
- The welcome and day mails.

## Design

The screens, states, DOM, CSS and copy are in [design.md](design.md); what was built follows it, with the indeterminate workspace name in the accent colour rather than heavier.

### Data flow

Unchanged. `GET /oauth/authorize` renders the page from the same listings; the script only toggles visibility, `indeterminate` and `aria-pressed`, none of which is posted. Choose is a `type="button"` with no name; the whole-account card keeps the `choice=owner` checkbox. The mails are rendered at build time by React Email into the generated module; at send time `filledEmailOf` now fills the slots of a template subject too, while a subject a caller passes (the day mail's) is kept as given.

### Interfaces

- Copy: `consent.chooseTitle` and `consent.chooseBody` in the ten OAuth copies; in the three code mail copies `subject` becomes `subjectOf(code)` and `codeLabel` becomes `codeLead` and `codeNote`.
- `EmailCodeLines` (`apps/api/scripts/emails/email-code-lines.ts`) renders the lead, the code and the note for all three mails.

### Failure handling

Without script the consent page shows every box, the tree fully open and the bar with Deny and Approve; the form posts exactly what it posted before. A client asking only for `project` gets the tree without cards; only for `owner`, the whole-account card alone.

## Open questions → answers

| Question | Options | Owner's answer | Date |
|----------|---------|----------------|------|
| Which mails carry the code in the subject? | the app sign-in mail only; all three code mails | the loop's call: all three, one rule (ADR 0141) | 2026-12-01 |
| Card order | Whole account first; Choose first | the loop's call: Choose first, the narrower grant leads (design.md) | 2026-12-01 |
| Does ticking every project tick the workspace? | yes; no, indeterminate | the loop's call: no, a workspace grant also covers future projects (ADR 0126) | 2026-12-01 |

## Test strategy summary

Pins first on what the form posts (8e45c88c), then red unit and E2E tests for the cards, the tree and the bar (cdd4f6b5) and for the mails in all ten languages (a9acfbb2), each green after its implementation commit. Screenshots before and after at 1280 and 375, light and dark, en and ar.
