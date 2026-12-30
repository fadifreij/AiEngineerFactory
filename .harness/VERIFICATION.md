# Verification

## 1. Purpose

This document defines the verification standards that AI coding agents MUST follow when modifying the AI Engineering Factory repository.

Its purpose is to ensure that changes are tested, validated, and reviewed before they are considered complete.

Verification MUST be appropriate to the type, scope, and risk of the change.

This document applies to all AI coding agents and supplements:

- Root `AGENTS.md`
- `.harness/ARCHITECTURE.md`
- `.harness/GUARDRAILS.md`
- `.harness/WORKFLOW.md`

If requirements conflict, agents MUST follow the applicable higher-priority instruction and MUST NOT bypass security or approval requirements.

---

## 2. Core Verification Principles

Agents MUST:

1. Verify changes using actual commands and observable results.
2. Inspect project configuration before selecting verification commands.
3. Test the behavior affected by the change.
4. Verify that changes respect the architecture and security requirements.
5. Investigate failures rather than hiding or suppressing them.
6. Report exactly what was verified and what was not verified.
7. Never claim that a test, build, or validation passed unless it was actually executed successfully.

Agents MUST NOT:

- Assume that a project builds because the code appears correct.
- Assume that tests pass without executing them.
- Ignore failing tests or ignore non-zero exit codes.
- Suppress failures, skip tests, or lower coverage/quality thresholds to force a passing result.
- Treat a successful build alone as proof that acceptance criteria are satisfied.
- Claim that a test, build, or validation passed without having executed it successfully.
- Verify only the happy path when the change affects security, authorization, or untrusted input.

---

## 3. Verification by Change Type and Risk

Verification MUST be selected according to what the change touches and its risk:

- **Backend (.NET) change:** run the relevant restore, build, and tests (section 4).
- **Frontend (Angular) change:** run the relevant dependency install, build, and tests (section 5).
- **Documentation or `.harness/` policy change:** verify accuracy against actual repository state and check for conflicts with existing policies (section 6); no application build is required unless configuration or code was also changed.
- **Configuration or dependency change:** run the affected backend and/or frontend verification and confirm pinned versions are unchanged unless explicitly approved (`GUARDRAILS.md` section 3).
- **Architecture, security, authorization, SQL, PDF/upload, or external-integration change:** in addition to build and tests, perform the checks in section 7 and respect all approval gates in `GUARDRAILS.md` sections 3–6 and 13 / `WORKFLOW.md` section 7.

When a change spans multiple areas, agents MUST run the verification for every affected area.

---

## 4. Backend Verification

Agents MUST inspect the actual project files and scripts before selecting commands (`AGENTS.md` section 6). Current baseline (`ARCHITECTURE.md` sections 3, 10, 14):

- Solution: `AIEngineeringFactory.slnx` (pinned .NET SDK `10.0.400` via `global.json`).
- Projects: `src/KnowledgeAssistant.Core`, `src/KnowledgeAssistant.Api`, `tests/KnowledgeAssistant.Core.Tests` (xUnit); `src/KnowledgeAssistant.Web` is not in the solution.

Solution-level verification is the standard reference:

```bash
dotnet restore AIEngineeringFactory.slnx
dotnet build AIEngineeringFactory.slnx --no-restore
dotnet test AIEngineeringFactory.slnx --no-build
```

- **Solution-level verification** uses `AIEngineeringFactory.slnx` as shown above.
- **Project-level verification** targets affected project(s) and relevant tests for smaller, focused changes.

Agents MUST:

- Inspect project dependencies before selecting project-specific commands.
- Use solution-level verification when changes affect multiple projects, shared dependencies, or solution-wide configuration.
- NOT omit required dependency restoration or build steps when using `--no-restore` or `--no-build`.
- Add or update unit tests for new or changed behavior where a test framework exists (`tests/KnowledgeAssistant.Core.Tests`, xUnit).
- Run the affected tests and confirm the actual exit status and output.
- Report the exact commands executed and their actual results.
- Verify that `KnowledgeAssistant.Core` remains free of ASP.NET Core, Angular, SQL Server, and OpenCode references (`ARCHITECTURE.md` section 4; `GUARDRAILS.md` section 2).
- Confirm no new NuGet dependency or version upgrade was introduced without explicit human approval (`GUARDRAILS.md` section 3).

Agents MAY:

- Run verification against affected projects and relevant tests for smaller, focused changes.

---

## 5. Frontend Verification

Agents MUST inspect `src/KnowledgeAssistant.Web/package.json` and `angular.json` before selecting commands (`AGENTS.md` section 6). Current baseline (`ARCHITECTURE.md` sections 7, 10, 14):

- Angular 21 standalone with SSR/prerender; Vitest via `@angular/build:unit-test`; `npm` is the package manager.

Relevant commands (run as applicable to the change):

- `npm ci` — preferred reproducible dependency installation when a valid `package-lock.json` exists.
- `npm install` — only when justified by the repository state and permitted by `GUARDRAILS.md`.
- `npm run build` (`ng build`) — Angular build.
- `npm test` (`ng test`) — Angular unit tests when configured.
- `npm run serve:ssr:knowledge-assistant-web` — only when verifying SSR runtime behavior locally.

