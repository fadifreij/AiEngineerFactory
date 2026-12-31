# Project Decision Log

## 1. Purpose

This document records the architectural, technical, and implementation decisions made throughout the project.

It serves as the single source of truth for understanding:
- What decisions have been made.
- Why those decisions were made.
- Which alternatives were considered.
- What constraints must be respected.
- Which decisions are still open.

This document supplements the root `AGENTS.md` and the policy documents under `.harness/` (`ARCHITECTURE.md`, `GUARDRAILS.md`, `WORKFLOW.md`, `VERIFICATION.md`, `REVIEW_POLICY.md`); select documents to read per `AGENTS.md` section 8. It records actual decisions evidenced in the repository and clearly distinguishes accepted decisions from proposed or planned ones; agents MUST NOT treat proposed or planned decisions as implemented.

## 2. Decision Principles

All project decisions should follow these principles:

1. Prefer simplicity over unnecessary complexity.
2. Prioritize maintainability and readability.
3. Follow established industry standards and best practices.
4. Avoid introducing dependencies without a clear justification.
5. Consider security, performance, and scalability.
6. Maintain consistency with previously accepted decisions.
7. Challenge existing decisions when new evidence justifies a change.

Significant architectural or technical decisions MUST also respect the boundaries in `ARCHITECTURE.md` and the approval checkpoints in `GUARDRAILS.md` section 10 and `WORKFLOW.md` section 7.

---

## 3. Decision Records

Each significant decision must follow this format (template, not a decision record):

### [Decision Title]

**Status:** Proposed | Accepted | Superseded | Rejected

**Date:** YYYY-MM-DD

**Context:**

Describe the problem, requirements, and circumstances that require a decision.

**Decision:**

Clearly describe the chosen approach.

**Alternatives Considered:**

Describe alternative approaches and why they were not selected.

**Rationale:**

Explain why this decision is the best option.

**Consequences:**

Describe the benefits, limitations, trade-offs, and potential risks.

---

### DEC-001: .NET 10 with pinned SDK 10.0.400

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

The backend projects (`KnowledgeAssistant.Core`, `KnowledgeAssistant.Api`, `KnowledgeAssistant.Core.Tests`) and `global.json` were created as the repository baseline (`ARCHITECTURE.md` sections 3, 16); `AGENTS.md` section 2 identifies .NET 10 / ASP.NET Core as the backend stack.

**Decision:**

Target `net10.0` for all .NET projects and pin the SDK to `10.0.400` with `rollForward: latestPatch` and `allowPrerelease: false` in `global.json`. Verification uses solution-level commands against `AIEngineeringFactory.slnx` (`VERIFICATION.md` section 4).

**Alternatives Considered:**

- Unpinned/latest SDK: rejected because it breaks build reproducibility across agents and machines.
- Prerelease SDK: rejected to avoid unstable tooling (`allowPrerelease: false`).

**Rationale:**

Pinning the SDK and target framework gives every agent a deterministic, reproducible .NET build environment consistent with the existing project configuration.

**Consequences:**

- Benefits: reproducible builds; clear baseline for verification commands.
- Limitations: SDK upgrades require explicit human approval (`GUARDRAILS.md` section 3).
- Risks: pinned SDK may need periodic review as .NET 10 patches and tooling evolve.

---

### DEC-002: Angular 21 standalone with SSR/prerendering and Vitest

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

`src/KnowledgeAssistant.Web` was scaffolded with Angular CLI 21.2.6 (`ARCHITECTURE.md` sections 7, 16); `AGENTS.md` section 2 identifies Angular as the frontend stack.

**Decision:**

Use Angular 21 standalone components with SSR/prerendering (`outputMode: "server"`), `npm` as the package manager, `@angular/build:application` / `@angular/build:unit-test`, and Vitest for unit tests. Prefer `npm ci` for reproducible dependency installation (`VERIFICATION.md` section 5).

**Alternatives Considered:**

