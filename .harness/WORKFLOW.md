# Workflow

This document defines the consistent, repeatable workflow that **all AI coding agents** (OpenCode and others) MUST follow when executing engineering tasks in the AI Engineering Factory repository. It applies in addition to the root `AGENTS.md`, `.harness/ARCHITECTURE.md`, and `.harness/GUARDRAILS.md`.

**Notation (per `GUARDRAILS.md`):** `MUST` = mandatory action; `MUST NOT` = prohibited action; `SHOULD` = recommendation. Where this workflow refers to a rule already defined in `GUARDRAILS.md`, it points there instead of restating it.

**Current baseline (per `ARCHITECTURE.md`):** Phase-1 scaffold. `KnowledgeAssistant.Core` (`Class1`), `KnowledgeAssistant.Api` (`WeatherForecastController`), `KnowledgeAssistant.Core.Tests` (`UnitTest1`), and `KnowledgeAssistant.Web` (Angular welcome page) are generated templates. Database Search, PDF Search, SQL Server 2025 Express + VECTOR, persistence, authentication, and frontend-backend integration are **planned, not implemented**. Agents MUST NOT assume any of these exist.

## 1. Purpose and scope

- **Purpose:** make every engineering task repeatable, inspectable, and safe by defining the steps from requirement intake to completion report, with explicit human approval checkpoints.
- **Scope:** all tasks that create, modify, or delete code, configuration, or documentation in this repository, performed by any AI coding agent.
- **MUST** comply with `AGENTS.md`, `ARCHITECTURE.md`, and `GUARDRAILS.md` at every step; those documents take precedence over this workflow where they are stricter.
- **MUST NOT** weaken any rule in `GUARDRAILS.md` or bypass an approval checkpoint.
- If an instruction is missing or contradictory, **MUST** stop and report the conflict rather than invent a policy (per `AGENTS.md` section 8 and `GUARDRAILS.md` section 14).

## 2. Workflow overview

```mermaid
flowchart TD
    A["1. Understand & clarify requirements"] --> B["2. Explore repository & gather context"]
    B --> C["3. Impact analysis"]
    C --> D["4. Implementation plan"]
    D --> E{"Approval checkpoint<br/>(significant/architectural/risky change)?"}
    E -->|Yes| F["5. Obtain human approval"]
    E -->|No| G["6. Implementation"]
    F --> G
    G --> H["7. Testing & verification"]
    H --> I["8. Code review & quality checks"]
    I --> J["9. Documentation updates"]
    J --> K{"Approval checkpoint<br/>(push / merge / policy edit)?"}
    K -->|Yes| L["Human approval / workflow authorization"]
    K -->|No| M["10. Git workflow (commit; push only if authorized)"]
    L --> M
    M --> N["11. Task completion report"]
```

The numbers in the flowchart label the workflow sequence of stages, not document section numbers. The stages are ordered but may be revisited when verification or review uncovers a problem (see section 13). The approval-gate stages summarized in section 7 occur before implementation and before Git actions.

## 3. Requirement understanding and clarification

- **MUST** restate the assigned task's goal, scope, acceptance criteria, and constraints before acting.
- **MUST** identify whether the task is a feature, bug fix, documentation/policy edit, or verification-only task, and which projects or `.harness/` documents it touches.
- **MUST** classify intended changes against the Phase-1 baseline so planned functionality is not treated as existing (`ARCHITECTURE.md` sections 5–9).
- **MUST** ask for clarification or stop and report when requirements are ambiguous, contradictory, or missing; **MUST NOT** guess a policy or invent requirements (`GUARDRAILS.md` sections 10–11).
- **SHOULD** note upfront which operations will need human approval (section 7).

## 4. Repository exploration and context gathering

- **MUST** read the root `AGENTS.md` and the relevant `.harness/` documents before proposing or making changes: when this `WORKFLOW.md` already exists, **MUST** read it along with `ARCHITECTURE.md`, `GUARDRAILS.md`, and any other `.harness/` policy documents that exist. During the initial creation of this `WORKFLOW.md`, agents **MUST** follow `AGENTS.md`, `ARCHITECTURE.md`, and `GUARDRAILS.md` instead.
- **MUST** inspect existing source, project configuration (`*.csproj`, `angular.json`, `package.json`, `global.json`), `.gitignore`, and tests before proposing implementation (`AGENTS.md` section 3; `GUARDRAILS.md` sections 3, 7).
- **MUST** verify technology/package versions from actual configuration rather than assuming them.
- **MUST** check `git status` and `git branch --show-current` to understand the working tree and assigned branch before editing.
- **MUST** note the tracked `obj/` files and `src/KnowledgeAssistant.Api/appsettings.Development.json` reported in `GUARDRAILS.md` section 7 so build output is not accidentally staged.
- **SHOULD** inspect related tests and conventions (naming, DI, file layout) to match existing patterns.

## 5. Impact analysis

