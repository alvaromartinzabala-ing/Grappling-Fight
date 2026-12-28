class_name ProgressionManager
extends RefCounted

const DEFAULT_PATH: String = "user://records.json"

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
	{"id": "ivory", "label": "Marfil", "title": "Clásico Marfil", "req": ""},
	{"id": "charcoal", "label": "Carbón", "title": "Carbón Dojo", "req": "first_match"},
	{"id": "crimson", "label": "Carmesí", "title": "Carmesí Tradicional", "req": "clean_ippon|sub_master"},
	{"id": "gold_master", "label": "Dorado", "title": "Dorado Maestro", "req": "beat_black|streak_3"},
]

var total_wins: int = 0
var total_losses: int = 0
var wins_by_mode: Dictionary = {
	"judo": 0,
	"sub_only": 0,
	"grappling": 0,
	"wrestling": 0,
}
var ippons: int = 0
var submissions: int = 0
var pins: int = 0
var current_streak: int = 0
var best_streak: int = 0
var highest_ai_belt_beaten: int = -1
var unlocked_achievements: Array[String] = []
var selected_p1_cosmetic: String = "ivory"
var persistence_enabled: bool = true


func reset_records(save_now: bool = false, path: String = DEFAULT_PATH) -> void:
	total_wins = 0
	total_losses = 0
	wins_by_mode = {"judo": 0, "sub_only": 0, "grappling": 0, "wrestling": 0}
	ippons = 0
	submissions = 0
	pins = 0
	current_streak = 0
	best_streak = 0
	highest_ai_belt_beaten = -1
	unlocked_achievements.clear()
	selected_p1_cosmetic = "ivory"
	if save_now:
		save_records(path)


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
		return
	var parsed: Variant = json.data
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed as Dictionary
	total_wins = maxi(0, int(d.get("total_wins", 0)))
	total_losses = maxi(0, int(d.get("total_losses", 0)))
	var wbm: Variant = d.get("wins_by_mode", {})
	if wbm is Dictionary:
		for mode_k: String in ["judo", "sub_only", "grappling", "wrestling"]:
			wins_by_mode[mode_k] = maxi(0, int((wbm as Dictionary).get(mode_k, 0)))
	ippons = maxi(0, int(d.get("ippons", 0)))
	submissions = maxi(0, int(d.get("submissions", 0)))
	pins = maxi(0, int(d.get("pins", 0)))
	current_streak = maxi(0, int(d.get("current_streak", 0)))
	best_streak = maxi(current_streak, int(d.get("best_streak", 0)))
	highest_ai_belt_beaten = clampi(int(d.get("highest_ai_belt_beaten", -1)), -1, 3)

	var ua: Variant = d.get("unlocked_achievements", [])
	if ua is Array:
		var valid_ids: Array[String] = []
		for info: Dictionary in ACHIEVEMENTS:
			valid_ids.append(str(info["id"]))
		for item: Variant in (ua as Array):
			var aid: String = str(item)
			if aid in valid_ids and aid not in unlocked_achievements:
				unlocked_achievements.append(aid)

	var cos_id: String = str(d.get("selected_p1_cosmetic", "ivory"))
	if is_cosmetic_unlocked(cos_id):
		selected_p1_cosmetic = cos_id
	else:
		selected_p1_cosmetic = "ivory"


func save_records(path: String = DEFAULT_PATH) -> Error:
	if not persistence_enabled:
		return OK
	var data: Dictionary = {
		"total_wins": total_wins,
		"total_losses": total_losses,
		"wins_by_mode": wins_by_mode,
		"ippons": ippons,
		"submissions": submissions,
		"pins": pins,
		"current_streak": current_streak,
		"best_streak": best_streak,
		"highest_ai_belt_beaten": highest_ai_belt_beaten,
		"unlocked_achievements": unlocked_achievements,
		"selected_p1_cosmetic": selected_p1_cosmetic,
	}
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	return OK


func record_match(
	won: bool,
	is_draw: bool,
	ruleset: String,
	win_reason: String,
	vs_ai_match: bool,
	ai_belt: int,
	save_now: bool = true,
	path: String = DEFAULT_PATH
) -> Array[String]:
	var newly_unlocked: Array[String] = []
	if _unlock("first_match"):
		newly_unlocked.append("first_match")

	if not is_draw:
		if won:
			total_wins += 1
			current_streak += 1
			if current_streak > best_streak:
				best_streak = current_streak
			if ruleset in wins_by_mode:
				wins_by_mode[ruleset] = int(wins_by_mode[ruleset]) + 1
			var upper_reason: String = win_reason.to_upper()
			if upper_reason.begins_with("SUMISIÓN"):
				submissions += 1
				if _unlock("sub_master"):
					newly_unlocked.append("sub_master")
			elif upper_reason.begins_with("PIN"):
				pins += 1
				if _unlock("pin_king"):
					newly_unlocked.append("pin_king")
			elif ruleset == "judo":
				ippons += 1
				if _unlock("clean_ippon"):
					newly_unlocked.append("clean_ippon")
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


func select_cosmetic(cos_id: String) -> bool:
	if not is_cosmetic_unlocked(cos_id):
		return false
	selected_p1_cosmetic = cos_id
	return true


static func get_highest_belt_label(belt_idx: int) -> String:
	match belt_idx:
		0:
			return "Blanco"
		1:
			return "Azul"
		2:
			return "Violeta"
		3:
			return "Negro"
		_:
			return "—"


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
