class_name GroundJudge
extends RefCounted

signal position_changed(new_pos: String, top_id: int, bottom_id: int, pts: int, reason: String)
signal sweep_completed(new_top_id: int, new_bottom_id: int)
signal escape_completed(escaper_id: int)
signal frame_blocked(defender_id: int, attacker_id: int)
signal submission_started(attacker_id: int, defender_id: int, sub_id: String)
signal submission_completed(attacker_id: int, defender_id: int, sub_id: String)
signal submission_escaped(defender_id: int, attacker_id: int, sub_id: String)
signal pin_count_tick(count: int)
signal pin_completed(top_id: int, bottom_id: int)
signal stalling_mate()
signal guard_posture_shifted(state_label: String, top_id: int)
signal scissor_sweep_executed(sweeper_id: int)
signal submission_active_defense(defender_id: int, perfect_dir: bool)

const POS_STANDING: String = "standing"
const POS_SCRAMBLE: String = "scramble"
const POS_GUARD: String = "guard"
const POS_NORTH_SOUTH: String = "north_south"
const POS_MOUNT: String = "mount"
const POS_BACK_CONTROL: String = "back_control"

const SUB_RNC: String = "rear_naked_choke"
const SUB_COLLAR: String = "collar_choke"
const SUB_ARMBAR: String = "armbar"
const SUB_ARM_TRIANGLE: String = "arm_triangle"
const SUB_ANKLE_LOCK: String = "ankle_lock"
const SUB_GUILLOTINE: String = "guillotine"

const CONSOLIDATE_SEC: float = 0.60
const STAND_CONFIRM_SEC: float = 0.28
const STALLING_LIMIT: float = 12.0

const PIN_DURATION: float = 2.2
const PIN_TICK_1: float = 0.75
const PIN_TICK_2: float = 1.50

const SUB_START_PROGRESS: float = 0.28
const SUB_ENTRY_COST: float = 16.0
const SUB_SQUEEZE_DRAIN: float = 16.0
const SUB_ESCAPE_COST: float = 18.0
const SUB_ESCAPE_COOLDOWN: float = 0.65

const GUARD_POSTURE_INIT: float = 0.48
const GUARD_POSTURE_HIGH: float = 0.72
const GUARD_POSTURE_HIGH_EXIT: float = 0.64
const GUARD_POSTURE_SWEEP_MAX: float = 0.45
const GUARD_POSTURE_BROKEN: float = 0.30
const GUARD_POSTURE_BROKEN_EXIT: float = 0.38
const GUARD_POSTURE_UP_RATE: float = 0.52
const GUARD_POSTURE_UP_COST: float = 7.0
const GUARD_POSTURE_BREAK_MIN_STAM: float = 8.0
const GUARD_POSTURE_BREAK_COST: float = 7.0
const GUARD_POSTURE_BREAK_CD: float = 0.55
const GUARD_POSTURE_BREAK_DELTA_NOGI: float = 0.34
const GUARD_POSTURE_BREAK_DELTA_GI: float = 0.40
const SCISSOR_SWEEP_MIN_STAM: float = 18.0
const SCISSOR_SWEEP_COOLDOWN: float = 1.15

const SUB_DEF_WIN_MIN_PROG: float = 0.22
const SUB_DEF_WIN_CD_MIN: float = 1.35
const SUB_DEF_WIN_CD_MAX: float = 1.80
const SUB_DEF_WIN_DURATION: float = 0.34
const SUB_DEF_PERF_REDUCE: float = 0.18
const SUB_DEF_PART_REDUCE: float = 0.12
const SUB_DEF_STAMINA_GAIN: float = 8.0

const PTS_GUARD_PASS: int = 3
const PTS_MOUNT: int = 4
const PTS_BACK: int = 4
const PTS_SWEEP: int = 2

var ruleset_mode: String = "grappling"
var attire_mode: String = "gi"
var submissions_allowed: bool = true
var pin_enabled: bool = false

var current_pos: String = POS_STANDING
var raw_pos: String = POS_STANDING
var top_id: int = 0
var bottom_id: int = 0
var origin_x: float = 0.0
var dominance: float = 0.0

var candidate_pos: String = POS_STANDING
var candidate_top_id: int = 0
var candidate_timer: float = 0.0
var stand_timer: float = 0.0
var stalling_timer: float = 0.0
var active: bool = false
var _exchange_was_controlled: bool = false
var _highest_rank_scored: Dictionary = {1: 0, 2: 0}
var _takedown_scored_this_exchange: bool = false
var _last_controlled_bot_id: int = 0

var pin_timer: float = 0.0
var pin_active: bool = false
var _pin_ticks_sent: int = 0
var frame_flash: float = 0.0
var position_flash: float = 0.0
var sweep_flash: float = 0.0
var guard_posture: float = GUARD_POSTURE_INIT
var _guard_posture_band: String = "mid"
var _guard_posture_break_cd: float = 0.0
var _scissor_sweep_cd: float = 0.0
var _wrest_scissor_scored: Dictionary = {1: false, 2: false}

var sub_active: bool = false
var sub_id: String = ""
var sub_attacker_id: int = 1
var sub_defender_id: int = 2
var sub_progress: float = 0.0
var sub_sweet_pos: float = 0.0
var sub_attacker_cursor: float = 0.0
var sub_defender_cursor: float = 0.0
var sub_escape_flash: float = 0.0
var sub_def_window_timer: float = 0.0
var sub_def_window_dir: int = 0
var sub_def_window_cooldown: float = 0.0
var sub_active_def_flash: float = 0.0
var weight_vector_x: float = 0.0
var weight_magnitude: float = 0.0
var weight_origin: Vector2 = Vector2.ZERO
var _sub_sweet_phase: float = 0.0
var _sub_escape_cd: float = 0.0
var _sub_invalid_timer: float = 0.0
var _sub_inputs: Dictionary = {}
var _rng_sub_def: RandomNumberGenerator = RandomNumberGenerator.new()


static func get_position_label(pos_id: String) -> String:
	match pos_id:
		POS_SCRAMBLE: return "SCRAMBLE"
		POS_GUARD: return "GUARDIA"
		POS_NORTH_SOUTH: return "NORTE-SUR"
		POS_MOUNT: return "MONTADA"
		POS_BACK_CONTROL: return "ESPALDA"
		_: return "DE PIE"


static func get_position_rank(pos_id: String) -> int:
	match pos_id:
		POS_GUARD: return 1
		POS_NORTH_SOUTH: return 2
		POS_MOUNT: return 3
		POS_BACK_CONTROL: return 4
		_: return 0


static func get_submission_label(sid: String) -> String:
	match sid:
		SUB_RNC: return "MATALEÓN"
		SUB_COLLAR: return "SOLAPA"
		SUB_ARMBAR: return "ARMBAR"
		SUB_ARM_TRIANGLE: return "TRI. BRAZO"
		SUB_ANKLE_LOCK: return "TOBILLO"
		SUB_GUILLOTINE: return "GUILLOTINA"
		_: return "SUMISIÓN"


static func select_submission(pos_id: String, attire: String, from_bottom: bool = false, variant: int = 0) -> String:
	var is_gi: bool = attire == "gi"
	if from_bottom:
		if variant == 1 and (pos_id == POS_GUARD or pos_id == POS_SCRAMBLE):
			return SUB_ANKLE_LOCK
		if variant == 2 and pos_id == POS_GUARD and is_gi:
			return SUB_COLLAR
		if variant == 3 and pos_id == POS_GUARD:
			return SUB_ARMBAR
		return SUB_GUILLOTINE
	match pos_id:
		POS_BACK_CONTROL:
			return SUB_COLLAR if is_gi else SUB_RNC
		POS_MOUNT:
			if is_gi and variant == 2:
				return SUB_COLLAR
			return SUB_ARM_TRIANGLE if variant == 1 else SUB_ARMBAR
		POS_NORTH_SOUTH:
			if is_gi and variant == 2:
				return SUB_COLLAR
			return SUB_ARM_TRIANGLE if variant == 1 else SUB_ARMBAR
		POS_GUARD:
			if is_gi and variant == 0:
				return SUB_COLLAR
			return SUB_ANKLE_LOCK if variant == 1 else SUB_GUILLOTINE
		_:
			return SUB_ANKLE_LOCK if variant == 1 else SUB_GUILLOTINE


func _init() -> void:
	_rng_sub_def.randomize()
	_clear_sub_inputs()


func _clear_sub_inputs() -> void:
	_sub_inputs = {
		1: {"mx": 0.0, "py": 0.0, "squeeze": false, "esc": false, "def_just": false, "def_held": false},
		2: {"mx": 0.0, "py": 0.0, "squeeze": false, "esc": false, "def_just": false, "def_held": false},
	}


func _reset_sub_def_window() -> void:
	sub_def_window_timer = 0.0
	sub_def_window_dir = 0
	sub_def_window_cooldown = _rng_sub_def.randf_range(SUB_DEF_WIN_CD_MIN, SUB_DEF_WIN_CD_MAX)


