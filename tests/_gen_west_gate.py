"""Generate west-gate dungeon using CraftPix pixel_dungeon tiles (reference look)."""
import os, random

OUT = r"C:\Users\IHC\Documents\aether\scenes\world\east_dungeon.tscn"
BASE = "res://assets/game/tiles/pixel_dungeon/tiles/"
T = 32  # 16 * 2 scale

# Tile ids
FLOORS = [f"{30+i}_floor" for i in range(7)]
WALL_TOPS = [f"{40+i}_wtop" for i in range(4)]
WALL_FACES = [f"{44+i}_wface" for i in range(4)]
WALL_BLOCKS = [f"{48+i}_wblock" for i in range(4)]
WATER = [f"{52+i}_water" for i in range(3)]
DOOR = "55_door"
CHEST = "56_chest"
BARREL = "57_barrel"
CRATE = "58_crate"
TORCH = "59_torch"
TRAP = "60_trap"
GOLD = "61_gold"
POT = "62_pot"

FILES = {}
for i in range(7):
    FILES[FLOORS[i]] = f"floor{i}.png"
for i in range(4):
    FILES[WALL_TOPS[i]] = f"wall_top{i}.png"
for i in range(4):
    FILES[WALL_FACES[i]] = f"wall_face{i}.png"
for i in range(4):
    FILES[WALL_BLOCKS[i]] = f"wall_block{i}.png"
for i in range(3):
    FILES[WATER[i]] = f"water{i}.png"
FILES[DOOR] = "door0.png"
FILES[CHEST] = "chest0.png"
FILES[BARREL] = "barrel0.png"
FILES[CRATE] = "crate0.png"
FILES[TORCH] = "torch0.png"
FILES[TRAP] = "trap_spike0.png"
FILES[GOLD] = "gold0.png"
FILES[POT] = "pot0.png"

# Map grid: 0=floor 1=wall 2=door 3=chest 4=barrel 5=crate 6=torch 7=trap 8=water 9=gold 10=pot
W, H = 56, 28
g = [[1] * W for _ in range(H)]

def room(x0, y0, x1, y1, fill=0):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if 0 <= x < W and 0 <= y < H:
                g[y][x] = fill

def hall_h(x0, x1, y, half=1):
    room(x0, y - half, x1, y + half)

def hall_v(x, y0, y1, half=1):
    room(x - half, y0, x + half, y1)

def put(x, y, v):
    if 0 <= x < W and 0 <= y < H:
        g[y][x] = v

# === West Gate layout (matches reference style: thick walls, corridors, water) ===
# Entry chamber (west gate)
room(3, 11, 10, 17)
put(10, 14, 2)  # door

# Main corridor east
hall_h(10, 18, 14, 1)

# Great hall
room(18, 6, 32, 22)

# Side rooms off great hall
room(18, 3, 26, 5)     # north alcove
put(22, 5, 2)
hall_v(22, 5, 6, 0)

room(26, 23, 34, 25)   # south alcove
put(30, 23, 2)
hall_v(30, 22, 23, 0)

# Water basin (east of great hall)
room(28, 10, 36, 18, fill=8)
# walkway around water
room(27, 9, 37, 9)
room(27, 19, 37, 19)
room(27, 10, 27, 18)
room(37, 10, 37, 18)
put(32, 9, 6)  # torch over water edge

# Bridge over water
room(31, 12, 33, 16, fill=0)

# Door to east wing
put(37, 14, 2)
hall_h(37, 42, 14, 1)

# East wing (traps + treasure)
room(42, 8, 52, 20)
put(42, 14, 2)

# Boss nook far east
room(52, 11, 54, 17)
put(52, 14, 2)

# Props
# Entry
put(4, 12, 4); put(4, 16, 4); put(5, 14, 6); put(8, 12, 5); put(8, 16, 3)
put(6, 17, 9); put(7, 12, 10)

# Corridor torches
put(12, 13, 6); put(15, 15, 6)

# Great hall
put(19, 7, 6); put(31, 7, 6); put(19, 21, 6); put(31, 21, 6)
put(24, 10, 4); put(28, 18, 4); put(20, 16, 5); put(30, 8, 5)
put(22, 12, 9); put(26, 20, 9); put(25, 8, 3); put(21, 20, 10)

# North alcove
put(19, 4, 4); put(25, 4, 6)

# South alcove treasure
put(27, 24, 3); put(33, 24, 4); put(30, 25, 9); put(31, 24, 6)

