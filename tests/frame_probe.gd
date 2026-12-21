# فایل: frame_probe.gd — پروب فریم‌تایم ساید‌ویو (steam_shaft): اندازه‌گیری، نه حدس.
# اجرا: godot --path . --script res://tests/frame_probe.gd  (پنجره‌ای — headless دوربین ندارد)
# فازها: warmup → baseline → backdrop_static → backdrop_hidden → gauge_hidden → restore
#   backdrop_static = set_process خاموش ⇒ فرمان‌های کش‌شده فقط رندر می‌شوند (پیش‌نمایشِ پس از فیکس)
#   backdrop_hidden = کاملاً خارج از صحنه ⇒ سهمِ کلِ بک‌دراپ (draw+redraw)
#   gauge_hidden    = سهمِ گیج فشار HUD
# خروجی: ms/frame هر فاز (avg/p50/p95/max) + draw calls/primitives + نام مقصر با عدد.
# قرارداد: هیچ تغییری در کد بازی نمی‌دهد؛ فقط toggle در صحنهٔ زنده.
extends SceneTree

const SHAFT := "res://scenes/world/steam_shaft.tscn"
const WARMUP := 60
const PHASE_LEN := 120
const SETTLE := 8   # فریم‌های اول هر فاز حساب نمی‌شوند (جابه‌جایی/کامپایل)
const PHASES := ["warmup", "baseline", "backdrop_static", "backdrop_hidden", "gauge_hidden", "restore"]

var _stats := {}
var _acc: Array = []

func _initialize() -> void:
	var err := change_scene_to_file(SHAFT)
	if err != 0:
		print("[Probe] FAIL: scene load err=", err)
		quit(1)
		return
	_run.call_deferred()

func _run() -> void:
	await process_frame
	await process_frame
	var bds := _find_backdrops()
	var gauge := _find_gauge()
	print("[Probe] backdrops=", bds.size(), " gauge_found=", gauge != null,
		" window=", DisplayServer.window_get_size())
	if bds.is_empty():
		print("[Probe] FAIL: no ShaftBackdrop found")
		quit(1)
		return
	# خاموش‌کردن vsync ⇒ دلتاها محدود به سقف ۶۰Hz نمی‌شوند و تفاوت‌ها دیده می‌شوند
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var last_us := Time.get_ticks_usec()
	for p in PHASES.size():
		_configure(p, bds, gauge)
		var ds: Array = []
		var n := WARMUP if p == 0 else PHASE_LEN
		for i in n:
			await process_frame
			var now := Time.get_ticks_usec()
			ds.append(float(now - last_us) / 1000.0)
			last_us = now
		if p > 0:
			_report(PHASES[p], ds)
	_final()
	quit(0)

func _report(phase_name: String, ds: Array) -> void:
	var s: Array = ds.slice(SETTLE)
	s.sort()
	var n := s.size()
	var avg := 0.0
	for v in s:
		avg += float(v)
	avg /= maxf(1.0, float(n))
	var p50: float = float(s[floori(n / 2.0)])
	var p95: float = float(s[floori(n * 0.95)])
	var mx: float = float(s[n - 1])
	_stats[phase_name] = {"avg": avg, "p50": p50, "p95": p95, "max": mx,
		"dc": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"prim": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)}
	print("[Probe] PHASE %-16s avg=%6.2fms p50=%6.2f p95=%6.2f max=%7.2f (~%3.0f fps) dc=%d prim=%d" % [
		phase_name, avg, p50, p95, mx, 1000.0 / avg,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])

func _configure(p: int, bds: Array, gauge: Node) -> void:
	for b in bds:
		_set_tree_process(b, p != 2 and p != 3)
		b.visible = p != 3
	if gauge != null:
		gauge.visible = p != 4

func _set_tree_process(n: Node, on: bool) -> void:
	n.set_process(on)
	for c in n.get_children():
		_set_tree_process(c, on)

func _final() -> void:
	var base: Dictionary = _stats.get("baseline", {})
	var st: Dictionary = _stats.get("backdrop_static", {})
	var hid: Dictionary = _stats.get("backdrop_hidden", {})
	var gh: Dictionary = _stats.get("gauge_hidden", {})
	if base.is_empty():
		print("[Probe] FAIL: no baseline")
		return
	var b_avg := float(base["avg"])
	if not st.is_empty():
		var d_all: float = b_avg - float(st["avg"])
		print("[Probe] CULPRIT backdrop_total(draw+redraw): %.2f ms/frame (%.0f%% of baseline avg)" % [
			d_all, 100.0 * d_all / maxf(0.001, b_avg)])
	if not hid.is_empty() and not st.is_empty():
		var d_gpu: float = float(st["avg"]) - float(hid["avg"])
		print("[Probe] CULPRIT backdrop_static_cached_gpu: %.2f ms/frame" % d_gpu)
	if not gh.is_empty():
		var d_g: float = b_avg - float(gh["avg"])
		print("[Probe] CULPRIT gauge_hud: %.2f ms/frame (%.0f%%)" % [
			d_g, 100.0 * d_g / maxf(0.001, b_avg)])
	print("[Probe] baseline dc=%d prim=%d" % [int(base["dc"]), int(base["prim"])])
	print("[Probe] DONE")

func _find_backdrops() -> Array:
	_acc.clear()
	_walk_backdrops(current_scene)
	return _acc.duplicate()

func _walk_backdrops(n: Node) -> void:
	if n == null:
		return
	if n is ShaftBackdrop:
		_acc.append(n)
	for c in n.get_children():
		_walk_backdrops(c)

func _find_gauge() -> Node:
	_acc.clear()
	_walk_gauge(current_scene)
	return _acc[0] if _acc.size() > 0 else null

func _walk_gauge(n: Node) -> void:
	if n == null:
		return
	var sc: Script = n.get_script()
	if sc != null and String(sc.resource_path).ends_with("pressure_gauge.gd"):
		_acc.append(n)
	for c in n.get_children():
		_walk_gauge(c)
