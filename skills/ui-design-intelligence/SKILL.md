---
name: ui-design-intelligence
description: Генерирует связную UI-дизайн-систему — стиль, палитру с семантикой, типографику, дизайн-токены и UX-чеклист с a11y — и передаёт её в реализацию; используйте перед вёрсткой или редизайном, когда нужна цельная визуальная система, а не разрозненные решения. Триггеры: «создай дизайн-систему», «подбери палитру и шрифты», «выбери стиль UI», «нужны дизайн-токены», "design system", "color palette", "font pairing", "design tokens".
metadata:
  origin: community
  adapted-from: nextlevelbuilder/ui-ux-pro-max-skill
  toolkit: global-ai-development-toolkit
---

# UI Design Intelligence

Generate a coherent UI design system — style direction, palette, typography, tokens, and UX rules — then apply it consistently to screens and components.

This is the **design-intelligence layer**: it decides *what the interface should look like and why* before a single component is built. It produces the reusable system; per-screen accessibility audits and code implementation are downstream concerns.

## When to Activate

Use when the user wants to:

- Create or pick a visual style direction / design system for a product
- Generate a color palette with semantic roles, or a heading+body font pairing
- Define design tokens (spacing, radius, shadow, motion) ready for implementation
- Redesign an existing UI toward a coherent look and feel
- Check a UI against UX guidelines (hierarchy, states, affordances, responsive)

Trigger phrases: "создай дизайн-систему", "подбери палитру и шрифты", "выбери стиль UI", "нужны дизайн-токены", "design system", "color palette", "font pairing", "design tokens".

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| Auditing one screen for WCAG-only compliance | `accessibility` skill |
| Implementing an already-decided design in React | `vercel-react-patterns` |
| Building page structure/layout in code | `frontend-patterns` |
| Producing a one-off image or graphic asset | `trae-design` graphic skills |
| Choosing brand voice, naming, narrative | `brand-voice` |
| Designing a diagram, not an app UI | `diagram-design` |

## Workflow

### Phase 1 — Gather requirements

Collect a minimal brief before designing. Ask at most 3 questions; infer the rest from the codebase.

- **Audience** — who uses this, on what device, at what density?
- **Brand** — existing logo colors, mandated fonts, tone (playful / corporate / editorial)?
- **Tone** — calm, energetic, technical, luxurious?
- **Must-have screens** — the 3–5 screens that define the product.
- **Constraints** — target stack, RTL, dark mode, design-token format.

Checklist: audience ☐ brand ☐ tone ☐ must-have screens ☐ stack ☐ dark mode ☐.

### Phase 2 — Choose a style direction

Select ONE direction from the catalog; do not blend two. Reference dimensions from the source project (`nextlevelbuilder/ui-ux-pro-max-skill`): **80+ styles, 190+ palettes, 70+ font pairings, 140+ UX guidelines, 20+ stacks**. Its `search.py --design-system "<brief>"` matches a style + palette + font pairing + UX rules in one pass; it supports **Trae** as a target IDE.

| Style | Feel | Fits |
| --- | --- | --- |
| Minimal Swiss | precise, quiet | dashboards, docs, B2B |
| Neobrutalism | loud, raw borders | marketing, indie products |
| Glassmorphism | layered, translucent | media, hero sections |
| Editorial | type-led, magazine | content, publishing |
| Material | structured, elevated | Android, cross-platform |
| Fluent | soft, depth | Windows, productivity |
| Retro-Terminal | mono, green-on-black | dev tools, CLIs |
| Playful | rounded, bright | consumer, education |

### Phase 3 — Palette (hex + semantic roles)

Define raw ramps first, then map semantic roles on top. Never ship raw hex in components — components consume roles.

- Brand ramp: `50 · 100 · 300 · 500 · 700 · 900`
- Neutrals: `0 · 50 · 100 · 300 · 600 · 900 · 1000`
- Status: success / warning / danger / info
- **Contrast:** every text/background pair must hit **WCAG 2.2 AA** (4.5:1 body, 3:1 large ≥24px or ≥19px bold). Verify, do not assume.

### Phase 4 — Typography pairing

Pick a heading font (personality) + body font (legibility). Define scale, weights, line-height.

- Scale (rem): `0.875 · 1 · 1.25 · 1.5 · 2 · 2.75 · 3.5`
- Line-height: `tight 1.15` (headings) · `normal 1.5` (body) · `relaxed 1.75` (long copy)
- Weights: `400 regular · 500 medium · 700 bold` — no more than 3.
- Limit to 2 typefaces; load via `next/font` / self-host to avoid FOUT/CLS.

### Phase 5 — Tokens (spacing, radius, shadow, motion)

- Spacing: 4px base — `4 · 8 · 12 · 16 · 24 · 32 · 48 · 64`
- Radius: `sm 6px · md 10px · lg 16px · full 9999px`
- Shadow: 2–3 steps only; avoid random shadows.
- Motion: durations `120ms · 200ms · 320ms`, standard easing `cubic-bezier(.2,0,0,1)`, respect `prefers-reduced-motion`.

### Phase 6 — UX guidelines checklist

