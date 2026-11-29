# Sources & Provenance

The Global AI Development Toolkit synthesizes ideas from established open-source agent/skill
projects. This file records, for each source, **what was adapted** and the **license note**
that applies. All adapted text in this toolkit is an original reformulation; no third-party
prose is reproduced verbatim. Names and licenses below are attributed to their upstream
authors.

---

## obra/superpowers

- **License:** MIT.
- **Adapted:** the `superpowers` approach to composable, task-oriented skills with clear
  activation and "when not to use" boundaries; the idea that skills orchestrate other
  capabilities rather than doing everything inline. Inspired the orchestrator-plus-specialists
  split used here.

## DietrichGebert/ponytail

- **License:** as published upstream (permissive; verify the repository's current LICENSE).
- **Adapted:** the notion of a persistent, evolving persona/"Developer" that accumulates
  decisions over time — reframed here as the bounded `.aidt/` memory layer and the
  `lead-developer` persona.

## nextlevelbuilder/ui-ux-pro-max-skill

- **License:** as published upstream (verify the repository's current LICENSE).
- **Adapted:** the structure of a dedicated UI/UX specialist with explicit layout, spacing,
  contrast, and accessibility checklists. Informed the `ui-ux-designer` agent's scope and the
  Presentation mode's visual-polish step.

## trailofbits/skills

- **License:** CC BY-SA 4.0.
- **Adapted:** the security-audit mindset — evidence-based, severity-ranked findings, and the
  habit of separating security review from implementation. Informed the `security-audit` gate
  and the Deep Audit mode's security phase.
- **Note:** CC BY-SA 4.0 is share-alike; attribution is provided here and any derived text is
  an original reformulation rather than a copy.

## addyosmani/agent-skills

- **License:** as published upstream (verify the repository's current LICENSE).
- **Adapted:** the breadth of practical, role-based engineering skills (architecture,
  implementation, testing, review) and their clean activation patterns. Informed the overall
  agent roster and the mode pipelines.

## anthropics/skills

- **License:** Apache-2.0.
- **Adapted:** the SKILL.md conventions — frontmatter with `name`/`description`, imperative
  activation guidance, and progressive disclosure via reference files. This is the base file
  format this toolkit follows.

## mattpocock/skills

- **License:** as published upstream (verify the repository's current LICENSE).
- **Adapted:** the emphasis on tight, exemplar-driven skill design and short, high-signal
  instructions over exhaustive prose. Informed the "bounded brief" handoff style.

## Graphify-Labs/graphify

- **License:** as published upstream (verify the repository's current LICENSE).
- **Adapted:** the idea of mapping a codebase as a graph of components and relationships.
  Informed the Deep Audit mode's architecture-map phase and how the `software-architect`
  agent describes execution paths.

## elementalsouls/Claude-BugHunter

- **License:** as published upstream (verify the repository's current LICENSE).
- **Adapted:** the reproduce → isolate → hypothesize → instrument → fix → verify loop for
  defect hunting. This is the backbone of the Bug Hunting mode.

## vercel-labs/agent-skills

- **License:** as published upstream (verify the repository's current LICENSE).
- **Adapted:** modern web-app engineering patterns and the practice of shipping small, focused
  skills tied to concrete deliverables. Informed the Development mode's slice-based pipeline.

## cathrynlavery/diagram-design

- **License:** as published upstream (verify the repository's current LICENSE).
- **Adapted:** principles for clear, purposeful diagrams (one message per visual, restrained
  color, legible labels). Informed the Presentation mode's diagram and slide-design steps.

---

## Orchestrator patterns (general)

- **Adapted:** the conductor/worker pattern common to agent-orchestration systems — a thin
  Lead that owns planning, gates, handoffs, and memory while specialists own execution. This
  is the core structure of `ai-dev-toolkit` and the `lead-developer` agent.
- **Influences:** the shared phases, two human gates, and agent-map ideas expressed in the
  ECC `orch-*` skill family (`orch-pipeline`), generalized here into five selectable modes.

---

## License and attribution notes

- MIT and Apache-2.0 sources permit use with attribution; attribution is given above.
- CC BY-SA 4.0 (trailofbits/skills) is share-alike — this file provides attribution, and all
  adapted material is an original reformulation, not a reproduction.
- Where a source's exact license is unstated above, verify the upstream repository's LICENSE
  before redistribution; the ideas were used at the conceptual level (workflow shapes,
  checklists, and activation patterns) rather than copied as text.
- No source project is a runtime dependency of this toolkit; the toolkit ships no external
  packages, credentials, or private paths from these projects.
