---
name: docs-docx
description: Создаёт, редактирует и читает документы Word (.docx) через python-docx и правку сырого OOXML word/document.xml — стили заголовков, списки, таблицы, изображения, поле TOC, колонтитулы и параметры страницы. Используйте при запросах «сделай документ Word», «создай docx», «отредактируй docx», «добавь оглавление» и на английском «create a Word document», «edit docx», «add a table of contents», «generate a report docx».
metadata:
  origin: community
  adapted-from: anthropics/skills (Apache-2.0)
  toolkit: global-ai-development-toolkit
---

# docs-docx

Build and edit Word documents. Use `python-docx` for text, styles, tables, images,
headers/footers, and page setup; drop to raw OOXML (`word/document.xml`) for fields
(TOC, page numbers), advanced numbering, and style definitions python-docx cannot author.
Always **read the existing document and its styles before editing**, and **re-open the
result** to confirm it still parses.

## When to Activate

- The user asks for a Word document, report, contract, or memo (`.docx`).
- You must add sections, styled headings, lists, tables, or images to a `.docx`.
- You must insert a Table of Contents or a page-number field.
- You must apply a corporate template's styles to new content.
- You must extract structured text from a supplied `.docx`.

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| Slide deck, not a document | `docs-pptx` |
| Spreadsheet / tabular data model | `docs-xlsx` |
| Final fixed-layout PDF deliverable | `docs-pdf` |
| Markdown docs that live in a repo | `docs-governance` |
| Legal agreement with clause library | `master-agreement-generator` |
| Just converting formats without edits | `markitdown` once, no skill needed |

## Workflow

### 1. Inspect the document and its styles first

```python
from docx import Document

doc = Document("existing.docx")
print("styles:", [s.name for s in doc.styles if s.type == 1][:15])   # paragraph styles
for p in doc.paragraphs[:10]:
    print(repr(p.style.name), "|", p.text[:60])
print("tables:", len(doc.tables), "| sections:", len(doc.sections))
```

For a quick text-only read of an unknown file, use `markitdown`:

```python
from markitdown import MarkItDown
print(MarkItDown().convert("existing.docx").text_content[:2000])
```

### 2. Create a document with headings, lists, a table, and an image

Use a **reference template** (`Document("template.docx")`) so styles, fonts, and margins
match the organization. Named styles (`Heading 1`, `List Bullet`, `Table Grid`) do the
heavy lifting — set text and let the style handle appearance.

```python
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH

doc = Document("template.docx")          # inherits organization styles + margins

# Section: title + headings
doc.add_heading("Quarterly Performance Report", level=0)
doc.add_paragraph("Prepared by the Finance Team — Q4").italic = True

doc.add_heading("1. Executive Summary", level=1)
doc.add_paragraph(
    "Revenue grew 18% year over year, led by EMEA. Churn fell to 2.1%."
)

doc.add_heading("2. Key Metrics", level=1)
for item in ["Revenue: $37.2M", "Churn: 2.1%", "New logos: 42"]:
    doc.add_paragraph(item, style="List Bullet")

# Numbered list
for step in ["Collect data", "Reconcile", "Publish"]:
    doc.add_paragraph(step, style="List Number")

# Table with a header row
doc.add_heading("3. Region Detail", level=1)
table = doc.add_table(rows=1, cols=3)
table.style = "Table Grid"
hdr = table.rows[0].cells
for i, name in enumerate(["Region", "Revenue ($M)", "Churn (%)"]):
    hdr[i].text = name
    for run in hdr[i].paragraphs[0].runs:
        run.bold = True
for region, rev, churn in [("EMEA", "12.4", "2.1"), ("APAC", "9.1", "2.6"),
                           ("Americas", "15.7", "1.8")]:
    row = table.add_row().cells
    row[0].text, row[1].text, row[2].text = region, rev, churn

# Image, centered
doc.add_heading("4. Trend", level=1)
doc.add_picture("trend.png", width=Inches(5.5))
doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER

# Header and footer
section = doc.sections[0]
section.header.paragraphs[0].text = "Confidential — Finance"
section.footer.paragraphs[0].text = "Q4 Review"

# Page setup: A4, 1-inch margins
from docx.shared import Cm
section.page_width, section.page_height = Cm(21.0), Cm(29.7)
section.left_margin = section.right_margin = Inches(1)

doc.save("report.docx")
```

### 3. Edit an existing document while preserving styles

Never rebuild from scratch when a styled document already exists — modify in place so the
styles, numbering, and section setup survive.

