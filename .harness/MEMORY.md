# Project Memory

## 1. Purpose

This document holds durable, verified facts and operational knowledge that AI coding agents MUST keep in mind when working in this repository.

It complements, rather than replaces:
- Root `AGENTS.md` (mandatory rules)
- `.harness/ARCHITECTURE.md` (what the system is)
- `.harness/GUARDRAILS.md` (what is forbidden and requires approval)
- `.harness/WORKFLOW.md` (how work flows)
- `.harness/VERIFICATION.md` (how to verify)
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
- **Remote:** `origin` is `https://github.com/fadifreij/AiEngineerFactory.git`. At last check `git ls-remote --heads origin` returned no branches; the user refers to `main` as the remote branch.
- **Solution file:** `AIEngineeringFactory.slnx` (not `.sln`) with three .NET projects: `src/KnowledgeAssistant.Core/KnowledgeAssistant.Core.csproj`, `src/KnowledgeAssistant.Api/KnoledgeAssistant.Api.csproj`, `tests/KnowledgeAssistant.Core.Tests/KnowledgeAssistant.Core.Tests.csproj` (`ARCHITECTURE.md` sections 3, 16; `DECISIONS.md` DEC-004).
- **SDK:** `global.json` pins .NET SDK `10.0.400`, `rollForward: latestPatch`, `allowPrerelease: false`; all .NET projects target `net10.0` (`DECISIONS.md` DEC-001).
- **API naming typo:** the API project file, root namespace, and `.http` file spell `KnoledgeAssistant.Api`; resolution is open (`DECISIONS.md` OD-001).
- **Web app:** `src/KnowledgeAssistant.Web` is Angular 21 standalone with SSR/prerender, `npm` package manager, Vitest via `@angular/build:unit-test`, and a committed `package-lock.json` (lockfileVersion 3); it is not in `AIEngineeringFactory.slnx` (`DECISIONS.md` DEC-002, OD-002).
- **Tracked artifacts:** `git ls-files` confirmed 15 `obj/` files plus `src/KnowledgeAssistant.Api/appsettings.Development.json` are tracked despite `.gitignore`; do not untrack or delete them without explicit human approval (`GUARDRAILS.md` section 7; `DECISIONS.md` OD-003).
- **Scaffold state:** `KnowledgeAssistant.Core` has no packages or project references; the API has `Microsoft.AspNetCore.OpenApi` 10.0.11 and minimal controller/OpenAPI wiring; `KnowledgeAssistant.Core.Tests` has xUnit 2.9.3 and no real tests (`ARCHITECTURE.md` sections 3–7, 10). Neither Database Search nor PDF Search is implemented.
- **Root file preservation:** root `AGENTS.md` must be preserved; no nested `AGENTS.md` files (`ARCHITECTURE.md` section 15; `GUARDRAILS.md` section 7).

## 4. Operational Notes

- Verify commands and versions against actual project configuration before assuming them (`AGENTS.md` sections 2, 6; `VERIFICATION.md` sections 2, 4, 5).
- Standard backend verification: `dotnet restore AIEngineeringFactory.slnx`, `dotnet build AIEngineeringFactory.slnx --no-restore`, `dotnet test AIEngineeringFactory.slnx --no-build` (`VERIFICATION.md` section 4).
- Prefer `npm ci` for frontend dependency installation when `package-lock.json` is valid; do not unintentionally modify the lockfile (`VERIFICATION.md` section 5).
- Documentation-only tasks require accuracy checks against repository state and conflict checks, not application builds (`VERIFICATION.md` section 6).
- Do not stage, commit, or push without satisfying the approval gates in `GUARDRAILS.md` sections 9–11 and `WORKFLOW.md` sections 7, 12.
- Completion reports must contain the six items in `AGENTS.md` section 9; distinguish implementation completion from verification completion (`VERIFICATION.md` section 8).

## 5. Known Documentation Inconsistencies

These are recorded for awareness, not as license to edit policy documents without approval:

- `ARCHITECTURE.md` section 1 states only `ARCHITECTURE.md` exists today, while `GUARDRAILS.md`, `WORKFLOW.md`, `VERIFICATION.md`, `DECISIONS.md`, `MEMORY.md`, and `LESSONS.md` have since been created.
- `AGENTS.md` section 8 still says `.harness/` documents "will be added during Phase 1" and `REVIEW_POLICY.md` does not yet exist.
- `AGENTS.md` and analysis materials refer to `AIEngineeringFactory.sln`; the actual file is `.slnx`.
- A numeric "permitted retry limit" is referenced in several policies but is not defined.
- "Authorized by the workflow" for feature-branch pushes is not yet concretely defined.

## 6. Memory Governance

- Entries MUST be added or updated only when evidence is available; state the evidence with each entry.
- Modifying this document requires an explicitly assigned task and explicit human approval (`GUARDRAILS.md` sections 7, 11).
- Review this document at the start of significant tasks alongside the other `.harness/` documents (`AGENTS.md` section 8; `WORKFLOW.md` section 4).
