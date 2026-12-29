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
const JOY_DEADZONE: float = 0.28
const JOY_TRIGGER_DEADZONE: float = 0.55
const JOY_HOTSWAP_THRESHOLD: float = 0.35
const GAMEPAD_GLYPH_MODES: Array[String] = ["auto", "xbox", "ps"]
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
var screen_shake_enabled: bool = true
var skip_intro: bool = false
var title_demo_enabled: bool = true
var p1_mouse_enabled: bool = true
var show_action_dock: bool = true
var language: String = "es"
var gamepad_glyph_mode: String = "auto"
var active_input_device: String = "kbm"
var p1_keybinds: Dictionary = DEFAULT_KEYBINDS.duplicate()


static func _sanitize_glyph_mode(mode: String) -> String:
	var low: String = mode.to_lower()
	if low in GAMEPAD_GLYPH_MODES:
		return low
	return "auto"


static func detect_glyph_style_for_device(device_idx: int = 0) -> String:
	var joy_name: String = Input.get_joy_name(device_idx).to_lower()
	for tok: String in ["playstation", "dualshock", "dualsense", "ps4", "ps5", "sony"]:
		if tok in joy_name:
			return "ps"
	return "xbox"


func get_effective_glyph_style() -> String:
	if gamepad_glyph_mode == "auto":
		return detect_glyph_style_for_device(0)
	return gamepad_glyph_mode


func set_gamepad_glyph_mode(mode: String) -> void:
	gamepad_glyph_mode = _sanitize_glyph_mode(mode)


func cycle_gamepad_glyph_mode() -> String:
	var idx: int = GAMEPAD_GLYPH_MODES.find(_sanitize_glyph_mode(gamepad_glyph_mode))
	gamepad_glyph_mode = GAMEPAD_GLYPH_MODES[(idx + 1) % GAMEPAD_GLYPH_MODES.size()]
	return gamepad_glyph_mode


func get_gamepad_glyph_mode_label() -> String:
	match _sanitize_glyph_mode(gamepad_glyph_mode):
		"xbox": return "XBOX"
		"ps": return "PLAYSTATION"
		_: return "AUTO"


func set_language(lang: String) -> String:
	language = I18n.set_locale(lang)
	return language


func cycle_language() -> String:
	return set_language("en" if language == "es" else "es")


func set_active_input_device(mode: String) -> void:
	active_input_device = "gamepad" if mode == "gamepad" else "kbm"


func get_connected_joypads_status() -> String:
	var pads: Array[int] = Input.get_connected_joypads()
	if pads.size() >= 2:
		return I18n.t("joy.both")
	if pads.size() == 1:
		return I18n.t("joy.p1")
	return I18n.t("joy.none")


func get_action_prompt_label(action_id: String, mouse_enabled: bool = true) -> String:
	var back_pre: String = I18n.t("prompt.back_prefix")
	var lmb_lbl: String = I18n.t("prompt.lmb")
	var rmb_lbl: String = I18n.t("prompt.rmb")
	var spc_lbl: String = I18n.t("prompt.space")
	if active_input_device == "gamepad":
		var is_ps: bool = get_effective_glyph_style() == "ps"
		match action_id:
			"move": return "LS"
			"up": return "LS↑"
			"down": return "○" if is_ps else "B"
			"grab": return "□" if is_ps else "X"
			"seoi": return "△" if is_ps else "Y"
			"leg": return "✕" if is_ps else "A"
			"focus": return "L2"
			"back_grab": return back_pre + ("□" if is_ps else "X")
			"back_seoi": return back_pre + ("△" if is_ps else "Y")
	match action_id:
		"move": return "%s/%s" % [get_key_label("move_left"), get_key_label("move_right")]
		"up": return get_key_label("p1_up")
		"down": return get_key_label("defend")
		"grab": return lmb_lbl if mouse_enabled else get_key_label("grip")
		"seoi": return rmb_lbl if mouse_enabled else get_key_label("throw")
		"leg": return spc_lbl if mouse_enabled else get_key_label("leg_attack")
		"focus": return "Shift / %s" % get_key_label("slow_mo")
		"back_grab": return back_pre + (lmb_lbl if mouse_enabled else get_key_label("grip"))
		"back_seoi": return back_pre + (rmb_lbl if mouse_enabled else get_key_label("throw"))
		_: return get_key_label(action_id)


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
	screen_shake_enabled = bool(cfg.get_value("display", "screen_shake_enabled", true))
	skip_intro = bool(cfg.get_value("display", "skip_intro", false))
	title_demo_enabled = bool(cfg.get_value("display", "title_demo_enabled", true))
	p1_mouse_enabled = bool(cfg.get_value("controls", "p1_mouse_enabled", true))
	show_action_dock = bool(cfg.get_value("controls", "show_action_dock", true))
	gamepad_glyph_mode = _sanitize_glyph_mode(str(cfg.get_value("controls", "gamepad_glyph_mode", "auto")))
	language = I18n.set_locale(str(cfg.get_value("general", "language", "es")))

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
	cfg.set_value("display", "screen_shake_enabled", screen_shake_enabled)
	cfg.set_value("display", "skip_intro", skip_intro)
	cfg.set_value("display", "title_demo_enabled", title_demo_enabled)
	cfg.set_value("controls", "p1_mouse_enabled", p1_mouse_enabled)
	cfg.set_value("controls", "show_action_dock", show_action_dock)
	cfg.set_value("controls", "gamepad_glyph_mode", _sanitize_glyph_mode(gamepad_glyph_mode))
	cfg.set_value("general", "language", I18n.normalize_locale(language))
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
	screen_shake_enabled = true
	skip_intro = false
	title_demo_enabled = true
	p1_mouse_enabled = true
	show_action_dock = true
	language = I18n.set_locale("es")
	gamepad_glyph_mode = "auto"
	p1_keybinds = DEFAULT_KEYBINDS.duplicate()
	apply_keybinds_to_input_map()
	if save_now:
		save_settings(path)