- Non-SSR SPA: rejected because the existing project is already configured with SSR/prerendering.
- Alternate test runner or package manager: rejected as unnecessary deviation from `angular.json` and `package.json`.

**Rationale:**

Aligns with the existing scaffold and avoids unapproved dependency or tooling changes; `npm ci` plus a committed `package-lock.json` keeps installs reproducible.

**Consequences:**

- Benefits: consistent tooling; reproducible installs and checks.
- Limitations: framework and major package upgrades require explicit human approval (`GUARDRAILS.md` section 3).
- Risks: SSR/prerender configuration must be revisited when dynamic, authenticated UI is introduced.

---

### DEC-003: Inward dependency direction and Core independence

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

`AIEngineeringFactory.slnx` lists three .NET projects (Core, Api, Core.Tests). Api and Core.Tests reference Core; Core has zero project references and zero NuGet packages (`ARCHITECTURE.md` sections 3, 4).

**Decision:**

Keep dependency direction inward toward `KnowledgeAssistant.Core`. Core MUST remain independent of ASP.NET Core, Angular, SQL Server, and OpenCode; application logic stays out of controllers and infrastructure is introduced behind interfaces registered by the host.

**Alternatives Considered:**

- Placing domain/application logic directly in the API project: rejected because it violates `AGENTS.md` section 4 and couples business rules to ASP.NET Core.
- Adding infrastructure packages to Core: rejected because it breaks Core independence.

**Rationale:**

Protects the domain/application layer from framework and infrastructure coupling and keeps the architecture testable and reviewable.

**Consequences:**

- Benefits: clean boundary; Core unit-testable without infrastructure.
- Limitations: requires interfaces and DI wiring as features are added.
- Risks: reversing dependency direction or adding a new layer requires prior human approval (`GUARDRAILS.md` sections 2, 3).

---

### DEC-004: Solution file format `.slnx`

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

The repository contains `AIEngineeringFactory.slnx` (XML solution format), while earlier `ARCHITECTURE.md` section 16 and derived analysis materials referred to `AIEngineeringFactory.sln` (original text also attributed `.sln` to `AGENTS.md` section 8 — see correction note below).

> **Correction note (2026-12-30):** `AGENTS.md` never contained `.sln` (`git log --all -S 'AIEngineeringFactory.sln' -- AGENTS.md` is empty; `AGENTS.md` appears in only one commit, `7f68731`). The `.sln` claims existed only in `ARCHITECTURE.md` section 16 and `.harness/` documents derived from it (`DECISIONS.md`, `MEMORY.md`, `LESSONS.md`); those claims were corrected in the policy-settlement commit.

**Decision:**

Use `AIEngineeringFactory.slnx` as the solution file for solution-level verification (see `VERIFICATION.md` section 4) until a human approves any change to the solution format or scope.

**Alternatives Considered:**

- Converting to classic `.sln`: rejected as an unapproved change with no demonstrated need.
- Managing projects individually without a solution: rejected because solution-level verification is the standard reference.

**Rationale:**

Follows the actual repository state rather than an assumed filename, and preserves deterministic verification commands.

**Consequences:**

- Benefits: verification commands reference the real file.
- Limitations: documentation references to `.sln` remain an inconsistency to resolve (`ARCHITECTURE.md` section 16). *(Resolved 2026-12-30: `.sln` claims in `ARCHITECTURE.md`, `DECISIONS.md`, `MEMORY.md`, and `LESSONS.md` corrected; `AGENTS.md` never had one — see correction note above.)*
- Risks: adding `KnowledgeAssistant.Web` to the solution is still an open decision (`OD-002`).

---

### DEC-005: Separation of Database Search and PDF Search with independent authorization

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

`AGENTS.md` section 1 requires two separate experiences: Database Search over authorized SQL Server data, and PDF Search over uploaded PDFs with document/page citations. Neither is implemented in the Phase-1 scaffold (`ARCHITECTURE.md` sections 5, 13).

**Decision:**

