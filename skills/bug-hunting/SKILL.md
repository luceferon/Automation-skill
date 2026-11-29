---
name: bug-hunting
description: Систематически охотится на баги в коде — воспроизводит сбой минимальным примером, изолирует, строит фальсифицируемые гипотезы, инструментирует, находит первопричину через 5 Whys, вносит минимальный фикс, пишет регрессионный тест и верифицирует отсутствие побочек. Опционально работает в стиле security bug-bounty. Используйте при сообщении о баге, нестабильном поведении или «не работает, разберись»; триггеры: «найди баг», «почему падает», «воспроизведи ошибку», «отладить», «root cause», "hunt the bug", "debug this", "reproduce the issue", "root cause analysis", "why is it failing".
metadata:
  origin: community
  adapted-from: elementalsouls/Claude-BugHunter + obra/superpowers (debugging)
  toolkit: global-ai-development-toolkit
---

# Bug Hunting

A disciplined hunt for defects in application code, with an optional bug-bounty posture for
security-relevant bugs. The rule is absolute: **evidence over guessing**. You reproduce,
isolate, hypothesise, instrument, and only then fix — and you keep a per-engagement ledger so
no hypothesis is forgotten and no fix is claimed without proof.

## When to Activate

- The user reports a bug, a crash, a traceback, or "it doesn't work as expected"
- Behaviour is intermittent, order-dependent, or environment-specific
- A test is flaky, a build fails non-deterministically, or output differs by platform
- Mapping a suspected security bug to a reproducible defect (bounty posture)
- The user says "hunt the bug", "debug this", "why is it failing", "find the root cause"

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| You only need a code-quality review | `TRAE-code-review` skill or `code-reviewer` agent |
| The goal is to find vulnerabilities in a system | `security-audit` |
| The bug is a known failing test you just need to make pass | `tdd-workflow` |
| You want to improve runtime performance, not fix a defect | `benchmark` |
| The cause cannot be found statically and you need runtime introspection at scale | `agent-introspection-debugging` |
| It is a one-line typo with an obvious fix | fix it, note it, skip the ceremony |

## Hunting Posture

| Posture | Focus | Extra discipline |
| --- | --- | --- |
| Application | correctness, crashes, data loss | minimal repro + regression test are mandatory |
| Bounty | exploitable security bugs | never exploit systems you do not own; document impact, not a weaponised PoC |

## Workflow

### 1. Reproduce reliably

A bug you cannot reproduce is a rumour. Establish the **minimal reproduction**:

- Reduce to the smallest input, dataset, and code path that still triggers it.
- Capture exact versions, OS, config, env vars, and the observed vs expected output.
- Run it 3–10 times to classify it: deterministic, intermittent, or order-dependent.
- If you cannot reproduce, that **is** the first finding — record it and seek more evidence (logs, traces, user steps).

### 2. Isolate

Shrink the search space before theorising:

- **Bisect** history: `git bisect start`, mark a good and a bad commit, let it converge.
- **Bisect the input**: delete half the data/payload; if the bug persists, keep shrinking.
- **Bisect the path**: comment out subsystems, disable features, stub collaborators.
- **Add temporary logging** at boundaries to see the actual values crossing them.

### 3. Form falsifiable hypotheses

Write each hypothesis so it can be proven **wrong**. "Caching returns stale data" is testable;
"something is racy" is not. For each, state: the mechanism, the prediction, and the test that
would falsify it. Keep them in the ledger.

### 4. Instrument to confirm or deny

- Add targeted logging, counters, assertions, or breakpoints at the suspect boundary.
- Change **one variable at a time**. Two simultaneous changes prove nothing.
- Follow the data: log the value at entry, at the sink, and at the exit of the suspect function.
- Delete temporary instrumentation once the hypothesis is settled.

### 5. Identify the root cause (5 Whys)

Ask "why" until you reach the true cause, not the symptom:

```text
Symptom: orders sometimes double-charge.
Why 1? The charge endpoint runs twice.        Why 2? The client retried on timeout.
Why 3? The first call was slow (>client timeout).  Why 4? A lock waits on an unindexed query.
Why 5? The order_id column has no unique index.
Root cause: no idempotency key + no unique constraint on order_id.
```

Fix the **root**, or explicitly and deliberately stop at a defensible layer.

### 6. Minimal fix

