"""Integrate Brasswater pack into Aether: rewrite res:// paths, diversify houses."""
import os, re, json, shutil

ROOT = r"C:\Users\IHC\Documents\aether"
PACK = os.path.join(ROOT, r"assets\game\tiles\brasswater\Brasswater")
PREFIX = "res://assets/game/tiles/brasswater/Brasswater/"

# 1) Rewrite paths in every .tscn / .gd / .tres under the pack
rewrites = [
    ("res://assets/", PREFIX + "assets/"),
    ("res://scripts/", PREFIX + "scripts/"),
    ("res://data/", PREFIX + "data/"),
    ("res://scenes/prefabs/", PREFIX + "scenes/prefabs/"),
    ("res://tools/", PREFIX + "tools/"),
]

changed = 0
for dirpath, _, files in os.walk(PACK):
    for fn in files:
        if not fn.endswith((".tscn", ".gd", ".tres", ".gdshader")):
            continue
        path = os.path.join(dirpath, fn)
        text = open(path, encoding="utf-8").read()
        orig = text
        for old, new in rewrites:
            text = text.replace(old, new)
        if text != orig:
            open(path, "w", encoding="utf-8").write(text)
            changed += 1
print(f"rewrote paths in {changed} files")

# 2) Diversify warehouses / merchant houses in Brasswater.tscn
scene = os.path.join(PACK, "scenes", "Brasswater.tscn")
text = open(scene, encoding="utf-8").read()

# Add new ext_resources for unused color variants if missing
extra = """[ext_resource type="Texture2D" path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/warehouse_red_base.png" id="90_wh_red"]
[ext_resource type="Texture2D" path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/warehouse_red_roof.png" id="91_wh_red_r"]
[ext_resource type="Texture2D" path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/warehouse_green_base.png" id="92_wh_gr"]
[ext_resource type="Texture2D" path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/warehouse_green_roof.png" id="93_wh_gr_r"]
[ext_resource type="Texture2D" path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/merchant_house_red_base.png" id="94_mh_red"]
[ext_resource type="Texture2D" path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/merchant_house_red_roof.png" id="95_mh_red_r"]
[ext_resource type="Texture2D" path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/merchant_house_green_base.png" id="96_mh_gr"]
[ext_resource type="Texture2D" path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/merchant_house_green_roof.png" id="97_mh_gr_r"]
[ext_resource type="Texture2D" path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/worker_house_red_base.png" id="98_hs_red"]
[ext_resource type="Texture2D" path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/worker_house_red_roof.png" id="99_hs_red_r"]
[ext_resource type="Texture2D" path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/worker_row_green_base.png" id="100_row_gr"]
[ext_resource type="Texture2D" path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/worker_row_green_roof.png" id="101_row_gr_r"]
"""

if "id=\"90_wh_red\"" not in text:
    # insert after last ext_resource
    last = text.rfind("[ext_resource")
    end = text.find("\n", last) + 1
    text = text[:end] + extra + text[end:]

# Find warehouse/merchant/worker nodes and retexture every 3rd to a variant
# Pattern: [node name="NNN_warehouse" ...] ... [node name="Facade" ...] texture = ExtResource("47")
# We'll walk nodes named *warehouse* / *merchant_house* / *worker_house* / *worker_row* (not already colored)

def retexture_block(text, name_substr, base_id, roof_id, variants):
    """For matching building nodes, cycle variants on every Nth occurrence."""
    # Find all node headers for this building type
    pattern = re.compile(
        r'(\[node name="(\d+)_%s(?:_[a-z]+)?" type="Node2D" parent="Actors"\].*?)(?=\n\[node name="|\Z)'
        % re.escape(name_substr),
        re.S,
    )
    count = 0
    def repl(m):
        nonlocal count
        block = m.group(1)
        # skip if already using a color-specific base id
        if any(v[0] in block for v in variants):
            count += 1
            return block
        idx = count
        count += 1
        if idx % 3 == 0 or not variants:
            return block
        pick = variants[0] if idx % 3 == 1 else variants[-1]
        bid, rid = pick
        block = re.sub(r'texture = ExtResource\("%s"\)' % base_id, 'texture = ExtResource("%s")' % bid, block, count=1)
        block = re.sub(r'texture = ExtResource\("%s"\)' % roof_id, 'texture = ExtResource("%s")' % rid, block, count=1)
        return block
    new_text, n = pattern.subn(repl, text)
    print(f"  scanned {name_substr}: {count} nodes")
    return new_text

# Original ids after path rewrite still use numeric ids 47 (warehouse), 27 (merchant), 23 (worker_house), 29 (worker_row)
text = retexture_block(text, "warehouse", "47", "48", [("90_wh_red", "91_wh_red_r"), ("92_wh_gr", "93_wh_gr_r")])
text = retexture_block(text, "merchant_house", "27", "28", [("94_mh_red", "95_mh_red_r"), ("96_mh_gr", "97_mh_gr_r")])
text = retexture_block(text, "worker_house", "23", "24", [("98_hs_red", "99_hs_red_r")])
text = retexture_block(text, "worker_row", "29", "30", [("100_row_gr", "101_row_gr_r")])

# Bump load_steps to include new resources
m = re.search(r"load_steps=(\d+)", text)
if m:
    steps = int(m.group(1)) + 12
    text = re.sub(r"load_steps=\d+", f"load_steps={steps}", text, count=1)

open(scene, "w", encoding="utf-8").write(text)
print("Brasswater.tscn diversified and saved")

# 3) Copy water shader reference if needed - already rewritten
print("done")
