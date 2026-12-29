class_name SettingsManager
extends RefCounted

const DEFAULT_PATH: String = "user://settings.cfg"

const ALLOWED_RESOLUTIONS: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
]
const ALLOWED_FPS_LIMITS: Array[int] = [30, 60, 120, 0]
const PARTICLE_LABELS: Array[String] = ["Apagada", "Baja", "Media", "Alta"]
const RESERVED_KEYS: Array[int] = [KEY_ESCAPE, KEY_F1, KEY_F3, KEY_F11, KEY_R, KEY_TAB, KEY_M]
const GLOBAL_GUARDED_ACTIONS: Array[String] = [
	"restart_round",
	"toggle_ai",
	"pause_game",
	"toggle_fullscreen",
	"toggle_mute",
	"toggle_perf",
]

const KEYBIND_SLOTS: Array[String] = [
	"move_left",
	"move_right",
	"defend",
	"grip",
	"throw",
	"leg_attack",
	"slow_mo",
]
const KEYBIND_LABELS: Dictionary = {
	"move_left": "Mover izquierda",
	"move_right": "Mover derecha",
	"defend": "Defender / Framing",
	"grip": "Agarrar / Apretar",
	"throw": "Proyectar / Pasar / Upa",
	"leg_attack": "Piernas / Sumisión",
	"slow_mo": "Foco (Cámara lenta)",
}
const DEFAULT_KEYBINDS: Dictionary = {
	"move_left": KEY_A,
	"move_right": KEY_D,
	"defend": KEY_S,
	"grip": KEY_J,
	"throw": KEY_K,
	"leg_attack": KEY_H,
	"slow_mo": KEY_Q,
}

var master_volume: float = 0.85
var music_volume: float = 0.55
var sfx_volume: float = 0.90
var ui_volume: float = 0.75
var crowd_ambient_enabled: bool = true
var fullscreen: bool = false
var window_size: Vector2i = Vector2i(1280, 720)
var fps_limit: int = 0
var show_fps: bool = false
var brightness: float = 1.0
var particle_level: int = 2
var skip_intro: bool = false
var title_demo_enabled: bool = true
var p1_mouse_enabled: bool = true
var show_action_dock: bool = true
var p1_keybinds: Dictionary = DEFAULT_KEYBINDS.duplicate()


static func _sanitize_window_size(sz: Vector2i) -> Vector2i:
	for allowed: Vector2i in ALLOWED_RESOLUTIONS:
		if allowed == sz:
			return allowed
	return Vector2i(1280, 720)


static func _sanitize_fps_limit(val: int) -> int:
	if val in ALLOWED_FPS_LIMITS:
		return val
	return 0


static func is_reserved_key(physical_keycode: int) -> bool:
	if physical_keycode in RESERVED_KEYS:
		return true
	for act_name: String in GLOBAL_GUARDED_ACTIONS:
		if InputMap.has_action(act_name) and _action_uses_key(act_name, physical_keycode):
			return true
	return false


static func _action_uses_key(action_name: String, physical_keycode: int) -> bool:
	for ev: InputEvent in InputMap.action_get_events(action_name):
		if ev is InputEventKey:
			var kev := ev as InputEventKey
			var code: int = kev.physical_keycode if kev.physical_keycode > 0 else kev.keycode
			if code == physical_keycode:
				return true
	return false


static func is_p2_key(physical_keycode: int) -> bool:
	for act: StringName in InputMap.get_actions():
		var name_s: String = String(act)
		if name_s.begins_with("p2_") and _action_uses_key(name_s, physical_keycode):
			return true
	return false


static func format_key_label(physical_keycode: int) -> String:
	var label: String = OS.get_keycode_string(physical_keycode as Key)
	if label.strip_edges() == "":
		return "?"
	return label