- Change the least code that removes the cause. No drive-by refactors in the same change.
- Make the fix idempotent and guard the failure mode at its source.
- Prefer a defensive invariant (constraint, type, validation) over a call-site patch when the cause is structural.

### 7. Regression test

Write a test that **fails on the old code** and passes on the new. It encodes the mechanism,
not just the symptom, so the bug cannot silently return. Name it after the defect.

### 8. Verify no side effects

- Run the affected test suite plus neighbours that touch the changed module.
- Re-run the original reproduction and confirm it is gone.
- Check the fix under the flaky conditions you found (ordering, timing, platform).

### 9. Document

Record the ledger entry, the root cause, the fix, and the guard. Hand the durable parts to
`toolkit-memory`.

## Hunting Checklist

Systematically probe each known bug class against the suspect path:

- [ ] **null / undefined** — missing value, optional chaining, empty response
- [ ] **off-by-one** — `<` vs `<=`, loop bounds, slice indices, pagination
- [ ] **race conditions** — shared mutable state, concurrent writes, double-submit
- [ ] **state mutation** — in-place mutation of shared/imported objects, aliased references
- [ ] **error swallowing** — empty `catch`, ignored promise rejection, `except: pass`
- [ ] **boundary / empty input** — zero rows, empty string, max int, huge payload
- [ ] **encoding** — UTF-8 vs latin-1, URL encoding, JSON escapes, BOM
- [ ] **timezone / locale** — UTC vs local, DST, date parsing, number formatting
- [ ] **concurrency** — deadlocks, missing locks, unbounded parallelism
- [ ] **resource leaks** — unclosed files/sockets/handles, listeners never removed

## Per-Engagement Ledger

Persist a ledger so the hunt is resumable and auditable. Write to `.aidt/bug-hunt/<slug>.md`:

| Column | Meaning |
| --- | --- |
| ID | `BUG-001`, `HYP-001` (hypothesis), `GB-001` (guess, unconfirmed) |
| Status | `hypothesis` → `confirmed` → `fixed` → `verified` → `rejected` |
| Statement | the falsifiable claim |
| Evidence | the log/run/output that settled it |
| Location | `file:line` |

Never a row without evidence for its current status. "It works now" is not `verified`.

## Output Format

```markdown
## Bug Hunt — <short title>

Reproduction: <minimal steps + input + versions>   Classification: deterministic | intermittent | order-dependent

| ID | Status | Statement | Evidence | Location |
| --- | --- | --- | --- | --- |
| HYP-001 | confirmed | stale cache returned | log run #4 | cache.ts:31 |
| BUG-001 | fixed | double charge | repro passes | orders.ts:88 |

### Root cause (5 Whys)
<chain → root cause>

### Fix
<minimal diff description — not a drive-by refactor>

### Regression test
<name + what it asserts>

### Side-effect verification
<suites run, reproduction re-run, conditions checked>

### Open questions
<or "none">
```

## Memory & Token Protocol

Follows `toolkit-memory`. At start read `.aidt/STATE.md` for the active task and
`.aidt/PROJECT-CONTEXT.md` for stack. Keep the hunt ledger at `.aidt/bug-hunt/<slug>.md` and
update it as hypotheses move between statuses. When the hunt ends, write the durable outcome —
root cause + fix + guard — as one `DECISIONS.md` line and refresh `STATE.md`. Read source with
targeted `Read` (offset/limit) rather than whole files; log conclusions, not raw traces. Never
persist secrets appearing in logs. Keep every note ≤150 words; all storage behaviour defers to
`toolkit-memory`.

## Anti-Patterns

- "Trying things" until it works, then declaring success with no root cause.
- Changing several things at once so nothing is conclusively proven.
- Fixing the symptom and shipping without a regression test.
- Deleting or weakening a failing test to make the suite green.
- Leaving temporary logging/debug code in the final fix.
- Treating an intermittent bug as deterministic (or vice versa) without repeating the repro.
- Weaponising a security bug outside the user's authorised scope.
- Marking `verified` from a single passing run instead of the flaky conditions you found.

## Related Skills

- `security-audit` — find vulnerabilities; hand confirmed ones here to root-cause and fix.
- `codebase-graph` — trace the call path around the suspect symbol cheaply.
- `tdd-workflow` — turn the repro into a red test before the fix.
- `test-collaboration` — run the affected suite and prove no side effects.
- `toolkit-memory` — the `.aidt/` protocol this skill defers to.
