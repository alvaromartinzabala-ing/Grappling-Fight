class_name UpdateManager
extends Node

signal state_changed(status: String, message: String, progress: float)

const ALLOWED_HOSTS: Array[String] = [
	"github.com",
	"objects.githubusercontent.com",
	"release-assets.githubusercontent.com",
]
const RELEASES_API_URL: String = "https://api.github.com/repos/%s/releases?per_page=5"
const MANIFEST_ASSET_NAME: String = "update-manifest.json"
const REQ_USER_AGENT: String = "User-Agent: GrapplingFight-Updater"
const REQ_ACCEPT: String = "Accept: application/vnd.github+json"
const MANIFEST_TIMEOUT_SEC: float = 20.0
const DOWNLOAD_TIMEOUT_SEC: float = 120.0
const MAX_SAFE_REDIRECTS: int = 5

enum ReqStage { NONE, RELEASES, MANIFEST, DOWNLOAD_PCK }

var status: String = "idle"
var status_message: String = ""
var download_progress: float = 0.0
var remote_version: String = ""
var remote_build: int = 0
var remote_pck_url: String = ""
var remote_pck_sha256: String = ""
var remote_release_url: String = ""

var _http: HTTPRequest
var _stage: ReqStage = ReqStage.NONE
var _silent: bool = false
var _pending_release_url: String = ""
var _pending_headers: PackedStringArray = PackedStringArray()
var _redirect_count: int = 0


static func is_newer_build(remote_build_num: int, current_build_num: int) -> bool:
	return remote_build_num > current_build_num


static func is_base_compatible(min_base_build: int, current_base_build: int) -> bool:
	return min_base_build <= current_base_build


static func is_valid_sha256_hex(h: String) -> bool:
	var clean: String = h.strip_edges()
	if clean.length() != 64:
		return false
	for i in range(64):
		var c: int = clean.unicode_at(i)
		var is_digit: bool = c >= 48 and c <= 57
		var is_upper_hex: bool = c >= 65 and c <= 70
		var is_lower_hex: bool = c >= 97 and c <= 102
		if not (is_digit or is_upper_hex or is_lower_hex):
			return false
	return true


static func is_allowed_download_url(url: String) -> bool:
	var clean: String = url.strip_edges()
	if not clean.begins_with("https://"):
		return false
	var rest: String = clean.substr(8)
	var path_idx: int = rest.find("/")
	var query_idx: int = rest.find("?")
	var hash_idx: int = rest.find("#")
	var end_idx: int = rest.length()
	for idx: int in [path_idx, query_idx, hash_idx]:
		if idx != -1 and idx < end_idx:
			end_idx = idx
	var authority: String = rest.substr(0, end_idx)
	if authority == "" or authority.contains("@"):
		return false
	var port_idx: int = authority.find(":")
	var host: String = (authority.substr(0, port_idx) if port_idx != -1 else authority).to_lower()
	return host in ALLOWED_HOSTS


static func verify_file_sha256(path: String, expected_sha256: String) -> bool:
	if not is_valid_sha256_hex(expected_sha256):
		return false
	if not FileAccess.file_exists(path):
		return false
	return FileAccess.get_sha256(path).strip_edges().to_lower() == expected_sha256.strip_edges().to_lower()


static func select_release_manifest_url(releases_data: Variant) -> Dictionary:
	if not (releases_data is Array):
		return {}
	for entry: Variant in (releases_data as Array):
		if not (entry is Dictionary):
			continue
		var rel: Dictionary = entry as Dictionary
		if bool(rel.get("draft", false)):
			continue
		var rel_url: String = str(rel.get("html_url", ""))
		var assets: Variant = rel.get("assets", [])
		if not (assets is Array):
			continue
		for asset_v: Variant in (assets as Array):
			if not (asset_v is Dictionary):
				continue
			var asset: Dictionary = asset_v as Dictionary
			if str(asset.get("name", "")) != MANIFEST_ASSET_NAME:
				continue
			var dl_url: String = str(asset.get("browser_download_url", ""))
			if is_allowed_download_url(dl_url) and is_allowed_download_url(rel_url):
				return {
					"manifest_url": dl_url,
					"release_url": rel_url,
					"tag_name": str(rel.get("tag_name", "")),
				}
	return {}


