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


func update_ground_controls(self_j: Judoka, opp: Judoka, gj: GroundJudge, delta: float) -> void:
	if self_j == null or opp == null or gj == null or not gj.active:
		return
	var self_id: int = self_j.judoka_id
	if practice_mode == "idle":
		self_j.set_input(0.0, 0.0, false, false, false, false, false, false)
		gj.set_submission_input(self_id, 0.0, 0.0, false, false)
		return
	if practice_mode == "defensive":
		var def_post: float = 0.90 if (gj.sub_active or (gj.pin_enabled and gj.pin_active) or gj.raw_pos == GroundJudge.POS_SIDE_CONTROL) else 0.0
		self_j.set_input(0.0, def_post, false, false, false, false, false, false)
		gj.set_submission_input(self_id, 0.0, def_post, false, false)
		return
	if _ground_cd > 0.0:
		_ground_cd -= delta

	var stamina: float = self_j.stamina
	var move_x: float = 0.0
	var posture_y: float = 0.0
	var grab: bool = false
	var burst: bool = false
	var standup: bool = false
	var sub_req: bool = false

	if gj.sub_active:
		var s_mx: float = 0.0
		var s_py: float = 0.0
		var s_sq: bool = false
		var s_esc: bool = false
		if self_id == gj.sub_attacker_id:
			var err: float = gj.sub_sweet_pos - gj.sub_attacker_cursor
			var deadzone: float = 0.34 if difficulty == 0 else (0.17 if difficulty == 1 else 0.06)
			if absf(err) > deadzone:
				s_mx = signf(err)
			var sq_min: float = 18.0 if difficulty == 0 else (10.0 if difficulty == 1 else 8.0)
			if stamina > sq_min and _rng.randf() < (0.60 if difficulty == 0 else (0.85 if difficulty == 1 else 0.98)):
				s_sq = true
		else:
			var away_dir: float = -signf(gj.sub_sweet_pos) if absf(gj.sub_sweet_pos) > 0.1 else 1.0
			if absf(gj.sub_defender_cursor - away_dir) > 0.15:
				s_mx = away_dir
			if _rng.randf() < (0.45 if difficulty == 0 else (0.72 if difficulty == 1 else 0.92)):
				s_py = 0.90
			if _ground_cd <= 0.0 and stamina >= GroundJudge.SUB_ESCAPE_COST + 4.0 and _rng.randf() < (0.30 if difficulty == 0 else (0.55 if difficulty == 1 else 0.80)):
				s_esc = true
				_ground_cd = _rng.randf_range(0.65, 1.15)
		gj.set_submission_input(self_id, s_mx, s_py, s_sq, s_esc)
		self_j.set_input(0.0, s_py, false, false, false, false, false, false)
		return

	var to_opp_x: float = signf(opp.torso.global_position.x - self_j.torso.global_position.x)
	var dist: float = self_j.torso.global_position.distance_to(opp.torso.global_position)
	if self_j.ground_role == "top":
		move_x = to_opp_x * 0.85
		if not self_j.is_gripping and dist <= self_j.get_grab_range() + 18.0:
			grab = true
		if gj.pin_enabled and (gj.current_pos == GroundJudge.POS_SIDE_CONTROL or gj.current_pos == GroundJudge.POS_MOUNT or gj.pin_active):
			posture_y = 0.90
		elif gj.can_attempt_submission(self_id, opp if self_id == 2 else self_j, self_j if self_id == 2 else opp) and _ground_cd <= 0.0 and _rng.randf() < (0.04 if difficulty == 0 else (0.08 if difficulty == 1 else 0.14)):
			sub_req = true
			_ground_cd = _rng.randf_range(0.85, 1.45)
		elif _ground_cd <= 0.0 and stamina >= 34.0 and dist <= 115.0:
			burst = true
			_ground_cd = _rng.randf_range(_attack_cd_min * 0.8, _attack_cd_max * 0.9)
	elif self_j.ground_role == "bottom":
		move_x = -to_opp_x * 0.7
		if gj.pin_enabled and gj.pin_timer > 0.20:
			posture_y = 0.90
			if _ground_cd <= 0.0 and stamina >= Judoka.UPA_COST:
				burst = true
				_ground_cd = _rng.randf_range(0.55, 0.92)
		elif dist <= 105.0 and self_j.top_pressure_on_me > 0.35:
			posture_y = 0.88 if _rng.randf() < _sprawl_chance else 0.0
			if _ground_cd <= 0.0 and stamina >= Judoka.UPA_COST + 6.0 and _rng.randf() < (0.28 if difficulty == 0 else (0.50 if difficulty == 1 else 0.72)):
				burst = true
				_ground_cd = _rng.randf_range(0.65, 1.15)
		else:
			standup = true
			if _ground_cd <= 0.0 and gj.can_attempt_submission(self_id, opp if self_id == 2 else self_j, self_j if self_id == 2 else opp) and _rng.randf() < 0.08:
				sub_req = true
				_ground_cd = 1.0
	else:
		# Scramble: fight back to feet or drive into opponent
		if self_j.is_physically_down():
			standup = true
			move_x = -to_opp_x * 0.6
		else:
			move_x = to_opp_x * 0.8
			if not self_j.is_gripping and dist <= self_j.get_grab_range():
				grab = true

	if sub_req:
		gj.try_start_submission(self_id, opp if self_id == 2 else self_j, self_j if self_id == 2 else opp)
	self_j.set_input(move_x, posture_y, grab, false, false, false, burst, standup)
