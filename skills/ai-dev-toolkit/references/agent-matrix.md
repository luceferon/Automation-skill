# Agent Matrix

The toolkit has exactly eight specialist agents. The `lead-developer` orchestrates; the
other seven do the work. This file is the reference for **who exists**, **what they do**,
**which modes use them**, and **what they return**.

---

## The eight agents

| Agent | Model | Tools | What it does | Used by modes | Returns |
| --- | --- | --- | --- | --- | --- |
| `lead-developer` | opus | Read, Grep, Glob | Orchestrator: interprets the request, selects the mode, clarifies, plans, dispatches agents, enforces gates, persists memory | All | Plan, checkpoints, gate decisions, final report |
| `senior-software-engineer` | sonnet | Read, Write, Edit, Grep, Glob, RunCommand | Implements features and fixes with TDD; refactors; reuses existing code first | Development, Bug Hunting, Optimization | Minimal diff, tests added, files touched |
| `software-architect` | opus | Read, Grep, Glob | Designs systems and maps existing ones; trade-off analysis; finds bottlenecks | Development, Deep Audit, Optimization | Design proposal / architecture map, trade-offs |
| `code-auditor` | opus | Read, Grep, Glob | Independent, evidence-based review for correctness and quality; consolidates audit reports | Development, Deep Audit, Bug Hunting, Optimization | Severity-ranked findings with file:line evidence |
| `qa-test-engineer` | sonnet | Read, Write, Edit, Grep, Glob, RunCommand | Reproduces bugs, writes and extends tests, captures baselines, benchmarks, checks regressions | Development, Deep Audit, Bug Hunting, Optimization | Failing→passing tests, coverage gaps, measured metrics |
| `ui-ux-designer` | sonnet | Read, Write, Edit, Grep, Glob | Interaction, layout, spacing, contrast, and accessibility for UI and slides | Development, Presentation | UI/slide design refinement, accessibility notes |
| `technical-writer` | sonnet | Read, Write, Edit, Grep, Glob | Writes specs and docs; builds narrative outlines; keeps docs in sync with behavior | Development, Deep Audit, Presentation | Spec, doc updates, narrative outline, changelog line |
| `presentation-designer` | sonnet | Read, Write, Edit, Glob | Designs deck structure and visual system; prepares the artifact for generation | Presentation | Deck design system, slide structure |

Notes:

- Models follow the repo's existing convention (`opus` for deep reasoning/audit/architecture,
  `sonnet` for hands-on implementation, docs, and design). Adjust per repo policy if needed.
- Tools are least-privilege: audit-only and architecture agents never write; implementers and
  testers may edit and run commands; the Lead orchestrates and does not implement.
- `security-audit` and `docs-pptx` are **skills**, not agents — the Lead invokes them at the
  security gate and the presentation output step respectively.

## Model & tools rationale

- **opus for judgment, sonnet for execution.** Architecture, auditing, and orchestration need
  the deeper reasoning model; implementation, tests, docs, and design move faster and cheaper
  on the lighter model. Swap per repo policy if the environment names models differently.
- **Least privilege by default.** Analysis agents (`software-architect`, `code-auditor`) get
  only `Read, Grep, Glob`, so they cannot mutate the repository — the Fresh-Eyes audit is only
  credible if the auditor cannot quietly "fix" what it finds.
- **Writers are explicit.** Agents that must change code, tests, or docs get `Write`/`Edit`;
  only those that must actually verify behavior (implementers and `qa-test-engineer`) also get
  `RunCommand`.
- **No agent gets everything.** The Lead orchestrates and does not implement, which keeps the
  conductor thin and every handoff deliberate and bounded.

---

## When to dispatch which agent

- **Need a plan, design, or trade-off analysis?** → `software-architect`.
- **Need code written, changed, or a bug fixed?** → `senior-software-engineer`.
- **Need a bug reproduced or tests written/extended?** → `qa-test-engineer`.
- **Need an independent review of a change?** → `code-auditor` (never the author).
- **Need the whole project's health assessed?** → `code-auditor` lead + `software-architect`
  (map) + `security-audit` (security) + `qa-test-engineer` (coverage).
- **Need a spec or user-facing docs?** → `technical-writer`.
- **Need UI interaction or slide visual polish?** → `ui-ux-designer`.
- **Need a deck designed and generated?** → `presentation-designer` then `docs-pptx`.
- **Need to coordinate any of the above?** → `lead-developer` (the only entry point).

Rule of thumb: **one concern = one agent**. If a brief would ask one agent to both implement
and audit, split it.

---

## Fresh-Eyes rule

**The auditor is never the implementer.**

- Whoever writes or fixes code must not be the agent that reviews it. `code-auditor` reviews
  `senior-software-engineer`'s work, and vice versa if roles ever invert.
- The auditor receives the change (diff + intent) without the author's rationalizations, so
  it forms an independent judgment from the code and evidence alone.
- For security-relevant changes, independence extends to the `security-audit` skill pass —
  the security verdict comes from a separate, dedicated pass, not the implementer's say-so.
- When the same agent would be tempted to approve its own work, the Lead inserts a different
  agent (or a fresh `code-auditor` pass) instead.

Why it matters: self-review inherits the author's blind spots. Independence is the mechanism
that makes the "audit after every major change" gate meaningful rather than ceremonial.

---

## Escalation & fallback

When a dispatched agent cannot finish, the Lead chooses the fallback instead of retrying blindly:

| Situation | Primary | Fallback |
| --- | --- | --- |
| Build/test command fails unexpectedly | senior-software-engineer | qa-test-engineer reproduces, then the Lead reports the blocker |
| Bug cannot be reproduced | qa-test-engineer | stop and report; ask the user for repro steps or environment |
| Design has two defensible options | software-architect | Lead surfaces both at a checkpoint for the user to choose |
| Audit finds a Critical issue | code-auditor | Lead blocks "done", returns work to the implementer, then re-audits |
| Coverage gap on a critical path | qa-test-engineer | Lead flags the risk in `AUDIT.md` and the final report |
| Deck outline disputed | technical-writer | Lead pauses at a checkpoint before any generation |

---

## Dispatch summary per mode

| Mode | Ordered dispatch |
| --- | --- |
| Development | lead → (dev-team) → writer → architect → engineer → (ui-ux) → qa → auditor → (security-audit) → writer |
| Deep Audit | lead → architect → auditor → security-audit → qa → auditor (report) |
| Bug Hunting | lead → qa (repro) → engineer → qa (regression) → auditor (verify) |
| Optimization | lead → qa (baseline) → architect → engineer → qa (benchmark) → auditor |
| Presentation | lead → writer → presentation-designer → ui-ux → docs-pptx → lead (review) |
