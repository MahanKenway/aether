"""West Gate v3 — reference-style dungeon: uniform floor, cap+face walls, rooms+water."""
import os

OUT = r"C:\Users\IHC\Documents\aether\scenes\world\east_dungeon.tscn"
V2 = "res://assets/game/tiles/pixel_dungeon/v2/"
PD = "res://assets/game/tiles/pixel_dungeon/tiles/"
UND = "res://assets/game/tiles/undead_tileset/PNG/Objects_separately/"
T = 48  # bigger tiles like reference

# grid: 0 floor, 1 wall, 2 door, 3 barrel, 4 torch, 5 chest, 6 water, 7 crate, 8 gold, 9 pot
W, H = 40, 22
g = [[1] * W for _ in range(H)]

def room(x0, y0, x1, y1, v=0):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if 0 <= x < W and 0 <= y < H:
                g[y][x] = v

def put(x, y, v):
    if 0 <= x < W and 0 <= y < H:
        g[y][x] = v

# --- Reference-like layout ---
# Entry corridor west
room(2, 9, 7, 12)
put(7, 10, 2)
room(7, 10, 10, 10)
put(10, 10, 2)

# Main hall
room(10, 5, 24, 16)

# Upper room
room(12, 1, 20, 4)
put(16, 4, 2)
room(16, 4, 16, 5)

# Lower room
room(12, 17, 20, 20)
put(16, 16, 2)
room(16, 16, 16, 17)

# Water basin east of hall
room(24, 7, 32, 14, v=6)
put(24, 10, 2)
# stone walkway
room(27, 10, 29, 10, v=0)
put(32, 10, 2)

# East chamber (boss)
room(32, 6, 38, 14)
put(32, 10, 2)

# Props — only near walls
put(3, 9, 4); put(3, 12, 4); put(5, 9, 3); put(6, 12, 5); put(4, 10, 8)
for x in range(11, 24):
    if x % 3 == 2:
        put(x, 5, 4)
        put(x, 16, 4)
put(11, 7, 3); put(11, 14, 3); put(23, 7, 3); put(23, 14, 3)
put(13, 8, 7); put(21, 13, 7); put(17, 6, 5); put(19, 15, 9)
put(13, 1, 4); put(19, 1, 4); put(14, 4, 3); put(18, 4, 5)
put(13, 20, 4); put(19, 20, 4); put(14, 18, 5); put(18, 18, 3)
put(25, 7, 4); put(31, 7, 4); put(25, 14, 4); put(31, 14, 4)
put(33, 6, 4); put(37, 6, 4); put(33, 14, 4); put(37, 14, 4)
put(35, 7, 5); put(35, 13, 3); put(36, 10, 8); put(34, 10, 9)

# doors
for x, y in [(7, 10), (10, 10), (16, 4), (16, 16), (24, 10), (32, 10)]:
    put(x, y, 2)

L = []
def w(s=""):
    L.append(s)

exts = [
    ("1_player", "PackedScene", "res://scenes/characters/player.tscn"),
    ("3_area", "Script", "res://scripts/combat/combat_area.gd"),
    ("4_comp", "PackedScene", "res://scenes/characters/companion.tscn"),
    ("5_foe", "PackedScene", "res://scenes/characters/enemy.tscn"),
    ("6_soldier", "Resource", "res://data/enemy_bone_soldier.tres"),
    ("7_archer", "Resource", "res://data/enemy_bone_archer.tres"),
    ("8_ghost", "Resource", "res://data/enemy_ghost.tres"),
    ("9_red", "Resource", "res://data/enemy_spider.tres"),
    ("10_warrior", "Resource", "res://data/enemy_warrior_skeleton.tres"),
    ("11_demon", "Resource", "res://data/enemy_demon_skeleton.tres"),
    ("12_mummy", "Resource", "res://data/enemy_crypt_mummy.tres"),
    ("13_brute", "Resource", "res://data/enemy_brute.tres"),
    ("14_obs", "Resource", "res://data/enemy_bat.tres"),
    ("15_dasher", "Resource", "res://data/enemy_dasher.tres"),
    ("17_link", "Resource", "res://data/link_twin_strike.tres"),
    ("18_shake", "Script", "res://scripts/combat/shake_camera.gd"),
    ("19_door", "PackedScene", "res://scenes/world/exit_door.tscn"),
    ("20_safe", "PackedScene", "res://scenes/world/safe_point.tscn"),
    ("21_dlg", "PackedScene", "res://scenes/world/dialogue_panel.tscn"),
    ("22_qp", "PackedScene", "res://scenes/world/quest_panel.tscn"),
    ("23_pause", "PackedScene", "res://scenes/ui/pause_panel.tscn"),
    ("26_spawn", "Script", "res://scripts/world/enemy_spawner.gd"),
    ("27_lich", "Texture2D", UND + "Lich_shadow1.png"),
    ("30_floor", "Texture2D", V2 + "floor.png"),
    ("31_floor2", "Texture2D", V2 + "floor_alt.png"),
    ("32_wtop", "Texture2D", V2 + "wall_top.png"),
    ("33_wface", "Texture2D", V2 + "wall_face.png"),
    ("34_wbrick", "Texture2D", V2 + "wall_brick.png"),
    ("35_door", "Texture2D", V2 + "door_top.png"),
    ("36_arch", "Texture2D", V2 + "arch_top.png"),
    ("37_water", "Texture2D", V2 + "water.png"),
    ("38_barrel", "Texture2D", PD + "barrel0.png"),
    ("39_torch", "Texture2D", PD + "torch0.png"),
    ("40_chest", "Texture2D", PD + "chest0.png"),
    ("41_crate", "Texture2D", PD + "crate0.png"),
    ("42_gold", "Texture2D", PD + "gold0.png"),
    ("43_pot", "Texture2D", PD + "pot0.png"),
]

