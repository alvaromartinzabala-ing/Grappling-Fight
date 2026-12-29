class_name ProgressionManager
extends RefCounted

const DEFAULT_PATH: String = "user://records.json"
const MAX_RECENT_MATCHES: int = 5

const ACHIEVEMENTS: Array[Dictionary] = [
	{"id": "first_match", "title": "Primer Combate", "desc": "Completa tu primer combate oficial."},
	{"id": "clean_ippon", "title": "Ippon Limpio", "desc": "Gana un combate de Judo por Ippon."},
	{"id": "sub_master", "title": "Maestro de Sumisiones", "desc": "Logra una victoria por sumisión."},
	{"id": "pin_king", "title": "Rey del Pin", "desc": "Gana un combate de Wrestling por Pin."},
	{"id": "beat_blue", "title": "Cinturón Azul", "desc": "Vence a la IA Cinturón Azul o superior."},
	{"id": "beat_purple", "title": "Cinturón Violeta", "desc": "Vence a la IA Cinturón Violeta o superior."},
	{"id": "beat_black", "title": "Cinturón Negro", "desc": "Vence a la IA Cinturón Negro."},
	{"id": "streak_3", "title": "Racha de 3", "desc": "Encadena 3 victorias consecutivas."},
]

const COSMETICS: Array[Dictionary] = [
	{"id": "ivory", "label": "Marfil", "title": "Clásico Marfil", "req": "", "req_text": "Inicial"},
	{"id": "charcoal", "label": "Carbón", "title": "Carbón Dojo", "req": "first_match", "req_text": "Logro: Primer Combate"},
	{"id": "crimson", "label": "Carmesí", "title": "Carmesí Tradicional", "req": "clean_ippon|sub_master", "req_text": "Ippon Limpio o Sumisión"},
	{"id": "gold_master", "label": "Dorado", "title": "Dorado Maestro", "req": "beat_black|streak_3", "req_text": "Cinturón Negro o Racha 3"},
]

const BELT_IDS: Array[String] = ["white", "blue", "purple", "black"]
const BELT_NAMES: Array[String] = ["Blanco", "Azul", "Violeta", "Negro"]
const BELT_WIN_TARGETS: Array[int] = [0, 3, 8, 15]
const BELT_COLORS: Dictionary = {
	"white": Color("EDE6D6"),
	"blue": Color("2D6FD4"),
	"purple": Color("7E4EB8"),
	"black": Color("1F1D1A"),
}

const DOJO_THEMES: Array[Dictionary] = [
	{"id": "traditional", "label": "Tradicional", "title": "Dojo Tradicional", "req_text": "Inicial"},
	{"id": "tournament", "label": "Torneo", "title": "Torneo Oficial", "req_text": "1 combate o 1 victoria"},
	{"id": "night", "label": "Nocturno", "title": "Dojo Nocturno", "req_text": "Racha de 3 o 5 victorias"},
]

const MODE_IDS: Array[String] = ["judo", "sub_only", "grappling", "wrestling"]
const SUB_IDS: Array[String] = ["guillotine", "rear_naked_choke", "arm_triangle", "ankle_lock", "armbar", "collar_choke"]

var total_wins: int = 0
var total_losses: int = 0
var wins_by_mode: Dictionary = {"judo": 0, "sub_only": 0, "grappling": 0, "wrestling": 0}
var matches_by_mode: Dictionary = {"judo": 0, "sub_only": 0, "grappling": 0, "wrestling": 0}
var ippons: int = 0
var submissions: int = 0
var pins: int = 0
var tournaments_won: int = 0
var finishes: Dictionary = {"ippon": 0, "submission": 0, "pin": 0, "points": 0, "tech_fall": 0}
var subs_used: Dictionary = {
	"guillotine": 0,
	"rear_naked_choke": 0,
	"arm_triangle": 0,
	"ankle_lock": 0,
	"armbar": 0,
	"collar_choke": 0,
}
var total_match_seconds: float = 0.0
var total_matches_timed: int = 0
var recent_matches: Array[Dictionary] = []

var current_streak: int = 0
var best_streak: int = 0
var highest_ai_belt_beaten: int = -1
var unlocked_achievements: Array[String] = []
var selected_p1_cosmetic: String = "ivory"
var equipped_p1_belt: String = "auto"
var selected_dojo_theme: String = "traditional"
var wardrobe_seen_ids: Array[String] = []
var persistence_enabled: bool = true


