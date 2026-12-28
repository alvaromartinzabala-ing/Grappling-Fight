class_name BootLoader
extends Control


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


func _ready() -> void:
	try_apply_saved_patch()
	call_deferred("_enter_main")


func _enter_main() -> void:
	if get_tree() != null:
		get_tree().change_scene_to_file(AppVersion.MAIN_SCENE_PATH)
