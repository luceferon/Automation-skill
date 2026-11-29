---
description: "Bug Hunting mode: воспроизвести, локализовать и починить баг с постоянным регрессионным тестом и независимой проверкой."
argument-hint: "<симптом/баг>"
---

# /aidt-hunt — Bug Hunting mode

Запускает режим **Bug Hunting** тулкита: воспроизвести симптом, локализовать причину,
подтвердить гипотезу, применить минимальную правку, добавить регрессионный тест и независимо
проверить результат.

Invoke the `ai-dev-toolkit` skill in **Bug Hunting** mode with the symptom below, and have the
`lead-developer` agent run the pipeline.

## User input

```
$ARGUMENTS
```

## Instructions

1. Load project memory via `toolkit-memory` and restate the symptom; ask 1–3 clarifying
   questions if the repro is unclear.
2. Run the Bug Hunting pipeline in order: qa-test-engineer (reproduce as the smallest failing
   test) → senior-software-engineer (isolate → hypothesize → instrument → minimal fix) →
   qa-test-engineer (keep the repro as a permanent regression test) → code-auditor (independent
   verification).
3. Fix the root cause, not the symptom; never leave debug instrumentation behind.
4. If the bug cannot be reproduced, stop and report rather than guessing.
5. Persist — **blocking gate; do not report the fix as done before this**: update `.aidt/STATE.md`
   and add one `CHANGELOG-AI.md` line; update `.aidt/AUDIT.md` if the bug was security-relevant.
