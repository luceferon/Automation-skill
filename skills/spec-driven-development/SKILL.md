---
name: spec-driven-development
description: Ведёт работу через формальный жизненный цикл /spec → /plan → /build → /test → /review → /ship, где каждая стадия даёт артефакт, критерии входа/выхода и явную передачу следующему агенту. Используйте при реализации значимой функции или проекта, когда нужна дисциплина «нет кода без утверждённого плана». Триггеры: «напиши спецификацию», «составь план», «ведём по стадиям», "write a spec", "make a plan", "spec-driven", "build this properly".
metadata:
  origin: community
  adapted-from: addyosmani/agent-skills
  toolkit: global-ai-development-toolkit
---

# Spec-Driven Development

A six-stage lifecycle that forces explicit artifacts and gates between idea and ship.
Each stage produces exactly one artifact, has entry and exit criteria, and hands off to a
named agent. **No build starts before an approved plan. No ship before review and tests are green.**

## When to Activate

- A feature or project is non-trivial (multi-file, multi-day, or multi-person).
- The user says "spec", "plan", "build this properly", or names any `/spec`, `/plan`, `/build`,
  `/test`, `/review`, `/ship` stage.
- You are entering the `/aidt` orchestrator which drives this lifecycle end to end.
- A design was just approved via `superpowers-brainstorm`.

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| One-line fix or typo | edit directly |
| Design not yet approved | `superpowers-brainstorm` first |
| Exploratory spike / throwaway | time-boxed spike, then re-enter at `/spec` |
| Pure investigation with no deliverable | `research-ops` |
| Review-only request on an existing diff | `superpowers-code-review` |

## Lifecycle Overview

| Stage | Artifact | Owner agent | Exit gate |
| --- | --- | --- | --- |
| `/spec` | Spec doc | `technical-writer` | Problem, users, requirements, non-goals, acceptance criteria agreed |
| `/plan` | Implementation plan | `lead-developer` | Tasks sized, ordered, dependencies known; **user approves** |
| `/build` | Working code + tests | `senior-software-engineer` | RED-GREEN-REFACTOR followed; unit tests green |
| `/test` | Test report | `qa-test-engineer` | Acceptance criteria verified; coverage target met |
| `/review` | Review + audit findings | `code-auditor` | No Blocker/Major; audit gate passes |
| `/ship` | Release + notes | `technical-writer` | All gates green; changelog written |

## Workflow

### Stage 1 — `/spec`

**Entry:** an approved design or a clear user request.
**Do:** write the spec from the template below. Separate requirements from non-goals.
Make acceptance criteria observable and testable.
**Exit:** every acceptance criterion is something a test could assert. Get user sign-off.
**Handoff:** to `/plan` (owner: `lead-developer`).

### Stage 2 — `/plan`

**Entry:** an approved spec.
**Do:** decompose into ordered tasks. For each: files touched, approach, estimate, dependencies,
definition of done. Flag risks and unknowns. Read the codebase first — do not plan from memory.
**Exit:** the user **explicitly approves** the plan. No approval → no build.
**Handoff:** to `/build` (owner: `senior-software-engineer`).

### Stage 3 — `/build`

**Entry:** an approved plan.
**Do:** implement task-by-task following `superpowers-tdd` (RED-GREEN-REFACTOR). Commit at
every green. Keep the diff scoped to the plan.
**Exit:** all unit tests green; plan tasks marked done.
**Handoff:** to `/test` (owner: `qa-test-engineer`).

### Stage 4 — `/test`

**Entry:** built code with green unit tests.
**Do:** verify each acceptance criterion from the spec. Add integration/e2e tests where the
criteria are cross-cutting. Record evidence (commands + results).
**Exit:** every acceptance criterion maps to a passing test; coverage target (80%+) met.
Any failure returns the flow to `/build`, not forward.
**Handoff:** to `/review` (owner: `code-auditor`).

### Stage 5 — `/review`