func _clear_sub_def_window() -> void:
	sub_def_window_timer = 0.0
	sub_def_window_dir = 0
	sub_def_window_cooldown = 0.0


func _reset_guard_posture() -> void:
	guard_posture = GUARD_POSTURE_INIT
	_guard_posture_band = "mid"
	_guard_posture_break_cd = 0.0


func _update_guard_posture_band() -> void:
	if current_pos != POS_GUARD or top_id == 0:
		return
	if _guard_posture_band != "high" and guard_posture >= GUARD_POSTURE_HIGH:
		_guard_posture_band = "high"
		guard_posture_shifted.emit("high", top_id)
	elif _guard_posture_band == "high" and guard_posture < GUARD_POSTURE_HIGH_EXIT:
		_guard_posture_band = "mid"
	if _guard_posture_band != "broken" and guard_posture <= GUARD_POSTURE_BROKEN:
		_guard_posture_band = "broken"
		guard_posture_shifted.emit("broken", top_id)
	elif _guard_posture_band == "broken" and guard_posture > GUARD_POSTURE_BROKEN_EXIT:
		_guard_posture_band = "mid"


func reset() -> void:
	current_pos = POS_STANDING
	raw_pos = POS_STANDING
	top_id = 0
	bottom_id = 0
	origin_x = 0.0
	dominance = 0.0
	candidate_pos = POS_STANDING
	candidate_top_id = 0
	candidate_timer = 0.0
	stand_timer = 0.0
	stalling_timer = 0.0
	active = false
	_exchange_was_controlled = false
	_highest_rank_scored = {1: 0, 2: 0}
	_takedown_scored_this_exchange = false
	_last_controlled_bot_id = 0
	pin_timer = 0.0
	pin_active = false
	_pin_ticks_sent = 0
	frame_flash = 0.0
	position_flash = 0.0
	sweep_flash = 0.0
	_reset_guard_posture()
	_scissor_sweep_cd = 0.0
	_wrest_scissor_scored = {1: false, 2: false}
	sub_active = false
	sub_id = ""
	sub_progress = 0.0
	sub_sweet_pos = 0.0
	sub_attacker_cursor = 0.0
	sub_defender_cursor = 0.0
	sub_escape_flash = 0.0
	sub_active_def_flash = 0.0
	_clear_sub_def_window()
	weight_vector_x = 0.0
	weight_magnitude = 0.0
	weight_origin = Vector2.ZERO
	_sub_sweet_phase = 0.0
	_sub_escape_cd = 0.0
	_sub_invalid_timer = 0.0
	_clear_sub_inputs()


func configure(mode: String, attire: String) -> void:
	ruleset_mode = mode
	attire_mode = "nogi" if attire == "nogi" else "gi"
	submissions_allowed = mode != "wrestling" and mode != "judo"
	pin_enabled = mode == "wrestling"


func is_ground_active() -> bool:
	return active


func is_attacker_squeezing(pid: int) -> bool:
	if not sub_active or pid != sub_attacker_id or not _sub_inputs.has(pid):
		return false
	return bool((_sub_inputs[pid] as Dictionary).get("squeeze", false))


func cancel_submission(p1: Judoka, p2: Judoka) -> void:
	if not sub_active:
		return
	for j: Judoka in [p1, p2]:
		if j == null:
			continue
		j.sub_locked_as_attacker = false
		j.sub_locked_as_defender = false
		j.active_sub_id = ""
		j.sub_progress_vis = 0.0
		j._update_limb_z_indices()
	sub_active = false
	sub_id = ""
	sub_progress = 0.0
	_sub_invalid_timer = 0.0
	_clear_sub_def_window()
	_clear_sub_inputs()


func can_claim_wrestling_scissor_score(sweeper_id: int) -> bool:
	if bool(_wrest_scissor_scored.get(sweeper_id, false)):
		return false
	_wrest_scissor_scored[sweeper_id] = true
	return true


func try_break_guard_posture(pid: int, p1: Judoka, p2: Judoka) -> bool:
	if not active or current_pos != POS_GUARD or sub_active or pid != bottom_id:
		return false
	if _guard_posture_break_cd > 0.0:
		return false
	var bot_j: Judoka = p1 if pid == 1 else p2
	var top_j: Judoka = p2 if pid == 1 else p1
	if bot_j == null or top_j == null or bot_j.stamina < GUARD_POSTURE_BREAK_MIN_STAM:
		return false
	bot_j.stamina = maxf(0.0, bot_j.stamina - GUARD_POSTURE_BREAK_COST)
	_guard_posture_break_cd = GUARD_POSTURE_BREAK_CD
	var drop: float = GUARD_POSTURE_BREAK_DELTA_GI if attire_mode == "gi" else GUARD_POSTURE_BREAK_DELTA_NOGI
	guard_posture = clampf(guard_posture - drop, 0.0, 1.0)
	var bf: float = float(bot_j.facing)
	var pull_dv := Vector2(-bf * 75.0, 68.0)
	top_j.torso.apply_central_impulse(pull_dv * top_j.torso.mass)
	top_j.torso.apply_torque_impulse(-bf * 2200.0)
	_update_guard_posture_band()
	return true


func can_scissor_sweep(pid: int, p1: Judoka, p2: Judoka) -> bool:
	if not active or current_pos != POS_GUARD or sub_active or ruleset_mode == "judo":
		return false
	if pid != bottom_id or _scissor_sweep_cd > 0.0 or guard_posture > GUARD_POSTURE_SWEEP_MAX:
		return false
	var bot_j: Judoka = p1 if pid == 1 else p2
	var top_j: Judoka = p2 if pid == 1 else p1
	return bot_j != null and top_j != null and bot_j.stamina >= SCISSOR_SWEEP_MIN_STAM


func try_guard_scissor_sweep(sweeper_id: int, p1: Judoka, p2: Judoka) -> bool:
	if not can_scissor_sweep(sweeper_id, p1, p2):
		return false
	var bot_j: Judoka = p1 if sweeper_id == 1 else p2
	var top_j: Judoka = p2 if sweeper_id == 1 else p1
	bot_j.stamina = maxf(0.0, bot_j.stamina - SCISSOR_SWEEP_MIN_STAM)
	bot_j.upa_cooldown = SCISSOR_SWEEP_COOLDOWN
	bot_j.upa_flash = 0.44
	_scissor_sweep_cd = SCISSOR_SWEEP_COOLDOWN
	var prev_top_id: int = top_id
	var adv: float = 1.18 if guard_posture <= GUARD_POSTURE_BROKEN else 1.0
	var sweep_dir: float = signf(top_j.torso.global_position.x - bot_j.torso.global_position.x)
	if absf(sweep_dir) < 0.1:
		sweep_dir = float(bot_j.facing)
	top_j.release_grip(false)
	var top_upper_dv := Vector2(sweep_dir * 175.0 * adv, -165.0 * adv)
	var top_arm_dv := Vector2(sweep_dir * 135.0 * adv, -145.0 * adv)
	var top_leg_dv := Vector2(-sweep_dir * 175.0 * adv, -225.0 * adv)
	top_j.torso.apply_central_impulse(top_upper_dv * top_j.torso.mass)
	top_j.head.apply_central_impulse(top_upper_dv * top_j.head.mass)
	top_j.front_arm.apply_central_impulse(top_arm_dv * top_j.front_arm.mass)
	top_j.back_arm.apply_central_impulse(top_arm_dv * top_j.back_arm.mass)
	top_j.front_leg.apply_central_impulse(top_leg_dv * top_j.front_leg.mass)
	top_j.back_leg.apply_central_impulse(top_leg_dv * top_j.back_leg.mass)
	top_j.torso.apply_torque_impulse(sweep_dir * 15500.0 * adv)
	top_j.front_leg.apply_torque_impulse(-sweep_dir * 4500.0 * adv)
	top_j.back_leg.apply_torque_impulse(-sweep_dir * 4500.0 * adv)
	var bot_dv := Vector2(sweep_dir * 115.0 * adv, -225.0 * adv)
	for bp: RigidBody2D in bot_j._get_all_parts():
		bp.apply_central_impulse(bot_dv * bp.mass)
	bot_j.torso.apply_torque_impulse(sweep_dir * 8200.0 * adv)
	bot_j.front_leg.apply_torque_impulse(-sweep_dir * 3400.0)
	bot_j.back_leg.apply_torque_impulse(sweep_dir * 2800.0)

	top_id = sweeper_id
	bottom_id = prev_top_id
	_exchange_was_controlled = true
	_last_controlled_bot_id = prev_top_id
	candidate_pos = POS_STANDING
	candidate_top_id = 0
	candidate_timer = 0.0
	stalling_timer = 0.0
	sweep_flash = 0.56
	position_flash = 0.44
	_reset_guard_posture()
	scissor_sweep_executed.emit(sweeper_id)
	return true


func has_scored_takedown() -> bool:
	return _takedown_scored_this_exchange


