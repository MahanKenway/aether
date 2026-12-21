"""Render full dungeon map to PNG for visual comparison with reference."""
from PIL import Image
import os

OUT = r"C:\Users\IHC\Documents\aether\tests\dungeon_map_preview.png"
CLEAN = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\clean"
OBJ = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\tiles"
T = 16
SC = 2  # 32px on screen

floor = Image.open(os.path.join(CLEAN, "floor.png")).convert("RGBA")
wall_top = Image.open(os.path.join(CLEAN, "wall_top.png")).convert("RGBA")
wall_face = Image.open(os.path.join(CLEAN, "wall_face.png")).convert("RGBA")
door = Image.open(os.path.join(CLEAN, "door.png")).convert("RGBA")
water = Image.open(os.path.join(OBJ, "water0.png")).convert("RGBA")
barrel = Image.open(os.path.join(OBJ, "barrel0.png")).convert("RGBA")
torch = Image.open(os.path.join(OBJ, "torch0.png")).convert("RGBA")
chest = Image.open(os.path.join(OBJ, "chest0.png")).convert("RGBA")
crate = Image.open(os.path.join(OBJ, "crate0.png")).convert("RGBA")
gold = Image.open(os.path.join(OBJ, "gold0.png")).convert("RGBA")
lich = Image.open(r"C:\Users\IHC\Documents\aether\assets\game\tiles\undead_tileset\PNG\Objects_separately\Lich_shadow1.png").convert("RGBA")

def scale(im, s=SC):
    return im.resize((im.width * s, im.height * s), Image.NEAREST)

floor_s = scale(floor)
wt_s = scale(wall_top)
wf_s = scale(wall_face)
door_s = scale(door)
water_s = scale(water)
barrel_s = scale(barrel)
torch_s = scale(torch)
chest_s = scale(chest)
crate_s = scale(crate)
gold_s = scale(gold)

# Rebuild same layout as generator
W, H = 44, 24
g = [[1] * W for _ in range(H)]

def room(x0, y0, x1, y1, v=0):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if 0 <= x < W and 0 <= y < H:
                g[y][x] = v

def put(x, y, v):
    if 0 <= x < W and 0 <= y < H:
        g[y][x] = v

room(2, 10, 8, 13)
put(8, 11, 2)
room(8, 11, 12, 11)
room(12, 6, 28, 17)
put(12, 11, 2)
room(14, 2, 22, 5)
put(18, 5, 2)
room(18, 5, 18, 6)
room(14, 18, 22, 21)
put(18, 17, 2)
room(18, 17, 18, 18)
room(28, 8, 38, 15, v=6)
put(28, 11, 2)
room(32, 11, 34, 11, v=0)
put(38, 11, 2)
room(38, 9, 42, 13)
put(42, 11, 2)

put(3, 10, 3); put(3, 13, 3); put(6, 10, 4); put(7, 13, 5); put(5, 12, 8)
for x in range(13, 28):
    if x % 4 == 1:
        put(x, 6, 4)
        put(x, 17, 4)
put(13, 8, 3); put(13, 14, 3); put(27, 8, 3); put(27, 14, 3)
put(15, 9, 7); put(25, 14, 7); put(20, 8, 5); put(22, 15, 8)
put(15, 2, 4); put(21, 2, 4); put(15, 5, 3); put(21, 5, 5)
put(15, 21, 4); put(21, 21, 4); put(16, 19, 5); put(20, 19, 3)
put(29, 8, 4); put(36, 8, 4); put(29, 15, 4); put(36, 15, 4)
put(39, 9, 4); put(41, 9, 4); put(39, 13, 4); put(41, 13, 3); put(40, 11, 8)
for x, y in [(8, 11), (12, 11), (18, 5), (18, 17), (28, 11), (38, 11), (42, 11)]:
    put(x, y, 2)

pad = 2
img = Image.new("RGBA", ((W + pad * 2) * T * SC, (H + pad * 2) * T * SC), (25, 25, 35, 255))

def paste(tile, gx, gy):
    img.paste(tile, ((gx + pad) * T * SC, (gy + pad) * T * SC), tile)

for y in range(H):
    for x in range(W):
        v = g[y][x]
        if v == 1:
            # wall
            below = y + 1 < H and g[y + 1][x] != 1
            paste(wf_s if below else wt_s, x, y)
        elif v == 6:
            paste(water_s, x, y)
        else:
            paste(floor_s, x, y)
            if v == 2:
                paste(door_s, x, y)
            elif v == 3:
                paste(barrel_s, x, y)
            elif v == 4:
                paste(torch_s, x, y)
            elif v == 5:
                paste(chest_s, x, y)
            elif v == 7:
                paste(crate_s, x, y)
            elif v == 8:
                paste(gold_s, x, y)

# Lich at east vault
lich_s = scale(lich, 2)
img.paste(lich_s, ((40 + pad) * T * SC - 40, (11 + pad) * T * SC - 80), lich_s)

img.save(OUT)
print("saved", OUT, img.size)
