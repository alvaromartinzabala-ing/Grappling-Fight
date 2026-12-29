class_name BootLoader
extends Control

const INTRO_FADE_IN_SEC: float = 0.32
const INTRO_HOLD_SEC: float = 0.72
const INTRO_FADE_OUT_SEC: float = 0.36

@onready var intro_group: Control = $Center/IntroGroup
@onready var gold_rule: ColorRect = $Center/IntroGroup/GoldRule

var _intro_tween: Tween
var _transitioned: bool = false


static func is_valid_saved_patch(state: Dictionary, base_build: int, actual_sha256: String, pck_exists: bool) -> bool:
	if not pck_exists:
		return false
	var saved_build: int = int(state.get("build", 0))
	if saved_build <= base_build:
		return false
	var expected_sha: String = str(state.get("sha256", "")).strip_edges().to_lower()
	if not UpdateManager.is_valid_sha256_hex(expected_sha):
		return false
	return actual_sha256.strip_edges().to_lower() == expected_sha


static func read_saved_state(state_path: String = AppVersion.STATE_PATH) -> Dictionary:
	if not FileAccess.file_exists(state_path):
		return {}
	var f: FileAccess = FileAccess.open(state_path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


static func write_saved_state_atomic(state: Dictionary, state_path: String = AppVersion.STATE_PATH) -> Error:
	var tmp_path: String = state_path + ".tmp"
	var sf: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if sf == null:
		return FileAccess.get_open_error()
	sf.store_string(JSON.stringify(state, "\t"))
	sf.flush()
	var write_err: Error = sf.get_error()
	sf.close()
	var abs_tmp: String = ProjectSettings.globalize_path(tmp_path)
	if write_err != OK:
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(abs_tmp)
		return write_err
	var abs_dest: String = ProjectSettings.globalize_path(state_path)
	var ren_err: Error = DirAccess.rename_absolute(abs_tmp, abs_dest)
	if ren_err != OK and FileAccess.file_exists(tmp_path):
		DirAccess.remove_absolute(abs_tmp)
	return ren_err


static func clear_boot_pending(state_path: String = AppVersion.STATE_PATH) -> void:
	if not FileAccess.file_exists(state_path):
		return
	var state: Dictionary = read_saved_state(state_path)
	if state.is_empty() or not bool(state.get("boot_pending", false)):
		return
	state["boot_pending"] = false
	write_saved_state_atomic(state, state_path)


static func cleanup_patch_files(state_path: String = AppVersion.STATE_PATH, pck_path: String = AppVersion.PATCH_PCK_PATH, tmp_path: String = AppVersion.PATCH_TMP_PATH) -> void:
	for p: String in [state_path, state_path + ".tmp", pck_path, pck_path + ".bak", tmp_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


static func try_apply_saved_patch(
	state_path: String = AppVersion.STATE_PATH,
	pck_path: String = AppVersion.PATCH_PCK_PATH,
	tmp_path: String = AppVersion.PATCH_TMP_PATH,
	allow_headless_test: bool = false
) -> bool:
	if not allow_headless_test and (DisplayServer.get_name() == "headless" or OS.has_feature("editor")):
		return false
	if not FileAccess.file_exists(state_path):
		return false
	var state: Dictionary = read_saved_state(state_path)
	if state.is_empty():
		cleanup_patch_files(state_path, pck_path, tmp_path)
		return false
	if bool(state.get("boot_pending", false)):
		cleanup_patch_files(state_path, pck_path, tmp_path)
		return false
	var pck_exists: bool = FileAccess.file_exists(pck_path)
	var saved_build: int = int(state.get("build", 0))
	if saved_build <= AppVersion.BUILD_NUMBER or not pck_exists:
		cleanup_patch_files(state_path, pck_path, tmp_path)
		return false
	var actual_sha: String = FileAccess.get_sha256(pck_path)
	if not is_valid_saved_patch(state, AppVersion.BUILD_NUMBER, actual_sha, true):
		cleanup_patch_files(state_path, pck_path, tmp_path)
		return false
	state["boot_pending"] = true
	if write_saved_state_atomic(state, state_path) != OK:
		return false
	if not ProjectSettings.load_resource_pack(pck_path, true):
		cleanup_patch_files(state_path, pck_path, tmp_path)
		return false
	return true


static func should_skip_intro(skip_setting: bool, user_args: PackedStringArray, is_headless: bool) -> bool:
	if is_headless or skip_setting:
		return true
	for arg: String in user_args:
		if arg.begins_with("--capture-"):
			return true
	return false


func _ready() -> void:
	try_apply_saved_patch()
	var skip_setting: bool = false
	var settings_script: GDScript = load("res://scripts/settings_manager.gd") as GDScript
	if settings_script != null:
		var cfg: Object = settings_script.new()
		cfg.call("load_settings")
		cfg.call("apply_display")
		skip_setting = bool(cfg.get("skip_intro"))
	var skip: bool = should_skip_intro(skip_setting, OS.get_cmdline_user_args(), DisplayServer.get_name() == "headless")
	if skip:
		call_deferred("_enter_main")
		return
	if intro_group != null:
		intro_group.modulate.a = 0.0
	if gold_rule != null:
		gold_rule.pivot_offset = gold_rule.size * 0.5
		gold_rule.scale = Vector2(0.18, 1.0)
	_intro_tween = create_tween()
	_intro_tween.set_trans(Tween.TRANS_CUBIC)
	_intro_tween.set_ease(Tween.EASE_OUT)
	_intro_tween.tween_property(intro_group, "modulate:a", 1.0, INTRO_FADE_IN_SEC)
	_intro_tween.parallel().tween_property(gold_rule, "scale:x", 1.0, INTRO_FADE_IN_SEC + 0.12)
	_intro_tween.tween_interval(INTRO_HOLD_SEC)
	_intro_tween.tween_property(intro_group, "modulate:a", 0.0, INTRO_FADE_OUT_SEC)
	_intro_tween.tween_callback(_enter_main)


func _input(event: InputEvent) -> void:
	if _transitioned:
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.is_echo():
			_skip_to_main()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			_skip_to_main()


func _skip_to_main() -> void:
	if _intro_tween != null and _intro_tween.is_valid():
		_intro_tween.kill()
	_intro_tween = null
	_enter_main()


func _exit_tree() -> void:
	if _intro_tween != null and _intro_tween.is_valid():
		_intro_tween.kill()
	_intro_tween = null


func _enter_main() -> void:
	if _transitioned:
		return
	_transitioned = true
	if get_tree() != null:
		get_tree().change_scene_to_file(AppVersion.MAIN_SCENE_PATH)