func reset_records(save_now: bool = false, path: String = DEFAULT_PATH) -> void:
	total_wins = 0
	total_losses = 0
	wins_by_mode = {"judo": 0, "sub_only": 0, "grappling": 0, "wrestling": 0}
	matches_by_mode = {"judo": 0, "sub_only": 0, "grappling": 0, "wrestling": 0}
	ippons = 0
	submissions = 0
	pins = 0
	tournaments_won = 0
	finishes = {"ippon": 0, "submission": 0, "pin": 0, "points": 0, "tech_fall": 0}
	subs_used = {
		"guillotine": 0,
		"rear_naked_choke": 0,
		"arm_triangle": 0,
		"ankle_lock": 0,
		"armbar": 0,
		"collar_choke": 0,
	}
	total_match_seconds = 0.0
	total_matches_timed = 0
	recent_matches.clear()
	current_streak = 0
	best_streak = 0
	highest_ai_belt_beaten = -1
	unlocked_achievements.clear()
	selected_p1_cosmetic = "ivory"
	equipped_p1_belt = "auto"
	selected_dojo_theme = "traditional"
	wardrobe_seen_ids.clear()
	if save_now:
		save_records(path)


static func _safe_int(val: Variant, fallback: int = 0) -> int:
	if val is int:
		return val as int
	if val is float:
		var fv: float = val as float
		if is_nan(fv) or is_inf(fv):
			return fallback
		return int(fv)
	if val is String:
		var sv: String = (val as String).strip_edges()
		if sv.is_valid_int():
			return sv.to_int()
	return fallback


static func _safe_float(val: Variant, fallback: float = 0.0) -> float:
	if val is float or val is int:
		var fv: float = float(val)
		if is_nan(fv) or is_inf(fv):
			return fallback
		return fv
	if val is String:
		var sv: String = (val as String).strip_edges()
		if sv.is_valid_float():
			var pf: float = sv.to_float()
			if not is_nan(pf) and not is_inf(pf):
				return pf
	return fallback


static func _safe_str(val: Variant, fallback: String = "") -> String:
	return (val as String) if val is String else fallback


static func _backup_corrupt_file(path: String, raw: String) -> void:
	if raw == "":
		return
	var bak_path: String = path + ".bak"
	var bf: FileAccess = FileAccess.open(bak_path, FileAccess.WRITE)
	if bf != null:
		bf.store_string(raw)
		bf.flush()
		bf.close()


