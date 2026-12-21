"""Generate east_dungeon.tscn — multi-room skeleton crypt."""
import os

OUT = r"C:\Users\IHC\Documents\aether\scenes\world\east_dungeon.tscn"

# Layout (world coords)
# Entry (west) x=-800..-400
# Hall1 skeleton barracks x=-400..0
# Hall2 ranged x=0..400
# Crypt mummies x=400..800
# Boss hall x=800..1200
# Treasure x=1200..1400
# Vertical range y=-400..400

lines = []
def w(s=""):
    lines.append(s)

w('[gd_scene load_steps=40 format=3]')
w()
w('[ext_resource type="PackedScene" path="res://scenes/characters/player.tscn" id="1_player"]')
w('[ext_resource type="Script" path="res://scripts/test_ui.gd" id="2_ui"]')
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
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/kenney_dungeon.png" id="24_kenney"]')
w('[ext_resource type="Resource" path="res://data/item_key.tres" id="25_key"]')
w('[ext_resource type="Script" path="res://scripts/world/enemy_spawner.gd" id="26_spawn"]')
w('[ext_resource type="Script" path="res://scripts/world/animated_decor.gd" id="27_decor"]')
# Undead tileset (CraftPix)
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Lich_shadow1.png" id="30_lich"]')
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Pile_sculls_shadow1.png" id="31_skulls"]')
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Scull_door_shadow1.png" id="32_skdoor"]')
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Grave_shadow1_1.png" id="33_grave"]')
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Bones_shadow1_1.png" id="34_bones"]')
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Ruin_shadow1_1.png" id="35_ruin"]')
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Dead_tree_shadow1_1.png" id="36_dtree"]')
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Crystal_shadow1_1.png" id="37_crystal"]')
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Thorn_plant_shadow1_1.png" id="38_thorn"]')
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Rock_shadow1_1.png" id="39_rock"]')
w('[ext_resource type="Texture2D" path="res://assets/game/tiles/undead_tileset/PNG/Objects_separately/Broken_tree_shadow1_1.png" id="40_btree"]')
w()
# shapes
w('[sub_resource type="RectangleShape2D" id="Rect_h"]')
w('size = Vector2(2200, 36)')
w()
w('[sub_resource type="RectangleShape2D" id="Rect_v"]')
w('size = Vector2(36, 900)')
w()
w('[sub_resource type="RectangleShape2D" id="Rect_pillar"]')
w('size = Vector2(28, 28)')
w()
w('[sub_resource type="RectangleShape2D" id="Rect_zone_a"]')
w('size = Vector2(700, 500)')
w()
w('[sub_resource type="RectangleShape2D" id="Rect_zone_b"]')
w('size = Vector2(700, 500)')
w()
w('[sub_resource type="RectangleShape2D" id="Rect_zone_boss"]')
w('size = Vector2(500, 500)')
w()
w('[sub_resource type="RectangleShape2D" id="Rect_spawner"]')
w('size = Vector2(80, 80)')
w()

# --- root ---
w('[node name="EastDungeon" type="Node2D"]')
w()
w('[node name="CanvasModulate" type="CanvasModulate" parent="."]')
w('color = Color(0.62, 0.55, 0.68, 1)')
w()
w('[node name="Background" type="Node2D" parent="."]')
w('z_index = -20')
w()
w('[node name="Void" type="Polygon2D" parent="Background"]')
w('color = Color(0.06, 0.05, 0.08, 1)')
w('polygon = PackedVector2Array(-1400, -700, 1600, -700, 1600, 700, -1400, 700)')
w()

# --- Ground rooms ---
w('[node name="Ground" type="Node2D" parent="."]')
w('z_index = -2')
w()

rooms = [
    ("EntryHall", -800, -400, -400, 400, (0.38, 0.34, 0.42)),
    ("Barracks", -400, -400, 0, 400, (0.42, 0.36, 0.38)),
    ("Archery", 0, -400, 400, 400, (0.36, 0.38, 0.46)),
    ("Crypt", 400, -400, 800, 400, (0.34, 0.28, 0.38)),
    ("BossHall", 800, -400, 1200, 400, (0.42, 0.22, 0.28)),
    ("Treasure", 1200, -200, 1400, 200, (0.46, 0.40, 0.24)),
]
for name, x0, y0, x1, y1, col in rooms:
    w(f'[node name="{name}" type="Node2D" parent="Ground"]')
    w()
    w('[node name="Floor" type="Polygon2D" parent="Ground/%s"]' % name)
    w(f'color = Color({col[0]}, {col[1]}, {col[2]}, 1)')
    w(f'polygon = PackedVector2Array({x0}, {y0}, {x1}, {y0}, {x1}, {y1}, {x0}, {y1})')
    w()

