import { createHash } from 'node:crypto';
import { readdirSync, readFileSync } from 'node:fs';
import { posix } from 'node:path';
import { describe, expect, test } from 'vitest';
import { capturedNames, readRepositoryFile, repositoryPath } from './repository-files';

const ASSETS_FOLDER = 'apps/macos/Todz/Notes/NoteAssets';
const NOTE_ASSET_FILE = 'apps/macos/TodzKit/Sources/TodzKit/NoteAsset.swift';
const ASSET_CASE_PATTERN = /case \w+ = "([^"]+)"/g;
const DIGEST_ALGORITHM = 'sha256';
const DIGEST_ENCODING = 'hex';
const OWN_FILES = ['note.css', 'note.js'];
const VENDORED_SUMS: Record<string, string> = {
  'highlight.min.js': '8ab71eb09c51f501e5e25157d9cff100e46cc29bcbfc744d0b746d451fca7f53',
  'highlight-LICENSE.txt': '6c081431591d9df696c82dc598fe1423765b8a299b200ed00b281afd0f64c490',
  'mermaid.min.js': '336df803d87a38b70a01e736e666c8f7601d2ce42f5e47c8fafe5d721074b9a3',
  'mermaid-LICENSE.txt': 'ec9fb67dcb25eccc416ed56e1aab819222c805a2a4bfe4cb19e7556bf2ffde80',
};

function digest(name: string): string {
  return createHash(DIGEST_ALGORITHM)
    .update(readFileSync(repositoryPath(posix.join(ASSETS_FOLDER, name))))
    .digest(DIGEST_ENCODING);
}

describe('the notes renderer assets', () => {
  test.each(Object.entries(VENDORED_SUMS))('pins %s by its SHA-256', (name, sum) => {
    expect(digest(name)).toBe(sum);
  });

  test('holds only the pinned vendored files and its own stylesheet and script', () => {
    const expected = [...Object.keys(VENDORED_SUMS), ...OWN_FILES].sort();
    expect(readdirSync(repositoryPath(ASSETS_FOLDER)).sort()).toEqual(expected);
  });

  test('serves every page asset the app names and nothing it does not ship', () => {
    const named = capturedNames({ text: readRepositoryFile(NOTE_ASSET_FILE), pattern: ASSET_CASE_PATTERN }).sort();
    const shipped = readdirSync(repositoryPath(ASSETS_FOLDER)).filter((name) => !name.endsWith('.txt'));
    expect(named).toEqual(shipped.sort());
  });
});