func load_records(path: String = DEFAULT_PATH) -> void:
	reset_records(false)
	if not FileAccess.file_exists(path):
		return
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var raw: String = f.get_as_text()
	f.close()
	if raw.strip_edges() == "":
		return
	var json := JSON.new()
	if json.parse(raw) != OK:
		_backup_corrupt_file(path, raw)
		return
	var parsed: Variant = json.data
	if not (parsed is Dictionary):
		_backup_corrupt_file(path, raw)
		return
	var d: Dictionary = parsed as Dictionary
	total_wins = maxi(0, _safe_int(d.get("total_wins", 0), 0))
	total_losses = maxi(0, _safe_int(d.get("total_losses", 0), 0))
	var wbm: Variant = d.get("wins_by_mode", {})
	if wbm is Dictionary:
		for mode_k: String in MODE_IDS:
			wins_by_mode[mode_k] = maxi(0, _safe_int((wbm as Dictionary).get(mode_k, 0), 0))

	# Migration-safe matches_by_mode
	var mbm: Variant = d.get("matches_by_mode", null)
	if mbm is Dictionary:
		for mode_k: String in MODE_IDS:
			matches_by_mode[mode_k] = maxi(int(wins_by_mode[mode_k]), _safe_int((mbm as Dictionary).get(mode_k, 0), 0))
	else:
		for mode_k: String in MODE_IDS:
			matches_by_mode[mode_k] = int(wins_by_mode[mode_k])

	ippons = maxi(0, _safe_int(d.get("ippons", 0), 0))
	submissions = maxi(0, _safe_int(d.get("submissions", 0), 0))
	pins = maxi(0, _safe_int(d.get("pins", 0), 0))
	tournaments_won = maxi(0, _safe_int(d.get("tournaments_won", 0), 0))

	# Migration-safe finishes
	var fin: Variant = d.get("finishes", null)
	if fin is Dictionary:
		for fk: String in ["ippon", "submission", "pin", "points", "tech_fall"]:
			finishes[fk] = maxi(0, _safe_int((fin as Dictionary).get(fk, 0), 0))
	else:
		finishes["ippon"] = ippons
		finishes["submission"] = submissions
		finishes["pin"] = pins

	var su: Variant = d.get("subs_used", null)
	if su is Dictionary:
		for sk: String in SUB_IDS:
			subs_used[sk] = maxi(0, _safe_int((su as Dictionary).get(sk, 0), 0))

	total_match_seconds = maxf(0.0, _safe_float(d.get("total_match_seconds", 0.0), 0.0))
	total_matches_timed = maxi(0, _safe_int(d.get("total_matches_timed", 0), 0))

	var rm: Variant = d.get("recent_matches", [])
	if rm is Array:
		for entry: Variant in (rm as Array):
			if entry is Dictionary and recent_matches.size() < MAX_RECENT_MATCHES:
				recent_matches.append((entry as Dictionary).duplicate())

	current_streak = maxi(0, _safe_int(d.get("current_streak", 0), 0))
	best_streak = maxi(current_streak, _safe_int(d.get("best_streak", 0), 0))
	highest_ai_belt_beaten = clampi(_safe_int(d.get("highest_ai_belt_beaten", -1), -1), -1, 3)

	var ua: Variant = d.get("unlocked_achievements", [])
	if ua is Array:
		var valid_ids: Array[String] = []
		for info: Dictionary in ACHIEVEMENTS:
			valid_ids.append(str(info["id"]))
		for item: Variant in (ua as Array):
			if item is String:
				var aid: String = item as String
				if aid in valid_ids and aid not in unlocked_achievements:
					unlocked_achievements.append(aid)

	var cos_id: String = _safe_str(d.get("selected_p1_cosmetic", "ivory"), "ivory")
	selected_p1_cosmetic = cos_id if is_cosmetic_unlocked(cos_id) else "ivory"

	var belt_id: String = _safe_str(d.get("equipped_p1_belt", "auto"), "auto")
	equipped_p1_belt = belt_id if (belt_id == "auto" or is_belt_unlocked(belt_id)) else "auto"

	var theme_id: String = _safe_str(d.get("selected_dojo_theme", "traditional"), "traditional")
	selected_dojo_theme = theme_id if is_dojo_theme_unlocked(theme_id) else "traditional"

	var ws: Variant = d.get("wardrobe_seen_ids", null)
	if ws is Array:
		wardrobe_seen_ids.clear()
		for item_w: Variant in (ws as Array):
			if item_w is String and (item_w as String) not in wardrobe_seen_ids:
				wardrobe_seen_ids.append(item_w as String)
	else:
		wardrobe_seen_ids = _get_unlocked_wardrobe_ids()


func save_records(path: String = DEFAULT_PATH) -> Error:
	if not persistence_enabled:
		return OK
	var data: Dictionary = {
		"total_wins": total_wins,
		"total_losses": total_losses,
		"wins_by_mode": wins_by_mode,
		"matches_by_mode": matches_by_mode,
		"ippons": ippons,
		"submissions": submissions,
		"pins": pins,
		"tournaments_won": tournaments_won,
		"finishes": finishes,
		"subs_used": subs_used,
		"total_match_seconds": total_match_seconds,
		"total_matches_timed": total_matches_timed,
		"recent_matches": recent_matches,
		"current_streak": current_streak,
		"best_streak": best_streak,
		"highest_ai_belt_beaten": highest_ai_belt_beaten,
		"unlocked_achievements": unlocked_achievements,
		"selected_p1_cosmetic": selected_p1_cosmetic,
		"equipped_p1_belt": equipped_p1_belt,
		"selected_dojo_theme": selected_dojo_theme,
		"wardrobe_seen_ids": wardrobe_seen_ids,
	}
	var tmp_path: String = path + ".tmp"
	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(data, "\t"))
	f.flush()
	var write_err: Error = f.get_error()
	f.close()
	var abs_tmp: String = ProjectSettings.globalize_path(tmp_path)
	if write_err != OK:
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(abs_tmp)
		return write_err
	var abs_path: String = ProjectSettings.globalize_path(path)
	var ren_err: Error = DirAccess.rename_absolute(abs_tmp, abs_path)
	if ren_err != OK and FileAccess.file_exists(tmp_path):
		DirAccess.remove_absolute(abs_tmp)
	return ren_err


