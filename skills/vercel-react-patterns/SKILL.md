---
name: vercel-react-patterns
description: Проверяет и внедряет лучшие практики и производительность React — композицию компонентов, состояние, реконсиляцию, корректность хуков, data fetching, виртуализацию списков, размер бандла и a11y; используйте при написании или ревью React-кода. Триггеры: «проверь React-компонент», «оптимизируй ререндеры», «правила хуков», «разделить бандл», "react best practices", "component review", "hooks deps", "memoization", "performance".
metadata:
  origin: community
  adapted-from: vercel-labs/agent-skills (react-best-practices)
  toolkit: global-ai-development-toolkit
---

# Vercel React Patterns

Enforce React best practices across component design, state, rendering, hooks, data fetching, lists, bundle size, and accessibility — with concrete, measurable rules and code examples.

This is the **React rulebook**: it applies a fixed set of rules to any React codebase (Vite, Next.js client components, Remix) and flags violations. It is not a Next.js-specific skill (`vercel-nextjs-patterns`) and not a design-system generator (`ui-design-intelligence`).

## When to Activate

Use when the user wants to:

- Write or review React components against best practices
- Diagnose re-render storms, stale closures, or hook dependency bugs
- Reduce client bundle size or split heavy routes/widgets
- Improve list performance with virtualization
- Audit React accessibility and semantic markup

Trigger phrases: "проверь React-компонент", "оптимизируй ререндеры", "правила хуков", "раздели бандл", "react best practices", "component review", "hooks deps", "memoization".

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| Server/Client component split, routing, caching | `vercel-nextjs-patterns` |
| Only WCAG compliance of a finished screen | `accessibility` skill |
| Vue / Svelte / Angular code | framework-specific patterns skill |
| Deciding visual style, palette, tokens | `ui-design-intelligence` |
| Non-React performance (build, Node) | `typescript-patterns` / profiling tools |

## Workflow

### Phase 1 — Scan

Locate components (`Glob` for `**/*.tsx`), identify state ownership, data flow, and list-heavy views. Read only files relevant to the task (offset/limit), never the whole tree.

### Phase 2 — Apply the 8-category rulebook

**1. Component design & composition**
1. One responsibility per component; keep files under ~150 lines.
2. Compose via `children`/slots, never inheritance or render-prop soup.
3. One component per file; prefer named exports.
4. Colocate styles, tests, and stories next to the component.
5. Pass `children` instead of drilling content props through layers.
6. Replace boolean-prop explosions (`isPrimary/isGhost/isDanger`) with a `variant` enum.
7. Separate container (data) from presentational (view) components.
8. Extract repeated JSX into components, not local functions calling hooks.

**2. State management**
9. Derive, don't duplicate — compute values in render instead of mirroring in state.
10. Keep state at the lowest common owner (colocate; lift only when truly shared).
11. Use `useReducer` when 2+ fields change together.
12. Reset subtree state with a `key`, not effect-driven syncing.
13. Never mirror props in state.
14. Use the URL as state for shareable/filterable views.
15. Prefer uncontrolled inputs + `FormData` for simple forms.
16. Reserve context for low-frequency cross-cutting values.

**3. Rendering & reconciliation**
17. Stable unique `key`; never array index for reorderable lists.
18. Memoize only when measured — no speculative `useMemo`/`useCallback`/`memo`.
19. Avoid inline object/array literals in effect dependencies.
20. Never define components inside other components.
21. Keep render pure — no side effects, no `Date.now()` in render.
22. Do not call `setState` during render.
23. Use fragments to avoid extra DOM nodes.
24. Split large trees so a state update re-renders only the affected subtree.

**4. Hooks correctness**
25. Rules of Hooks: call at top level only, never conditionally.
26. Complete, honest dependency arrays — no lying with `[]`.
27. Custom hooks start with `use` and return stable shapes.
28. Every subscription/timer/abort has a cleanup.
29. Use refs / `useEffectEvent` for non-reactive handlers.
30. Do not use effects to derive data that render can compute.
31. Guard async effects with an `ignore`/`AbortController` flag.
32. Use `useSyncExternalStore` for external stores, not manual subscriptions.

