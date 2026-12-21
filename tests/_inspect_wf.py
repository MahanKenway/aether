from PIL import Image, ImageDraw
import os

base = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\PNG"
files = [
    "walls_floor.png",
    "Objects.png",
    "trap_animation.png",
    "doors_lever_chest_animation.png",
    "fire_animation.png",
    "decorative_cracks_floor.png",
    "decorative_cracks_walls.png",
    "Water_coasts_animation.png",
]
for n in files:
    p = os.path.join(base, n)
    im = Image.open(p)
    print(f"{n}: {im.size}")

# Grid preview walls_floor
im = Image.open(os.path.join(base, "walls_floor.png")).convert("RGBA")
T = 16
cols, rows = im.width // T, im.height // T
print(f"walls_floor grid {cols}x{rows}")
sc = 4
prev = im.resize((im.width * sc, im.height * sc), Image.NEAREST)
d = ImageDraw.Draw(prev)
for c in range(cols + 1):
    d.line([(c * T * sc, 0), (c * T * sc, prev.height)], fill=(255, 0, 0, 150))
for r in range(rows + 1):
    d.line([(0, r * T * sc), (prev.width, r * T * sc)], fill=(255, 0, 0, 150))
for r in range(rows):
    for c in range(cols):
        d.text((c * T * sc + 2, r * T * sc + 2), f"{c},{r}", fill=(255, 255, 0, 255))
prev.save(r"C:\Users\IHC\Documents\aether\tests\_wf_grid.png")

# Objects and traps
for name, out in [("Objects.png", "_obj_grid.png"), ("trap_animation.png", "_trap_grid.png"),
                  ("doors_lever_chest_animation.png", "_door_grid.png")]:
    im = Image.open(os.path.join(base, name)).convert("RGBA")
    sc = 4 if im.width < 300 else 2
    im.resize((im.width * sc, im.height * sc), Image.NEAREST).save(
        rf"C:\Users\IHC\Documents\aether\tests\{out}"
    )
    print("saved", out, im.size)
print("done")
