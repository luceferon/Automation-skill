---
name: ai-dev-toolkit
description: Оркестратор Global AI Development Toolkit в роли Lead Developer — пользователь описывает задачу одной командой /aidt, выбирает режим (Development, Deep Audit, Bug Hunting, Optimization, Presentation) и получает пошаговый план с уточнениями, независимый аудит, автотесты и синхронизацию документации. Использовать при разработке функции, глубоком аудите проекта, поиске багов, оптимизации или подготовке презентации; триггеры: "запусти тулкит", "главный разработчик поведёт", "разработай фичу", "сделай глубокий аудит", "найди баг", "оптимизируй код", "сделай презентацию", "run the toolkit", "lead developer", "deep audit this project", "hunt this bug".
metadata:
  origin: community
  adapted-from: obra/superpowers + addyosmani/agent-skills + orchestrator patterns
  toolkit: global-ai-development-toolkit
---

# Global AI Development Toolkit — Orchestrator

This skill is the brain behind the `/aidt` command and the `lead-developer` agent. The
user types one command, describes a task in plain language, and the Lead Developer runs
everything else: it selects one of five modes, clarifies the goal, proposes a plan, waits
for approval, then executes the mode pipeline with the right specialist agents while
enforcing mandatory quality gates. The toolkit **never writes code before an approved
plan** and **never ships a change without an independent audit and tests**.

The toolkit is a **conductor, not a soloist**. It owns the plan, the handoffs, the gates,
and the memory — the specialist agents own the actual work. The Lead Developer stays thin:
bounded briefs, one agent per step, explicit exit criteria.

## When to Activate

Activate when the user wants an end-to-end, guided workflow rather than a single-shot
answer:

- The user types `/aidt` (optionally with a mode word and a task description).
- The user asks for the "Lead Developer" / "главный разработчик" to take over.
- The user describes a multi-step goal: build a feature, audit a project, hunt a bug,
  optimize performance, or prepare a deck.
- A mode shortcut command is used: `/aidt-dev`, `/aidt-audit`, `/aidt-hunt`,
  `/aidt-optimize`, `/aidt-present`.
- The user wants checkpoints, approvals, and quality guarantees instead of a fast answer.

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| One-file, obvious change with no design choice | the `senior-software-engineer` agent directly |
| A single code review of an MR/PR diff | the `code-auditor` agent or `/code-review` |
| Pure information/reference question | answer directly, no workflow |
| A quick architecture sketch | the `software-architect` agent |
| Running an existing test suite only | the `qa-test-engineer` agent |
| Generating a standalone doc/slide with no project context | `technical-writer` / `presentation-designer` directly |
| Scaffolding a brand-new repo from a spec doc | an orchestrated MVP flow (`orch-build-mvp`) |

## The single-entry contract

The contract the user experiences, in order, every time:

1. **One entry.** The user runs `/aidt` and describes a task. Nothing else is required.
2. **Mode selection.** If the mode is not implied by the request or an alias, the Lead
   Developer offers the five modes and lets the user pick (never guesses silently).
3. **Clarify before planning.** The Lead asks 1–3 targeted questions at real decision
   points — scope, constraints, and "what does done look like". No coding yet.
4. **Plan, then a gate.** The Lead produces a plan (tasks, agents, artifacts) and waits
   for explicit approval. **GATE 1.**
5. **Execute with checkpoints.** The mode pipeline runs; between gates it flows without
   stopping, but it reports at every milestone and pauses at any new decision point.
6. **Mandatory gates.** After every major change: independent audit; after every fix:
   automated tests; docs synced; presentation path uses the deck generator.
7. **Persist.** The Lead writes a bounded memory update so the next session resumes fast.

## The five modes

