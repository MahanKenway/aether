"""Inspect kenney_dungeon.png tile layout and save labeled grid."""
from PIL import Image, ImageDraw
import os

src = r"C:\Users\IHC\Documents\aether\assets\game\tiles\kenney_dungeon.png"
im = Image.open(src).convert("RGBA")
print("size", im.size)
# Kenney dungeon is often 16x16
for tile in (16, 32):
    if im.width % tile == 0 and im.height % tile == 0:
        print(f"divisible by {tile}: {im.width//tile}x{im.height//tile}")

TILE = 16
cols, rows = im.width // TILE, im.height // TILE
# Preview with grid
sc = 3
prev = im.resize((im.width * sc, im.height * sc), Image.NEAREST)
d = ImageDraw.Draw(prev)
for c in range(cols + 1):
    d.line([(c * TILE * sc, 0), (c * TILE * sc, prev.height)], fill=(255, 0, 0, 128))
for r in range(rows + 1):
    d.line([(0, r * TILE * sc), (prev.width, r * TILE * sc)], fill=(255, 0, 0, 128))
for r in range(rows):
    for c in range(cols):
        d.text((c * TILE * sc + 1, r * TILE * sc + 1), f"{c},{r}", fill=(255, 255, 0, 255))
out = r"C:\Users\IHC\Documents\aether\tests\_kenney_grid.png"
prev.save(out)
print("saved grid", out, prev.size)

# Also sample average colors of each tile
for r in range(min(rows, 12)):
    line = []
    for c in range(min(cols, 12)):
        t = im.crop((c * TILE, r * TILE, (c + 1) * TILE, (r + 1) * TILE))
        pixels = [p for p in t.getdata() if p[3] > 128]
        if not pixels:
            line.append("....")
            continue
        avg = tuple(sum(p[i] for p in pixels) // len(pixels) for i in range(3))
        line.append(f"{avg[0]:02x}{avg[1]:02x}{avg[2]:02x}")
    print(f"r{r:02d}", " ".join(line))
