"""Extract real water tile and solid wall fill; preview a denser layout."""
from PIL import Image
import os

BASE = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\PNG"
CLEAN = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\clean"
T = 16

# Water sheet
wc = Image.open(os.path.join(BASE, "Water_coasts_animation.png")).convert("RGBA")
print("water sheet", wc.size, "grid", wc.width // T, "x", wc.height // T)
# Save grid
from PIL import ImageDraw
sc = 4
prev = Image.new("RGBA", (min(wc.width, 176) * sc, min(wc.height, 176) * sc), (10,10,20,255))
d = ImageDraw.Draw(prev)
for r in range(min(wc.height // T, 11)):
    for c in range(min(wc.width // T, 11)):
        t = wc.crop((c*T, r*T, (c+1)*T, (r+1)*T)).resize((T*sc, T*sc), Image.NEAREST)
        prev.paste(t, (c*T*sc, r*T*sc), t)
        d.text((c*T*sc+2, r*T*sc+2), f"{c},{r}", fill=(255,255,0,255))
prev.save(r"C:\Users\IHC\Documents\aether\tests\_water_grid.png")

# Extract likely deep water cells (center of water areas)
for c, r in [(4, 4), (5, 4), (4, 5), (5, 5), (3, 3)]:
    t = wc.crop((c*T, r*T, (c+1)*T, (r+1)*T))
    t.save(os.path.join(CLEAN, f"water_{c}_{r}.png"))
    print("water", c, r)

# Solid wall fill from walls_floor - use 1,4 brick face as full fill
wf = Image.open(os.path.join(BASE, "walls_floor.png")).convert("RGBA")
# 1,4 is brick rows - good wall fill
wf.crop((1*T, 4*T, 2*T, 5*T)).save(os.path.join(CLEAN, "wall_fill.png"))
# 1,12 vertical wall fill
wf.crop((1*T, 12*T, 2*T, 13*T)).save(os.path.join(CLEAN, "wall_vfill.png"))
print("wall fills saved")

# Preview water candidates
cands = ["water_4_4.png", "water_5_5.png", "floor.png", "wall_fill.png", "wall_top.png"]
p = Image.new("RGBA", (5*48, 48), (20,20,30,255))
for i, n in enumerate(cands):
    t = Image.open(os.path.join(CLEAN, n)).resize((48,48), Image.NEAREST)
    p.paste(t, (i*48, 0), t)
p.resize((5*96, 96), Image.NEAREST).save(r"C:\Users\IHC\Documents\aether\tests\_cands.png")
print("cands preview")