func record_tournament_win(save_now: bool = true, path: String = DEFAULT_PATH) -> void:
	tournaments_won += 1
	if save_now and persistence_enabled:
		save_records(path)


func record_match(
	won: bool,
	is_draw: bool,
	ruleset: String,
	win_reason: String,
	vs_ai_match: bool,
	ai_belt: int,
	save_now: bool = true,
	path: String = DEFAULT_PATH,
	attire: String = "gi",
	duration_sec: float = 0.0,
	sub_id_used: String = ""
) -> Array[String]:
	var newly_unlocked: Array[String] = []
	if _unlock("first_match"):
		newly_unlocked.append("first_match")

	if ruleset in matches_by_mode:
		matches_by_mode[ruleset] = int(matches_by_mode[ruleset]) + 1

	var clean_dur: float = maxf(0.0, duration_sec)
	if clean_dur > 0.0:
		total_match_seconds += clean_dur
		total_matches_timed += 1

	var method_tag: String = "EMPATE"
	if not is_draw:
		var upper_reason: String = win_reason.to_upper()
		if won:
			total_wins += 1
			current_streak += 1
			if current_streak > best_streak:
				best_streak = current_streak
			if ruleset in wins_by_mode:
				wins_by_mode[ruleset] = int(wins_by_mode[ruleset]) + 1
			if upper_reason.begins_with("SUMISIÓN"):
				submissions += 1
				finishes["submission"] = int(finishes["submission"]) + 1
				method_tag = "Sumisión"
				if sub_id_used in subs_used:
					subs_used[sub_id_used] = int(subs_used[sub_id_used]) + 1
				if _unlock("sub_master"):
					newly_unlocked.append("sub_master")
			elif upper_reason.begins_with("PIN"):
				pins += 1
				finishes["pin"] = int(finishes["pin"]) + 1
				method_tag = "Pin"
				if _unlock("pin_king"):
					newly_unlocked.append("pin_king")
			elif upper_reason.begins_with("TECH FALL"):
				finishes["tech_fall"] = int(finishes["tech_fall"]) + 1
				method_tag = "Tech Fall"
			elif ruleset == "judo":
				if upper_reason.begins_with("WAZA-ARI"):
					finishes["points"] = int(finishes["points"]) + 1
					method_tag = "Waza-ari"
				else:
					ippons += 1
					finishes["ippon"] = int(finishes["ippon"]) + 1
					method_tag = "Ippon"
					if _unlock("clean_ippon"):
						newly_unlocked.append("clean_ippon")
			else:
				finishes["points"] = int(finishes["points"]) + 1
				method_tag = "Puntos"
			if vs_ai_match:
				var clamped_belt: int = clampi(ai_belt, 0, 3)
				if clamped_belt > highest_ai_belt_beaten:
					highest_ai_belt_beaten = clamped_belt
				if clamped_belt >= 1 and _unlock("beat_blue"):
					newly_unlocked.append("beat_blue")
				if clamped_belt >= 2 and _unlock("beat_purple"):
					newly_unlocked.append("beat_purple")
				if clamped_belt >= 3 and _unlock("beat_black"):
					newly_unlocked.append("beat_black")
			if best_streak >= 3 and _unlock("streak_3"):
				newly_unlocked.append("streak_3")
		else:
			total_losses += 1
			current_streak = 0
			if upper_reason.begins_with("SUMISIÓN"):
				method_tag = "Sumisión"
			elif upper_reason.begins_with("PIN"):
				method_tag = "Pin"
			elif upper_reason.begins_with("TECH FALL"):
				method_tag = "Tech Fall"
			elif ruleset == "judo":
				method_tag = "Waza-ari" if upper_reason.begins_with("WAZA-ARI") else "Ippon"
			else:
				method_tag = "Puntos"

	var rival_lbl: String = ("IA " + get_highest_belt_label(clampi(ai_belt, 0, 3))) if vs_ai_match else "2P Local"
	var entry: Dictionary = {
		"mode": ruleset,
		"attire": attire,
		"result": "EMPATE" if is_draw else ("VICTORIA" if won else "DERROTA"),
		"method": method_tag,
		"opponent": rival_lbl,
		"duration_sec": int(round(clean_dur)),
	}
	recent_matches.push_front(entry)
	while recent_matches.size() > MAX_RECENT_MATCHES:
		recent_matches.pop_back()

	if save_now:
		save_records(path)
	return newly_unlocked


