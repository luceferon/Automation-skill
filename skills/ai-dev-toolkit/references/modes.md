# Modes — Operating Manual

This is the full operating manual for the five modes of the Global AI Development
Toolkit. For each mode it defines the **purpose**, the **numbered phase pipeline**, the
**exact agent dispatch order**, the **artifacts produced**, the **exit criteria**, and a
**worked example**. The Lead Developer (`lead-developer`) drives every mode; the phases
below are what it delegates.

Common rules for all modes:

- The Lead writes the plan and owns the gates. Agents do the work.
- Every handoff to an agent is a bounded brief (≤150 words) built from the memory summary.
- GATE 1 (plan approval) precedes any code. Modes 2 and 4 (audit, optimization) that are
  read-first still gate before mutating the repo.
- Memory is loaded at the start and saved at every milestone and at the end (`toolkit-memory`).
  **The end-of-task save is a blocking gate** — a mode does not report `done` until `.aidt/` is
  written (bootstrap on the first run; read-only fallback `~/.trae/memory/<project-slug>/`).

---

## Mode 1 — Development

**Purpose.** Build a new feature or capability end-to-end with an approved plan, tests,
an independent audit, and synced docs.

**Trigger.** "build / add / implement …", the alias `dev` / `development`, or `/aidt-dev`.

**Pipeline.**

1. **Brainstorm & clarify.** Lead restates the goal; asks 1–3 scoping questions. For
   design-heavy requests, run a quick `dev-team` four-lens pass (PM/Arch/Dev/QA) to surface
   concerns before committing.
2. **Spec.** `technical-writer` drafts a tight spec: problem, acceptance criteria,
   non-goals, edge cases. Output is a short `SPEC` block in the session notes.
3. **Plan (GATE 1).** `software-architect` proposes the design (components, data flow,
   interfaces, trade-offs) and the Lead breaks it into ordered, thin vertical slices.
   Present the task list; wait for approval.
4. **Implement (TDD).** For each slice, `senior-software-engineer` runs red → green →
   refactor. UI slices pull in `ui-ux-designer` for interaction and layout decisions.
5. **Test.** `qa-test-engineer` extends coverage for the new behavior and edge cases.
6. **Review.** `code-auditor` reviews the change independently (Fresh-Eyes).
7. **Audit (if security-relevant).** Any diff touching auth, input, queries, files,
   external calls, crypto, or secrets runs the `security-audit` skill.
8. **Docs.** `technical-writer` updates affected docs and appends one `CHANGELOG-AI.md` line.
9. **Persist.** Save `STATE.md`, any `DECISIONS.md` entry, `AUDIT.md` if audited.

**Dispatch order.** lead-developer → (dev-team) → technical-writer → software-architect →
senior-software-engineer → (ui-ux-designer) → qa-test-engineer → code-auditor →
(security-audit) → technical-writer.

**Artifacts.** Spec block, plan/task list, implementation diff, tests, audit findings,
updated docs, changelog line.

**Exit criteria.** Feature meets acceptance criteria; tests green (coverage target met);
independent audit clean or findings resolved; docs updated; memory persisted.

**Worked example.**

> Request: *"Add CSV export to the reports page."*
> Lead asks: which columns, and is it a download or an emailed file? Spec locks "download
> all visible columns". Architect proposes a single `exportCsv(rows)` util reused by the
> button. GATE 1 approved. Engineer implements TDD; QA adds a test for empty reports and
> unicode fields; auditor flags an unescaped comma bug → fixed; docs updated. Result:
> working export, escaping test added, audit clean.

---

## Mode 2 — Deep Audit

**Purpose.** Establish a trustworthy picture of an existing project's health: architecture,
code quality, security, dependencies, and tests — delivered as a prioritized report.

**Trigger.** "audit / review the project", the alias `audit` / `deep-audit`, or `/aidt-audit`.
This is **read-first / analysis-only**: it must not mutate the repo.

**Pipeline.**

1. **Inventory.** Lead maps the repo: languages, entry points, build/test commands,
   top-level modules. Use Glob/Grep; targeted Read only.
