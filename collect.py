"""Extract published assessments from DBCA Tables 3 and 4. Requires pypdf >= 5."""
import csv
import hashlib
import re
import sys
from pathlib import Path
from urllib.request import urlopen
from io import BytesIO
from pypdf import PdfReader

root = Path(__file__).resolve().parent
url = "https://library.dbca.wa.gov.au/static/FullTextFiles/208502.pdf"
raw = Path(sys.argv[1]).read_bytes() if len(sys.argv) > 1 else urlopen(url, timeout=90).read()
if hashlib.sha256(raw).hexdigest() != "1a5e2365941e90512a1d4a378b40a7cd8051e2200df40654ed7519849c485865":
    raise ValueError("Source version changed. Review table layout before refreshing.")
pdf = PdfReader(BytesIO(raw))
rows = []
nutrient = None
for page in [7, 8]:
    for line in pdf.pages[page-1].extract_text(extraction_mode="layout").splitlines():
        if "Table 3 KPI status" in line:
            nutrient = "TN"
        if "Table 4 KPI status" in line:
            nutrient = "TP"
        if "Table 5 " in line:
            break
        cells = re.fullmatch(r"\s*(.+?)\s{2,}((?:(?:pass|fail|nd)\s+){9}(?:pass|fail|nd))\s*", line)
        if cells and nutrient:
            statuses = cells[2].split()
            for i in range(5):
                rows.append([cells[1].strip(),2016+i,nutrient,*statuses[2*i:2*i+2],page])
if len(rows) != 150 or len({tuple(r[:3]) for r in rows}) != 150:
    raise ValueError("Expected 150 distinct catchment-year-nutrient records.")
with (root/"data"/"assessments.csv").open("w", newline="", encoding="utf-8") as out:
    w = csv.writer(out)
    w.writerow(["catchment","year","nutrient","short","long","pdf_page"])
    w.writerows(rows)

