---
name: docs-pdf
description: Извлекает текст и таблицы из PDF, заполняет AcroForm-поля, генерирует PDF с нуля, объединяет, делит и ставит водяные знаки — через pypdf, pdfplumber, reportlab и CLI-инструменты. Используйте при запросах «заполни PDF-форму», «извлеки текст из PDF», «создай PDF», «объедини PDF» и на английском «fill a PDF form», «extract text from PDF», «generate a PDF», «merge PDF files».
metadata:
  origin: community
  adapted-from: anthropics/skills (Apache-2.0)
  toolkit: global-ai-development-toolkit
---

# docs-pdf

Work with PDFs end-to-end: **extract** (text, tables, metadata) with `pdfplumber`,
**manipulate** (merge, split, rotate, watermark, form fields) with `pypdf`, and **generate**
from scratch with `reportlab`. For scanned image-only PDFs, fall back to OCR
(`ocrmypdf`/`tesseract`). Always **inspect a form's fields before writing values**, and
**re-open the output** to validate page count and field state.

## When to Activate

- The user asks to read, extract, split, merge, or rotate a PDF.
- The user must fill in an AcroForm (fillable) PDF programmatically.
- The user wants a PDF report generated from data (tables, matplotlib charts).
- The user needs a watermark or stamp applied across pages.
- The user supplies a scanned PDF that needs OCR before extraction.

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| Editable Word deliverable | `docs-docx` |
| PowerPoint deliverable | `docs-pptx` |
| Spreadsheet / data analysis output | `docs-xlsx` |
| PDF exported from HTML slides | `frontend-slides` |
| Layout-critical data visualization PDF | `build-web-data-visualization` skills |
| Digital signature / e-sign workflow | `esign-field-placement` |

## Workflow

### 1. Inspect before extracting or filling

```python
import pdfplumber
from pypdf import PdfReader

with pdfplumber.open("input.pdf") as pdf:
    print("pages:", len(pdf.pages))
    print(pdf.pages[0].extract_text()[:500])

reader = PdfReader("form.pdf")
print("has form fields:", reader.get_fields() is not None)
if reader.get_fields():
    for name, field in reader.get_fields().items():
        print(name, "|", field.get("/FT"), "|", field.get("/V"))
```

### 2. Extract text and tables

`pdfplumber` beats naive text dumps for tables because it preserves cell structure.

```python
import pdfplumber

with pdfplumber.open("report.pdf") as pdf:
    for i, page in enumerate(pdf.pages):
        text = page.extract_text() or ""
        print(f"--- page {i + 1} ---\n{text[:400]}")
        for table in page.extract_tables():
            for row in table:
                print(row)
```

CLI fallback when Python is unavailable: `pdftotext -layout report.pdf out.txt`.

### 3. Fill AcroForm fields programmatically

**Always enumerate fields first**, then set only the keys that exist, then flatten so the
values are permanent.

```python
from pypdf import PdfReader, PdfWriter
from pypdf.generic import NameObject, BooleanObject

reader = PdfReader("form.pdf")
fields = reader.get_fields() or {}
print("fields:", list(fields.keys()))

writer = PdfWriter()
writer.append(reader)

values = {
    "full_name": "Jane Doe",
    "email": "jane.doe@example.com",
    "agree_terms": "/Yes",
}
for key, val in values.items():
    if key in fields:
        writer.update_page_form_field_values(writer.pages[0], {key: val})
    else:
        print("skip unknown field:", key)

# Flatten: remove interactivity, keep the visible values
writer.set_need_appearances_writer(True)
try:
    acro = writer._root_object["/AcroForm"]
    acro[NameObject("/NeedAppearances")] = BooleanObject(True)
except KeyError:
    pass

with open("form_filled.pdf", "wb") as fh:
    writer.write(fh)
```

`update_page_form_field_values` accepts a page or a list; for fields spread across pages,
pass all pages and the full value dict in one call.

### 4. Create a PDF from scratch with reportlab

Use the Platypus flowables (`SimpleDocTemplate`, `Paragraph`, `Table`) and embed a
matplotlib chart as an image.