func load_settings(path: String = DEFAULT_PATH) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return
	master_volume = clampf(float(cfg.get_value("audio", "master_volume", 0.85)), 0.0, 1.0)
	music_volume = clampf(float(cfg.get_value("audio", "music_volume", 0.55)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", 0.90)), 0.0, 1.0)
	ui_volume = clampf(float(cfg.get_value("audio", "ui_volume", 0.75)), 0.0, 1.0)
	crowd_ambient_enabled = bool(cfg.get_value("audio", "crowd_ambient_enabled", true))
	fullscreen = bool(cfg.get_value("display", "fullscreen", false))
	var w: int = int(cfg.get_value("display", "window_w", 1280))
	var h: int = int(cfg.get_value("display", "window_h", 720))
	window_size = _sanitize_window_size(Vector2i(w, h))
	fps_limit = _sanitize_fps_limit(int(cfg.get_value("display", "fps_limit", 0)))
	show_fps = bool(cfg.get_value("display", "show_fps", false))
	brightness = clampf(float(cfg.get_value("display", "brightness", 1.0)), 0.75, 1.30)
	particle_level = clampi(int(cfg.get_value("display", "particle_level", 2)), 0, 3)
	skip_intro = bool(cfg.get_value("display", "skip_intro", false))
	title_demo_enabled = bool(cfg.get_value("display", "title_demo_enabled", true))
	p1_mouse_enabled = bool(cfg.get_value("controls", "p1_mouse_enabled", true))
	show_action_dock = bool(cfg.get_value("controls", "show_action_dock", true))

	var loaded_binds: Dictionary = DEFAULT_KEYBINDS.duplicate()
	var used_keys: Array[int] = []
	for slot: String in KEYBIND_SLOTS:
		var def_k: int = int(DEFAULT_KEYBINDS[slot])
		var raw_k: int = int(cfg.get_value("keybinds", slot, def_k))
		if raw_k <= 0 or is_reserved_key(raw_k) or raw_k in used_keys:
			loaded_binds[slot] = def_k if (def_k not in used_keys) else _find_free_default(used_keys)
		else:
			loaded_binds[slot] = raw_k
		used_keys.append(int(loaded_binds[slot]))
	p1_keybinds = loaded_binds


func _find_free_default(used_keys: Array[int]) -> int:
	for slot: String in KEYBIND_SLOTS:
		var k: int = int(DEFAULT_KEYBINDS[slot])
		if k not in used_keys:
			return k
	return KEY_Z


func save_settings(path: String = DEFAULT_PATH) -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master_volume", clampf(master_volume, 0.0, 1.0))
	cfg.set_value("audio", "music_volume", clampf(music_volume, 0.0, 1.0))
	cfg.set_value("audio", "sfx_volume", clampf(sfx_volume, 0.0, 1.0))
	cfg.set_value("audio", "ui_volume", clampf(ui_volume, 0.0, 1.0))
	cfg.set_value("audio", "crowd_ambient_enabled", crowd_ambient_enabled)
	cfg.set_value("display", "fullscreen", fullscreen)
	var clean_sz: Vector2i = _sanitize_window_size(window_size)
	cfg.set_value("display", "window_w", clean_sz.x)
	cfg.set_value("display", "window_h", clean_sz.y)
	cfg.set_value("display", "fps_limit", _sanitize_fps_limit(fps_limit))
	cfg.set_value("display", "show_fps", show_fps)
	cfg.set_value("display", "brightness", clampf(brightness, 0.75, 1.30))
	cfg.set_value("display", "particle_level", clampi(particle_level, 0, 3))
	cfg.set_value("display", "skip_intro", skip_intro)
	cfg.set_value("display", "title_demo_enabled", title_demo_enabled)
	cfg.set_value("controls", "p1_mouse_enabled", p1_mouse_enabled)
	cfg.set_value("controls", "show_action_dock", show_action_dock)
	for slot: String in KEYBIND_SLOTS:
		cfg.set_value("keybinds", slot, int(p1_keybinds.get(slot, DEFAULT_KEYBINDS[slot])))
	return cfg.save(path)


func reset_keybinds(save_now: bool = false, path: String = DEFAULT_PATH) -> void:
	p1_keybinds = DEFAULT_KEYBINDS.duplicate()
	apply_keybinds_to_input_map()
	if save_now:
		save_settings(path)


func reset_defaults(save_now: bool = false, path: String = DEFAULT_PATH) -> void:
	master_volume = 0.85
	music_volume = 0.55
	sfx_volume = 0.90
	ui_volume = 0.75
	crowd_ambient_enabled = true
	fullscreen = false
	window_size = Vector2i(1280, 720)
	fps_limit = 0
	show_fps = false
	brightness = 1.0
	particle_level = 2
	skip_intro = false
	title_demo_enabled = true
	p1_mouse_enabled = true
	show_action_dock = true
	p1_keybinds = DEFAULT_KEYBINDS.duplicate()
	apply_keybinds_to_input_map()
	if save_now:
		save_settings(path)


func rebind_p1_action(slot: String, physical_keycode: int) -> Dictionary:
	if slot not in KEYBIND_SLOTS:
		return {"ok": false, "reason": "invalid_slot"}
	if physical_keycode <= 0:
		return {"ok": false, "reason": "invalid_key"}
	if is_reserved_key(physical_keycode):
		return {"ok": false, "reason": "reserved", "key_label": format_key_label(physical_keycode)}
	if is_p2_key(physical_keycode):
		return {"ok": false, "reason": "conflict_p2", "key_label": format_key_label(physical_keycode)}
	var old_key: int = int(p1_keybinds.get(slot, DEFAULT_KEYBINDS[slot]))
	var swapped_with: String = ""
	for other_slot: String in KEYBIND_SLOTS:
		if other_slot == slot:
			continue
		if int(p1_keybinds.get(other_slot, DEFAULT_KEYBINDS[other_slot])) == physical_keycode:
			p1_keybinds[other_slot] = old_key
			swapped_with = other_slot
			break
	p1_keybinds[slot] = physical_keycode
	apply_keybinds_to_input_map()
	return {"ok": true, "swapped_with": swapped_with}


func get_key_code(slot: String) -> int:
	return int(p1_keybinds.get(slot, DEFAULT_KEYBINDS.get(slot, 0)))


func get_key_label(slot: String) -> String:
	if slot in p1_keybinds or slot in DEFAULT_KEYBINDS:
		return format_key_label(get_key_code(slot))
	if InputMap.has_action(slot):
		for ev: InputEvent in InputMap.action_get_events(slot):
			if ev is InputEventKey:
				var kev := ev as InputEventKey
				var code: int = kev.physical_keycode if kev.physical_keycode > 0 else kev.keycode
				if code > 0:
					return format_key_label(code)
	return "?"


func get_particle_mult() -> float:
	match clampi(particle_level, 0, 3):
		0:
			return 0.0
		1:
			return 0.45
		2:
			return 0.78
		_:
			return 1.0


func apply_to_sound(sfx: SoundFx) -> void:
	if sfx != null and is_instance_valid(sfx):
		sfx.set_volumes(master_volume, sfx_volume, ui_volume)
		sfx.set_crowd_ambient_enabled(crowd_ambient_enabled)


func apply_to_music(music: DojoMusic) -> void:
	if music != null and is_instance_valid(music):
		music.set_volumes(master_volume, music_volume)


func apply_fullscreen() -> void:
	apply_display()


func apply_display() -> void:
	Engine.max_fps = _sanitize_fps_limit(fps_limit)
	if DisplayServer.get_name() == "headless":
		return
	var target_mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != target_mode:
		DisplayServer.window_set_mode(target_mode)
	if not fullscreen:
		var clean_sz: Vector2i = _sanitize_window_size(window_size)
		if DisplayServer.window_get_size() != clean_sz:
			DisplayServer.window_set_size(clean_sz)


func _make_key_event(physical_keycode: int, location: KeyLocation = KEY_LOCATION_UNSPECIFIED) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = physical_keycode as Key
	ev.location = location
	return ev


func _replace_action_single_key(action_name: String, physical_keycode: int) -> void:
	if not InputMap.has_action(action_name):
		return
	InputMap.action_erase_events(action_name)
	InputMap.action_add_event(action_name, _make_key_event(physical_keycode))


func _replace_action_keys_keep_mouse(action_name: String, physical_keycode: int, keep_space: bool = false) -> void:
	if not InputMap.has_action(action_name):
		return
	var preserved: Array[InputEvent] = []
	for ev: InputEvent in InputMap.action_get_events(action_name):
		if ev is InputEventMouseButton:
			preserved.append(ev)
		elif keep_space and ev is InputEventKey and (ev as InputEventKey).physical_keycode == KEY_SPACE:
			preserved.append(ev)
	InputMap.action_erase_events(action_name)
	InputMap.action_add_event(action_name, _make_key_event(physical_keycode))
	for ev_p: InputEvent in preserved:
		InputMap.action_add_event(action_name, ev_p)


func apply_keybinds_to_input_map() -> void:
	var k_left: int = get_key_code("move_left")
	var k_right: int = get_key_code("move_right")
	var k_def: int = get_key_code("defend")
	var k_grip: int = get_key_code("grip")
	var k_throw: int = get_key_code("throw")
	var k_leg: int = get_key_code("leg_attack")
	var k_slow: int = get_key_code("slow_mo")

	var space_used_elsewhere: bool = (k_left == KEY_SPACE or k_right == KEY_SPACE or k_def == KEY_SPACE or k_grip == KEY_SPACE or k_throw == KEY_SPACE or k_slow == KEY_SPACE)

	_replace_action_single_key("p1_left", k_left)
	_replace_action_single_key("p1_right", k_right)
	_replace_action_single_key("p1_down", k_def)
	_replace_action_single_key("p1_grab", k_grip)
	_replace_action_single_key("p1_seoi", k_throw)
	_replace_action_single_key("p1_shoot", k_leg)
	_replace_action_keys_keep_mouse("p1_primary", k_grip, false)
	_replace_action_keys_keep_mouse("p1_secondary", k_throw, false)
	_replace_action_keys_keep_mouse("p1_special", k_leg, not space_used_elsewhere)

	if InputMap.has_action("slow_mo"):
		InputMap.action_erase_events("slow_mo")
		InputMap.action_add_event("slow_mo", _make_key_event(KEY_SHIFT, KEY_LOCATION_LEFT))
		if k_slow != KEY_SHIFT:
			InputMap.action_add_event("slow_mo", _make_key_event(k_slow))