static func evaluate_manifest(manifest: Dictionary, current_build: int, base_build: int, current_version_label: String = "") -> Dictionary:
	var r_ver: String = str(manifest.get("version", "")).strip_edges()
	var r_build: int = int(manifest.get("build", 0))
	var min_base: int = int(manifest.get("min_base_build", 1))
	var pck_url: String = str(manifest.get("pck_url", "")).strip_edges()
	var pck_sha: String = str(manifest.get("pck_sha256", "")).strip_edges().to_lower()
	var rel_url: String = str(manifest.get("release_url", "")).strip_edges()
	if r_ver == "" or r_build <= 0:
		return {"status": "error", "message": "Manifiesto inválido"}
	if not is_newer_build(r_build, current_build):
		var eff_lbl: String = current_version_label.strip_edges()
		if eff_lbl == "":
			eff_lbl = AppVersion.get_display_version()
		elif not eff_lbl.begins_with("v"):
			eff_lbl = "v" + eff_lbl
		return {"status": "up_to_date", "message": "Actualizado · %s" % eff_lbl}
	if not is_allowed_download_url(rel_url):
		return {"status": "error", "message": "URL de release no válida"}
	if not is_base_compatible(min_base, base_build):
		return {
			"status": "base_required",
			"message": "Nueva v%s requiere descarga completa" % r_ver,
			"version": r_ver,
			"build": r_build,
			"release_url": rel_url,
		}
	if not is_allowed_download_url(pck_url) or not is_valid_sha256_hex(pck_sha):
		return {"status": "error", "message": "Parche no válido o sin SHA-256"}
	return {
		"status": "update_available",
		"message": "Actualización v%s lista" % r_ver,
		"version": r_ver,
		"build": r_build,
		"pck_url": pck_url,
		"pck_sha256": pck_sha,
		"release_url": rel_url,
	}


func get_effective_build() -> int:
	var best: int = AppVersion.BUILD_NUMBER
	var state: Dictionary = BootLoader.read_saved_state(AppVersion.STATE_PATH)
	if not state.is_empty():
		var saved_b: int = int(state.get("build", 0))
		if saved_b > best and FileAccess.file_exists(AppVersion.PATCH_PCK_PATH):
			if verify_file_sha256(AppVersion.PATCH_PCK_PATH, str(state.get("sha256", ""))):
				best = saved_b
	return best


func get_effective_version_label() -> String:
	var state: Dictionary = BootLoader.read_saved_state(AppVersion.STATE_PATH)
	if not state.is_empty() and int(state.get("build", 0)) > AppVersion.BUILD_NUMBER:
		if FileAccess.file_exists(AppVersion.PATCH_PCK_PATH) and verify_file_sha256(AppVersion.PATCH_PCK_PATH, str(state.get("sha256", ""))):
			return "v" + str(state.get("version", AppVersion.VERSION))
	return AppVersion.get_display_version()


func _ensure_http() -> void:
	if _http != null and is_instance_valid(_http):
		return
	_http = HTTPRequest.new()
	_http.name = "UpdateHTTP"
	_http.use_threads = true
	_http.max_redirects = 0
	_http.timeout = MANIFEST_TIMEOUT_SEC
	_http.request_completed.connect(_on_request_completed)
	add_child(_http)


func _set_state(new_status: String, msg: String, prog: float = 0.0) -> void:
	status = new_status
	status_message = msg
	download_progress = clampf(prog, 0.0, 1.0)
	state_changed.emit(status, status_message, download_progress)


func start_auto_check_if_allowed() -> void:
	if DisplayServer.get_name() == "headless" or OS.has_feature("editor"):
		return
	check_for_updates(true)


func check_for_updates(silent: bool = false) -> void:
	if _stage != ReqStage.NONE:
		return
	if DisplayServer.get_name() == "headless":
		if not silent:
			_set_state("error", "Sin red en modo headless")
		return
	_silent = silent
	_ensure_http()
	_http.download_file = ""
	_http.timeout = MANIFEST_TIMEOUT_SEC
	_redirect_count = 0
	_stage = ReqStage.RELEASES
	_set_state("checking", "Buscando actualizaciones...", 0.0)
	var api_url: String = RELEASES_API_URL % AppVersion.REPO_SLUG
	_pending_headers = PackedStringArray([REQ_ACCEPT, REQ_USER_AGENT])
	var err: Error = _http.request(api_url, _pending_headers)
	if err != OK:
		_stage = ReqStage.NONE
		_set_state("error", "" if _silent else "No se pudo consultar GitHub")


func start_download() -> void:
	if status != "update_available" or _stage != ReqStage.NONE:
		return
	if not is_allowed_download_url(remote_pck_url) or not is_valid_sha256_hex(remote_pck_sha256):
		_set_state("error", "Enlace de parche rechazado")
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(AppVersion.UPDATES_DIR))
	if FileAccess.file_exists(AppVersion.PATCH_TMP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(AppVersion.PATCH_TMP_PATH))
	_ensure_http()
	_http.download_file = AppVersion.PATCH_TMP_PATH
	_http.timeout = DOWNLOAD_TIMEOUT_SEC
	_redirect_count = 0
	_stage = ReqStage.DOWNLOAD_PCK
	_set_state("downloading", "Descargando 0%...", 0.0)
	_pending_headers = PackedStringArray([REQ_USER_AGENT])
	var err: Error = _http.request(remote_pck_url, _pending_headers)
	if err != OK:
		_stage = ReqStage.NONE
		_http.download_file = ""
		_set_state("error", "Error al iniciar descarga")