func mark_takedown_scored(winner_id: int) -> void:
	if not active:
		active = true
		current_pos = POS_SCRAMBLE
		stalling_timer = 0.0
		_exchange_was_controlled = false
		_highest_rank_scored = {1: 0, 2: 0}
	_takedown_scored_this_exchange = true
	top_id = winner_id
	bottom_id = 2 if winner_id == 1 else 1
	_highest_rank_scored[winner_id] = maxi(int(_highest_rank_scored[winner_id]), 1)


func notify_frame_block(defender_id: int, attacker_id: int) -> void:
	frame_flash = 0.42
	frame_blocked.emit(defender_id, attacker_id)


func set_submission_input(pid: int, move_x: float, posture_y: float, squeeze_held: bool, escape_just: bool, defend_just: bool = false) -> void:
	if pid != 1 and pid != 2:
		return
	var entry: Dictionary = _sub_inputs[pid]
	entry["mx"] = clampf(move_x, -1.0, 1.0)
	entry["py"] = clampf(posture_y, -1.0, 1.0)
	entry["squeeze"] = squeeze_held
	entry["esc"] = bool(entry["esc"]) or escape_just
	var def_now: bool = posture_y > 0.35
	var prev_held: bool = bool(entry.get("def_held", false))
	entry["def_just"] = bool(entry.get("def_just", false)) or defend_just or (def_now and not prev_held)
	entry["def_held"] = def_now


func _preview_variant_for_attacker(attacker: Judoka) -> int:
	var variant: int = 0
	if current_pos == POS_MOUNT or current_pos == POS_NORTH_SOUTH:
		if attire_mode == "gi" and attacker.posture_input > 0.55:
			variant = 2
		elif attacker.move_input * float(attacker.facing) > 0.2:
			variant = 1
	elif current_pos == POS_GUARD or current_pos == POS_SCRAMBLE:
		if current_pos == POS_GUARD and attacker.judoka_id == bottom_id:
			if attire_mode == "gi" and attacker.posture_input > 0.55 and guard_posture <= GUARD_POSTURE_BROKEN:
				variant = 2
			elif attacker.move_input * float(attacker.facing) > 0.2:
				variant = 3
			elif attacker.move_input * float(attacker.facing) < -0.2:
				variant = 1
		elif attacker.move_input * float(attacker.facing) < -0.2:
			variant = 1
	return variant


func can_attempt_submission(pid: int, p1: Judoka, p2: Judoka) -> bool:
	if not submissions_allowed or sub_active or not active:
		return false
	if current_pos == POS_STANDING:
		return false
	var attacker: Judoka = p1 if pid == 1 else p2
	var defender: Judoka = p2 if pid == 1 else p1
	if attacker == null or defender == null or attacker.stamina < SUB_ENTRY_COST + 4.0:
		return false
	if attacker.torso.global_position.distance_to(defender.torso.global_position) > 108.0:
		return false
	var role_ok: bool = false
	if pid == top_id:
		role_ok = current_pos == POS_MOUNT or current_pos == POS_NORTH_SOUTH or current_pos == POS_BACK_CONTROL or current_pos == POS_GUARD or current_pos == POS_SCRAMBLE
	elif pid == bottom_id and (current_pos == POS_GUARD or current_pos == POS_SCRAMBLE):
		role_ok = true
	else:
		role_ok = current_pos == POS_SCRAMBLE
	if not role_ok:
		return false

	var candidate: String = select_submission(current_pos, attire_mode, pid == bottom_id, _preview_variant_for_attacker(attacker))
	if current_pos == POS_GUARD and pid == bottom_id and guard_posture >= GUARD_POSTURE_HIGH:
		if candidate == SUB_GUILLOTINE or candidate == SUB_ARMBAR:
			return false
	var broken_guard_bonus: bool = current_pos == POS_GUARD and pid == bottom_id and guard_posture <= GUARD_POSTURE_BROKEN
	var att_h: float = attacker.get_torso_height_above_mat()
	var att_back: float = attacker.get_back_mat_alignment()
	var att_chest: Vector2 = attacker.get_anatomical_anchor("chest")
	match candidate:
		SUB_ARMBAR:
			if pid == top_id and att_back >= 0.55 and defender.get_torso_height_above_mat() > att_h + 12.0:
				return false
		SUB_ARM_TRIANGLE, SUB_COLLAR:
			var neck_max: float = 108.0 if broken_guard_bonus else 96.0
			if att_back >= 0.45 or att_h > 78.0:
				return false
			if att_chest.distance_to(defender.get_anatomical_anchor("neck")) > neck_max and att_chest.distance_to(defender.get_anatomical_anchor("chest")) > neck_max:
				return false
		SUB_GUILLOTINE:
			var guil_max: float = 96.0 if broken_guard_bonus else 84.0
			if att_h > 74.0:
				return false
			if pid != top_id and defender.get_back_mat_alignment() >= 0.55:
				return false
			if defender.head.global_position.distance_to(att_chest) > guil_max:
				return false
		SUB_RNC:
			if att_back >= 0.55:
				return false
			if att_chest.distance_to(defender.torso.global_position) > 88.0:
				return false
	return true


func try_start_submission(attacker_id: int, p1: Judoka, p2: Judoka) -> bool:
	if not can_attempt_submission(attacker_id, p1, p2):
		return false
	var defender_id: int = 2 if attacker_id == 1 else 1
	var attacker: Judoka = p1 if attacker_id == 1 else p2
	var defender: Judoka = p2 if attacker_id == 1 else p1
	attacker.stamina = maxf(0.0, attacker.stamina - SUB_ENTRY_COST)
	sub_active = true
	var variant: int = _preview_variant_for_attacker(attacker)
	sub_id = select_submission(current_pos, attire_mode, attacker_id == bottom_id, variant)
	sub_attacker_id = attacker_id
	sub_defender_id = defender_id
	sub_progress = SUB_START_PROGRESS
	_sub_sweet_phase = 0.0
	sub_sweet_pos = 0.0
	sub_attacker_cursor = 0.0
	sub_defender_cursor = 0.45
	_sub_escape_cd = 0.0
	_sub_invalid_timer = 0.0
	stalling_timer = 0.0
	_reset_sub_def_window()
	_clear_sub_inputs()
	if not attacker.is_gripping:
		attacker.try_grab()
	attacker.sub_locked_as_attacker = true
	defender.sub_locked_as_defender = true
	attacker._sync_sub_collision_mask()
	defender._sync_sub_collision_mask()
	submission_started.emit(attacker_id, defender_id, sub_id)
	return true


func force_start_submission(attacker_id: int, p1: Judoka, p2: Judoka, pos_override: String = "", sub_override: String = "") -> void:
	if not submissions_allowed or p1 == null or p2 == null:
		return
	if pos_override != "":
		current_pos = pos_override
		active = true
		top_id = attacker_id
		bottom_id = 2 if attacker_id == 1 else 1
	var defender_id: int = 2 if attacker_id == 1 else 1
	if sub_override != "" and not (sub_override == SUB_COLLAR and attire_mode != "gi"):
		sub_id = sub_override
	else:
		sub_id = select_submission(current_pos, attire_mode, attacker_id == bottom_id)
	sub_active = true
	sub_attacker_id = attacker_id
	sub_defender_id = defender_id
	sub_progress = SUB_START_PROGRESS
	_sub_sweet_phase = 0.0
	sub_sweet_pos = 0.0
	sub_attacker_cursor = 0.0
	sub_defender_cursor = 0.45
	_sub_escape_cd = 0.0
	_sub_invalid_timer = 0.0
	stalling_timer = 0.0
	_reset_sub_def_window()
	_clear_sub_inputs()
	var att: Judoka = p1 if attacker_id == 1 else p2
	var def_j: Judoka = p2 if attacker_id == 1 else p1
	att.sub_locked_as_attacker = true
	def_j.sub_locked_as_defender = true
	att._sync_sub_collision_mask()
	def_j._sync_sub_collision_mask()
	submission_started.emit(attacker_id, defender_id, sub_id)


