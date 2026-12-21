# One-shot: expand Brasswater building footprints to full drawn mass.
# 1) Brasswater.tscn  — building Footprint/Shape: size=(W,H), position=(0,-H/2)
# 2) city_layout.json — placement["collision"] = [W, H, 0, -H/2]
# 3) navigation_grid.json — union of ALL footprint rects (grown 7px) + water polys + borders
# Run from project root: python tests/_expand_footprints.py
import json, re, sys

BASE = "assets/game/tiles/brasswater/Brasswater"
TSCN = f"{BASE}/scenes/Brasswater.tscn"
LAYOUT = f"{BASE}/data/city_layout.json"
NAV = f"{BASE}/data/navigation_grid.json"

src = open(TSCN, encoding="utf-8").read()
layout = json.load(open(LAYOUT, encoding="utf-8"))

# --- actor origins from the scene (ground truth) ---
# NOTE: match the position line EXPLICITLY (optional-group + greedy \s* eats the
# newline and silently yields (0,0) for every actor).
origins = {}
for m in re.finditer(
    r'\[node name="([^"]+)" type="Node2D" parent="Actors"\]\r?\n(?:position = Vector2\(([-\d.]+), ([-\d.]+)\)\r?\n)?',
    src,
):
    origins[m.group(1)] = (
        float(m.group(2)) if m.group(2) else 0.0,
        float(m.group(3)) if m.group(3) else 0.0,
    )
assert all(o != (0.0, 0.0) for o in origins.values()), "origin parse failed again"

buildings = [
    (i, p) for i, p in enumerate(layout["placements"]) if p.get("kind") == "building"
]
print(f"buildings to expand: {len(buildings)}")

# --- 1) patch scene: building footprint shape size + node position ---
new_rects = {}  # actor name -> Rect2(x, y, w, h) world
for i, p in buildings:
    actor = f"{i:03d}_{p['asset']}"
    if actor not in origins:
        sys.exit(f"actor node not found in scene: {actor}")
    W, H = float(p["width"]), float(p["height"])
    ox, oy = origins[actor]
    node_pat = (
        r'(\[node name="Shape" type="CollisionShape2D" '
        r'parent="Actors/' + re.escape(actor) + r'/Footprint"\]\s*(?:\r?\n)position = )Vector2\([-\d.]+, [-\d.]+\)'
    )
    src, n = re.subn(node_pat, r"\g<1>Vector2(0.000, %.3f)" % (-H / 2.0), src)
    if n != 1:
        sys.exit(f"shape node not patched for {actor} (matches={n})")
    # unique sub-resource for this footprint
    ref_pat = (
        r'\[node name="Shape" type="CollisionShape2D" '
        r'parent="Actors/' + re.escape(actor) + r'/Footprint"\][^\[]*?'
        r'shape = SubResource\("(S\d+)"\)'
    )
    m = re.search(ref_pat, src)
    if not m:
        sys.exit(f"sub_resource ref not found for {actor}")
    sid = m.group(1)
    sub_pat = (
        r'(\[sub_resource type="RectangleShape2D" id="' + sid + r'"\]\s*(?:\r?\n)size = )'
        r"Vector2\([-\d.]+, [-\d.]+\)"
    )
    src, n = re.subn(sub_pat, r"\g<1>Vector2(%.3f, %.3f)" % (W, H), src)
    if n != 1:
        sys.exit(f"sub_resource {sid} not patched for {actor} (matches={n})")
    new_rects[actor] = (ox - W / 2.0, oy - H, W, H)

# keep the pack tool's layout data in sync
for i, p in buildings:
    W, H = float(p["width"]), float(p["height"])
    p["collision"] = [W, H, 0.0, -H / 2.0]

