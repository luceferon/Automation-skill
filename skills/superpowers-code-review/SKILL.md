---
name: superpowers-code-review
description: Помогает и запрашивать, и проводить качественное код-ревью по пяти осям — корректность, читаемость, архитектура, безопасность, производительность — с таксономией серьёзности и чётким вердиктом approve/block. Используйте перед слиянием изменений или когда нужно оценить чужой diff. Триггеры: «сделай ревью», «проверь код», «проверь мой MR», "review this", "code review", "check my diff", "is this ready to merge".
metadata:
  origin: community
  adapted-from: obra/superpowers, addyosmani/code-review-and-quality
  toolkit: global-ai-development-toolkit
---

# Superpowers Code Review

A single skill for both sides of review: **requesting** one and **performing** one.
It works from a diff, not a description. Read the tests first, then the code, then judge it
across five axes and return a clear verdict.

## When to Activate

- The user asks for a review of a branch, MR/PR, commit, or working diff.
- The `spec-driven-development` lifecycle reaches its `/review` stage.
- `superpowers-tdd` finished a feature and the change is ready for the audit gate.
- You are about to merge and want the independent-audit gate (`code-auditor` agent) run.

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| Security-only audit of a larger system | `security-review` |
| Reviewing an agent/LLM stack for behavioral regressions | `agent-architecture-audit` |
| Just formatting/lint fixes | run the formatter/linter |
| Design review before any code exists | `superpowers-brainstorm` |
| Performance measurement with numbers | `benchmark` |
| The diff is a dependency bump with no logic | automated dependency review |

## Workflow

### Phase 1 — Prepare a review request (author side)

A reviewer cannot work from "I changed some stuff". Provide:

- **What changed** — a one-paragraph summary and a list of touched files/modules.
- **Why** — the problem or requirement it satisfies (link the spec/issue).
- **How to verify** — exact commands: `npm test`, the manual steps, the expected result.
- **Risk & blast radius** — what could break, what is intentionally unchanged.
- **Size check** — if the diff is >400 changed lines, split it or mark the safe parts.

```text
Review request: <title>
Closes: <issue/spec link>
What: <summary>
Files: <list>
Verify: <commands + expected output>
Risk: <bullets>
Not in this change: <bullets>
```

### Phase 2 — Read the change in the right order (reviewer side)

1. Read **the tests first** — they state the intended behavior. Do they actually assert it?
2. Read the **production diff** top-to-bottom, then re-read suspicious hunks with context.
3. Read the **spec/issue** — does the code satisfy the requirement, no more, no less?
4. Check **edge cases**: empty, null, zero, max, duplicate, concurrent, retry, unicode, timezone.
5. Check **error handling**: failures surfaced, not swallowed; no bare `catch {}`.
6. Check **naming**: does each name reveal intent? Any misleading names?
7. Check **duplication**: is there a third copy of the same logic?
8. Check **scope creep**: unrelated changes smuggled into the diff.

### Phase 3 — Judge across five axes

| Axis | Questions |
| --- | --- |
| **Correctness** | Does it do what it claims? Tests meaningful? Edge cases handled? |
| **Readability** | Can a new teammate understand it in one pass? Consistent style? |
| **Architecture** | Right layer? Coupling? Does it fit existing patterns or fork them? |
| **Security** | Input validated? Secrets safe? Authz checked? Injection/SSRF/deserialization? |
| **Performance** | N+1 queries? Unbounded loops/allocations? Hot-path regressions? |

Every finding must cite `file:line` and explain the *impact*, not just the rule.

### Phase 4 — Classify severity

| Severity | Meaning | Action |
| --- | --- | --- |
| **Blocker** | Bug, security hole, data loss, broken build/tests | must fix before merge |
| **Major** | Wrong behavior in an edge case, likely bug, unsafe pattern | fix before merge |
| **Minor** | Readability, small duplication, naming | fix or file a follow-up |
| **Nit** | Style preference, optional polish | author's choice |
| **Praise** | Something done well | say it — reviews are two-way |

### Phase 5 — Phrase constructively

- Criticize the code, never the author. "This function hides the error" not "you hid the error".
- Explain **why** and suggest a concrete alternative, or ask a genuine question.
- Separate **blockers** from **preferences** so the author knows what is mandatory.
- If you are unsure whether something is a bug, say so and ask.

### Phase 6 — Verdict and gate

End with an explicit verdict and a checklist:

```text
[ ] Tests pass locally and in CI
[ ] No Blocker or Major findings open
[ ] Independent audit gate (`code-auditor` agent) passed
[ ] Verification steps from the request reproduced
[ ] Spec/acceptance criteria satisfied
Verdict: APPROVE | REQUEST CHANGES | BLOCK
```

`BLOCK` is reserved for blockers. Never approve on "looks fine" without reading the tests.

### Phase 7 — Integrate with the `/aidt` flow

- The `/aidt` orchestrator runs this skill at the review stage of every mode.
- Passing the review is the precondition for the **independent-audit gate**: hand the diff
  to the `code-auditor` agent, which must be a *different* reviewer than the author.
- Only after both pass does the pipeline advance to `/ship`.

## Output Format

```markdown
## Review: <title>  (<base>..<head>)

### Summary
<2–3 sentences: what this change does and overall assessment>

### Findings
#### Blockers
- `path:line` — <problem>. Impact: <...>. Fix: <suggestion>.
#### Major
- ...
#### Minor / Nits
- ...

### Axes
- Correctness: <ok / concern>
- Readability: <ok / concern>
- Architecture: <ok / concern>
- Security: <ok / concern>
- Performance: <ok / concern>

### Verdict
APPROVE | REQUEST CHANGES | BLOCK
```

## Memory & Token Protocol

Defers to the `toolkit-memory` protocol:

- **On start:** run the load protocol; read `.aidt/STATE.md` and `.aidt/DECISIONS.md` so you
  understand prior choices before judging them. Use a ≤150-word bounded summary.
- **After the review:** overwrite `.aidt/AUDIT.md` with findings (severity + status), and
  update `.aidt/STATE.md` (Done / Next with owner agent).
- **Structural decision reached in review:** append to `.aidt/DECISIONS.md` (≤80 words).
- Pass the `code-auditor` subagent a bounded ≤150-word brief, never the raw diff or transcript.
- See skill `toolkit-memory` for the full contract — this skill defers to it.

## Anti-Patterns

- Reviewing the description instead of the actual diff.
- Reading code before tests — you lose the statement of intent.
- Bikeshedding nits while a Blocker sits unmentioned.
- Approving without reproducing the verification steps.
- Turning "Minor" preferences into hard blockers.
- Nitpicking the author's style while ignoring a security hole.
- The author reviewing their own change as the "independent" audit gate.

## Related Skills

- `superpowers-brainstorm` — the design the change should satisfy.
- `superpowers-tdd` — produces the green suite the review verifies.
- `spec-driven-development` — places review between build/test and ship.
- `security-review` — the deep-dive when a Security finding needs escalation.
- `toolkit-memory` — the shared memory and token-economy protocol.
