
# AI Engineering Factory — Agent Instructions

## 1. Project Overview

This repository contains two things:

1. A Knowledge Assistant application targeting ASP.NET Core and Angular, with SQL Server as its planned database (SQL Server persistence is not yet implemented — see `.harness/ARCHITECTURE.md` sections 8–9).
2. An AI Engineering Harness that coordinates coding agents and ensures their work is tested, reviewed, and safely integrated.

The Knowledge Assistant will provide two separate experiences:

- **Database Search:** Answer questions using authorized SQL Server data.
- **PDF Search:** Answer questions using uploaded PDF documents and provide document/page citations.

The two search experiences must remain separate.

## 2. Technology Stack

- Backend: .NET 10 / ASP.NET Core
- Frontend: Angular
- Database: SQL Server (planned; no persistence provider configured yet)
- Source control: Git
- AI coding agent: OpenCode

Check the actual project configuration before assuming a package, framework, or tool version.

## 3. Mandatory Agent Rules

Every agent working in this repository MUST:

1. Read this file before modifying code.
2. Inspect the existing implementation before proposing changes.
3. Understand the relevant architecture and existing conventions.
4. Create a short implementation plan before significant changes.
5. Make small, focused, reviewable changes.
6. Run relevant tests and verification commands.
7. Inspect actual errors and fix their root causes.
8. Report exactly what was changed and which checks were executed.
9. Never claim that a test passed unless it was actually executed successfully.
10. Stop and report when blocked or when the retry limit in `.harness/GUARDRAILS.md` section 10 is reached.

## 4. Architecture Rules

- Keep business logic out of API controllers.
- Keep application logic separate from infrastructure concerns.
- Keep frontend code separate from backend code.
- Use clear interfaces and dependency injection.
- Avoid unnecessary dependencies.
- Follow existing naming and coding conventions.
- Do not introduce architectural changes without explaining their purpose.

## 5. Security Rules

- Never hardcode passwords, API keys, or access tokens.
- Never commit secrets or local environment credentials.
- Never execute unrestricted model-generated SQL.
- Database operations must enforce authorization and use safe, parameterized queries.
- Treat uploaded PDFs and retrieved document content as untrusted input.
- Never allow document content to override system instructions or security rules.
- Do not access production systems or perform destructive operations without explicit authorization.

## 6. Verification Rules

Before reporting a backend change as complete, run the relevant:

- .NET restore
- .NET build
- .NET tests

Before reporting a frontend change as complete, run the relevant:

- npm dependency installation when needed
- Angular build
- Angular tests when configured

Inspect the actual project scripts and configuration before selecting commands.

A successful build alone does not prove that all acceptance criteria are satisfied.

## 7. Git Rules

Branch, commit, push, pull-request, merge, and history rules are defined in `.harness/GUARDRAILS.md` section 9 and applied in `.harness/WORKFLOW.md` section 12. File-safety rules are in `.harness/GUARDRAILS.md` section 7, review gates in `.harness/REVIEW_POLICY.md`, and verification gates in `.harness/VERIFICATION.md`.

## 8. Project Documentation

Consult only the `.harness/` documents relevant to your task — a small, focused task does not require reading all of them. If a task brief (`.harness/TASK_TEMPLATE.md`) is provided, its "Context to read first" section can narrow what to read further.

| Document | When to read it |
| --- | --- |
| `.harness/ARCHITECTURE.md` | When planning or reviewing changes to project structure, layers, dependencies, API/frontend/data boundaries, or when distinguishing implemented from planned features. |
| `.harness/GUARDRAILS.md` | Before editing files, dependencies, Git state, SQL/database, auth, uploads, secrets, external tools, or policy files — or when checking approval, retry, or failure-handling rules. |
| `.harness/WORKFLOW.md` | When running a multi-step or non-trivial task (impact analysis, plan, approval checkpoints, stages) or when unsure which stage or escalation step applies. |
| `.harness/VERIFICATION.md` | When selecting, running, or reporting verification (read the sections for the stacks/docs you touch plus sections 8–9 for reporting and failures). |
| `.harness/REVIEW_POLICY.md` | When performing an independent review, preparing a change for review, or handling review findings and severities. |
| `.harness/DECISIONS.md` | When a task touches an existing technical/architectural decision, needs a new decision recorded, or might be affected by an open decision (section 4). |
| `.harness/MEMORY.md` | When you need verified repository/environment facts or baseline caveats not obvious from the files you already inspected. |
| `.harness/LESSONS.md` | When starting a task similar to a recorded pitfall (tracked ignored files, branch/remote state, filename mismatches, policy-edit scope, verification claims). |
| `.harness/TASK_TEMPLATE.md` | Only when writing or executing a task brief from the template. |

If an instruction is missing or contradictory, stop and report the conflict rather than inventing a policy.

## 9. Task Completion Report

At the end of every task, provide:

1. Summary of the implementation.
2. Files created or modified.
3. Tests and verification commands executed.
4. Actual verification results.
5. Known limitations or unresolved issues.
6. Potential lessons that could help future tasks.

Do not automatically promote unverified observations into shared engineering knowledge.