# floor patches / cracks
patches = [
    (-700, -200, -550, -80), (-300, 100, -100, 220),
    (50, -250, 200, -120), (250, 80, 380, 200),
    (480, -180, 620, -40), (700, 120, 780, 260),
    (900, -280, 1050, -140), (950, 150, 1100, 280),
    (820, -320, 980, -200), (1050, -320, 1180, -180),
    (850, 200, 980, 320), (1080, 160, 1180, 300),
    (980, -100, 1120, 40),
    (-750, -350, -600, -250), (-750, 250, -600, 350),
]
for i, (a, b, c, d) in enumerate(patches):
    w(f'[node name="Crack{i}" type="Polygon2D" parent="Ground"]')
    w('color = Color(0.22, 0.18, 0.26, 1)')
    w(f'polygon = PackedVector2Array({a}, {b}, {c}, {b}, {c}, {d}, {a}, {d})')
    w()

# Boss hall dais
w('[node name="BossDais" type="Polygon2D" parent="Ground"]')
w('color = Color(0.55, 0.22, 0.28, 1)')
w('polygon = PackedVector2Array(1020, -80, 1140, -80, 1140, 80, 1020, 80)')
w()
w('[node name="BossRune" type="Polygon2D" parent="Ground"]')
w('color = Color(0.75, 0.35, 0.45, 1)')
w('polygon = PackedVector2Array(1050, -50, 1110, -50, 1110, 50, 1050, 50)')
w()

# --- Walls ---
w('[node name="Walls" type="Node2D" parent="."]')
w()

def wall_h(name, y, x0=-820, x1=1420):
    w(f'[node name="{name}" type="StaticBody2D" parent="Walls"]')
    w(f'position = Vector2({(x0+x1)//2}, {y})')
    w()
    w(f'[node name="Col" type="CollisionShape2D" parent="Walls/{name}"]')
    w('shape = SubResource("Rect_h")')
    w()
    w(f'[node name="Vis" type="Polygon2D" parent="Walls/{name}"]')
    w('color = Color(0.14, 0.12, 0.16, 1)')
    w(f'polygon = PackedVector2Array({x0}, {y-18}, {x1}, {y-18}, {x1}, {y+18}, {x0}, {y+18})')
    w()

def wall_v(name, x, y0=-420, y1=420):
    w(f'[node name="{name}" type="StaticBody2D" parent="Walls"]')
    w(f'position = Vector2({x}, {(y0+y1)//2})')
    w()
    w(f'[node name="Col" type="CollisionShape2D" parent="Walls/{name}"]')
    w('shape = SubResource("Rect_v")')
    w()
    w(f'[node name="Vis" type="Polygon2D" parent="Walls/{name}"]')
    w('color = Color(0.14, 0.12, 0.16, 1)')
    w(f'polygon = PackedVector2Array({x-18}, {y0}, {x+18}, {y0}, {x+18}, {y1}, {x-18}, {y1})')
    w()

wall_h("WallN", -420)
wall_h("WallS", 420)
wall_v("WallW", -820)
wall_v("WallE", 1420)
# internal dividers with door gaps (two segments each)
# divider at x=-400 with gap y=-80..80
wall_v("DivA_N", -400, -420, -90)
wall_v("DivA_S", -400, 90, 420)
# divider at x=0
wall_v("DivB_N", 0, -420, -90)
wall_v("DivB_S", 0, 90, 420)
# divider at x=400
wall_v("DivC_N", 400, -420, -90)
wall_v("DivC_S", 400, 90, 420)
# divider at x=800
wall_v("DivD_N", 800, -420, -90)
wall_v("DivD_S", 800, 90, 420)
# divider at x=1200
wall_v("DivE_N", 1200, -420, -90)
wall_v("DivE_S", 1200, 90, 420)

# pillars — undead rocks / crystals
pillars = [(-250, -180), (-250, 180), (150, -180), (150, 180),
           (550, -180), (550, 180), (950, -180), (950, 180),
           (1100, 0)]
for i, (px, py) in enumerate(pillars):
    w(f'[node name="Pillar{i}" type="StaticBody2D" parent="Walls"]')
    w(f'position = Vector2({px}, {py})')
    w()
    w(f'[node name="Col" type="CollisionShape2D" parent="Walls/Pillar{i}"]')
    w('shape = SubResource("Rect_pillar")')
    w()
    w(f'[node name="Vis" type="Sprite2D" parent="Walls/Pillar{i}"]')
    if i >= 6:
        w('texture = ExtResource("35_ruin")')
        w('scale = Vector2(0.35, 0.35)')
        w('position = Vector2(0, -20)')
    else:
        w('texture = ExtResource("39_rock")')
        w('scale = Vector2(2.2, 2.2)')
        w('position = Vector2(0, -10)')
    w()