func _unlock(ach_id: String) -> bool:
	if ach_id in unlocked_achievements:
		return false
	unlocked_achievements.append(ach_id)
	return true


func is_achievement_unlocked(ach_id: String) -> bool:
	return ach_id in unlocked_achievements


static func get_achievement_info(ach_id: String) -> Dictionary:
	for info: Dictionary in ACHIEVEMENTS:
		if str(info["id"]) == ach_id:
			return info
	return {}


static func get_achievement_title(ach_id: String) -> String:
	return I18n.t("ach.%s.title" % ach_id)


static func get_achievement_desc(ach_id: String) -> String:
	return I18n.t("ach.%s.desc" % ach_id)


static func get_cosmetic_label(cos_id: String) -> String:
	return I18n.t("cos.%s" % cos_id)


static func get_theme_label(theme_id: String) -> String:
	return I18n.t("theme.%s" % theme_id)


func is_cosmetic_unlocked(cos_id: String) -> bool:
	for info: Dictionary in COSMETICS:
		if str(info["id"]) != cos_id:
			continue
		var req: String = str(info["req"])
		if req == "":
			return true
		for option: String in req.split("|"):
			if option in unlocked_achievements:
				return true
		return false
	return false


static func get_cosmetic_req_label(cos_id: String) -> String:
	return I18n.t("cos.req.%s" % cos_id)


func select_cosmetic(cos_id: String) -> bool:
	if not is_cosmetic_unlocked(cos_id):
		return false
	selected_p1_cosmetic = cos_id
	return true


func get_highest_unlocked_belt_idx() -> int:
	if total_wins >= 15 or "beat_black" in unlocked_achievements:
		return 3
	if total_wins >= 8 or "beat_purple" in unlocked_achievements:
		return 2
	if total_wins >= 3 or "beat_blue" in unlocked_achievements:
		return 1
	return 0


func is_belt_unlocked(belt_id: String) -> bool:
	if belt_id == "auto":
		return true
	var idx: int = BELT_IDS.find(belt_id)
	if idx == -1:
		return false
	return idx <= get_highest_unlocked_belt_idx()


func equip_belt(belt_id: String) -> bool:
	if not is_belt_unlocked(belt_id):
		return false
	equipped_p1_belt = belt_id
	return true


func get_effective_p1_belt_idx() -> int:
	if equipped_p1_belt == "auto":
		return get_highest_unlocked_belt_idx()
	var idx: int = BELT_IDS.find(equipped_p1_belt)
	if idx == -1 or idx > get_highest_unlocked_belt_idx():
		return get_highest_unlocked_belt_idx()
	return idx


func get_effective_p1_belt_color() -> Color:
	var bid: String = BELT_IDS[clampi(get_effective_p1_belt_idx(), 0, 3)]
	return BELT_COLORS[bid] as Color


func get_next_belt_progress() -> Dictionary:
	var cur: int = get_highest_unlocked_belt_idx()
	if cur >= 3:
		return {"current_idx": 3, "next_idx": 3, "current_wins": total_wins, "target_wins": 15, "ratio": 1.0}
	var next_i: int = cur + 1
	var target_w: int = BELT_WIN_TARGETS[next_i]
	var prev_w: int = BELT_WIN_TARGETS[cur]
	var ratio: float = clampf(float(total_wins - prev_w) / maxf(1.0, float(target_w - prev_w)), 0.0, 1.0)
	return {"current_idx": cur, "next_idx": next_i, "current_wins": total_wins, "target_wins": target_w, "ratio": ratio}


