---
name: docs-pptx
description: Создаёт, редактирует и читает презентации PowerPoint (.pptx) через python-pptx и правку сырого OOXML — мастер-темы, макеты, заметки докладчика, нативные диаграммы, изображения и таблицы. Используйте при запросах «сделай презентацию», «создай слайды», «отредактируй pptx», «добавь диаграмму в слайды» и на английском «build a deck», «create slides», «edit pptx», «add a chart to slides».
metadata:
  origin: community
  adapted-from: anthropics/skills (Apache-2.0)
  toolkit: global-ai-development-toolkit
---

# docs-pptx

Build, edit, and inspect PowerPoint decks. Use `python-pptx` for everything it can express
(layouts, text, tables, images, native charts, notes), and drop to raw OOXML only for the
few things it cannot (theme color surgery, custom slide masters, exact shape geometry).
Always **read/inspect an existing deck before editing** it and **re-open the saved file**
to validate that it still parses.

## When to Activate

- The user asks for a presentation, slide deck, or "slides" (`.pptx`).
- You must add or replace slides, bullet content, images, tables, or charts in an existing deck.
- You must extract text, speaker notes, or chart data from a `.pptx` the user supplied.
- You must restyle a deck consistently (fonts, palette, one idea per slide).
- The user supplies a corporate `.pptx` template to follow.

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| Editable Word document, not slides | `docs-docx` |
| Tabular data / spreadsheet deliverable | `docs-xlsx` |
| Fixed-layout printable output / report | `docs-pdf` |
| HTML/animated web slides | `frontend-slides` |
| Diagram-heavy architecture visuals | `build-web-data-visualization` skills |
| Just unpacking gradients of a theme without content | raw OOXML only, no skill needed |

## Workflow

### 1. Inspect before you write

Never blind-edit. Open the file and enumerate what exists:

```python
from pptx import Presentation
from pptx.util import Emu

prs = Presentation("existing.pptx")
print("size:", Emu(prs.slide_width).inches, "x", Emu(prs.slide_height).inches)
for i, slide in enumerate(prs.slides):
    parts = [f"{sh.shape_type}:'{sh.name}'" for sh in slide.shapes]
    print(i, slide.slide_layout.name, "|", ", ".join(parts))
    if slide.has_notes_slide:
        print("   notes:", slide.notes_slide.notes_text_frame.text[:80])
```

For a fast text-only read of an unknown deck, use `markitdown`:

```python
from markitdown import MarkItDown
print(MarkItDown().convert("existing.pptx").text_content[:2000])
```

### 2. Create a deck with a master theme and layouts

Prefer a template (`Presentation("corporate.pptx")`) so the master theme, fonts, and logo
are inherited. With no template, `Presentation()` gives a 4:3 default with 11 layouts;
`slide_layouts[0]` is Title, `[1]` is Title+Content, `[5]` is Title Only.

```python
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.chart.data import CategoryChartData
from pptx.enum.chart import XL_CHART_TYPE

prs = Presentation("corporate.pptx")          # inherits master theme + logo
ACCENT = RGBColor(0x1F, 0x6F, 0xB2)           # one accent for the whole deck

# Slide 1 — title
s1 = prs.slides.add_slide(prs.slide_layouts[0])
s1.shapes.title.text = "Q4 Revenue Review"
s1.placeholders[1].text = "Prepared by the Finance Team"

# Slide 2 — title + bullets
s2 = prs.slides.add_slide(prs.slide_layouts[1])
s2.shapes.title.text = "Highlights"
tf = s2.placeholders[1].text_frame
tf.text = "Revenue up 18% YoY"
for line in ["EMEA led growth", "Churn down to 2.1%", "New logo count: 42"]:
    p = tf.add_paragraph()
    p.text = line
    p.level = 0

# Slide 3 — native clustered-bar chart (no images, stays editable)
s3 = prs.slides.add_slide(prs.slide_layouts[5])
s3.shapes.title.text = "Revenue by Region"
data = CategoryChartData()
data.categories = ["EMEA", "APAC", "Americas"]
data.add_series("Q4", (12.4, 9.1, 15.7))
chart = s3.shapes.add_chart(
    XL_CHART_TYPE.COLUMN_CLUSTERED,
    Inches(1), Inches(1.6), Inches(8), Inches(4.5), data,
).chart
chart.has_legend = True
chart.series[0].format.fill.solid()
chart.series[0].format.fill.fore_color.rgb = ACCENT

# Slide 4 — table
s4 = prs.slides.add_slide(prs.slide_layouts[5])
s4.shapes.title.text = "Region Detail"
tbl = s4.shapes.add_table(4, 3, Inches(1), Inches(1.8), Inches(8), Inches(3)).table
for c, h in enumerate(["Region", "Revenue ($M)", "Churn (%)"]):
    tbl.cell(0, c).text = h
for r, row in enumerate(
    [["EMEA", "12.4", "2.1"], ["APAC", "9.1", "2.6"], ["Americas", "15.7", "1.8"]],
    start=1,
):
    for c, val in enumerate(row):
        tbl.cell(r, c).text = val

# Slide 5 — image + speaker notes
s5 = prs.slides.add_slide(prs.slide_layouts[5])
s5.shapes.title.text = "Pipeline Snapshot"
s5.shapes.add_picture("pipeline.png", Inches(1), Inches(1.8), width=Inches(6))
s5.notes_slide.notes_text_frame.text = "Mention the 3 large deals expected to close in January."

prs.save("revenue_review.pptx")
```

