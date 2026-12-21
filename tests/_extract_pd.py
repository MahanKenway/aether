"""Extract tiles from walls_floor / Objects / traps / doors for dungeon rebuild."""
from PIL import Image
import os

BASE = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\PNG"
OUT = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\tiles"
os.makedirs(OUT, exist_ok=True)
T = 16

def save_tile(sheet, c, r, name):
    t = sheet.crop((c * T, r * T, (c + 1) * T, (r + 1) * T))
    t.save(os.path.join(OUT, name))
    print(name, c, r)

wf = Image.open(os.path.join(BASE, "walls_floor.png")).convert("RGBA")
obj = Image.open(os.path.join(BASE, "Objects.png")).convert("RGBA")
trap = Image.open(os.path.join(BASE, "trap_animation.png")).convert("RGBA")
door = Image.open(os.path.join(BASE, "doors_lever_chest_animation.png")).convert("RGBA")
fire = Image.open(os.path.join(BASE, "fire_animation.png")).convert("RGBA")

# walls_floor 13x23
# Floors (blue-gray) - sample several
for i, (c, r) in enumerate([(2, 2), (3, 2), (4, 2), (2, 3), (3, 3), (4, 3), (5, 3)]):
    save_tile(wf, c, r, f"floor{i}.png")

# Wall tops (dark cap)
for i, (c, r) in enumerate([(0, 0), (1, 0), (2, 0), (3, 0)]):
    save_tile(wf, c, r, f"wall_top{i}.png")

# Wall faces (brick side)
for i, (c, r) in enumerate([(0, 1), (1, 1), (2, 1), (3, 1)]):
    save_tile(wf, c, r, f"wall_face{i}.png")

# Wall solid blocks
for i, (c, r) in enumerate([(4, 0), (5, 0), (4, 1), (5, 1)]):
    save_tile(wf, c, r, f"wall_block{i}.png")

# Water (bottom of sheet looks blue)
for i, (c, r) in enumerate([(0, 22), (1, 22), (2, 22), (0, 21), (1, 21)]):
    save_tile(wf, c, r, f"water{i}.png")

# Door wood - from walls_floor right side or doors sheet
# doors sheet 160x192 = 10x12
save_tile(door, 0, 0, "door0.png")
save_tile(door, 1, 0, "door1.png")
save_tile(door, 2, 0, "door2.png")
save_tile(door, 0, 1, "door3.png")

# Chest
save_tile(door, 4, 0, "chest0.png")
save_tile(door, 5, 0, "chest1.png")

# Lever
save_tile(door, 6, 0, "lever0.png")

# Objects 384x96 = 24x6 - barrels, pots, crates, gold
save_tile(obj, 0, 0, "barrel0.png")
save_tile(obj, 1, 0, "barrel1.png")
save_tile(obj, 0, 1, "crate0.png")
save_tile(obj, 1, 1, "crate1.png")
save_tile(obj, 2, 0, "pot0.png")
save_tile(obj, 3, 0, "pot1.png")
save_tile(obj, 4, 0, "gold0.png")
save_tile(obj, 5, 0, "shield0.png")
save_tile(obj, 6, 0, "sword0.png")

# Fire/torch - fire_animation 176x288 = 11x18
save_tile(fire, 0, 0, "torch0.png")
save_tile(fire, 1, 0, "torch1.png")
save_tile(fire, 0, 1, "fire0.png")
save_tile(fire, 1, 1, "fire1.png")

# Traps - trap_animation 144x400 = 9x25
save_tile(trap, 0, 0, "trap_spike0.png")
save_tile(trap, 1, 0, "trap_spike1.png")
save_tile(trap, 2, 0, "trap_hole0.png")
save_tile(trap, 0, 1, "trap0.png")
save_tile(trap, 1, 1, "trap1.png")

# Preview all extracted
names = sorted([n for n in os.listdir(OUT) if n.endswith(".png")])
cols = 8
rows = (len(names) + cols - 1) // cols
prev = Image.new("RGBA", (cols * 48, rows * 48), (20, 20, 30, 255))
from PIL import ImageDraw
d = ImageDraw.Draw(prev)
for i, n in enumerate(names):
    t = Image.open(os.path.join(OUT, n)).resize((40, 40), Image.NEAREST)
    x, y = (i % cols) * 48, (i // cols) * 48
    prev.paste(t, (x + 4, y + 4), t)
    d.text((x + 2, y + 2), n.replace(".png", "")[:8], fill=(255, 255, 0, 255))
prev.save(r"C:\Users\IHC\Documents\aether\tests\_pd_tiles.png")
print("preview", len(names), "tiles")
