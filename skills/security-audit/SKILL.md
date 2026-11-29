---
name: security-audit
description: Проводит исследование безопасности и поиск уязвимостей в кодовой базе или диффе по цепочке scope → threat model → карта поверхности атаки → системный обзор по OWASP Top 10, CWE Top 25, секретам, инъекциям, аутентификации/авторизации, SSRF, небезопасной десериализации и CVE зависимостей → оценка серьёзности (CVSS-lite) → исправления с доказательствами → верификация. Используйте при аудите кода, ревью диффа на уязвимости или security-исследовании; триггеры: «аудит безопасности», «найди уязвимости», «проверь на дыры», «security review», «pen-test код», "security audit", "find vulnerabilities", "threat model", "OWASP", "CWE".
metadata:
  origin: community
  adapted-from: trailofbits/skills (CC BY-SA 4.0)
  toolkit: global-ai-development-toolkit
---

# Security Audit

A structured, evidence-first security review of a codebase or a diff. It moves from scope to
a threat model, maps the attack surface, reviews it against recognised weakness classes,
scores findings with a CVSS-lite scale, proposes remediations, and verifies them. It is
**read-only by default** — it reports, it does not patch unless the user explicitly asks.

## When to Activate

- The user asks for a security review, audit, penetration-style analysis, or "is this safe?"
- A diff or PR touches auth, crypto, input parsing, file/network I/O, or deserialization
- Reviewing a dependency bump or a new third-party package before adoption
- Preparing a pre-release gate or a bug-bounty style hunt for vulnerabilities
- The user says "security audit", "threat model", "find vulnerabilities", "check for OWASP issues"

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| You want a general code-quality review, not security | `TRAE-code-review` skill or the `code-reviewer` agent |
| You want to fix a specific runtime bug, not audit | `bug-hunting` |
| You need to reuse an existing auth helper | `reuse-first` |
| The concern is AI-agent/runtime supply chain, not app code | `agent-security-hardening` |
| The user wants enforcement of a live traffic perimeter | `web-perimeter-owasp-2025-audit` |
| You must actually apply the fixes now | ask first; this skill stays read-only until confirmed |

## Workflow

### 1. Scope and rules of engagement

Fix the target before touching it.

- **Target:** whole repo, a module, or a `git diff` (staged + unstaged). Prefer auditing the diff for focused reviews.
- **Environment:** confirm this is your own codebase or that the user has authorisation. Refuse active exploitation against systems you do not own.
- **Mode:** read-only unless the user says "fix it". Note the mode at the top of the report.
- **Out of scope:** list explicitly (infra, third-party hosts, mobile clients) to avoid scope creep.

### 2. Threat model

Build a bounded model; keep it ≤150 words.

- **Assets:** what is valuable — credentials, PII, tokens, money, availability, integrity.
- **Actors:** anonymous internet, authenticated user, insider, compromised dependency.
- **Trust boundaries:** where untrusted data crosses into trusted code (HTTP handlers, queues, file uploads, third-party callbacks).
- **Assumptions:** what the design assumes (TLS terminates upstream, the gateway authenticates).

### 3. Attack-surface mapping

Enumerate every entry point and trace untrusted data inward:

- HTTP routes / RPC handlers / GraphQL resolvers / CLI args / env
- File reads and writes, archive extraction, template rendering
- Outbound requests (SSRF surface), webhooks, redirects
- Deserialization, dynamic `eval`, SQL/ORM layer, shell execution
- For each, note the authn/authz check (or its absence) and the sink it reaches.

### 4. Systematic review

Walk each class below against the mapped surface. Cite `file:line` for every hit.

**Secrets and credentials**

```text
Grep "AKIA[0-9A-Z]{16}"                                  # AWS access key id
Grep "(?i)(api[_-]?key|secret|token|passwd|password)\s*[:=]\s*['\"][^'\"]{8,}"
Grep "-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----"
Grep "(?i)(jdbc|postgres|mysql|mongodb|redis)://[^\s'\"]+:[^\s'\"]+@"
Grep "(?i)bearer\s+[A-Za-z0-9\-_\.]{20,}"
```

**Injection (SQL / NoSQL / command / template)**

```text
Grep "(?i)(select|insert|update|delete).*(\+|\$\{|\" \+|%s|format\()"   # string-built SQL
Grep "child_process\.(exec|execSync)|os\.system|subprocess\.(run|call|Popen)|Runtime\.getRuntime\(\)\.exec"
Grep "\.raw\(|execute\(.*\+|query\(.*\+"
Grep "(?i)(eval|Function)\(|pickle\.loads|yaml\.load\((?!Loader)"       # dynamic exec / unsafe deser
Grep "innerHTML\s*=|dangerouslySetInnerHTML|v-html"                     # XSS sink
```

**Broken access control (authn/authz)**