func classify_raw(p1: Judoka, p2: Judoka) -> Dictionary:
	var c1: Vector2 = p1.get_torso_center()
	var c2: Vector2 = p2.get_torso_center()
	var h1: float = p1.get_torso_height_above_mat()
	var h2: float = p2.get_torso_height_above_mat()
	var down1: bool = p1.is_physically_down()
	var down2: bool = p2.is_physically_down()
	var dist_x: float = absf(c1.x - c2.x)
	var dist: float = c1.distance_to(c2)

	if not down1 and not down2:
		return {"pos": POS_STANDING, "top": 0, "bot": 0, "dist_x": dist_x, "dist": dist}
	if dist > 148.0:
		return {"pos": POS_SCRAMBLE, "top": 0, "bot": 0, "dist_x": dist_x, "dist": dist}

	var b1: float = p1.get_back_mat_alignment()
	var b2: float = p2.get_back_mat_alignment()
	var t_id: int
	var b_id: int
	if absf(h1 - h2) >= 12.0:
		t_id = 1 if h1 > h2 else 2
	else:
		t_id = 1 if b1 < b2 else 2
	b_id = 2 if t_id == 1 else 1

	var top_j: Judoka = p1 if t_id == 1 else p2
	var bot_j: Judoka = p2 if t_id == 1 else p1
	var top_h: float = h1 if t_id == 1 else h2
	var bot_h: float = h2 if t_id == 1 else h1
	var bot_back: float = b2 if t_id == 1 else b1

	var pos_res: String = POS_SCRAMBLE
	if bot_back >= 0.45 or bot_h <= 46.0:
		var bot_head_dir: float = signf(bot_j.head.global_position.x - bot_j.torso.global_position.x)
		if absf(bot_head_dir) < 0.1:
			bot_head_dir = -float(bot_j.facing)
		var top_head_dir: float = signf(top_j.head.global_position.x - top_j.torso.global_position.x)
		if absf(top_head_dir) < 0.1:
			top_head_dir = float(top_j.facing)
		var top_dx_rel: float = (top_j.torso.global_position.x - bot_j.torso.global_position.x) * bot_head_dir
		var top_on_head_side: bool = top_dx_rel > 24.0
		var opposite_head_hip: bool = (top_head_dir * bot_head_dir) < -0.5
		if opposite_head_hip and top_dx_rel >= 12.0 and dist_x <= 92.0 and (top_h - bot_h) >= 4.0 and top_h <= 56.0:
			pos_res = POS_NORTH_SOUTH
		elif dist_x <= 58.0 and (top_h - bot_h) >= 14.0:
			pos_res = POS_MOUNT
		elif dist_x <= 120.0 and not top_on_head_side:
			pos_res = POS_GUARD
	elif not bot_j.is_facing_opponent(top_j) and dist <= 98.0 and (top_j.torso.global_position.x - bot_j.torso.global_position.x) * float(bot_j.facing) < 0.0:
		pos_res = POS_BACK_CONTROL
	return {"pos": pos_res, "top": t_id, "bot": b_id, "dist_x": dist_x, "dist": dist}


func step(delta: float, p1: Judoka, p2: Judoka) -> void:
	if p1 == null or p2 == null:
		return
	frame_flash = maxf(0.0, frame_flash - delta)
	position_flash = maxf(0.0, position_flash - delta)
	sweep_flash = maxf(0.0, sweep_flash - delta)
	sub_escape_flash = maxf(0.0, sub_escape_flash - delta)
	sub_active_def_flash = maxf(0.0, sub_active_def_flash - delta)
	_guard_posture_break_cd = maxf(0.0, _guard_posture_break_cd - delta)
	_scissor_sweep_cd = maxf(0.0, _scissor_sweep_cd - delta)

	origin_x = (p1.get_torso_center().x + p2.get_torso_center().x) * 0.5

	if sub_active:
		_step_submission(delta, p1, p2)
		_sync_fighter_ground_state(p1, p2, 0.0, 0.0)
		return

	if ruleset_mode == "judo":
		active = false
		current_pos = POS_STANDING
		top_id = 0
		bottom_id = 0
		weight_magnitude = 0.0
		weight_vector_x = 0.0
		_sync_fighter_ground_state(p1, p2, 999.0, 999.0)
		return

	var info: Dictionary = classify_raw(p1, p2)
	raw_pos = str(info["pos"])
	var r_top: int = int(info["top"])
	var dist_x: float = float(info["dist_x"])
	var dist: float = float(info["dist"])

	var h_diff: float = p1.get_torso_height_above_mat() - p2.get_torso_height_above_mat()
	var dom_target: float = clampf((h_diff / 48.0), -1.0, 1.0) if dist <= 135.0 else 0.0
	dominance = lerpf(dominance, dom_target, minf(1.0, delta * 5.0))

	if raw_pos == POS_STANDING:
		stand_timer += delta
		candidate_timer = 0.0
		pin_timer = maxf(0.0, pin_timer - 1.6 * delta)
		pin_active = false
		_pin_ticks_sent = 0
		if active and stand_timer >= STAND_CONFIRM_SEC:
			var was_ctrl: bool = _exchange_was_controlled
			var escaper: int = _last_controlled_bot_id
			current_pos = POS_STANDING
			top_id = 0
			bottom_id = 0
			active = false
			stalling_timer = 0.0
			_exchange_was_controlled = false
			_highest_rank_scored = {1: 0, 2: 0}
			_takedown_scored_this_exchange = false
			_last_controlled_bot_id = 0
			_wrest_scissor_scored = {1: false, 2: false}
			_reset_guard_posture()
			if was_ctrl and escaper != 0:
				escape_completed.emit(escaper)
	else:
		stand_timer = 0.0
		if not active:
			active = true
			current_pos = POS_SCRAMBLE
			stalling_timer = 0.0
			_takedown_scored_this_exchange = false
			_highest_rank_scored = {1: 0, 2: 0}
			_exchange_was_controlled = false
			_wrest_scissor_scored = {1: false, 2: false}
			_reset_guard_posture()

		if active and current_pos == POS_GUARD and top_id != 0:
			var top_pg: Judoka = p1 if top_id == 1 else p2
			if top_pg != null and top_pg.standup_input and top_pg.stamina > 0.5:
				guard_posture = clampf(guard_posture + GUARD_POSTURE_UP_RATE * delta, 0.0, 1.0)
				top_pg.stamina = maxf(0.0, top_pg.stamina - GUARD_POSTURE_UP_COST * delta)
				_update_guard_posture_band()

		if not (pin_enabled and pin_timer > 0.0):
			stalling_timer += delta

		if raw_pos != POS_SCRAMBLE and r_top != 0:
			if raw_pos == candidate_pos and r_top == candidate_top_id:
				var pass_mult: float = 1.18 if (current_pos == POS_GUARD and guard_posture >= GUARD_POSTURE_HIGH and r_top == top_id and (raw_pos == POS_MOUNT or raw_pos == POS_NORTH_SOUTH)) else 1.0
				candidate_timer += delta * pass_mult
			else:
				candidate_pos = raw_pos
				candidate_top_id = r_top
				candidate_timer = 0.0
			if candidate_timer >= CONSOLIDATE_SEC:
				_consolidate_position(candidate_pos, candidate_top_id)
		else:
			candidate_timer = maxf(0.0, candidate_timer - delta * 0.5)

	if pin_enabled and active:
		_step_physical_pin(delta, p1, p2, dist_x)

	if active and stalling_timer >= STALLING_LIMIT and not (pin_enabled and pin_timer > 0.4):
		stalling_timer = 0.0
		stalling_mate.emit()

	_sync_fighter_ground_state(p1, p2, dist, dist_x)


func _consolidate_position(new_pos: String, new_top: int) -> void:
	var new_bot: int = 2 if new_top == 1 else 1
	var prev_pos: String = current_pos
	var prev_top: int = top_id
	if new_pos == prev_pos and new_top == prev_top:
		return

	var is_sweep: bool = _exchange_was_controlled and prev_top != 0 and prev_top != new_top and get_position_rank(new_pos) >= 1
	top_id = new_top
	bottom_id = new_bot
	current_pos = new_pos
	if new_pos == POS_GUARD or prev_pos == POS_GUARD:
		_reset_guard_posture()
	_exchange_was_controlled = get_position_rank(new_pos) >= 1
	_last_controlled_bot_id = new_bot
	stalling_timer = 0.0
	position_flash = 0.44

	var new_rank: int = get_position_rank(new_pos)
	var prev_scored: int = int(_highest_rank_scored[new_top])
	var pts: int = 0
	var reason: String = get_position_label(new_pos)

	if is_sweep:
		sweep_flash = 0.50
		pts = PTS_SWEEP
		reason = "Barrido"
		_highest_rank_scored[new_top] = maxi(prev_scored, new_rank)
		sweep_completed.emit(new_top, new_bot)
	elif new_rank > prev_scored:
		_highest_rank_scored[new_top] = new_rank
		if new_pos == POS_MOUNT:
			if prev_pos == POS_GUARD and prev_top == new_top:
				pts = PTS_GUARD_PASS
				reason = "Pase de Guardia"
			else:
				pts = PTS_MOUNT
				reason = "Montada"
		elif new_pos == POS_NORTH_SOUTH:
			pts = PTS_GUARD_PASS
			reason = "Pase de Guardia"
		elif new_pos == POS_BACK_CONTROL:
			pts = PTS_BACK
			reason = "Toma de Espalda"
		elif new_pos == POS_GUARD:
			pts = 0
			reason = "Guardia"

	position_changed.emit(new_pos, new_top, new_bot, pts, reason)