# East wing traps and loot
put(43, 10, 7); put(45, 12, 7); put(47, 14, 7); put(49, 16, 7)
put(44, 18, 4); put(50, 10, 4); put(46, 9, 6); put(51, 19, 6)
put(48, 12, 3); put(50, 15, 9); put(44, 15, 5)

# Boss nook
put(53, 12, 3); put(53, 16, 4); put(53, 14, 6)

# Ensure doors stay doors
for x, y in [(10, 14), (22, 5), (30, 23), (37, 14), (42, 14), (52, 14)]:
    put(x, y, 2)

# --- Emit Godot scene ---
lines = []
def w(s=""):
    lines.append(s)

n_res = 27 + len(FILES) + 2
w(f"[gd_scene load_steps={n_res} format=3]")
w()
w('[ext_resource type="PackedScene" path="res://scenes/characters/player.tscn" id="1_player"]')
w('[ext_resource type="Script" path="res://scripts/combat/combat_area.gd" id="3_area"]')
w('[ext_resource type="PackedScene" path="res://scenes/characters/companion.tscn" id="4_comp"]')
w('[ext_resource type="PackedScene" path="res://scenes/characters/enemy.tscn" id="5_foe"]')
w('[ext_resource type="Resource" path="res://data/enemy_bone_soldier.tres" id="6_soldier"]')
w('[ext_resource type="Resource" path="res://data/enemy_bone_archer.tres" id="7_archer"]')
w('[ext_resource type="Resource" path="res://data/enemy_ghost.tres" id="8_ghost"]')
w('[ext_resource type="Resource" path="res://data/enemy_spider.tres" id="9_red"]')
w('[ext_resource type="Resource" path="res://data/enemy_warrior_skeleton.tres" id="10_warrior"]')
w('[ext_resource type="Resource" path="res://data/enemy_demon_skeleton.tres" id="11_demon"]')
w('[ext_resource type="Resource" path="res://data/enemy_crypt_mummy.tres" id="12_mummy"]')
w('[ext_resource type="Resource" path="res://data/enemy_brute.tres" id="13_brute"]')
w('[ext_resource type="Resource" path="res://data/enemy_bat.tres" id="14_obs"]')
w('[ext_resource type="Resource" path="res://data/enemy_dasher.tres" id="15_dasher"]')
w('[ext_resource type="Resource" path="res://data/enemy_slime_violet.tres" id="16_slime"]')
w('[ext_resource type="Resource" path="res://data/link_twin_strike.tres" id="17_link"]')
w('[ext_resource type="Script" path="res://scripts/combat/shake_camera.gd" id="18_shake"]')
w('[ext_resource type="PackedScene" path="res://scenes/world/exit_door.tscn" id="19_door"]')
w('[ext_resource type="PackedScene" path="res://scenes/world/safe_point.tscn" id="20_safe"]')
w('[ext_resource type="PackedScene" path="res://scenes/world/dialogue_panel.tscn" id="21_dlg"]')
w('[ext_resource type="PackedScene" path="res://scenes/world/quest_panel.tscn" id="22_qp"]')
w('[ext_resource type="PackedScene" path="res://scenes/ui/pause_panel.tscn" id="23_pause"]')
w('[ext_resource type="Script" path="res://scripts/world/enemy_spawner.gd" id="26_spawn"]')
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Lich_shadow1.png" id="27_lich"]')
w('[ext_resource type="Script" path="res://scripts/world/hazard_trap.gd" id="28_trap"]')

rid = 30
for tid, fn in FILES.items():
    w(f'[ext_resource type="Texture2D" path="{BASE}{fn}" id="{tid}"]')
w()
w('[sub_resource type="RectangleShape2D" id="Rect_tile"]')
w(f"size = Vector2({T}, {T})")
w()

w('[node name="WestGateDungeon" type="Node2D"]')
w()
w('[node name="CanvasModulate" type="CanvasModulate" parent="."]')
w("color = Color(0.78, 0.80, 0.88, 1)")
w()

# Origin so entry center is near (-700, 0)
def wx(gx):
    return (gx - 6) * T - 700

def wy(gy):
    return (gy - 14) * T

w('[node name="Ground" type="Node2D" parent="."]')
w()
rng = random.Random(7)
floor_ids = FLOORS
n_floor = 0
for y in range(H):
    for x in range(W):
        v = g[y][x]
        if v == 1:
            continue
        px, py = wx(x), wy(y)
        if v == 8:
            w(f'[node name="Wt{n_floor}" type="Sprite2D" parent="Ground"]')
            w(f"position = Vector2({px}, {py})")
            w(f'texture = ExtResource("{WATER[rng.randrange(3)]}")')
            w("scale = Vector2(2, 2)")
            w()
        else:
            w(f'[node name="Fl{n_floor}" type="Sprite2D" parent="Ground"]')
            w(f"position = Vector2({px}, {py})")
            w(f'texture = ExtResource("{floor_ids[rng.randrange(len(floor_ids))]}")')
            w("scale = Vector2(2, 2)")
            w()
        n_floor += 1

