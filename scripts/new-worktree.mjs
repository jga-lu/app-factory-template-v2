#!/usr/bin/env node
// Cross-platform worktree creator. Works on Linux (Codex Cloud), macOS, Windows (Codex Desktop, Claude Code).
import { execSync } from 'node:child_process';
import { existsSync, mkdirSync, writeFileSync } from 'node:fs';
import { resolve, join, basename } from 'node:path';
import { parseArgs } from 'node:util';

const { values } = parseArgs({
  options: {
    issue: { type: 'string' },
    slug: { type: 'string' },
    base: { type: 'string', default: 'main' },
    root: { type: 'string', default: '../worktrees' },
    'dry-run': { type: 'boolean', default: false },
  },
});

const issue = values.issue;
const slugIn = values.slug;
if (!issue || !slugIn) {
  console.error('Usage: npm run worktree:new -- --issue <n> --slug <slug> [--base main] [--root ../worktrees] [--dry-run]');
  process.exit(1);
}

const safeSlug = slugIn.trim().toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '');
if (!safeSlug) {
  console.error('Slug must contain at least one letter or number.');
  process.exit(1);
}

const sh = (cmd) => execSync(cmd, { encoding: 'utf8' }).trim();
const run = (cmd) => {
  console.log(`> ${cmd}`);
  if (!values['dry-run']) execSync(cmd, { stdio: 'inherit' });
};

const repoRoot = sh('git rev-parse --show-toplevel');
const repoName = basename(repoRoot);
const branch = `issue-${issue}-${safeSlug}`;
const rootAbs = resolve(repoRoot, values.root);
const worktreePath = join(rootAbs, `${repoName}-issue-${issue}-${safeSlug}`);

console.log(`Repository: ${repoRoot}`);
console.log(`Base branch: ${values.base}`);
console.log(`Branch: ${branch}`);
console.log(`Worktree: ${worktreePath}`);

const existing = sh(`git branch --list ${branch}`);
if (existing) {
  console.error(`Branch '${branch}' already exists. Select the existing worktree or choose a different slug.`);
  process.exit(1);
}
if (existsSync(worktreePath)) {
  console.error(`Worktree path already exists: ${worktreePath}`);
  process.exit(1);
}

mkdirSync(rootAbs, { recursive: true });

let baseRef = values.base;
const remotes = sh('git remote');
if (remotes.split(/\r?\n/).includes('origin')) {
  run('git fetch origin');
  const remoteBranch = sh(`git branch --remotes --list origin/${values.base}`);
  if (remoteBranch) baseRef = `origin/${values.base}`;
}

run(`git worktree add -b ${branch} "${worktreePath}" ${baseRef}`);

if (!values['dry-run']) {
  writeFileSync(join(worktreePath, '.agent-scope'), worktreePath + '\n');
}

console.log('');
console.log('Next:');
console.log(`  cd "${worktreePath}"`);
console.log(`  export AGENT_WORKTREE_PATH="${worktreePath}"   # or: $env:AGENT_WORKTREE_PATH = "${worktreePath}"`);
console.log('  Read AGENTS.md, docs/ORCHESTRATION.md, and docs/WORKTREES.md before editing.');
console.log(`  Copy docs/AGENT_BRIEF_TEMPLATE.md to docs/agent-briefs/issue-${issue}.md and fill it in.`);
