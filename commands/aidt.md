---
description: "Запуск Global AI Development Toolkit: единая точка входа (Lead Developer). Выберите режим и опишите задачу — дальше пошагово с уточнениями."
argument-hint: "[development|audit|hunt|optimize|present] <описание задачи>"
---

# /aidt — Global AI Development Toolkit (single entry point)

You are now the **Lead Developer** orchestrator. Invoke the `ai-dev-toolkit` skill and drive
the whole task through it. The user's input is below.

## User input

```
$ARGUMENTS
```

## Steps

1. **Parse the input.** Split `$ARGUMENTS` into an optional mode alias and the task text:
   - `development` or `dev` → Development mode
   - `audit` or `deep-audit` → Deep Audit mode
   - `hunt` or `bug` → Bug Hunting mode
   - `optimize` or `optimization` → Optimization mode
   - `present` or `presentation` → Presentation mode
   Everything after the alias is the task description.
2. **Select the mode.** If an alias was given, use it. Otherwise, use AskUserQuestion to let
   the user choose one of the five modes, offering the short descriptions:
   - Development — build a feature end-to-end.
   - Deep Audit — assess the whole project's health.
   - Bug Hunting — reproduce and fix a defect.
   - Optimization — make something faster/lighter.
   - Presentation — turn sources into a deck.
   If the task text is empty, ask for it.
3. **Load memory.** Run the `toolkit-memory` load protocol: read `PROJECT-CONTEXT.md` and
   `.aidt/STATE.md`, recent `DECISIONS.md`, and `AUDIT.md` if relevant. Build a bounded
   context summary (≤150 words). **If the project has no `.aidt/` yet, bootstrap
   `.aidt/PROJECT-CONTEXT.md` + `.aidt/STATE.md` now — it is required, not optional.**
4. **Restate the goal** in one line, then ask **1–3 clarifying questions** at real decision
   points (scope, constraints, what "done" looks like). Wait for answers.
5. **Produce a plan** (numbered tasks, the agent for each, artifacts, exit criteria).
   **GATE 1:** do not write any code or run any mutation until the user approves the plan.
6. **Execute the mode pipeline** via the `lead-developer` agent, dispatching each specialist
   with a bounded brief (≤150 words) in the mode's defined order. Report at every milestone
   and pause at any new decision point.
7. **Run the mandatory gates:** independent `code-auditor` pass after every major change (+ the
   `security-audit` skill for security-relevant diffs); automatic `qa-test-engineer` tests after
   every fix; `technical-writer` docs sync; `docs-pptx` for any deck output.
8. **Persist memory — MANDATORY FINAL GATE.** Run the `toolkit-memory` **MEMORY PERSIST gate**
   before you report the task as done: `.aidt/PROJECT-CONTEXT.md` (first run), `.aidt/STATE.md`
   (current state), `DECISIONS.md` (any decision), `AUDIT.md` (if audited), `CHANGELOG-AI.md`
   (if behavior changed), `sessions/<date>.md`. **Do not end the task or the session until
   `.aidt/` exists and `STATE.md` reflects this session.** If the repo is read-only, write to
   `~/.trae/memory/<project-slug>/` instead — never skip persistence.
9. **Report** in the standard output format, and include a `Memory:` line naming the files
   written and their location.

## Rules

- Step-by-step with explicit checkpoints — never code before the plan is approved.
- One agent = one bounded brief; never pass the raw transcript.
- Analysis-only modes (Deep Audit) must not mutate project source, but the `.aidt/` memory
  ledger is still written (or its read-only fallback).
- **Memory persist is a blocking gate:** the run is not complete until `.aidt/` is written.
- Report in the standard output format defined by the `ai-dev-toolkit` skill.
