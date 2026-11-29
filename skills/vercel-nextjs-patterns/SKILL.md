---
name: vercel-nextjs-patterns
description: Внедряет лучшие практики и оптимизацию Next.js App Router — server/client компоненты, кэш и ревалидацию, стриминг, route handlers и server actions, metadata/SEO, next/image и next/font, Core Web Vitals и runtime edge/node; используйте при разработке или ревью Next.js-приложения. Триггеры: «оптимизируй Next.js», «server или client компонент», «настрой кэш и ревалидацию», «улучши Core Web Vitals», "Next.js App Router", "server actions", "ISR revalidate", "LCP INP CLS".
metadata:
  origin: community
  adapted-from: vercel-labs/agent-skills
  toolkit: global-ai-development-toolkit
---

# Vercel Next.js Patterns

Apply Next.js App Router best practices: default to server components, cache and revalidate deliberately, stream for perceived speed, and keep Core Web Vitals within budget.

This is the **Next.js-specific layer**: routing, RSC boundaries, caching, server actions, and rendering strategy. Generic component behavior lives in `vercel-react-patterns`; do not duplicate its rules here.

## When to Activate

Use when the user wants to:

- Decide server vs client components and place `"use client"` correctly
- Configure data fetching, caching, and revalidation (ISR / on-demand)
- Add streaming, Suspense boundaries, and loading UIs
- Write route handlers or server actions safely
- Fix metadata/SEO, images, fonts, or Core Web Vitals
- Choose edge vs node runtime

Trigger phrases: "оптимизируй Next.js", "server или client компонент", "настрой кэш и ревалидацию", "улучши Core Web Vitals", "Next.js App Router", "server actions", "ISR revalidate".

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| Pure React (Vite/Remix) component review | `vercel-react-patterns` |
| Visual style, palette, tokens | `ui-design-intelligence` |
| Only WCAG audit of a page | `accessibility` skill |
| Non-Next.js framework (Nuxt, SvelteKit) | framework-specific patterns skill |
| Build/tooling perf of the bundler itself | `nextjs-turbopack` |

## Workflow

### Phase 1 — Audit the app shell

Inspect `app/` layout, routes, and data boundaries. Identify where `"use client"` currently sits and where data is fetched. Read only relevant route files.

### Phase 2 — Client/Server decision tree

```
Does it need state/effects/browser APIs/event handlers?
├─ No ──────────────────────────────► Server Component (default)
└─ Yes
   └─ Can the boundary be pushed to a leaf?
      ├─ Yes → keep the page server; wrap only the interactive leaf in "use client"
      └─ No  → mark the smallest possible subtree "use client"
```

Rules: default to server; push `"use client"` to leaves; never mark a layout client just to pass a handler; pass server data down as props/serializable values.

### Phase 3 — Data fetching, caching & revalidation

- Fetch directly in server components (no `useEffect`).
- Choose a caching mode per route explicitly:
  - Static (default) — build-time, no options.
  - `export const revalidate = 60` — time-based ISR.
  - `fetch(url, { cache: "no-store" })` — always fresh (dynamic).
  - `next: { revalidate: 60, tags: ["posts"] }` — tag-based.
- Revalidate on demand after mutations: `revalidatePath("/posts")` / `revalidateTag("posts")`.
- Deduplicate with React `cache()`; parallelize independent fetches with `Promise.all`.
- Never cache per-user data; keep it dynamic.

```tsx
// Server Component
async function getPosts() {
  const res = await fetch("https://api.example.com/posts", {
    next: { revalidate: 60, tags: ["posts"] },
  });
  if (!res.ok) throw new Error("Failed to load posts");
  return res.json();
}
```

### Phase 4 — Streaming & Suspense

- Wrap slow, independent sections in `<Suspense fallback={<Skeleton />}>`.
- Add `loading.tsx` per route segment for instant navigation feedback.
- Render static shell first; stream data-driven parts.
- Avoid `await` at the top of a page when it blocks the whole tree.

### Phase 5 — Route handlers & server actions