Keep the two search workflows and data-source boundaries distinct and enforce authorization independently for each. Shared infrastructure is permitted only when explicitly designed for reuse and when isolation between the experiences is preserved; merging data sources, authorization scopes, or result/citation models into an uncontrolled shared path is prohibited (`GUARDRAILS.md` section 2).

**Alternatives Considered:**

- A single unified search pipeline over all data: rejected due to authorization-scope leakage and citation-integrity risks.
- Fully duplicated infrastructure with no shared components: rejected as unnecessarily restrictive when isolation can be preserved.

**Rationale:**

Honors the product requirement and security boundaries while allowing deliberate, isolated reuse of common infrastructure.

**Consequences:**

- Benefits: independent authorization and clear data-source boundaries.
- Limitations: neither workflow exists yet; this is a binding constraint for future implementation.
- Risks: premature sharing of components could leak authorization scope or citations if isolation is not verified.

---

### DEC-006: Harness governance documents under `.harness/`

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

`AGENTS.md` section 8 and `ARCHITECTURE.md` section 1 call for Phase-1 policy documents under `.harness/` to coordinate coding agents.

**Decision:**

Maintain the harness policy set under `.harness/`: `ARCHITECTURE.md`, `GUARDRAILS.md`, `WORKFLOW.md`, `VERIFICATION.md`, `DECISIONS.md`, `MEMORY.md`, `LESSONS.md`, and `REVIEW_POLICY.md`, with root `AGENTS.md` preserved and no nested `AGENTS.md` files. Modifying `.harness/` policy documents requires an explicitly assigned policy-editing task and explicit human approval (`GUARDRAILS.md` sections 7, 11).

**Alternatives Considered:**

- Embedding all rules in root `AGENTS.md`: rejected to keep agent instructions concise and policies separately maintainable.
- Allowing agents to edit policy documents freely: rejected to prevent silent weakening of guardrails.

**Rationale:**

Separates stable agent instructions from detailed, reviewable policies and protects the governance set from unapproved changes.

**Consequences:**

- Benefits: modular, reviewable policies; explicit edit control.
- Limitations: `REVIEW_POLICY.md` is not yet created. *(Resolved 2026-12-30: `REVIEW_POLICY.md` created and adopted via DEC-014.)*
- Risks: stale statements in `ARCHITECTURE.md` section 1 ("only `ARCHITECTURE.md` exists today") remain to be reconciled. *(Resolved 2026-12-30: `ARCHITECTURE.md` section 1 and `AGENTS.md` section 8 updated to reflect the existing files and reference `REVIEW_POLICY.md`; `TASK_TEMPLATE.md` is also tracked under `.harness/`.)*

---

### DEC-007: SQL Server 2025 Express with VECTOR for planned search

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

`AGENTS.md` section 2 names SQL Server generically as the database; the project target has been stated as SQL Server 2025 Express with `VECTOR` capabilities for semantic/vector search over PDF content. No SQL Server packages, `DbContext`, or vector configuration exist in the repository (`ARCHITECTURE.md` sections 8, 9, 16).

**Decision:**

Adopt SQL Server 2025 Express with `VECTOR` as the persistence and vector-search store. Target local instance is `localhost\SQLEXPRESS` (version `17.0.1000.7`, Express Edition). The default instance `localhost` (SQL Server 2019, `15.0`) **must not be used**. This decision approves the **choice of database only** — new packages are **not** approved by it and still require explicit human approval (`GUARDRAILS.md` section 3; `WORKFLOW.md` section 7). Closes OD-008.

*Original proposal text (2026-12-30, preserved for traceability):* "Propose SQL Server 2025 Express with `VECTOR` as the intended persistence and vector-search store, subject to human confirmation and approval before introducing any dependency or configuration."

**Alternatives Considered:**

- A separate vector database: considered but not selected because it adds infrastructure and dependency scope; remains an option if human review finds SQL Server VECTOR insufficient.
- Deferring persistence technology choice until implementation: rejected as a proposal target, though final confirmation is still open. *(Resolved 2026-12-30: human confirmed the choice; OD-008 closed — see confirmation evidence below.)*
- Default instance `localhost` (SQL Server 2019): rejected — it is version `15.0`, has no `VECTOR` type, and holds unrelated databases.