- **MUST** determine which projects, layers, and files are affected and describe the expected effect of the change.
- **MUST** check architectural boundary impact against `ARCHITECTURE.md` sections 2, 4, 13:
  - `KnowledgeAssistant.Core` independence from ASP.NET Core, Angular, SQL Server, and OpenCode.
  - Inward dependency direction toward Core; no reversed project references or new layers without approval.
  - Frontend/backend separation and Database Search vs PDF Search separation with independent authorization.
- **MUST** check security impact against `GUARDRAILS.md` sections 1, 4, 5, 6, 12, 13 (secrets, SQL safety, authorization, untrusted documents/prompt injection, logging, external integrations).
- **MUST** identify any new NuGet/npm dependency, version upgrade, or external integration required, and flag it for the approval checkpoint (section 7).
- **MUST** identify what verification (build, tests, other checks) will prove the change works, and whether existing test frameworks (xUnit, Vitest) cover it.
- **SHOULD** list risks, assumptions, and anything that remains undocumented or requires a human decision.

## 6. Implementation planning

- **MUST** produce a short, written implementation plan before **significant changes** (`AGENTS.md` section 3; `GUARDRAILS.md` section 7); **SHOULD** produce one for any non-trivial task.
- The plan **MUST** include:
  1. Goal and scope, tied to the acceptance criteria.
  2. Files to create or modify and the responsibility of each.
  3. Architectural placement consistent with `ARCHITECTURE.md` (e.g., domain/application logic in Core, interfaces in the inner layer, implementations registered by the host).
  4. Any required dependencies, configuration, or security controls.
  5. Verification steps and commands to be executed.
  6. Approval checkpoints required before proceeding (section 7).
- **MUST** keep the plan small, focused, and reviewable; **MUST NOT** bundle unsolicited refactoring or unrelated changes (`GUARDRAILS.md` section 11).
- **SHOULD** sequence work into small incremental steps that can be verified independently.

## 7. Human approval checkpoints

**MUST** stop and obtain explicit human approval before performing any of the following (per `GUARDRAILS.md` sections 2, 3, 4, 5, 7, 9, 10, 11, 13):

- Significantly changing architecture, reversing dependency direction, or introducing a new project reference or layer.
- Adding any new NuGet or npm dependency (request **MUST** state package name/version, purpose/necessity, and source/trust outcome) or upgrading framework, SDK, or major package versions.
- Changing security architecture, authorization scope, or authentication; introducing an unauthenticated endpoint.
- Accessing production systems, running destructive database or filesystem operations, or untracking/removing tracked `obj/` files or `appsettings.Development.json`.
- Adding or using a new external integration, endpoint, credential source, or tool.
- Pushing to a feature branch when the workflow has not authorized it, merging into a protected branch, committing directly to a protected branch, or force-pushing / rewriting shared history.
- Modifying harness policy documents under `.harness/` — permitted only when the task explicitly assigns policy editing **and** explicit human approval is obtained (`GUARDRAILS.md` sections 7, 11).
- Proceeding when an instruction is missing or contradictory.

**MUST NOT** guess a policy, assume approval, or continue past a checkpoint while waiting for a decision. **SHOULD** present the question with the relevant context and options concisely.

## 8. Implementation practices

- **MUST** follow the approved plan and stay within the assigned task scope.
- **MUST** make small, focused, reviewable changes and follow existing naming and coding conventions (`AGENTS.md` sections 4, 7).
- **MUST** respect all architectural and security boundaries in `GUARDRAILS.md` sections 1–6 and 12–13; do not duplicate those rules here.
- **MUST NOT** modify application source code, project configuration, `ARCHITECTURE.md`, `GUARDRAILS.md`, or root `AGENTS.md` when the task is documentation-only; harness policy edits require an explicit assignment plus approval (section 7).
- **MUST NOT** create nested `AGENTS.md` files, overwrite unrelated user changes, or perform destructive operations.
- **MUST NOT** hardcode or commit secrets, and **MUST NOT** claim unimplemented domain features exist.
- **SHOULD** run focused build/test checks incrementally as implementation progresses.

## 9. Testing and verification

- **MUST** run the relevant verification before declaring a change complete, selecting commands after inspecting project files and scripts (`AGENTS.md` section 6; `GUARDRAILS.md` section 8):
  - Backend: `.NET restore`, `.NET build`, `.NET test` (`dotnet restore`, `dotnet build`, `dotnet test`; solution `AIEngineeringFactory.slnx`, pinned SDK `10.0.400`).
  - Frontend: `npm` dependency installation when needed, Angular build (`npm run build` / `ng build`), Angular tests (`npm test` / `ng test`) when configured.
- **MUST** add or update tests for new or changed behavior where a test framework exists (xUnit for backend, Vitest for frontend).
- **MUST** inspect actual errors, fix root causes, and re-run verification after fixes; **MUST NOT** suppress failures, skip tests, or lower thresholds to force a green result.
- **MUST NOT** claim a test passed unless it was actually executed successfully; report exact commands and observed results.
- **MUST** verify behavior against acceptance criteria — a successful build alone does not prove completeness.
- **SHOULD** include negative/security test cases (unauthorized access, malformed input, prompt-injection attempts) for new search or upload paths.

