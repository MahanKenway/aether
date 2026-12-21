"""West Gate dungeon — uniform floor, thick walls, reference layout."""
import os

OUT = r"C:\Users\IHC\Documents\aether\scenes\world\east_dungeon.tscn"
TILE = "res://assets/game/tiles/pixel_dungeon/clean/"
OBJ = "res://assets/game/tiles/pixel_dungeon/tiles/"
T = 32

# 0 floor, 1 wall, 2 door, 3 barrel, 4 torch, 5 chest, 6 water, 7 crate, 8 gold
W, H = 44, 24
g = [[1] * W for _ in range(H)]

def room(x0, y0, x1, y1, v=0):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if 0 <= x < W and 0 <= y < H:
                g[y][x] = v

def put(x, y, v):
    if 0 <= x < W and 0 <= y < H:
        g[y][x] = v

# Entry (west gate stairs)
room(2, 10, 8, 13)
put(8, 11, 2)
room(8, 11, 12, 11)  # short corridor

# Great hall
room(12, 6, 28, 17)
put(12, 11, 2)

# North room
room(14, 2, 22, 5)
put(18, 5, 2)
room(18, 5, 18, 6)

# South room
room(14, 18, 22, 21)
put(18, 17, 2)
room(18, 17, 18, 18)

# Water chamber (east)
room(28, 8, 38, 15, v=6)
put(28, 11, 2)
room(28, 11, 28, 11)  # door from hall
# walkway through water
room(32, 11, 34, 11, v=0)
put(38, 11, 2)

# East vault
room(38, 9, 42, 13)
put(42, 11, 2)

# Props along walls
# Entry
put(3, 10, 3); put(3, 13, 3); put(6, 10, 4); put(7, 13, 5); put(5, 12, 8)

# Hall perimeter torches + barrels
for x in range(13, 28):
    if x % 4 == 1:
        put(x, 6, 4)
        put(x, 17, 4)
put(13, 8, 3); put(13, 14, 3); put(27, 8, 3); put(27, 14, 3)
put(15, 9, 7); put(25, 14, 7); put(20, 8, 5); put(22, 15, 8)

# North room
put(15, 2, 4); put(21, 2, 4); put(15, 5, 3); put(21, 5, 5)

# South room
put(15, 21, 4); put(21, 21, 4); put(16, 19, 5); put(20, 19, 3)

# Water edge torches
put(29, 8, 4); put(36, 8, 4); put(29, 15, 4); put(36, 15, 4)

# East vault
put(39, 9, 4); put(41, 9, 4); put(39, 13, 4); put(41, 13, 3); put(40, 11, 8)

# Keep doors
for x, y in [(8, 11), (12, 11), (18, 5), (18, 17), (28, 11), (38, 11), (42, 11)]:
    put(x, y, 2)

# --- Scene ---
L = []
def w(s=""):
    L.append(s)

FILES = [
    ("30_fl", "floor.png"),
    ("31_fl2", "floor2.png"),
    ("32_wt", "wall_top.png"),
    ("33_wf", "wall_face.png"),
    ("34_ws", "wall_side.png"),
    ("35_dr", "door.png"),
    ("36_br", "barrel0.png"),
    ("37_to", "torch0.png"),
    ("38_ch", "chest0.png"),
    ("39_cr", "crate0.png"),
    ("40_go", "gold0.png"),
    ("41_wa", "water0.png"),
]

w("[gd_scene load_steps=40 format=3]")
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
w('[ext_resource type="Resource" path="res://data/link_twin_strike.tres" id="17_link"]')
w('[ext_resource type="Script" path="res://scripts/combat/shake_camera.gd" id="18_shake"]')
w('[ext_resource type="PackedScene" path="res://scenes/world/exit_door.tscn" id="19_door"]')
w('[ext_resource type="PackedScene" path="res://scenes/world/safe_point.tscn" id="20_safe"]')
w('[ext_resource type="PackedScene" path="res://scenes/world/dialogue_panel.tscn" id="21_dlg"]')
w('[ext_resource type="PackedScene" path="res://scenes/world/quest_panel.tscn" id="22_qp"]')
w('[ext_resource type="PackedScene" path="res://scenes/ui/pause_panel.tscn" id="23_pause"]')
w('[ext_resource type="Script" path="res://scripts/world/enemy_spawner.gd" id="26_spawn"]')
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Lich_shadow1.png" id="27_lich"]')

for rid, fn in FILES:
    folder = TILE if fn.endswith(("floor.png", "floor2.png", "wall_top.png", "wall_face.png", "wall_side.png", "door.png")) else OBJ
    w(f'[ext_resource type="Texture2D" path="{folder}{fn}" id="{rid}"]')
w()
w('[sub_resource type="RectangleShape2D" id="Rect_tile"]')
w(f"size = Vector2({T}, {T})")
w()