Agents MUST:

- Prefer `npm ci` when a valid `package-lock.json` exists.
- NOT install dependencies unnecessarily when the existing installation is sufficient.
- Comply with `GUARDRAILS.md` approval requirements for dependency installation, dependency modifications, and version upgrades (`GUARDRAILS.md` section 3).
- NOT unintentionally modify the lockfile during verification.
- Add or update tests for new or changed component/service behavior where configured (Vitest).
- Run the affected tests and confirm the actual exit status and output.
- Confirm no new npm dependency or version upgrade was introduced without explicit human approval (`GUARDRAILS.md` section 3).

Agents MAY:

- Use `npm install` only when justified by the repository state and permitted by `GUARDRAILS.md`.

---

## 6. Documentation and Policy Verification

Agents MUST:

- Verify that documentation describes the **actual** implementation, distinguishing implemented from planned functionality, and does not invent classes, interfaces, services, dependencies, or patterns (`ARCHITECTURE.md` section 15).
- Check that documentation does not contradict `AGENTS.md`, `ARCHITECTURE.md`, `GUARDRAILS.md`, `WORKFLOW.md`, or this document; report any conflict rather than silently overriding it (`AGENTS.md` section 8; `GUARDRAILS.md` section 14).
- Confirm root `AGENTS.md` remains at the repository root and no nested `AGENTS.md` files were created (policy-edit permission follows `GUARDRAILS.md` section 7).
- Confirm policy documents (`AGENTS.md`, `ARCHITECTURE.md`, `.harness/` documents) were modified only as permitted by `GUARDRAILS.md` section 7 (explicit task assignment plus explicit human approval).
- Verify claims against observable repository state (for example, using `git ls-files` for tracked-file statements).

---

## 7. Architecture, Security, and Safety Verification

For changes affecting architecture, security, authorization, SQL, documents/uploads, or external integrations, agents MUST verify compliance with the corresponding `GUARDRAILS.md` sections in addition to build and tests (rules are linked, not duplicated):

- Architecture and search-experience boundaries: `GUARDRAILS.md` section 2.
- Secrets and sensitive logging: `GUARDRAILS.md` sections 1 and 12.
- SQL safety and database access scope: `GUARDRAILS.md` section 4.
- Authentication and authorization: `GUARDRAILS.md` section 5.
- Uploaded documents, prompt injection, and citations: `GUARDRAILS.md` section 6.
- External tools, MCP servers, and integrations: `GUARDRAILS.md` section 13.

Agents MUST also verify that all required human approvals were obtained before any gated action (`WORKFLOW.md` section 7; `GUARDRAILS.md` section 10).

Agents MUST NOT perform destructive verification against production systems or access production data without explicit human authorization (`GUARDRAILS.md` sections 4, 10).

---

## 8. Evidence, Reporting, and Completion Criteria

Agents MUST:

- Record the exact commands executed and their observed results (pass/fail, relevant output).
- Include these results in the six-item completion report defined in `AGENTS.md` section 9 (linked from `GUARDRAILS.md` section 14 and `WORKFLOW.md` section 14).
- Report explicitly what was verified and what was not verified (for example, tests not configured, approvals pending, or checks deferred).
- Inspect `git status` and `git diff` to confirm only intended files changed and no secrets, build artifacts (`bin/`, `obj/`), ignored local settings, or unrelated edits are staged (`GUARDRAILS.md` sections 1, 7, 9; `WORKFLOW.md` sections 10, 12).

A task MUST NOT be reported as fully verified when relevant verification checks remain failing, blocked, or unexecuted.

Agents MUST distinguish between:

- Implementation completed.
- Verification completed successfully.
- Verification partially completed.
- Verification blocked or unsuccessful.

Any unresolved verification failure, unavailable check, or limitation MUST be reported explicitly. Reporting a failure honestly does not make the verification successful.

A change is complete for verification purposes only when:

1. All relevant verification commands for the affected areas were executed successfully (any failing, blocked, or unexecuted relevant check means verification is not complete — classify it as partially completed, blocked, or unsuccessful per above).
2. Acceptance criteria were checked against actual behavior, not assumed from a clean build.
3. All required approval checkpoints were satisfied.
4. The completion report reflects the real, observed results.

---

## 9. Failure Handling and Re-verification

Agents MUST:

- Inspect actual errors, identify root causes, and fix them before re-running verification (`GUARDRAILS.md` section 14; `WORKFLOW.md` section 13).
- After modifying code or configuration to address a verification failure, rerun all relevant checks affected by that modification.
- NOT claim successful verification based solely on an earlier passing result if subsequent modifications could have affected that result.
- Re-run the full relevant verification set after a fix; a later passing command does not erase an earlier failing check that was not re-run.
- Stop and report when blocked, when an approval is missing, or when the retry limit in `GUARDRAILS.md` section 10 is reached, including the exact failing command/error.
- Report conflicts with higher-priority instructions rather than resolving them unilaterally.

Agents MUST NOT mask errors, ignore exit codes, paper over failing checks, or promote unverified observations into shared engineering knowledge (`GUARDRAILS.md` section 14).
