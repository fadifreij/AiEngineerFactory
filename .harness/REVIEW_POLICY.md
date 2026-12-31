# Review Policy

Canonical rules for independent review of changes in this repository. Applies to every change proposed for merge; supplements root `AGENTS.md` and links to `GUARDRAILS.md`, `VERIFICATION.md`, and `WORKFLOW.md` rather than duplicating their rules. Author self-review in `WORKFLOW.md` section 10 is preparation and does **not** satisfy this review gate.

## 1. Who Reviews (Independence)

- The reviewer **MUST NOT** be the author of the change — an author (human or agent) never approves their own work.
- Acceptable reviewers: a human reviewer, or a separate agent session/instance that did not write or edit the changes being reviewed.

## 2. What the Reviewer Checks

1. **Scope and intent:** implements the task's acceptance criteria and stays inside assigned scope; no unrelated refactors or edits (`GUARDRAILS.md` sections 7, 11).
2. **Architecture and security:** complies with `ARCHITECTURE.md` (section 4 boundaries) and `GUARDRAILS.md` sections 1–6 and 12–13 (Core independence, thin controllers, SQL/auth/secrets/PDF/tool rules).
3. **Dependencies and approvals:** no unapproved packages, version upgrades, or integrations; all `WORKFLOW.md` section 7 approvals obtained.
4. **Verification evidence:** required checks for every affected area executed and passing per `VERIFICATION.md` sections 3–8, tests added/updated per `GUARDRAILS.md` section 8, no skipped/suppressed failures, and doc claims verified per `VERIFICATION.md` section 6.
5. **Diff and Git hygiene:** clean, focused `git diff`; no secrets, build artifacts, local settings, nested `AGENTS.md` files, or policy edits outside `GUARDRAILS.md` section 7.

## 3. Severities and Examples

Every finding is reported with a file/line reference and one severity:

| Severity | Meaning | Example (one per severity) |
| --- | --- | --- |
| `BLOCKER` | Security violation, leaked secret, destructive/unauthorized action, or breaks build/tests. | Database password committed in `src/KnowledgeAssistant.Api/appsettings.json` (`GUARDRAILS.md` section 1). |
| `MAJOR` | Violates architecture/behavior requirements, misses an acceptance criterion, or lacks required tests/verification. | Search business logic added inside `WeatherForecastController` instead of Core (`ARCHITECTURE.md` section 4). |
| `MINOR` | Local naming, formatting, or clarity issue with no behavioral or policy impact. | Local variable named `tmp1` where surrounding code uses descriptive names. |

## 4. Pass/Fail and Re-review

- A review **FAILS** if there is **any unresolved `BLOCKER` or `MAJOR`** finding. A review **PASSES** only with zero unresolved `BLOCKER` and zero unresolved `MAJOR` findings and satisfied verification evidence. `MINOR` findings do not by themselves fail review; record them for follow-up.
- After fixes, rerun affected verification (`VERIFICATION.md` section 9) and obtain re-review from a non-author reviewer.
- Failed reviews count toward the retry limit in `GUARDRAILS.md` section 10. Merge authority and conditions are governed by `GUARDRAILS.md` section 9 (human-only, pull request only, after verification and review pass).
