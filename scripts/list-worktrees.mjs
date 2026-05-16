#!/usr/bin/env node
import { execSync } from 'node:child_process';
const out = execSync('git worktree list', { encoding: 'utf8' });
process.stdout.write(out);