```python
from docx import Document

doc = Document("existing.docx")
for p in doc.paragraphs:
    if p.style.name == "Heading 1" and p.text.strip() == "Executive Summary":
        p.text = "Executive Summary (revised)"          # keeps the Heading 1 style
        break
# Append a paragraph to an existing list — reuse the style, do not hard-code bullet chars
doc.add_paragraph("New risk: FX exposure", style="List Bullet")
doc.save("existing.docx")
```

### 4. Advanced control with raw OOXML

Some things have no python-pptx-style API: fields (TOC, page numbers), complex numbering,
and custom style XML. Edit `word/document.xml` inside the `.docx` ZIP, then re-zip.

```python
import shutil, zipfile
from pathlib import Path

work = Path("unpacked")
shutil.rmtree(work, ignore_errors=True)
with zipfile.ZipFile("report.docx") as z:
    z.extractall(work)

docxml = work / "word" / "document.xml"
xml = docxml.read_text(encoding="utf-8")

# Insert a TOC field right after the title paragraph's closing </w:p>
toc_field = (
    '<w:p><w:r><w:fldChar w:fldCharType="begin"/></w:r>'
    '<w:r><w:instrText xml:space="preserve"> TOC \\o "1-3" \\h \\z \\u </w:instrText></w:r>'
    '<w:r><w:fldChar w:fldCharType="separate"/></w:r>'
    '<w:r><w:t>Right-click and update field to build the table of contents.</w:t></w:r>'
    '<w:r><w:fldChar w:fldCharType="end"/></w:r></w:p>'
)
xml = xml.replace("</w:body>", toc_field + "</w:body>", 1)
docxml.write_text(xml, encoding="utf-8")

with zipfile.ZipFile("report_with_toc.docx", "w", zipfile.ZIP_DEFLATED) as z:
    z.write(work / "[Content_Types].xml", "[Content_Types].xml")
    for p in work.rglob("*"):
        if p.is_file() and p.name != "[Content_Types].xml":
            z.write(p, p.relative_to(work).as_posix())
```

A page-number field in the footer uses the same shape with `PAGE` as the instruction:
`<w:instrText xml:space="preserve"> PAGE </w:instrText>`.

### 5. Validate

Word fields only render after an app updates them; but the file itself must always parse:

```python
from docx import Document
doc = Document("report_with_toc.docx")
print("paragraphs:", len(doc.paragraphs), "tables:", len(doc.tables))
print("sections:", len(doc.sections), "| header:", doc.sections[0].header.paragraphs[0].text)

# Optional: render to PDF for visual review (LibreOffice on PATH)
# soffice --headless --convert-to pdf report_with_toc.docx
```

## Output Format

```markdown
## Document: <title>
- File: <absolute path>.docx
- Template: <template or default> | Page: <A4/Letter, margins>
- Sections: <n> | Tables: <n> | Images: <n>
- Fields: <TOC? / page numbers?>

### Outline
- H1 <heading> — <purpose>
- ...

### Validation
- Re-opened with python-docx: <ok? paragraph/table counts>
- Export: <pdf path, if produced>
```

## Memory & Token Protocol

- **Load:** read `.aidt/PROJECT-CONTEXT.md` and `.aidt/STATE.md` for the organization
  template path, fonts, and page size before creating or editing.
- **Save:** after producing a document, append one line to `.aidt/CHANGELOG-AI.md` and note
  the file path, template, and section outline in `.aidt/STATE.md` (≤200 words).
- **Bounded:** persist the outline and style names — never the full document text.
- Defers to the `toolkit-memory` skill for the load/save contract and secret-stripping rules.

## Anti-Patterns

- Editing `.docx` with a text editor — it is a binary ZIP; use python-docx or OOXML.
- Building a new document from scratch when a styled template already exists.
- Formatting every run by hand instead of using named styles (`Heading 1`, `List Bullet`).
- Hard-coding bullet characters instead of using a numbering style.
- Regenerating the TOC text yourself — insert the `TOC` field and let Word build it.
- Forgetting to re-open after a raw-XML edit (malformed field XML makes Word refuse to open the file).
- Overwriting the user's original file when only an edit was requested — keep a copy.

## Related Skills

- `docs-pptx`, `docs-pdf`, `docs-xlsx` — sibling office document skills in this family.
- `master-agreement-generator` — clause-library-driven legal documents.
- `docs-governance` — keeping markdown docs consistent inside a repo.
- `toolkit-memory` — the memory protocol this skill defers to.
- `/aidt` (presentation mode) — drives document production as a milestone pipeline.
