---
name: superpowers-brainstorm
description: Проводит коллаборативный брейншторм, который превращает смутную идею в утверждённый дизайн-документ ДО написания кода, задавая ровно один вопрос за ход. Используйте при старте новой функции или проекта, когда требования неясны и нужно согласовать подход. Триггеры: «давай обсудим идею», «помоги продумать фичу», «с чего начать», «спроектируем решение», "brainstorm this", "let's design it", "explore the idea", "think through this with me".
metadata:
  origin: community
  adapted-from: obra/superpowers
  toolkit: global-ai-development-toolkit
---

# Superpowers Brainstorm

Turn a vague idea into an explicitly approved design **before** any code is written.
This skill is a conversation protocol: it asks, listens, offers alternatives, and converges on a
short written design the user signs off on. It is the front door of the toolkit — nothing is
built until a design exists and the user has said yes.

## When to Activate

- The user starts something new: "I want to build…", "let's add…", "help me think about…".
- Requirements are fuzzy, contradictory, or exist only as a feeling.
- The scope is non-trivial (more than a one-line change) and the approach is not obvious.
- The user explicitly says "brainstorm", "discuss first", "design before we code", or "walk me through it".

Do **not** wait to be told the exact solution. Your job is to *draw it out*, not to guess it.

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| The approach is already decided and approved | `spec-driven-development` (`/spec`) |
| The idea exists but the plan is weak | `grill-me` to stress-test, then this skill |
| Bug is reproducible and the fix is clear | `superpowers-tdd` directly |
| The user wants research, not a build | `research-ops` / web search |
| The user asks for immediate code with no discussion | ask once if they want to skip design, then honor their choice |
| It is a pure code review request | `superpowers-code-review` |

## Workflow

### Phase 1 — Ground the idea (1 question)

Restate what you understood in 1–2 sentences and ask the **single most important** question.
Candidates, in priority order:

1. Who is the user and what problem does this solve?
2. What does "done" look like in observable terms?
3. What is explicitly out of scope?
4. What constraints exist (stack, deadline, platform, existing code)?

**THE ONE-QUESTION-PER-TURN RULE:** ask exactly one question, then stop and wait.
Never bundle questions into a list. Never produce a questionnaire. A wall of questions
makes the user skim and answer poorly. One question → one answer → adapt → next question.

### Phase 2 — Explore the problem space (loop)

Repeat until the picture is stable:

- Ask the next question *chosen in light of the previous answer*.
- Reflect back what you heard in your own words to confirm ("so the pain is X, not Y — right?").
- Surface unstated assumptions and constraints as you find them.
- Stop exploring when new questions start repeating answers you already have.

Keep the exchange tight. Aim for 5–8 exchanges, not 30. If you are unsure, ask the user:
"anything important I haven't asked about?"

### Phase 3 — Propose 2–3 alternative approaches

Never present one path as the only option. Offer 2–3 approaches, each with a one-line
description and explicit tradeoffs (effort, risk, complexity, time-to-value, reversibility).

```text
Option A — <name>
  What:    <one sentence>
  Cost:    <effort / risk>
  Best if: <condition>

Option B — <name>
  What:    <one sentence>
  Cost:    <effort / risk>
  Best if: <condition>

Option C — <name>  (optional)
  ...
```

State your recommendation and **why**, but let the user choose. Do not average two options
into a mushy middle — name the real tradeoff.

### Phase 4 — Converge on a short design

Once an approach is chosen, write a **one-page design** (see Output Format). Include the
chosen approach, the rejected ones with reasons, and open questions. Keep it readable in
under two minutes.

### Phase 5 — Get explicit approval

Quote the design back and ask plainly: *"Approve this design so I can move to the spec/plan?"*
Approval must be **explicit** ("yes", "go", "approved"). Silently proceeding is a violation.
If the user says no, return to Phase 3 with the new information — do not defend the old design.

### Phase 6 — Persist and hand off

- Write the design to `.aidt/` (see Memory & Token Protocol).
- If the user asks, copy it to `docs/design/<slug>.md`.
- Hand off to `spec-driven-development` (`/spec`) to formalize requirements,
  or to `grill-me` if the user wants the design stress-tested first.

## Output Format

```markdown
# Design: <title>

## Problem
<2–3 sentences: the real problem, from the user's perspective>

## Users
<who this is for and what they need>

## Chosen Approach
<theory of the solution in ≤5 sentences>

## Alternatives Considered
| Option | Summary | Why rejected |
| --- | --- | --- |
| A | ... | ... |
| B | ... | ... |

## Scope
- In:  <bullets>
- Out: <bullets>

## Constraints
<stack, platform, deadline, compatibility>

## Open Questions
- <bullets, or "none">

## Status
Draft | Approved on <date> | Awaiting user decision
```

## Memory & Token Protocol

Follows the `toolkit-memory` protocol; this skill only adds design-specific writes:

- **On start:** run the load protocol — read `.aidt/PROJECT-CONTEXT.md` and `.aidt/STATE.md`
  first so the brainstorm does not re-ask known facts. Use a ≤150-word bounded summary.
- **On approval:** write the design to `.aidt/DECISIONS.md` as one entry (date, decision,
  chosen approach, rejected alternatives, ≤80 words) and update `.aidt/STATE.md`.
- **Never** paste the full chat transcript; store conclusions only. Strip secrets.
- If the repo is read-only, fall back to `<userHome>/.trae/memory/<project-slug>/`.
- See skill `toolkit-memory` for the full contract — this skill defers to it.

## Anti-Patterns

- Asking a list of questions instead of one per turn (the cardinal sin of this skill).
- Jumping to implementation "to save time" — that is exactly what this skill prevents.
- Presenting a single approach as inevitable, hiding the tradeoffs.
- Treating your own restated understanding as approved without an explicit "yes".
- Writing the design doc before the user has chosen an approach.
- Interrogating so long the user loses interest — converge, do not exhaust.

## Related Skills

- `spec-driven-development` — turns an approved design into a spec, plan, and build.
- `grill-me` — adversarial interrogation when a design seems too comfortable.
- `superpowers-tdd` — how to implement the approved design test-first.
- `superpowers-code-review` — reviewing the implementation once built.
- `toolkit-memory` — the shared memory and token-economy protocol.
