class_name AiSparring
extends RefCounted

var difficulty: int = 1
var practice_mode: String = ""

var _think_min: float = 0.32
var _think_max: float = 0.55
var _kuzushi_throw_thresh: float = 0.35
var _bogyo_chance: float = 0.65
var _kaeshi_chance: float = 0.22
var _attack_cd_min: float = 1.10
var _attack_cd_max: float = 1.75
var _grip_break_kuz: float = 0.52
var _def_posture_kuz: float = 0.28
var _sprawl_chance: float = 0.62
var _punish_low_stamina: bool = false

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _think_timer: float = 0.0
var _phase_timer: float = 0.0
var _tactic: String = "pull"
var _attack_cooldown: float = 0.9
var _react_rolled: bool = false
var _react_action: String = "none"
var _ground_cd: float = 0.4
var _ground_frame_rolled: bool = false
var _ground_framing: bool = false


func _init() -> void:
	_rng.randomize()
	set_difficulty(1)


func set_difficulty(level: int) -> void:
	difficulty = clampi(level, 0, 2)
	if difficulty == 0:
		_think_min = 0.65
		_think_max = 1.05
		_kuzushi_throw_thresh = 0.48
		_bogyo_chance = 0.35
		_kaeshi_chance = 0.06
		_attack_cd_min = 1.65
		_attack_cd_max = 2.45
		_grip_break_kuz = 0.65
		_def_posture_kuz = 0.42
		_sprawl_chance = 0.30
		_punish_low_stamina = false
	elif difficulty == 1:
		_think_min = 0.32
		_think_max = 0.55
		_kuzushi_throw_thresh = 0.35
		_bogyo_chance = 0.65
		_kaeshi_chance = 0.22
		_attack_cd_min = 1.10
		_attack_cd_max = 1.75
		_grip_break_kuz = 0.52
		_def_posture_kuz = 0.28
		_sprawl_chance = 0.62
		_punish_low_stamina = false
	else:
		_think_min = 0.16
		_think_max = 0.30
		_kuzushi_throw_thresh = 0.32
		_bogyo_chance = 0.82
		_kaeshi_chance = 0.38
		_attack_cd_min = 0.68
		_attack_cd_max = 1.12
		_grip_break_kuz = 0.40
		_def_posture_kuz = 0.24
		_sprawl_chance = 0.84
		_punish_low_stamina = true


func get_kuzushi_threshold() -> float:
	return _kuzushi_throw_thresh


func get_bogyo_chance() -> float:
	return _bogyo_chance


func get_kaeshi_chance() -> float:
	return _kaeshi_chance


func get_sprawl_chance() -> float:
	return _sprawl_chance


func reset() -> void:
	_think_timer = _think_min * 0.8
	_phase_timer = 0.95 if difficulty < 2 else 0.65
	_tactic = "pull"
	_attack_cooldown = _attack_cd_min * 0.85
	_react_rolled = false
	_react_action = "none"
	_ground_cd = 0.35
	_ground_frame_rolled = false
	_ground_framing = false


