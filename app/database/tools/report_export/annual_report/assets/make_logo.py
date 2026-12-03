"""Rebuild sfbrn-logo.png from app/static/img/sfbrn-logo.svg.

Word cannot take the SVG from python-docx, so the reports embed a PNG. The SVG keeps
its colours in CSS classes and draws two of the N's three stripes as polylines. MuPDF
ignores the class styles and does not fill polylines, so this inlines each fill and
turns each polyline into the polygon it implies. Run from the project root:

    python app/database/tools/report_export/annual_report/assets/make_logo.py
"""
import re
from pathlib import Path

import pymupdf

ROOT = Path(__file__).resolve().parents[6]
SVG = ROOT / "app" / "static" / "img" / "sfbrn-logo.svg"
PNG = Path(__file__).with_name("sfbrn-logo.png")
WIDTH_PX = 900  # sharp at the 1.4 to 1.9 inch widths the reports use


def main():
    svg = SVG.read_text(encoding="utf-8")
    styles = dict(re.findall(r"\.(cls-\d)\s*\{\s*fill:\s*(#[0-9a-fA-F]{6})", svg))
    evenodd = set(re.findall(r"\.(cls-\d)", re.search(r"([^}]*)\{\s*fill-rule:\s*evenodd", svg).group(1)))
    svg = re.sub(r"<defs>.*?</defs>", "", svg, flags=re.S)
    svg = re.sub(
        r'\s*class="(cls-\d)"',
        lambda m: f' fill="{styles[m.group(1)]}"' + (' fill-rule="evenodd"' if m.group(1) in evenodd else ""),
        svg,
    )
    svg = svg.replace("<polyline", "<polygon")
    page = pymupdf.open(stream=svg.encode("utf-8"), filetype="svg")[0]
    zoom = WIDTH_PX / page.rect.width
    page.get_pixmap(matrix=pymupdf.Matrix(zoom, zoom), alpha=True).save(str(PNG))
    print(f"wrote {PNG}")


if __name__ == "__main__":
    main()