2. **Architecture map.** `software-architect` describes layers, boundaries, coupling, and
   the main execution paths; flags structural risks.
3. **Code audit sweep.** `code-auditor` sweeps by module for correctness, complexity,
   duplication, error handling, and dead code.
4. **Security audit.** Run the `security-audit` skill across the perimeter: input handling,
   auth, queries, file paths, external calls, secrets. Report by severity.
5. **Dependencies & tests.** Check dependency staleness/risk; `qa-test-engineer` assesses
   coverage gaps and untested critical paths.
6. **Prioritized report.** `code-auditor` consolidates everything into one ranked report
   (Critical → High → Medium → Low) with file:line evidence and a suggested fix per finding.
7. **Persist.** Overwrite `AUDIT.md` with the latest run; save `STATE.md`.

**Dispatch order.** lead-developer → software-architect → code-auditor → security-audit →
qa-test-engineer → code-auditor (report).

**Artifacts.** Inventory, architecture map, code findings, security findings, coverage
gaps, single prioritized `AUDIT.md` report.

**Exit criteria.** Every module accounted for; findings severity-ranked with evidence;
no repo mutation; `AUDIT.md` written.

**Worked example.**

> Request: *"Deep audit the whole project."*
> Lead builds an inventory (Node + Express + Postgres). Architect maps routes → services →
> repositories and flags a fat controller. Auditor finds N+1 queries and swallowed
> exceptions. Security audit flags a raw SQL string and a missing auth check. QA reports
> 41% coverage with the payment path untested. Report ranks the missing auth check Critical,
> the SQL injection High. No files changed.

---

## Mode 3 — Bug Hunting

**Purpose.** Turn a concrete symptom into a reproduced, fixed, regression-tested defect.

**Trigger.** "error / broken / flaky / fails", the alias `hunt` / `bug`, or `/aidt-hunt`.

**Pipeline.**

1. **Reproduce.** `qa-test-engineer` writes the smallest failing test or repro steps that
   exhibit the symptom deterministically. If it cannot be reproduced, stop and report.
2. **Isolate.** `senior-software-engineer` narrows the failure to the smallest scope
   (bisect, logging, narrowed inputs). Lead states the current best hypothesis.
3. **Hypothesize.** Lead names the root-cause hypothesis explicitly and how it will be
   confirmed. Pause if more than one plausible cause needs a user decision.
4. **Instrument.** Engineer adds targeted logging/assertions to confirm the cause — minimal
   and removable; never leave debug noise.
5. **Fix.** Engineer applies the minimal fix that addresses the root cause, not the symptom.
6. **Regression test.** `qa-test-engineer` keeps the repro test as a permanent regression
   test and checks adjacent paths.
7. **Verify.** `code-auditor` independently confirms the fix and that nothing else broke.
8. **Persist.** `STATE.md` + changelog line; if the bug was security-relevant, `AUDIT.md`.

**Dispatch order.** lead-developer → qa-test-engineer (reproduce) → senior-software-engineer
(isolate/instrument/fix) → qa-test-engineer (regression) → code-auditor (verify).

**Artifacts.** Repro test/repro steps, root-cause note, minimal fix diff, permanent
regression test, verification result.

**Exit criteria.** Symptom reproduced → root cause confirmed → fix applied → regression test
added and green → independent verification passed.

**Worked example.**

> Request: *"Checkout occasionally charges twice."*
> QA writes a test that fires two submits in the same tick → reproduces the double charge.
> Engineer isolates it to a missing idempotency guard on the submit handler. Hypothesis:
> no dedupe key. Instrument confirms. Minimal fix adds an idempotency key. QA keeps the
> double-submit test as a regression. Auditor verifies no other submit path regressed.

---

## Mode 4 — Optimization

**Purpose.** Make something measurably faster, lighter, or cheaper without changing
behavior and without regressions. **Reuse-first** is the default.

**Trigger.** "slow / heavy / optimize / reduce", the alias `optimize` / `optimization`, or
`/aidt-optimize`.

**Pipeline.**

1. **Baseline.** `qa-test-engineer` captures a baseline: the metric (latency, throughput,
   memory, bundle size, cost), the harness/command, and current numbers. No change without a
   baseline.
