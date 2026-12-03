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
];

function skill(): string {
  return readRepositoryFile(SKILL_FILE);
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

  test.each(SURFACE_PATHS)('names %s, which exists, as a surface to sweep', (path) => {
    expect(existsSync(repositoryPath(path))).toBe(true);
    expect(bodyOf(skill())).toContain(path);
  });

  test('names every translated docs folder', () => {
    expect(bodyOf(skill())).toContain(translatedFolders());
  });

  test('writes the sweep table that open-pr requires and the pull request template carries', () => {
    expect(bodyOf(skill())).toContain(SWEEP_HEADING);
    const openPullRequest = readRepositoryFile(OPEN_PR_SKILL_FILE);
    expect(openPullRequest).toContain(SKILL_COMMAND);
    expect(openPullRequest).toContain(SWEEP_HEADING);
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
