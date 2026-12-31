---
description: Run one task file through the inner loop, e.g. /task T-001
agent: build
---
Execute the task in `.harness/tasks/$1.md`. Stay inside its scope.

1. UNDERSTAND. Read the task file, `AGENTS.md`, `.harness/WORKFLOW.md` and `.harness/GUARDRAILS.md`. Check that the current branch is not the main branch; if it is, stop. List which entries in `.harness/LESSONS.md` apply to this task, or say "none apply".
2. PLAN. Write a short plan: files to change, tests to add, checks to run. If the plan needs something GUARDRAILS.md puts behind approval, stop and ask.
3. IMPLEMENT the smallest change that meets the acceptance criteria, with tests.
4. VERIFY with `powershell -NoProfile -File scripts/verify.ps1`. The exit code decides, not your opinion.
5. IF IT FAILS, read the log, state the root cause in one sentence, fix that cause, and go back to 4. Never skip, delete or weaken a check. The retry limit is in the task file. When you reach it, stop and report what you tried.
6. REVIEW. Launch the `reviewer` subagent with the task file path and the base branch. Fix every BLOCKER and MAJOR finding, then go back to 4. Each review round counts as one attempt.
7. LEARN. If something surprised you or failed, write `.harness/proposals/$1.md` in the LESSONS.md format with status "Proposed" and real evidence. If nothing did, do not write one.
8. COMMIT on this branch. Do not push.
9. REPORT using the completion report in `AGENTS.md`. Include the attempt count, the path of the last verify run, and the reviewer verdict.