- **Hierarchy** — one primary action per view; size/weight/color rank in that order.
- **Affordances** — interactive elements look interactive; hover/press/focus distinct.
- **States** — every async surface has loading, empty, error, and success states.
- **Feedback** — actions confirm within 100ms (optimistic or spinner).
- **Responsive** — breakpoints `480 · 768 · 1024 · 1280`; design mobile-first.
- **Cognitive laws** — Fitts (big targets), Hick (few choices), Miller (chunk to ≤7).
- **Forms** — labels visible, errors inline, no placeholder-only labels.
- **A11y** — focus visible, target size ≥24×24px (AA), skip-link, `aria-live` for updates.

### Phase 7 — Component specs

For each must-have component specify: purpose, anatomy, variants, sizes, states (default/hover/focus/active/disabled/loading/error), token bindings, and a11y notes.

### Phase 8 — Hand-off to implementation

Emit tokens as JSON + CSS variables, list component specs, and hand to `vercel-react-patterns` / `vercel-nextjs-patterns` for coding.

`design-tokens.json` skeleton:

```json
{
  "meta": { "style": "minimal-swiss", "wcag": "2.2-AA" },
  "color": {
    "brand":   { "500": "#2563eb", "700": "#1d4ed8" },
    "neutral": { "0": "#ffffff", "100": "#f5f5f5", "900": "#111111" },
    "semantic": {
      "bg": "{color.neutral.0}", "fg": "{color.neutral.900}",
      "primary": "{color.brand.500}", "border": "{color.neutral.100}",
      "success": "#16a34a", "warning": "#d97706", "danger": "#dc2626"
    }
  },
  "type": {
    "font-heading": "'Inter Tight', system-ui, sans-serif",
    "font-body": "'Inter', system-ui, sans-serif",
    "scale": { "base": "1rem", "lg": "1.25rem", "xl": "1.5rem", "2xl": "2rem" },
    "leading": { "tight": "1.15", "normal": "1.5" }
  },
  "space": { "1": "4px", "2": "8px", "4": "16px", "6": "24px", "8": "32px" },
  "radius": { "sm": "6px", "md": "10px", "lg": "16px", "full": "9999px" },
  "shadow": { "sm": "0 1px 2px rgba(0,0,0,.06)", "md": "0 4px 12px rgba(0,0,0,.08)" },
  "breakpoints": { "sm": "480px", "md": "768px", "lg": "1024px", "xl": "1280px" }
}
```

CSS variables:

```css
:root {
  --color-bg: #ffffff;
  --color-fg: #111111;
  --color-primary: #2563eb;
  --color-border: #f5f5f5;
  --font-heading: "Inter Tight", system-ui, sans-serif;
  --font-body: "Inter", system-ui, sans-serif;
  --step-base: 1rem;
  --leading-normal: 1.5;
  --space-4: 16px;
  --radius-md: 10px;
  --shadow-md: 0 4px 12px rgba(0, 0, 0, 0.08);
}
@media (prefers-color-scheme: dark) {
  :root { --color-bg: #0b0b0c; --color-fg: #f5f5f5; --color-border: #1f1f22; }
}
```

## Output Format

```markdown
# Design System: <product>

**Style:** <direction> — <one-line rationale>
**Audience / tone:** <...>

## Palette
| Role | Hex | Use | Contrast vs bg |
| --- | --- | --- | --- |

## Typography
| Role | Font | Size | Weight | Line-height |

## Tokens
- Spacing / Radius / Shadow / Motion: <values>
- Tokens file: `design-tokens.json` + `tokens.css`

## UX Checklist
- [x] hierarchy  - [x] states  - [x] responsive  - [x] a11y

## Component Specs
### <Component>
- Purpose / Anatomy / Variants / States / Tokens / A11y

## Hand-off
- Next: implement with `vercel-react-patterns` / `vercel-nextjs-patterns`
```

## Memory & Token Protocol

At start, load `.aidt/PROJECT-CONTEXT.md` and `.aidt/STATE.md` via Glob/Read to inherit brand, stack, and constraints — never re-scan the repo for these. Persist the resulting system to `.aidt/DECISIONS.md` (style + palette + font choices, with rejected alternatives) and drop `design-tokens.json` under `.aidt/` for reuse. Keep every loaded summary ≤150 words; do not read whole source files to answer a design question. Never store secrets or raw asset binaries. Full protocol, word caps, and fallback paths are defined in skill `toolkit-memory`; defer to it.

## Anti-Patterns

- Blending two style directions → incoherent UI.
- Inventing raw hex in components instead of consuming semantic tokens.
- Shipping a palette without verifying 4.5:1 / 3:1 contrast.
- More than 2 typefaces, or weights that were never specified.
- Designing only the happy path — no empty/loading/error states.
- Random shadows and one-off spacing values that bypass the scale.
- Ignoring focus visibility and minimum target size.
- Producing a full system when the user only asked to implement an existing one.

## Related Skills

- `accessibility` — WCAG 2.2 AA audit of the produced UI
- `vercel-react-patterns` — component implementation best practices
- `vercel-nextjs-patterns` — App Router implementation, fonts, images
- `diagram-design` — editorial diagrams styled with the same tokens
- `toolkit-memory` — the `.aidt/` memory protocol this skill defers to
