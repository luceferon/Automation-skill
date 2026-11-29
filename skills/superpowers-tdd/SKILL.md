---
name: superpowers-tdd
description: Обеспечивает строгую разработку через тесты по циклу RED-GREEN-REFACTOR — сначала один падающий тест, затем минимальный код до зелёного, затем рефакторинг. Используйте при реализации любой функции или багфикса, когда нужна защита от регрессий и чистый код. Триггеры: «напиши тесты», «сделай по TDD», «сначала тест», «test-first», "write a failing test", "red green refactor", "TDD this", "add tests".
metadata:
  origin: community
  adapted-from: obra/superpowers, addyosmani/agent-skills
  toolkit: global-ai-development-toolkit
---

# Superpowers TDD

Enforce Test-Driven Development as a discipline, not a suggestion.
**No production code is written without a failing test that demands it.** The loop is
RED → GREEN → REFACTOR, repeated in small increments, committing at every green.

Core rules, in priority order:

1. No production code without a failing test.
2. One behavior per test; one failing test at a time.
3. Minimum code to pass — nothing speculative.
4. Refactor only while green.
5. Commit at every green checkpoint.
6. Test names read as sentences about behavior, not implementation.
7. Coverage is a floor (80%+), never a target to game.

## When to Activate

- Implementing a new feature, function, endpoint, or component.
- Fixing a bug (write a failing test that reproduces it first).
- Refactoring code that has test coverage.
- The user says "TDD", "test-first", "write tests", or "make it work and prove it".
- The `spec-driven-development` lifecycle reaches its `/build` and `/test` stages.

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| Exploring/prototyping a throwaway spike | time-boxed spike, then rewrite TDD |
| No test runner exists yet in the project | set up the runner first (this skill, Phase 0) |
| Pure documentation or config change | direct edit + manual verification |
| Legacy code with zero tests and no seams | start with **characterization tests** (see below) |
| Performance micro-tuning where a benchmark is the test | `benchmark` |
| Design still unsettled | `superpowers-brainstorm` first |

## Workflow

### Phase 0 — Confirm the harness

Before writing any test, confirm the runner exists and how to invoke it:

- Node: `npm test`, `npx jest`, `npx vitest run` (watch: `npm test -- --watch`)
- Python: `pytest -q` (watch: `pytest-watch` or `pytest -f`)
- Go: `go test ./...` (watch: `go test ./... -run TestX`)
- Rust: `cargo test`
- Java: `mvn test` / `gradle test`

If there is no runner, add the minimal one and wire an `npm test` / `make test` script.
Record the exact command in `.aidt/STATE.md` so later turns reuse it.

### Phase 1 — RED: write ONE failing test

- Write a single test for the smallest next behavior. One test, one assertion of intent.
- Name it as a sentence: `returns_401_when_token_missing`, `calculates_total_with_tax`.
- Run it. **Confirm it fails, and fails for the right reason** (assertion failure or
  missing symbol — not a syntax error, import error, or typo).
- A test that passes immediately means the behavior already exists — pick a smaller gap
  or delete the test and restate what is actually missing.

### Phase 2 — GREEN: minimum code to pass

- Write the **least** production code that makes the one test pass. No extra features.
- Resist adding "what we'll need later". YAGNI now; the next test will pull it in.
- Run the full suite, not only the new test, to catch regressions.
- When green: `git add` + commit (`feat: <behavior>` / `fix: <bug>`). **Commit at every green.**

### Phase 3 — REFACTOR: improve with tests green

- Remove duplication, clarify names, extract functions — with tests passing throughout.
- Never refactor while red. If a refactor turns the suite red, revert it, not the test.
- Re-run the suite; keep it green. Commit the refactor separately (`refactor: ...`).

### Phase 4 — Repeat until done

Each loop is small: one behavior → one test → one implementation → one refactor.
Stop when all acceptance criteria from the spec have a passing test.

### Phase 5 — Verify coverage and gate

- Target **80%+ line coverage** on changed modules; 100% on critical paths (auth, money, data loss).
- Coverage is a floor, not a goal — untested branches in critical code are blocking.
- Run the independent audit gate (`code-auditor` agent) before shipping.

### Handling legacy code (no seams, no tests)

1. Write **characterization tests** that pin down the *current* behavior — even if buggy.
   These are your safety net, not an endorsement of the behavior.
2. Once behavior is pinned, write a failing test for the *desired* behavior.
3. Make the smallest change to turn it green, refactoring toward seams as you go.

## Command Reference

```bash
# Watch mode (tightest feedback loop)
npm test -- --watch
pytest -f -q
go test ./... -count=1

# Single test
npx jest path/to/file.test.ts -t "returns 401"
pytest path/to/test_file.py::test_name
go test ./pkg -run TestLogin

# Coverage
npx vitest run --coverage
pytest --cov=src --cov-report=term-missing
go test ./... -cover
```

## Output Format

```markdown
## TDD Cycle: <behavior>

### RED
- Test: `<test name>` — added, run, fails with: `<exact failure message>`

### GREEN
- Code: `<file>:<lines>` — minimal change made
- Suite: <N passing / 0 failing> — commit `<hash>` `<message>`

### REFACTOR
- Change: `<what was cleaned up>`
- Suite: still green — commit `<hash>` `<message>`

### Status
Iterations: <n> | Coverage: <x>% | Audit gate: pending | passed
```

## Memory & Token Protocol

Defers to the `toolkit-memory` protocol:

- **On start:** run the load protocol; read `.aidt/STATE.md` for the exact test command and
  `.aidt/DECISIONS.md` for prior design choices. Use a ≤150-word bounded summary.
- **Per green commit / milestone:** update `.aidt/STATE.md` (Done / Next with owner agent).
- **Coverage or test-strategy decision:** append one entry to `.aidt/DECISIONS.md`.
- Store the conclusion (what passes, what is next), never the raw test output logs.
- Never persist credentials or tokens. See skill `toolkit-memory` for the full contract.

## Anti-Patterns

- Writing production code before a failing test exists.
- Writing many tests at once instead of one behavior at a time.
- A test that passes on first run (it tested nothing new).
- Asserting on mocks instead of observable behavior.
- Refactoring while red; "fixing" the test to match broken code.
- Chasing 100% coverage in trivial getters while critical branches stay untested.
- Committing only at the end — losing the safety of green checkpoints.

## Related Skills

- `superpowers-brainstorm` — approve the design before writing the first test.
- `spec-driven-development` — supplies acceptance criteria that become tests.
- `superpowers-code-review` — review the diff the TDD loop produced.
- `test-collaboration` — pairing patterns around the RED-GREEN-REFACTOR loop.
- `toolkit-memory` — the shared memory and token-economy protocol.
