# Design: the OAuth consent page

The page at `/oauth/authorize` once the owner is signed in. The owner approved a redesign in advance ("não tá sexy, tá esquisita.. deixa sexy"), and the loop makes every call. This document gives one recommended design. Behaviour, posted fields and CSP stay as ADR 0126 and ADR 0116 pin them.

## What is wrong today (the before shots in the pull request)

- Each "Show projects" button is a glass pill as tall as its workspace card, so the tree looks like a column of bubbles (`both-en-light-375.png`).
- The whole-account choice sits under the tree, after the summary, so the biggest grant is the last thing you see (`both-en-light-1280.png`).
- Every project row repeats "Thrifty Traveler › …", the separate cards break the tree into pieces, and the indent is the only hint of hierarchy.
- The summary floats between the tree and the owner box, far away from Approve.
- The header is a 150 px app icon and a sentence. It does not show at a glance who is asking or where the answer goes.

## Recommended design

The page reads from top to bottom as **who → where → what → decide**:

1. **Header.** The todz icon at 64 px, the title "Connect Claude Code to todz?", and the return line with the host shown as a monospace chip ("…sends you back to `127.0.0.1`, an app on this computer."). If the client already holds something, a tinted notice with a mint dot comes next.
2. **Two mode cards** under the legend "What may it reach?". **Choose workspaces and projects** comes first because it is the narrower grant. **Your whole account (owner scope)** comes second and keeps its warning text. The cards sit side by side on desktop and stack on a phone.
3. **The picker**, revealed by "Choose": the hint line, then one glass panel that holds a "Select all workspaces" header row and one row per workspace. The rows are split by hairlines. Each workspace row can be expanded to show its projects, which are indented under a guide line.
4. **A sticky decision bar** at the bottom of the form, holding the live summary with a status dot, then Deny and Approve. It stays pinned to the bottom of the viewport while the tree scrolls, and it rests in place at the end of the card.

```
375 px                                   ≥ 640 px (card 40rem, centred)
┌───────────────────────────────┐        ┌──────────────────────────────────────────────┐
│          [todz 64]            │        │                  [todz 64]                   │
│ Connect Claude Code to todz?  │        │         Connect Claude Code to todz?         │
│ …back to [127.0.0.1], an app  │        │ …sends you back to [127.0.0.1], an app on…   │
│ ● Claude Code already has: …  │        │  ● Claude Code already has: Personal         │
│ What may it reach?            │        │ What may it reach?                           │
│ ┌───────────────────────────┐ │        │ ┌────────────────────┐ ┌───────────────────┐ │
│ │■ Choose workspaces and…   │ │        │ │■ Choose workspaces │ │☐ Your whole acco… │ │
│ │  Only what you tick below.│ │        │ │  and projects      │ │  It can read and… │ │
│ └───────────────────────────┘ │        │ └────────────────────┘ └───────────────────┘ │
│ ┌───────────────────────────┐ │        │ Tick whole workspaces or only some…          │
│ │☐ Your whole account (own… │ │        │ ┌──────────────────────────────────────────┐ │
│ │  It can read and change…  │ │        │ │☐ Select all workspaces                   │ │
│ └───────────────────────────┘ │        │ │☐ Personal              2 projects     ⌄  │ │
│ ┌ panel ────────────────────┐ │        │ │▣ Thrifty Traveler      4 projects     ⌃  │ │
│ │☐ Select all workspaces    │ │        │ │ │ ☐ Inbox                                │ │
│ │☐ Personal             ⌄   │ │        │ │ │ ☑ Website                              │ │
│ │  2 projects               │ │        │ │ │ ☐ Research and a rather long project…  │ │
│ │▣ Thrifty Traveler     ⌃   │ │        │ │☐ Open source           2 projects     ⌄  │ │
│ │ │ ☑ Website               │ │        │ └──────────────────────────────────────────┘ │
│ └───────────────────────────┘ │        │ ╭──────────────────────────────────────────╮ │
│ ╭───────────────────────────╮ │ sticky │ │ ● 1 project            [Deny] [Approve]  │ │
│ │ ● 1 project               │ │◀ bottom│ ╰──────────────────────────────────────────╯ │
│ │ [Deny] [    Approve     ] │ │        └──────────────────────────────────────────────┘
│ ╰───────────────────────────╯ │        ▣ = indeterminate, ■ = pressed mode card
└───────────────────────────────┘
```

