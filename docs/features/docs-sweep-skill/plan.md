# The docs-sweep skill — plan

Class `tooling`: the lead builds and ticks with the gate output; the reviewer refutes (HARNESS §5).

- [x] 1. Red: `tools/repository-shape/src/docs-sweep-skill.test.ts`, committed alone, 15 of 15 failing.
- [x] 2. `.agents/skills/docs-sweep/SKILL.md`: the surface map, the update rules, the proof and the table.
- [x] 3. `.claude/HARNESS.md` (layout, §4 rule, §7 gate 5, §10 row), `.agents/skills/open-pr/SKILL.md` gate 5, `.agents/skills/README.md`, `.github/pull_request_template.md`.
- [x] 4. Green: the new suite and the `shape` gate through `pnpm verify`.

## Failure modes

| Step | What breaks | Signal | Backout |
|------|-------------|--------|---------|
| 3 | `/open-pr` stops on PRs already open without the table | gate 5 names the missing table | run `/docs-sweep` and patch the body |
| 2 | a surface folder is renamed later | `docs-sweep-skill.test.ts` fails on that path | update the skill's map in the rename's PR |
