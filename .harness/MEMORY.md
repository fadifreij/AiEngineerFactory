# Project Memory

## 1. Purpose

This document holds durable, verified facts and operational knowledge that AI coding agents MUST keep in mind when working in this repository.

It complements, rather than replaces:
- Root `AGENTS.md` (mandatory rules)
- `.harness/ARCHITECTURE.md` (what the system is)
- `.harness/GUARDRAILS.md` (what is forbidden and requires approval)
- `.harness/WORKFLOW.md` (how work flows)
- `.harness/VERIFICATION.md` (how to verify)
- `.harness/REVIEW_POLICY.md` (independent review criteria and severities)
- `.harness/DECISIONS.md` (why choices were made)
- `.harness/LESSONS.md` (what past tasks taught)

Use this document for stable, repeatedly relevant facts about the repository and its environment. Put authoritative choices in `DECISIONS.md`, reusable task lessons in `LESSONS.md`, and architectural description in `ARCHITECTURE.md`.

## 2. Memory Principles

Agents MUST:

1. Record only facts verified against observable repository state or explicit human instruction.
2. Distinguish verified facts from assumptions, proposals, and planned work.
3. Keep entries concise, dated, and traceable to evidence (file, command, or approval).
4. Never record secrets, tokens, credentials, or sensitive data (`GUARDRAILS.md` sections 1, 12).
5. Correct or remove an entry only when new evidence proves it outdated, citing the evidence.
6. Report conflicts between this document and higher-priority policy documents instead of silently overriding them (`AGENTS.md` section 8).

Agents MUST NOT:

- Promote unverified observations into shared engineering knowledge (`AGENTS.md` section 9; `GUARDRAILS.md` section 14).
- Treat a memory entry as approval for an action gated by `GUARDRAILS.md` section 10 or `WORKFLOW.md` section 7.
- Duplicate detailed rules already defined in other `.harness/` documents; link to them instead.

## 3. Verified Repository Facts

- **Repository root:** `D:\AI\AISoftwareEngineerHarness\AI-Engineering-Factory`. The parent folder `D:\AI\AISoftwareEngineerHarness` is not a Git repository.
- **Remote and branches:** `origin` is `https://github.com/fadifreij/AiEngineerFactory.git`. Verified 2026-12-30 via `git ls-remote --heads origin`: remote branches are `refs/heads/master` (`7f68731`) and `refs/heads/feature/architecture-documentation` (`0e14650`). The protected branch is `master` (`DECISIONS.md` DEC-008); Git push, PR, and merge permissions follow `GUARDRAILS.md` section 9.
- **Solution file:** `AIEngineeringFactory.slnx` (XML `.slnx` format, not `.sln`) with three .NET projects: `src/KnowledgeAssistant.Core/KnowledgeAssistant.Core.csproj`, `src/KnowledgeAssistant.Api/KnowledgeAssistant.Api.csproj`, `tests/KnowledgeAssistant.Core.Tests/KnowledgeAssistant.Core.Tests.csproj` (`AIEngineeringFactory.slnx`; `DECISIONS.md` DEC-004). `src/KnowledgeAssistant.Web` is not in the solution (`DECISIONS.md` OD-002).
- **SDK:** `global.json` pins .NET SDK `10.0.400`, `rollForward: latestPatch`, `allowPrerelease: false`; all .NET projects target `net10.0` (`global.json`; `DECISIONS.md` DEC-001).
- **API naming:** the API project file, namespaces, `.http` file, and solution entry use `KnowledgeAssistant.Api` (`.csproj` renamed in `9433f16`; namespaces, `.http` file, and `.slnx` entry fixed in `13a404e`; `DECISIONS.md` DEC-012).
- **Web app:** `src/KnowledgeAssistant.Web` is Angular 21 standalone with SSR/prerender, `npm` package manager, Vitest via `@angular/build:unit-test`, and a committed `package-lock.json` (lockfileVersion 3) (`package.json`, `angular.json`, `DECISIONS.md` DEC-002); it is not in `AIEngineeringFactory.slnx` (`DECISIONS.md` OD-002).
- **Ignored artifacts and local settings:** `obj/` build outputs and `src/KnowledgeAssistant.Api/appsettings.Development.json` are **not** tracked (`git ls-files` returned none at `13a404e` after approved untracking) and remain ignored by `.gitignore`. Never stage or commit them (`GUARDRAILS.md` section 7; `DECISIONS.md` DEC-013).
- **Scaffold state:** `KnowledgeAssistant.Core` has no packages or project references (only empty `Class1`); the API has `Microsoft.AspNetCore.OpenApi` 10.0.11 and only the template `WeatherForecastController`; `KnowledgeAssistant.Core.Tests` has xUnit 2.9.3 and one empty `[Fact]` (`UnitTest1.Test1`, which passes). Neither Database Search nor PDF Search is implemented, and no SQL Server persistence is configured (`ARCHITECTURE.md` sections 3–10).
- **Database target and instance facts (confirmed by human 2026-12-30; `DECISIONS.md` DEC-007 `Accepted`, OD-008 closed):** SQL Server 2025 Express with `VECTOR` is the approved database choice. Use local instance `localhost\SQLEXPRESS` — version `17.0.1000.7`, Express Edition — on which the human verified `VECTOR_DISTANCE` ran successfully (human-reported evidence recorded in DEC-007; not independently re-run by an agent). **Never use the default instance `localhost`:** it is SQL Server 2019 (`15.0`), has no `VECTOR` type, and holds unrelated databases. DEC-007 approves the database choice only; package approvals follow `GUARDRAILS.md` section 3 (not granted by DEC-007).
- **Root file location:** root `AGENTS.md` stays at the repository root and no nested `AGENTS.md` files may be created (`GUARDRAILS.md` section 7). Edits to `AGENTS.md` or `.harness/` policy files follow `GUARDRAILS.md` section 7.