On desktop the workspace count ("2 projects") sits under the name, as it does at 375. The sketch puts it inline only to save room.

## DOM

S marks markup that only the script uses. It renders with `hidden` and the script reveals it. Every other element works without JavaScript.

```
<h1 id="oauth-title" class="admin-title">Connect Claude Code to todz?</h1>
<p class="admin-body consent-return">…back to <span class="consent-host">127.0.0.1</span>, an app…</p>
<p class="consent-holds"><span class="notice-dot" aria-hidden="true"></span>Claude Code already has: …</p>   (only when held)
<form class="join-form consent-form" method="post" action="/oauth/authorize">   (unchanged + hidden inputs)
 <fieldset class="consent-choices"><legend class="consent-legend">What may it reach?</legend>
  <p class="admin-body">noProjects</p>                                            (only when no projects)
  <div class="consent-modes">                                                     (only when owner is offered)
   S <button class="consent-mode" type="button" data-consent-choose aria-pressed="false" aria-controls="consent-picker" hidden>
       <span class="consent-mode-mark" aria-hidden="true"></span>
       <span class="consent-mode-text"><span class="consent-mode-title">chooseTitle</span><small class="consent-warning">chooseBody</small></span></button>
                                                                                  (only when the picker exists)
     <label class="consent-mode consent-owner"><input type="checkbox" name="choice" value="owner" data-consent-owner>
       <span class="consent-mode-text"><span class="consent-mode-title">ownerLabel</span><small class="consent-warning">ownerWarning</small></span></label>
  </div>
  <div id="consent-picker" class="consent-picker" data-consent-picker>            (only when projects are offered and exist)
   <p class="consent-warning">selectionHint</p>
   <div class="consent-tree" data-consent-tree>
    S <div class="consent-select-all" data-consent-select-all-row hidden><label class="consent-choice"><input type="checkbox" data-consent-select-all><span>selectAll</span></label></div>
     <div class="consent-group" data-consent-group>                               (one per workspace, index n)
      <div class="consent-row">
       <label class="consent-choice consent-workspace"><input type="checkbox" name="choice" value="workspace:<id>" data-consent-workspace data-workspace-id="<id>">
        <span><span id="consent-workspace-<n>" class="consent-name">Personal</span><small class="consent-warning">2 projects</small><small class="consent-warning consent-later">workspaceIncludes</small></span></label>
     S <button class="consent-toggle" type="button" data-consent-toggle data-show-label="…" data-hide-label="…" aria-expanded="true"
          aria-controls="consent-projects-<n>" aria-describedby="consent-workspace-<n>" hidden><span class="visually-hidden" data-consent-toggle-text>hideProjects</span></button>
      </div>
      <div id="consent-projects-<n>" class="consent-projects" data-consent-projects role="group" aria-labelledby="consent-workspace-<n>">
       <label class="consent-choice"><input type="checkbox" name="choice" value="project:<id>" data-consent-project data-workspace-id="<id>">
        <span><span class="visually-hidden">Personal › </span>Inbox</span></label>
      </div></div></div></div>
 </fieldset>
 <div class="consent-actions">
  S <p class="consent-summary" aria-live="polite" aria-atomic="true" data-consent-summary data-words="{…}" data-state="none" hidden></p>
    <button class="admin-action" type="submit" name="decision" value="deny" formnovalidate>Deny</button>            (byte-identical)
    <button class="join-button" type="submit" name="decision" value="approve" data-submitting="Approving…">Approve</button>   (byte-identical)
 </div>
</form>
```

- The summary now lives in the bar and is rendered on every consent page, including owner-only and project-only ones. Owner-only pages show no Choose card, no picker and no tree.
- The toggle loses `admin-action`: it is a 44 px icon button, and its chevron is drawn with `::after`. Its accessible name stays "Show projects" / "Hide projects" (visually hidden), and the workspace name is its description.
- A project's visible text is its name alone. Its accessible name is still "Thrifty Traveler › Inbox", through the visually hidden prefix, which keeps the separator `WORKSPACE_PROJECT_SEPARATOR`.
- The return line is `escapedHtml(copy.consent.redirectOf(HOST_SLOT))` with the slot `{{host}}` swapped for the escaped chip markup, so the host is never matched by searching for its text. `loopbackRedirectOf` gets the same treatment.