w('[node name="WestGateDungeon" type="Node2D"]')
w()
w('[node name="CanvasModulate" type="CanvasModulate" parent="."]')
w("color = Color(0.88, 0.90, 0.96, 1)")
w()

def wx(gx):
    return (gx - 5) * T - 700

def wy(gy):
    return (gy - 11) * T

w('[node name="Ground" type="Node2D" parent="."]')
w()
nf = 0
for y in range(H):
    for x in range(W):
        v = g[y][x]
        if v == 1:
            continue
        px, py = wx(x), wy(y)
        tex = "41_wa" if v == 6 else "30_fl"
        w(f'[node name="F{nf}" type="Sprite2D" parent="Ground"]')
        w(f"position = Vector2({px}, {py})")
        w(f'texture = ExtResource("{tex}")')
        w("scale = Vector2(2, 2)")
        w()
        nf += 1

w('[node name="Walls" type="Node2D" parent="."]')
w()
nw = 0
for y in range(H):
    for x in range(W):
        if g[y][x] != 1:
            continue
        adj = False
        below = False
        for dy, dx in [(-1,0),(1,0),(0,-1),(0,1),(-1,-1),(-1,1),(1,-1),(1,1)]:
            nx, ny = x+dx, y+dy
            if 0 <= nx < W and 0 <= ny < H and g[ny][nx] != 1:
                adj = True
                if dy == 1 and dx == 0:
                    below = True
        if not adj:
            continue
        px, py = wx(x), wy(y)
        tex = "33_wf" if below else "32_wt"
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
ptex = {2: "35_dr", 3: "36_br", 4: "37_to", 5: "38_ch", 7: "39_cr", 8: "40_go"}
nd = 0
for y in range(H):
    for x in range(W):
        v = g[y][x]
        if v not in ptex:
            continue
        px, py = wx(x), wy(y)
        w(f'[node name="D{nd}" type="Sprite2D" parent="Decor"]')
        w(f"position = Vector2({px}, {py - 8})")
        w(f'texture = ExtResource("{ptex[v]}")')
        w("scale = Vector2(2, 2)")
        w()
        nd += 1

# Lich in east vault
w('[node name="Lich" type="Sprite2D" parent="Decor"]')
w(f"position = Vector2({wx(40)}, {wy(11) - 20})")
w('texture = ExtResource("27_lich")')
w("scale = Vector2(1.0, 1.0)")
w("z_index = 2")
w()

w('[node name="Entities" type="Node2D" parent="."]')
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
w('target_scene = "res://scenes/world/world.tscn"')
w('target_spawn = "WestEntry"')
w("return_to_last = true")
w('door_name = "Leave Undercroft"')
w()
w('[node name="Label" type="Label" parent="Entities/DoorExit"]')
w("offset_left = 0.0")
w("offset_top = -48.0")
w("offset_right = 80.0")
w("offset_bottom = -28.0")
w('text = "< Exit"')
w()

def foe(n, gx, gy, r):
    w(f'[node name="{n}" parent="Entities" instance=ExtResource("5_foe")]')
    w(f"position = Vector2({wx(gx)}, {wy(gy)})")
    w(f"enemy_data = ExtResource(\"{r}\")")
    w()

foe("A", 16, 9, "6_soldier")
foe("B", 22, 12, "6_soldier")
foe("C", 25, 8, "9_red")
foe("D", 18, 14, "8_ghost")
foe("E", 20, 3, "7_archer")
foe("F", 20, 19, "12_mummy")
foe("G", 33, 11, "15_dasher")
foe("Boss", 40, 11, "10_warrior")
foe("H", 39, 10, "11_demon")
foe("I", 41, 12, "7_archer")

w('[node name="Spawner" parent="Entities" type="Node2D"]')
w(f"position = Vector2({wx(20)}, {wy(11)})")
w('script = ExtResource("26_spawn")')
w("trigger_radius = 200.0")
w('enemies = Array[Resource("res://resources/enemy_data.gd")]([ExtResource("6_soldier"), ExtResource("8_ghost")])')
w()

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
    w(f"offset_left = {float(x0)}\noffset_top = {float(y0)}\noffset_right = {float(x1)}\noffset_bottom = {float(y1)}")
    if typ == "ProgressBar":
        w("show_percentage = false")
    w()

for i, b in enumerate(["AbilityLight","AbilityHeavy","AbilityDash","AbilityBurst","AbilityAlly","AbilityPotion","AbilityParry","AbilityMark"]):
    w(f'[node name="{b}" type="Button" parent="UI/TestUI"]')
    w("unique_name_in_owner = true")
    w(f"offset_left = 880.0\noffset_top = {100.0+i*40.0}\noffset_right = 1130.0\noffset_bottom = {132.0+i*40.0}")
    w(f'text = "{b.replace("Ability","")}"')
    w()

open(OUT, "w", encoding="utf-8").write("\n".join(L) + "\n")
print("wrote", OUT, "floors", nf, "walls", nw, "props", nd)
