#!/usr/bin/env node
// Applies .github/labels.yml to a target repo using `gh`. Cross-platform replacement for the .ps1 version.
import { execSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { parseArgs } from 'node:util';

const { values } = parseArgs({ options: { repo: { type: 'string' } } });
if (!values.repo) {
  console.error('Usage: node scripts/apply-github-labels.mjs --repo <owner/name>');
  process.exit(1);
}

const yml = readFileSync('.github/labels.yml', 'utf8');
const entries = [];
let current = null;
for (const raw of yml.split(/\r?\n/)) {
  const line = raw.trim();
  if (line.startsWith('- name:')) {
    if (current) entries.push(current);
    current = { name: line.replace('- name:', '').trim() };
  } else if (line.startsWith('color:')) {
    current.color = line.replace('color:', '').trim().replace(/^"|"$/g, '');
  } else if (line.startsWith('description:')) {
    current.description = line.replace('description:', '').trim();
  }
}
if (current) entries.push(current);

for (const e of entries) {
  const args = ['label', 'create', e.name, '--repo', values.repo, '--color', e.color, '--description', e.description, '--force'];
  try {
    execSync(`gh ${args.map(a => JSON.stringify(a)).join(' ')}`, { stdio: 'inherit' });
  } catch (err) {
    console.error(`Failed to apply label ${e.name}:`, err.message);
  }
}