**5. Data fetching & Suspense**
33. Fetch at the highest sensible boundary to avoid request waterfalls.
34. Prefer a data library (React Query / SWR / RSC) over hand-rolled `useEffect` fetches.
35. Treat loading, error, and empty as first-class states.
36. Cancel or ignore stale responses (race conditions).
37. Cache and dedupe; do not refetch on every render.
38. Prefer server loaders / RSC for initial data.

**6. Lists & virtualization**
39. Virtualize lists beyond ~100 rows (`react-window`, `@tanstack/virtual`).
40. Paginate or window large datasets server-side.
41. Memoize row components so scrolling doesn't re-render all rows.
42. Keep row render cheap — no heavy formatting in render.
43. Use CSS `content-visibility: auto` for long static lists.
44. Fix row height to prevent layout shift.

**7. Bundle size & code splitting**
45. `React.lazy` + `Suspense` for routes and heavy widgets.
46. Import only what you use (tree-shake-friendly named imports).
47. Lazy-load below-the-fold content and modals.
48. Prefer lightweight dependencies; check the size delta before adding one.
49. Dynamic-import heavy libs (charts, editors, maps, date pickers).
50. Run a bundle visualizer and set a size budget in CI.

**8. Accessibility & semantics**
51. Use semantic elements (`button`, `nav`, `main`, `ul`) over `div`+`onClick`.
52. Every interactive element has an accessible name.
53. Move focus on route change and when opening/closing modals.
54. Custom widgets must be keyboard-operable (arrows/Enter/Escape).
55. Reach for `aria-*` only when native semantics can't express it.
56. Respect `prefers-reduced-motion`.
57. Never remove focus outlines without a visible replacement.
58. Bind labels and error text to inputs via `id`/`htmlFor`/`aria-describedby`.

### Phase 3 — Review checklist

- [ ] No array-index keys on reorderable lists
- [ ] No components declared inside components
- [ ] Effect deps complete; each effect has cleanup where needed
- [ ] Derived values computed, not stored
- [ ] Large lists virtualized
- [ ] Routes/heavy widgets code-split
- [ ] Loading/error/empty states present
- [ ] Semantic elements + accessible names + focus management

### Phase 4 — Fix and re-measure

Apply fixes in small, reviewable diffs. When the rule was "memoize only when measured", prove the win with the React Profiler before keeping it.

```tsx
// Bad: new function each render breaks memoized child
<Item onClick={() => select(item.id)} />

// Good: stable handler
const select = useCallback((id: string) => setSelected(id), []);
<Item onClick={select} id={item.id} />

// Bad: derived state duplicated
const [full, setFull] = useState(first + " " + last);
// Good: derive in render
const full = `${first} ${last}`;
```

## Output Format

```markdown
# React Review: <scope>

## Findings (by severity)
| # | Rule | Category | File:line | Issue | Fix |

## Performance
- Re-renders / waterfalls / bundle findings + measured evidence

## Accessibility
- Semantic / focus / naming issues

## Diff Plan
1. <ordered, minimal change>
```

## Memory & Token Protocol

At start, read `.aidt/PROJECT-CONTEXT.md` and `.aidt/STATE.md` (via Glob/Read) to inherit stack, React version, and conventions instead of re-detecting them. Record recurring violations and accepted trade-offs (e.g. "memoization deliberately skipped — measured") as one entry in `.aidt/DECISIONS.md`. Keep loaded summaries ≤150 words and inspect files with targeted offset/limit reads. Never persist secrets or raw source dumps. The full `.aidt/` protocol, word caps, and read-only fallbacks live in skill `toolkit-memory`; defer to it.

## Anti-Patterns

- Premature `useMemo`/`useCallback`/`memo` without a measured win.
- Prop drilling through 4+ layers instead of composition or a narrow context.
- Giant components mixing data fetching, business logic, and view.
- Syncing props to state with effects; using effects for derived data.
- Array-index keys on sortable/filterable lists.
- `useEffect` fetches with no cancellation and no error/empty states.
- Rendering 1000+ unvirtualized rows.
- `div`-with-onClick instead of real buttons; missing focus handling.
- Importing an entire library to use one function.

## Related Skills

- `vercel-nextjs-patterns` — App Router split, caching, RSC data flow
- `ui-design-intelligence` — the design system the components implement
- `accessibility` — deeper WCAG 2.2 AA audit
- `typescript-patterns` — typing the props/state these rules assume
- `toolkit-memory` — the `.aidt/` memory protocol this skill defers to
