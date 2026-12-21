"""Generate east_dungeon.tscn — tiled stone crypt like the reference dungeon art."""
import os, random

OUT = r"C:\Users\IHC\Documents\aether\scenes\world\east_dungeon.tscn"
T = 32  # tile size on screen (16 source * 2)

# Tile resource names
FLOORS = ["34_floor", "35_floor", "36_floor", "37_floor", "38_floor", "39_floor", "40_floor", "41_floor"]
WALL = "32_wall"
WALL2 = "33_wall"
DOOR = "42_door"
CHEST = "44_chest"
BARREL = "45_barrel"
TORCH = "46_torch"
FENCE = "47_fence"
CRATE = "49_crate"
LADDER = "48_ladder"
POT = "51_pot"

# Map: 0 floor, 1 wall, 2 door, 3 chest, 4 barrel, 5 torch, 6 fence, 7 crate, 8 pot, 9 water
# Layout 48 cols x 22 rows, origin at top-left of entry
# Design: winding corridor + 4 rooms + boss hall + treasure (like reference)

W, H = 52, 24
grid = [[1] * W for _ in range(H)]  # start all wall

def carve_room(x0, y0, x1, y1):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if 0 <= x < W and 0 <= y < H:
                grid[y][x] = 0

def carve_hall(x0, x1, y, half=1):
    carve_room(x0, y - half, x1, y + half)

def carve_vhall(x, y0, y1, half=1):
    carve_room(x - half, y0, x + half, y1)

def place(x, y, v):
    if 0 <= x < W and 0 <= y < H:
        grid[y][x] = v

# --- Layout ---
# Entry (west)
carve_room(2, 9, 8, 14)          # entry chamber
place(8, 11, 2)  # door to corridor
carve_hall(8, 14, 11)            # corridor

# Barracks (NW)
carve_room(14, 4, 22, 10)
place(14, 7, 2)  # door
carve_vhall(18, 10, 11, 0)       # connect down
place(18, 10, 2)

# Central hall
carve_room(14, 11, 26, 18)

# Archery (NE)
carve_room(26, 4, 34, 10)
place(30, 10, 2)
carve_vhall(30, 10, 11, 0)

# Crypt (east of center)
carve_room(26, 11, 36, 18)
place(26, 14, 2)

# Boss hall (further east)
carve_room(36, 8, 46, 17)
place(36, 12, 2)

# Treasure
carve_room(46, 10, 50, 14)
place(46, 12, 2)

# Water pool in crypt (decorative)
for y in range(15, 17):
    for x in range(28, 33):
        place(x, y, 9)

# Props
rng = random.Random(4707)
# Entry
place(3, 10, 4); place(3, 13, 4); place(6, 10, 5)
place(7, 14, 7); place(4, 11, 8)

# Barracks props
place(15, 5, 4); place(16, 5, 4); place(15, 9, 7); place(16, 9, 7)
place(21, 5, 5); place(21, 9, 5); place(18, 6, 8); place(19, 8, 3)

# Central hall
place(16, 13, 5); place(24, 16, 5); place(20, 12, 4); place(22, 17, 7)
place(17, 16, 7); place(25, 12, 4)

# Archery
place(27, 5, 5); place(33, 5, 5); place(27, 9, 4); place(33, 9, 4)
place(30, 6, 7); place(28, 8, 8); place(32, 8, 8)

# Crypt
place(27, 12, 5); place(35, 12, 5); place(27, 17, 4)
place(34, 17, 4); place(30, 13, 3); place(32, 17, 7)

# Boss
place(37, 9, 5); place(45, 9, 5); place(37, 16, 5); place(45, 16, 5)
place(40, 10, 4); place(42, 10, 4); place(40, 15, 4); place(42, 15, 4)
place(41, 12, 3)  # boss chest
place(38, 12, 8); place(44, 12, 8)

# Treasure
place(47, 11, 4); place(47, 13, 4); place(49, 12, 3); place(48, 11, 8); place(48, 13, 8)

# Fences along water
for x in range(28, 33):
    place(x, 14, 6)