func is_dojo_theme_unlocked(theme_id: String) -> bool:
	match theme_id:
		"traditional":
			return true
		"tournament":
			return ("first_match" in unlocked_achievements) or total_wins >= 1
		"night":
			return ("streak_3" in unlocked_achievements) or total_wins >= 5
		_:
			return false


static func get_theme_req_label(theme_id: String) -> String:
	return I18n.t("theme.req.%s" % theme_id)


func select_dojo_theme(theme_id: String) -> bool:
	if not is_dojo_theme_unlocked(theme_id):
		return false
	selected_dojo_theme = theme_id
	return true


func _get_unlocked_wardrobe_ids() -> Array[String]:
	var out: Array[String] = []
	for cinfo: Dictionary in COSMETICS:
		var cid: String = str(cinfo["id"])
		if cid != "ivory" and is_cosmetic_unlocked(cid):
			out.append("cos:" + cid)
	for tinfo: Dictionary in DOJO_THEMES:
		var tid: String = str(tinfo["id"])
		if tid != "traditional" and is_dojo_theme_unlocked(tid):
			out.append("theme:" + tid)
	return out


func has_unseen_wardrobe_unlocks() -> bool:
	for wid: String in _get_unlocked_wardrobe_ids():
		if wid not in wardrobe_seen_ids:
			return true
	return false


func mark_wardrobe_seen(save_now: bool = true, path: String = DEFAULT_PATH) -> void:
	wardrobe_seen_ids = _get_unlocked_wardrobe_ids()
	if save_now and persistence_enabled:
		save_records(path)


func get_next_unlock_progress() -> Dictionary:
	var bprog: Dictionary = get_next_belt_progress()
	var cur_i: int = int(bprog["current_idx"])
	var nxt_i: int = int(bprog["next_idx"])
	if cur_i < 3:
		var r_b: float = clampf(float(bprog["ratio"]), 0.0, 1.0)
		return {
			"kind": "belt",
			"label": I18n.t("belt.full.%d" % nxt_i),
			"current": int(bprog["current_wins"]),
			"target": int(bprog["target_wins"]),
			"ratio": r_b,
			"pct": int(round(r_b * 100.0)),
		}
	for ainfo: Dictionary in ACHIEVEMENTS:
		var aid: String = str(ainfo["id"])
		if not is_achievement_unlocked(aid):
			var cur_a: int = mini(3, best_streak) if aid == "streak_3" else 0
			var tgt_a: int = 3 if aid == "streak_3" else 1
			var r_a: float = clampf(float(cur_a) / float(tgt_a), 0.0, 1.0)
			return {
				"kind": "achievement",
				"label": get_achievement_title(aid),
				"current": cur_a,
				"target": tgt_a,
				"ratio": r_a,
				"pct": int(round(r_a * 100.0)),
			}
	return {
		"kind": "max",
		"label": I18n.t("title.next_max"),
		"current": 1,
		"target": 1,
		"ratio": 1.0,
		"pct": 100,
	}


func get_mode_win_rate(mode_id: String) -> float:
	var played: int = int(matches_by_mode.get(mode_id, 0))
	if played <= 0:
		return 0.0
	return float(wins_by_mode.get(mode_id, 0)) / float(played) * 100.0


func get_favorite_finish_label() -> String:
	var names: Dictionary = {
		"ippon": I18n.t("tour.method_ippon"),
		"submission": I18n.t("tour.method_sub"),
		"pin": I18n.t("tour.method_pin"),
		"points": I18n.t("tour.method_points"),
		"tech_fall": I18n.t("tour.method_tech"),
	}
	var best_k: String = ""
	var best_v: int = 0
	for k: String in names.keys():
		var v: int = int(finishes.get(k, 0))
		if v > best_v:
			best_v = v
			best_k = k
	return str(names[best_k]) if best_k != "" else I18n.t("common.none_dash")


func get_top_submission_label() -> String:
	var best_k: String = ""
	var best_v: int = 0
	for k: String in SUB_IDS:
		var v: int = int(subs_used.get(k, 0))
		if v > best_v:
			best_v = v
			best_k = k
	return I18n.t("sub.short.%s" % best_k) if best_k != "" else I18n.t("common.none_dash")


func get_avg_duration_sec() -> float:
	if total_matches_timed <= 0:
		return 0.0
	return total_match_seconds / float(total_matches_timed)