# --- Decor (Undead tileset) ---
w('[node name="Decor" type="Node2D" parent="."]')
w('y_sort_enabled = true')
w()

def decor_tex(name, x, y, tex_id, sc=1.0, z=0):
    w(f'[node name="{name}" type="Sprite2D" parent="Decor"]')
    w(f'position = Vector2({x}, {y})')
    w(f'texture = ExtResource("{tex_id}")')
    w(f'scale = Vector2({sc}, {sc})')
    if z:
        w(f'z_index = {z}')
    w()

# Entry hall
decor_tex("RockE1", -720, -300, "39_rock", 2)
decor_tex("RockE2", -680, 280, "39_rock", 1.5)
decor_tex("BonesE1", -600, -120, "34_bones", 2)
decor_tex("BonesE2", -550, 200, "34_bones", 2)
decor_tex("GraveE1", -760, 180, "33_grave", 2)
decor_tex("SkullDoorEntry", -420, 0, "32_skdoor", 2.5, 1)

# Barracks
decor_tex("DeadTreeB1", -320, -320, "36_dtree", 1.8)
decor_tex("DeadTreeB2", -180, 300, "40_btree", 1.6)
decor_tex("ThornB1", -280, 220, "38_thorn", 1.4)
decor_tex("ThornB2", -80, -280, "38_thorn", 1.2)
decor_tex("BonesB1", -200, -100, "34_bones", 2)
decor_tex("BonesB2", -120, 140, "34_bones", 2)
decor_tex("GraveB1", -350, 80, "33_grave", 2)
decor_tex("GraveB2", -250, 160, "33_grave", 2)
decor_tex("RockB1", -50, 50, "39_rock", 1.8)

# Archery / range
decor_tex("CrystalA1", 80, -280, "37_crystal", 2)
decor_tex("CrystalA2", 320, 260, "37_crystal", 2)
decor_tex("CrystalA3", 200, 0, "37_crystal", 1.5)
decor_tex("RuinA1", 140, 300, "35_ruin", 1.4)
decor_tex("RockA1", 280, -180, "39_rock", 2)
decor_tex("ThornA1", 60, 180, "38_thorn", 1.3)
decor_tex("BonesA1", 220, -120, "34_bones", 2)

# Crypt
decor_tex("DeadTreeC1", 480, -300, "36_dtree", 2)
decor_tex("DeadTreeC2", 720, 280, "40_btree", 1.7)
decor_tex("SkullsC1", 560, -160, "31_skulls", 1.5)
decor_tex("SkullsC2", 680, 140, "31_skulls", 1.5)
decor_tex("GraveC1", 500, 200, "33_grave", 2)
decor_tex("GraveC2", 600, 240, "33_grave", 2)
decor_tex("GraveC3", 700, -220, "33_grave", 2)
decor_tex("BonesC1", 540, 40, "34_bones", 2)
decor_tex("BonesC2", 640, -80, "34_bones", 2)
decor_tex("ThornC1", 760, -40, "38_thorn", 1.5)
decor_tex("CrystalC1", 450, 100, "37_crystal", 2)

# Boss hall — Lich throne + heavy undead dressing
decor_tex("LichThrone", 1080, -40, "30_lich", 1.6, 2)
decor_tex("LichArms", 1080, 40, "30_lich", 1.1, 1)
decor_tex("SkullPileL", 920, -200, "31_skulls", 2)
decor_tex("SkullPileR", 1180, 180, "31_skulls", 2)
decor_tex("SkullPileC", 1000, 200, "31_skulls", 1.6)
decor_tex("DeadTreeBossL", 860, -300, "36_dtree", 2.2)
decor_tex("DeadTreeBossR", 1140, 280, "36_dtree", 2.0)
decor_tex("RuinBossL", 900, 100, "35_ruin", 1.8)
decor_tex("RuinBossR", 1100, -120, "35_ruin", 1.6)
decor_tex("GraveBoss1", 850, 0, "33_grave", 2.2)
decor_tex("GraveBoss2", 950, -280, "33_grave", 2.2)
decor_tex("GraveBoss3", 1150, 0, "33_grave", 2.2)
decor_tex("CrystalBossL", 880, -80, "37_crystal", 2.4)
decor_tex("CrystalBossR", 1120, 80, "37_crystal", 2.4)
decor_tex("ThornBoss1", 820, 200, "38_thorn", 1.8)
decor_tex("ThornBoss2", 1200, -200, "38_thorn", 1.8)
decor_tex("RockBoss1", 1000, -300, "39_rock", 2.2)
decor_tex("RockBoss2", 1050, 280, "39_rock", 2.0)
decor_tex("BonesBoss", 1000, 80, "34_bones", 2.4)
decor_tex("BrokenTreeBoss", 840, 280, "40_btree", 1.8)

