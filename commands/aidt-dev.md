---
description: "Development mode: разработать функцию или возможность от начала до конца с планом, тестами, аудитом и документацией."
argument-hint: "<что разработать>"
---

# /aidt-dev — Development mode

Запускает режим **Development** тулкита: построить новую возможность от начала до конца —
брейншторм, спецификация, план, реализация через TDD, тесты, независимый аудит и
синхронизация документации.

Invoke the `ai-dev-toolkit` skill in **Development** mode with the task below, and have the
`lead-developer` agent run the full pipeline.

## User input

```
$ARGUMENTS
```

## Instructions

1. Load project memory via `toolkit-memory` (bounded summary, ≤150 words).
2. Restate the goal and ask 1–3 clarifying questions; wait for answers.
3. Produce the plan (software-architect design → ordered vertical slices) and stop at
   **GATE 1** for approval. Never code before approval.
4. Run the Development pipeline in order: technical-writer → software-architect →
   senior-software-engineer (TDD) → (ui-ux-designer if UI) → qa-test-engineer → code-auditor →
   (security-audit if security-relevant) → technical-writer (docs).
5. Enforce the mandatory gates: independent audit after every major change, tests after every
   fix, docs synced.
6. Finish by saving memory — **blocking gate; do not report the task as done before this**:
   `.aidt/STATE.md`, any `DECISIONS.md` entry, `AUDIT.md` if audited, one `CHANGELOG-AI.md`
   line, and a session file. Bootstrap `.aidt/PROJECT-CONTEXT.md` if this is the first run.