**Rationale:**

Consolidates relational and vector search on a single SQL Server platform. Originally proposed subject to human confirmation; confirmed by the human on 2026-12-30 with `VECTOR_DISTANCE` verified working on the target Express instance.

**Consequences:**

- Benefits: single data platform for Database Search and PDF/vector search.
- Limitations: not reflected in code or configuration yet (no SQL Server NuGet packages, connection strings, `DbContext`, or vector configuration exist in the repository); `AGENTS.md` sections 1–2 describe SQL Server generically as planned.
- Scope boundary: database choice only. Every new NuGet/npm package still requires separate explicit human approval (`GUARDRAILS.md` section 3), and authentication/authorization and data-access design remains open (`OD-006`, `OD-007`).
- Risks: connecting to the default instance `localhost` would hit SQL Server 2019 (`15.0`), where `VECTOR` is unsupported, and would touch a shared instance holding unrelated databases. Connection configuration must therefore target `localhost\SQLEXPRESS`; secret-handling rules follow `GUARDRAILS.md` sections 1 and 12.

> **Earlier status note (2026-12-30, superseded later that day; original text preserved):** Remains `Proposed`. The human's policy decisions on 2026-12-30 did **not** confirm SQL Server 2025 Express + VECTOR. `OD-008` stays open, and `AGENTS.md` sections 1–2 now explicitly mark SQL Server persistence as planned and not yet implemented.

> **Confirmation evidence (2026-12-30, explicit human confirmation — status changed `Proposed` → `Accepted`):**
> - The human explicitly confirmed DEC-007 and OD-008 and instructed changing the status to `Accepted` and recording this evidence.
> - Target instance `localhost\SQLEXPRESS`: version `17.0.1000.7`, Express Edition. `VECTOR_DISTANCE` ran successfully on it (human-reported evidence; not independently re-run by an agent in this task).
> - Default instance `localhost`: SQL Server 2019 (`15.0`); must **not** be used. It has no `VECTOR` type and holds unrelated databases.
> - Approval scope: approves the choice of database only. New packages still need the human's explicit approval (`GUARDRAILS.md` section 3).

---

### DEC-008: Protected branch is `master`

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

Earlier policy text (`GUARDRAILS.md` section 9, `WORKFLOW.md` section 12, `ARCHITECTURE.md` section 15, `MEMORY.md` section 3, `LESSONS.md` LES-002) referred to a protected branch by a branch name that does not exist on the remote. `git ls-remote --heads origin` (2026-12-30) returned `refs/heads/master` (`7f68731`) and `refs/heads/feature/architecture-documentation` (`0e14650`); `git branch` lists `master` and `feature/architecture-documentation`. `OD-004` bundled this with undefined push authorization.

**Decision:**

`master` is the protected branch. Operational rules live in `GUARDRAILS.md` section 9. Closes the branch-name part of OD-004.

**Alternatives Considered:**

- Use a differently named protected branch — rejected because no such branch exists locally or on `origin` and the human confirmed `master`.
- Rename `master` — rejected as unnecessary and disruptive.

**Rationale:**

Aligns harness rules with actual local and remote Git state and explicit human instruction.

**Consequences:**

- All harness references now name `master` as the protected branch; `git grep` for the obsolete branch name returns no policy matches.
- Committing directly to `master` still requires explicit human approval (`GUARDRAILS.md` section 9), and pull requests from feature branches target `master` unless a human specifies otherwise.

---

### DEC-009: Agents never push; a human pushes and opens the pull request

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

Prior policy allowed agent pushes "when authorized by the workflow" and force-pushes with approval (`GUARDRAILS.md` sections 9, 11; `WORKFLOW.md` section 12), and OD-004 left "authorized by the workflow" undefined. A human never authorized agents to publish to the remote autonomously.

**Decision:**

