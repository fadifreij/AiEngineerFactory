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
    D --> E{"Approval checkpoint<br/>(significant/architectural/risky/policy change)?"}
    E -->|Yes| F["5. Obtain human approval"]
    E -->|No| G["6. Implementation"]
    F --> G
    G --> H["7. Testing & verification"]
    H --> I["8. Self-review & independent review checks"]
    I --> J["9. Documentation updates"]
    J --> K{"Commit explicitly<br/>authorized by task?"}
    K -->|Yes| L["10. Git workflow:<br/>commit on assigned feature branch"]
    K -->|No| M["10. Git workflow:<br/>leave uncommitted for human review"]
    L --> N["11. Task completion report"]
    M --> N
```

The numbers in the flowchart label the workflow sequence of stages, not document section numbers. The stages are ordered but may be revisited when verification or review uncovers a problem (see section 13, within the retry limit in `GUARDRAILS.md` section 10). Human approval gates (section 7, including policy edits under `GUARDRAILS.md` section 7) occur before implementation. Git actions after implementation follow `GUARDRAILS.md` section 9 and section 12 below (linked, not restated here).

## 3. Requirement understanding and clarification

- **MUST** restate the assigned task's goal, scope, acceptance criteria, and constraints before acting.
- **MUST** identify whether the task is a feature, bug fix, documentation/policy edit, or verification-only task, and which projects or `.harness/` documents it touches.
- **MUST** classify intended changes against the Phase-1 baseline so planned functionality is not treated as existing (`ARCHITECTURE.md` sections 5–9).
- **MUST** ask for clarification or stop and report when requirements are ambiguous, contradictory, or missing; **MUST NOT** guess a policy or invent requirements (`GUARDRAILS.md` sections 10–11).
- **SHOULD** note upfront which operations will need human approval (section 7).

## 4. Repository exploration and context gathering

- **MUST** read the root `AGENTS.md` and only the `.harness/` documents relevant to the task, using the "When to read it" table in `AGENTS.md` section 8 plus any files named in the task brief. Read this `WORKFLOW.md` for multi-step tasks and the relevant `GUARDRAILS.md` sections for the actions you will perform.
- **MUST** inspect existing source, project configuration (`*.csproj`, `angular.json`, `package.json`, `global.json`), `.gitignore`, and tests before proposing implementation (`AGENTS.md` section 3; `GUARDRAILS.md` sections 3, 7).
- **MUST** verify technology/package versions from actual configuration rather than assuming them.
- **MUST** check `git status` and `git branch --show-current` to understand the working tree and assigned branch before editing.
- **MUST** confirm via `git status` and `git ls-files` that build artifacts (`bin/`, `obj/`) and ignored local settings (`appsettings.Development.json`, `.env`) are not staged or accidentally tracked (`GUARDRAILS.md` section 7).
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
- Accessing production systems, running destructive database or filesystem operations, or deleting local configuration files outside assigned scope.
- Adding or using a new external integration, endpoint, credential source, or tool.
- Modifying policy documents (`AGENTS.md`, `ARCHITECTURE.md`, or `.harness/` governance documents) — permissions and requirements in `GUARDRAILS.md` section 7.
- Committing directly to the protected branch `master` or removing tracked files from the Git index — governed by `GUARDRAILS.md` sections 7 and 9.
- Proceeding when an instruction is missing or contradictory.

Actions that are prohibited for agents rather than unlocked by approval are governed by `GUARDRAILS.md` sections 9 and 11 (linked, not restated here).

**MUST NOT** guess a policy, assume approval, or continue past a checkpoint while waiting for a decision. **SHOULD** present the question with the relevant context and options concisely.

## 8. Implementation practices

- **MUST** follow the approved plan and stay within the assigned task scope.
- **MUST** make small, focused, reviewable changes and follow existing naming and coding conventions (`AGENTS.md` sections 4, 7).
- **MUST** respect all architectural and security boundaries in `GUARDRAILS.md` sections 1–6 and 12–13; do not duplicate those rules here.
- File and policy edit permissions, file safety, and Git hygiene follow `GUARDRAILS.md` sections 7 and 9 (linked, not restated here).
- Secret and sensitive-data handling follow `GUARDRAILS.md` section 1; do not present planned features as implemented (`ARCHITECTURE.md` section 15).
- **SHOULD** run focused build/test checks incrementally as implementation progresses.

## 9. Testing and verification

Verification rules and commands live in `AGENTS.md` section 6, `GUARDRAILS.md` section 8, and `VERIFICATION.md` — linked here rather than duplicated.

- **MUST** select and run the verification required for each affected area and risk level per `VERIFICATION.md` sections 3–6 (`GUARDRAILS.md` section 8): backend `VERIFICATION.md` section 4 (solution `AIEngineeringFactory.slnx`, SDK per `global.json`), frontend `VERIFICATION.md` section 5, documentation/policy changes `VERIFICATION.md` section 6.
- **MUST** follow `VERIFICATION.md` sections 2, 8, and 9 and `GUARDRAILS.md` section 8 for test coverage, test honesty, root-cause fixes, re-verification after modifications, and evidence reporting.

## 10. Code review and quality checks

Author self-review (preparation before handoff) and the independent review gate are different steps. Independent review rules — reviewer independence, checks, severities, and pass/fail — are defined in `REVIEW_POLICY.md` and are not duplicated here.

- **MUST** self-review the full diff before finishing: inspect `git status` and `git diff` to confirm only intended files changed and no secrets, build artifacts, local settings, or unrelated edits are included (`GUARDRAILS.md` sections 1, 7).
- **MUST** check that the change adheres to `ARCHITECTURE.md` boundaries and `GUARDRAILS.md` rules, and that no approval checkpoint was bypassed (section 7).
- **MUST** check for formatting, naming, and convention consistency with surrounding code, and confirm every claim in the completion report is backed by an executed command and observed result (`VERIFICATION.md` section 8).
- **MUST** obtain independent review per `REVIEW_POLICY.md` for changes subject to merge; a failed review counts toward the retry limit in `GUARDRAILS.md` section 10, and merging follows `GUARDRAILS.md` section 9 (human-only, PR-only, after verification and review pass).
- **SHOULD** use the `@angular/cli mcp` server configured in `src/KnowledgeAssistant.Web/.vscode/mcp.json` (VS Code configuration, `npx -y @angular/cli mcp`) or other project tooling only if available/approved and within `GUARDRAILS.md` section 13.

## 11. Documentation updates

- **MUST** update or add documentation when the task changes behavior, architecture, configuration, or developer-facing commands, so documentation reflects the **actual** implementation (per `ARCHITECTURE.md` section 15 and `VERIFICATION.md` section 6).
- **MUST** clearly distinguish implemented from planned functionality and MUST NOT document invented classes, interfaces, services, or dependencies.
- File and policy edit permissions, including root `AGENTS.md` rules, follow `GUARDRAILS.md` section 7 (see section 7 above).
- **SHOULD** record notable architectural decisions in `DECISIONS.md` for human review (governance in `DECISIONS.md` section 6), and follow `GUARDRAILS.md` section 14 on not promoting unverified observations into `MEMORY.md` or `LESSONS.md`.

## 12. Git workflow (branch, commit, push and merge)

Git branch, commit, push, pull-request, merge, and history rules are defined canonically in `GUARDRAILS.md` section 9 and autonomy boundaries in section 11; they are linked here, not repeated.

- **MUST** follow `GUARDRAILS.md` sections 7, 9, and 11 for all pre-commit inspection, staging, branch, commit, push, pull-request, merge, and history actions (see also section 7 above).

## 13. Failure handling and escalation

- **MUST** follow `GUARDRAILS.md` section 14 and `VERIFICATION.md` section 9 for root-cause inspection, honest failure reporting, and re-verification after fixes.
- **MUST** stop and report when blocked, when an approval is missing, or when the retry limit in `GUARDRAILS.md` section 10 is reached (do not start another attempt); **SHOULD** return to the relevant earlier stage (planning or implementation) only while attempts remain and the cause is understood.
- **MUST** escalate to a human for the items in section 7 and any conflict between instructions (`GUARDRAILS.md` section 10).
- **MUST NOT** promote unverified observations into shared engineering knowledge (`AGENTS.md` section 9; `GUARDRAILS.md` section 14).

## 14. Task completion report

- **MUST** provide the six mandatory completion report items defined in `AGENTS.md` section 9 (linked in `GUARDRAILS.md` section 14), backed by the verification evidence rules in `VERIFICATION.md` section 8, and distinguish implementation completion from verification completion (`VERIFICATION.md` section 8).
- **MUST** also report which approval checkpoints from section 7 applied to this task and whether human approval was obtained for each.
