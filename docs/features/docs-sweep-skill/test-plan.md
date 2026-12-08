# The docs-sweep skill — test plan

Class `tooling`: ticked by the lead with the gate output (HARNESS §5); no tester and no walk.

## Unit

- [x] Red first: the suite fails 15 of 15 before the skill exists — evidence: commit e61c74e1, ENOENT on `.agents/skills/docs-sweep/SKILL.md` and the skills index without `docs-sweep`.
- [x] Green: `docs-sweep-skill.test.ts` passes 20 of 20 after the review round — evidence: `npx vitest run src/docs-sweep-skill.test.ts` in `tools/repository-shape`.

## Edge cases

- [x] A surface path is renamed, or its row leaves the map: the `test.each` row for that path fails — evidence: each of the fifteen paths must exist and sit in the "Lives in" column of the map table, parsed from section 1 only.
- [x] A docs language is added or removed: the translated-folders test fails until the skill's brace list matches `docs-languages.ts` — evidence: the expected list is derived from `TRANSLATED_LANGUAGES`.
- [x] `/open-pr` gate 5 stops calling the skill or the template loses the section: the table test fails — evidence: it reads the gate 5 line of `open-pr/SKILL.md` and `.github/pull_request_template.md`.

## Gate

- [x] `pnpm verify` green on the branch — evidence: `verify: 7 gates green` on the review-round commit, quoted in the PR body.
