---
description: "Optimization mode: оптимизировать производительность/вес/стоимость с baseline, профилированием, reuse-first и проверкой отсутствия регрессий."
argument-hint: "<что оптимизировать>"
---

# /aidt-optimize — Optimization mode

Запускает режим **Optimization** тулкита: измерить baseline, профилировать и найти реальное
узкое место, предпочесть переиспользование существующего кода, отрефакторить, замерить
результат и убедиться в отсутствии регрессий.

Invoke the `ai-dev-toolkit` skill in **Optimization** mode with the target below, and have the
`lead-developer` agent run the pipeline.

## User input

```
$ARGUMENTS
```

## Instructions

1. Load project memory via `toolkit-memory` and define the metric under optimization (latency,
   throughput, memory, bundle size, cost).
2. Run the Optimization pipeline in order: qa-test-engineer (baseline with the exact harness) →
   software-architect (profile + reuse-first candidates) → senior-software-engineer (refactor,
   one change at a time) → qa-test-engineer (re-benchmark with the same harness) → code-auditor
   (verify no regression).
3. Reuse existing utilities/patterns before writing new code.
4. Report the measured delta; if the gain is within noise, say so — never claim an unmeasured win.
5. Persist — **blocking gate; do not finish before this**: record the delta in `.aidt/STATE.md`
   and add a `DECISIONS.md` entry if a library or algorithm was swapped.
