# ابزار موقت اسکرین‌شات: صحنه را بالا می‌آورد، چند فریم صبر می‌کند، از ویوپورت عکس می‌گیرد و خارج می‌شود
# استفاده: SHOT_SCENE=res://... SHOT_OUT=out.png SHOT_TELEPORT=x,y SHOT_TIMES=110,400,700 SHOT_TIME_SCALE=0 godot --path . --script res://tests/screenshot_runner.gd
# SHOT_TIMES: چند لحظه در یک اجرا → out_1.png, out_2.png, ... (پیش‌فرض فقط ۱۱۰)
# SHOT_TIME_SCALE: ضریب سرعت زمان؛ ۰ = زمان منجمد (برای تست A/B پیکسل‌به‌پیکسل)
extends SceneTree

var _frames := 0
var _teleported := false
var _times: Array[int] = []
var _saved := 0
var _out_base := ""

func _initialize() -> void:
	var scene := OS.get_environment("SHOT_SCENE")
	if not scene.is_empty():
		change_scene_to_file(scene)
	var times_env := OS.get_environment("SHOT_TIMES")
	if times_env.is_empty():
		times_env = "110"
	for part in times_env.split(","):
		_times.append(int(part))
	_times.sort()
	var out := OS.get_environment("SHOT_OUT")
	_out_base = out if not out.is_empty() else "shot.png"
	Engine.time_scale = float(OS.get_environment("SHOT_TIME_SCALE")) if not OS.get_environment("SHOT_TIME_SCALE").is_empty() else 1.0

func _process(_delta: float) -> bool:
	_frames += 1
	if _frames == 20 and not _teleported:
		_teleported = true
		var tp := OS.get_environment("SHOT_TELEPORT")
		if not tp.is_empty():
			var parts := tp.split(",")
			if parts.size() == 2:
				var pos := Vector2(float(parts[0]), float(parts[1]))
				var player := get_first_node_in_group("player")
				if player != null:
					player.global_position = pos
	if not _times.is_empty() and _frames >= _times[0]:
		_times.pop_front()
		_saved += 1
		var img := root.get_texture().get_image()
		var out_path := _out_base
		if _saved > 1 or _times.size() > 0:
			out_path = _out_base.get_basename() + "_%d.png" % _saved
		img.save_png(out_path)
		print("[SHOT] saved: ", out_path)
	if _times.is_empty():
		Engine.time_scale = 1.0
		quit()
	return false