```text
Grep "(?i)(routes?|router|app)\.(get|post|put|patch|delete)\("           # enumerate endpoints
Grep "(?i)(authorize|isAdmin|requireAuth|permission|roles?)\b"           # find where checks exist
# For each route, confirm a check runs BEFORE the handler body, not after the query.
```

**SSRF / open redirect / path traversal**

```text
Grep "(?i)(fetch|axios|requests\.|http\.get|urllib|got)\([^)]*(req\.|params|query|user)"  # SSRF
Grep "(?i)redirect\(|res\.redirect|Location:"                            # open redirect
Grep "(?i)(readFile|readFileSync|open)\([^)]*(req\.|params|query|user)"  # path traversal
Grep "\.\./|path\.join\([^)]*(req\.|params|query)"                       # traversal via join
```

**Unsafe deserialization and crypto misuse**

```text
Grep "(?i)pickle\.load|marshal\.loads|yaml\.load\(|ObjectInputStream"
Grep "(?i)(md5|sha1)\(|DES|RC4|Math\.random\(\)"                         # weak crypto / insecure RNG in security context
Grep "(?i)verify\s*[:=]\s*false|rejectUnauthorized\s*[:=]\s*false|InsecureSkipVerify"
```

**Dependency CVEs**

- Read manifests (`package-lock.json`, `poetry.lock`, `go.sum`, `Cargo.lock`).
- Run the ecosystem auditor if available: `npm audit --json`, `pip-audit`, `govulncheck ./...`, `cargo audit`.
- Flag direct and transitive deps with known CVEs; prefer the locked version, not the manifest range.

### 5. Score severity (CVSS-lite)

| Severity | Criteria |
| --- | --- |
| CRITICAL | Remote, unauthenticated, direct compromise (RCE, auth bypass, SQLi leaking all data) |
| HIGH | Authenticated or limited-scope compromise, privilege escalation, secret exposure |
| MEDIUM | Requires unusual preconditions, partial info disclosure, CSRF on state change |
| LOW | Defence-in-depth gaps, verbose errors, hardening, missing headers |

Score is not negotiable by vibes: state the trigger, the precondition, and the impact.

### 6. Remediation with evidence

For each finding give a concrete fix and show the safe pattern. Example — parameterised query:

```text
// BAD:  db.query(`SELECT * FROM users WHERE id = ${id}`)
// GOOD: db.query('SELECT * FROM users WHERE id = $1', [id])
```

### 7. Verify

Re-read the patched code (or the user's fix) and confirm the finding no longer holds:
the sink is neutralised, the guard runs before use, and existing tests still pass. Mark each
finding `open → fixed → verified`.

## Output Format

```markdown
## Security Audit — <target> (<read-only | fixing>)

Scope: <files / diff range>   Threat model: <≤150 words>

| ID | Title | Severity | Location | Evidence | Fix | Status |
| --- | --- | --- | --- | --- | --- | --- |
| SEC-001 | Hardcoded AWS key | CRITICAL | src/aws.ts:12 | `AKIA…` in source | env var + rotate | open |
| SEC-002 | SQLi in search | HIGH | api/search.ts:44 | string-built query | parameterise | open |

### Threat model
<assets · actors · trust boundaries · assumptions>

### Attack surface
<entry point → sink → authz check, per line>

### Remediation plan
<ordered fixes, highest severity first>

### Verdict
BLOCK | WARN | PASS — <why>
```

## Memory & Token Protocol

Follows `toolkit-memory`. Read `.aidt/PROJECT-CONTEXT.md` (stack, constraints) and
`.aidt/STATE.md` before starting so you know the language and entry points. At the end,
overwrite `.aidt/AUDIT.md` with the latest findings table (last run only) and append one
line per durable security decision to `.aidt/DECISIONS.md`. Never persist secrets, tokens,
keys, or live credentials you discovered — record only their location and a redacted
evidence marker. Keep all notes ≤150 words; link to `.aidt/graph/` instead of copying call
graphs. All storage behaviour defers to `toolkit-memory`. A read-only audit must not write
to the repo if the user forbade mutation.

## Anti-Patterns

- Reporting findings without a `file:line` and a concrete trigger — that is pattern-matching, not auditing.
- Inflating severity (a missing header is never CRITICAL).
- Exploiting against systems the user does not own or authorise.
- Pasting real secrets into the report — redact and reference the location instead.
- Auditing loader defaults as if they were the app's fault without tracing the call path.
- Editing code when the user asked for a read-only audit.
- Skipping dependency CVEs because the app code "looks clean".

## Related Skills

- `bug-hunting` — root-cause a confirmed exploit into a reproducible defect.
- `codebase-graph` — trace reachability from an exposed sink to confirm exploitability.
- `reuse-first` — check a reused auth/crypto helper before trusting it everywhere.
- `web-perimeter-owasp-2025-audit` — enforce the perimeter the app assumes exists.
- `toolkit-memory` — the `.aidt/` protocol this skill defers to.
