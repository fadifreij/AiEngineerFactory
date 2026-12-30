# Project Lessons

## 1. Purpose

This document records lessons learned from actual tasks in this repository so future agents can avoid repeating mistakes and reuse effective practices.

It complements the other `.harness/` documents:
- `.harness/MEMORY.md` holds durable verified facts.
- `.harness/DECISIONS.md` holds authoritative architectural and technical choices.
- `.harness/GUARDRAILS.md` and `.harness/WORKFLOW.md` hold binding rules.
- `.harness/VERIFICATION.md` holds verification standards.

Lessons here are advisory observations backed by specific task evidence; they do not create new policy or override `AGENTS.md`, `GUARDRAILS.md`, or `WORKFLOW.md`.

## 2. Lesson Principles

Agents MUST:

1. Record only lessons grounded in observed outcomes from an actual task, with commands/results or concrete evidence.
2. Include a date, scope, evidence, and actionable guidance for each lesson.
3. Distinguish confirmed lessons from hypotheses or suggestions.
4. Never record secrets or sensitive data (`GUARDRAILS.md` sections 1, 12).
5. Avoid duplicating rules already stated in `GUARDRAILS.md`, `WORKFLOW.md`, or `VERIFICATION.md`; reference them instead.

Agents MUST NOT:

- Promote unverified observations into shared engineering knowledge (`AGENTS.md` section 9; `GUARDRAILS.md` section 14).
- Record a passing result as a lesson when the relevant checks were not actually re-run (`VERIFICATION.md` section 9).
- Use a lesson to justify bypassing an approval checkpoint (`GUARDRAILS.md` section 10; `WORKFLOW.md` section 7).

## 3. Lesson Format

Each lesson uses this format (template, not a lesson entry):

### LES-000: [Short Title]

**Date:** YYYY-MM-DD

**Scope:** [Area or task type]

**Evidence:** [Commands, observed output, or specific repository state]

**Lesson:** [What happened and what to do differently]

**Applies to:** [Situations where this guidance matters]

---

## 4. Recorded Lessons

### LES-001: Tracked files are unaffected by `.gitignore`

**Date:** 2026-12-30

**Scope:** Git hygiene, build artifacts

**Evidence:** `git status` showed `M` entries for `obj/` files under `src/KnowledgeAssistant.Api/obj` and `tests/KnowledgeAssistant.Core.Tests/obj`; `git check-ignore` produced no output for them. `.gitignore` contained `[Oo]bj/`, `**/obj/`, and `src/KnowledgeAssistant.Api/obj/`. `git ls-files` confirmed 15 `obj/` files and `src/KnowledgeAssistant.Api/appsettings.Development.json` are tracked.

**Lesson:** `.gitignore` only ignores untracked files. Investigate whether files are tracked with `git ls-files` before assuming an ignore rule is misconfigured or editing `.gitignore`. `git restore -- <dir>` can fail with `pathspec ... did not match any files known to git`; restore exact tracked paths instead. Do not untrack committed artifacts without explicit human approval (`GUARDRAILS.md` section 7).

**Applies to:** Any task involving ignored-looking files that still appear in `git status`.

---

### LES-002: Check branch and remote state before attributing push failures

**Date:** 2026-12-30

**Scope:** Git push, authentication

**Evidence:** `git ls-remote --heads origin` returned empty for `https://github.com/fadifreij/AiEngineerFactory.git`; a push returned the generic `error: failed to push some refs to 'https://github.com/fadifreij/AiEngineerFactory.git'`. The local branch was `master` while the user referred to `main`.

**Lesson:** Inspect `git branch --show-current`, `git remote -v`, and `git ls-remote --heads origin` and capture the full error output (including auth/scope lines) before diagnosing a push failure; do not assume the cause from the summary line alone. Never embed or log credentials or tokens (`GUARDRAILS.md` sections 1, 12).

**Applies to:** Push failures, branch mismatch, or first-time remote publication.

---

### LES-003: Verify actual filenames and configuration before writing commands or docs

**Date:** 2026-12-30

**Scope:** Documentation, verification command selection

**Evidence:** `AGENTS.md` and analysis materials refer to `AIEngineeringFactory.sln`, but the real file is `AIEngineeringFactory.slnx`; the API project file reads `KnoledgeAssistant.Api.csproj` while documentation uses `KnowledgeAssistant.Api`; `package.json` defines `serve:ssr:knowledge-assistant-web`, `build`, `test`, and `start`.

**Lesson:** Inspect the repository before writing command references or policy text (`AGENTS.md` sections 2, 6; `VERIFICATION.md` section 2). When documentation and repository state disagree, record the conflict and use the real state for commands rather than silently assuming the documentation is correct.

**Applies to:** Writing `.harness/` documents, selecting `dotnet`/`npm` commands, or describing project structure.

---

### LES-004: Keep policy edits strictly scoped and approval-gated

**Date:** 2026-12-30

**Scope:** `.harness/` documentation tasks

**Evidence:** Targeted correction tasks specified one `.harness/` file at a time and explicitly forbade changes to application code, other policy files, dependencies, versions, and Git staging/commit/push.

**Lesson:** Read all referenced governance documents first, apply only the requested changes to the assigned file, verify with `git status`/`git diff`, and stop for human review. Reject truncated or ambiguous instructions rather than guessing intent.

**Applies to:** Any task that modifies `.harness/` policy documents.

---

### LES-005: Verify only what was executed, and re-verify after modifications

**Date:** 2026-12-30

**Scope:** Verification and completion reporting

**Evidence:** Verification standards require reporting exact commands and actual results, distinguishing implementation completion from verification completion, and rerunning all relevant checks after code/config changes address a failure.

**Lesson:** Do not claim full verification when checks are unexecuted, blocked, or failing; report them explicitly (`VERIFICATION.md` sections 8, 9). A previously passing command does not validate later modifications.

**Applies to:** All implementation and verification tasks.

## 5. Lesson Governance

- New lessons MUST include concrete evidence and SHOULD be added at the end of a completed task only after verification results are known.
- Modifying this document requires an explicitly assigned task and explicit human approval (`GUARDRAILS.md` sections 7, 11).
- Review relevant lessons alongside `MEMORY.md` at the start of significant tasks (`AGENTS.md` section 8; `WORKFLOW.md` section 4).
