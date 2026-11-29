---
name: diagram-design
description: Создаёт диаграммы редакционного качества как самодостаточные HTML+SVG артефакты (встроенный SVG без внешних зависимостей) со строгой сеткой, типографикой и доступной палитрой, с экспортом в PNG/SVG; используйте вместо «Mermaid-слопа», когда диаграмма должна выглядеть профессионально. Триггеры: «нарисуй диаграмму», «сделай схему архитектуры», «timeline/gantt/quadrant», «экспортируй диаграмму», "diagram", "architecture diagram", "inline SVG", "export PNG".
metadata:
  origin: community
  adapted-from: cathrynlavery/diagram-design
  toolkit: global-ai-development-toolkit
---

# Diagram Design

Produce editorial-quality diagrams as self-contained HTML+SVG artifacts — clean grids, deliberate typography, accessible color — instead of default Mermaid output.

This is the **high-craft diagram layer**. It favors figures that could sit in a report or slide deck. Rough internal docs where speed beats polish can stay in Mermaid (see the note below).

## When to Activate

Use when the user wants to:

- Turn a concept, architecture, or process into a presentation-grade diagram
- Build flow, sequence, state, ERD, C4/architecture, timeline, gantt, quadrant, funnel, pyramid, Venn, mindmap, kanban, swimlane, org chart, or network diagrams
- Export a diagram to PNG/SVG for a deck, README, or doc
- Upgrade an existing Mermaid diagram into a polished inline-SVG figure

Trigger phrases: "нарисуй диаграмму", "сделай схему архитектуры", "timeline/gantt/quadrant", "экспортируй диаграмму", "diagram", "architecture diagram", "inline SVG", "export PNG".

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| Quick throwaway sketch in a PR/issue comment | Mermaid (see "Mermaid fallback") |
| Data charts (bars, lines, scatter) | `build-web-data-visualization` skills |
| UML with a strict toolchain/codegen | `uml-and-software-architecture-visualization` |
| Full slide deck | `frontend-slides` |
| Editing an existing raster image | `trae-design` image-edit skills |

## Workflow

### Phase 1 — Story first

Define the one message the diagram must land in 5 seconds:

- **Subject** — what system/process is shown?
- **Takeaway** — the single point a reader should get.
- **Scope** — what is deliberately excluded.

If the takeaway is fuzzy, the diagram type is wrong. Never start from shapes.

### Phase 2 — Choose the diagram type

| Need | Type |
| --- | --- |
| Ordered steps, decisions | Flowchart |
| Message passing over time | Sequence |
| Lifecycle transitions | State machine |
| Entities + relations | ERD |
| System structure/levels | Architecture / C4 |
| Chronology | Timeline |
| Schedule with durations | Gantt |
| 2×2 positioning | Quadrant |
| Conversion stages | Funnel |
| Hierarchy / rank | Pyramid |
| Set overlap | Venn |
| Idea branches | Mindmap |
| Work in columns | Kanban |
| Cross-role process | Swimlane |
| Reporting lines | Org chart |
| Nodes + connections | Network |

### Phase 3 — Compose on a grid

- Base grid: 8px; align every box edge and label baseline to it.
- Canvas: fixed `viewBox` (e.g. `0 0 960 600`) so it scales cleanly.
- Whitespace: padding ≥ 24px inside boxes; ≥ 48px between groups.
- Stroke weights: 1px connectors, 1.5–2px borders, consistent everywhere.
- Label hierarchy: title (18–24px bold) → node label (13–14px) → caption (11px muted).
- Arrows: orthogonal (elbow) routing; keep arrowheads identical; avoid crossings.
- Legend: include one when >3 colors carry meaning.

### Phase 4 — Style with the design system

Pull typography, palette, and spacing from the project design system (or `ui-design-intelligence` tokens). Every color pair — text on fill, text on canvas — must meet **WCAG 2.2 AA** (4.5:1 body, 3:1 large). Encode meaning in *both* color and shape/label so colorblind readers are covered.

### Phase 5 — Build the self-contained artifact

