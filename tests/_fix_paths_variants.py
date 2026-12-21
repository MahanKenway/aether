"""Fix doubled Brasswater paths and apply house color variants."""
import os, re

PACK = r"C:\Users\IHC\Documents\aether\assets\game\tiles\brasswater\Brasswater"
DOUBLE = "res://assets/game/tiles/brasswater/Brasswater/assets/game/tiles/brasswater/Brasswater/"
SINGLE = "res://assets/game/tiles/brasswater/Brasswater/assets/"

fixed_files = 0
for dirpath, _, files in os.walk(PACK):
    for fn in files:
        if not fn.endswith((".tscn", ".gd", ".tres", ".gdshader")):
            continue
        path = os.path.join(dirpath, fn)
        text = open(path, encoding="utf-8").read()
        if DOUBLE not in text:
            continue
        text = text.replace(DOUBLE, SINGLE)
        # also collapse any triple
        text = text.replace(SINGLE + "game/tiles/brasswater/Brasswater/assets/", SINGLE)
        open(path, "w", encoding="utf-8").write(text)
        fixed_files += 1
print("fixed double paths in", fixed_files, "files")

scene = os.path.join(PACK, "scenes", "Brasswater.tscn")
text = open(scene, encoding="utf-8").read()
# sanity check player path
if "player/mechanic_sheet.png" in text:
    m = re.search(r'path="([^"]*player/mechanic_sheet\.png)"', text)
    print("player path:", m.group(1) if m else "NOT FOUND")

lines = text.splitlines(keepends=True)
# Map: we will retexture warehouses (id 47 facade / 48 roof) in a cycle
# Collect indices of warehouse Facade texture lines and Roof texture lines

# Parse building nodes: name -> {facade_line, roof_line, facade_tex, roof_tex}
i = 0
buildings = []  # list of dicts
while i < len(lines):
    m = re.match(r'\[node name="(\d+)_(warehouse|merchant_house|worker_house|worker_row)" type="Node2D" parent="Actors"\]', lines[i])
    if not m:
        i += 1
        continue
    name = m.group(1) + "_" + m.group(2)
    kind = m.group(2)
    facade_i = roof_i = None
    facade_tex = roof_tex = None
    j = i + 1
    while j < len(lines) and not lines[j].startswith('[node name="'):
        j += 1
    # within this and following sibling children until next top-level Actors node
    # children are between i and next Actors sibling
    k = i + 1
    while k < len(lines):
        if lines[k].startswith('[node name="') and 'parent="Actors"' in lines[k] and k != i:
            break
        if 'name="Facade"' in lines[k]:
            facade_i = k
            for t in range(k, min(k + 10, len(lines))):
                mt = re.search(r'texture = ExtResource\("([^"]+)"\)', lines[t])
                if mt:
                    facade_tex = mt.group(1)
                    break
        if 'name="Roof"' in lines[k]:
            roof_i = k
            for t in range(k, min(k + 10, len(lines))):
                mt = re.search(r'texture = ExtResource\("([^"]+)"\)', lines[t])
                if mt:
                    roof_tex = mt.group(1)
                    break
        k += 1
    buildings.append({
        "name": name, "kind": kind,
        "facade_i": facade_i, "roof_i": roof_i,
        "facade_tex": facade_tex, "roof_tex": roof_tex,
    })
    i += 1

print("found buildings", len(buildings))
from collections import Counter
print(Counter((b["kind"], b["facade_tex"]) for b in buildings))

# Apply variants: for each kind with only default texture, cycle red/green
# Defaults: warehouse=47, merchant_house=27, worker_house=23, worker_row=29
# Note worker_row_red already uses other ids

DEFAULT = {"warehouse": ("47", "48"), "merchant_house": ("27", "28"),
           "worker_house": ("23", "24"), "worker_row": ("29", "30")}
VARIANTS = {
    "warehouse": [("90_wh_red", "91_wh_red_r"), ("92_wh_gr", "93_wh_gr_r")],
    "merchant_house": [("94_mh_red", "95_mh_red_r"), ("96_mh_gr", "97_mh_gr_r")],
    "worker_house": [("98_hs_red", "99_hs_red_r")],
    "worker_row": [("100_row_gr", "101_row_gr_r")],
}

# Build replacements from end so indices stay valid
replacements = []  # (line_idx, old_substr, new_line_content) - we'll do texture line replace + roof hide

by_kind = {}
for b in buildings:
    by_kind.setdefault(b["kind"], []).append(b)

for kind, nodes in by_kind.items():
    if kind not in DEFAULT:
        continue
    df, dr = DEFAULT[kind]
    variants = VARIANTS[kind]
    default_nodes = [b for b in nodes if b["facade_tex"] == df]
    print(f"{kind}: {len(default_nodes)} default of {len(nodes)}")
    for idx, b in enumerate(default_nodes):
        if idx % 3 == 0:
            continue  # keep some defaults
        vid, vrid = variants[0] if idx % 3 == 1 else variants[-1]
        if b["facade_i"] is not None:
            replacements.append((b["facade_i"], f'texture = ExtResource("{df}")',
                                 f'texture = ExtResource("{vid}")\n'))
        if b["roof_i"] is not None:
            # use full composite on facade; hide roof to avoid double draw
            replacements.append((b["roof_i"], None, None, "hide_roof"))

# Apply from bottom
replacements.sort(key=lambda x: -x[0])
for rep in replacements:
    if len(rep) == 4 and rep[3] == "hide_roof":
        idx = rep[0]
        if "visible = false" not in lines[idx]:
            # insert after header line
            lines.insert(idx + 1, "visible = false\n")
    else:
        idx, old, new = rep
        if old and old in lines[idx]:
            lines[idx] = lines[idx].replace(old, new)

open(scene, "w", encoding="utf-8").write("".join(lines))
print("variants applied and saved")

# verify
text = open(scene, encoding="utf-8").read()
print("warehouse_red uses:", text.count('ExtResource("90_wh_red")'))
print("double path remains:", DOUBLE in text)
