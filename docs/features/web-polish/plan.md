# Plan: Web polish

**Spec:** spec.md
**Tier:** 🟡
**Seam:** `consentPageOf` and its script and style for the page; the React Email code mail templates and `filledEmailOf` for the mails.
**Assumptions (decided, owner can override):**
- The three code mails share one rule (ADR 0141).
- No new design tokens: the consent page reuses the site's glass, chip, accent and spacing tokens.

## File map

| Group | Paths owned | Developer sub-agent |
|-------|-------------|---------------------|
| G1 | `apps/api/src/oauth/oauth-pages.ts`, `oauth-consent-script.ts`, `oauth-copy*.ts`, `apps/api/src/site/site-style.ts`, `apps/api/test/oauth/oauth-authorize.test.ts`, `apps/api/e2e/oauth.spec.ts` | the lane lead |
| G2 | `apps/api/scripts/emails/*sign-in*`, `email-code-lines.ts`, `email-style.ts`, `render-email.ts`, `apps/api/src/emails/filled-email.ts`, `apps/api/src/emails/generated/email-templates.ts`, the mail tests | the lane lead |

## Sequencing

G1 pins first, then the design, then red and green. G2 is independent and follows.

## Steps

### G1

- [x] **Step 1:** pin what the consent form posts (named controls, submit buttons) — 8e45c88c
- [x] **Step 2:** design.md by the `frontend-designer`
- [x] **Step 3:** red unit and E2E tests for the cards, the bar, the counts, the chip, the toggles and the tri-state — cdd4f6b5
- [x] **Step 4:** markup, script, style and the two copy keys in ten languages — b1177b9f

### G2

- [x] **Step 5:** red tests for the subject, the code line and the links in all ten languages, subject pins moved — a9acfbb2
- [x] **Step 6:** copy, `EmailCodeLines`, the button link formatter, the subject fill, regenerate — 44cf8b23

## Failure modes

| Step | What breaks | How I notice (the concrete signal) | How I back out |
|------|-------------|------------------------------------|----------------|
| 4 | a named control or a stray submit button changes what is posted | the pins in `oauth-authorize.test.ts` go red | revert b1177b9f |
| 4 | the script fails and the picker stays hidden | the E2E consent tests fail; no-script rendering still shows the tree because the picker is only hidden by the script | revert b1177b9f |
| 4 | the sticky bar covers a focused row | the tester's 375 px walk | `scroll-margin-block-end` on the form controls |
| 6 | a caller's own subject is filled twice | the day mail tests | the default applies only when no subject is passed |
| 6 | a code parser in a test or the E2E misses the code | `CODE_PATTERN` suites go red | the code is followed by a line break in the text part |

**Steps with no backout:** none.

## Z. Prove and ship

- [x] **Tester briefing:** `tester-briefing.md`.
- [ ] **Tester run:** the lead's tester pass on what the user sees.
- [ ] **Reviewer:** the lead runs one security review over this PR with the SERVER one.
- [x] **Screenshots:** before and after, attached to the PR.
- [ ] **/open-pr:** PR opened.
