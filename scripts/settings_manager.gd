class_name SettingsManager
extends RefCounted

const DEFAULT_PATH: String = "user://settings.cfg"

var master_volume: float = 0.85
var sfx_volume: float = 0.90
var ui_volume: float = 0.75
var fullscreen: bool = false
var p1_mouse_enabled: bool = true
var show_action_dock: bool = true


func load_settings(path: String = DEFAULT_PATH) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return
	master_volume = clampf(float(cfg.get_value("audio", "master_volume", 0.85)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", 0.90)), 0.0, 1.0)
	ui_volume = clampf(float(cfg.get_value("audio", "ui_volume", 0.75)), 0.0, 1.0)
	fullscreen = bool(cfg.get_value("display", "fullscreen", false))
	p1_mouse_enabled = bool(cfg.get_value("controls", "p1_mouse_enabled", true))
	show_action_dock = bool(cfg.get_value("controls", "show_action_dock", true))


func save_settings(path: String = DEFAULT_PATH) -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master_volume", clampf(master_volume, 0.0, 1.0))
	cfg.set_value("audio", "sfx_volume", clampf(sfx_volume, 0.0, 1.0))
	cfg.set_value("audio", "ui_volume", clampf(ui_volume, 0.0, 1.0))
	cfg.set_value("display", "fullscreen", fullscreen)
	cfg.set_value("controls", "p1_mouse_enabled", p1_mouse_enabled)
	cfg.set_value("controls", "show_action_dock", show_action_dock)
	return cfg.save(path)


func reset_defaults(save_now: bool = false, path: String = DEFAULT_PATH) -> void:
	master_volume = 0.85
	sfx_volume = 0.90
	ui_volume = 0.75
	fullscreen = false
	p1_mouse_enabled = true
	show_action_dock = true
	if save_now:
		save_settings(path)


func apply_to_sound(sfx: SoundFx) -> void:
	if sfx != null and is_instance_valid(sfx):
		sfx.set_volumes(master_volume, sfx_volume, ui_volume)


func apply_fullscreen() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var target_mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != target_mode:
		DisplayServer.window_set_mode(target_mode)
