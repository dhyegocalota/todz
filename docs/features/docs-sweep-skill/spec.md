# The docs-sweep skill

**Status:** Shipped 2026-12-03
**Tier:** 🟢
**Owner approval:** approved 2026-12-03 by the owner's request: "já cria regras no harness aí pra atualizar as coisas que não são compiladas, tipo documentação, prints. Sempre fazer essa verificação com o skill"
**ADRs:** none (no alternative was weighed: the owner named the mechanism, a skill run on every branch)
**Not changing:** the `remind-docs.sh` Stop hook, the `verify` gates, the product

## Problem

Docs pages in ten languages, screenshots, the website's copy, runbooks and release notes are not compiled, so nothing fails when a change makes them wrong. `/open-pr` gate 5 only read the nearest README, and the owner found many stale screenshots in the README, the docs and the site.

## Change

- A new in-house skill, `docs-sweep`, maps the branch's diff to every uncompiled surface, updates each affected one in the same branch (screenshots retaken from the current build with fictional data), and prints a `## Docs sweep` table with one row per surface.
- HARNESS §4 gains the rule "Uncompiled artifacts move with the code"; §7 gate 5 and `/open-pr` gate 5 run the skill and stop without its table; the skills index, the harness layout and the harness table name it; the pull request template carries the section.

## Test list

- `docs-sweep-skill.test.ts` pins the skill's name and description, the `.claude/skills` link, every surface path it names (each must exist, so a rename fails), every translated docs folder, the table heading in the skill, `/open-pr` and the template, and the skill's place in the skills index, the harness layout, the harness table and the build rule.