Agents **never push** to any remote branch (feature branches and `master` alike) and **never force-push**. A human performs pushes and opens the pull request. Operational rules live in `GUARDRAILS.md` section 9. Closes the push-authorization part of OD-004.

**Alternatives Considered:**

- Agent push to assigned feature branch with task or workflow authorization — rejected by the human.
- Force-push with explicit human approval — rejected (agents never push, so never force-push).

**Rationale:**

Keeps remote publication and pull-request creation under direct human control and eliminates remote history-rewrite risk by agents.

**Consequences:**

- An agent's Git work ends at a local commit (only when the task authorizes committing) and the completion report; tasks never instruct agents to push.
- Task or workflow authorization never unlocks agent push (`GUARDRAILS.md` sections 9 and 11).
- Push-failure diagnosis guidance in `LESSONS.md` LES-002 applies to human-reported failures and branch/remote inspection, not agent pushes.

---

### DEC-010: Retry limit of 3 attempts per task

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

`AGENTS.md` section 3, `GUARDRAILS.md` sections 10 and 14, `WORKFLOW.md` section 13, and `VERIFICATION.md` section 9 all referenced a "permitted retry limit" without defining it (`OD-005`).

**Decision:**

A task gets at most **3 attempts**. A failed verification gate (`VERIFICATION.md`) or a failed review (`REVIEW_POLICY.md`) counts as **one attempt**. After the 3rd failed attempt, stop and report (exact failing commands/errors, review findings, and what was tried); no 4th attempt. Canonical rule lives in `GUARDRAILS.md` section 10. Closes OD-005.

**Alternatives Considered:**

- Unlimited retries until checks pass — rejected because failures can loop indefinitely.
- A single attempt only — rejected because it leaves no budget to fix root causes.
- Leaving the number to each task or agent — rejected because agents then cannot know a uniform stop condition.

**Rationale:**

Bounds autonomous loops while allowing two correction cycles after an initial failure, with unambiguous accounting across verification and review gates.

**Consequences:**

- `AGENTS.md`, `WORKFLOW.md`, `VERIFICATION.md`, `GUARDRAILS.md` section 14, and `REVIEW_POLICY.md` link to `GUARDRAILS.md` section 10 rather than restating numbers.
- `TASK_TEMPLATE.md` default `Retry limit: 3` matches this decision; reaching the limit is reported per `VERIFICATION.md` sections 8–9.

---

### DEC-011: Human-only merge through a pull request after verification and review pass

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

Prior policy implied agents could merge into a protected branch once approval and verification/review gates were satisfied (`AGENTS.md` section 7, `GUARDRAILS.md` sections 9 and 11, `WORKFLOW.md` sections 7 and 12). The human specified stricter integration control.

**Decision:**

Only a human merges, only through a pull request, and only when both the verification gate (`VERIFICATION.md`) and the independent review gate (`REVIEW_POLICY.md`) have passed. Agents never merge. Operational rules live in `GUARDRAILS.md` section 9; review pass/fail lives in `REVIEW_POLICY.md` section 4.

**Alternatives Considered:**

- Agent merge with human approval after gates — rejected by the human.
- Direct merge into `master` without a pull request — rejected.
- Merge after a passing build alone — rejected because both verification and independent review gates must pass.

**Rationale:**

Final integration into `master` remains human-controlled and depends on objective verification and non-author review outcomes.

**Consequences:**

- `WORKFLOW.md` and `GUARDRAILS.md` contain no approval path that lets an agent merge or push.
- Review pass/fail criteria are defined once in `REVIEW_POLICY.md` (DEC-014); human pushes and opens the PR beforehand (DEC-009).

---

### DEC-012: Canonical `KnowledgeAssistant.Api` naming

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

`OD-001` tracked the API typo `KnoledgeAssistant.Api` (missing `w`). Initial commit `1eb9b06` had `KnoledgeAssistant.Api.csproj`; `9433f16` renamed only the `.csproj` to `KnowledgeAssistant.Api.csproj`, leaving `AIEngineeringFactory.slnx` pointing at the old path and namespaces, `.http` filename, and `.http` variable misspelled. Commit `13a404e` completed and verified the coordinated rename under explicit human task authorization.

