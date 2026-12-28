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


static func cleanup_patch_files(state_path: String = AppVersion.STATE_PATH, pck_path: String = AppVersion.PATCH_PCK_PATH, tmp_path: String = AppVersion.PATCH_TMP_PATH) -> void:
	for p: String in [state_path, pck_path, tmp_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


static func try_apply_saved_patch() -> bool:
	if DisplayServer.get_name() == "headless" or OS.has_feature("editor"):
		return false
	if not FileAccess.file_exists(AppVersion.STATE_PATH):
		return false
	var state: Dictionary = read_saved_state(AppVersion.STATE_PATH)
	if state.is_empty():
		cleanup_patch_files()
		return false
	var pck_exists: bool = FileAccess.file_exists(AppVersion.PATCH_PCK_PATH)
	var saved_build: int = int(state.get("build", 0))
	if saved_build <= AppVersion.BUILD_NUMBER:
		cleanup_patch_files()
		return false
	if not pck_exists:
		cleanup_patch_files()
		return false
	var actual_sha: String = FileAccess.get_sha256(AppVersion.PATCH_PCK_PATH)
	if not is_valid_saved_patch(state, AppVersion.BUILD_NUMBER, actual_sha, true):
		cleanup_patch_files()
		return false
	if not ProjectSettings.load_resource_pack(AppVersion.PATCH_PCK_PATH, true):
		cleanup_patch_files()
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
	var cfg := SettingsManager.new()
	cfg.load_settings()
	cfg.apply_display()
	var skip: bool = should_skip_intro(cfg.skip_intro, OS.get_cmdline_user_args(), DisplayServer.get_name() == "headless")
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