func set_keybind(slot: String, physical_keycode: int) -> Dictionary:
	return rebind_p1_action(slot, physical_keycode)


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
	var preserved_joy: Array[InputEvent] = []
	for ev: InputEvent in InputMap.action_get_events(action_name):
		if ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
			preserved_joy.append(ev)
	InputMap.action_erase_events(action_name)
	InputMap.action_add_event(action_name, _make_key_event(physical_keycode))
	for ev_j: InputEvent in preserved_joy:
		InputMap.action_add_event(action_name, ev_j)


func _replace_action_keys_keep_mouse(action_name: String, physical_keycode: int, keep_space: bool = false) -> void:
	if not InputMap.has_action(action_name):
		return
	var preserved: Array[InputEvent] = []
	for ev: InputEvent in InputMap.action_get_events(action_name):
		if ev is InputEventMouseButton or ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
			preserved.append(ev)
		elif keep_space and ev is InputEventKey and (ev as InputEventKey).physical_keycode == KEY_SPACE:
			preserved.append(ev)
	InputMap.action_erase_events(action_name)
	InputMap.action_add_event(action_name, _make_key_event(physical_keycode))
	for ev_p: InputEvent in preserved:
		InputMap.action_add_event(action_name, ev_p)


func _strip_joy_events(action_name: String) -> void:
	if not InputMap.has_action(action_name):
		return
	var keep: Array[InputEvent] = []
	for ev: InputEvent in InputMap.action_get_events(action_name):
		if not (ev is InputEventJoypadButton or ev is InputEventJoypadMotion):
			keep.append(ev)
	InputMap.action_erase_events(action_name)
	for ev_k: InputEvent in keep:
		InputMap.action_add_event(action_name, ev_k)


func _add_joy_button(action_name: String, btn: JoyButton, device_id: int) -> void:
	if not InputMap.has_action(action_name):
		return
	var ev := InputEventJoypadButton.new()
	ev.device = device_id
	ev.button_index = btn
	InputMap.action_add_event(action_name, ev)


func _add_joy_axis(action_name: String, axis: JoyAxis, axis_val: float, device_id: int, deadzone: float = JOY_DEADZONE) -> void:
	if not InputMap.has_action(action_name):
		return
	InputMap.action_set_deadzone(action_name, deadzone)
	var ev := InputEventJoypadMotion.new()
	ev.device = device_id
	ev.axis = axis
	ev.axis_value = axis_val
	InputMap.action_add_event(action_name, ev)