# Fix doors that got overwritten
for x, y in [(8, 11), (14, 7), (18, 10), (30, 10), (26, 14), (36, 12), (46, 12)]:
    place(x, y, 2)

# Torch ring in boss
for y in range(8, 18):
    if grid[y][37] == 1:
        place(37, y, 5)  # torches on wall face - only if wall, skip for now

# --- Emit scene ---
lines = []
def w(s=""):
    lines.append(s)

w("[gd_scene load_steps=70 format=3]")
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
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Lich_shadow1.png" id="30_lich"]')

# Kenney tiles
base = "res://assets/game/tiles/kenney_dungeon_tiles/"
ids = {
    "32_wall": "wall_block.png",
    "33_wall": "wall_face_a.png",
    "34_floor": "floor_a.png",
    "35_floor": "floor_b.png",
    "36_floor": "floor_c.png",
    "37_floor": "floor_d.png",
    "38_floor": "floor_e.png",
    "39_floor": "floor_f.png",
    "40_floor": "floor_g.png",
    "41_floor": "floor_h.png",
    "42_door": "door.png",
    "44_chest": "chest.png",
    "45_barrel": "barrel.png",
    "46_torch": "torch.png",
    "47_fence": "fence.png",
    "48_ladder": "ladder.png",
    "49_crate": "crate.png",
    "51_pot": "pot.png",
    "52_water": "water.png",
}
for rid, fn in ids.items():
    w(f'[ext_resource type="Texture2D" path="{base}{fn}" id="{rid}"]')
w()

# Collision shapes
w('[sub_resource type="RectangleShape2D" id="Rect_wall"]')
w(f"size = Vector2({T}, {T})")
w()
w('[sub_resource type="RectangleShape2D" id="Rect_prop"]')
w("size = Vector2(24, 24)")
w()

w("[node name=\"EastDungeon\" type=\"Node2D\"]")
w()
w("[node name=\"CanvasModulate\" type=\"CanvasModulate\" parent=\".\"]")
w("color = Color(0.72, 0.72, 0.82, 1)")
w()

w("[node name=\"Ground\" type=\"Node2D\" parent=\".\"]")
w("y_sort_enabled = false")
w()

# Origin: map cell (0,0) at world (0,0); center dungeon around player entry
# Entry room is cells (2,9)-(8,14) -> center ~ (5, 11.5)
# Place so entry center is at world (-700, 0)
ox = -5 * T - 700 + 5 * T  # entry center at -700
# Simpler: world = (gx - 5) * T - 700, (gy - 11) * T
# entry cell 5,11 -> world 0,0 offset then shift

def wx(gx):
    return (gx - 5) * T - 700

def wy(gy):
    return (gy - 11) * T

floor_i = 0
for y in range(H):
    for x in range(W):
        v = grid[y][x]
        px, py = wx(x), wy(y)
        if v == 0 or v in (2, 3, 4, 5, 6, 7, 8):  # walkable gets floor
            # floor under everything walkable
            floor_i = (floor_i * 1664525 + 1013904223) % 8
            tex = FLOORS[floor_i]
            w(f'[node name="F_{x}_{y}" type="Sprite2D" parent="Ground"]')
            w(f"position = Vector2({px}, {py})")
            w(f'texture = ExtResource("{tex}")')
            w(f"scale = Vector2(2, 2)")
            w()
        if v == 9:  # water
            w(f'[node name="W_{x}_{y}" type="Sprite2D" parent="Ground"]')
            w(f"position = Vector2({px}, {py})")
            w('texture = ExtResource("52_water")')
            w("scale = Vector2(2, 2)")
            w("modulate = Color(0.5, 0.7, 1, 1)")
            w()

w("[node name=\"Walls\" type=\"Node2D\" parent=\".\"]")
w()

