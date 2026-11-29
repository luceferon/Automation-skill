---
name: codebase-graph
description: Строит и опрашивает лёгкий граф знаний по кодовой базе, чтобы дёшево отвечать на вопросы «кто что вызывает», «где используется X», «от чего зависит Y», экономя токены и помогая в архитектуре. Работает через Grep/Glob без tree-sitter, пишет graph.json и GRAPH_REPORT.md в .aidt/graph/ и поддерживает запросы query/path/explain. Используйте при навигации по незнакомому коду, рефакторинге или анализе зависимостей; триггеры: «карта кода», «кто вызывает», «где используется», «граф зависимостей», «codebase map», "who calls what", "dependency graph", "find usages", "call graph".
metadata:
  origin: community
  adapted-from: Graphify-Labs/graphify
  toolkit: global-ai-development-toolkit
---

# Codebase Graph

Build and query a lightweight, tool-agnostic knowledge graph of a codebase so that questions
like "who calls this?", "what breaks if I change it?", and "how does A reach B?" are answered
from a small JSON file instead of re-reading dozens of source files. It is a **token-economy**
tool first and an architecture aid second.

## When to Activate

- You are onboarding into an unfamiliar repository and need a map before editing
- The user asks "who calls `X`?", "where is `Y` used?", "what depends on `Z`?"
- You are planning a refactor and need change-impact without reading every file
- You need to trace a call path between two symbols
- The user says "map the codebase", "build a dependency graph", "call graph", "find usages"

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| A single, named search for one symbol | plain `Grep` — a graph is overkill |
| Runtime profiling or execution tracing | `benchmark` |
| Security reachability audit | `security-audit` (use this graph as input) |
| Reuse of a specific utility | `reuse-first` |
| Deep single-module architecture design | the `architect` agent |
| The repo is tiny (< ~20 files) | just read it |

## Entities and Relations

| Entity | Detected from |
| --- | --- |
| `file` | every source file matched by `Glob` |
| `symbol` | `function`/`class`/`def`/`func`/`const name =`/`export` declarations |
| `import` | `import`/`require`/`from`/`use`/`#include` statements |
| `export` | `export`/`pub`/`module.exports` declarations |

| Relation | Meaning | Detected from |
| --- | --- | --- |
| `imports` | file A imports file B / package P | import/require lines |
| `defines` | file A defines symbol S | declaration matched in A |
| `calls` | symbol S calls symbol T | `S(` inside S's body (best-effort) |
| `extends` | class A extends class B | `extends`/`:` inheritance |
| `implements` | class A implements interface I | `implements`/`impl` clauses |
| `references` | symbol S mentions symbol T | identifier occurrence in S's scope |

`calls` and `references` are **best-effort** without tree-sitter — treat them as strong hints,
not exact AST truth. Record a `confidence` field: `high` for imports/defines, `medium` for
extends/implements, `low` for calls/references.

## Workflow

### 1. Enumerate files

Discover sources and exclude noise:

```text
Glob "**/*.{ts,tsx,js,jsx,py,go,rs,java,kt,rb,php,cs,cpp,c,h}"
# then filter out: node_modules, dist, build, .venv, vendor, target, *.min.*, *.test.*
```

Record the filtered list as the file set. Note the total count — this is your token budget
reason to build a graph at all.

### 2. Extract entities

Per file, using `Grep` with line numbers and `output_mode: "content"`:

```text
Grep -n "^(export )?(async )?(function|const|let|class|interface|type|enum)\s+\w+"   # JS/TS defs
Grep -n "^\s*(def|class)\s+\w+"                                                       # Python defs
Grep -n "^(func|type|var|const)\s+\w+"                                                # Go defs
Grep -n "^(pub )?(fn|struct|enum|trait|impl)\s+\w+"                                   # Rust defs
Grep -n "^\s*(import|export|from|require)\b"                                          # JS imports
```

Emit one entity per hit: `{ "id": "file#symbol", "kind": "symbol|file|import|export", "path", "line" }`.

### 3. Extract relations

- **imports / defines / extends / implements:** from the same grep hits — these are syntactic and dependable.
- **calls (best-effort):** for each defined symbol, `Grep` the repo for `\bname\s*\(` and attribute hits inside the symbol's line range to that symbol. Accept the impedance; mark `confidence: low`.
- **references (best-effort):** `Grep -n "\bname\b"` and collect the containing file/symbol.

Resolve import specifiers to file paths where possible (relative paths, `~/`, tsconfig aliases).
Unresolved specifiers become `package` nodes so external deps still appear in the graph.