2. **Profile.** `software-architect` (with measurement data) identifies the real bottleneck;
   state what is *not* the bottleneck.
3. **Reuse-first.** Before writing new code, search for an existing util/library/pattern
   that already solves it. Reuse beats rewrite.
4. **Identify & rank.** Produce a ranked list of candidate changes by expected impact/effort.
5. **Refactor.** `senior-software-engineer` applies changes one at a time, keeping behavior
   identical; tests stay green throughout.
6. **Benchmark.** `qa-test-engineer` re-runs the exact baseline harness and compares.
7. **Verify no regressions.** `code-auditor` confirms correctness is unchanged and flags any
   new risk. If the gain is within noise, say so — do not claim a win.
8. **Persist.** Record the measured delta in `STATE.md`; add a `DECISIONS.md` entry if a
   library or algorithm was swapped.

**Dispatch order.** lead-developer → qa-test-engineer (baseline) → software-architect
(profile/reuse-first) → senior-software-engineer (refactor) → qa-test-engineer (benchmark) →
code-auditor (no-regression).

**Artifacts.** Baseline numbers, profile/bottleneck note, reuse decision, refactor diff,
post-change benchmark, verification.

**Exit criteria.** Baseline and post numbers measured with the same harness; improvement
outside noise; behavior unchanged; auditor confirms no regression.

**Worked example.**

> Request: *"The dashboard endpoint feels slow."*
> Baseline: p95 = 820 ms. Profile shows an N+1 query, not the CSS everyone blamed. Reuse-first:
> adopt the existing `batchLoad()` util instead of new code. Engineer batches the queries
> one at a time; tests stay green. Benchmark: p95 = 140 ms. Auditor verifies identical
> response shape.

---

## Mode 5 — Presentation

**Purpose.** Turn source material (notes, repo, docs, data) into a polished deck or set of
diagrams.

**Trigger.** "deck / slides / present / presentation", the alias `present` / `presentation`,
or `/aidt-present`.

**Pipeline.**

1. **Collect sources.** Lead gathers and bounds the inputs (notes, files, repo facts). Ask
   for audience, length, and tone if not given.
2. **Outline.** `technical-writer` produces a narrative outline: title, sections, one core
   message per slide, and the supporting evidence.
3. **Design.** `presentation-designer` chooses structure, layout, and visual system
   (typographic scale, color, imagery, chart types).
4. **Visual polish.** `ui-ux-designer` refines spacing, contrast, alignment, and
   accessibility so slides read cleanly (WCAG-aware contrast, legible sizes).
5. **Generate.** Produce the artifact through the `docs-pptx` skill (PPTX and/or diagrams).
6. **Review.** Lead checks the deck against the outline: one message per slide, evidence
   present, no overflow, speaker notes where useful.
7. **Persist.** Save the deck path and the outline in the session file; `CHANGELOG-AI.md` line.

**Dispatch order.** lead-developer → technical-writer → presentation-designer → ui-ux-designer
→ docs-pptx → lead-developer (review).

**Artifacts.** Bounded source summary, narrative outline, design system, generated deck
(PPTX) and/or diagrams, review notes.

**Exit criteria.** Deck matches the approved outline; one message per slide; visual system
consistent; accessibility checks pass; artifact exported and its path recorded.

**Worked example.**

> Request: *"Make a 10-slide deck pitching our new export feature to leadership."*
> Lead collects the spec and audit notes, asks for audience (execs) and tone (concise).
> Writer outlines problem → solution → demo → impact → ask. Designer sets a 2-color system
> and one chart per metric slide. UI pass fixes low-contrast captions. `docs-pptx` exports
> `pitch.pptx`. Review confirms 10 slides, one message each.

---

## Cross-mode notes

- Modes 1, 3, and 4 mutate the repo; gate before doing so. Modes 2 and 5 are read-first
  (Mode 5 writes only the generated artifact, not project source).
- The independent-audit and auto-test gates apply to every mode that changes code.
- If a mode uncovers work belonging to another mode (e.g. audit finds a bug), the Lead
  proposes switching modes rather than silently expanding scope.