w(f"[gd_scene load_steps={len(exts)+3} format=3]")
w()
for rid, typ, path in exts:
    w(f'[ext_resource type="{typ}" path="{path}" id="{rid}"]')
w()
w('[sub_resource type="RectangleShape2D" id="Rect"]')
w(f"size = Vector2({T}, {T})")
w()

w('[node name="WestGateDungeon" type="Node2D"]')
w()
w('[node name="CanvasModulate" type="CanvasModulate" parent="."]')
w("color = Color(0.92, 0.93, 0.98, 1)")
w()

def wx(gx):
    return (gx - 5) * T - 700

def wy(gy):
    return (gy - 10) * T

w('[node name="Ground" type="Node2D" parent="."]')
w()
n = 0
for y in range(H):
    for x in range(W):
        v = g[y][x]
        if v == 1:
            continue
        tex = "37_water" if v == 6 else "30_floor"
        w(f'[node name="F{n}" type="Sprite2D" parent="Ground"]')
        w(f"position = Vector2({wx(x)}, {wy(y)})")
        w(f'texture = ExtResource("{tex}")')
        w("scale = Vector2(3, 3)")
        w()
        n += 1

w('[node name="Walls" type="Node2D" parent="."]')
w()
nw = 0
for y in range(H):
    for x in range(W):
        if g[y][x] != 1:
            continue
        # any neighbor walkable?
        vis = False
        south_face = False
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                nx, ny = x + dx, y + dy
                if 0 <= nx < W and 0 <= ny < H and g[ny][nx] != 1:
                    vis = True
                    if dy == 1:
                        south_face = True
        if not vis:
            continue
        # face when floor is south; else cap/top
        tex = "33_wface" if south_face else "32_wtop"
        w(f'[node name="W{nw}" type="StaticBody2D" parent="Walls"]')
        w(f"position = Vector2({wx(x)}, {wy(y)})")
        w()
        w(f'[node name="Col" type="CollisionShape2D" parent="Walls/W{nw}"]')
        w('shape = SubResource("Rect")')
        w()
        w(f'[node name="Vis" type="Sprite2D" parent="Walls/W{nw}"]')
        w(f'texture = ExtResource("{tex}")')
        w("scale = Vector2(3, 3)")
        w()
        nw += 1

w('[node name="Decor" type="Node2D" parent="."]')
w("y_sort_enabled = true")
w()
pt = {2: "35_door", 3: "38_barrel", 4: "39_torch", 5: "40_chest", 7: "41_crate", 8: "42_gold", 9: "43_pot"}
nd = 0
for y in range(H):
    for x in range(W):
        v = g[y][x]
        if v not in pt:
            continue
        w(f'[node name="D{nd}" type="Sprite2D" parent="Decor"]')
        w(f"position = Vector2({wx(x)}, {wy(y) - 10})")
        w(f'texture = ExtResource("{pt[v]}")')
        w("scale = Vector2(3, 3)")
        w()
        nd += 1