# --- 2) collect prop rects (unchanged sizes) for the nav union ---
prop_rects = []
for m in re.finditer(
    r'\[node name="Shape" type="CollisionShape2D" parent="(Actors/[^"]+)/Footprint"\]\s*(?:\r?\n)?position = Vector2\(([-\d.]+), ([-\d.]+)\)\s*(?:\r?\n)shape = SubResource\("(S\d+)"\)',
    src,
):
    actor_path, sx, sy, sid = m.group(1), float(m.group(2)), float(m.group(3)), m.group(4)
    actor = actor_path.split("/")[1]
    if actor in new_rects:
        continue  # buildings already collected at full rect
    sm = re.search(
        r'\[sub_resource type="RectangleShape2D" id="' + sid + r'"\]\s*(?:\r?\n)size = Vector2\(([-\d.]+), ([-\d.]+)\)',
        src,
    )
    if not sm:
        continue
    w, h = float(sm.group(1)), float(sm.group(2))
    ox, oy = origins.get(actor, (0.0, 0.0))
    prop_rects.append((ox + sx - w / 2.0, oy + sy - h / 2.0, w, h))
print(f"prop rects included in nav: {len(prop_rects)}")

# --- write patched scene ---
open(TSCN, "w", encoding="utf-8", newline="").write(src)
json.dump(layout, open(LAYOUT, "w", encoding="utf-8"), indent=2, ensure_ascii=False)

# --- 3) regenerate navigation grid ---
all_rects = list(new_rects.values()) + prop_rects
water_polys = [
    [
        (1970, 530), (1970, 0), (1740, 0), (1740, 560), (1790, 850),
        (1790, 1142), (2070, 1142), (2070, 760),
    ],
    [
        (1850, 1690), (1850, 2398), (2329.73, 2398), (2370, 2320),
        (3180, 2320), (3180, 1600), (2340, 1600), (2070, 1410),
        (2070, 1232), (1790, 1232), (1790, 1400),
    ],
    [(1850, 2688), (2180, 2688), (2286.36, 2482), (1850, 2482)],
]
GROW = 7.0
grown = [(x - GROW, y - GROW, w + 2 * GROW, h + 2 * GROW) for (x, y, w, h) in all_rects]

def in_rect(px, py, r):
    return r[0] <= px <= r[0] + r[2] and r[1] <= py <= r[1] + r[3]

def in_poly(px, py, poly):
    inside = False
    n = len(poly)
    for i in range(n):
        x1, y1 = poly[i]
        x2, y2 = poly[(i + 1) % n]
        if (y1 > py) != (y2 > py) and px < (x2 - x1) * (py - y1) / (y2 - y1) + x1:
            inside = not inside
    return inside

W_CELLS, H_CELLS, CELL = 224, 168, 16
blocked = []
for cy in range(H_CELLS):
    for cx in range(W_CELLS):
        px, py = cx * CELL + 8, cy * CELL + 8
        solid = cx == 0 or cy == 0 or cx == W_CELLS - 1 or cy == H_CELLS - 1
        if not solid:
            solid = any(in_rect(px, py, r) for r in grown) or any(
                in_poly(px, py, poly) for poly in water_polys
            )
        if solid:
            blocked.append([cx, cy])
old = json.load(open(NAV, encoding="utf-8"))["blocked"]
json.dump(
    {"cell_size": 16, "width": W_CELLS, "height": H_CELLS, "blocked": blocked},
    open(NAV, "w", encoding="utf-8"),
)
print(f"nav cells: {len(old)} -> {len(blocked)} (delta {len(blocked) - len(old)})")

# --- report static spawn overlaps with the new building rects ---
spawns = {
    "Station Master Ivo": (2720, 380), "Traveler Nia": (2920, 420),
    "Quartermaster Brass": (1420, 1180), "Market Crier": (1280, 1260),
    "Ironmonger Brak": (2780, 1020), "Guard Rook": (3180, 1240),
    "Dockhand Vess": (2500, 2100), "Acolyte Pneuma": (680, 980),
    "Worker Pipkin": (720, 1980), "player": (2680, 400),
    "safe": (2660, 304), "crypt_door": (3280, 1100), "train_door": (2950, 264),
    "Odell_start": (2700, 430),
}
for name, (px, py) in spawns.items():
    hit = [a for a, r in new_rects.items() if in_rect(px, py, r)]
    if hit:
        print(f"OVERLAP {name} at ({px},{py}) inside {hit}")
print("done")
