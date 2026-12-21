import json, os
from collections import Counter

base = r"C:\Users\IHC\Documents\aether\assets\game\tiles\brasswater\Brasswater"
layout = json.load(open(os.path.join(base, "data/city_layout.json")))

print("size", layout["size"], "spawn", layout["spawn"])
print("districts:")
for d in layout["districts"]:
    print(" ", d["name"], d["rect"])

kinds = Counter()
assets = Counter()
emptyish = []
for p in layout["placements"]:
    kinds[p.get("kind", "?")] += 1
    assets[p.get("asset", "?")] += 1

print("\nkinds", kinds)
print("\ntop assets:")
for a, c in assets.most_common(30):
    print(f"  {c:3d}  {a}")

# worker house color variants
for key in ["worker_house", "worker_house_red", "worker_house_green",
            "worker_row", "worker_row_red", "worker_row_green",
            "warehouse", "warehouse_red", "warehouse_green",
            "merchant_house", "merchant_house_red", "merchant_house_green"]:
    print(f"count {key}: {assets.get(key, 0)}")

print("\neffects", len(layout["effects"]), Counter(e["animation"] for e in layout["effects"]))

# Check which building prefabs exist but are unused in layout
bdir = os.path.join(base, "assets/buildings")
avail = set()
for n in os.listdir(bdir):
    if n.endswith(".png") and not n.endswith("_base.png") and not n.endswith("_roof.png"):
        avail.add(n[:-4])
used = set(assets)
print("\navailable buildings not in layout:", sorted(avail - used))
print("layout buildings missing files:", sorted(u for u in used if u not in avail and not u.startswith("pipe")))