## 10. Code review and quality checks

- **MUST** self-review the full diff before finishing: inspect `git status` and `git diff` to confirm only intended files changed and no secrets, build artifacts, or unrelated edits are included.
- **MUST** check that the change adheres to `ARCHITECTURE.md` boundaries and `GUARDRAILS.md` rules, and that no approval checkpoint was bypassed.
- **MUST** check for formatting, naming, and convention consistency with surrounding code.
- **MUST** confirm every claim in the completion report is backed by an executed command and observed result.
- **SHOULD** request human review when the change is architectural, security-sensitive, or high-risk; **MUST NOT** merge without passing the required verification and review gates (`GUARDRAILS.md` section 9).
- **SHOULD** use the configured Angular CLI MCP server or other project tooling only within the approval boundaries of `GUARDRAILS.md` section 13.

## 11. Documentation updates

- **MUST** update or add documentation when the task changes behavior, architecture, configuration, or developer-facing commands, so documentation reflects the **actual** implementation (per `ARCHITECTURE.md` section 15).
- **MUST** clearly distinguish implemented from planned functionality and MUST NOT document invented classes, interfaces, services, or dependencies.
- **MUST** preserve the root `AGENTS.md` and MUST NOT create nested `AGENTS.md` files.
- **MUST** obtain explicit human approval before modifying `.harness/` policy documents (`ARCHITECTURE.md`, `GUARDRAILS.md`, this `WORKFLOW.md`, or other `.harness/` documents), and only when the task explicitly assigns policy editing (`GUARDRAILS.md` sections 7, 11).
- **SHOULD** record notable architectural decisions for human review when a `DECISIONS.md` document is established, and **MUST NOT** automatically promote unverified observations into shared knowledge such as `MEMORY.md` or `LESSONS.md` (`GUARDRAILS.md` section 14).
- When a task is documentation-only, **MUST NOT** modify application source code or project configuration.

## 12. Git workflow (branch, commit, push and merge)

All Git rules below enforce `GUARDRAILS.md` sections 9 and 11; commit permission and push permission are distinct.

- **MUST** work on the assigned feature branch or Git worktree; **MUST NOT** overwrite unrelated user changes.
- **MUST** inspect `git status` and `git diff` before staging; **MUST NOT** stage secrets, tracked `obj/` files, `appsettings.Development.json` changes unrelated to the task, or other build artifacts (`GUARDRAILS.md` section 7).
- **Commit:** **MUST** commit on the assigned feature branch within the assigned task scope; **MUST NOT** commit directly to `main` (or any protected branch) without explicit human approval, and **MUST NOT** commit when a task explicitly forbids it. Commit permission does **not** imply push permission.
- **Push:** **MUST** push to the assigned feature branch only when authorized by the workflow, and **MUST NOT** push without passing required verification and review gates, when the workflow does not authorize it, or when a task explicitly forbids it.
- **Merge:** **MUST NOT** merge into a protected branch without explicit human approval and without passing required verification and review gates.
- **History:** **MUST NOT** force-push or rewrite shared Git history without explicit human approval.
- **SHOULD** keep commits focused and meaningful, with concise commit messages describing intent and scope.

## 13. Failure handling and escalation

- **MUST** inspect actual errors, identify root causes, and fix them before re-running verification; **MUST NOT** mask errors, ignore exit codes, or paper over failing checks (`GUARDRAILS.md` section 14).
- **MUST** report failures honestly with the exact command/error and whether verification succeeded; **MUST NOT** claim completion of unverified work.
- **MUST** stop and report when blocked, when an approval is missing, or when the permitted retry limit is reached — do not loop indefinitely; **SHOULD** return to the relevant earlier stage (planning or implementation) once the cause is understood.
- **MUST** escalate to a human for the items in section 7 and any conflict between instructions (`GUARDRAILS.md` section 10).
- **MUST NOT** promote unverified observations into shared engineering knowledge.

## 14. Task completion report

- **MUST** provide the `AGENTS.md` completion report at the end of every task, containing all six mandatory items (per `GUARDRAILS.md` section 14):
  1. **Summary of the implementation** — what was built or changed and why.
  2. **Files created or modified** — exact paths.
  3. **Tests and verification commands executed** — the exact commands run.
  4. **Actual verification results** — observed outcomes, including pass/fail, with no unverified claims.
  5. **Known limitations or unresolved issues** — blockers, gaps, and deviations.
  6. **Potential lessons that could help future tasks** — observations to consider, not automatically promoted to shared knowledge.
- **MUST** report exactly which approval checkpoints were required and whether approval was obtained.
- **MUST NOT** claim any test passed without having executed it successfully, and **MUST NOT** automatically promote unverified observations into shared engineering knowledge.
