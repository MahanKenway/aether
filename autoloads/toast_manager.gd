# Scene-independent notifications. Never joins the combat_area group.
# Real-time clock: beacon/shop pauses and combat hit-stop cannot freeze a toast.
extends CanvasLayer

signal message_shown(text: String, kind: String)
signal message_finished(text: String, reason: String)
signal message_dropped(text: String, reason: String)

const MAX_PENDING: int = 8
const MAX_TEXT_LENGTH: int = 360
const PENDING_TTL: float = 15.0
const FADE_SECONDS: float = 0.16
const PRIORITIES: Dictionary = {"info": 0, "success": 0, "warning": 1, "error": 2}
const ACCENTS: Dictionary = {
	"info": Color("#6A8C4A"),
	"success": Color("#3E7A4A"),
	"warning": Color("#A67C2A"),
	"error": Color("#9A3A32"),
}
const TITLES: Dictionary = {
	"info": "AETHER", "success": "DONE", "warning": "CAUTION", "error": "ERROR"
}

var _pending: Array[Dictionary] = []
var _active: Dictionary = {}
var _remaining: float = 0.0
var _last_tick_msec: int = 0
var _transitioning: bool = false
var _screen: Control
var _panel: PanelContainer
var _heading: Label
var _label: Label
var _style: StyleBoxFlat

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 90
	_build_ui()
	_last_tick_msec = Time.get_ticks_msec()
	var bus := get_node_or_null("/root/EventBus")
	if bus != null:
		bus.connect("scene_transition_started", _on_scene_transition_started)
		bus.connect("scene_transition_finished", _on_scene_transition_finished)
	get_viewport().size_changed.connect(_layout)
	_layout()

# One-argument calls remain valid through CombatArea's compatibility adapter.
func show_message(text: String, kind: String = "info", duration: float = 0.0) -> void:
	var clean := text.strip_edges()
	if clean.is_empty():
		return
	if clean.length() > MAX_TEXT_LENGTH:
		clean = clean.left(MAX_TEXT_LENGTH - 3) + "..."
	if not PRIORITIES.has(kind):
		kind = "info"
	var key := kind + "\n" + clean
	# Duplicates never reset the clock: repeated triggers cannot monopolize UI.
	if _active.get("key", "") == key:
		return
	_prune_expired()
	for pending_entry in _pending:
		if pending_entry["key"] == key:
			return
	var seconds := clampf(2.4 + float(clean.length()) * 0.025, 2.4, 7.0)
	if duration > 0.0 and is_finite(duration):
		seconds = clampf(duration, 0.25, 10.0)
	var entry: Dictionary = {
		"text": clean,
		"kind": kind,
		"key": key,
		"priority": int(PRIORITIES[kind]),
		"duration": seconds,
		"expires_at": _now() + PENDING_TTL,
	}
	if _active.is_empty() and not _transitioning:
		_display(entry)
		return
	# Urgent feedback must not wait behind defeated-enemy notifications.
	# Interrupted messages are deliberately not replayed.
	if not _transitioning and not _active.is_empty() and int(entry["priority"]) > int(_active["priority"]):
		_finish_active("preempted")
		_display(entry)
		return
	_enqueue(entry)

func clear() -> void:
	_pending.clear()
	_finish_active("cleared")

func _process(_delta: float) -> void:
	var tick := Time.get_ticks_msec()
	var elapsed := maxf(0.0, float(tick - _last_tick_msec) / 1000.0)
	_last_tick_msec = tick
	_prune_expired()
	if _transitioning:
		return
	if _active.is_empty():
		_advance()
		return
	_remaining -= elapsed
	if _remaining <= 0.0:
		_finish_active("expired")
		_advance()
	else:
		_panel.modulate.a = clampf(_remaining / FADE_SECONDS, 0.0, 1.0)

func _enqueue(entry: Dictionary) -> void:
	if _pending.size() >= MAX_PENDING:
		# Priority-descending, FIFO within each priority.
		# Reject overflow unless the new message outranks the lowest pending one.
		var tail: Dictionary = _pending.back()
		if int(entry["priority"]) <= int(tail["priority"]):
			message_dropped.emit(str(entry["text"]), "queue_full")
			return
		var dropped: Dictionary = _pending.pop_back()
		message_dropped.emit(str(dropped["text"]), "replaced_by_urgent")
	var position: int = _pending.size()
	for i in range(_pending.size()):
		if int(entry["priority"]) > int(_pending[i]["priority"]):
			position = i
			break
	_pending.insert(position, entry)

func _advance() -> void:
	_prune_expired()
	if not _pending.is_empty() and not _transitioning:
		var entry: Dictionary = _pending.pop_front()
		_display(entry)

func _display(entry: Dictionary) -> void:
	_active = entry
	_remaining = float(entry["duration"])
	_last_tick_msec = Time.get_ticks_msec()
	_label.text = str(entry["text"])
	var kind := str(entry["kind"])
	_heading.text = str(TITLES[kind])
	_heading.add_theme_color_override("font_color", ACCENTS[kind])
	_style.border_color = ACCENTS[kind]
	_panel.modulate.a = 1.0
	_panel.show()
	_layout()
	print("[Toast/%s] %s" % [kind, entry["text"]])
	message_shown.emit(str(entry["text"]), kind)

func _finish_active(reason: String) -> void:
	var old_text := str(_active.get("text", ""))
	_active = {}
	_remaining = 0.0
	if is_instance_valid(_panel):
		_panel.hide()
		_panel.modulate.a = 1.0
	if not old_text.is_empty():
		message_finished.emit(old_text, reason)

func _prune_expired() -> void:
	var now := _now()
	for i in range(_pending.size() - 1, -1, -1):
		if float(_pending[i]["expires_at"]) <= now:
			var text := str(_pending[i]["text"])
			_pending.remove_at(i)
			message_dropped.emit(text, "stale")

func _on_scene_transition_started(_target_scene: String) -> void:
	_transitioning = true
	clear()

func _on_scene_transition_finished(_target_scene: String) -> void:
	_transitioning = false
	_last_tick_msec = Time.get_ticks_msec()
	# Only messages received after transition-start survive into the new scene.
	_advance()

func _now() -> float:
	return float(Time.get_ticks_msec()) / 1000.0

func _build_ui() -> void:
	_screen = Control.new()
	_screen.name = "ToastOverlay"
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_screen)
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	_panel.name = "ToastPanel"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(_panel)
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_style = StyleBoxFlat.new()
	_style.bg_color = Color("#E5D6A1")
	_style.set_border_width_all(3)
	_style.border_color = Color("#603928")
	_style.content_margin_left = 14.0
	_style.content_margin_right = 14.0
	_style.content_margin_top = 10.0
	_style.content_margin_bottom = 12.0
	_panel.add_theme_stylebox_override("panel", _style)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 4)
	_panel.add_child(column)
	_heading = Label.new()
	_heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_heading.add_theme_font_size_override("font_size", 12)
	_heading.add_theme_color_override("font_color", Color("#3E1F1D"))
	column.add_child(_heading)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", 15)
	_label.add_theme_color_override("font_color", Color("#3E1F1D"))
	column.add_child(_label)
	_panel.hide()

func _layout() -> void:
	if not is_instance_valid(_panel):
		return
	var width := maxf(64.0, minf(560.0, get_viewport().get_visible_rect().size.x - 32.0))
	_panel.offset_left = -width * 0.5
	_panel.offset_right = width * 0.5
	_panel.offset_top = 20.0
	_panel.offset_bottom = 20.0
