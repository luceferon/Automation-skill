---
description: "Presentation mode: собрать источники, построить структуру, спроектировать и сгенерировать презентацию (PPTX) или схемы."
argument-hint: "<тема презентации / исходные материалы>"
---

# /aidt-present — Presentation mode

Запускает режим **Presentation** тулкита: собрать исходные материалы, построить нарративную
структуру, спроектировать визуальную систему, сгенерировать презентацию (PPTX) или схемы и
проверить результат.

Invoke the `ai-dev-toolkit` skill in **Presentation** mode with the topic/sources below, and
have the `lead-developer` agent run the pipeline.

## User input

```
$ARGUMENTS
```

## Instructions

1. Load project memory via `toolkit-memory`; collect and **bound** the source material and strip
   anything that looks like a secret. Ask for audience, length, and tone if not given.
2. Run the Presentation pipeline in order: technical-writer (narrative outline, one message per
   slide) → presentation-designer (structure + visual system) → ui-ux-designer (spacing,
   contrast, accessibility polish) → docs-pptx (generate the PPTX/diagrams) → lead-developer
   (review against the outline).
3. Only produce the deck after its outline matches what the user approved.
4. Review the artifact before finishing: message-per-slide, evidence present, no overflow,
   speaker notes where useful.
5. Persist — **blocking gate; do not finish before this**: save the deck path and the outline in
   the session file, update `.aidt/STATE.md`, and add a `CHANGELOG-AI.md` line.
