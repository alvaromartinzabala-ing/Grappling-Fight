class_name AppVersion
extends RefCounted

const VERSION: String = "0.1.0-Beta"
const BUILD_NUMBER: int = 1
const MIN_BASE_BUILD: int = 1
const REPO_SLUG: String = "alvaromartinzabala-ing/Grappling-Fight"
const UPDATES_DIR: String = "user://updates"
const STATE_PATH: String = "user://updates/state.json"
const PATCH_PCK_PATH: String = "user://updates/patch.pck"
const PATCH_TMP_PATH: String = "user://updates/patch.pck.tmp"
const MAIN_SCENE_PATH: String = "res://scenes/main.tscn"


static func get_display_version() -> String:
	return "v" + VERSION