## 4. Operational Notes

- Verify commands and versions against actual project configuration before assuming them (`AGENTS.md` sections 2, 6; `VERIFICATION.md` sections 2, 4, 5).
- Standard backend verification: `dotnet restore AIEngineeringFactory.slnx`, `dotnet build AIEngineeringFactory.slnx --no-restore`, `dotnet test AIEngineeringFactory.slnx --no-build` (`VERIFICATION.md` section 4).
- Prefer `npm ci` for frontend dependency installation when `package-lock.json` is valid; do not unintentionally modify the lockfile (`VERIFICATION.md` section 5).
- Documentation-only tasks require accuracy checks against repository state and conflict checks, not application builds (`VERIFICATION.md` section 6).
- Follow `GUARDRAILS.md` sections 7, 9, and 11 and `WORKFLOW.md` sections 7 and 12 for file-edit scope, staging, commit authorization, and Git boundaries.
- Completion reports must contain the six items in `AGENTS.md` section 9; distinguish implementation completion from verification completion (`VERIFICATION.md` section 8).

## 5. Documentation Reconciliation Status (2026-12-30)

The documentation inconsistencies recorded here on 2026-12-30 were reconciled in the policy-settlement commit; see the linked canonical sources rather than old notes:

- `.harness/` policy documents and `REVIEW_POLICY.md` now exist; `ARCHITECTURE.md` section 1, `AGENTS.md` section 8, and `DECISIONS.md` DEC-006 reflect the current files. Select only what a task needs via `AGENTS.md` section 8's table.
- `AGENTS.md` never contained an `.sln` reference (`git log --all -S 'AIEngineeringFactory.sln' -- AGENTS.md` is empty); `AIEngineeringFactory.slnx` is the solution file (`DECISIONS.md` DEC-004). Whether to add Web to `.slnx` remains `DECISIONS.md` OD-002.
- Retry limit is defined as 3 attempts per task (`GUARDRAILS.md` section 10; `DECISIONS.md` DEC-010).
- Protected branch (`master`), human-only push/PR, and human-only PR merge rules are defined in `GUARDRAILS.md` section 9 (`DECISIONS.md` DEC-008, DEC-009, DEC-011).

## 6. Memory Governance

- Entries MUST be added or updated only when evidence is available; state the evidence with each entry.
- Modifying this document requires an explicitly assigned task and explicit human approval (`GUARDRAILS.md` sections 7, 11).
- Review this document when relevant to the task; select which `.harness/` documents to read via the table in `AGENTS.md` section 8 (`WORKFLOW.md` section 4).
