---
name: reuse-first
description: Перед написанием любого нового кода проверяет, можно ли переиспользовать уже существующую функцию, компонент, утилиту, стандартную библиотеку, установленную зависимость или встроенный механизм фреймворка, и не даёт плодить дубликаты логики. Используйте при добавлении новой функции, модуля или утилиты и в ревью, чтобы не изобретать то, что уже есть; триггеры: «переиспользуй существующее», «не дублируй код», «есть ли уже такая функция», «проверь перед написанием», «DRY», "reuse first", "don't duplicate", "already exists", "check before writing", "duplication".
metadata:
  origin: community
  adapted-from: DietrichGebert/ponytail ("lazy senior dev")
  toolkit: global-ai-development-toolkit
---

# Reuse First

The laziest senior developer writes the least code. Before adding a single line, prove that
no existing function, component, utility, standard-library call, installed dependency, or
framework built-in already does the job. Code you don't write is code you don't maintain,
test, secure, or migrate.

## When to Activate

- The user asks to add a new function, class, component, hook, helper, or module
- The user asks for "a utility that…", "a wrapper for…", or "a small script to…"
- You are about to create a new file that implements logic adjacent to existing code
- You are reviewing a diff and suspect it re-implements something the repo already has
- The user says "reuse first", "don't duplicate", "is there already one of these", "DRY this up"

Run this skill **before** the first line of new code is written, not as a post-hoc cleanup.

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| The existing code is known to be wrong and needs a fix | `bug-hunting` |
| The goal is to remove duplication across an entire module | `/refactor` or `hexagonal-architecture` |
| The user explicitly wants a throwaway spike/prototype | skip this skill, note the spike in `.aidt/` |
| The task is a security audit, not code creation | `security-audit` |
| You need to map who-calls-what across the repo | `codebase-graph` |
| The "duplicate" is an intentional bounded copy for isolation | record the justification, do not merge |

## Intensity Levels

| Level | Name | Behaviour |
| --- | --- | --- |
| `lite` | Suggest | Search and surface reuse candidates; never block. Default for exploration. |
| `full` | Enforce | Require a recorded reuse decision for every new symbol; flag any duplication at review. Default for implementation. |
| `ultra` | Block | Refuse to write new code that duplicates existing capability. The agent must reuse the existing symbol or record an explicit, approved exception. |

Pick the level from the user's phrasing. "Suggest", "look for", "see if" → `lite`.
"Add", "implement", "create" → `full`. "Never duplicate", "reuse or fail", CI gate → `ultra`.

## Workflow

### 1. Capture the intent in one line

Write the capability you are about to build as a single sentence in capability terms,
not implementation terms: "hash a password safely", not "write a bcrypt helper".
This sentence is the query for every search below.

### 2. Search the codebase (mandatory)

- **Grep by concept, not just name.** Use several candidate names and the intent sentence:
  `Grep` for `hashPassword|bcrypt|password.*hash|scrypt|argon`, then for the verb alone.
- **Glob by likely shape.** `Glob **/*{util,helper,lib,common}*.{ts,js,py,go}`.
- **Search exports and barrels.** `Grep "export .*function"` / `Grep "def .*("` in `lib/`, `utils/`, `common/`, `shared/`.
- **Search tests.** Existing tests name existing behaviour: `Grep "describe\(.*password"` or `Grep "it\(.*hash"`.
- Record every candidate: `path:line`, its signature, and why it does or does not fit.

### 3. Check the standard library

List language-native options before any third-party code. Examples: `crypto` (Node),
`hashlib`/`secrets` (Python), `crypto/*` (Go), `Collections`/`streams` (Java). Prefer stdlib
over a dependency; prefer an existing dependency over a new one.

### 4. Check installed dependencies

Read the manifest — never assume a package is absent:

```text
Read package.json        # JS/TS  → dependencies + devDependencies
Read pyproject.toml      # Python → [project.dependencies] / requirements.txt
Read go.mod              # Go     → require block
Read Cargo.toml          # Rust   → [dependencies]
Read pom.xml             # Java   → <dependencies>
```

If the capability is plausibly covered, `Grep node_modules/<pkg>` or read the package's
exported types. A dependency you already ship is "free"; a new one is a liability.

### 5. Check the framework's built-ins

Frameworks bundle capabilities that are commonly re-implemented by hand: routing, form
handling, validation, caching, retries, pagination, auth guards, date formatting, i18n.
Look up the framework's own primitives **before** reaching for a hand-rolled version.

### 6. Detect duplication

For each candidate found, compare on **behaviour**, not on text:

- Same inputs → same outputs → same side effects? → true duplicate.
- Overlap in ≥70% of behaviour with a superset signature? → extend the existing one.
- Only superficially similar? → note it and proceed.

Prefer extending an existing symbol over adding a parallel one. A near-duplicate that you
"tweak" is how libraries rot.

### 7. Decide and record

Emit exactly one decision per new symbol: `REUSE`, `EXTEND`, or `NEW`.
`NEW` is allowed only when you can cite the search evidence that nothing fits. Under
`ultra`, a `NEW` that overlaps an existing symbol is a hard stop until the user approves.

## Output Format

```markdown
## Reuse Decision Report

Capability: <one-line intent>
Intensity: lite | full | ultra

| # | Candidate | Location | Verdict | Rationale |
| --- | --- | --- | --- | --- |
| 1 | hashPassword() | src/auth/crypto.ts:14 | REUSE | exact match, exported, tested |
| 2 | sha256() | src/util/hash.ts:9 | EXTEND | add `salt` param, keep callers |
| 3 | — | stdlib `crypto.scrypt` | REUSE | no dependency needed |

### Decision
- Action: REUSE | EXTEND | NEW
- Symbol: <target or "new: <name>">
- Evidence for NEW: <searches run + why each candidate failed>

### Duplication flagged
- <file:line> duplicates <file:line> — recommend merging into <symbol>
```

## Memory & Token Protocol

This skill follows the `toolkit-memory` protocol. At start, read `.aidt/PROJECT-CONTEXT.md`
(stack + constraints) and `.aidt/STATE.md` so you search the right language and layout.
Persist the **Reuse Decision Report** for durable decisions to `.aidt/DECISIONS.md` as one
append-only line (`date | REUSE|EXTEND|NEW <symbol> | why`). Cache promoted/reusable symbols
in a bounded list — at most 25 lines — under `.aidt/STATE.md` so future sessions stop
re-searching them. Never persist raw source, tokens, or dependency URLs with auth. If the
skill later builds a call graph, hand it to `codebase-graph`. Keep every note ≤150 words and
defer all storage rules to `toolkit-memory`.

## Anti-Patterns

- Writing code first and "checking for reuse" afterwards — that is cleanup, not reuse-first.
- Searching by the exact function name only; existing code rarely uses your wording.
- Treating a stylistic near-duplicate as reusable, then bending it until it serves two masters.
- Adding a new dependency for something the standard library or an installed package covers.
- Declaring `NEW` without citing the searches that proved nothing fits.
- Silently deleting a duplicate that has independent callers — extend, do not orphan.
- Copying a helper "just this once" because refactoring felt slower than pasting.

## Related Skills

- `codebase-graph` — query who uses what before deciding to merge or extend.
- `test-collaboration` — prove a reused symbol stays covered after extension.
- `security-audit` — check a reused crypto/auth helper before trusting it everywhere.
- `toolkit-memory` — the `.aidt/` storage protocol this skill defers to.
- `/refactor` (command) — remove duplication that has already spread.