w('[node name="Walls" type="Node2D" parent="."]')
w()
nw = 0
for y in range(H):
    for x in range(W):
        if g[y][x] != 1:
            continue
        adj = False
        below_floor = False
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                nx, ny = x + dx, y + dy
                if 0 <= nx < W and 0 <= ny < H and g[ny][nx] != 1:
                    adj = True
                    if dy == 1 and dx == 0:
                        below_floor = True
        if not adj:
            continue
        px, py = wx(x), wy(y)
        if below_floor:
            tex = WALL_FACES[rng.randrange(4)]
        elif y > 0 and g[y - 1][x] != 1:
            tex = WALL_TOPS[rng.randrange(4)]
        else:
            tex = WALL_BLOCKS[rng.randrange(4)]
        w(f'[node name="W{nw}" type="StaticBody2D" parent="Walls"]')
        w(f"position = Vector2({px}, {py})")
        w()
        w(f'[node name="Col" type="CollisionShape2D" parent="Walls/W{nw}"]')
        w('shape = SubResource("Rect_tile")')
        w()
        w(f'[node name="Vis" type="Sprite2D" parent="Walls/W{nw}"]')
        w(f'texture = ExtResource("{tex}")')
        w("scale = Vector2(2, 2)")
        w()
        nw += 1

w('[node name="Decor" type="Node2D" parent="."]')
w("y_sort_enabled = true")
w()
prop_tex = {3: CHEST, 4: BARREL, 5: CRATE, 6: TORCH, 7: TRAP, 9: GOLD, 10: POT}
nd = 0
for y in range(H):
    for x in range(W):
        v = g[y][x]
        if v not in prop_tex:
            continue
        px, py = wx(x), wy(y)
        w(f'[node name="D{nd}" type="Sprite2D" parent="Decor"]')
        w(f"position = Vector2({px}, {py - 6})")
        w(f'texture = ExtResource("{prop_tex[v]}")')
        w("scale = Vector2(2, 2)")
        w()
        if v == 7:
            w(f'[node name="T{nd}" type="Node2D" parent="Decor"]')
            w(f"position = Vector2({px}, {py})")
            w('script = ExtResource("28_trap")')
            w()
        nd += 1

# Lich boss
w('[node name="Lich" type="Sprite2D" parent="Decor"]')
w(f"position = Vector2({wx(53)}, {wy(14) - 30})")
w('texture = ExtResource("27_lich")')
w("scale = Vector2(1.1, 1.1)")
w("z_index = 2")
w()

# Entities
w('[node name="Entities" type="Node2D" parent="."]')
w("y_sort_enabled = true")
w()
w('[node name="Player" parent="Entities" instance=ExtResource("1_player")]')
w(f"position = Vector2({wx(6)}, {wy(14)})")
w()
w('[node name="Camera2D" type="Camera2D" parent="Entities/Player"]')
w("position_smoothing_enabled = true")
w("position_smoothing_speed = 8.0")
w('script = ExtResource("18_shake")')
w()
w('[node name="Wisp" parent="Entities" instance=ExtResource("4_comp")]')
w(f"position = Vector2({wx(7)}, {wy(15)})")
w()
w('[node name="CombatArea" type="Node2D" parent="Entities"]')
w('script = ExtResource("3_area")')
w('burst_link = ExtResource("17_link")')
w()
w('[node name="Beacon" parent="Entities" instance=ExtResource("20_safe")]')
w(f"position = Vector2({wx(4)}, {wy(14)})")
w()
w('[node name="Dialogue" parent="Entities" instance=ExtResource("21_dlg")]')
w()
w('[node name="QuestLog" parent="Entities" instance=ExtResource("22_qp")]')
w()
w('[node name="PauseMenu" parent="Entities" instance=ExtResource("23_pause")]')
w()
w('[node name="DoorExit" parent="Entities" instance=ExtResource("19_door")]')
w(f"position = Vector2({wx(3)}, {wy(14)})")
w('target_scene = "res://scenes/world/world.tscn"')
w('target_spawn = "WestEntry"')
w("return_to_last = true")
w('door_name = "Leave to West Gate"')
w()
w('[node name="Label" type="Label" parent="Entities/DoorExit"]')
w("offset_left = -10.0")
w("offset_top = -50.0")
w("offset_right = 90.0")
w("offset_bottom = -30.0")
w('text = "< Exit"')
w()

