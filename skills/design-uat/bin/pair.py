#!/usr/bin/env python3
"""pair.py <design.png> <app.png> <out.png> "<title>" [left-label]  -> side-by-side: design left (default label "Figma"), App right."""
import sys
from PIL import Image, ImageDraw, ImageFont
fig, app, out, title = sys.argv[1:5]; left = sys.argv[5] if len(sys.argv) > 5 else "Figma"
try: f = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 26)
except OSError: f = ImageFont.load_default()
a = Image.open(fig).convert("RGB"); b = Image.open(app).convert("RGB"); h = 900
a = a.resize((int(a.width * h / a.height), h)); b = b.resize((int(b.width * h / b.height), h))
w = a.width + b.width + 20; o = Image.new("RGB", (w, h + 90), "white")
o.paste(a, (0, 90)); o.paste(b, (a.width + 20, 90)); d = ImageDraw.Draw(o)
d.text((12, 8), title, fill="black", font=f)
d.text((12, 50), left, fill=(217, 0, 141), font=f); d.text((a.width + 32, 50), "App", fill=(217, 0, 141), font=f)
o.save(out); print(out)
