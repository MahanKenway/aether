"""Build tiled floor PNGs from undead Ground_rocks for dungeon rooms."""
from PIL import Image
import os

SRC = r"C:\Users\IHC\Documents\aether\assets\game\tiles\undead_tileset\PNG\Ground_rocks.png"
OUT = r"C:\Users\IHC\Documents\aether\assets\game\tiles\undead_tileset\sliced"
os.makedirs(OUT, exist_ok=True)

sheet = Image.open(SRC).convert("RGBA")
print("sheet", sheet.size)
# CraftPix undead ground typically 16x16 tiles
TILE = 16
cols = sheet.width // TILE
rows = sheet.height // TILE
print(f"grid {cols}x{rows}")

# Sample a few tiles from different regions to see variety
# Top-left is often dirt/moss. Middle stone.
# Save a contact sheet of tile grid scaled up
preview = Image.new("RGBA", (min(cols, 20) * 32, min(rows, 16) * 32), (20, 20, 30, 255))
for r in range(min(rows, 16)):
    for c in range(min(cols, 20)):
        t = sheet.crop((c * TILE, r * TILE, (c + 1) * TILE, (r + 1) * TILE))
        t = t.resize((32, 32), Image.NEAREST)
        preview.paste(t, (c * 32, r * 32), t)
preview.save(os.path.join(OUT, "_ground_grid.png"))
print("saved grid preview")

# Build room floor textures by tiling selected source cells
# Pick stone-like cells (middle of sheet) and moss/dark for boss

def make_floor(cells, w_px, h_px, name):
    im = Image.new("RGBA", (w_px, h_px), (0, 0, 0, 0))
    n = len(cells)
    for y in range(0, h_px, TILE):
        for x in range(0, w_px, TILE):
            # deterministic variety
            idx = ((x // TILE) * 3 + (y // TILE) * 5) % n
            c, r = cells[idx]
            t = sheet.crop((c * TILE, r * TILE, (c + 1) * TILE, (r + 1) * TILE))
            im.paste(t, (x, y))
    path = os.path.join(OUT, name)
    im.save(path)
    print("saved", name, im.size)
    return path

# Try different tile clusters — use middle band as stone floor
# We'll export a few candidates and inspect
make_floor([(2, 2), (3, 2), (4, 2), (2, 3), (3, 3)], 320, 160, "floor_stone_a.png")
make_floor([(6, 4), (7, 4), (8, 4), (6, 5), (7, 5)], 320, 160, "floor_stone_b.png")
make_floor([(10, 8), (11, 8), (12, 8), (10, 9), (11, 9)], 320, 160, "floor_stone_c.png")
make_floor([(4, 10), (5, 10), (6, 10), (4, 11), (5, 11)], 320, 160, "floor_stone_d.png")

# preview floors
for n in ["floor_stone_a.png", "floor_stone_b.png", "floor_stone_c.png", "floor_stone_d.png"]:
    im = Image.open(os.path.join(OUT, n))
    im.resize((im.width, im.height), Image.NEAREST).save(
        os.path.join(r"C:\Users\IHC\Documents\aether\tests", "_" + n)
    )
print("done")