func _register_fighter_joy_bindings(prefix: String, dev_id: int) -> void:
	var a_left: String = prefix + "left"
	var a_right: String = prefix + "right"
	var a_up: String = prefix + "up"
	var a_down: String = prefix + "down"
	var a_grab: String = prefix + "grab"
	var a_seoi: String = prefix + "seoi"
	var a_shoot: String = prefix + "shoot"
	for act_n: String in [a_left, a_right, a_up, a_down, a_grab, a_seoi, a_shoot]:
		_strip_joy_events(act_n)
	_add_joy_axis(a_left, JOY_AXIS_LEFT_X, -1.0, dev_id)
	_add_joy_button(a_left, JOY_BUTTON_DPAD_LEFT, dev_id)
	_add_joy_axis(a_right, JOY_AXIS_LEFT_X, 1.0, dev_id)
	_add_joy_button(a_right, JOY_BUTTON_DPAD_RIGHT, dev_id)
	_add_joy_axis(a_up, JOY_AXIS_LEFT_Y, -1.0, dev_id)
	_add_joy_button(a_up, JOY_BUTTON_DPAD_UP, dev_id)
	_add_joy_button(a_down, JOY_BUTTON_B, dev_id)
	_add_joy_button(a_down, JOY_BUTTON_LEFT_SHOULDER, dev_id)
	_add_joy_button(a_grab, JOY_BUTTON_X, dev_id)
	_add_joy_button(a_seoi, JOY_BUTTON_Y, dev_id)
	_add_joy_button(a_shoot, JOY_BUTTON_A, dev_id)
	_add_joy_button(a_shoot, JOY_BUTTON_RIGHT_SHOULDER, dev_id)


func apply_gamepad_bindings() -> void:
	_register_fighter_joy_bindings("p1_", 0)
	_register_fighter_joy_bindings("p2_", 1)

	for p1_alias: String in ["p1_primary", "p1_secondary", "p1_special", "slow_mo", "pause_game", "ui_accept", "ui_cancel", "ui_up", "ui_down", "ui_left", "ui_right"]:
		_strip_joy_events(p1_alias)

	_add_joy_button("p1_primary", JOY_BUTTON_X, 0)
	_add_joy_button("p1_secondary", JOY_BUTTON_Y, 0)
	_add_joy_button("p1_special", JOY_BUTTON_A, 0)
	_add_joy_button("p1_special", JOY_BUTTON_RIGHT_SHOULDER, 0)

	_add_joy_axis("slow_mo", JOY_AXIS_TRIGGER_LEFT, 1.0, 0, JOY_TRIGGER_DEADZONE)
	_add_joy_button("slow_mo", JOY_BUTTON_LEFT_STICK, 0)

	_add_joy_button("pause_game", JOY_BUTTON_START, -1)

	_add_joy_button("ui_accept", JOY_BUTTON_A, -1)
	_add_joy_button("ui_cancel", JOY_BUTTON_B, -1)
	_add_joy_axis("ui_up", JOY_AXIS_LEFT_Y, -1.0, -1)
	_add_joy_button("ui_up", JOY_BUTTON_DPAD_UP, -1)
	_add_joy_axis("ui_down", JOY_AXIS_LEFT_Y, 1.0, -1)
	_add_joy_button("ui_down", JOY_BUTTON_DPAD_DOWN, -1)
	_add_joy_axis("ui_left", JOY_AXIS_LEFT_X, -1.0, -1)
	_add_joy_button("ui_left", JOY_BUTTON_DPAD_LEFT, -1)
	_add_joy_axis("ui_right", JOY_AXIS_LEFT_X, 1.0, -1)
	_add_joy_button("ui_right", JOY_BUTTON_DPAD_RIGHT, -1)


func apply_all(sfx: SoundFx = null, music: DojoMusic = null) -> void:
	language = I18n.set_locale(language)
	apply_keybinds_to_input_map()
	apply_gamepad_bindings()
	apply_to_sound(sfx)
	apply_to_music(music)
	apply_display()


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
		var preserved_slow_joy: Array[InputEvent] = []
		for ev_s: InputEvent in InputMap.action_get_events("slow_mo"):
			if ev_s is InputEventJoypadButton or ev_s is InputEventJoypadMotion:
				preserved_slow_joy.append(ev_s)
		InputMap.action_erase_events("slow_mo")
		InputMap.action_add_event("slow_mo", _make_key_event(KEY_SHIFT, KEY_LOCATION_LEFT))
		if k_slow != KEY_SHIFT:
			InputMap.action_add_event("slow_mo", _make_key_event(k_slow))
		for ev_sj: InputEvent in preserved_slow_joy:
			InputMap.action_add_event("slow_mo", ev_sj)
	apply_gamepad_bindings()