func open_release_page() -> void:
	if is_allowed_download_url(remote_release_url):
		OS.shell_open(remote_release_url)


func restart_to_apply() -> bool:
	if status != "ready_to_restart":
		return false
	if DisplayServer.get_name() == "headless" or OS.has_feature("editor"):
		return false
	var pid: int = OS.create_process(OS.get_executable_path(), PackedStringArray())
	return pid > 0


func _process(_delta: float) -> void:
	if _stage != ReqStage.DOWNLOAD_PCK or _http == null or not is_instance_valid(_http):
		return
	var total: int = _http.get_body_size()
	var got: int = _http.get_downloaded_bytes()
	if total > 0:
		var ratio: float = clampf(float(got) / float(total), 0.0, 1.0)
		_set_state("downloading", "Descargando %d%%..." % int(round(ratio * 100.0)), ratio)
	elif got > 0:
		_set_state("downloading", "Descargando %d KB..." % int(got / 1024), 0.0)


static func _extract_location_header(headers: PackedStringArray) -> String:
	for h: String in headers:
		if h.to_lower().begins_with("location:"):
			return h.substr(9).strip_edges()
	return ""


func _on_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	var prev_stage: ReqStage = _stage
	_stage = ReqStage.NONE
	if _http != null and is_instance_valid(_http):
		_http.download_file = ""

	if result == HTTPRequest.RESULT_SUCCESS and response_code in [301, 302, 303, 307, 308]:
		var loc: String = _extract_location_header(headers)
		if _redirect_count >= MAX_SAFE_REDIRECTS or not is_allowed_download_url(loc):
			if prev_stage == ReqStage.DOWNLOAD_PCK:
				_remove_tmp()
			_set_state("error", "" if (_silent and prev_stage != ReqStage.DOWNLOAD_PCK) else "Redirección rechazada")
			return
		_redirect_count += 1
		_ensure_http()
		_http.timeout = DOWNLOAD_TIMEOUT_SEC if prev_stage == ReqStage.DOWNLOAD_PCK else MANIFEST_TIMEOUT_SEC
		_http.download_file = AppVersion.PATCH_TMP_PATH if prev_stage == ReqStage.DOWNLOAD_PCK else ""
		_stage = prev_stage
		var redir_err: Error = _http.request(loc, _pending_headers)
		if redir_err != OK:
			_stage = ReqStage.NONE
			_http.download_file = ""
			if prev_stage == ReqStage.DOWNLOAD_PCK:
				_remove_tmp()
			_set_state("error", "" if (_silent and prev_stage != ReqStage.DOWNLOAD_PCK) else "No se pudo seguir redirección")
		return

	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		if prev_stage == ReqStage.DOWNLOAD_PCK:
			_remove_tmp()
		_set_state("error", "" if (_silent and prev_stage != ReqStage.DOWNLOAD_PCK) else "Sin conexión / error (%d)" % response_code)
		return

	if prev_stage == ReqStage.RELEASES:
		var rel_parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
		var found: Dictionary = select_release_manifest_url(rel_parsed)
		if found.is_empty():
			_set_state("up_to_date", "" if _silent else "Actualizado · %s" % get_effective_version_label())
			return
		_pending_release_url = str(found["release_url"])
		_ensure_http()
		_http.timeout = MANIFEST_TIMEOUT_SEC
		_redirect_count = 0
		_stage = ReqStage.MANIFEST
		_pending_headers = PackedStringArray([REQ_USER_AGENT])
		var err: Error = _http.request(str(found["manifest_url"]), _pending_headers)
		if err != OK:
			_stage = ReqStage.NONE
			_set_state("error", "" if _silent else "Error leyendo manifiesto")
	elif prev_stage == ReqStage.MANIFEST:
		var m_parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
		if not (m_parsed is Dictionary):
			_set_state("error", "" if _silent else "Manifiesto corrupto")
			return
		var manifest: Dictionary = (m_parsed as Dictionary).duplicate()
		if str(manifest.get("release_url", "")) == "":
			manifest["release_url"] = _pending_release_url
		var ev: Dictionary = evaluate_manifest(manifest, get_effective_build(), AppVersion.BUILD_NUMBER, get_effective_version_label())
		var st: String = str(ev["status"])
		if st == "update_available":
			remote_version = str(ev["version"])
			remote_build = int(ev["build"])
			remote_pck_url = str(ev["pck_url"])
			remote_pck_sha256 = str(ev["pck_sha256"])
			remote_release_url = str(ev["release_url"])
			_set_state("update_available", str(ev["message"]), 0.0)
		elif st == "base_required":
			remote_version = str(ev["version"])
			remote_build = int(ev["build"])
			remote_release_url = str(ev["release_url"])
			_set_state("base_required", str(ev["message"]), 0.0)
		elif st == "up_to_date":
			_set_state("up_to_date", "" if _silent else str(ev["message"]), 0.0)
		else:
			_set_state("error", "" if _silent else str(ev["message"]), 0.0)
	elif prev_stage == ReqStage.DOWNLOAD_PCK:
		if not verify_file_sha256(AppVersion.PATCH_TMP_PATH, remote_pck_sha256):
			_remove_tmp()
			_set_state("error", "SHA-256 inválido (parche descartado)")
			return
		var state_out: Dictionary = {
			"build": remote_build,
			"version": remote_version,
			"sha256": remote_pck_sha256,
			"pck_path": AppVersion.PATCH_PCK_PATH,
			"boot_pending": false,
		}
		var state_tmp_path: String = AppVersion.STATE_PATH + ".tmp"
		var sf: FileAccess = FileAccess.open(state_tmp_path, FileAccess.WRITE)
		if sf == null:
			_remove_tmp()
			_set_state("error", "No se pudo escribir state.json")
			return
		sf.store_string(JSON.stringify(state_out, "\t"))
		sf.flush()
		var sf_err: Error = sf.get_error()
		sf.close()
		if sf_err != OK:
			_remove_tmp()
			if FileAccess.file_exists(state_tmp_path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(state_tmp_path))
			_set_state("error", "No se pudo escribir state.json")
			return

		var abs_tmp: String = ProjectSettings.globalize_path(AppVersion.PATCH_TMP_PATH)
		var abs_pck: String = ProjectSettings.globalize_path(AppVersion.PATCH_PCK_PATH)
		var abs_bak: String = abs_pck + ".bak"
		var abs_st_tmp: String = ProjectSettings.globalize_path(state_tmp_path)
		var abs_st: String = ProjectSettings.globalize_path(AppVersion.STATE_PATH)
		var had_old_pck: bool = FileAccess.file_exists(AppVersion.PATCH_PCK_PATH)
		if had_old_pck:
			if FileAccess.file_exists(AppVersion.PATCH_PCK_PATH + ".bak"):
				DirAccess.remove_absolute(abs_bak)
			if DirAccess.rename_absolute(abs_pck, abs_bak) != OK:
				_remove_tmp()
				if FileAccess.file_exists(state_tmp_path):
					DirAccess.remove_absolute(abs_st_tmp)
				_set_state("error", "No se pudo respaldar patch.pck")
				return
		if DirAccess.rename_absolute(abs_tmp, abs_pck) != OK:
			if had_old_pck and FileAccess.file_exists(AppVersion.PATCH_PCK_PATH + ".bak"):
				DirAccess.rename_absolute(abs_bak, abs_pck)
			_remove_tmp()
			if FileAccess.file_exists(state_tmp_path):
				DirAccess.remove_absolute(abs_st_tmp)
			_set_state("error", "No se pudo guardar patch.pck")
			return
		if DirAccess.rename_absolute(abs_st_tmp, abs_st) != OK:
			if had_old_pck and FileAccess.file_exists(AppVersion.PATCH_PCK_PATH + ".bak"):
				DirAccess.rename_absolute(abs_bak, abs_pck)
			else:
				DirAccess.remove_absolute(abs_pck)
			if FileAccess.file_exists(state_tmp_path):
				DirAccess.remove_absolute(abs_st_tmp)
			_set_state("error", "No se pudo actualizar state.json")
			return
		if FileAccess.file_exists(AppVersion.PATCH_PCK_PATH + ".bak"):
			DirAccess.remove_absolute(abs_bak)
		_set_state("ready_to_restart", "Listo · Reiniciar para v%s" % remote_version, 1.0)


func _remove_tmp() -> void:
	if FileAccess.file_exists(AppVersion.PATCH_TMP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(AppVersion.PATCH_TMP_PATH))


func shutdown() -> void:
	_stage = ReqStage.NONE
	if _http != null and is_instance_valid(_http):
		_http.cancel_request()
		if _http.request_completed.is_connected(_on_request_completed):
			_http.request_completed.disconnect(_on_request_completed)
		_http.download_file = ""
		_http.queue_free()
		_http = null


func _exit_tree() -> void:
	shutdown()
