# فایل: event_bus.gd
# اتوبوس رویداد جهانی: فقط تعریف سیگنال‌های نوع‌دار.
# هیچ منطق بازی در اینجا نیست؛ فقط سیگنال‌ها برای ارتباط بین سیستم‌ها.
extends Node

# --- بازی ---
signal game_state_changed(new_state: int)

# --- تعامل ---
signal interacted(target: Node)
signal interaction_available(available: bool)

# --- صحنه ---
signal scene_transition_started(target_scene: String)
signal scene_transition_finished(target_scene: String)

# --- ذخیره ---
signal save_completed(success: bool)
signal load_completed(success: bool)

# --- مبارزه ریل‌تایم (فاز ۲ بازبینی‌شده) ---
signal pressure_changed(combatant_id: String, new_value: int, max_value: int)
signal overheat_triggered(combatant_id: String)
signal resonance_changed(new_value: int, max_value: int)
signal resonance_burst_available
signal resonance_burst_used(leader_id: String, companion_id: String)
# تخلیهٔ واقعی اورهیت (Vent) توسط _vent_overheat منتشر می‌شود — گیت بخار فاز ۵ به آن گوش می‌دهد
signal vent_used(combatant_id: String)
signal enemy_defeated(enemy_id: String, xp_reward: int, gold_reward: int)
signal combat_area_cleared

# --- AI Brain v1 ---
## آسیب دیدن همراه (دشمنان دارای مغز: ادراک خطر پک)
signal companion_hurt(companion: CompanionController)

# --- سیستم‌های RPG (فاز ۵) ---
signal leveled_up(combatant_id: String, new_level: int)
signal gold_changed(new_value: int)
signal inventory_changed