w('[node name="Lich" type="Sprite2D" parent="Decor"]')
w(f"position = Vector2({wx(35)}, {wy(10) - 30})")
w('texture = ExtResource("27_lich")')
w("scale = Vector2(1.4, 1.4)")
w("z_index = 2")
w()

w('[node name="Entities" type="Node2D" parent="."]')
w("y_sort_enabled = true")
w()
w('[node name="Player" parent="Entities" instance=ExtResource("1_player")]')
w(f"position = Vector2({wx(4)}, {wy(10)})")
w()
w('[node name="Camera2D" type="Camera2D" parent="Entities/Player"]')
w("position_smoothing_enabled = true")
w("position_smoothing_speed = 8.0")
w('script = ExtResource("18_shake")')
w()
w('[node name="Wisp" parent="Entities" instance=ExtResource("4_comp")]')
w(f"position = Vector2({wx(5)}, {wy(11)})")
w()
w('[node name="CombatArea" type="Node2D" parent="Entities"]')
w('script = ExtResource("3_area")')
w('burst_link = ExtResource("17_link")')
w()
w('[node name="Beacon" parent="Entities" instance=ExtResource("20_safe")]')
w(f"position = Vector2({wx(2)}, {wy(10)})")
w()
w('[node name="Dialogue" parent="Entities" instance=ExtResource("21_dlg")]')
w()
w('[node name="QuestLog" parent="Entities" instance=ExtResource("22_qp")]')
w()
w('[node name="PauseMenu" parent="Entities" instance=ExtResource("23_pause")]')
w()
w('[node name="DoorExit" parent="Entities" instance=ExtResource("19_door")]')
w(f"position = Vector2({wx(2)}, {wy(10)})")
w('target_scene = "res://scenes/world/world.tscn"')
w('target_spawn = "WestEntry"')
w("return_to_last = true")
w('door_name = "Leave"')
w()
w('[node name="L" type="Label" parent="Entities/DoorExit"]')
w('text = "< Exit"')
w("offset_top = -50.0\noffset_right = 80.0\noffset_bottom = -30.0")
w()

def foe(n, gx, gy, r):
    w(f'[node name="{n}" parent="Entities" instance=ExtResource("5_foe")]')
    w(f"position = Vector2({wx(gx)}, {wy(gy)})")
    w(f'enemy_data = ExtResource("{r}")')
    w()

foe("S1", 14, 8, "6_soldier")
foe("S2", 20, 12, "6_soldier")
foe("S3", 18, 7, "9_red")
foe("G1", 12, 13, "8_ghost")
foe("A1", 16, 2, "7_archer")
foe("M1", 16, 19, "12_mummy")
foe("D1", 28, 10, "15_dasher")
foe("Boss", 35, 10, "10_warrior")
foe("Dem", 34, 8, "11_demon")
foe("A2", 36, 12, "7_archer")

w('[node name="Spawner" parent="Entities" type="Node2D"]')
w(f"position = Vector2({wx(17)}, {wy(10)})")
w('script = ExtResource("26_spawn")')
w("trigger_radius = 200.0")
w('enemies = Array[Resource("res://resources/enemy_data.gd")]([ExtResource("6_soldier"), ExtResource("8_ghost")])')
w()

w('[node name="UI" type="CanvasLayer" parent="."]')
w()
w('[node name="TestUI" type="Control" parent="UI"]')
w("anchors_preset = 15\nanchor_right = 1.0\nanchor_bottom = 1.0\nmouse_filter = 2")
w()
for name, typ, a, b, c, d in [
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
    w(f"unique_name_in_owner = true\noffset_left = {float(a)}\noffset_top = {float(b)}\noffset_right = {float(c)}\noffset_bottom = {float(d)}")
    if typ == "ProgressBar":
        w("show_percentage = false")
    w()

for i, b in enumerate(["AbilityLight","AbilityHeavy","AbilityDash","AbilityBurst","AbilityAlly","AbilityPotion","AbilityParry","AbilityMark"]):
    w(f'[node name="{b}" type="Button" parent="UI/TestUI"]')
    w(f'unique_name_in_owner = true\noffset_left = 880.0\noffset_top = {100.0+i*40.0}\noffset_right = 1130.0\noffset_bottom = {132.0+i*40.0}\ntext = "{b.replace("Ability","")}"')
    w()

open(OUT, "w", encoding="utf-8").write("\n".join(L) + "\n")
print("v3 wrote", "floors", n, "walls", nw, "props", nd)