Line charts use `XL_CHART_TYPE.LINE_MARKERS`; pie charts use `XL_CHART_TYPE.PIE` (no axes,
legend default on). Prefer native charts over pasted images — they stay editable and crisp.

### 3. Edit an existing deck precisely

Decks are ZIP archives. Locate the exact slide, then edit it either via `python-pptx`
(preferred) or raw XML. To map slide index to XML part:

```python
from pptx import Presentation

prs = Presentation("existing.pptx")
target = prs.slides[2]                       # zero-based index of the slide you want
# python-pptx edits: find a text shape by name and replace its run text
for shape in target.shapes:
    if shape.has_text_frame and shape.name.startswith("Title"):
        shape.text_frame.paragraphs[0].runs[0].text = "Updated Title"
prs.save("existing.pptx")
```

When `python-pptx` lacks a feature, unzip and edit `ppt/slides/slideN.xml` directly, then
re-zip (content types first, uncompressed):

```python
import shutil, zipfile
from pathlib import Path

work = Path("unpacked")
shutil.rmtree(work, ignore_errors=True)
with zipfile.ZipFile("existing.pptx") as z:
    z.extractall(work)

theme = next((work / "ppt" / "theme").glob("theme1.xml"))
xml = theme.read_text(encoding="utf-8")
xml = xml.replace('<a:srgbClr val="4472C4"/>', '<a:srgbClr val="1F6FB2"/>')  # accent1
theme.write_text(xml, encoding="utf-8")

with zipfile.ZipFile("existing_themed.pptx", "w", zipfile.ZIP_DEFLATED) as z:
    z.write(work / "[Content_Types].xml", "[Content_Types].xml")
    for p in work.rglob("*"):
        if p.is_file() and p.name != "[Content_Types].xml":
            z.write(p, p.relative_to(work).as_posix())
```

### 4. Consistency rules (non-negotiable)

- **Palette:** one accent + greys; set `ACCENT` once and reuse the object everywhere.
- **Type:** one title font, one body font; mirror what the master defines.
- **Grid:** keep text within margins; align shapes to the same left edge and spacing.
- **One idea per slide:** if a slide has two messages, split it.
- **Speaker notes:** every non-title slide gets a 1–3 sentence note.

### 5. Review and export

Validate by re-opening the saved deck; if anything is broken, `Presentation(...)` raises.

```python
from pptx import Presentation
deck = Presentation("revenue_review.pptx")
assert len(deck.slides._sldIdLst) == 5
print("OK:", len(deck.slides), "slides")

# Export to PDF for review (LibreOffice must be on PATH)
# soffice --headless --convert-to pdf revenue_review.pptx
```

## Output Format

Present the deliverable as a short report plus the artifact path:

```markdown
## Deck: <title>
- File: <absolute path>.pptx
- Slides: <n> | Size: <w>x<h> in | Theme: <template or default>
- Layouts used: Title, Title+Content, Title Only
- Charts: <type> on slide <n> | Notes: <slides with notes>

### Slide outline
1. <title> — <one-line purpose>
2. ...

### Validation
- Re-opened with python-pptx: <ok? number of slides>
- Export: <pdf path, if produced>
```

## Memory & Token Protocol

- **Load:** before editing, read `.aidt/PROJECT-CONTEXT.md` and `.aidt/STATE.md` for deck
  conventions (brand palette, template path, slide size) — do not re-read the whole deck
  if `STATE.md` records its structure.
- **Save:** after producing a deck, append one line to `.aidt/CHANGELOG-AI.md` and record
  the deck path, slide count, and theme in `.aidt/STATE.md` (≤200 words).
- **Bounded:** never persist the full slide text; persist the outline and design tokens only.
- Defers to the `toolkit-memory` skill for the full load/save contract and secret-stripping rules.

## Anti-Patterns

- Editing `.pptx` with a plain text editor — it is a binary ZIP; use python-pptx or OOXML.
- Growing a deck by copying the previous slide and manually re-typing text — diff the XML instead.
- Pasting charts as screenshots when a native chart would stay editable.
- Adding a second accent color "just for this slide" — it breaks visual consistency.
- Cramming three messages into one slide.
- Skipping the re-open validation after a raw-XML edit (a malformed `<a:srgbClr>` silently corrupts the deck).
- Saving over the user's original file without a backup when only an edit was requested.

## Related Skills

- `docs-docx`, `docs-pdf`, `docs-xlsx` — sibling office document skills in this family.
- `frontend-slides` — HTML/animated slide format when a static `.pptx` is not required.
- `toolkit-memory` — the memory protocol this skill defers to.
- `/aidt` (presentation mode) — orchestrates deck production as a milestone-driven pipeline.
