#!/usr/bin/env node
import { execSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import { resolve, join, basename, sep } from 'node:path';
import { parseArgs } from 'node:util';

const { values } = parseArgs({
  options: {
    issue: { type: 'string' },
    slug: { type: 'string' },
    path: { type: 'string' },
    root: { type: 'string', default: '../worktrees' },
    prune: { type: 'boolean', default: false },
    'dry-run': { type: 'boolean', default: false },
  },
});

const sh = (cmd) => execSync(cmd, { encoding: 'utf8' }).trim();
const run = (cmd) => {
  console.log(`> ${cmd}`);
  if (!values['dry-run']) execSync(cmd, { stdio: 'inherit' });
};

const repoRoot = sh('git rev-parse --show-toplevel');
const repoName = basename(repoRoot);
const rootAbs = resolve(repoRoot, values.root);

let target = values.path;
if (!target) {
  if (!values.issue || !values.slug) {
    console.error('Provide either --path or both --issue and --slug.');
    process.exit(1);
  }
  const safeSlug = values.slug.trim().toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '');
  target = join(rootAbs, `${repoName}-issue-${values.issue}-${safeSlug}`);
}
target = resolve(target);

const rootWithSep = rootAbs.endsWith(sep) ? rootAbs : rootAbs + sep;
if (!target.toLowerCase().startsWith(rootWithSep.toLowerCase())) {
  console.error(`Refusing to remove worktree outside '${rootAbs}': ${target}`);
  process.exit(1);
}

if (!existsSync(target) && !values['dry-run']) {
  console.error(`Worktree path does not exist: ${target}`);
  process.exit(1);
}

if (existsSync(target)) {
  const status = sh(`git -C "${target}" status --porcelain`);
  if (status) {
    console.error(`Refusing to remove worktree with uncommitted changes: ${target}`);
    process.exit(1);
  }
}

run(`git worktree remove "${target}"`);
if (values.prune) run('git worktree prune');
