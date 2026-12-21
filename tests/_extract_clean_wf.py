"""Extract clean floor/wall/door tiles from walls_floor for reference-style dungeon."""
from PIL import Image
import os

SRC = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\PNG\walls_floor.png"
OUT = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\clean"
os.makedirs(OUT, exist_ok=True)
im = Image.open(SRC).convert("RGBA")
T = 16

def cut(c, r, name):
    t = im.crop((c * T, r * T, (c + 1) * T, (r + 1) * T))
    p = os.path.join(OUT, name)
    t.save(p)
    print(name, "from", c, r)

# Plain solid floor
cut(1, 10, "floor.png")
# Alt floor slight variation
cut(2, 10, "floor2.png")
# Wall top cap
cut(1, 0, "wall_top.png")
cut(2, 0, "wall_top2.png")
# Wall face (front bricks)
cut(1, 3, "wall_face.png")
cut(2, 3, "wall_face2.png")
# Wall side vertical
cut(0, 13, "wall_side.png")
# Door wooden
cut(6, 19, "door.png")
# Water-ish floor from framed water room
cut(4, 6, "floor_stone.png")

# Preview stack
prev = Image.new("RGBA", (8 * 48, 48), (20, 20, 30, 255))
for i, n in enumerate(["floor.png", "floor2.png", "wall_top.png", "wall_face.png",
                       "wall_side.png", "door.png", "floor_stone.png", "wall_top2.png"]):
    t = Image.open(os.path.join(OUT, n)).resize((48, 48), Image.NEAREST)
    prev.paste(t, (i * 48, 0), t)
prev.resize((8 * 96, 96), Image.NEAREST).save(r"C:\Users\IHC\Documents\aether\tests\_clean_tiles.png")
print("preview saved")
