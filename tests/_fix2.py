import os, re
from collections import Counter

PACK = r"C:\Users\IHC\Documents\aether\assets\game\tiles\brasswater\Brasswater"
scene = os.path.join(PACK, "scenes", "Brasswater.tscn")

# Fix any remaining assets/assets doubles across pack
for dirpath, _, files in os.walk(PACK):
    for fn in files:
        if not fn.endswith((".tscn", ".gd", ".tres")):
            continue
        p = os.path.join(dirpath, fn)
        t = open(p, encoding="utf-8").read()
        nt = t.replace("Brasswater/assets/assets/", "Brasswater/assets/")
        if nt != t:
            open(p, "w", encoding="utf-8").write(nt)
            print("fixed assets/assets in", fn)

text = open(scene, encoding="utf-8").read()
m = re.search(r'path="([^"]*player/mechanic_sheet\.png)"', text)
print("player:", m.group(1) if m else None)
m = re.search(r'path="([^"]*layers/00_terrain\.png)"', text)
print("terrain:", m.group(1) if m else None)

lines = text.splitlines(keepends=True)

# Find each warehouse Facade texture line and every 3rd+ warehouse node
wh_facade_lines = []
for i, line in enumerate(lines):
    if 'name="Facade"' in line and "warehouse" in line:
        # next lines have texture
        for j in range(i, min(i + 8, len(lines))):
            if 'ExtResource("47")' in lines[j]:
                wh_facade_lines.append((i, j, line))
                break

print("warehouse facades with tex 47:", len(wh_facade_lines))
print("sample facade header:", wh_facade_lines[0][2][:80] if wh_facade_lines else None)

# Apply: idx 1 -> red, idx 2 -> green, keep every 3rd
# Do from the end
for n, (hidx, tidx, _) in enumerate(list(reversed(wh_facade_lines))):
    pos = len(wh_facade_lines) - 1 - n  # original index 0..11
    if pos % 3 == 0:
        continue
    vid = "90_wh_red" if pos % 3 == 1 else "92_wh_gr"
    lines[tidx] = lines[tidx].replace('ExtResource("47")', f'ExtResource("{vid}")')
    # hide roof: find Roof after this building header
    for k in range(hidx, min(hidx + 20, len(lines))):
        if 'name="Roof"' in lines[k]:
            # insert visible=false after roof header if missing
            window = "".join(lines[k:k+6])
            if "visible = false" not in window:
                lines.insert(k + 1, "visible = false\n")
            break

# merchant houses id 27
mh = []
for i, line in enumerate(lines):
    if 'name="Facade"' in line and "merchant_house" in line:
        for j in range(i, min(i + 8, len(lines))):
            if 'ExtResource("27")' in lines[j]:
                mh.append((i, j, line))
                break
print("merchant default facades:", len(mh))
for pos, (hidx, tidx, _) in enumerate(list(reversed(mh))):
    pos = len(mh) - 1 - pos
    if pos % 3 == 0:
        continue
    vid = "94_mh_red" if pos % 3 == 1 else "96_mh_gr"
    lines[tidx] = lines[tidx].replace('ExtResource("27")', f'ExtResource("{vid}")')
    for k in range(hidx, min(hidx + 20, len(lines))):
        if 'name="Roof"' in lines[k]:
            window = "".join(lines[k:k+6])
            if "visible = false" not in window:
                lines.insert(k + 1, "visible = false\n")
            break

open(scene, "w", encoding="utf-8").write("".join(lines))
text = open(scene, encoding="utf-8").read()
print("90_wh_red count", text.count('ExtResource("90_wh_red")'))
print("92_wh_gr count", text.count('ExtResource("92_wh_gr")'))
print("94_mh_red count", text.count('ExtResource("94_mh_red")'))
