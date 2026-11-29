---
description: "Deep Audit mode: глубокий аудит проекта — архитектура, качество кода, безопасность, зависимости, тесты и приоритизированный отчёт."
argument-hint: "[путь или 'весь проект']"
---

# /aidt-audit — Deep Audit mode

Запускает режим **Deep Audit** тулкита: инвентаризация проекта, карта архитектуры, сплошной
аудит кода, проверка безопасности, зависимостей и тестов, затем единый приоритизированный
отчёт. Режим только для чтения — репозиторий не изменяется.

Invoke the `ai-dev-toolkit` skill in **Deep Audit** mode with the scope below, and have the
`lead-developer` agent run the pipeline.

## User input

```
$ARGUMENTS
```

## Instructions

1. Load project memory via `toolkit-memory`; read `.aidt/AUDIT.md` to compare with the last run.
2. Confirm the scope (a path, a module, or "весь проект"); this mode is **analysis-only and must
   not mutate project source** (the `.aidt/` memory ledger is still written).
3. Run the Deep Audit pipeline in order: inventory → software-architect (architecture map) →
   code-auditor (sweep) → security-audit → qa-test-engineer (coverage gaps) → code-auditor
   (prioritized report).
4. Produce one severity-ranked report (Critical → High → Medium → Low) with file:line evidence
   and a suggested fix per finding.
5. Persist — **blocking gate; do not finish before this**: overwrite `.aidt/AUDIT.md` with the
   latest run, update `.aidt/STATE.md`, and bootstrap `.aidt/PROJECT-CONTEXT.md` on the first run.