### 4. Write the artifacts

Write both files under the project's `.aidt/graph/` folder (protocol owned by `toolkit-memory`):

- **`.aidt/graph/graph.json`** — machine-readable, queried by the commands below.

```json
{
  "generated": "2026-11-29T00:00:00Z",
  "root": ".",
  "nodes": [
    { "id": "src/auth/crypto.ts", "kind": "file", "path": "src/auth/crypto.ts" },
    { "id": "src/auth/crypto.ts#hashPassword", "kind": "symbol", "path": "src/auth/crypto.ts", "line": 14 }
  ],
  "edges": [
    { "from": "src/auth/crypto.ts#hashPassword", "to": "src/util/hash.ts#sha256", "rel": "calls", "confidence": "low" }
  ]
}
```

- **`.aidt/graph/GRAPH_REPORT.md`** — human-readable summary: top hub files, orphan symbols, most-referenced symbols, packages with the most importers, and the generation timestamp.

### 5. Query the graph

Answer the three canonical questions by scanning `graph.json` (read it once, cache in context):

- **`query <symbol>`** — find its definition node and every `calls`/`references` edge pointing at it. Output: definition (`file:line`) + usages sorted by confidence.
- **`path <A> <B>`** — BFS/DFS over directed edges from A's node to B's node; print the shortest chain of relations.
- **`explain <symbol>`** — list its neighbourhood: what it imports, defines, calls, and who calls it, one hop each.

Keep query output bounded: cap at 50 hits and say "truncated" when more exist.

### 6. Refresh discipline

The graph is a cache, not the truth. Regenerate when:

- the user edits imports/exports or adds/removes symbols,
- `.aidt/STATE.md` records a new commit hash, or
- a query returns a `file:line` that no longer matches the file.

Use a one-line staleness header in `GRAPH_REPORT.md`: `generated @ <commit>`, so a future
session knows whether to trust it.

## Output Format

```markdown
## Codebase Graph — <repo name>

Built: <timestamp> @ <commit>   Files: <n>   Nodes: <n>   Edges: <n>

### Query: query <symbol>
Definition: <file:line>
Callers (confidence):
- <file:line> — <caller symbol> (high|medium|low)

### Query: path <A> <B>
<A> --calls--> <M> --imports--> <B>   (length 2)

### Query: explain <symbol>
Defines:   <…>
Imports:   <…>
Calls:     <…>
Called by: <…>

### Hubs & orphans
Top hubs:    <file — ref count>
Orphans:     <symbol — no incoming edges>
```

## Advanced Options

- **MCP server mode.** Expose the graph through a small MCP server (`graphify` style:
  `search`, `neighbors`, `path`) so any agent tool call queries `graph.json` directly instead
  of loading it into context. Prefer this once the graph exceeds a few thousand nodes.
- **PreToolUse-hook enrichment.** A hook can run `query <symbol>` before a `Read`/`Edit` on a
  file and inject the symbol's neighbourhood into the tool result, so the agent gets context
  without a second round-trip.

Both are optional; the Grep/Glob workflow above always works without them.

## Memory & Token Protocol

Follows `toolkit-memory` and owns the `.aidt/graph/` subtree: `graph.json` and
`GRAPH_REPORT.md` only. Read `.aidt/PROJECT-CONTEXT.md` for the stack before choosing grep
patterns. Query the graph **before** re-reading files — that is the whole point: "where is X
used" costs one file read, not twenty. Regenerate lazily, only when staleness is detected, and
record the generation commit in `GRAPH_REPORT.md`. Never persist source files, secrets, or
large AST dumps — store nodes, edges, and `file:line` pointers. Cap notes at ≤150 words; all
storage rules defer to `toolkit-memory`.

## Anti-Patterns

- Building a graph for a two-file task — the overhead exceeds the saving.
- Trusting best-effort `calls` edges as exact — always check `confidence`.
- Committing large generated graph dumps to git when `.aidt/` is meant to be local.
- Using the graph after the code changed without regenerating — stale edges mislead refactors.
- Re-reading twenty files to answer a "find usages" question the graph already answers.
- Treating dynamic dispatch / reflection targets as absent because grep did not find them.

## Related Skills

- `reuse-first` — query the graph before writing a new symbol that may already exist.
- `security-audit` — use the call graph to check reachability from a sink.
- `bug-hunting` — trace the call path around a suspect symbol.
- `change-impact` — feed graph edges into a blast-radius analysis.
- `toolkit-memory` — the `.aidt/` protocol this skill defers to.