func update_controls(self_j: Judoka, opp: Judoka, delta: float, is_wrestling: bool = false) -> void:
	if practice_mode == "idle":
		self_j.set_input(0.0, 0.0, false, false, false, false)
		return
	if practice_mode == "defensive":
		var dx_d: float = opp.torso.global_position.x - self_j.torso.global_position.x
		var dist_d: float = absf(dx_d)
		var post_d: float = 0.90 if (opp.shoot_timer > 0.0 or opp.tsukuri_timer > 0.0 or dist_d < 92.0) else 0.25
		self_j.set_input(0.0, post_d, false, false, false, false)
		return

	_think_timer -= delta
	_phase_timer -= delta
	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta * (0.55 if practice_mode == "light_sparring" else 1.0)

	var dx: float = opp.torso.global_position.x - self_j.torso.global_position.x
	var dist: float = absf(dx)
	var dir_to_opp: float = 1.0 if dx >= 0.0 else -1.0
	var move_x: float = 0.0
	var posture_y: float = 0.0
	var grab: bool = false
	var seoi: bool = false
	var osoto: bool = false
	var shoot: bool = false

	var near_edge: bool = absf(self_j.torso.global_position.x) > 345.0
	var center_dir: float = -signf(self_j.torso.global_position.x)

	if self_j.stun_timer > 0.0 or self_j.getup_timer > 0.0:
		self_j.set_input(0.0, 0.0, false, false, false)
		return

	if opp.shoot_timer > 0.0:
		if not _react_rolled:
			_react_rolled = true
			var sp_base: float = 0.28 if practice_mode == "light_sparring" else _sprawl_chance
			var sp_chance: float = minf(0.94, sp_base + (0.08 if is_wrestling else 0.0))
			_react_action = "sprawl" if _rng.randf() < sp_chance else "none"
		if _react_action == "sprawl":
			self_j.set_input(0.0, 0.90, false, false, false, false)
			return
	elif opp.tsukuri_timer > 0.0:
		if not _react_rolled:
			_react_rolled = true
			var roll: float = _rng.randf()
			var k_ch: float = 0.08 if practice_mode == "light_sparring" else _kaeshi_chance
			var b_ch: float = 0.30 if practice_mode == "light_sparring" else _bogyo_chance
			if absf(self_j.kuzushi) < 0.28 and roll < k_ch:
				_react_action = "kaeshi"
			elif roll < k_ch + b_ch * (1.0 - k_ch):
				_react_action = "bogyo"
			else:
				_react_action = "none"
		if _react_action == "kaeshi":
			self_j.set_input(0.0, 0.4, true, false, false)
			return
		elif _react_action == "bogyo":
			self_j.set_input(0.0, 0.85, false, false, false)
			return
	else:
		_react_rolled = false
		_react_action = "none"

	if _phase_timer <= 0.0:
		var phase_min: float = 0.90 if difficulty == 0 else (0.72 if difficulty == 1 else 0.48)
		var phase_max: float = 1.55 if difficulty == 0 else (1.30 if difficulty == 1 else 0.92)
		_phase_timer = _rng.randf_range(phase_min, phase_max)
		_tactic = "pull" if _rng.randf() < 0.54 else "push"

	var grab_dist: float = self_j.get_grab_range() - 8.0
	if not self_j.is_gripping:
		var shoot_prob: float = (0.04 if difficulty == 0 else (0.07 if difficulty == 1 else 0.12)) * (2.2 if is_wrestling else 1.0)
		if self_j.leg_takedowns_allowed and dist >= 88.0 and dist <= Judoka.SHOOT_MAX_DIST - 6.0 and not opp.is_low_posture() and _attack_cooldown <= 0.0 and self_j.throw_cooldown <= 0.0 and self_j.stamina >= Judoka.SHOOT_COST and _rng.randf() < shoot_prob:
			shoot = true
			_attack_cooldown = _rng.randf_range(_attack_cd_min, _attack_cd_max)
		elif dist > grab_dist:
			move_x = dir_to_opp
		elif dist < 44.0:
			move_x = -dir_to_opp * 0.45
		elif _think_timer <= 0.0:
			if opp.is_gripping and absf(self_j.kuzushi) > _grip_break_kuz and self_j.grip_break_cooldown <= 0.0:
				move_x = -dir_to_opp
				grab = true
				_think_timer = _rng.randf_range(_think_min, _think_max)
			else:
				grab = true
				_think_timer = _rng.randf_range(_think_min, _think_max)
		if near_edge and signf(center_dir) != signf(move_x):
			move_x = center_dir
	else:
		if absf(self_j.kuzushi) > _grip_break_kuz and opp.is_gripping and self_j.grip_break_cooldown <= 0.0 and _think_timer <= 0.0:
			move_x = -dir_to_opp
			grab = true
			_think_timer = _rng.randf_range(_think_min, _think_max)
		elif absf(self_j.kuzushi) > _def_posture_kuz:
			posture_y = 0.85
			move_x = -dir_to_opp * 0.35
		elif _tactic == "pull":
			move_x = -dir_to_opp
			posture_y = 0.30
		else:
			move_x = dir_to_opp
			posture_y = 0.0

		if near_edge:
			move_x = center_dir

		var thresh: float = _kuzushi_throw_thresh
		if _punish_low_stamina and opp.stamina < 25.0:
			thresh = minf(thresh, 0.26)

		if _attack_cooldown <= 0.0 and self_j.throw_cooldown <= 0.0 and dist <= Judoka.THROW_MAX_DIST - 6.0:
			if opp.kuzushi >= thresh and self_j.stamina >= Judoka.SEOI_COST:
				seoi = true
				_attack_cooldown = _rng.randf_range(_attack_cd_min, _attack_cd_max)
			elif opp.kuzushi <= -thresh and self_j.stamina >= Judoka.OSOTO_COST:
				osoto = true
				_attack_cooldown = _rng.randf_range(_attack_cd_min, _attack_cd_max)

	self_j.set_input(move_x, posture_y, grab, seoi, osoto, shoot)


