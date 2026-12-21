# فایل: audio_manager.gd
# مدیریت صدا: موسیقی و افکت با باس جداگانه و ولوم قابل تنظیم.
# بانک synth داخلی (sine+noise) یعنی بدون هیچ فایل صوتی هم فیدبک فوری هست؛
# اگر فایل واقعی دراپ شود، همان نام از فایل پخش می‌شود.
extends Node

var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
const SFX_VOICES: int = 6
var _sfx_index: int = 0
var _synth_bank: Dictionary = {}

# --- سیستم موسیقی: رجیستری ترک‌ها + کراس‌فید دو عرابه ---
# آهنگ جدید در آینده: فقط یک خط به MUSIC_TRACKS اضافه کن و AudioManager.play_music_id("id") بزن
const MUSIC_TRACKS: Dictionary = {
	"ui_menu": "res://audio/music/star_ui.ogg",
}
const MUSIC_FADE_SEC := 1.2
const MUSIC_SILENCE_DB := -50.0
var _deck_b: AudioStreamPlayer
var _active_deck: AudioStreamPlayer
var _current_track_id: String = ""
var _music_tween: Tween

var music_volume_db: float = -8.0
var sfx_volume_db: float = -4.0
# قطع کامل موسیقی (فقط باس Music — SFX دست‌نخورده)؛ ماندگار در settings.json
var music_muted: bool = false
const MUSIC_MUTED_DB := -60.0

const SYNTH_RATE: int = 22050

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	_deck_b = AudioStreamPlayer.new()
	_deck_b.bus = "Music"
	add_child(_deck_b)
	_active_deck = music_player
	for i in SFX_VOICES:
		var voice := AudioStreamPlayer.new()
		voice.bus = "SFX"
		add_child(voice)
		sfx_players.append(voice)
	_ensure_buses()
	apply_volumes()
	_build_synth_bank()

# ساخت باس‌ها اگر نبودند
func _ensure_buses() -> void:
	_ensure_bus("Music")
	_ensure_bus("SFX")

func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)

func apply_volumes() -> void:
	var music_idx := AudioServer.get_bus_index("Music")
	if music_idx != -1:
		AudioServer.set_bus_volume_db(music_idx, MUSIC_MUTED_DB if music_muted else music_volume_db)
	var sfx_idx := AudioServer.get_bus_index("SFX")
	if sfx_idx != -1:
		AudioServer.set_bus_volume_db(sfx_idx, sfx_volume_db)

# --- قطع/وصل موسیقی: یک نقطهٔ کنترل روی باس Music (عرابه‌ها مستقل فید می‌شوند) ---
func set_music_muted(muted: bool) -> void:
	if music_muted == muted:
		return
	music_muted = muted
	apply_volumes()

# پخش موسیقی با آی‌دی از رجیستری + کراس‌فید نرم (آهنگ بعدی روی عرابه‌ی دوم شروع می‌شود)
func play_music_id(track_id: String, fade_sec: float = MUSIC_FADE_SEC) -> void:
	if track_id == _current_track_id and _active_deck != null and _active_deck.playing:
		return
	if not MUSIC_TRACKS.has(track_id):
		push_warning("[Audio] Unknown music track: %s" % track_id)
		return
	var stream := load(MUSIC_TRACKS[track_id]) as AudioStream
	if stream == null:
		return
	stream.set("loop", true)  # OGG/MP3 لوپ می‌پذیرند؛ بقیه بی‌اثر
	var from := _active_deck
	var to := _deck_b if from == music_player else music_player
	to.stream = stream
	to.volume_db = MUSIC_SILENCE_DB if fade_sec > 0.0 else music_volume_db
	to.play()
	_active_deck = to
	_current_track_id = track_id
	print("[Audio] music: %s" % track_id)
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	if fade_sec <= 0.0:
		if from != null and from != to and from.playing:
			from.stop()
		return
	_music_tween = create_tween()
	_music_tween.set_parallel(true)
	_music_tween.tween_property(to, "volume_db", music_volume_db, fade_sec)
	if from != null and from != to and from.playing:
		_music_tween.tween_property(from, "volume_db", MUSIC_SILENCE_DB, fade_sec)
		_music_tween.chain().tween_callback(from.stop)

func current_music_id() -> String:
	return _current_track_id

# توقف با محوشدگی
func stop_music_faded(fade_sec: float = MUSIC_FADE_SEC) -> void:
	_current_track_id = ""
	if _active_deck == null or not _active_deck.playing:
		return
	var deck := _active_deck
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	_music_tween = create_tween()
	_music_tween.tween_property(deck, "volume_db", MUSIC_SILENCE_DB, fade_sec)
	_music_tween.tween_callback(deck.stop)