# Treasure
decor_tex("ChestGuardBones", 1280, -80, "34_bones", 2)
decor_tex("CrystalT1", 1240, 100, "37_crystal", 2)
decor_tex("CrystalT2", 1360, -100, "37_crystal", 2)
decor_tex("SkullsT", 1320, 0, "31_skulls", 1.8)
decor_tex("GraveT", 1380, 120, "33_grave", 2)

# Kenney accents (torches / chest)
decor = [
    (-750, -350, (48, 16, 16, 16), 2, "TorchA"),
    (-750, 350, (48, 16, 16, 16), 2, "TorchB"),
    (-200, -350, (48, 16, 16, 16), 2, "TorchC"),
    (200, 350, (48, 16, 16, 16), 2, "TorchD"),
    (600, -350, (48, 16, 16, 16), 2, "TorchE"),
    (1000, 350, (48, 16, 16, 16), 2, "TorchF"),
    (1000, -350, (48, 16, 16, 16), 2, "TorchG"),
    (1350, -150, (48, 16, 16, 16), 2, "TorchH"),
    (-500, 0, (128, 112, 16, 16), 2, "ChestEntry"),
    (1300, 0, (128, 112, 16, 16), 3, "ChestBoss"),
]
for x, y, (rx, ry, rw, rh), sc, name in decor:
    w(f'[node name="{name}" type="Sprite2D" parent="Decor"]')
    w(f'position = Vector2({x}, {y})')
    w('texture = ExtResource("24_kenney")')
    w('region_enabled = true')
    w(f'region_rect = Rect2({rx}, {ry}, {rw}, {rh})')
    w(f'scale = Vector2({sc}, {sc})')
    w()

# --- Entities ---
w('[node name="Entities" type="Node2D" parent="."]')
w('y_sort_enabled = true')
w()
w('[node name="Player" parent="Entities" instance=ExtResource("1_player")]')
w('position = Vector2(-700, 0)')
w()
w('[node name="Camera2D" type="Camera2D" parent="Entities/Player"]')
w('position_smoothing_enabled = true')
w('position_smoothing_speed = 8.0')
w('script = ExtResource("18_shake")')
w()
w('[node name="Wisp" parent="Entities" instance=ExtResource("4_comp")]')
w('position = Vector2(-640, 40)')
w()
w('[node name="CombatArea" type="Node2D" parent="Entities"]')
w('script = ExtResource("3_area")')
w('burst_link = ExtResource("17_link")')
w()
w('[node name="Beacon" parent="Entities" instance=ExtResource("20_safe")]')
w('position = Vector2(-760, 0)')
w()
w('[node name="Dialogue" parent="Entities" instance=ExtResource("21_dlg")]')
w()
w('[node name="QuestLog" parent="Entities" instance=ExtResource("22_qp")]')
w()
w('[node name="PauseMenu" parent="Entities" instance=ExtResource("23_pause")]')
w()
w('[node name="DoorExit" parent="Entities" instance=ExtResource("19_door")]')
w('position = Vector2(-790, 0)')
w('target_scene = "res://scenes/world/brasswater_city.tscn"')
w('target_spawn = "CryptExit"')
w('return_to_last = true')
w('door_name = "Leave Crypt"')
w()
w('[node name="Label" type="Label" parent="Entities/DoorExit"]')
w('offset_left = -20.0')
w('offset_top = -48.0')
w('offset_right = 100.0')
w('offset_bottom = -28.0')
w('text = "< Exit"')
w()

def enemy(name, x, y, res_id, meta=None):
    w(f'[node name="{name}" parent="Entities" instance=ExtResource("5_foe")]')
    w(f'position = Vector2({x}, {y})')
    w(f'enemy_data = ExtResource("{res_id}")')
    if meta:
        w(f'{meta}')
    w()