**Decision:**

Canonical API naming is `KnowledgeAssistant.Api`: project `src/KnowledgeAssistant.Api/KnowledgeAssistant.Api.csproj`, namespaces `KnowledgeAssistant.Api` and `KnowledgeAssistant.Api.Controllers`, HTTP file `KnowledgeAssistant.Api.http` with `@KnowledgeAssistant.Api_HostAddress`, and `Path="src/KnowledgeAssistant.Api/KnowledgeAssistant.Api.csproj"` in `AIEngineeringFactory.slnx`. Implemented in `9433f16` (`.csproj`) and `13a404e` (`slnx`, namespaces, `.http` file and variable). Closes OD-001.

**Alternatives Considered:**

- Keep `KnoledgeAssistant.Api` — rejected as an inconsistent misspelling and the direct cause of broken `.slnx` references after partial rename.
- Partial rename of `.csproj` only — rejected; it broke `AIEngineeringFactory.slnx` resolution until `13a404e`.

**Rationale:**

Consistent identifiers across files, namespaces, solution, and HTTP client files; verified with full solution restore/build/test.

**Consequences:**

- OD-001 closed; original text and closure evidence preserved in section 5.2.
- Lesson about partial renames recorded in `LESSONS.md` LES-003; `ARCHITECTURE.md` and `MEMORY.md` updated to `KnowledgeAssistant.Api`.

---

### DEC-013: Build outputs and local settings untracked and ignored

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

`OD-003` recorded that 15 `obj/` files and `src/KnowledgeAssistant.Api/appsettings.Development.json` (present since `1eb9b06`) were tracked despite `.gitignore`, causing `git status` churn on builds. The human explicitly approved removing them from Git tracking while keeping local files on disk; that was executed in commit `13a404e` via `git rm -r --cached`.

**Decision:**

Generated build outputs (`obj/`, `bin/`) and local settings (`appsettings.Development.json`, `appsettings.Local.json`, `.env`) stay untracked and ignored by `.gitignore` and must not be staged or committed. Removal of already-tracked files from the Git index requires task authorization and explicit human approval (`GUARDRAILS.md` section 7). Closes OD-003.

**Alternatives Considered:**

- Keep build outputs and local settings tracked — rejected due to build churn, stale paths, and local-config leakage risk.
- Delete `appsettings.Development.json` from disk — rejected as unnecessary local file deletion.

**Rationale:**

`.gitignore` cannot ignore tracked files; source control should track source, not generated build metadata or machine-local settings.

**Consequences:**

- OD-003 closed; original text and closure evidence preserved in section 5.2.
- `git ls-files` returns none for `obj/` or `appsettings.Development.json` at `13a404e`; files remain on disk and ignored. `ARCHITECTURE.md` and `MEMORY.md` updated; lesson kept in `LESSONS.md` LES-001.

---

### DEC-014: Independent review policy (`REVIEW_POLICY.md`)

**Status:** Accepted

**Date:** 2026-12-30

**Context:**

`AGENTS.md` section 8 and `DECISIONS.md` DEC-006 listed `REVIEW_POLICY.md`, but the file did not exist and `OD-009` bundled it with deployment topology. `WORKFLOW.md` section 10 previously conflated author self-review with the review gate and only recommended human review.

**Decision:**

Adopt `.harness/REVIEW_POLICY.md` as the canonical independent review policy: reviewer must not be the author; defined review checks; `BLOCKER`/`MAJOR`/`MINOR` severities with examples; review fails on any unresolved `BLOCKER` or `MAJOR`; failed review counts as one attempt under `GUARDRAILS.md` section 10. Merge conditions follow `GUARDRAILS.md` section 9. Closes the `REVIEW_POLICY.md` portion of OD-009.

**Alternatives Considered:**

