import { existsSync } from 'node:fs';
import { describe, expect, test } from 'vitest';
import { DOCS_FOLDER_OF, TRANSLATED_LANGUAGES } from './docs-languages';
import { bodyOf, frontMatterOf } from './front-matter';
import { readRepositoryFile, repositoryPath } from './repository-files';

const SKILL_FILE = '.agents/skills/docs-sweep/SKILL.md';
const CLAUDE_SKILL_FILE = '.claude/skills/docs-sweep/SKILL.md';
const OPEN_PR_SKILL_FILE = '.agents/skills/open-pr/SKILL.md';
const SKILLS_README = '.agents/skills/README.md';
const HARNESS_FILE = '.claude/HARNESS.md';
const PULL_REQUEST_TEMPLATE = '.github/pull_request_template.md';
const SKILL_NAME = 'docs-sweep';
const SKILL_COMMAND = '/docs-sweep';
const UNCOMPILED_WORD = 'Uncompiled';
const SWEEP_HEADING = '## Docs sweep';
const MAP_HEADING = '## 1. Map';
const SECTION_HEADING_PREFIX = '## ';
const TABLE_ROW_PREFIX = '| ';
const TABLE_CELL_SEPARATOR = '|';
const MAP_HEADER_CELL = 'Surface';
const OPEN_PR_SWEEP_GATE_PREFIX = '5. **Learnings and docs sweep.**';
const HARNESS_LAYOUT_LINE = '.agents/skills/      skills:';
const HARNESS_TABLE_ROW = '| `/docs-sweep` | skill |';
const HARNESS_BUILD_RULE = '**Uncompiled artifacts move with the code.**';
const LANGUAGE_FOLDER_SEPARATOR = ',';
const SURFACE_PATHS = [
  'README.md',
  'AGENTS.md',
  '.claude/HARNESS.md',
  'apps/docs/docs.json',
  'apps/docs/releases.mdx',
  'docs/screenshots',
  'apps/docs/images',
  'apps/api/public/landing',
  'apps/api/src/site',
  'docs/runbooks',
  'docs/scenarios',
  'docs/brand',
  'docs/product',
  'apps/api/public/og',
  'apps/api/public/brand',
];

function skill(): string {
  return readRepositoryFile(SKILL_FILE);
}

function mapSection(): string[] {
  const lines = bodyOf(skill()).split('\n');
  const start = lines.findIndex((line) => line.startsWith(MAP_HEADING));
  const end = lines.findIndex((line, index) => index > start && line.startsWith(SECTION_HEADING_PREFIX));
  return lines.slice(start, end);
}

function locationOf(row: string): string[] {
  const [, surface, location] = row.split(TABLE_CELL_SEPARATOR);
  if (!surface || !location) return [];
  if (surface.trim() === MAP_HEADER_CELL) return [];
  return [location];
}

function mapLocations(): string[] {
  return mapSection()
    .filter((line) => line.startsWith(TABLE_ROW_PREFIX))
    .flatMap(locationOf);
}

function translatedFolders(): string {
  const folders = TRANSLATED_LANGUAGES.map((language) => DOCS_FOLDER_OF[language]).sort();
  return `apps/docs/{${folders.join(LANGUAGE_FOLDER_SEPARATOR)}}/`;
}

describe('the docs-sweep skill', () => {
  test('is named docs-sweep and says it is the gate for uncompiled artifacts', () => {
    const header = frontMatterOf(skill());
    expect(header.name).toBe(SKILL_NAME);
    expect(header.description).toContain(UNCOMPILED_WORD);
  });

  test('is one source that Claude Code reads through the skills link', () => {
    expect(readRepositoryFile(CLAUDE_SKILL_FILE)).toBe(skill());
  });

  test.each(SURFACE_PATHS)('maps %s, which exists, as a surface to sweep', (path) => {
    expect(existsSync(repositoryPath(path))).toBe(true);
    expect(mapLocations().some((location) => location.includes(path))).toBe(true);
  });

  test('maps every translated docs folder', () => {
    expect(mapLocations().some((location) => location.includes(translatedFolders()))).toBe(true);
  });

  test('writes the sweep table that the open-pr sweep gate requires and the pull request template carries', () => {
    expect(bodyOf(skill())).toContain(SWEEP_HEADING);
    const sweepGate = readRepositoryFile(OPEN_PR_SKILL_FILE)
      .split('\n')
      .find((line) => line.startsWith(OPEN_PR_SWEEP_GATE_PREFIX));
    expect(sweepGate).toContain(SKILL_COMMAND);
    expect(sweepGate).toContain(SWEEP_HEADING);
    expect(readRepositoryFile(PULL_REQUEST_TEMPLATE)).toContain(SWEEP_HEADING);
  });

  test('is named in the skills index, the harness layout, the harness table and the build rule', () => {
    expect(readRepositoryFile(SKILLS_README)).toContain(SKILL_NAME);
    const harness = readRepositoryFile(HARNESS_FILE);
    expect(harness.split('\n').find((line) => line.startsWith(HARNESS_LAYOUT_LINE))).toContain(SKILL_NAME);
    expect(harness).toContain(HARNESS_TABLE_ROW);
    expect(harness).toContain(HARNESS_BUILD_RULE);
  });
});
