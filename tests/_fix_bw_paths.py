"""Fix any remaining broken Brasswater res:// paths and drop missing preload."""
import os, re

PACK = r"C:\Users\IHC\Documents\aether\assets\game\tiles\brasswater\Brasswater"
fixed = 0
for dirpath, _, files in os.walk(PACK):
    for fn in files:
        if not fn.endswith((".tscn", ".gd", ".tres", ".gdshader")):
            continue
        p = os.path.join(dirpath, fn)
        t = open(p, encoding="utf-8").read()
        orig = t
        # shader lives under scripts/, not assets/scripts/
        t = t.replace(
            "res://assets/game/tiles/brasswater/Brasswater/assets/scripts/",
            "res://assets/game/tiles/brasswater/Brasswater/scripts/",
        )
        # collapse accidental assets/assets
        t = t.replace(
            "res://assets/game/tiles/brasswater/Brasswater/assets/assets/",
            "res://assets/game/tiles/brasswater/Brasswater/assets/",
        )
        if t != orig:
            open(p, "w", encoding="utf-8").write(t)
            fixed += 1
print("fixed files", fixed)

# Verify critical files exist
checks = [
    "scripts/water.gdshader",
    "assets/layers/00_terrain.png",
    "assets/props/steam_locomotive.png",
    "assets/animations/light_falloff.png",
    "assets/buildings/warehouse_red.png",
    "data/city_layout.json",
    "scenes/Brasswater.tscn",
]
for c in checks:
    ok = os.path.exists(os.path.join(PACK, c))
    print(("OK " if ok else "MISSING "), c)
