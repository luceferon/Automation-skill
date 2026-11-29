---
name: docs-xlsx
description: Создаёт, редактирует и анализирует книги Excel (.xlsx) через openpyxl и pandas — несколько листов, формулы, форматирование, условное форматирование, диаграммы, проверка данных и чтение существующих файлов. Используйте при запросах «сделай таблицу Excel», «создай xlsx», «добавь формулу», «построй диаграмму в Excel» и на английском «create an Excel workbook», «add a formula», «build a bar chart», «read and analyze xlsx».
metadata:
  origin: community
  adapted-from: anthropics/skills (Apache-2.0)
  toolkit: global-ai-development-toolkit
---

# docs-xlsx

Build, format, and analyze Excel workbooks. Use `openpyxl` to create/format sheets,
formulas, conditional formatting, data validation, and charts; use `pandas` for reading and
transforming data. Drop to raw OOXML (`xl/worksheets/sheetN.xml`, `xl/sharedStrings.xml`)
only for edge cases openpyxl cannot express. Always **read the existing workbook before
editing** (openpyxl drops what it does not model), and **re-open the result** to validate.

## When to Activate

- The user asks for an Excel workbook, spreadsheet, or `.xlsx` file.
- You must add sheets, headers, formulas, number formats, or conditional formatting.
- You must build a chart (bar, line, pie) natively in the workbook.
- You must add data validation (dropdowns, numeric ranges).
- You must read and analyze an existing workbook (aggregate, pivot, summarize).

## When NOT to Use

| Condition | Use Instead |
| --- | --- |
| Document report, not a data grid | `docs-docx` |
| Slide deck with charts | `docs-pptx` |
| Final fixed-layout printable output | `docs-pdf` |
| Pure Python data analysis with no file deliverable | a pandas-focused workflow |
| Real-time dashboard in a browser | `dashboard-builder` |
| CSV data with huge row counts | pandas + Parquet before xlsx |

> Trae already ships an **Excel MCP server** for direct workbook manipulation and the
> `mechatroner.rainbow-csv` extension for reading/syntax-highlighting CSV files inline.

## Workflow

### 1. Inspect an existing workbook before editing

openpyxl preserves most content but **drops unsupported features** (some charts, pivot
tables) on save. Inspect first, and keep a backup when editing an original.

```python
import openpyxl

wb = openpyxl.load_workbook("existing.xlsx")
print("sheets:", wb.sheetnames)
ws = wb.active
print("dims:", ws.dimensions)
for row in ws.iter_rows(min_row=1, max_row=3, values_only=True):
    print(row)
```

### 2. Build a formatted report sheet, formula column, and bar chart

```python
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.chart import BarChart, Reference
from openpyxl.formatting.rule import CellIsRule
from openpyxl.utils import get_column_letter

wb = Workbook()
ws = wb.active
ws.title = "Q4 Report"

headers = ["Region", "Revenue ($M)", "Churn (%)", "Revenue/share"]
ws.append(headers)

data = [("EMEA", 12.4, 2.1), ("APAC", 9.1, 2.6), ("Americas", 15.7, 1.8)]
for row in data:
    ws.append(list(row))

# Formula column: percentage of total revenue (rows 2..4)
for r in range(2, 2 + len(data)):
    ws[f"D{r}"] = f"=B{r}/SUM($B$2:$B$4)"
    ws[f"D{r}"].number_format = "0.0%"

# Header formatting
head_fill = PatternFill("solid", fgColor="1F6FB2")
head_font = Font(bold=True, color="FFFFFF")
thin = Side(style="thin", color="BFBFBF")
border = Border(left=thin, right=thin, top=thin, bottom=thin)
for c in range(1, len(headers) + 1):
    cell = ws.cell(row=1, column=c)
    cell.fill = head_fill
    cell.font = head_font
    cell.alignment = Alignment(horizontal="center")
    cell.border = border

# Number formats + borders for the data block
for r in range(2, 2 + len(data)):
    ws.cell(row=r, column=2).number_format = "#,##0.0"
    ws.cell(row=r, column=3).number_format = "0.0"
    for c in range(1, len(headers) + 1):
        ws.cell(row=r, column=c).border = border

# Conditional formatting: highlight churn above 2.0%
ws.conditional_formatting.add(
    f"C2:C{1 + len(data)}",
    CellIsRule(operator="greaterThan", formula=["2.0"],
               fill=PatternFill("solid", fgColor="F8CBAD")),
)

# Column widths and freeze panes
for col, width in zip("ABCD", [14, 16, 12, 16]):
    ws.column_dimensions[col].width = width
ws.freeze_panes = "A2"

# Data validation: region must come from a list
from openpyxl.worksheet.datavalidation import DataValidation
dv = DataValidation(type="list", formula1='"EMEA,APAC,Americas"', allow_blank=True)
ws.add_data_validation(dv)
dv.add("A2:A100")

# Native bar chart
chart = BarChart()
chart.title = "Revenue by Region"
chart.y_axis.title = "Revenue ($M)"
chart.x_axis.title = "Region"
data_ref = Reference(ws, min_col=2, min_row=1, max_row=1 + len(data))
cats = Reference(ws, min_col=1, min_row=2, max_row=1 + len(data))
chart.add_data(data_ref, titles_from_data=True)
chart.set_categories(cats)
ws.add_chart(chart, "F2")

wb.save("q4_report.xlsx")
```