func _step_physical_pin(delta: float, p1: Judoka, p2: Judoka, dist_x: float) -> void:
	var t_id: int = top_id if top_id != 0 else candidate_top_id
	if t_id == 0:
		pin_active = false
		pin_timer = maxf(0.0, pin_timer - 1.4 * delta)
		return
	var b_id: int = 2 if t_id == 1 else 1
	var top_j: Judoka = p1 if t_id == 1 else p2
	var bot_j: Judoka = p2 if t_id == 1 else p1
	var bot_back: float = bot_j.get_back_mat_alignment()
	var bot_h: float = bot_j.get_torso_height_above_mat()
	var top_h: float = top_j.get_torso_height_above_mat()

	var shoulders_flat: bool = bot_back >= 0.45 and bot_h <= 48.0
	var top_on_top: bool = dist_x <= 86.0 and top_h >= bot_h + 6.0 and top_h <= 88.0
	pin_active = shoulders_flat and top_on_top

	if pin_active:
		var rate: float = 1.0 + (0.20 if top_j.sprawling_active else 0.0) - (0.35 if bot_j.framing_active else 0.0)
		pin_timer += maxf(0.25, rate) * delta
	else:
		pin_timer = maxf(0.0, pin_timer - 1.4 * delta)

	if pin_timer < PIN_TICK_1:
		_pin_ticks_sent = 0
	elif pin_timer >= PIN_TICK_1 and _pin_ticks_sent < 1:
		_pin_ticks_sent = 1
		pin_count_tick.emit(1)
	elif pin_timer >= PIN_TICK_2 and _pin_ticks_sent < 2:
		_pin_ticks_sent = 2
		pin_count_tick.emit(2)
	if pin_timer >= PIN_DURATION:
		pin_timer = PIN_DURATION
		pin_active = false
		pin_completed.emit(t_id, b_id)


func _drive_limb_angle(limb: RigidBody2D, target_rot: float, kp: float, kd: float, max_trq: float) -> void:
	var err: float = wrapf(target_rot - limb.rotation, -PI, PI)
	limb.apply_torque(clampf(err * kp - limb.angular_velocity * kd, -max_trq, max_trq))


func _force_sub_escape(att_j: Judoka, def_j: Judoka) -> void:
	var esc_id: int = sub_defender_id
	var a_id: int = sub_attacker_id
	var sid_esc: String = sub_id
	sub_active = false
	sub_id = ""
	sub_progress = 0.0
	_sub_invalid_timer = 0.0
	_clear_sub_def_window()
	att_j.sub_locked_as_attacker = false
	def_j.sub_locked_as_defender = false
	att_j._update_limb_z_indices()
	def_j._update_limb_z_indices()
	_clear_sub_inputs()
	submission_escaped.emit(esc_id, a_id, sid_esc)