# Barracks — swarm of bone soldiers + red-eyes
enemy("SolA", -300, -200, "6_soldier")
enemy("SolB", -250, 0, "6_soldier")
enemy("SolC", -300, 200, "6_soldier")
enemy("SolD", -120, -250, "6_soldier")
enemy("RedA", -80, -150, "9_red")
enemy("GhostA", -350, 0, "8_ghost")

# Archery — ranged
enemy("ArchA", 120, -220, "7_archer")
enemy("ArchB", 280, 180, "7_archer")
enemy("ObsA", 80, 220, "14_obs")
enemy("SlimeA", 150, 280, "16_slime")
enemy("DashA", 50, -50, "15_dasher")

# Crypt — mummies + more skeletons
enemy("MumA", 500, -180, "12_mummy")
enemy("MumB", 650, 160, "12_mummy")
enemy("SolG", 480, 220, "6_soldier")
enemy("GhostC", 620, -80, "8_ghost")
enemy("WarA", 580, 250, "10_warrior")

# Boss hall — elite pack
enemy("WarBoss", 1000, 0, "10_warrior")
enemy("DemA", 920, -180, "11_demon")
enemy("DemB", 1100, 180, "11_demon")
enemy("BruteA", 1050, -50, "13_brute")
enemy("ArchD", 1150, 50, "7_archer")

# Treasure guards
enemy("WarTr", 1280, -100, "10_warrior")
enemy("RedD", 1320, 100, "9_red")

# Wave spawners (ambush triggers)
w('[node name="SpawnerBarracks" parent="Entities" type="Node2D"]')
w('position = Vector2(-200, 0)')
w('script = ExtResource("26_spawn")')
w('trigger_radius = 200.0')
w('spawn_radius = 110.0')
w('enemies = Array[Resource("res://resources/enemy_data.gd")]([ExtResource("6_soldier"), ExtResource("8_ghost"), ExtResource("6_soldier")])')
w()

w('[node name="SpawnerCrypt" parent="Entities" type="Node2D"]')
w('position = Vector2(600, 0)')
w('script = ExtResource("26_spawn")')
w('trigger_radius = 220.0')
w('spawn_radius = 120.0')
w('enemies = Array[Resource("res://resources/enemy_data.gd")]([ExtResource("12_mummy"), ExtResource("6_soldier"), ExtResource("10_warrior")])')
w()

w('[node name="SpawnerBoss" parent="Entities" type="Node2D"]')
w('position = Vector2(1000, 0)')
w('script = ExtResource("26_spawn")')
w('trigger_radius = 240.0')
w('spawn_radius = 130.0')
w('enemies = Array[Resource("res://resources/enemy_data.gd")]([ExtResource("11_demon"), ExtResource("6_soldier"), ExtResource("7_archer")])')
w()

# --- Combat UI (minimal unique-name set) ---
w('[node name="UI" type="CanvasLayer" parent="."]')
w()
w('[node name="TestUI" type="Control" parent="UI"]')
w('anchors_preset = 15')
w('anchor_right = 1.0')
w('anchor_bottom = 1.0')
w('mouse_filter = 2')
w('script = ExtResource("2_ui")')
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
    w('unique_name_in_owner = true')
    w(f'offset_left = {float(x0)}')
    w(f'offset_top = {float(y0)}')
    w(f'offset_right = {float(x1)}')
    w(f'offset_bottom = {float(y1)}')
    if typ == "ProgressBar":
        w('show_percentage = false')
    w()

# ability buttons column
btns = ["AbilityLight", "AbilityHeavy", "AbilityDash", "AbilityBurst",
        "AbilityAlly", "AbilityPotion", "AbilityParry", "AbilityMark"]
for i, b in enumerate(btns):
    w(f'[node name="{b}" type="Button" parent="UI/TestUI"]')
    w('unique_name_in_owner = true')
    w(f'offset_left = 880.0')
    w(f'offset_top = {100.0 + i * 40.0}')
    w(f'offset_right = 1130.0')
    w(f'offset_bottom = {132.0 + i * 40.0}')
    w(f'text = "{b.replace("Ability", "")}"')
    w()

# spawn markers
w('[node name="Markers" type="Node2D" parent="."]')
w()
w('[node name="Spawn_Entry" type="Marker2D" parent="Markers"]')
w('position = Vector2(-700, 0)')
w()
w('[node name="Spawn_Boss" type="Marker2D" parent="Markers"]')
w('position = Vector2(1000, 0)')
w()

text = "\n".join(lines) + "\n"
os.makedirs(os.path.dirname(OUT), exist_ok=True)
open(OUT, "w", encoding="utf-8").write(text)
print("wrote", OUT, "lines", len(lines), "bytes", len(text))
