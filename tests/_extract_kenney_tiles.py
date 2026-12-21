"""Extract dungeon tiles from kenney_dungeon.png for wall/floor/decor."""
from PIL import Image
import os

SRC = r"C:\Users\IHC\Documents\aether\assets\game\tiles\kenney_dungeon.png"
OUT = r"C:\Users\IHC\Documents\aether\assets\game\tiles\kenney_dungeon_tiles"
os.makedirs(OUT, exist_ok=True)
im = Image.open(SRC).convert("RGBA")
T = 16

def crop(c, r, name):
    t = im.crop((c * T, r * T, (c + 1) * T, (r + 1) * T))
    t.save(os.path.join(OUT, name))
    print("saved", name)

# Floors (blue-gray stone)
crop(0, 2, "floor_a.png")
crop(1, 2, "floor_b.png")
crop(2, 2, "floor_c.png")
crop(0, 3, "floor_d.png")
crop(1, 3, "floor_e.png")
crop(2, 3, "floor_f.png")
crop(4, 3, "floor_g.png")
crop(5, 3, "floor_h.png")

# Walls (brick / stone)
crop(0, 0, "wall_top_a.png")
crop(1, 0, "wall_top_b.png")
crop(0, 1, "wall_face_a.png")
crop(1, 1, "wall_face_b.png")
crop(2, 0, "wall_corner.png")
crop(3, 0, "wall_dark.png")
crop(4, 0, "wall_block.png")
crop(5, 0, "wall_block2.png")
crop(0, 2, "wall_pillar_side.png")  # may be floor - keep both
crop(3, 1, "wall_solid.png")
crop(4, 1, "wall_solid2.png")

# Decor / objects
crop(3, 6, "door.png")
crop(4, 6, "door_open.png")
crop(5, 6, "chest.png")
crop(5, 7, "chest_open.png")
crop(1, 7, "barrel.png")
crop(2, 7, "barrel2.png")
crop(3, 2, "torch.png")
crop(3, 5, "fence.png")
crop(4, 5, "fence2.png")
crop(2, 5, "ladder.png")
crop(1, 5, "crate.png")
crop(0, 5, "crate2.png")
crop(6, 5, "pot.png")
crop(0, 4, "floor_dirt.png")
crop(5, 4, "water.png")

# Preview composite
tiles = [
    ["wall_top_a", "wall_top_b", "wall_corner", "wall_dark", "wall_block", "wall_block2"],
    ["wall_face_a", "wall_face_b", "wall_solid", "wall_solid2", "floor_a", "floor_b"],
    ["floor_c", "floor_d", "floor_e", "floor_f", "floor_g", "floor_h"],
    ["door", "door_open", "chest", "barrel", "torch", "fence"],
    ["ladder", "crate", "crate2", "pot", "floor_dirt", "water"],
]
prev = Image.new("RGBA", (6 * 48, 5 * 48), (30, 30, 40, 255))
for r, row in enumerate(tiles):
    for c, name in enumerate(row):
        t = Image.open(os.path.join(OUT, name + ".png")).resize((48, 48), Image.NEAREST)
        prev.paste(t, (c * 48, r * 48), t)
prev.save(r"C:\Users\IHC\Documents\aether\tests\_kenney_tiles.png")
print("preview saved")
