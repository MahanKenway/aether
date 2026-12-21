from PIL import Image
import os
base = r"C:\Users\IHC\Documents\aether\assets\game\tiles\undead_tileset\PNG"
names = [
    "Objects.png",
    "Ground_rocks.png",
    "Details.png",
    "Objects_separately/Lich_shadow1.png",
    "Objects_separately/Pile_sculls_shadow1.png",
    "Objects_separately/Grave_shadow1_1.png",
    "Objects_separately/Bones_shadow1_1.png",
    "Objects_separately/Scull_door_shadow1.png",
    "Objects_separately/Ruin_shadow1_1.png",
    "Objects_separately/Dead_tree_shadow1_1.png",
    "Objects_separately/Crystal_shadow1_1.png",
    "Objects_separately/Thorn_plant_shadow1_1.png",
    "Objects_separately/Rock_shadow1_1.png",
    "Objects_separately/Broken_tree_shadow1_1.png",
    "Objects_separately/Plant_shadow1_1.png",
]
for n in names:
    p = os.path.join(base, n)
    if os.path.exists(p):
        im = Image.open(p)
        print(f"{n}: {im.size}")
    else:
        print(n, "MISSING")

# save previews of key objects
out = r"C:\Users\IHC\Documents\aether\tests"
for n, dest in [
    ("Objects_separately/Lich_shadow1.png", "_undead_lich.png"),
    ("Objects_separately/Scull_door_shadow1.png", "_undead_door.png"),
    ("Objects_separately/Pile_sculls_shadow1.png", "_undead_skulls.png"),
    ("Objects.png", "_undead_objects.png"),
    ("Ground_rocks.png", "_undead_ground.png"),
]:
    p = os.path.join(base, n)
    if os.path.exists(p):
        im = Image.open(p).convert("RGBA")
        sc = 2 if im.width < 400 else 1
        im.resize((im.width * sc, im.height * sc), Image.NEAREST).save(os.path.join(out, dest))
        print("preview", dest)