## States

| State | What shows | Summary (`data-state`) |
|---|---|---|
| Nothing chosen (JS, both offered) | Both cards at rest, picker `hidden` | "Nothing selected yet" (`none`, hollow muted ring) |
| Whole account | Owner card outlined in accent and tinted with chip, its warning in `--color-text`; Choose not pressed; picker hidden; selection cleared | "Your whole account" (`account`, accent dot) |
| Choose, empty | Choose pressed (mark filled), picker revealed, every workspace collapsed | "Nothing selected yet" (`none`) |
| Partial workspace | Ticked project row tinted; its workspace box and Select all are indeterminate; the workspace name turns bold | "1 project" (`selection`, mint dot) |
| Whole workspace | Workspace box ticked and its row tinted; its projects ticked, disabled and muted; `consent-later` hint visible under the name | "1 workspace and 2 projects" |
| Every project ticked one by one | Workspace box stays **indeterminate**, never ticked (a different grant) | "4 projects" |
| Select all | Every workspace ticked; Select all ticked | "3 workspaces" |
| Project-only client | No mode cards; picker always visible; Choose logic treated as pressed | as above |
| Owner-only client | One owner card, full width (auto-fit grid) | `none` / `account` |
| Already held | `.consent-holds` notice under the return line, text unchanged | n/a |
| No projects | `noProjects` line; owner card alone if offered; no Choose card | `none` / `account` |
| Submitting | PAGE_SCRIPT sets `aria-disabled` and "Approving…"; `.consent-choices` fades to 0.6 and ignores the pointer | unchanged |
| No JavaScript | Owner card as a plain checkbox, then the picker fully expanded with every box postable; no Choose, Select all, toggles or summary; the bar holds only Deny and Approve | n/a |

On load, the script derives the mode from the restored box state (reload or back/forward): a ticked owner box gives `account`, any ticked selection presses Choose, and anything else gives nothing chosen.

## Tri-state and mode rules (script)

