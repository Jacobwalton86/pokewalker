"""Render a PokeWalker-device-style app icon (original artwork, drawn in code).

Round pedometer body on a dark background: red top cap, white lower body,
thick black outline, pale green LCD with a pixel creature and step bars,
and three buttons below the screen (center red). Reads as the handheld
device rather than a plain ball.
"""
import os
from PIL import Image, ImageDraw, ImageFont

S = 1024
OUT = os.path.join(
    "PokeWalker Watch App", "Assets.xcassets", "AppIcon.appiconset", "pokeball.png"
)

DARK = (18, 24, 43)
RED = (214, 40, 40)
WHITE = (245, 245, 240)
BLACK = (15, 15, 18)
LCD = (199, 224, 168)
GRAY = (210, 212, 214)

img = Image.new("RGB", (S, S), DARK)
d = ImageDraw.Draw(img)

# Subtle backdrop rings so the device pops off the dark background.
for r, col in [(470, (28, 38, 66)), (430, (24, 33, 58))]:
    d.ellipse([512 - r, 512 - r, 512 + r, 512 + r], outline=col, width=10)

# Device body, clipped to a circle: white lower, red top cap.
body = Image.new("RGB", (S, S), WHITE)
bd = ImageDraw.Draw(body)
bd.rectangle([0, 0, S, 430], fill=RED)
bd.rectangle([0, 414, S, 446], fill=BLACK)
mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(mask).ellipse([152, 152, 872, 872], fill=255)
img.paste(body, (0, 0), mask)
d = ImageDraw.Draw(img)
d.ellipse([152, 152, 872, 872], outline=BLACK, width=30)

# Small highlight on the red cap.
d.arc([250, 215, 560, 470], start=180, end=285, fill=(255, 150, 140), width=22)

# LCD screen.
d.rounded_rectangle([302, 372, 722, 648], radius=36, fill=LCD, outline=BLACK, width=18)

# Pixel creature on the LCD (simple original blocky critter).
px = 26
creature = [
    "..XX....XX..",
    "..XXX..XXX..",
    "...XXXXXX...",
    "..XXXXXXXX..",
    ".XX.XXXX.XX.",
    ".XXXXXXXXXX.",
    "..XXXXXXXX..",
    "...X.XX.X...",
    "..XX....XX..",
]
ox, oy = 512 - (len(creature[0]) * px) // 2, 402
for row_i, row in enumerate(creature):
    for col_i, ch in enumerate(row):
        if ch == "X":
            x, y = ox + col_i * px, oy + row_i * px
            d.rectangle([x, y, x + px - 3, y + px - 3], fill=BLACK)
# Eyes cut out of the head.
for ex in (452, 546):
    d.rectangle([ex, 478, ex + 24, 502], fill=LCD)

# Step-count bars along the bottom of the LCD.
for i in range(7):
    x = 352 + i * 48
    h = 18 + (i % 3) * 12
    d.rectangle([x, 622 - h, x + 30, 622], fill=BLACK)

# Three buttons below the screen; center is red.
for cx, fill in [(372, GRAY), (512, RED), (652, GRAY)]:
    d.ellipse([cx - 46, 696, cx + 46, 788], fill=fill, outline=BLACK, width=14)
    d.ellipse([cx - 16, 726, cx + 16, 758], fill=BLACK)

os.makedirs(os.path.dirname(OUT), exist_ok=True)
img.convert("RGB").save(OUT, "PNG")
print(f"Wrote {OUT} ({img.size[0]}x{img.size[1]}, mode RGB, no alpha)")