```python
import io
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from reportlab.lib.pagesizes import A4
from reportlab.lib.units import cm
from reportlab.lib import colors
from reportlab.lib.styles import getSampleStyleSheet
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, Image

# 1. Chart to an in-memory PNG
fig, ax = plt.subplots(figsize=(6, 3))
ax.bar(["EMEA", "APAC", "Americas"], [12.4, 9.1, 15.7], color="#1F6FB2")
ax.set_ylabel("Revenue ($M)")
buf = io.BytesIO()
fig.savefig(buf, format="png", bbox_inches="tight", dpi=150)
buf.seek(0)
plt.close(fig)

styles = getSampleStyleSheet()
doc = SimpleDocTemplate("report.pdf", pagesize=A4,
                        leftMargin=2 * cm, rightMargin=2 * cm,
                        topMargin=2 * cm, bottomMargin=2 * cm)

rows = [["Region", "Revenue ($M)", "Churn (%)"],
        ["EMEA", "12.4", "2.1"],
        ["APAC", "9.1", "2.6"],
        ["Americas", "15.7", "1.8"]]
table = Table(rows, colWidths=[5 * cm, 5 * cm, 5 * cm])
table.setStyle(TableStyle([
    ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#1F6FB2")),
    ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
    ("GRID", (0, 0), (-1, -1), 0.5, colors.grey),
    ("ALIGN", (1, 0), (-1, -1), "RIGHT"),
]))

story = [
    Paragraph("Quarterly Performance Report", styles["Title"]),
    Spacer(1, 0.5 * cm),
    Paragraph("Q4 revenue grew 18% YoY, led by EMEA.", styles["BodyText"]),
    Spacer(1, 0.5 * cm),
    Image(buf, width=16 * cm, height=8 * cm),
    Spacer(1, 0.5 * cm),
    table,
]
doc.build(story)
```

### 5. Merge, split, rotate, watermark

```python
from pypdf import PdfReader, PdfWriter

# Merge
writer = PdfWriter()
for path in ["a.pdf", "b.pdf", "c.pdf"]:
    for page in PdfReader(path).pages:
        writer.add_page(page)
with open("merged.pdf", "wb") as fh:
    writer.write(fh)

# Split: one file per page
reader = PdfReader("merged.pdf")
for i, page in enumerate(reader.pages):
    w = PdfWriter()
    w.add_page(page)
    with open(f"page_{i + 1}.pdf", "wb") as fh:
        w.write(fh)

# Rotate 90° and add a text watermark via overlay
watermark = PdfReader("stamp.pdf").pages[0]
w = PdfWriter()
for page in PdfReader("merged.pdf").pages:
    page.rotate(90)
    page.merge_page(watermark)
    w.add_page(page)
with open("rotated_stamped.pdf", "wb") as fh:
    w.write(fh)
```

### 6. OCR fallback for scanned PDFs

If `extract_text()` returns empty on every page, the PDF is image-only. Add a text layer
with CLI OCR, then re-run the `pdfplumber` extraction on the OCR'd file:

```python
import shutil
# ocrmypdf --skip-text input.pdf ocr_output.pdf
assert shutil.which("ocrmypdf") or shutil.which("tesseract"), "install OCR first"
```

### 7. Validate

```python
from pypdf import PdfReader
reader = PdfReader("report.pdf")
print("pages:", len(reader.pages), "| meta:", reader.metadata)
filled = PdfReader("form_filled.pdf")
print("fields still interactive:", filled.get_fields() is not None)
```

## Output Format

```markdown
## PDF: <title / operation>
- Input: <path> | Output: <absolute path> | Pages: <in> → <out>
- Operation: extract | fill-form | generate | merge | split | rotate | watermark | ocr
- Form fills: Filled <name>=<value>... | Skipped <name>
- Validation: re-opened <ok? pages> | fields interactive after flatten <yes/no>
```

## Memory & Token Protocol

- **Load:** read `.aidt/PROJECT-CONTEXT.md` and `.aidt/STATE.md` for report branding
  (colors, fonts, margins) and prior PDF operations.
- **Save:** after producing a PDF, append one line to `.aidt/CHANGELOG-AI.md` and record
  input/output paths and operation in `.aidt/STATE.md` (≤200 words).
- **Bounded:** persist the operation summary and page counts — never the extracted text dump.
- Never persist filled form values that may contain personal data beyond what is needed.
- Defers to the `toolkit-memory` skill for the load/save contract and secret-stripping rules.

## Anti-Patterns

- Trying to "edit" a PDF like a Word file — PDF is a fixed layout; regenerate or overlay.
- `update_page_form_field_values` without first listing fields (typos silently do nothing).
- Skipping the flatten step, leaving values editable and invisible to some viewers.
- Using `PyPDF2` for text extraction instead of `pdfplumber` (poor table fidelity).
- Assuming a scanned PDF has text — check, then OCR.
- Merging without re-opening the result (encrypted or malformed inputs fail silently).
- Embedding a data table as an image when a real `Table` flowable keeps it selectable.

## Related Skills

- `docs-pptx`, `docs-docx`, `docs-xlsx` — sibling office document skills in this family.
- `esign-field-placement` — placing signature/field boxes in PDFs.
- `markitdown` — quick text conversion when no editing is needed.
- `toolkit-memory` — the memory protocol this skill defers to.
- `/aidt` (presentation mode) — coordinates PDF/report deliverables as pipeline milestones.
