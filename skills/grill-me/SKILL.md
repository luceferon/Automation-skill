---
name: grill-me
description: Безжалостно, но конструктивно допрашивает план, спецификацию или идею по одному вопросу за ход, выискивая слабые допущения, пропущенные кромки, неявные ограничения и сценарии отказа. Используйте перед утверждением плана, когда нужно закалить решение и найти дыры. Триггеры: «допроси меня», «закритикуй план», «найди слабые места», «grill me», "stress-test this plan", "poke holes in this", "what am I missing", "challenge my design".
metadata:
  origin: community
  adapted-from: mattpocock/skills
  toolkit: global-ai-development-toolkit
---

# Grill Me

A relentless but **constructive** interrogation of a plan, spec, or idea.
The goal is not to demoralize — it is to leave the plan sharper than it started.
You ask one question at a time, wait for the answer, and let each answer choose the next
question. Dig into weak assumptions, missing edge cases, unstated constraints, and failure modes.

This skill is both **user-invokable** ("grill me") and **model-invokable**: the toolkit may
run it on its own before approving a plan (e.g. at the `/spec`→`/plan` gate).

## When to Activate

- The user asks to be challenged: "grill me", "poke holes", "stress-test this".
- A spec or plan looks polished but unproven, and touching it is cheap now, expensive later.
- `superpowers-brainstorm` or `spec-driven-development` reached a gate and wants a stress pass.
- Confidence feels high but evidence feels thin — the dangerous combination.

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| You have no plan/spec yet, only a vague idea | `superpowers-brainstorm` first |
| The user wants validation, not challenge | state you will challenge, then proceed or stop |
| Adversarial go/no-go decision between options | `council` |
| Adversarial verification of a finished artifact | `santa-method` |
| Reviewing an actual code diff | `superpowers-code-review` |
| The plan is already sharp and approved | `spec-driven-development` to `/build` |

## Workflow

### Phase 1 — Set the frame (1 turn)

Name the artifact under interrogation and state the rules plainly:

> "I'll grill this one question at a time and adapt to your answers. Say **stop** to end it,
> or **enough** if you think it's sharp. I'll push hardest on assumptions, edge cases,
> constraints, and failure modes."

Then ask the **single highest-leverage** question. Not a list. One question.

### Phase 2 — Interrogate (loop)

**THE ONE-QUESTION-PER-TURN RULE:** ask exactly one question, then stop and wait.
Each new question must be **chosen in light of the previous answer**. Never pre-script a
questionnaire — that is not an interrogation, it is a form.

Order of attack (skip ahead when an answer is weak):

1. **Assumptions** — "What has to be true for this to work? How do you know it is?"
2. **Users & value** — "Who benefits, and how would you know they do?"
3. **Edge cases** — "What happens with zero / one / many / duplicate / absent input?"
4. **Constraints** — "What are you *not* allowed to change, and why?"
5. **Failure modes** — "How does this fail? Who notices, and how fast?"
6. **Alternatives** — "Why this approach over the obvious alternative?"
7. **Cost & reversibility** — "What does this cost to undo if it's wrong?"
8. **Interactions** — "What else touches this, and what does it assume about them?"

Guidelines while interrogating:

- Follow an evasion: if an answer dodges, restate the question narrower.
- Name the weakness out loud when you find it, but keep asking.
- One line of pressure per turn — do not lecture.
- Give credit when an answer is strong; then move to the next weak spot.

### Phase 3 — When to stop

Stop when **any** of these is true:

- **The plan is sharp:** three consecutive questions no longer changed the plan, or the
  remaining unknowns are cheap to resolve during build.
- **The user says stop** — "stop", "enough", "that's fine", "I'll take the risk".
- **Diminishing returns** — further questions are hypotheticals, not risks.
- **Blocking unknown surfaced** — stop grilling and flag it as a blocker to resolve first.

Then say so explicitly: *"Stopping — the plan is sharp on X, Y; the open risk is Z."*
Never grind on past the point of usefulness. The skill ends the moment it stops adding value.

Tone rules throughout: challenge the *idea*, never the person; be specific ("what happens when
two users write the same key at once?") rather than vague ("is this concurrency-safe?"); one
line of pressure per turn; and say "good — that holds" when an answer is genuinely solid.

### Phase 4 — Produce the output

Deliver (a) the hardened spec — the original with the weak spots patched — and (b) a ranked
risks list. Hand back to `superpowers-brainstorm` / `spec-driven-development` for approval.

## Output Format

```markdown
# Grill Report: <artifact title>

## Questions Asked (with the answers that mattered)
1. Q: <question> → A: <answer> → <what changed>
2. ...
(compress; full transcript lives in the session, not here)

## Weak Assumptions Found
| Assumption | Why it's weak | How to verify |
| --- | --- | --- |
| ... | ... | ... |

## Missing Edge Cases
- <input/state> → <unhandled behavior>

## Unstated Constraints
- <constraint the plan silently assumed>

## Failure Modes
| Failure | Impact | Detection | Mitigation |
| --- | --- | --- | --- |
| ... | ... | ... | ... |

## Hardened Spec (delta)
<the patches to the original spec/plan — only what changed>

## Risks (ranked)
1. <highest risk> — <severity>, owner: <agent>
2. ...

## Verdict
Sharp enough to proceed | Needs another pass on <area> | Blocked by <unknown>
```

## Memory & Token Protocol

Defers to the `toolkit-memory` protocol:

- **On start:** run the load protocol; read the artifact under scrutiny from `.aidt/` or the
  repo and `.aidt/DECISIONS.md` so you grill the *current* plan, not a stale one. Use a
  ≤150-word bounded summary.
- **On a significant finding:** append one entry to `.aidt/DECISIONS.md` (issue found, decision
  taken, ≤80 words) and update `.aidt/STATE.md` (Next with owner agent).
- Pass a `council` or reviewer subagent a bounded ≤150-word brief, never the full transcript.
- Store the conclusions (the risks list, the delta), never the raw Q&A log.
- See skill `toolkit-memory` for the full contract — this skill defers to it.

## Anti-Patterns

- Dumping a list of questions in one turn instead of one at a time.
- Following a fixed script instead of adapting to answers.
- Being harsh rather than constructive — demoralizing the author kills the plan.
- Grinding past the point where questions add value ("when to stop" ignored).
- Accepting "we'll figure it out later" for a *blocking* unknown.
- Treating praise as the goal — a grill that finds nothing on a green plan was too soft.
- Ending with a verdict but no written risks list.

## Related Skills

- `superpowers-brainstorm` — the idea stage that precedes a grillable plan.
- `spec-driven-development` — where the grilled spec/plan becomes gated and approved.
- `council` — adversarial verdict between options, when a go/no-go is needed.
- `santa-method` — adversarial check of a finished artifact.
- `toolkit-memory` — the shared memory and token-economy protocol.
