#!/usr/bin/env python3
"""Stamp a text label into the top-right corner of every page of a PDF."""
import io
import sys

from pypdf import PdfReader, PdfWriter
from reportlab.pdfgen import canvas


def stamp(src, dst, label, font="Helvetica-Bold", size=9, margin=14):
    reader = PdfReader(src)
    writer = PdfWriter()
    for src_page in reader.pages:
        page = writer.add_page(src_page)  # attach to writer first (required by pypdf >= 7)
        if page.get("/Rotate", 0) % 360:
            page.transfer_rotation_to_content()  # so "top right" is really top right
        w = float(page.mediabox.width)
        h = float(page.mediabox.height)
        x0, y0 = float(page.mediabox.left), float(page.mediabox.bottom)

        buf = io.BytesIO()
        c = canvas.Canvas(buf, pagesize=(x0 + w, y0 + h))
        tw = c.stringWidth(label, font, size)
        x = x0 + w - margin - tw
        y = y0 + h - margin - size
        c.setFillColorRGB(1, 1, 1)                       # white box for readability
        c.rect(x - 3, y - 3, tw + 6, size + 6, stroke=0, fill=1)
        c.setFillColorRGB(0.05, 0.2, 0.8)                # blue, like the sample in the lab sheet
        c.setFont(font, size)
        c.drawString(x, y, label)
        c.save()
        buf.seek(0)

        page.merge_page(PdfReader(buf).pages[0])
    with open(dst, "wb") as f:
        writer.write(f)


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit("usage: stamp_pdf.py in.pdf out.pdf 'label'")
    stamp(*sys.argv[1:])
