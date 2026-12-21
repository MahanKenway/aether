"""Extract precise wall top/face/floor pairs and a full room frame from walls_floor."""
from PIL import Image, ImageDraw
import os

SRC = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\PNG\walls_floor.png"
OUT = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\v2"
os.makedirs(OUT, exist_ok=True)
im = Image.open(SRC).convert("RGBA")
T = 16

def cut(c, r, name, w=1, h=1):
    t = im.crop((c * T, r * T, (c + w) * T, (r + h) * T))
    t.save(os.path.join(OUT, name))
    print(name, f"({c},{r}) {w}x{h}")

# Plain floor (large flat area)
cut(1, 10, "floor.png")
cut(0, 10, "floor_alt.png")

# Wall TOP (cap stones - lighter rounded row) from row 12-13 vertical section
# Looking at grid: 1,12 is top of vertical wall; 1,13 is face
cut(1, 12, "wall_top.png")
cut(2, 12, "wall_top_r.png")
cut(0, 12, "wall_top_l.png")

# Wall FACE (brick rows below cap)
cut(1, 16, "wall_face.png")  # 1,16-1,18 is a tall wall face
cut(2, 16, "wall_face_r.png")
cut(0, 16, "wall_face_l.png")

# Another face style from 1,3
cut(1, 3, "wall_brick.png")
cut(1, 4, "wall_brick2.png")

# Full small room template 3x4 tiles (frame + floor)
cut(0, 5, "room3x4.png", 3, 4)

# Wooden door 2-tile tall
cut(6, 19, "door_top.png")
cut(6, 20, "door_bot.png")

# Door frame empty arch
cut(4, 19, "arch_top.png")
cut(4, 20, "arch_bot.png")

# Water cells from 7,6 area
cut(7, 6, "water.png")
cut(8, 6, "water2.png")

# Stairs
cut(10, 8, "stairs.png")
cut(10, 9, "stairs2.png")

# Barred window
cut(8, 19, "bars_top.png")
cut(8, 20, "bars_bot.png")

# Contact sheet
names = [n for n in sorted(os.listdir(OUT)) if n.endswith(".png")]
prev = Image.new("RGBA", (10 * 64, ((len(names) + 9) // 10) * 64), (20, 20, 28, 255))
d = ImageDraw.Draw(prev)
for i, n in enumerate(names):
    t = Image.open(os.path.join(OUT, n))
    sc = min(56 // max(t.width, 1), 56 // max(t.height, 1)) or 1
    t2 = t.resize((t.width * max(1, 56 // max(t.width, 1)), t.height * max(1, 56 // max(t.height, 1))), Image.NEAREST)
    x, y = (i % 10) * 64, (i // 10) * 64
    prev.paste(t2, (x + 4, y + 4), t2)
    d.text((x + 2, y + 2), n[:10], fill=(255, 255, 0, 255))
prev.save(r"C:\Users\IHC\Documents\aether\tests\_v2_tiles.png")
print("preview done", len(names))
