import os
from docx import Document
from docx.shared import Pt, Inches
from docx.enum.text import WD_PARAGRAPH_ALIGNMENT

input_md_path = r'C:\Users\AQuilezZ\.gemini\antigravity\brain\48f2f362-437e-4b89-9150-a60d59bb6299\documento_proyecto.md'
output_docx_path = r'c:\Users\AQuilezZ\Music\proyecto find pet\FindPet_Documento_Final_APA.docx'

with open(input_md_path, 'r', encoding='utf-8') as f:
    lines = f.readlines()

doc = Document()

# Set up Normal style for APA (approx)
style = doc.styles['Normal']
font = style.font
font.name = 'Times New Roman'
font.size = Pt(12)
paragraph_format = style.paragraph_format
paragraph_format.line_spacing = 2.0  # Double spacing for APA
# paragraph_format.first_line_indent = Inches(0.5) # Removed global indent to avoid indenting headings and lists weirdly.

in_table = False
table_data = []

def add_table_to_doc(doc, table_data):
    if not table_data: return
    num_rows = len(table_data)
    if num_rows == 0: return
    num_cols = max(len(row) for row in table_data)
    table = doc.add_table(rows=num_rows, cols=num_cols)
    table.style = 'Table Grid'
    for i, row_data in enumerate(table_data):
        row_cells = table.rows[i].cells
        for j, cell_text in enumerate(row_data):
            if j < len(row_cells):
                cell_text = cell_text.strip().replace('**', '')
                paragraph = row_cells[j].paragraphs[0]
                paragraph.text = cell_text
                # Tables usually single-spaced in APA or 1.5, not strictly double.
                paragraph.paragraph_format.line_spacing = 1.0

for line in lines:
    line = line.strip()
    if not line:
        if in_table:
            add_table_to_doc(doc, table_data)
            table_data = []
            in_table = False
        continue

    if line.startswith('|'):
        in_table = True
        if '---' in line:
            continue
        row = [cell.strip() for cell in line.split('|') if cell.strip()]
        table_data.append(row)
        continue
    else:
        if in_table:
            add_table_to_doc(doc, table_data)
            table_data = []
            in_table = False

    if line.startswith('---'):
        continue

    if line.startswith('# '):
        p = doc.add_heading(line[2:].replace('**', ''), level=1)
        p.paragraph_format.alignment = WD_PARAGRAPH_ALIGNMENT.CENTER
    elif line.startswith('## '):
        doc.add_heading(line[3:].replace('**', ''), level=2)
    elif line.startswith('### '):
        doc.add_heading(line[4:].replace('**', ''), level=3)
    elif line.startswith('- '):
        doc.add_paragraph(line[2:].replace('**', ''), style='List Bullet')
    else:
        clean_text = line.replace('**', '')
        p = doc.add_paragraph(clean_text)
        # Apply first line indent for regular paragraphs
        if not p.text.startswith('Tabla ') and not p.text.startswith('Nota.'):
            p.paragraph_format.first_line_indent = Inches(0.5)

if in_table:
    add_table_to_doc(doc, table_data)

try:
    doc.save(output_docx_path)
    print("Document successfully saved with APA styles.")
except Exception as e:
    print(f"Error saving document: {e}")
