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

**Evidence:** `git ls-tree -r` on commits `7f68731` and `5e60047` showed 15 `obj/` files and `src/KnowledgeAssistant.Api/appsettings.Development.json` tracked. At `7f68731`, `.gitignore` contained `**/obj/` and `src/KnowledgeAssistant.Api/obj/`; `9433f16` removed the explicit `src/KnowledgeAssistant.Api/obj/` line, leaving `**/obj/` and `[Oo]bj/`. `git check-ignore` produced no output for those tracked paths because Git skips tracked files by default. Build runs then produced `M` entries for `obj/` paths in `git status`. In commit `13a404e`, with explicit human approval, `git rm -r --cached` removed all 15 `obj/` files and `appsettings.Development.json` from the index; `git ls-files` afterwards returned none for them and they stayed on disk ignored.

**Lesson:** `.gitignore` only affects untracked files. Check tracking with `git ls-files` or `git ls-tree -r HEAD` (`git check-ignore --no-index` tests patterns regardless of tracking) before assuming an ignore rule is broken or editing `.gitignore`. `git restore -- <dir>` can fail with `pathspec ... did not match any files known to git` when paths do not match tracked files; pass exact tracked paths. Before removing tracked files from the index (`git rm -r --cached`), check task authorization and approval rules in `GUARDRAILS.md` sections 7 and 9.

**Applies to:** Any task involving ignored-looking files that still appear in `git status`.

---

### LES-002: Check branch and remote state before diagnosing Git branch or remote issues

**Date:** 2026-12-30

**Scope:** Git branches, remote state (human pushes)

**Evidence:** `git reflog show` records `checkout: moving from master to feature/architecture-documentation` at `7f68731` (2026-12-30 12:28:32 +0000), showing local work started on `master`. On 2026-12-30, `git ls-remote --heads origin` for `https://github.com/fadifreij/AiEngineerFactory.git` returned two refs: `refs/heads/master` (`7f68731`) and `refs/heads/feature/architecture-documentation` (`0e14650`). Earlier session notes reported an empty remote branch list and a protected branch name different from local `master` that could not be reproduced against the remote; the human subsequently confirmed `master` as the protected branch (`DECISIONS.md` DEC-008).

**Lesson:** Verify current branch and remote state with `git branch --show-current`, `git branch -a`, `git remote -v`, `git ls-remote --heads origin`, and `git reflog` (for local checkout history) instead of trusting stale notes or assuming remote branch names. If a human reports a push failure, read the full error output they provide (auth/scope/ref lines) rather than the summary line alone. For push/branch permissions follow `GUARDRAILS.md` section 9 (`DECISIONS.md` DEC-008, DEC-009); for credential handling follow `GUARDRAILS.md` sections 1 and 12.

**Applies to:** Branch-name mismatches, unexpected remote refs, and diagnosing push errors reported by a human.

---

### LES-003: Verify actual filenames and configuration before writing commands or docs

**Date:** 2026-12-30

**Scope:** Documentation, verification command selection

**Evidence:** The actual solution file is `AIEngineeringFactory.slnx`, not `.sln`. `AGENTS.md` never referenced `.sln` (`git log --all -S 'AIEngineeringFactory.sln' -- AGENTS.md` returned nothing), but `ARCHITECTURE.md` section 16 claimed it did and `DECISIONS.md` / `MEMORY.md` repeated that claim. Git history shows `KnoledgeAssistant.Api.csproj` (`1eb9b06`) was renamed to `KnowledgeAssistant.Api.csproj` in `9433f16`, while namespaces, `.http`, and `.slnx` still had the typo until `13a404e` fixed them. `package.json` scripts include `ng`, `start`, `build`, `watch`, `test`, and `serve:ssr:knowledge-assistant-web`.

**Lesson:** Inspect the repository (`git ls-files`, `*.csproj`, `.slnx`, `package.json`) before writing command references or policy text (`AGENTS.md` sections 2, 6; `VERIFICATION.md` section 2). When documentation and repository state disagree, record the conflict and use verified repository state for commands. Re-check after partial fixes, because renaming a `.csproj` alone can leave namespaces, `.http`, and solution entries inconsistent.

**Applies to:** Writing `.harness/` documents, selecting `dotnet`/`npm` commands, or describing project structure.

---

### LES-004: Keep policy edits strictly scoped and approval-gated

**Date:** 2026-12-30

**Scope:** `.harness/` documentation tasks

**Evidence:** `git show --stat` on commits `9d9cc6d`, `0e7846e`, `0e14650`, and `5e60047` shows each touched only its assigned `.harness/` policy files. Conversely, commit `13a404e` touched `AIEngineeringFactory.slnx`, API source/`.http` files, and the Git index under explicit task authorization, and a later policy-settlement task explicitly authorized editing `AGENTS.md` and `.harness/` together and committing. Edit permissions and Git permissions are governed respectively by `GUARDRAILS.md` section 7 and `GUARDRAILS.md` section 9.

**Lesson:** Read only the governance sections relevant to the files and actions in scope (`AGENTS.md` section 8; `WORKFLOW.md` section 4), apply only the assigned changes, and verify scope with `git status`/`git diff` before reporting or committing. Check authorization and commit/push rules in `GUARDRAILS.md` sections 7 and 9 rather than assuming from earlier tasks. Reject truncated or ambiguous instructions rather than guessing intent.

**Applies to:** Any task that modifies `.harness/` policy documents.

---

### LES-005: Verify only what was executed, and re-verify after modifications

**Date:** 2026-12-30

**Scope:** Verification and completion reporting

**Evidence:** For commit `13a404e`, `dotnet restore AIEngineeringFactory.slnx`, `dotnet build AIEngineeringFactory.slnx`, and `dotnet test AIEngineeringFactory.slnx` (repository root) plus `npm run build` and `npm test -- --watch=false` (`src/KnowledgeAssistant.Web`) were executed and exited 0 after the fixes, and were re-run after committing with exit code 0 rather than relying on the earlier runs.

**Lesson:** Apply `VERIFICATION.md` sections 8 and 9: distinguish implementation completion from verification completion, report unexecuted/blocked/failing checks explicitly, and re-run the relevant checks after modifications instead of relying on a previously passing run.

**Applies to:** All implementation and verification tasks.

## 5. Lesson Governance

- New lessons MUST include concrete evidence and SHOULD be added at the end of a completed task only after verification results are known.
- Modifying this document requires an explicitly assigned task and explicit human approval (`GUARDRAILS.md` sections 7, 11).
- Review relevant lessons alongside `MEMORY.md` at the start of significant tasks (`AGENTS.md` section 8; `WORKFLOW.md` section 4).