| Mode | When to use | Agent pipeline |
| --- | --- | --- |
| **Development** | Build a new feature or capability end-to-end | lead-developer → software-architect → senior-software-engineer (TDD) → qa-test-engineer → code-auditor → technical-writer |
| **Deep Audit** | Understand the health of an existing project | lead-developer → code-auditor sweep → software-architect (map) → security-audit → qa-test-engineer → code-auditor (prioritized report) |
| **Bug Hunting** | A concrete bug, error, or flaky behavior | lead-developer → qa-test-engineer (reproduce) → senior-software-engineer (isolate/fix) → code-auditor (verify) → qa-test-engineer (regression) |
| **Optimization** | Make something faster / lighter / cheaper | lead-developer → software-architect (reuse-first) → senior-software-engineer (refactor) → qa-test-engineer (benchmark) → code-auditor (no-regression) |
| **Presentation** | Turn sources into a deck or diagrams | lead-developer → technical-writer (outline) → presentation-designer (design) → ui-ux-designer (visual polish) → docs-pptx (generate) |

Full phase-by-phase operating manual for each mode: see
[`references/modes.md`](references/modes.md).

## Mode dispatch table

| Mode | Trigger | Lead steps | Agents dispatched | Exit criteria |
| --- | --- | --- | --- | --- |
| Development | "build/add/implement …", `dev` | clarify scope → plan slices → GATE 1 → drive loop → gates | architect, engineer, qa, auditor, writer | feature works, tests green, audit clean, docs updated |
| Deep Audit | "audit/review project", `audit` | scope inventory → map → sweep → security → tests → report | auditor, architect, security-audit, qa | prioritized findings report with severities |
| Bug Hunting | "error/broken/flaky", `hunt` | reproduce → isolate → hypothesize → fix → regression | qa, engineer, auditor | bug reproduced, fixed, regression test added |
| Optimization | "slow/heavy/optimize", `optimize` | baseline → profile → reuse-first → refactor → benchmark | architect, engineer, qa, auditor | measured improvement, zero regressions |
| Presentation | "deck/slides/present", `present` | collect sources → outline → design → generate → review | writer, presentation-designer, ui-ux, docs-pptx | deck/generated artifact reviewed and exported |

## Workflow

1. **Load memory.** Run the `toolkit-memory` load protocol: read `PROJECT-CONTEXT.md` and
   `.aidt/STATE.md`, the latest `DECISIONS.md` entries, and `AUDIT.md` if the task touches
   audited code. Build a bounded context summary (≤150 words). **If nothing exists, bootstrap
   `.aidt/PROJECT-CONTEXT.md` + `.aidt/STATE.md` on this first task — required, not optional.**
2. **Parse intent.** Interpret the request and any mode alias. If the mode is ambiguous,
   use AskUserQuestion with the five modes and short descriptions.
3. **Clarify.** Restate the goal in one line, then ask 1–3 questions that change the plan.
   Stop and wait for answers — this is a real checkpoint, not a formality.
4. **Plan (GATE 1).** Emit the plan: numbered tasks, the agent for each, artifacts, and
   exit criteria. Wait for explicit approval before any code is written.
5. **Execute.** Dispatch the mode pipeline step by step. One agent = one bounded brief
   (≤150 words). Report at each milestone and pause at any new decision.
6. **Quality gates.** Apply the mandatory gates below before declaring any step done.
7. **Persist (blocking gate).** Run the `toolkit-memory` **MEMORY PERSIST gate** before
   reporting `done`. Write the continuity update (`PROJECT-CONTEXT.md` if first run,
   `STATE.md`, `DECISIONS.md`, `AUDIT.md`, `CHANGELOG-AI.md`, session file). A task is **not**
   done until `.aidt/` exists and `STATE.md` reflects this session.

## Mandatory quality gates

These are not optional and are not skippable for speed:

- **Memory persist before "done" (MEMORY PERSIST gate).** The `toolkit-memory` protocol must
  run before any task is reported complete — bootstrap `.aidt/` on the first task, then keep
  `STATE.md` current and append decisions/changelog. Ending without it is a defect: the next
  session would re-study the whole project and burn tokens. Analysis-only modes may not touch
  project source, but the `.aidt/` ledger is still written (or its read-only fallback).
