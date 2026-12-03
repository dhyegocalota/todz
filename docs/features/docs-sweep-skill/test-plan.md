# The docs-sweep skill — test plan

Class `tooling`: ticked by the lead with the gate output (HARNESS §5); no tester and no walk.

## Unit

- [x] Red first: the suite fails 15 of 15 before the skill exists — evidence: the commit `test(harness): pin the docs-sweep skill and where the harness calls it`, ENOENT on `.agents/skills/docs-sweep/SKILL.md` and the skills index without `docs-sweep`.
- [x] Green: `docs-sweep-skill.test.ts` passes 15 of 15 — evidence: `npx vitest run src/docs-sweep-skill.test.ts` in `tools/repository-shape`.

## Edge cases

- [x] A surface path the skill names is renamed: the `test.each` row for that path fails — evidence: the row checks `existsSync` and the body for each of the ten paths.
- [x] A docs language is added or removed: the translated-folders test fails until the skill's brace list matches `docs-languages.ts` — evidence: the expected list is derived from `TRANSLATED_LANGUAGES`.
- [x] `/open-pr` stops calling the skill or the template loses the section: the table test fails — evidence: it reads `open-pr/SKILL.md` and `.github/pull_request_template.md`.

## Gate

- [x] `pnpm verify` green on the branch — evidence: its closing line, pasted in the PR comment.