def enemy(name, gx, gy, res):
    w(f'[node name="{name}" parent="Entities" instance=ExtResource("5_foe")]')
    w(f"position = Vector2({wx(gx)}, {wy(gy)})")
    w(f"enemy_data = ExtResource(\"{res}\")")
    w()

# Great hall fight
enemy("SolA", 21, 10, "6_soldier")
enemy("SolB", 28, 12, "6_soldier")
enemy("SolC", 24, 18, "6_soldier")
enemy("RedA", 30, 16, "9_red")
enemy("GhostA", 20, 16, "8_ghost")
enemy("ArchA", 26, 8, "7_archer")

# Alcoves
enemy("ObsA", 22, 4, "14_obs")
enemy("MumA", 30, 24, "12_mummy")

# East wing
enemy("DashA", 45, 12, "15_dasher")
enemy("SolD", 48, 16, "6_soldier")
enemy("WarA", 46, 10, "10_warrior")
enemy("DemA", 50, 14, "11_demon")
enemy("BruteA", 44, 18, "13_brute")

# Boss
enemy("WarBoss", 53, 14, "10_warrior")
enemy("ArchB", 53, 12, "7_archer")
enemy("RedB", 53, 16, "9_red")

w('[node name="SpawnerHall" parent="Entities" type="Node2D"]')
w(f"position = Vector2({wx(25)}, {wy(14)})")
w('script = ExtResource("26_spawn")')
w("trigger_radius = 220.0")
w('enemies = Array[Resource("res://resources/enemy_data.gd")]([ExtResource("6_soldier"), ExtResource("8_ghost")])')
w()

# UI
w('[node name="UI" type="CanvasLayer" parent="."]')
w()
w('[node name="TestUI" type="Control" parent="UI"]')
w("anchors_preset = 15")
w("anchor_right = 1.0")
w("anchor_bottom = 1.0")
w("mouse_filter = 2")
w()
for name, typ, x0, y0, x1, y1 in [
    ("HUD_HP", "ProgressBar", 20, 100, 220, 122),
    ("HUD_HPText", "Label", 225, 100, 340, 122),
    ("HUD_Pressure", "ProgressBar", 20, 128, 220, 150),
    ("HUD_PressureText", "Label", 225, 128, 420, 150),
    ("HUD_Resonance", "ProgressBar", 20, 156, 220, 178),
    ("HUD_ResonanceLabel", "Label", 20, 182, 400, 204),
    ("HUD_Burst", "Label", 20, 208, 320, 230),
    ("GoldLabel", "Label", 20, 236, 200, 258),
    ("QuestLabel", "Label", 360, 100, 900, 130),
    ("BossBar", "ProgressBar", 400, 20, 900, 48),
    ("BossName", "Label", 400, 50, 900, 72),
    ("CombatMessage", "Label", 360, 76, 900, 100),
]:
    w(f'[node name="{name}" type="{typ}" parent="UI/TestUI"]')
    w("unique_name_in_owner = true")
    w(f"offset_left = {float(x0)}")
    w(f"offset_top = {float(y0)}")
    w(f"offset_right = {float(x1)}")
    w(f"offset_bottom = {float(y1)}")
    if typ == "ProgressBar":
        w("show_percentage = false")
    w()

for i, b in enumerate(["AbilityLight", "AbilityHeavy", "AbilityDash", "AbilityBurst",
                        "AbilityAlly", "AbilityPotion", "AbilityParry", "AbilityMark"]):
    w(f'[node name="{b}" type="Button" parent="UI/TestUI"]')
    w("unique_name_in_owner = true")
    w("offset_left = 880.0")
    w(f"offset_top = {100.0 + i * 40.0}")
    w("offset_right = 1130.0")
    w(f"offset_bottom = {132.0 + i * 40.0}")
    w(f'text = "{b.replace("Ability", "")}"')
    w()

w('[node name="Markers" type="Node2D" parent="."]')
w()
w('[node name="Spawn_Entry" type="Marker2D" parent="Markers"]')
w(f"position = Vector2({wx(6)}, {wy(14)})")
w()

open(OUT, "w", encoding="utf-8").write("\n".join(lines) + "\n")
print("wrote", OUT, "lines", len(lines), "floors", n_floor, "walls", nw, "props", nd)