func _step_submission(delta: float, p1: Judoka, p2: Judoka) -> void:
	_sub_escape_cd = maxf(0.0, _sub_escape_cd - delta)
	var att_j: Judoka = p1 if sub_attacker_id == 1 else p2
	var def_j: Judoka = p2 if sub_attacker_id == 1 else p1
	var att_in: Dictionary = _sub_inputs[sub_attacker_id]
	var def_in: Dictionary = _sub_inputs[sub_defender_id]
	var att_mx: float = float(att_in["mx"])
	var def_mx: float = float(def_in["mx"])
	var att_squeeze: bool = bool(att_in["squeeze"])
	var def_posture: float = float(def_in["py"])
	var def_escape: bool = bool(def_in["esc"])
	var def_just: bool = bool(def_in.get("def_just", false))
	def_in["esc"] = false
	def_in["def_just"] = false
	att_in["esc"] = false
	att_in["def_just"] = false

	# Keep physical bodies pulled close during active submission
	var to_att: Vector2 = att_j.torso.global_position - def_j.torso.global_position
	var d: float = to_att.length()
	if d > 125.0:
		_force_sub_escape(att_j, def_j)
		return
	var pose_invalid: bool = false
	if sub_id == SUB_ARM_TRIANGLE or sub_id == SUB_COLLAR:
		pose_invalid = att_j.get_back_mat_alignment() > 0.65 and def_j.get_torso_height_above_mat() > att_j.get_torso_height_above_mat() + 14.0
	elif sub_id == SUB_GUILLOTINE:
		pose_invalid = def_j.head.global_position.distance_to(att_j.get_anatomical_anchor("chest")) > 92.0
	if pose_invalid:
		_sub_invalid_timer += delta
		if _sub_invalid_timer > 0.45:
			_force_sub_escape(att_j, def_j)
			return
	else:
		_sub_invalid_timer = 0.0

	if d > 36.0 and sub_id != SUB_GUILLOTINE and sub_id != SUB_ANKLE_LOCK and sub_id != SUB_ARMBAR:
		var dir: Vector2 = to_att / maxf(d, 0.001)
		def_j.torso.apply_central_force(dir * 1650.0)
		att_j.torso.apply_central_force(-dir * 820.0)

	var def_f: float = float(def_j.facing)
	var att_f: float = float(att_j.facing)
	if sub_id == SUB_ARMBAR:
		var def_flat_rot: float = PI * 0.5 if def_f < 0.0 else -PI * 0.5
		var d_err: float = wrapf(def_flat_rot - def_j.torso.rotation, -PI, PI)
		def_j.torso.apply_torque(clampf(d_err * 320000.0 - def_j.torso.angular_velocity * 64000.0, -440000.0, 440000.0))
		var def_fy: float = clampf((-20.0 - def_j.torso.global_position.y) * 350.0 - def_j.torso.linear_velocity.y * 115.0, -1900.0, 11800.0)
		def_j.torso.apply_central_force(Vector2(0.0, def_fy))
		def_j.front_leg.apply_central_force(Vector2(0.0, 3900.0))
		def_j.back_leg.apply_central_force(Vector2(0.0, 3900.0))
		var seat_x: float = def_j.torso.global_position.x - att_f * 54.0
		var seat_err: float = seat_x - att_j.torso.global_position.x
		var att_fy: float = clampf((-28.0 - att_j.torso.global_position.y) * 510.0 - att_j.torso.linear_velocity.y * 115.0, -1080.0, 19500.0)
		att_j.torso.apply_central_force(Vector2(clampf(seat_err * 270.0, -5600.0, 5600.0), att_fy))
		var att_lean: float = -att_f * 0.62
		var a_err: float = wrapf(att_lean - att_j.torso.rotation, -PI, PI)
		att_j.torso.apply_torque(clampf(a_err * 215000.0 - att_j.torso.angular_velocity * 43000.0, -320000.0, 320000.0))
		for al: RigidBody2D in [att_j.front_leg, att_j.back_leg]:
			_drive_limb_angle(al, -att_f * 1.45, 75000.0, 15500.0, 98000.0)
		var arm_dir: Vector2 = (att_j.get_anatomical_anchor("hip") - def_j.get_joint_target_pos(sub_id)).normalized()
		def_j._get_lead_arm().apply_central_force(arm_dir * (560.0 + sub_progress * 510.0))
	elif sub_id == SUB_ARM_TRIANGLE:
		# Defender flat on back on mat; attacker low chest-down/diagonal alongside with legs sprawled horizontally back
		var def_flat_at: float = PI * 0.5 if def_f < 0.0 else -PI * 0.5
		var d_err_at: float = wrapf(def_flat_at - def_j.torso.rotation, -PI, PI)
		def_j.torso.apply_torque(clampf(d_err_at * 320000.0 - def_j.torso.angular_velocity * 62000.0, -400000.0, 400000.0))
		var def_fy_at: float = clampf((-18.0 - def_j.torso.global_position.y) * 350.0 - def_j.torso.linear_velocity.y * 115.0, -1900.0, 11800.0)
		def_j.torso.apply_central_force(Vector2(-def_j.torso.linear_velocity.x * 220.0, def_fy_at))
		def_j.front_leg.apply_central_force(Vector2(0.0, 3600.0))
		def_j.back_leg.apply_central_force(Vector2(0.0, 3600.0))
		_drive_limb_angle(def_j.front_leg, -def_f * 1.32, 65000.0, 14000.0, 88000.0)
		_drive_limb_angle(def_j.back_leg, -def_f * 1.18, 65000.0, 14000.0, 88000.0)
		var def_head_dir: float = signf(def_j.head.global_position.x - def_j.torso.global_position.x)
		if absf(def_head_dir) < 0.1:
			def_head_dir = -def_f
		var top_x_at: float = def_j.torso.global_position.x + def_head_dir * 16.0
		var att_fx_at: float = clampf((top_x_at - att_j.torso.global_position.x) * 300.0 - att_j.torso.linear_velocity.x * 130.0, -7800.0, 7800.0)
		var att_fy_at: float = clampf((-36.0 - att_j.torso.global_position.y) * 380.0 - att_j.torso.linear_velocity.y * 120.0, -1400.0, 12000.0)
		att_j.torso.apply_central_force(Vector2(att_fx_at, att_fy_at))
		var att_lean_at: float = att_f * 1.24
		var a_err_at: float = wrapf(att_lean_at - att_j.torso.rotation, -PI, PI)
		att_j.torso.apply_torque(clampf(a_err_at * 210000.0 - att_j.torso.angular_velocity * 44000.0, -310000.0, 310000.0))
		for al_at: RigidBody2D in [att_j.front_leg, att_j.back_leg]:
			_drive_limb_angle(al_at, att_f * 1.50, 52000.0, 12000.0, 72000.0)
			al_at.apply_central_force(Vector2(-att_f * 320.0, 1100.0))
		var trap_dir: Vector2 = def_j.get_anatomical_anchor("neck") - def_j._get_lead_arm().global_position
		if trap_dir.length_squared() > 1.0:
			def_j._get_lead_arm().apply_central_force(trap_dir.normalized() * 260.0)
	elif sub_id == SUB_GUILLOTINE:
		# Closed-guard front guillotine: attacker hips low & reclined ~46°, defender belly-down with head tucked under attacker's chest/armpit
		var att_fy_g: float = clampf((-26.0 - att_j.torso.global_position.y) * 400.0 - att_j.torso.linear_velocity.y * 120.0, -1200.0, 14500.0)
		att_j.torso.apply_central_force(Vector2(-att_j.torso.linear_velocity.x * 200.0, att_fy_g))
		var att_lean_g: float = -att_f * 0.80
		var a_err_g: float = wrapf(att_lean_g - att_j.torso.rotation, -PI, PI)
		att_j.torso.apply_torque(clampf(a_err_g * 220000.0 - att_j.torso.angular_velocity * 46000.0, -320000.0, 320000.0))
		for al_g: RigidBody2D in [att_j.front_leg, att_j.back_leg]:
			_drive_limb_angle(al_g, -att_f * 1.15, 52000.0, 12000.0, 72000.0)
		var def_target_x_g: float = att_j.torso.global_position.x + att_f * 48.0
		var head_pocket: Vector2 = att_j.get_anatomical_anchor("chest") + Vector2(att_f * 6.0, -4.0)
		var head_err: Vector2 = head_pocket - def_j.head.global_position
		var def_fx_g: float = clampf((def_target_x_g - def_j.torso.global_position.x) * 280.0 + head_err.x * 95.0 - def_j.torso.linear_velocity.x * 125.0, -7200.0, 7200.0)
		var def_fy_g: float = clampf((-26.0 - def_j.torso.global_position.y) * 380.0 + head_err.y * 65.0 - def_j.torso.linear_velocity.y * 120.0, -1400.0, 13000.0)
		def_j.torso.apply_central_force(Vector2(def_fx_g, def_fy_g))
		var def_lean_g: float = def_f * 1.24
		var d_err_g: float = wrapf(def_lean_g - def_j.torso.rotation, -PI, PI)
		def_j.torso.apply_torque(clampf(d_err_g * 220000.0 - def_j.torso.angular_velocity * 46000.0, -320000.0, 320000.0))
		for dl_g: RigidBody2D in [def_j.front_leg, def_j.back_leg]:
			_drive_limb_angle(dl_g, -def_f * 0.65, 48000.0, 11500.0, 68000.0)
			dl_g.apply_central_force(Vector2(-def_f * 260.0, 950.0))
	elif sub_id == SUB_COLLAR:
		# GI cross-collar choke: defender flat on back, attacker low leaning forward over chest/collar
		var def_flat_c: float = PI * 0.5 if def_f < 0.0 else -PI * 0.5
		var d_err_c: float = wrapf(def_flat_c - def_j.torso.rotation, -PI, PI)
		def_j.torso.apply_torque(clampf(d_err_c * 310000.0 - def_j.torso.angular_velocity * 60000.0, -390000.0, 390000.0))
		var def_fy_c: float = clampf((-18.0 - def_j.torso.global_position.y) * 350.0 - def_j.torso.linear_velocity.y * 115.0, -1800.0, 11800.0)
		def_j.torso.apply_central_force(Vector2(-def_j.torso.linear_velocity.x * 220.0, def_fy_c))
		def_j.front_leg.apply_central_force(Vector2(0.0, 3200.0))
		def_j.back_leg.apply_central_force(Vector2(0.0, 3200.0))
		var head_dir_c: float = signf(def_j.head.global_position.x - def_j.torso.global_position.x)
		if absf(head_dir_c) < 0.1:
			head_dir_c = -def_f
		var top_x_c: float = def_j.torso.global_position.x - head_dir_c * 6.0
		var att_fx_c: float = clampf((top_x_c - att_j.torso.global_position.x) * 320.0 - att_j.torso.linear_velocity.x * 125.0, -7600.0, 7600.0)
		var att_fy_c: float = clampf((-46.0 - att_j.torso.global_position.y) * 440.0 - att_j.torso.linear_velocity.y * 120.0, -1500.0, 14500.0)
		att_j.torso.apply_central_force(Vector2(att_fx_c, att_fy_c))
		var att_lean_c: float = att_f * 0.92
		var a_err_c: float = wrapf(att_lean_c - att_j.torso.rotation, -PI, PI)
		att_j.torso.apply_torque(clampf(a_err_c * 230000.0 - att_j.torso.angular_velocity * 46000.0, -330000.0, 330000.0))
		for al_c: RigidBody2D in [att_j.front_leg, att_j.back_leg]:
			_drive_limb_angle(al_c, att_f * 1.18, 72000.0, 15000.0, 94000.0)
			al_c.apply_central_force(Vector2(0.0, 3200.0))
	elif sub_id == SUB_RNC:
		# Back-control rear naked choke: chest-to-back seated low on mat with legs extended forward horizontally
		var att_fy_r: float = clampf((-26.0 - att_j.torso.global_position.y) * 340.0 - att_j.torso.linear_velocity.y * 120.0, -1100.0, 11000.0)
		att_j.torso.apply_central_force(Vector2(-att_j.torso.linear_velocity.x * 220.0, att_fy_r))
		var att_lean_r: float = -att_f * 0.46
		var a_err_r: float = wrapf(att_lean_r - att_j.torso.rotation, -PI, PI)
		att_j.torso.apply_torque(clampf(a_err_r * 220000.0 - att_j.torso.angular_velocity * 44000.0, -320000.0, 320000.0))
		for al_r: RigidBody2D in [att_j.front_leg, att_j.back_leg]:
			_drive_limb_angle(al_r, -att_f * 1.52, 72000.0, 14500.0, 94000.0)
		var def_target_x_r: float = att_j.torso.global_position.x + att_f * 26.0
		var def_fx_r: float = clampf((def_target_x_r - def_j.torso.global_position.x) * 300.0 - def_j.torso.linear_velocity.x * 125.0, -7200.0, 7200.0)
		var def_fy_r: float = clampf((-26.0 - def_j.torso.global_position.y) * 340.0 - def_j.torso.linear_velocity.y * 120.0, -1100.0, 11000.0)
		def_j.torso.apply_central_force(Vector2(def_fx_r, def_fy_r))
		var def_lean_r: float = -att_f * 0.34
		var d_err_r: float = wrapf(def_lean_r - def_j.torso.rotation, -PI, PI)
		def_j.torso.apply_torque(clampf(d_err_r * 220000.0 - def_j.torso.angular_velocity * 44000.0, -320000.0, 320000.0))
		for dl_r: RigidBody2D in [def_j.front_leg, def_j.back_leg]:
			_drive_limb_angle(dl_r, -att_f * 1.46, 70000.0, 14000.0, 92000.0)
	elif sub_id == SUB_ANKLE_LOCK:
		var def_flat_ak: float = PI * 0.5 if def_f < 0.0 else -PI * 0.5
		var d_err_ak: float = wrapf(def_flat_ak - def_j.torso.rotation, -PI, PI)
		def_j.torso.apply_torque(clampf(d_err_ak * 295000.0 - def_j.torso.angular_velocity * 59000.0, -380000.0, 380000.0))
		var def_fy_ak: float = clampf((-22.0 - def_j.torso.global_position.y) * 350.0 - def_j.torso.linear_velocity.y * 115.0, -1600.0, 11800.0)
		def_j.torso.apply_central_force(Vector2(0.0, def_fy_ak))
		var seat_x_ak: float = def_j.torso.global_position.x - att_f * 80.0
		var att_fx_ak: float = clampf((seat_x_ak - att_j.torso.global_position.x) * 250.0, -5400.0, 5400.0)
		var att_fy_ak: float = clampf((-34.0 - att_j.torso.global_position.y) * 460.0 - att_j.torso.linear_velocity.y * 115.0, -1100.0, 16800.0)
		att_j.torso.apply_central_force(Vector2(att_fx_ak, att_fy_ak))
		var att_lean_ak: float = -att_f * 0.72
		var a_err_ak: float = wrapf(att_lean_ak - att_j.torso.rotation, -PI, PI)
		att_j.torso.apply_torque(clampf(a_err_ak * 215000.0 - att_j.torso.angular_velocity * 43000.0, -320000.0, 320000.0))
		_drive_limb_angle(def_j._get_lead_leg(), -def_f * 1.48, 80000.0, 15500.0, 104000.0)
		def_j._get_trail_leg().apply_central_force(Vector2(0.0, 2600.0))
		for al_ak: RigidBody2D in [att_j.front_leg, att_j.back_leg]:
			_drive_limb_angle(al_ak, -att_f * 1.38, 72000.0, 14500.0, 94000.0)
		var ank_dir: Vector2 = (att_j.torso.global_position - def_j.get_anatomical_anchor("ankle_front")).normalized()
		def_j._get_lead_leg().apply_central_force(ank_dir * (495.0 + sub_progress * 495.0))

	var is_collar: bool = sub_id == SUB_COLLAR and attire_mode == "gi"
	_sub_sweet_phase += delta * (1.42 if is_collar else 1.65)
	sub_sweet_pos = sin(_sub_sweet_phase) * 0.72
	sub_attacker_cursor = clampf(sub_attacker_cursor + att_mx * 1.95 * delta, -1.0, 1.0)
	sub_defender_cursor = clampf(sub_defender_cursor + def_mx * 1.95 * delta, -1.0, 1.0)

	var align: float = clampf(1.0 - absf(sub_attacker_cursor - sub_sweet_pos) / 0.55, 0.0, 1.0)
	var angle_break: float = clampf(absf(sub_defender_cursor - sub_sweet_pos) / 1.15, 0.0, 1.0)

	att_j.sub_squeeze_active = att_squeeze
	if att_squeeze and att_j.stamina > 2.0:
		var drain_mult: float = 0.85 if is_collar else 1.0
		att_j.stamina = maxf(0.0, att_j.stamina - SUB_SQUEEZE_DRAIN * drain_mult * delta)
		var stam_adv: float = clampf(1.0 + (att_j.stamina - def_j.stamina) / 100.0 * 0.25, 0.72, 1.32)
		sub_progress += ((0.16 + align * 0.54) * stam_adv + (0.06 if is_collar else 0.0)) * delta
	else:
		sub_progress -= (0.11 if is_collar else 0.16) * delta

	if def_posture > 0.35 and def_j.stamina > 4.0:
		def_j.stamina = maxf(0.0, def_j.stamina - 6.0 * delta)
		sub_progress -= (0.14 + angle_break * 0.24) * delta

	var active_def_hit: bool = false
	if sub_def_window_timer > 0.0:
		if def_just or def_escape:
			var perfect_dir: bool = def_mx * float(sub_def_window_dir) > 0.25
			var red_amt: float = SUB_DEF_PERF_REDUCE if perfect_dir else SUB_DEF_PART_REDUCE
			sub_progress = maxf(0.0, sub_progress - red_amt)
			def_j.stamina = minf(Judoka.MAX_STAMINA, def_j.stamina + SUB_DEF_STAMINA_GAIN)
			sub_active_def_flash = 0.48
			_reset_sub_def_window()
			active_def_hit = true
			def_escape = false
			submission_active_defense.emit(sub_defender_id, perfect_dir)
		else:
			sub_def_window_timer = maxf(0.0, sub_def_window_timer - delta)
			if sub_def_window_timer <= 0.0:
				_reset_sub_def_window()
	elif sub_progress >= SUB_DEF_WIN_MIN_PROG:
		sub_def_window_cooldown -= delta
		if sub_def_window_cooldown <= 0.0:
			sub_def_window_timer = SUB_DEF_WIN_DURATION
			sub_def_window_dir = 1 if _rng_sub_def.randf() < 0.5 else -1

	if not active_def_hit and def_escape and _sub_escape_cd <= 0.0 and def_j.stamina >= SUB_ESCAPE_COST:
		_sub_escape_cd = SUB_ESCAPE_COOLDOWN
		def_j.stamina = maxf(0.0, def_j.stamina - SUB_ESCAPE_COST)
		sub_progress -= 0.24 + angle_break * 0.14
		sub_escape_flash = 0.36
		var push_dir: Vector2 = (def_j.torso.global_position - att_j.torso.global_position).normalized()
		if push_dir.length_squared() < 0.01:
			push_dir = Vector2.UP
		def_j.torso.apply_central_impulse(push_dir * 180.0 + Vector2(0.0, -140.0))

	sub_progress = clampf(sub_progress, 0.0, 1.0)
	if sub_progress >= 1.0:
		var a_win: int = sub_attacker_id
		var d_lose: int = sub_defender_id
		var sid_win: String = sub_id
		sub_active = false
		_clear_sub_def_window()
		att_j.sub_locked_as_attacker = false
		def_j.sub_locked_as_defender = false
		att_j._update_limb_z_indices()
		def_j._update_limb_z_indices()
		_clear_sub_inputs()
		submission_completed.emit(a_win, d_lose, sid_win)
	elif sub_progress <= 0.0 or att_j.stamina <= 2.0:
		var a_fail: int = sub_attacker_id
		var d_esc: int = sub_defender_id
		var sid_esc: String = sub_id
		sub_active = false
		sub_id = ""
		sub_progress = 0.0
		_clear_sub_def_window()
		att_j.sub_locked_as_attacker = false
		def_j.sub_locked_as_defender = false
		att_j._update_limb_z_indices()
		def_j._update_limb_z_indices()
		_clear_sub_inputs()
		submission_escaped.emit(d_esc, a_fail, sid_esc)