wall_n = 0
for y in range(H):
    for x in range(W):
        if grid[y][x] != 1:
            continue
        # only draw wall if adjacent to floor (visible wall)
        adj_floor = False
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                nx, ny = x + dx, y + dy
                if 0 <= nx < W and 0 <= ny < H and grid[ny][nx] != 1:
                    adj_floor = True
        if not adj_floor:
            continue
        px, py = wx(x), wy(y)
        # wall face (front of wall) when floor is below, else top block
        if y + 1 < H and grid[y + 1][x] != 1:
            tex = "33_wall"
        else:
            tex = "32_wall"
        w(f'[node name="W{wall_n}" type="StaticBody2D" parent="Walls"]')
        w(f"position = Vector2({px}, {py})")
        w()
        w(f'[node name="Col" type="CollisionShape2D" parent="Walls/W{wall_n}"]')
        w('shape = SubResource("Rect_wall")')
        w()
        w(f'[node name="Vis" type="Sprite2D" parent="Walls/W{wall_n}"]')
        w(f'texture = ExtResource("{tex}")')
        w("scale = Vector2(2, 2)")
        w()
        wall_n += 1

w("[node name=\"Decor\" type=\"Node2D\" parent=\".\"]")
w("y_sort_enabled = true")
w()

tex_map = {
    2: ("42_door", 2.0),
    3: ("44_chest", 2.0),
    4: ("45_barrel", 2.0),
    5: ("46_torch", 2.0),
    6: ("47_fence", 2.0),
    7: ("49_crate", 2.0),
    8: ("51_pot", 2.0),
}
dec_n = 0
for y in range(H):
    for x in range(W):
        v = grid[y][x]
        if v not in tex_map:
            continue
        tex, sc = tex_map[v]
        px, py = wx(x), wy(y)
        w(f'[node name="D{dec_n}" type="Sprite2D" parent="Decor"]')
        w(f"position = Vector2({px}, {py - 4})")
        w(f'texture = ExtResource("{tex}")')
        w(f"scale = Vector2({sc}, {sc})")
        w()
        dec_n += 1
        # door is exit trigger
        if v == 2 and x == 2 and y == 11:
            w(f'[node name="DoorExit" parent="Decor" type="Node2D"]')
            # skip - use Entities door instead

# Lich in boss
w('[node name="LichThrone" type="Sprite2D" parent="Decor"]')
w(f"position = Vector2({wx(41)}, {wy(12) - 40})")
w('texture = ExtResource("30_lich")')
w("scale = Vector2(1.2, 1.2)")
w("z_index = 1")
w()

# Entities
w("[node name=\"Entities\" type=\"Node2D\" parent=\".\"]")
w("y_sort_enabled = true")
w()
w('[node name="Player" parent="Entities" instance=ExtResource("1_player")]')
w(f"position = Vector2({wx(5)}, {wy(11)})")
w()
w('[node name="Camera2D" type="Camera2D" parent="Entities/Player"]')
w("position_smoothing_enabled = true")
w("position_smoothing_speed = 8.0")
w('script = ExtResource("18_shake")')
w()
w('[node name="Wisp" parent="Entities" instance=ExtResource("4_comp")]')
w(f"position = Vector2({wx(6)}, {wy(12)})")
w()
w('[node name="CombatArea" type="Node2D" parent="Entities"]')
w('script = ExtResource("3_area")')
w('burst_link = ExtResource("17_link")')
w()
w('[node name="Beacon" parent="Entities" instance=ExtResource("20_safe")]')
w(f"position = Vector2({wx(3)}, {wy(11)})")
w()
w('[node name="Dialogue" parent="Entities" instance=ExtResource("21_dlg")]')
w()
w('[node name="QuestLog" parent="Entities" instance=ExtResource("22_qp")]')
w()
w('[node name="PauseMenu" parent="Entities" instance=ExtResource("23_pause")]')
w()
w('[node name="DoorExit" parent="Entities" instance=ExtResource("19_door")]')
w(f"position = Vector2({wx(2)}, {wy(11)})")
w('target_scene = "res://scenes/world/brasswater_city.tscn"')
w('target_spawn = "CryptExit"')
w("return_to_last = true")
w('door_name = "Leave Crypt"')
w()
w('[node name="Label" type="Label" parent="Entities/DoorExit"]')
w("offset_left = -20.0")
w("offset_top = -48.0")
w("offset_right = 100.0")
w("offset_bottom = -28.0")
w('text = "< Exit"')
w()

