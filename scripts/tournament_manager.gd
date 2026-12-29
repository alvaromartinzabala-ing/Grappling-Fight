class_name TournamentManager
extends RefCounted

const FIGHTER_POOL: Array[Dictionary] = [
	{"name": "K. Sato", "style_index": 0},
	{"name": "R. Silva", "style_index": 1},
	{"name": "M. Petrov", "style_index": 2},
	{"name": "D. Miller", "style_index": 3},
	{"name": "T. Takahashi", "style_index": 0},
	{"name": "L. Costa", "style_index": 1},
	{"name": "A. Volkov", "style_index": 2},
	{"name": "H. Mori", "style_index": 3},
	{"name": "E. Mendes", "style_index": 1},
	{"name": "J. Novak", "style_index": 2},
]

const FATIGUE_MIN: float = 0.72
const FATIGUE_MAX: float = 0.96

var state: String = "inactive"
var size: int = 8
var ruleset_mode: String = "judo"
var attire_mode: String = "gi"
var base_belt: int = 1
var current_round_idx: int = 0
var p1_stamina_carry: float = 1.0
var rounds: Array = []
var p1_history: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


static func get_archetype_label(arch: String) -> String:
	match arch:
		"thrower": return I18n.t("tour.arch_thrower")
		"wrestler": return I18n.t("tour.arch_wrestler")
		"ground": return I18n.t("tour.arch_ground")
		_: return I18n.t("tour.arch_balanced")


static func get_method_label(method: String) -> String:
	match method:
		"Ippon": return I18n.t("tour.method_ippon")
		"Waza-ari": return I18n.t("tour.method_waza")
		"Sumisión", "Submission": return I18n.t("tour.method_sub")
		"Pin": return I18n.t("tour.method_pin")
		"Tech Fall": return I18n.t("tour.method_tech")
		"Decisión", "Decision": return I18n.t("tour.method_decision")
		_: return I18n.t("tour.method_points")


static func get_legal_archetypes(p_ruleset: String) -> Array[String]:
	if p_ruleset == "judo":
		return ["thrower", "balanced"]
	if p_ruleset == "wrestling":
		return ["wrestler", "thrower", "balanced"]
	return ["thrower", "wrestler", "ground", "balanced"]


static func compute_fatigue_carry(remaining_stamina_ratio: float, impact_taken: float) -> float:
	var rem: float = clampf(remaining_stamina_ratio, 0.0, 1.0)
	var dmg_pen: float = clampf(impact_taken / 160.0, 0.0, 0.16)
	return clampf(0.84 + rem * 0.12 - dmg_pen, FATIGUE_MIN, FATIGUE_MAX)


func reset() -> void:
	state = "inactive"
	size = 8
	ruleset_mode = "judo"
	attire_mode = "gi"
	base_belt = 1
	current_round_idx = 0
	p1_stamina_carry = 1.0
	rounds.clear()
	p1_history.clear()


