import os
import pandas as pd
from fpdf import FPDF

def generate_report(csv_path):
    df = pd.read_csv(csv_path)

    reports_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), "reports")
    os.makedirs(reports_dir, exist_ok=True)

    pdf_name = os.path.basename(csv_path).replace(".csv", "_report.pdf")
    pdf_path = os.path.join(reports_dir, pdf_name)

    pdf = FPDF()
    pdf.add_page()
    pdf.set_font("Arial", size=12)

    pdf.cell(200, 10, "CSV Report", ln=True)

    # Add table summary
    pdf.ln(5)
    for col in df.columns:
        pdf.cell(200, 10, f"{col}: {df[col].unique()[:5]}", ln=True)

    pdf.output(pdf_path)

    return pdf_name, pdf_path