def enemy(name, gx, gy, res_id):
    w(f'[node name="{name}" parent="Entities" instance=ExtResource("5_foe")]')
    w(f"position = Vector2({wx(gx)}, {wy(gy)})")
    w(f"enemy_data = ExtResource(\"{res_id}\")")
    w()

# Enemies in rooms
enemy("SolA", 16, 6, "6_soldier")
enemy("SolB", 19, 8, "6_soldier")
enemy("SolC", 20, 5, "6_soldier")
enemy("RedA", 17, 9, "9_red")
enemy("GhostA", 18, 4, "8_ghost")

enemy("ArchA", 28, 6, "7_archer")
enemy("ArchB", 32, 7, "7_archer")
enemy("ObsA", 29, 9, "14_obs")
enemy("SlimeA", 31, 5, "16_slime")
enemy("DashA", 30, 8, "15_dasher")

enemy("MumA", 28, 12, "12_mummy")
enemy("MumB", 34, 13, "12_mummy")
enemy("SolG", 27, 17, "6_soldier")
enemy("GhostC", 33, 16, "8_ghost")

enemy("WarBoss", 41, 12, "10_warrior")
enemy("DemA", 39, 10, "11_demon")
enemy("DemB", 43, 14, "11_demon")
enemy("BruteA", 40, 15, "13_brute")
enemy("ArchD", 44, 11, "7_archer")

enemy("WarTr", 48, 12, "10_warrior")
enemy("RedD", 49, 11, "9_red")

# Spawners
w('[node name="SpawnerBarracks" parent="Entities" type="Node2D"]')
w(f"position = Vector2({wx(18)}, {wy(7)})")
w('script = ExtResource("26_spawn")')
w("trigger_radius = 200.0")
w('enemies = Array[Resource("res://resources/enemy_data.gd")]([ExtResource("6_soldier"), ExtResource("8_ghost")])')
w()
w('[node name="SpawnerBoss" parent="Entities" type="Node2D"]')
w(f"position = Vector2({wx(41)}, {wy(12)})")
w('script = ExtResource("26_spawn")')
w("trigger_radius = 240.0")
w('enemies = Array[Resource("res://resources/enemy_data.gd")]([ExtResource("11_demon"), ExtResource("6_soldier")])')
w()

# UI
w("[node name=\"UI\" type=\"CanvasLayer\" parent=\".\"]")
w()
w("[node name=\"TestUI\" type=\"Control\" parent=\"UI\"]")
w("anchors_preset = 15")
w("anchor_right = 1.0")
w("anchor_bottom = 1.0")
w("mouse_filter = 2")
w()

ui_nodes = [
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
]
for name, typ, x0, y0, x1, y1 in ui_nodes:
    w(f'[node name="{name}" type="{typ}" parent="UI/TestUI"]')
    w("unique_name_in_owner = true")
    w(f"offset_left = {float(x0)}")
    w(f"offset_top = {float(y0)}")
    w(f"offset_right = {float(x1)}")
    w(f"offset_bottom = {float(y1)}")
    if typ == "ProgressBar":
        w("show_percentage = false")
    w()

btns = ["AbilityLight", "AbilityHeavy", "AbilityDash", "AbilityBurst",
        "AbilityAlly", "AbilityPotion", "AbilityParry", "AbilityMark"]
for i, b in enumerate(btns):
    w(f'[node name="{b}" type="Button" parent="UI/TestUI"]')
    w("unique_name_in_owner = true")
    w("offset_left = 880.0")
    w(f"offset_top = {100.0 + i * 40.0}")
    w("offset_right = 1130.0")
    w(f"offset_bottom = {132.0 + i * 40.0}")
    w(f'text = "{b.replace("Ability", "")}"')
    w()

w("[node name=\"Markers\" type=\"Node2D\" parent=\".\"]")
w()
w("[node name=\"Spawn_Entry\" type=\"Marker2D\" parent=\"Markers\"]")
w(f"position = Vector2({wx(5)}, {wy(11)})")
w()

text = "\n".join(lines) + "\n"
open(OUT, "w", encoding="utf-8").write(text)
print("wrote", OUT, "lines", len(lines), "walls", wall_n, "decor", dec_n)