**Entry:** tests green.
**Do:** run `superpowers-code-review` across the five axes. Then run the **independent-audit
gate** — a `code-auditor` distinct from the author.
**Exit:** no open Blocker or Major findings; audit gate passes.
**Handoff:** to `/ship` (owner: `technical-writer`).

### Stage 6 — `/ship`

**Entry:** all prior gates green.
**Do:** write release notes / changelog, update docs, tag/merge per project convention.
**Exit:** change is user-visible and documented; state is captured for the next session.
**Handoff:** back to the user; optionally `/aidt` begins the next spec.

### Gates (non-negotiable)

- ⛔ **No `/build` before an approved `/plan`.**
- ⛔ **No `/ship` before `/test` and `/review` are green.**
- ⛔ **No skipping the independent-audit gate** — the author never audits their own change.

## Spec Template

```markdown
# Spec: <title>

## Problem
<what hurts and for whom>

## Users
<primary and secondary users, and what they need>

## Requirements
- R1: <observable, testable requirement>
- R2: ...
- R3: ...

## Non-Goals
- <explicitly out of scope>
- <will not be built in this iteration>

## Acceptance Criteria
- [ ] AC1: Given <context>, when <action>, then <observable result>
- [ ] AC2: ...

## Constraints & Assumptions
<stack, platform, deadline, dependencies, unknowns>
```

## Plan Template

```markdown
# Plan: <title>   (spec: <link>)

## Approach
<2–4 sentences: how the spec will be satisfied>

## Tasks
| # | Task | Files | Depends on | DoD | Est |
| --- | --- | --- | --- | --- | --- |
| 1 | ... | ... | — | ... | ... |
| 2 | ... | ... | 1 | ... | ... |

## Risks & Unknowns
- <risk> → <mitigation>

## Rollout
<migration steps, feature flag, rollback>

## Approval
Status: Draft | Approved on <date> by <user>
```

## Output Format

```markdown
## Lifecycle: <title>
| Stage | Artifact | Owner | Status |
| --- | --- | --- | --- |
| /spec | spec.md | technical-writer | ✅ |
| /plan | plan.md | lead-developer | ✅ approved |
| /build | code + tests | senior-software-engineer | ✅ |
| /test | test report | qa-test-engineer | ✅ |
| /review | findings | code-auditor | ✅ gate passed |
| /ship | release notes | technical-writer | ✅ |

Next: <stage or "done">
```

## Memory & Token Protocol

Defers to the `toolkit-memory` protocol:

- **On start:** run the load protocol; read `.aidt/PROJECT-CONTEXT.md`, `STATE.md`, and recent
  `DECISIONS.md`. Build a ≤150-word bounded brief. Never re-read unchanged files.
- **Per stage transition:** update `.aidt/STATE.md` (current stage, Done, Next with owner agent).
- **On significant decision / approval:** append one entry to `.aidt/DECISIONS.md` (≤80 words).
- **Spec and plan artifacts:** store in the repo (`.aidt/` or `docs/specs/`), link — never duplicate.
- Dispatch each stage's agent a bounded ≤150-word brief, not the raw transcript.
- See skill `toolkit-memory` for the full contract — this skill defers to it.

## Anti-Patterns

- Starting `/build` because "the plan is obvious" — approval is mandatory.
- Writing acceptance criteria that no test could check ("must be fast").
- Planning from memory without reading the codebase.
- Treating `/test` as a formality that always passes.
- The author self-approving the `/review` gate.
- Shipping with open Major findings "to fix later".
- Letting a stage's artifact drift out of sync with the next stage's assumptions.

## Related Skills

- `superpowers-brainstorm` — produces the design that `/spec` formalizes.
- `superpowers-tdd` — governs the `/build` stage's test discipline.
- `superpowers-code-review` — governs the `/review` stage's five-axis review and gate.
- `grill-me` — stress-tests the spec or plan before approval.
- `toolkit-memory` — the shared memory and token-economy protocol.