- `route.ts` for webhooks/API; validate input with a schema (Zod).
- Server actions (`"use server"`) for mutations; always re-check authorization server-side.
- Return typed results; never leak stack traces or secrets.
- Use `redirect()`/`revalidatePath()` after successful mutations.

```ts
"use server";
export async function createPost(form: FormData) {
  const session = await auth();
  if (!session) throw new Error("Unauthorized");
  const data = schema.parse(Object.fromEntries(form));
  await db.post.create({ data });
  revalidateTag("posts");
}
```

### Phase 6 — Metadata, images & fonts

- Export `metadata` / `generateMetadata` for title, description, canonical, OpenGraph.
- Use `next/image` for every raster image: set `width`/`height` (or `fill`), `sizes`, and `priority` on the LCP image.
- Load fonts with `next/font` (self-hosted, `display: "swap"`) to avoid layout shift.
- Add `metadataBase` to avoid duplicate-prefix warnings.

### Phase 7 — Core Web Vitals targets

| Metric | Target | Tactics |
| --- | --- | --- |
| LCP | < 2.5s | `priority` hero image, server-render, preload, CDN |
| INP | < 200ms | fewer client components, defer work, `useTransition` |
| CLS | < 0.1 | `next/font`, image dimensions, reserve space for ads/embeds |
| TTFB | low | edge/node caching, avoid blocking data on the shell |

### Phase 8 — Runtime, bundle & measurement

- Edge runtime for geo/low-latency, cache-friendly logic; node runtime for native deps, DB drivers, heavy crypto.
- Dynamic-import heavy client widgets; check the bundle for accidental server code in the client.
- Analyze with `@next/bundle-analyzer`; set a budget and fail CI on regressions.

### Perf checklist

- [ ] `"use client"` only on leaves
- [ ] Caching mode explicit per route
- [ ] Slow sections streamed with `<Suspense>` + `loading.tsx`
- [ ] LCP image uses `priority` + `sizes`
- [ ] Fonts via `next/font`
- [ ] No per-user data cached
- [ ] Metadata + OpenGraph set
- [ ] Bundle analyzed; heavy widgets lazy-loaded

## Output Format

```markdown
# Next.js Review: <route/area>

## Boundary Map
| Component | server/client | Why |

## Caching
| Route | Mode (static/ISR/dynamic) | Tags | Revalidation |

## Findings
| # | Rule | File:line | Issue | Fix |

## Core Web Vitals Plan
- LCP / INP / CLS actions

## Diff Plan
1. <ordered change>
```

## Memory & Token Protocol

At start, read `.aidt/PROJECT-CONTEXT.md` and `.aidt/STATE.md` (Glob/Read) to inherit the Next.js version, router, data layer, and hosting target rather than re-detecting them. Store rendering-strategy and caching decisions (per-route cache mode, revalidation tags, edge vs node) as entries in `.aidt/DECISIONS.md`. Keep loaded summaries ≤150 words; use targeted reads. Never persist secrets, env values, or credentials. The full `.aidt/` protocol and fallback paths are defined in skill `toolkit-memory`; defer to it.

## Anti-Patterns

- Marking a whole page/layout `"use client"` to use one handler.
- `useEffect` data fetching in client components when a server fetch would do.
- Caching per-user or authenticated responses.
- Blocking the entire page on one slow `await` instead of streaming.
- Unvalidated server actions and missing server-side auth checks.
- `<img>` instead of `next/image`; missing dimensions → CLS.
- Web fonts without `next/font` → flash + layout shift.
- Serializing non-serializable values across the RSC boundary.
- Edge runtime with Node-only dependencies.

## Related Skills

- `vercel-react-patterns` — rules for the client components this skill isolates
- `ui-design-intelligence` — design tokens feeding the UI
- `accessibility` — WCAG 2.2 AA on rendered pages
- `nextjs-turbopack` — build/dev server performance with Turbopack
- `toolkit-memory` — the `.aidt/` memory protocol this skill defers to