static func get_highest_belt_label(belt_idx: int) -> String:
	if belt_idx >= 0 and belt_idx <= 3:
		return I18n.t("belt.%d" % belt_idx)
	return I18n.t("common.none_dash")


static func get_cosmetic_palette(cos_id: String, attire_mode: String, wrestling_singlet: bool) -> Dictionary:
	match cos_id:
		"charcoal":
			if attire_mode == "nogi" and wrestling_singlet:
				return {
					"gi_main": Color("32353d"),
					"gi_shade": Color("1f2228"),
					"gi_lapel": Color("d9a94e"),
					"gi_outline": Color("101114"),
					"accent_col": Color("b83227"),
					"shorts_col": Color("24272e"),
				}
			if attire_mode == "nogi":
				return {
					"gi_main": Color("2f333a"),
					"gi_shade": Color("1d2026"),
					"gi_lapel": Color("d9a94e"),
					"gi_outline": Color("0f1114"),
					"accent_col": Color("d9a94e"),
					"shorts_col": Color("1d2026"),
				}
			return {
				"gi_main": Color("3a3836"),
				"gi_shade": Color("252321"),
				"gi_lapel": Color("c9a45a"),
				"gi_outline": Color("141312"),
				"accent_col": Color("252321"),
				"shorts_col": Color("3a3836"),
			}
		"crimson":
			if attire_mode == "nogi" and wrestling_singlet:
				return {
					"gi_main": Color("9b2922"),
					"gi_shade": Color("6c1914"),
					"gi_lapel": Color("f0c86b"),
					"gi_outline": Color("2e0b09"),
					"accent_col": Color("6c1914"),
					"shorts_col": Color("2c1716"),
				}
			if attire_mode == "nogi":
				return {
					"gi_main": Color("8e2923"),
					"gi_shade": Color("5f1915"),
					"gi_lapel": Color("e2bf77"),
					"gi_outline": Color("290c0a"),
					"accent_col": Color("e2bf77"),
					"shorts_col": Color("2b1817"),
				}
			return {
				"gi_main": Color("a6342a"),
				"gi_shade": Color("77211a"),
				"gi_lapel": Color("e4c98a"),
				"gi_outline": Color("36100d"),
				"accent_col": Color("77211a"),
				"shorts_col": Color("a6342a"),
			}
		"gold_master":
			if attire_mode == "nogi" and wrestling_singlet:
				return {
					"gi_main": Color("cfa146"),
					"gi_shade": Color("997227"),
					"gi_lapel": Color("f5ecd4"),
					"gi_outline": Color("3d2d10"),
					"accent_col": Color("85261e"),
					"shorts_col": Color("2a2115"),
				}
			if attire_mode == "nogi":
				return {
					"gi_main": Color("c79a40"),
					"gi_shade": Color("916d26"),
					"gi_lapel": Color("f2e8d0"),
					"gi_outline": Color("3b2a0e"),
					"accent_col": Color("f2e8d0"),
					"shorts_col": Color("282117"),
				}
			return {
				"gi_main": Color("dfb863"),
				"gi_shade": Color("b08a3a"),
				"gi_lapel": Color("f5edd8"),
				"gi_outline": Color("4a3817"),
				"accent_col": Color("b08a3a"),
				"shorts_col": Color("dfb863"),
			}
		_:
			if attire_mode == "nogi" and wrestling_singlet:
				return {
					"gi_main": Color("f4f1ea"),
					"gi_shade": Color("d4cec1"),
					"gi_lapel": Color("c93b2e"),
					"gi_outline": Color("3a1916"),
					"accent_col": Color("b83227"),
					"shorts_col": Color("b83227"),
				}
			if attire_mode == "nogi":
				return {
					"gi_main": Color("f0eee8"),
					"gi_shade": Color("343942"),
					"gi_lapel": Color("5c636e"),
					"gi_outline": Color("1f2329"),
					"accent_col": Color("2b3038"),
					"shorts_col": Color("22262e"),
				}
			return {
				"gi_main": Color("f6f2e8"),
				"gi_shade": Color("d8d0bd"),
				"gi_lapel": Color("b9ae97"),
				"gi_outline": Color("463d33"),
				"accent_col": Color("d8d0bd"),
				"shorts_col": Color("f6f2e8"),
			}
