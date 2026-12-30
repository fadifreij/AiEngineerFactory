# Project Decision Log

## 1. Purpose

This document records the architectural, technical, and implementation decisions made throughout the project.

It serves as the single source of truth for understanding:
- What decisions have been made.
- Why those decisions were made.
- Which alternatives were considered.
- What constraints must be respected.
- Which decisions are still open.

This document supplements the root `AGENTS.md`, `.harness/ARCHITECTURE.md`, `.harness/GUARDRAILS.md`, `.harness/WORKFLOW.md`, and `.harness/VERIFICATION.md`. It records actual decisions evidenced in the repository and clearly distinguishes accepted decisions from proposed or planned ones; agents MUST NOT treat proposed or planned decisions as implemented.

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

The repository contains `AIEngineeringFactory.slnx` (XML solution format), while `AGENTS.md` section 8 and earlier analysis materials refer to `AIEngineeringFactory.sln` (`ARCHITECTURE.md` sections 16).

**Decision:**

Use `AIEngineeringFactory.slnx` as the solution file for solution-level verification (see `VERIFICATION.md` section 4) until a human approves any change to the solution format or scope.

**Alternatives Considered:**

- Converting to classic `.sln`: rejected as an unapproved change with no demonstrated need.
- Managing projects individually without a solution: rejected because solution-level verification is the standard reference.

**Rationale:**

Follows the actual repository state rather than an assumed filename, and preserves deterministic verification commands.

**Consequences:**

- Benefits: verification commands reference the real file.
- Limitations: documentation references to `.sln` remain an inconsistency to resolve (`ARCHITECTURE.md` section 16).
- Risks: adding `KnowledgeAssistant.Web` to the solution is still an open decision.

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
- Limitations: `REVIEW_POLICY.md` is not yet created.
- Risks: stale statements in `ARCHITECTURE.md` section 1 ("only `ARCHITECTURE.md` exists today") remain to be reconciled.

---

### DEC-007: SQL Server 2025 Express with VECTOR for planned search

**Status:** Proposed

**Date:** 2026-12-30

**Context:**

`AGENTS.md` section 2 names SQL Server generically as the database; the project target has been stated as SQL Server 2025 Express with `VECTOR` capabilities for semantic/vector search over PDF content. No SQL Server packages, `DbContext`, or vector configuration exist in the repository (`ARCHITECTURE.md` sections 8, 9, 16).

**Decision:**

Propose SQL Server 2025 Express with `VECTOR` as the intended persistence and vector-search store, subject to human confirmation and approval before introducing any dependency or configuration.

**Alternatives Considered:**

- A separate vector database: considered but not selected because it adds infrastructure and dependency scope; remains an option if human review finds SQL Server VECTOR insufficient.
- Deferring persistence technology choice until implementation: rejected as a proposal target, though final confirmation is still open.

**Rationale:**

Consolidates relational and vector search on a single SQL Server platform while keeping the decision explicitly open until confirmed and approved.

**Consequences:**

- Benefits: single data platform for Database Search and PDF/vector search.
- Limitations: not reflected in code or configuration; `AGENTS.md` does not yet mention 2025 Express or VECTOR.
- Risks: requires approval for new NuGet dependencies and security/authorization design before implementation (`GUARDRAILS.md` sections 3, 4, 5).

---

## 4. Open Decisions

List decisions that require further investigation or agreement.

- **OD-001: API naming typo (`KnoledgeAssistant.Api`).** The API `.csproj`, root namespace, and `.http` file omit the `w`, and `AIEngineeringFactory.slnx` references the misspelled file (`ARCHITECTURE.md` section 16). Decide whether to rename and, if so, approve the coordinated changes.
- **OD-002: Solution scope and filename references.** Decide whether to add `KnowledgeAssistant.Web` to `AIEngineeringFactory.slnx` and reconcile `.sln` references in `AGENTS.md` and analysis materials (`ARCHITECTURE.md` section 16).
- **OD-003: Tracked build artifacts and local settings.** `obj/` files and `src/KnowledgeAssistant.Api/appsettings.Development.json` are tracked despite `.gitignore` (`GUARDRAILS.md` section 7; `ARCHITECTURE.md` section 16). Requires explicit human approval for `git rm --cached` + commit.
- **OD-004: Feature-branch push authorization and protected branch name.** "Authorized by the workflow" for pushes is not yet concretely defined; protected branch is referred to as `main` while the local branch is `feature/architecture-documentation` (`GUARDRAILS.md` sections 9, 11; `WORKFLOW.md` sections 7, 12).
- **OD-005: Permitted retry limit.** Referenced in `AGENTS.md` section 3, `GUARDRAILS.md` sections 10, 14, `WORKFLOW.md` section 13, and `VERIFICATION.md` section 9, but no numeric limit is defined.
- **OD-006: Authentication, authorization, and data-access model.** No authentication scheme, authorization policies, CORS, or Database Search data scope exist (`ARCHITECTURE.md` sections 5, 13); must be defined before search features are implemented.
- **OD-007: PDF upload limits, storage, and embeddings pipeline.** Upload validation limits, document storage location, embedding generation, and citation retrieval are unspecified (`ARCHITECTURE.md` sections 9, 16).
- **OD-008: Confirmation of DEC-007.** Human confirmation of SQL Server 2025 Express + VECTOR and approval of related dependencies.
- **OD-009: `REVIEW_POLICY.md` and deployment topology.** `REVIEW_POLICY.md` is planned (`AGENTS.md` section 8); CI/CD, containerization, and frontend-backend integration/hosting are not yet specified (`ARCHITECTURE.md` section 14).

## 5. Superseded Decisions

Keep historical decisions here with references to the decisions that replaced them.

None yet.

## 6. Decision Governance

- Significant architectural and technical decisions must be documented.
- Accepted decisions must not be changed silently.
- Changes to accepted decisions require an explanation and updated status.
- New decisions must use sequential identifiers.
- Historical decisions must remain available for traceability.
- Agents MUST NOT make or alter accepted decisions unilaterally; proposed decisions and open decisions require human review and approval per `GUARDRAILS.md` section 10 and `WORKFLOW.md` section 7.
- Modifying this document requires an explicitly assigned policy-editing task and explicit human approval (`GUARDRAILS.md` sections 7, 11).