A second sheet is just `wb.create_sheet("Detail")`; a pie chart uses
`from openpyxl.chart import PieChart`.

### 3. Read and transform with pandas

pandas reads via openpyxl under the hood and is the right tool for analysis, not formatting.

```python
import pandas as pd

df = pd.read_excel("q4_report.xlsx", sheet_name="Q4 Report", usecols="A:C")
print(df.head())

summary = (
    df.groupby("Region", as_index=False)["Revenue ($M)"]
      .sum()
      .sort_values("Revenue ($M)", ascending=False)
)
print(summary)

# Write an analysis sheet into a copy (pandas does not preserve existing formatting)
with pd.ExcelWriter("q4_analysis.xlsx", engine="openpyxl") as xl:
    summary.to_excel(xl, sheet_name="Summary", index=False)
    df.to_excel(xl, sheet_name="Raw", index=False)
```

### 4. Raw OOXML edge cases

openpyxl cannot do shared-formula arrays, some defineName scoping, or custom XML parts.
Unzip and edit `xl/worksheets/sheetN.xml` or `xl/sharedStrings.xml`, then re-zip.

```python
import shutil, zipfile
from pathlib import Path

work = Path("unpacked")
shutil.rmtree(work, ignore_errors=True)
with zipfile.ZipFile("q4_report.xlsx") as z:
    z.extractall(work)

sheet = work / "xl" / "worksheets" / "sheet1.xml"
xml = sheet.read_text(encoding="utf-8")
assert "<sheetData>" in xml, "unexpected sheet layout"
work.joinpath("sheet1.xml.bak").write_text(xml, encoding="utf-8")  # keep a copy

with zipfile.ZipFile("q4_report_patched.xlsx", "w", zipfile.ZIP_DEFLATED) as z:
    z.write(work / "[Content_Types].xml", "[Content_Types].xml")
    for p in work.rglob("*"):
        if p.is_file() and p.name != "[Content_Types].xml":
            z.write(p, p.relative_to(work).as_posix())
```

### 5. Validate

```python
import openpyxl
wb = openpyxl.load_workbook("q4_report.xlsx")
ws = wb["Q4 Report"]
assert ws.freeze_panes == "A2"
print("sheets:", wb.sheetnames, "| charts:", len(ws._charts))
print("formula D2:", ws["D2"].value)
```

## Output Format

```markdown
## Workbook: <title>
- File: <absolute path>.xlsx
- Sheets: <name (rows x cols)>, ...
- Formulas: <cells> | Charts: <type on sheet>
- Conditional formatting: <ranges / rules>
- Data validation: <ranges / type>

### Schema (primary sheet)
| Column | Type | Format |
| --- | --- | --- |

### Validation
- Re-opened with openpyxl: <ok? sheet names, chart count>
```

## Memory & Token Protocol

- **Load:** read `.aidt/PROJECT-CONTEXT.md` and `.aidt/STATE.md` for brand colors, number
  formats, and the workbook a task extends.
- **Save:** after producing a workbook, append one line to `.aidt/CHANGELOG-AI.md` and note
  the path, sheet names, and schema in `.aidt/STATE.md` (≤200 words).
- **Bounded:** persist the schema and summary stats — never dump raw rows.
- Never persist cell values that contain personal or financial secrets.
- Defers to the `toolkit-memory` skill for the load/save contract and secret-stripping rules.

## Anti-Patterns

- Saving an existing workbook with openpyxl without checking it lacks unsupported parts.
- Using openpyxl for large-scale aggregation — use pandas, then write a summary sheet.
- Rebuilding a whole workbook when the user only asked to add a column.
- Hard-coding computed values where a formula (`SUM`, `B/SUM(...)`) belongs.
- Setting column widths and `number_format` by hand for every cell instead of looped styles.
- Editing `.xlsx` with a text editor — it is a binary ZIP; use openpyxl or OOXML.
- Skipping the re-open validation after a raw-XML patch.

## Related Skills

- `docs-docx`, `docs-pptx`, `docs-pdf` — sibling office document skills in this family.
- `dashboard-builder` — when the workbook's data should become a live browser dashboard.
- `toolkit-memory` — the memory protocol this skill defers to.
- `/aidt` (presentation mode) — coordinates spreadsheet deliverables as pipeline milestones.