func _sync_fighter_ground_state(p1: Judoka, p2: Judoka, dist: float, _dist_x: float) -> void:
	var lbl: String = get_position_label(current_pos)
	for j: Judoka in [p1, p2]:
		var opp: Judoka = p2 if j.judoka_id == 1 else p1
		var engage_ground: bool = active and ruleset_mode != "judo" and (dist <= 125.0 or sub_active or pin_active)
		j.in_ground_exchange = engage_ground
		j.ground_pos_label = lbl
		if not engage_ground:
			j.ground_role = ""
			j.top_pressure_on_me = 0.0
			j.guard_sweep_resist_mult = 1.0
			j.sub_locked_as_attacker = false
			j.sub_locked_as_defender = false
			j.sub_squeeze_active = false
			j.active_sub_id = ""
			j.sub_progress_vis = 0.0
			j._update_limb_z_indices()
			continue
		if top_id == j.judoka_id:
			j.ground_role = "top"
			j.top_pressure_on_me = 0.0
			j.guard_sweep_resist_mult = 1.0
		elif bottom_id == j.judoka_id:
			j.ground_role = "bottom"
			var close_f: float = clampf(1.0 - maxf(0.0, dist - 28.0) / 86.0, 0.0, 1.0)
			var sprawl_b: float = 0.28 if opp.sprawling_active else 0.0
			j.top_pressure_on_me = clampf(close_f * (0.72 + sprawl_b), 0.0, 1.0)
			j.guard_sweep_resist_mult = 0.75 if (current_pos == POS_GUARD and guard_posture >= GUARD_POSTURE_HIGH) else 1.0
		else:
			j.ground_role = "scramble"
			j.top_pressure_on_me = 0.0
			j.guard_sweep_resist_mult = 1.0
		if sub_active:
			j.sub_locked_as_attacker = j.judoka_id == sub_attacker_id
			j.sub_locked_as_defender = j.judoka_id == sub_defender_id
			j.active_sub_id = sub_id
			j.sub_progress_vis = sub_progress
			j.ground_sub_target_pos = opp.get_joint_target_pos(sub_id) if j.sub_locked_as_attacker else j.get_joint_target_pos(sub_id)
		else:
			j.sub_locked_as_attacker = false
			j.sub_locked_as_defender = false
			j.sub_squeeze_active = false
			j.active_sub_id = ""
			j.sub_progress_vis = 0.0
		j._update_limb_z_indices()

	# Stabilize 2D-native ground positions cleanly (Mount, Guard, Back Control)
	if active and top_id != 0 and not sub_active:
		var t_g: Judoka = p1 if top_id == 1 else p2
		var b_g: Judoka = p2 if top_id == 1 else p1
		if current_pos == POS_MOUNT:
			var b_flat: float = PI * 0.5 if float(b_g.facing) < 0.0 else -PI * 0.5
			var be: float = wrapf(b_flat - b_g.torso.rotation, -PI, PI)
			b_g.torso.apply_torque(clampf(be * 215000.0 - b_g.torso.angular_velocity * 38000.0, -310000.0, 310000.0))
			var b_fy: float = clampf((-20.0 - b_g.torso.global_position.y) * 295.0 - b_g.torso.linear_velocity.y * 95.0, -1350.0, 10200.0)
			b_g.torso.apply_central_force(Vector2(-b_g.torso.linear_velocity.x * 180.0, b_fy))
			var tf_mt: float = float(t_g.facing)
			var mount_x: float = b_g.torso.global_position.x - tf_mt * 4.0
			var t_fx: float = clampf((mount_x - t_g.torso.global_position.x) * 260.0 - t_g.torso.linear_velocity.x * 115.0, -5600.0, 5600.0)
			var t_fy: float = clampf((-48.0 - t_g.torso.global_position.y) * 340.0 - t_g.torso.linear_velocity.y * 105.0, -1100.0, 11500.0)
			t_g.torso.apply_central_force(Vector2(t_fx, t_fy))
			var t_goal: float = tf_mt * 0.55
			var te: float = wrapf(t_goal - t_g.torso.rotation, -PI, PI)
			t_g.torso.apply_torque(clampf(te * 185000.0 - t_g.torso.angular_velocity * 34000.0, -280000.0, 280000.0))
			for ml: RigidBody2D in [t_g.front_leg, t_g.back_leg]:
				_drive_limb_angle(ml, tf_mt * 0.25, 58000.0, 13000.0, 82000.0)
		elif current_pos == POS_GUARD:
			# Bottom fighter supine with legs up wrapping top's waist; top kneeling on hips/legs side (never over head)
			var bf_gd: float = float(b_g.facing)
			var tf_gd: float = -bf_gd
			t_g.facing = int(tf_gd)
			var b_flat_gd: float = -bf_gd * PI * 0.5
			var be_gd: float = wrapf(b_flat_gd - b_g.torso.rotation, -PI, PI)
			b_g.torso.apply_torque(clampf(be_gd * 225000.0 - b_g.torso.angular_velocity * 40000.0, -320000.0, 320000.0))
			var b_fy_gd: float = clampf((-20.0 - b_g.torso.global_position.y) * 310.0 - b_g.torso.linear_velocity.y * 100.0, -1350.0, 10800.0)
			if sweep_flash > 0.15 and b_g.get_back_mat_alignment() < 0.35:
				b_fy_gd = -6500.0
				b_g.front_leg.apply_central_force(Vector2(bf_gd * 1800.0, -4800.0))
				b_g.back_leg.apply_central_force(Vector2(bf_gd * 1800.0, -4800.0))
			b_g.torso.apply_central_force(Vector2(-b_g.torso.linear_velocity.x * 200.0, b_fy_gd))
			for bl_gd: RigidBody2D in [b_g.front_leg, b_g.back_leg]:
				var bl_goal_gd: float = -bf_gd * (PI * 0.5 + 0.48)
				_drive_limb_angle(bl_gd, bl_goal_gd, 64000.0, 13500.0, 88000.0)
			var gp: float = guard_posture
			var guard_x: float = b_g.torso.global_position.x + bf_gd * lerpf(46.0, 66.0, gp)
			var top_y_gd: float = lerpf(-38.0, -64.0, gp)
			var t_fx_gd: float = clampf((guard_x - t_g.torso.global_position.x) * 290.0 - t_g.torso.linear_velocity.x * 120.0, -6800.0, 6800.0)
			var t_fy_gd: float = clampf(-17000.0 + (top_y_gd - t_g.torso.global_position.y) * 420.0 - t_g.torso.linear_velocity.y * 140.0, -23000.0, 2000.0)
			t_g.torso.apply_central_force(Vector2(t_fx_gd, t_fy_gd))
			var t_goal_gd: float = tf_gd * lerpf(1.22, 0.44, gp)
			var te_gd: float = wrapf(t_goal_gd - t_g.torso.rotation, -PI, PI)
			t_g.torso.apply_torque(clampf(te_gd * 205000.0 - t_g.torso.angular_velocity * 38000.0, -295000.0, 295000.0))
			for tl_gd: RigidBody2D in [t_g.front_leg, t_g.back_leg]:
				_drive_limb_angle(tl_gd, tf_gd * 1.30, 64000.0, 13500.0, 88000.0)
		elif current_pos == POS_NORTH_SOUTH:
			# Opposite chest-to-chest Kami-shiho-gatame: top low on upper chest/head, legs sprawled back
			var bf_ns: float = float(b_g.facing)
			var bot_head_dir_ns: float = -bf_ns
			var tf_ns: float = bf_ns
			t_g.facing = int(tf_ns)
			var b_flat_ns: float = -bf_ns * PI * 0.5
			var be_ns: float = wrapf(b_flat_ns - b_g.torso.rotation, -PI, PI)
			b_g.torso.apply_torque(clampf(be_ns * 230000.0 - b_g.torso.angular_velocity * 42000.0, -325000.0, 325000.0))
			var b_fy_ns: float = clampf((-18.0 - b_g.torso.global_position.y) * 320.0 - b_g.torso.linear_velocity.y * 105.0, -1400.0, 11200.0)
			b_g.torso.apply_central_force(Vector2(-b_g.torso.linear_velocity.x * 200.0, b_fy_ns))
			for bl_ns: RigidBody2D in [b_g.front_leg, b_g.back_leg]:
				_drive_limb_angle(bl_ns, -bf_ns * 1.48, 62000.0, 13000.0, 86000.0)
			var ns_x: float = b_g.torso.global_position.x + bot_head_dir_ns * 48.0
			var t_fx_ns: float = clampf((ns_x - t_g.torso.global_position.x) * 310.0 - t_g.torso.linear_velocity.x * 125.0, -7200.0, 7200.0)
			var t_fy_ns: float = clampf(-17000.0 + (-35.0 - t_g.torso.global_position.y) * 420.0 - t_g.torso.linear_velocity.y * 140.0, -23000.0, 2000.0)
			t_g.torso.apply_central_force(Vector2(t_fx_ns, t_fy_ns))
			var t_goal_ns: float = tf_ns * 1.35
			var te_ns: float = wrapf(t_goal_ns - t_g.torso.rotation, -PI, PI)
			t_g.torso.apply_torque(clampf(te_ns * 215000.0 - t_g.torso.angular_velocity * 40000.0, -310000.0, 310000.0))
			for tl_ns: RigidBody2D in [t_g.front_leg, t_g.back_leg]:
				_drive_limb_angle(tl_ns, tf_ns * 1.44, 66000.0, 13800.0, 90000.0)
		elif current_pos == POS_BACK_CONTROL:
			# Both facing same direction, chest-to-back seated low on mat with low hooks around waist
			var tf_bc: float = float(t_g.facing)
			b_g.facing = int(tf_bc)
			var t_fy_bc: float = clampf((-34.0 - t_g.torso.global_position.y) * 340.0 - t_g.torso.linear_velocity.y * 115.0, -1100.0, 11000.0)
			t_g.torso.apply_central_force(Vector2(-t_g.torso.linear_velocity.x * 200.0, t_fy_bc))
			var te_bc: float = wrapf((-tf_bc * 0.42) - t_g.torso.rotation, -PI, PI)
			t_g.torso.apply_torque(clampf(te_bc * 220000.0 - t_g.torso.angular_velocity * 44000.0, -320000.0, 320000.0))
			for tl_bc: RigidBody2D in [t_g.front_leg, t_g.back_leg]:
				_drive_limb_angle(tl_bc, -tf_bc * 1.48, 70000.0, 14000.0, 92000.0)
			var bx_bc: float = t_g.torso.global_position.x + tf_bc * 26.0
			var b_fx_bc: float = clampf((bx_bc - b_g.torso.global_position.x) * 300.0 - b_g.torso.linear_velocity.x * 125.0, -7200.0, 7200.0)
			var b_fy_bc: float = clampf((-34.0 - b_g.torso.global_position.y) * 340.0 - b_g.torso.linear_velocity.y * 115.0, -1100.0, 11000.0)
			b_g.torso.apply_central_force(Vector2(b_fx_bc, b_fy_bc))
			var be_bc: float = wrapf((-tf_bc * 0.30) - b_g.torso.rotation, -PI, PI)
			b_g.torso.apply_torque(clampf(be_bc * 220000.0 - b_g.torso.angular_velocity * 44000.0, -320000.0, 320000.0))
			for bl_bc: RigidBody2D in [b_g.front_leg, b_g.back_leg]:
				_drive_limb_angle(bl_bc, -tf_bc * 1.42, 68000.0, 13800.0, 90000.0)

	# Real mat weight vector whenever a fighter holds top control (or active Pin)
	var has_ctrl_top: bool = active and top_id != 0 and (current_pos == POS_GUARD or current_pos == POS_NORTH_SOUTH or current_pos == POS_MOUNT or current_pos == POS_BACK_CONTROL or pin_active)
	if has_ctrl_top:
		var top_j: Judoka = p1 if top_id == 1 else p2
		var bot_j: Judoka = p2 if top_id == 1 else p1
		var dx_w: float = (top_j.get_torso_center().x - bot_j.get_torso_center().x) + top_j.move_input * 18.0 + top_j.torso.linear_velocity.x * 0.08
		weight_vector_x = clampf(dx_w / 46.0, -1.0, 1.0)
		var d_w: float = top_j.get_torso_center().distance_to(bot_j.get_torso_center())
		var raw_mag: float = clampf(1.0 - maxf(0.0, d_w - 20.0) / 105.0, 0.18, 1.0)
		weight_magnitude = clampf(raw_mag * (1.0 if top_j.sprawling_active or pin_active else 0.78), 0.18, 1.0)
		weight_origin = Vector2(bot_j.get_torso_center().x, 6.0)
	else:
		weight_vector_x = move_toward(weight_vector_x, 0.0, 0.12)
		weight_magnitude = 0.0
