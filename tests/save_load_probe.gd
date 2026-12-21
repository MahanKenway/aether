# فایل: save_load_probe.gd
# پروب پذیرش چرخهٔ save/load برای چهار سیستم گلوبال:
#   WorldClock / WorldState / SkillLoadout (با تجهیزات) / QuestManager
# مسیرهای واقعی بازی را تست می‌کند:
#   ذخیره → همان مسیر SafePoint._on_save_pressed (اسلات v3)
#   لود   → همان مسیر MainMenu._on_continue_pressed (اسلات + fallback legacy)
# اجرا: godot --headless --path . --script res://tests/save_load_probe.gd
# نکته: ارجاع استاتیک به autoload/class_name در اسکریپت --script باعث کامپایل
# زودهنگام قبل از ثبت autoloadها می‌شود — همه با lookup زمان‌اجرا گرفته می‌شوند.
extends SceneTree

var _fails := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	await process_frame
	await process_frame
	# autoloadها بعد از شروع main loop در ریشه موجودند
	var sm: Node = get_root().get_node("SaveManager")
	var wc: Node = get_root().get_node("WorldClock")
	var ws: Node = get_root().get_node("WorldState")
	var sl: Node = get_root().get_node("SkillLoadout")
	var qm: Node = get_root().get_node("QuestManager")

	# --- ۰) پاک‌سازی اسلات تست + مهار ساعت (تا _process تداخل نکند) ---
	sm.call("delete_save", 0)
	wc.set("process_mode", Node.PROCESS_MODE_DISABLED)

	# --- ۱) تغییرات «بازی» پیش از ذخیره ---
	wc.set("day", 3)
	wc.set("hour", 17)
	wc.set("minute", 45)
	ws.call("set_flag", "crypt_discovered")
	ws.call("bump", "kills", 7)
	(ws.get("stats") as Dictionary)["kills"] = 7
	var ghost: Resource = load("res://data/skill_ghost_step.tres")
	sl.call("unlock", ghost)
	sl.call("equip", ghost) # اسلات ۲
	qm.set("current_index", 2)

	# --- ۲) ذخیره از مسیر واقعی SafePoint ---
	# نود باید داخل درخت باشد (get_tree) و _ready به SafePanel/دکمه‌ها نیاز دارد — استاب می‌سازیم
	var safe_script: Script = load("res://scripts/world/safe_point.gd")
	var safe: Node = safe_script.new()
	var panel := Control.new()
	panel.name = "SafePanel"
	var pn := Panel.new()
	pn.name = "Panel"
	for btn_name in ["LeadHeroButton", "LeadMiraButton", "SaveButton2", "LeaveButton"]:
		var b := Button.new()
		b.name = btn_name
		pn.add_child(b)
	panel.add_child(pn)
	safe.add_child(panel)
	get_root().add_child(safe)
	safe.call("_on_save_pressed")
	get_root().remove_child(safe)
	safe.free()
	await process_frame
	var saved: Dictionary = sm.call("load_data", 0)
	if saved.is_empty():
		_fail("FAIL save: slot_0.json not written by SafePoint path")
		_finish()
		return
	print("PASS save: slot written via SafePoint path (keys: ", saved.keys(), ")")

	# --- ۳) «شبیه‌سازی خروج و اجرای دوباره»: همهٔ سیستم‌ها به پیش‌فرض بازنشانی ---
	wc.set("day", 1)
	wc.set("hour", 8)
	wc.set("minute", 0)
	ws.set("flags", {"train_unlocked": true, "crypt_discovered": false, "crypt_cleared": false, "warden_defeated": false, "brasswater_intro": false, "undercroft_cleared": false})
	ws.set("stats", {"kills": 0, "deaths": 0, "rooms_cleared": 0, "parries": 0, "clean_combos": 0, "play_time_sec": 0.0})
	(sl.get("unlocked_ids") as Array).clear()
	(sl.get("equipped") as Dictionary).clear()
	qm.set("current_index", 0)

	# --- ۴) لود از مسیر واقعی MainMenu ---
	# (main_menu.gd class_name ندارد؛ نمونه‌سازی بدون add_child تا _ready اجرا نشود)
	var menu_script: Script = load("res://scripts/ui/main_menu.gd")
	var menu: Control = menu_script.new()
	menu.call("_on_continue_pressed")
	menu.free()
	await process_frame
	await process_frame

	# --- ۵) مقایسه‌ها ---
	if int(wc.get("day")) == 3 and int(wc.get("hour")) == 17 and int(wc.get("minute")) == 45:
		print("PASS world_clock: Day 3 17:45 restored")
	else:
		_fail("FAIL world_clock: got Day %d %02d:%02d (want 3 17:45)" % [int(wc.get("day")), int(wc.get("hour")), int(wc.get("minute"))])

	if bool(ws.call("get_flag", "crypt_discovered")) and int((ws.get("stats") as Dictionary).get("kills", 0)) == 7:
		print("PASS world_state: flags + stats restored")
	else:
		_fail("FAIL world_state: crypt_discovered=%s kills=%s" % [ws.call("get_flag", "crypt_discovered"), (ws.get("stats") as Dictionary).get("kills")])

	if bool(sl.call("is_unlocked", ghost)):
		print("PASS skill_unlocked: ghost_step unlocked")
	else:
		_fail("FAIL skill_unlocked: ghost_step missing after load")
	var dash_skill: Resource = sl.call("get_skill", 2)
	if dash_skill != null and str(dash_skill.get("id")) == "ghost_step":
		print("PASS skill_equipped: slot 2 = ghost_step (equipment round-trips)")
	else:
		_fail("FAIL skill_equipped: slot 2 = %s (want ghost_step)" % (dash_skill.get("id") if dash_skill != null else "null"))

	if int(qm.get("current_index")) == 2:
		print("PASS quest_manager: current_index=2 restored")
	else:
		_fail("FAIL quest_manager: current_index=%d (want 2)" % int(qm.get("current_index")))
	var step: Resource = qm.call("current")
	if step != null and str(step.get("id")) == "clear_crypt":
		print("PASS quest_step: active step = 'clear_crypt'")
	else:
		_fail("FAIL quest_step: active=%s" % (step.get("id") if step != null else "null"))

	# --- ۶) سازگاری: سیو بدون کلیدهای جدید نباید چیزی را تغییر دهد ---
	wc.set("day", 1)
	sm.call("apply_global_state", {"version": 3})
	if int(wc.get("day")) == 1:
		print("PASS legacy-compat: save without global keys applied safely")
	else:
		_fail("FAIL legacy-compat: day changed without key")

	# --- ۷) دکمهٔ Continue با سیو اسلات فعال است؟ ---
	if bool(sm.call("has_save", 0)):
		print("PASS menu-gate: Continue enabled with slot save")
	else:
		_fail("FAIL menu-gate: has_save(0) false after save")

	# --- ۸) پاک‌سازی: حذف سیو تست و بازگرداندن سیستم‌ها ---
	sm.call("delete_save", 0)
	wc.set("process_mode", Node.PROCESS_MODE_ALWAYS)
	wc.set("day", 1)
	wc.set("hour", 8)
	wc.set("minute", 0)
	qm.set("current_index", 0)
	(ws.get("stats") as Dictionary)["kills"] = 0
	(ws.get("flags") as Dictionary)["crypt_discovered"] = false
	(sl.get("unlocked_ids") as Array).clear()
	(sl.get("equipped") as Dictionary).clear()
	print("[PROBE] test save deleted, systems reset")

	_finish()

func _fail(msg: String) -> void:
	_fails += 1
	print(msg)

func _finish() -> void:
	if _fails == 0:
		print("SAVE/LOAD PROBE DONE fails=0")
	else:
		print("SAVE/LOAD PROBE DONE fails=%d" % _fails)
	quit(1 if _fails > 0 else 0)