- `workspace.indeterminate = !workspace.checked && projectsOf(workspace).some(checked)`.
- `selectAll.checked = every workspace checked`; `selectAll.indeterminate = !selectAll.checked && (any workspace or project checked)`. Clicking an indeterminate Select all ticks every workspace (the native transition).
- Ticking a workspace ticks and disables its projects. Unticking it unticks and enables them (today's `setWorkspace`).
- Ticking the owner box clears the selection, sets Choose `aria-pressed="false"` and hides the picker. Ticking any selection unticks the owner (today).
- Pressing Choose sets it pressed, unticks the owner and reveals the picker. Pressing it again unpresses it, clears the selection and hides the picker, so nothing hidden is ever posted.
- Without a Choose button (project-only), the picker is never hidden. Indeterminate is a DOM property, so it is never posted.

## Sticky bar

- `.consent-actions` uses `position: sticky; inset-block-end: max(var(--space-3), env(safe-area-inset-bottom))` and `z-index: 1`, with glass header fill, header blur, `--glass-edge` and `--shadow-glass`. It is sticky at every width, so it sticks while the form is taller than the viewport and rests at the end of the card otherwise. No ancestor may clip overflow (`main`, `.admin-card` and `.glass` do not today).
- At 375 px: a two-column grid `auto 1fr`. The summary spans both columns, then Deny, then Approve, which fills the rest. `--radius-card`.
- At ≥ 640 px: one row, `1fr auto auto`, with the summary at inline-start and the buttons at inline-end. `--radius-pill`.
- The summary is `aria-live="polite"` and `aria-atomic="true"`. Its `::before` dot reads from `data-state`. Focusable rows get `scroll-margin-block-end: calc(var(--size-tap) * 3)`, so a focused row is never hidden under the bar.

## CSS (all in `ADMIN_STYLE`, `site-style.ts`)

No new tokens. New file constants sit beside `DAY_*`: `CONSENT_MEASURE = '40rem'`, `CONSENT_ICON_SIZE = '64px'`, `CONSENT_BOX_SIZE = '1.125rem'`, `CONSENT_MARK_RADIUS = '4px'`, `CONSENT_MODE_MIN_WIDTH = '14rem'`, `CONSENT_BUSY_OPACITY = 0.6`.

- `.admin-card:has(.consent-form){width:min(100% - 2 * var(--space-side), CONSENT_MEASURE)}` and `.admin-card:has(.consent-form) .final-icon{width/height:CONSENT_ICON_SIZE}`. These are scoped by `:has`, so the sign-in, inbox, refusal, return and approved cards do not change, and `admin-page.ts` is untouched. `.consent-form{max-width:none}` overrides the `.join-form` 28rem cap.
- `.consent-host`: chip background, `--color-text`, `--font-mono`, `--text-small`, pill radius, `padding-inline:var(--space-2)`, `direction:ltr; unicode-bidi:isolate`.
- `.consent-holds`: flex with a gap of `--space-2`, chip background, `--radius-control`, small text in `--color-text`, `text-align:start`, `margin-block-start:var(--space-4)`.
- `.consent-modes{display:grid;gap:var(--space-3);grid-template-columns:repeat(auto-fit, minmax(CONSENT_MODE_MIN_WIDTH, 1fr))}`.
- `.consent-mode`: flex start, gap `--space-3`, padding `--space-4`, `--radius-control`, glass sheen plus fill, `--glass-edge` and `--shadow-card`, `text-align:start`, `font:inherit`, `color:var(--color-text)`, `border:0`. `:hover` adds a hairline bg. `:active{transform:scale(0.98)}`. Selected (`[aria-pressed=true]`, `:has(:checked)`) gets `outline:2px solid var(--color-accent);outline-offset:-2px;background:var(--glass-sheen), var(--color-chip)`. `.consent-owner:has(:checked) .consent-warning{color:var(--color-text)}`.
- `.consent-mode-mark`: a CONSENT_BOX_SIZE square, CONSENT_MARK_RADIUS, `border:2px solid var(--color-text-muted)`. Pressed: accent fill and border, and `::after` draws the tick with `border:solid var(--color-on-action);border-width:0 2px 2px 0;rotate:45deg`. The shorthand is deliberate: the tick does not mirror in RTL, just as native boxes do not.
- `.consent-form input[type=checkbox]{flex:none;width:CONSENT_BOX_SIZE;height:CONSENT_BOX_SIZE;margin:0.2em 0 0;accent-color:var(--color-accent)}`. These are native boxes, so tri-state, forced colours and dark mode come for free.
- `.consent-tree`: grid, `padding:var(--space-1)`, `--radius-control`, glass sheen plus fill, edge plus card shadow. `.consent-select-all{border-block-end:1px solid var(--color-hairline)}` with muted 600 small text. `.consent-group + .consent-group{border-block-start:1px solid var(--color-hairline)}`.
- `.consent-choice` stops being glass and becomes a row: flex start, gap `--space-3`, `flex:1`, `min-width:0`, `min-height:var(--size-tap)`, `padding:var(--space-3)`, radius `calc(var(--radius-control) - var(--space-1))`, `overflow-wrap:anywhere`. `:hover` adds a hairline bg. `:has(:checked:not(:disabled))` adds a chip bg. `:has(:disabled){color:var(--color-text-muted);cursor:default}`. The old outline rule is removed.
- `.consent-name{display:block;font-weight:600}`, and a partly chosen workspace shows its name in `--color-accent` (`.consent-row .consent-choice:has(:indeterminate) .consent-name`). `.consent-group:not(:has([data-consent-workspace]:checked)) .consent-later` gets the visually-hidden declarations, so the hint stays in the accessible name.
- `.consent-toggle`: a `--size-tap` square, `border:0`, `background:none`, pill radius, muted colour, `cursor:pointer`, with a hairline bg and text colour on hover. `::after` draws a 0.4375rem chevron with `border:solid currentcolor;border-width:0 2px 2px 0;rotate:45deg`. `[aria-expanded=true]::after{rotate:-135deg}`.
- `.consent-projects{margin-inline-start:calc(var(--space-3) + CONSENT_BOX_SIZE / 2);padding-inline-start:calc(CONSENT_BOX_SIZE / 2);border-inline-start:1px solid var(--color-hairline)}`. This aligns the project boxes with the workspace name column.
- `.consent-summary`: flex, gap `--space-2`, small 600 text in `--color-text`, `min-width:0`. `::before` is an 8 px dot. `[data-state=none]::before` is an inset ring of `--color-text-muted`, `selection` is mint with the notice glow, and `account` is accent.
- `.consent-form:has(.join-button[aria-disabled=true]) .consent-choices{opacity:CONSENT_BUSY_OPACITY;pointer-events:none}`.
- Motion, only inside `prefers-reduced-motion: no-preference`: `.consent-picker` runs `rise` and `.consent-projects` runs `fade`, both at `--duration-base`; `.consent-toggle::after` transitions `rotate` at `--duration-quick`. The global reduce rule already strips transform transitions.
- Reduced transparency and missing backdrop support: replace `.consent-choice` in both lists with `.consent-mode,.consent-tree,.consent-actions`, which get a `--color-surface` background and no backdrop filter.
- Forced colours: `.consent-mode,.consent-tree,.consent-actions,.consent-holds,.consent-host{background:Canvas;box-shadow:none;border:1px solid CanvasText}`. Selected modes and checked rows get `outline:2px solid Highlight`. A pressed mark gets a `Highlight` fill and its tick turns `HighlightText`. The summary dot is `CanvasText`.

## Focus, keyboard, accessibility

- Tab order follows the DOM: skip link, header, Choose, the whole-account box, Select all, then for each workspace its box, its toggle and (when open) its projects, then Deny, Approve, footer. Space toggles every control. No control traps Enter.
- The fieldset and legend group the modes and the picker. Each projects block is `role="group"`, labelled by its workspace name. Choose announces "pressed" or "not pressed". Native checkboxes announce mixed when they are indeterminate (never add `aria-checked` to an input). The toggle exposes `aria-expanded`.
- Disabled project rows say why: the visible `consent-later` line under their ticked workspace.
- Contrast (light / dark): muted `#5B6285` on glass white ≥ 5.9:1 and `#A9B0D6` on `#171A2E` ≥ 8:1. Body text on the chip tint stays ≥ 12:1. The accent outline `#2F5BFF` against white is 4.9:1 (non-text, needs 3:1). The state dots are decorative; the summary text carries the meaning.
- RTL (`ar`): logical properties only (`inline-start/end`, `block-start/end`, `border-inline-start`), and `auth-styles-direction.test.ts` keeps checking every `.consent-*` line. The host chip is isolated LTR. Chevrons point down and up, so they never need mirroring.

## Copy

New keys in `consent` (ten locales):

| Key | en | pt-BR | es | de | fr |
|---|---|---|---|---|---|
| `chooseTitle` | Choose workspaces and projects | Escolher workspaces e projetos | Elegir espacios de trabajo y proyectos | Workspaces und Projekte auswählen | Choisir des espaces de travail et des projets |
| `chooseBody` | Only what you tick below. | Só o que você marcar abaixo. | Solo lo que marques abajo. | Nur das, was du unten ankreuzt. | Seulement ce que vous cochez ci-dessous. |

| Key | ja | ko | zh | ar | hi |
|---|---|---|---|---|---|
| `chooseTitle` | ワークスペースとプロジェクトを選ぶ | 워크스페이스와 프로젝트 선택 | 选择工作区和项目 | اختيار مساحات العمل والمشاريع | वर्कस्पेस और प्रोजेक्ट चुनें |
| `chooseBody` | 下でチェックしたものだけ。 | 아래에서 체크한 것만. | 仅限你在下方勾选的内容。 | فقط ما تحدده أدناه. | सिर्फ़ वही जो आप नीचे चुनें। |

These existing keys are reused unchanged: `legend`, `ownerLabel` (still the card title, pinned by a unit test), `ownerWarning`, `selectionHint`, `selectAll`, `workspaceIncludes`, `showProjects` and `hideProjects` (now visually hidden), all of `summary*`, `accountName`, `redirectOf`, `loopbackRedirectOf`, `holdsOf`, `noProjects`, `approve`, `approving` and `deny`. `summaryProjectOne` and `summaryProjectMany` also give the per-workspace count. No key is retired.

## Rejected alternatives

| Alternative | Why not |
|---|---|
| Tree always visible under the two cards | Choose would do nothing, and a long tree would bury the decision again |
| A segmented control posting a mode | It would add a radio or a named control, which ADR 0126 and the tests forbid |
| Custom-drawn checkboxes (`appearance:none`) | The tri-state, forced-colour and dark-mode redraws are risky; native boxes with `accent-color` look clean |
| A two-column desktop card (header on one side, choices on the other) | It breaks consistency with the other OAuth cards, and the sticky bar would need two homes |
| A client monogram ↔ todz "handshake" header | Clients have no trusted icon; a letter tile is decoration that implies an identity we cannot verify |
| Summary at the top or as a toast | The decision happens at Approve, so the summary belongs beside it |

## Build checklist

`apps/api/src/oauth/oauth-pages.ts`
- [ ] `redirectLineHtml`: fill the copy with a `{{host}}` slot, escape, then swap the slot for `<span class="consent-host">` around the escaped host.
- [ ] `heldLineHtml`: add the `notice-dot` span and keep the text byte-identical.
- [ ] `chooseModeHtml(copy)` (hidden button) and `ownerChoiceHtml` (the `.consent-mode consent-owner` label). Add `modesHtml`, which renders only when the owner scope is offered and includes Choose only when the picker exists.
- [ ] `selectionTreeHtml`: wrap it in `#consent-picker[data-consent-picker]` and take out the summary. `workspaceGroupHtml({ listing, index, copy })`: ids, the count line from `summaryProject*`, `consent-later`, the icon toggle without `admin-action`, and the projects `role="group"`.
- [ ] `projectChoiceHtml`: render the visually hidden `workspace › ` prefix before the escaped project name.
- [ ] `consentPageOf`: order the fieldset as legend, no-projects line, modes, picker. The bar holds the summary first, then both button tags unchanged.

`apps/api/src/oauth/oauth-consent-script.ts`
- [ ] Add `CONSENT_CHOOSE_ATTRIBUTE`, `CONSENT_PICKER_ATTRIBUTE`, `CONSENT_TOGGLE_TEXT_ATTRIBUTE`, `CONSENT_STATE_ATTRIBUTE` (`data-state`) and `export enum ConsentState { None = 'none', Selection = 'selection', Account = 'account' }`, and interpolate them into the script and the CSS.
- [ ] Anchor on `[data-consent-summary]` instead of the tree. The tree, owner box, Select all and Choose may each be absent, so no lookup may assume them.
- [ ] Implement the tri-state and mode rules above and the initial mode from restored state. The toggle writes its label into `[data-consent-toggle-text]`, never into `textContent` of the button.

`apps/api/src/site/site-style.ts`
- [ ] Add the six constants and replace the `.consent-*` block and the consent entries of the media blocks as specified.

`apps/api/src/oauth/oauth-copy*.ts`
- [ ] Add `chooseTitle` and `chooseBody` to `oauth-copy.ts` and to all nine locale files, using the table above.

Tests (mandatory)
- [ ] `test/oauth/oauth-authorize.test.ts`: the `choicesOf` expectation puts `'owner'` first (it now leads in the DOM, by design). `choiceLabelOf` reads the label text with inner tags stripped, so "Thrifty Traveler › Inbox" stays the asserted accessible name. Add: the Choose button and toggles render `hidden` with no `name`; the host chip escapes a hostile host; owner-only renders no picker; no `style=` attribute.
- [ ] `e2e/oauth.spec.ts`: the helpers press "Choose workspaces and projects" before "Show projects". Add tri-state checks: ticking every project leaves the workspace box `indeterminate` and unchecked; Select all is mixed after one tick. Add exclusivity checks (owner ↔ Choose), a check that the bar stays in the viewport at 375 px while focus is on the first workspace, and a run with JavaScript off that posts a project.

## Owner decisions

Pre-approved by the owner on 2026-12-01 ("deixa sexy"). The loop's calls are the recommendations above.