func start_tournament(p_size: int, p_ruleset: String, p_attire: String, p_base_belt: int, seed_val: int = 0) -> void:
	reset()
	size = 4 if p_size == 4 else 8
	ruleset_mode = p_ruleset if p_ruleset in ["judo", "sub_only", "grappling", "wrestling"] else "judo"
	attire_mode = "nogi" if (ruleset_mode == "wrestling" or p_attire == "nogi") else "gi"
	base_belt = clampi(p_base_belt, 0, 3)
	if seed_val != 0:
		_rng.seed = seed_val
	else:
		_rng.randomize()

	var legal_archs: Array[String] = get_legal_archetypes(ruleset_mode)
	var pool_copy: Array[Dictionary] = []
	for entry: Dictionary in FIGHTER_POOL:
		pool_copy.append(entry.duplicate())
	for i in range(pool_copy.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var tmp: Dictionary = pool_copy[i]
		pool_copy[i] = pool_copy[j]
		pool_copy[j] = tmp

	var fighters: Array[Dictionary] = []
	fighters.append({
		"id": 0,
		"name": "BLANCO (TÚ)",
		"archetype": "balanced",
		"belt_level": base_belt,
		"style_index": 0,
		"is_player": true,
		"stamina_carry": 1.0,
		"eliminated": false,
	})
	for k in range(1, size):
		var tpl: Dictionary = pool_copy[(k - 1) % pool_copy.size()]
		var arch: String = legal_archs[(k - 1 + _rng.randi_range(0, legal_archs.size() - 1)) % legal_archs.size()]
		var belt_k: int = base_belt
		if k == size - 1 and base_belt >= 2:
			belt_k = 3
		elif k >= size / 2:
			belt_k = mini(3, base_belt + 1)
		fighters.append({
			"id": k,
			"name": str(tpl["name"]),
			"archetype": arch,
			"belt_level": clampi(belt_k, 0, 3),
			"style_index": int(tpl["style_index"]),
			"is_player": false,
			"stamina_carry": 1.0,
			"eliminated": false,
		})

	var total_rounds: int = 2 if size == 4 else 3
	rounds.clear()
	var m_count: int = size / 2
	for r in range(total_rounds):
		var r_matches: Array[Dictionary] = []
		for mi in range(m_count):
			var fa: Dictionary = {}
			var fb: Dictionary = {}
			if r == 0:
				fa = fighters[mi * 2]
				fb = fighters[mi * 2 + 1]
			var is_p1: bool = (r == 0 and mi == 0)
			r_matches.append({
				"round_idx": r,
				"match_idx": mi,
				"a": fa,
				"b": fb,
				"winner_id": -1,
				"winner_name": "",
				"method": "",
				"played": false,
				"is_p1_match": is_p1,
			})
		rounds.append(r_matches)
		m_count /= 2

	current_round_idx = 0
	p1_stamina_carry = 1.0
	state = "bracket"


func get_round_title(r_idx: int = -1) -> String:
	var idx: int = current_round_idx if r_idx < 0 else r_idx
	if size == 4:
		return I18n.t("tour.sf") if idx == 0 else I18n.t("tour.final")
	if idx == 0:
		return I18n.t("tour.qf")
	if idx == 1:
		return I18n.t("tour.sf")
	return I18n.t("tour.final")


func get_round_short_label(r_idx: int = -1) -> String:
	var idx: int = current_round_idx if r_idx < 0 else r_idx
	if size == 4:
		return I18n.t("tour.sf_short") if idx == 0 else I18n.t("tour.final_short")
	if idx == 0:
		return I18n.t("tour.qf_short")
	if idx == 1:
		return I18n.t("tour.sf_short")
	return I18n.t("tour.final_short")


func get_current_p1_match() -> Dictionary:
	if current_round_idx < 0 or current_round_idx >= rounds.size():
		return {}
	var r_matches: Array = rounds[current_round_idx]
	for m: Dictionary in r_matches:
		var a: Dictionary = m["a"]
		var b: Dictionary = m["b"]
		if (not a.is_empty() and bool(a.get("is_player", false))) or (not b.is_empty() and bool(b.get("is_player", false))):
			return m
	return {}


func get_current_opponent() -> Dictionary:
	var m: Dictionary = get_current_p1_match()
	if m.is_empty():
		return {}
	var a: Dictionary = m["a"]
	var b: Dictionary = m["b"]
	if not a.is_empty() and bool(a.get("is_player", false)):
		return b
	return a


func get_current_opponent_belt() -> int:
	var opp: Dictionary = get_current_opponent()
	if opp.is_empty():
		return base_belt
	var is_final: bool = current_round_idx == rounds.size() - 1
	if is_final:
		return 3 if base_belt >= 2 else mini(3, base_belt + 1)
	if current_round_idx > 0:
		return clampi(maxi(int(opp.get("belt_level", base_belt)), mini(3, base_belt + 1)), 0, 3)
	return clampi(int(opp.get("belt_level", base_belt)), 0, 3)


func get_p1_history() -> Array[Dictionary]:
	return p1_history.duplicate(true)


func begin_current_p1_match() -> void:
	if state == "bracket":
		var opp: Dictionary = get_current_opponent()
		if not opp.is_empty():
			opp["belt_level"] = get_current_opponent_belt()
		state = "in_match"


func _pick_simulated_method(is_dominant: bool) -> String:
	if ruleset_mode == "judo":
		return "Ippon" if (is_dominant or _rng.randf() < 0.65) else "Puntos"
	if ruleset_mode == "sub_only":
		return "Sumisión"
	if ruleset_mode == "wrestling":
		if is_dominant and _rng.randf() < 0.45:
			return "Tech Fall"
		return "Pin" if _rng.randf() < 0.55 else "Puntos"
	var roll: float = _rng.randf()
	if roll < 0.48:
		return "Sumisión"
	if roll < 0.85:
		return "Puntos"
	return "Ippon"


func _simulate_ai_match(m: Dictionary) -> Dictionary:
	var fa: Dictionary = m["a"]
	var fb: Dictionary = m["b"]
	if fa.is_empty() or fb.is_empty():
		return {}
	var score_a: float = float(fa.get("belt_level", 1)) * 0.65 + float(fa.get("stamina_carry", 1.0)) * 0.85 + _rng.randf_range(0.0, 0.95)
	var score_b: float = float(fb.get("belt_level", 1)) * 0.65 + float(fb.get("stamina_carry", 1.0)) * 0.85 + _rng.randf_range(0.0, 0.95)
	var a_wins: bool = score_a >= score_b
	var winner: Dictionary = fa if a_wins else fb
	var loser: Dictionary = fb if a_wins else fa
	var diff: float = absf(score_a - score_b)
	loser["eliminated"] = true
	var rem_est: float = clampf(0.45 + diff * 0.35, 0.15, 0.95)
	var dmg_est: float = clampf(60.0 - diff * 30.0, 12.0, 68.0)
	winner["stamina_carry"] = compute_fatigue_carry(rem_est, dmg_est)
	m["winner_id"] = int(winner["id"])
	m["winner_name"] = str(winner["name"])
	m["method"] = _pick_simulated_method(diff >= 0.7)
	m["played"] = true
	return winner


func report_p1_result(p1_won: bool, method: String, remaining_stamina_ratio: float, impact_taken: float) -> void:
	if state != "in_match" and state != "bracket":
		return
	var r_matches: Array = rounds[current_round_idx]
	var round_title: String = get_round_title(current_round_idx)
	var new_carry: float = compute_fatigue_carry(remaining_stamina_ratio, impact_taken)
	if p1_won:
		p1_stamina_carry = new_carry

	var next_round_exists: bool = current_round_idx + 1 < rounds.size()
	var round_winners: Array[Dictionary] = []
	for m: Dictionary in r_matches:
		var a: Dictionary = m["a"]
		var b: Dictionary = m["b"]
		if bool(m.get("is_p1_match", false)):
			var p1_dict: Dictionary = a if bool(a.get("is_player", false)) else b
			var opp_dict: Dictionary = b if bool(a.get("is_player", false)) else a
			var winner: Dictionary = p1_dict if p1_won else opp_dict
			var loser: Dictionary = opp_dict if p1_won else p1_dict
			loser["eliminated"] = true
			if p1_won:
				p1_dict["stamina_carry"] = p1_stamina_carry
			else:
				opp_dict["stamina_carry"] = compute_fatigue_carry(0.65, 25.0)
			m["winner_id"] = int(winner["id"])
			m["winner_name"] = str(winner["name"])
			m["method"] = method if method != "" else "Puntos"
			m["played"] = true
			p1_history.append({
				"round": round_title,
				"opponent": str(opp_dict["name"]),
				"won": p1_won,
				"method": str(m["method"]),
			})
			round_winners.append(winner)
		else:
			if not bool(m.get("played", false)):
				var w_sim: Dictionary = _simulate_ai_match(m)
				round_winners.append(w_sim)
			else:
				round_winners.append(a if int(m["winner_id"]) == int(a.get("id", -2)) else b)

	if next_round_exists:
		var next_matches: Array = rounds[current_round_idx + 1]
		for ni in range(next_matches.size()):
			var nm: Dictionary = next_matches[ni]
			var wa: Dictionary = round_winners[ni * 2]
			var wb: Dictionary = round_winners[ni * 2 + 1]
			nm["a"] = wa
			nm["b"] = wb
			nm["is_p1_match"] = bool(wa.get("is_player", false)) or bool(wb.get("is_player", false))

	if not p1_won:
		state = "eliminated"
	elif not next_round_exists:
		state = "champion"
	else:
		current_round_idx += 1
		state = "bracket"