- Rely on author self-review only — rejected because authors share blind spots on their own changes.
- Allow the same session or agent to author and approve — rejected as not independent.
- Defer review policy until domain features exist — rejected because scaffold and policy changes already merge through the harness.

**Rationale:**

Provides objective, non-author review criteria referenced by verification and merge rules while keeping a single canonical home for review rules.

**Consequences:**

- `REVIEW_POLICY.md` is listed in `AGENTS.md` section 8's table, `ARCHITECTURE.md` section 1, and `MEMORY.md` section 1.
- `WORKFLOW.md` section 10 distinguishes self-review from independent review and links here.
- OD-009 remains open only for deployment topology (section 4); its original wording is preserved in section 5.2.

---

## 4. Open Decisions

List decisions that require further investigation or agreement.

- **OD-002: Inclusion of `KnowledgeAssistant.Web` in `AIEngineeringFactory.slnx`.** Decide whether to add `KnowledgeAssistant.Web` to `AIEngineeringFactory.slnx` or keep it managed separately via `npm`/`ng` (`ARCHITECTURE.md` sections 3, 4, 16; DEC-004). Narrowed on 2026-12-30 from its original combined scope (the `.sln` reference part was closed as unfounded); original wording is preserved in section 5.2.
- **OD-006: Authentication, authorization, and data-access model.** No authentication scheme, authorization policies, CORS, or Database Search data scope exist (`ARCHITECTURE.md` sections 5, 13); must be defined before search features are implemented.
- **OD-007: PDF upload limits, storage, and embeddings pipeline.** Upload validation limits, document storage location, embedding generation, and citation retrieval are unspecified (`ARCHITECTURE.md` sections 9, 16).
- **OD-009: Deployment topology and delivery pipeline.** CI/CD, containerization, and frontend-backend integration/hosting are not yet specified (`ARCHITECTURE.md` section 14). Narrowed on 2026-12-30 from its original combined scope (the `REVIEW_POLICY.md` part was closed via DEC-014); original wording is preserved in section 5.2.

## 5. Superseded and Closed Records

Keep historical decisions and closed open-decisions here with references to what resolved them. No historical record is deleted.

### 5.1 Superseded Decisions

Superseded `DEC-xxx` records remain listed in section 3 with status `Superseded` and a pointer to the replacing decision. None yet.

### 5.2 Closed Open Decisions (history preserved)

Original `OD-xxx` entries below are preserved with their original scope (paraphrased only where the obsolete protected-branch name string would otherwise be retained) and closure evidence.

- **OD-001: API naming typo (`KnoledgeAssistant.Api`) — CLOSED 2026-12-30.**
  - Original scope: The API `.csproj`, root namespace, and `.http` file omit the `w`, and `AIEngineeringFactory.slnx` references the misspelled file (`ARCHITECTURE.md` section 16). Decide whether to rename and, if so, approve the coordinated changes.
  - Closure: `.csproj` renamed in `9433f16`; `.slnx` path, namespaces, `.http` filename, and `.http` variable completed in `13a404e` under explicit human task authorization. `dotnet restore`, `dotnet build`, and `dotnet test` on `AIEngineeringFactory.slnx` exited 0. Recorded in DEC-012.
- **OD-002 (closed sub-part only; OD-002 itself stays open in section 4 for Web inclusion): `.sln` filename references — CLOSED 2026-12-30.**
  - Original full scope (verbatim): "Solution scope and filename references. Decide whether to add `KnowledgeAssistant.Web` to `AIEngineeringFactory.slnx` and reconcile `.sln` references in `AGENTS.md` and analysis materials (`ARCHITECTURE.md` section 16)."
  - Closure of `.sln` sub-part: the claimed `AGENTS.md` `.sln` reference never existed (`git log --all -S 'AIEngineeringFactory.sln' -- AGENTS.md` is empty); `.sln` claims in `ARCHITECTURE.md` section 16 and derived `.harness/` docs were corrected on 2026-12-30; `.slnx` format is settled by DEC-004 (see DEC-004 correction note).