# پخش موسیقی (اگر فایل نباشد هیچ کاری نمی‌کند) — API قدیمی، سازگار با قبل
func play_music(stream_path: String) -> void:
	if not ResourceLoader.exists(stream_path):
		return
	var stream := load(stream_path) as AudioStream
	if stream == null:
		return
	if music_player.stream == stream and music_player.playing:
		return
	music_player.stream = stream
	music_player.play()

func stop_music() -> void:
	music_player.stop()

# پخش افکت: اول فایل واقعی، وگرنه synth هم‌نام از بانک داخلی
func play_sfx(stream_path: String) -> void:
	if ResourceLoader.exists(stream_path):
		var stream := load(stream_path) as AudioStream
		if stream != null:
			_play_stream(stream)
			return
	var synth_name := stream_path.get_file().get_basename()
	if _synth_bank.has(synth_name):
		_play_stream(_synth_bank[synth_name])

func _play_stream(stream: AudioStream) -> void:
	if sfx_players.is_empty():
		return
	var voice := sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % SFX_VOICES
	voice.stream = stream
	voice.play()

# پخش افکت synth داخلی (فوری، بدون فایل)
func play_synth(synth_name: String) -> void:
	if _synth_bank.has(synth_name):
		_play_stream(_synth_bank[synth_name])

# --- سنتز صدا: sine/nose با attack/decay ---
func _build_synth_bank() -> void:
	_synth_bank["swing_light"] = _tone(660.0, 990.0, 0.09, 0.25, false)
	_synth_bank["swing_heavy"] = _tone(330.0, 140.0, 0.16, 0.4, false)
	_synth_bank["hit_light"] = _tone(880.0, 440.0, 0.07, 0.55, true)
	_synth_bank["hit_heavy"] = _tone(420.0, 110.0, 0.12, 0.7, true)
	_synth_bank["hurt"] = _tone(300.0, 90.0, 0.18, 0.6, true)
	_synth_bank["burst"] = _tone(220.0, 880.0, 0.3, 0.5, true)
	_synth_bank["enemy_die"] = _tone(500.0, 80.0, 0.2, 0.6, true)
	_synth_bank["pickup"] = _tone(990.0, 1485.0, 0.12, 0.45, false)
	_synth_bank["levelup"] = _tone(660.0, 1320.0, 0.22, 0.45, false)
	_synth_bank["door"] = _tone(140.0, 70.0, 0.25, 0.6, true)
	_synth_bank["parry"] = _tone(1200.0, 2400.0, 0.1, 0.5, false)
	_synth_bank["coin"] = _tone(1245.0, 1867.0, 0.14, 0.5, false)
	_synth_bank["mark"] = _tone(700.0, 1050.0, 0.08, 0.4, false)
	_synth_bank["fracture"] = _tone(180.0, 60.0, 0.3, 0.7, true)
	# --- صداهای مکانیزم ساید-اسکرول: پرش، Boost وایسپ، ردشدن، ونت ---
	_synth_bank["jump"] = _tone(220.0, 660.0, 0.14, 0.4, false)
	_synth_bank["boost"] = _tone(440.0, 1320.0, 0.22, 0.5, false)
	_synth_bank["wisp_boost"] = _tone(660.0, 1760.0, 0.25, 0.45, false)
	_synth_bank["boost_deny"] = _tone(220.0, 110.0, 0.16, 0.5, true)
	_synth_bank["vent"] = _tone(900.0, 180.0, 0.4, 0.45, true)

# تولید یک بوق/نویز با sweep فرکانسی و decay نمایی
func _tone(freq_from: float, freq_to: float, duration: float, volume: float, noisy: bool) -> AudioStreamWAV:
	var n := int(SYNTH_RATE * duration)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in n:
		var t := float(i) / SYNTH_RATE
		var frac := float(i) / float(maxi(1, n - 1))
		var freq := lerpf(freq_from, freq_to, frac)
		phase += TAU * freq / SYNTH_RATE
		var attack := minf(t / 0.004, 1.0)
		var env := attack * exp(-t * 14.0 / maxf(duration, 0.05))
		var s := sin(phase) * 0.7
		if noisy:
			s += (randf() * 2.0 - 1.0) * 0.35
		s *= env * volume
		data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SYNTH_RATE
	wav.stereo = false
	wav.data = data
	return wav
