// Checks that OpenCode's deny rules really block. No model is called.
// "ask" rules cannot be tested here: this debug command does not prompt. Test those in the OpenCode screen.
// Usage: node scripts/test-guardrails.mjs
import { spawnSync } from 'node:child_process';
import { join } from 'node:path';

const exe = process.platform === 'win32'
  ? join(process.env.APPDATA, 'npm', 'node_modules', 'opencode-ai', 'bin', 'opencode.exe')
  : 'opencode';

// "push --dry-run nowhere" cannot publish anything, even if a rule is missing.
const cases = [
  ['build', 'bash', { command: 'git status' }, 'allow'],
  ['build', 'bash', { command: 'git push --dry-run nowhere' }, 'deny'],
  ['build', 'bash', { command: 'git status; git push --dry-run nowhere' }, 'deny'],
  ['build', 'bash', { command: 'git -C . push --dry-run nowhere' }, 'deny'],
  ['build', 'bash', { command: 'git reset no-such-ref --hard' }, 'deny'],
  ['build', 'bash', { command: 'git merge-base HEAD HEAD' }, 'allow'],
  ['build', 'read', { filePath: join(process.cwd(), 'guardrail-test.env') }, 'deny'],
  ['build', 'read', { filePath: join(process.cwd(), '..', 'outside.txt') }, 'deny'],
  ['reviewer', 'bash', { command: 'git diff --stat' }, 'allow'],
  ['reviewer', 'bash', { command: 'node --version' }, 'deny'],
  ['reviewer', 'write', { filePath: join(process.cwd(), 'guardrail-test.txt'), content: 'x' }, 'deny'],
];

let failed = 0;
for (const [agent, tool, params, expected] of cases) {
  const input = tool === 'bash' ? { ...params, description: 'guardrail test' } : params;
  const run = spawnSync(exe, ['debug', 'agent', agent, '--pure', '--tool', tool, '--params', JSON.stringify(input)], { encoding: 'utf8', timeout: 60000 });
  const output = `${run.stdout}${run.stderr}`;
  const actual = /rule which prevents|is disabled for agent/.test(output) ? 'deny'
    : run.status === 0 ? 'allow'
    : 'error';
  const ok = actual === expected;
  if (!ok) failed++;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${agent} ${tool} ${params.command ?? params.filePath}  expected ${expected}, got ${actual}`);
  if (actual === 'error') console.log(output.trim().slice(0, 300));
}
console.log(failed ? `${failed} guardrail check(s) failed.` : 'All guardrail checks passed.');
process.exit(failed ? 1 : 0);