- **OD-003: Tracked build artifacts and local settings — CLOSED 2026-12-30.**
  - Original scope: `obj/` files and `src/KnowledgeAssistant.Api/appsettings.Development.json` are tracked despite `.gitignore` (`GUARDRAILS.md` section 7; `ARCHITECTURE.md` section 16). Requires explicit human approval for `git rm --cached` + commit.
  - Closure: human explicitly approved untracking while keeping local files; `git rm -r --cached` removed 15 `obj/` files and `appsettings.Development.json` from the index in commit `13a404e`. `git ls-files` returns none for them and `.gitignore` ignores them (`GUARDRAILS.md` section 7). Recorded in DEC-013.
- **OD-004: Feature-branch push authorization and protected branch name — CLOSED 2026-12-30.**
  - Original scope (obsolete branch-name string redacted because no such branch exists on the remote): "Authorized by the workflow" for pushes is not yet concretely defined; protected branch is referred to by a branch name other than `master` while the local branch is `feature/architecture-documentation` (`GUARDRAILS.md` sections 9, 11; `WORKFLOW.md` sections 7, 12).
  - Closure: human decided protected branch is `master` (DEC-008), agents never push and a human pushes and opens the pull request (DEC-009), and only a human merges via PR after verification and review pass (DEC-011). Canonical rules in `GUARDRAILS.md` section 9.
- **OD-005: Permitted retry limit — CLOSED 2026-12-30.**
  - Original scope: Referenced in `AGENTS.md` section 3, `GUARDRAILS.md` sections 10, 14, `WORKFLOW.md` section 13, and `VERIFICATION.md` section 9, but no numeric limit is defined.
  - Closure: human set limit to 3 attempts per task, counting a failed verification gate or failed review as one attempt (DEC-010). Canonical rule in `GUARDRAILS.md` section 10.
- **OD-008: Confirmation of DEC-007 — CLOSED 2026-12-30.**
  - Original scope (verbatim): "Confirmation of DEC-007. Human confirmation of SQL Server 2025 Express + VECTOR and approval of related dependencies."
  - Closure: human explicitly confirmed DEC-007 (`Proposed` → `Accepted`) on 2026-12-30, closing the database-confirmation scope of OD-008. Evidence recorded by the human: `localhost\SQLEXPRESS` is version `17.0.1000.7`, Express Edition, and `VECTOR_DISTANCE` ran successfully on it; default instance `localhost` is SQL Server 2019 (`15.0`), has no `VECTOR` type, holds unrelated databases, and must not be used.
  - Scope qualification on the dependency clause: the human explicitly stated this approval is for the **choice of database only** and that **new packages still need human approval** — related NuGet/npm dependencies were **not** blanket-approved and remain subject to `GUARDRAILS.md` section 3.
- **OD-009 (closed sub-part only; OD-009 itself stays open in section 4 for deployment topology): `REVIEW_POLICY.md` — CLOSED 2026-12-30.**
  - Original full scope (verbatim): "`REVIEW_POLICY.md` and deployment topology. `REVIEW_POLICY.md` is planned (`AGENTS.md` section 8); CI/CD, containerization, and frontend-backend integration/hosting are not yet specified (`ARCHITECTURE.md` section 14)."
  - Closure of review-policy sub-part: `.harness/REVIEW_POLICY.md` created and adopted by DEC-014; linked from `AGENTS.md` section 8's table, `WORKFLOW.md` section 10, `ARCHITECTURE.md` section 1, and `MEMORY.md` section 1.

## 6. Decision Governance

- Significant architectural and technical decisions must be documented.
- Accepted decisions must not be changed silently.
- Changes to accepted decisions require an explanation and updated status.
- New decisions must use sequential identifiers.
- Historical decisions must remain available for traceability.
- Agents MUST NOT make or alter accepted decisions unilaterally; proposed decisions and open decisions require human review and approval per `GUARDRAILS.md` section 10 and `WORKFLOW.md` section 7.
- Modifying this document requires an explicitly assigned policy-editing task and explicit human approval (`GUARDRAILS.md` sections 7, 11).
