"""Extract bright water and fire torch from packs for dungeon polish."""
from PIL import Image
import os

pd = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\PNG"
out = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\v2"
os.makedirs(out, exist_ok=True)
T = 16

# Water from Water_coasts_animation - find blue water tiles
wc = Image.open(os.path.join(pd, "Water_coasts_animation.png")).convert("RGBA")
print("water coasts", wc.size)
# Save a grid preview
sc = 3
prev = wc.resize((wc.width * sc, wc.height * sc), Image.NEAREST)
prev.save(r"C:\Users\IHC\Documents\aether\tests\_water_coasts.png")

# Fire from fire_animation
fire = Image.open(os.path.join(pd, "fire_animation.png")).convert("RGBA")
print("fire", fire.size)
fire.resize((fire.width * 3, fire.height * 3), Image.NEAREST).save(r"C:\Users\IHC\Documents\aether\tests\_fire_anim.png")

# Try middle of water sheet for open water
for c, r, name in [(8, 4, "water_open.png"), (9, 4, "water_open2.png"), (10, 4, "water_open3.png"),
                   (8, 5, "water_open4.png"), (7, 8, "water_bright.png")]:
    t = wc.crop((c * T, r * T, (c + 1) * T, (r + 1) * T))
    # check if mostly blue
    px = list(t.getdata())
    blues = sum(1 for p in px if p[3] > 128 and p[2] > p[0] and p[2] > 80)
    print(name, c, r, "blue%", blues * 100 // max(1, len(px)))
    t.save(os.path.join(out, name))

# Fire torch frame
for c, r, name in [(2, 1, "fire_a.png"), (3, 1, "fire_b.png"), (2, 2, "fire_c.png")]:
    t = fire.crop((c * T, r * T, (c + 1) * T, (r + 1) * T))
    t.save(os.path.join(out, name))
    print(name)
print("done")