No external CSS/JS/fonts. Inline SVG inside one HTML file with an embedded `<style>`. Use system font stacks so the file renders offline.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <title>System Overview</title>
  <style>
    :root { --ink:#111; --muted:#5b6472; --line:#c7ccd6; --accent:#2563eb; --bg:#fff; }
    body { margin:0; background:var(--bg); font:14px/1.5 system-ui, sans-serif; color:var(--ink); }
    .fig { padding:32px; }
    svg { width:100%; height:auto; display:block; }
    .box { fill:#fff; stroke:var(--line); stroke-width:1.5; }
    .box--accent { stroke:var(--accent); stroke-width:2; }
    .label { font-size:13px; fill:var(--ink); }
    .caption { font-size:11px; fill:var(--muted); }
    .edge { stroke:var(--line); stroke-width:1; fill:none; marker-end:url(#arrow); }
    @media (prefers-color-scheme: dark) {
      :root { --ink:#f2f4f8; --muted:#9aa3b2; --line:#39414f; --bg:#0f1115; }
      .box { fill:#161a20; }
    }
  </style>
</head>
<body>
  <figure class="fig">
    <svg viewBox="0 0 960 600" role="img" aria-labelledby="fig-title fig-desc">
      <title id="fig-title">System Overview</title>
      <desc id="fig-desc">Client calls the API, which reads the database.</desc>
      <defs>
        <marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5"
                markerWidth="7" markerHeight="7" orient="auto-start-reverse">
          <path d="M0,0 L10,5 L0,10 z" fill="#c7ccd6" />
        </marker>
      </defs>
      <rect class="box box--accent" x="64" y="64" width="200" height="72" rx="10" />
      <text class="label" x="164" y="106" text-anchor="middle">Client</text>
      <rect class="box" x="384" y="64" width="200" height="72" rx="10" />
      <text class="label" x="484" y="106" text-anchor="middle">API</text>
      <line class="edge" x1="264" y1="100" x2="384" y2="100" />
    </svg>
    <figcaption class="caption">Figure 1 — request flow, simplified.</figcaption>
  </figure>
</body>
</html>
```

### Phase 6 — Export

- `/export-diagram` — render the HTML to PNG (2× for retina) and SVG; drop files next to the source.
- `/import-mermaid` — convert a Mermaid definition into the inline-SVG artifact.
- `/import-plantuml` — convert PlantUML into the inline-SVG artifact.

### Phase 7 — Ask for review

Present the artifact and ask: does it land the takeaway in 5 seconds? Fix layout before shipping.

### Mermaid fallback

Use **Mermaid** only for rough internal docs, PR/issue comments, and fast drafts where editability matters more than craft. Do not use Mermaid for external-facing figures — default output reads as generic.

## Output Format

```markdown
# Diagram: <title>

**Type:** <flow | sequence | ...>
**Takeaway:** <one line>

- Artifact: `<slug>.html` (inline SVG, self-contained)
- Exports: `<slug>.png`, `<slug>.svg`

## Notes
- Grid 8px · stroke 1/1.5px · WCAG 2.2 AA verified
- Legend: <colors → meaning>
```

## Memory & Token Protocol

At start, read `.aidt/PROJECT-CONTEXT.md` and `.aidt/STATE.md` (Glob/Read) to reuse the project palette, fonts, and naming instead of re-asking. Persist reusable diagram conventions (grid, palette, stroke scale, legend rules) as one entry in `.aidt/DECISIONS.md`, and keep generated `.html`/`.svg` sources under the repo, not in memory. Keep loaded summaries ≤150 words; read only the referenced design tokens. Never store secrets or large binaries. The full `.aidt/` protocol and fallbacks are defined in skill `toolkit-memory`; defer to it.

## Anti-Patterns

- Default Mermaid output for external-facing figures.
- Starting from shapes before the takeaway is defined.
- Blended stroke weights, off-grid boxes, inconsistent arrowheads.
- Meaning carried by color alone.
- Contrast below 4.5:1 / 3:1 on text.
- External CSS/JS/fonts that break offline rendering.
- Missing `<title>`/`<desc>` (fails screen readers).
- Overloaded canvases with no whitespace or grouping.

## Related Skills

- `ui-design-intelligence` — tokens (palette, type, spacing) feeding the figure
- `accessibility` — contrast and screen-reader verification
- `frontend-slides` — placing exported figures into decks
- `build-web-data-visualization` — for data charts, not diagrams
- `toolkit-memory` — the `.aidt/` memory protocol this skill defers to