func update_ground_controls(self_id: int, gc: GroundController, delta: float) -> void:
	if not gc.active:
		return
	if practice_mode == "idle":
		gc.set_player_input(self_id, 0.0, 0.0, false, false, false, false)
		return
	if practice_mode == "defensive":
		var def_post: float = 0.90 if (gc.top_transition_timer > 0.0 or gc.sub_active or (gc.pin_enabled and gc.pin_timer > 0.1)) else 0.0
		gc.set_player_input(self_id, 0.0, def_post, false, false, false, false)
		return
	if _ground_cd > 0.0:
		_ground_cd -= delta

	var stamina: float = gc.get_stamina(self_id)
	var move_x: float = 0.0
	var posture_y: float = 0.0
	var grab: bool = false
	var adv: bool = false
	var sub: bool = false
	var stand: bool = false

	if gc.sub_active:
		if self_id == gc.sub_attacker_id:
			var err: float = gc.sub_sweet_pos - gc.sub_attacker_cursor
			var deadzone: float = 0.34 if difficulty == 0 else (0.17 if difficulty == 1 else 0.06)
			if absf(err) > deadzone:
				move_x = signf(err)
			var squeeze_min_stam: float = 18.0 if difficulty == 0 else (10.0 if difficulty == 1 else 8.0)
			var squeeze_chance: float = 0.60 if difficulty == 0 else (0.85 if difficulty == 1 else 0.98)
			if stamina > squeeze_min_stam and _rng.randf() < squeeze_chance:
				grab = true
		else:
			var away_dir: float = -signf(gc.sub_sweet_pos) if absf(gc.sub_sweet_pos) > 0.1 else 1.0
			if absf(gc.sub_defender_cursor - away_dir) > 0.15:
				move_x = away_dir
			var def_chance: float = 0.45 if difficulty == 0 else (0.72 if difficulty == 1 else 0.92)
			if _rng.randf() < def_chance:
				posture_y = 0.90
			if _ground_cd <= 0.0 and stamina >= GroundController.SUB_ESCAPE_COST + 4.0 and _rng.randf() < (0.30 if difficulty == 0 else (0.55 if difficulty == 1 else 0.80)):
				adv = true
				_ground_cd = _rng.randf_range(0.75 if difficulty == 0 else 0.65, 1.35 if difficulty == 0 else 0.95)
		gc.set_player_input(self_id, move_x, posture_y, grab, adv, sub, stand)
		return

	if self_id == gc.top_id:
		_ground_frame_rolled = false
		_ground_framing = false
		var want_pin: bool = gc.pin_enabled and (gc.position_id == GroundController.POS_SIDE_CONTROL or gc.position_id == GroundController.POS_MOUNT) and gc.control_progress >= 0.50 and stamina > 12.0
		if want_pin:
			grab = true
			sub = true
		elif gc.control_progress < 0.72 and stamina > 30.0:
			grab = true
		if not gc.pin_enabled and gc.can_attempt_submission(self_id) and _ground_cd <= 0.0 and _rng.randf() < (0.04 if difficulty == 0 else (0.09 if difficulty == 1 else 0.15)):
			sub = true
			_ground_cd = _rng.randf_range(0.8, 1.4)
		elif not want_pin and _ground_cd <= 0.0 and stamina >= (44.0 if difficulty == 0 else (36.0 if difficulty == 1 else 30.0)):
			adv = true
			_ground_cd = _rng.randf_range(_attack_cd_min * 0.75, _attack_cd_max * 0.8)
	else:
		if gc.pin_enabled and gc.pin_timer > 0.25:
			posture_y = 0.90
			if _ground_cd <= 0.0 and stamina >= GroundController.ADVANCE_COST:
				adv = true
				_ground_cd = _rng.randf_range(0.55, 0.95)
		elif gc.top_transition_timer > 0.0:
			if not _ground_frame_rolled:
				_ground_frame_rolled = true
				_ground_framing = _rng.randf() < _sprawl_chance
			if _ground_framing:
				posture_y = 0.90
		else:
			_ground_frame_rolled = false
			_ground_framing = false
			if gc.can_stand_up(self_id) and _ground_cd <= 0.0 and stamina >= 24.0 and _rng.randf() < (0.45 if gc.pin_enabled else (0.35 if difficulty < 2 else 0.18)):
				stand = true
				_ground_cd = 0.6
			elif gc.can_attempt_submission(self_id) and _ground_cd <= 0.0 and _rng.randf() < (0.05 if difficulty == 0 else (0.10 if difficulty == 1 else 0.18)):
				sub = true
				_ground_cd = _rng.randf_range(0.75, 1.25)
			elif _ground_cd <= 0.0 and stamina >= (42.0 if difficulty == 0 else (34.0 if difficulty == 1 else 28.0)):
				adv = true
				_ground_cd = _rng.randf_range(_attack_cd_min * 0.75, _attack_cd_max * 0.8)

	gc.set_player_input(self_id, move_x, posture_y, grab, adv, sub, stand)