- **Independent audit after EVERY major change.** The `code-auditor` agent re-reads the
  change from scratch (the auditor is never the implementer — see the Fresh-Eyes rule in
  [`references/agent-matrix.md`](references/agent-matrix.md)). Security-relevant diffs also
  run the `security-audit` skill.
- **Automatic testing after EVERY fix.** The `qa-test-engineer` agent reproduces the issue
  as a failing test, then confirms green after the fix. No fix is "done" without a test.
- **Docs sync.** The `technical-writer` agent updates affected docs when behavior changes;
  one line appended to `CHANGELOG-AI.md`.
- **Presentation path.** Deck work goes through the `presentation-designer` agent and the
  `docs-pptx` skill for the generated artifact.

Cross-cutting procedures (audit loop, auto-test loop, docs loop, checkpointing, handoffs)
are defined in [`references/workflows.md`](references/workflows.md).

## Step-by-step clarification behavior

- Ask at **decision points only** — scope boundaries, conflicting constraints, irreversible
  choices, or when two reasonable interpretations exist.
- Use AskUserQuestion for choice-style decisions; use plain prompts for open questions.
- **Never code before an approved plan.** If the user asks to "just do it", present the
  plan, get a fast yes, then proceed — do not skip GATE 1.
- Keep clarifications to 1–3 questions; batch them instead of drip-feeding.
- Restate the goal before executing so the user can correct course cheaply.

## Output Format

Every mode reports in the same shape:

```markdown
## <Mode>: <task title>
- Mode: <mode>            - Status: <planning | executing | done | blocked>
- Agents used: <list>     - Artifacts: <files / deck / report>

### What changed
<bullets>

### Quality gates
- Independent audit: <result / findings by severity>
- Tests: <command + result>
- Docs: <updated / n/a>
- Memory: <files written + location (.aidt/ or fallback)>

### Next
<bullets with owner agent, or "none">
```

## Memory & Token Protocol

This skill **delegates all persistence to `toolkit-memory`**. At start: load the bounded
summary, never raw source; **bootstrap `.aidt/` on the first task**. At milestones and end:
write the smallest update that preserves continuity. **The end-of-task write is a blocking
gate — no task is `done` until it is written.** Enforced rules:

- Memory persist is mandatory and blocking (see the MEMORY PERSIST gate above).
- Bounded summaries only (see word caps in `toolkit-memory`).
- One agent = one bounded brief (≤150 words); never pass the raw transcript.
- Cheapest tool first (Glob/Grep to locate, targeted Read to inspect).
- Strip secrets before persisting anything.
- Analysis-only runs (e.g. Deep Audit) must not mutate **project source** — the `.aidt/` memory ledger is still written (or its read-only fallback).

## Anti-Patterns

- Writing code before the plan is approved.
- Skipping the independent audit or tests "to save time".
- The auditor reviewing their own implementation (breaks Fresh-Eyes).
- Pasting raw files or the full transcript into agent briefs.
- Dispatching all agents at once instead of the mode pipeline order.
- Guessing the mode silently instead of asking.
- Persisting speculative ideas as decisions or storing raw source "for later".
- **Ending a task without writing `.aidt/` memory** (forces a full re-study next session).
- Treating "analysis-only" as a reason to skip the memory write (only project source is protected).

## Related Skills

- `toolkit-memory` — the `.aidt/` memory protocol called at start and end.
- `security-audit` — security pass in Development, Deep Audit, and security-triggered diffs.
- `docs-pptx` — generated deck/artifact output for the Presentation mode.
- `dev-team` — multi-lens design review (a complement, used inside Development's brainstorm).
- `/aidt`, `/aidt-dev`, `/aidt-audit`, `/aidt-hunt`, `/aidt-optimize`, `/aidt-present` — entry points.
- Agents: `lead-developer`, `senior-software-engineer`, `software-architect`, `code-auditor`,
  `qa-test-engineer`, `ui-ux-designer`, `technical-writer`, `presentation-designer`.
- See [`references/modes.md`](references/modes.md), [`references/workflows.md`](references/workflows.md),
  [`references/agent-matrix.md`](references/agent-matrix.md), [`references/sources.md`](references/sources.md).
