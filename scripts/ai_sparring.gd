class_name AiSparring
extends RefCounted

var difficulty: int = 1
var archetype: String = "balanced"
var practice_mode: String = ""
var practice_drill: String = ""

var _think_min: float = 0.32
var _think_max: float = 0.55
var _kuzushi_throw_thresh: float = 0.35
var _bogyo_chance: float = 0.65
var _kaeshi_chance: float = 0.22
var _attack_cd_min: float = 1.10
var _attack_cd_max: float = 1.75
var _grip_break_kuz: float = 0.52
var _dom_grip_chance: float = 0.32
var _grip_break_chance: float = 0.35
var _feint_chain_chance: float = 0.22
var _bite_feint_chance: float = 0.55
var _sig_throw_chance: float = 0.22
var _ground_tactics_chance: float = 0.30
var _def_posture_kuz: float = 0.28
var _sprawl_chance: float = 0.62
var _ukemi_chance: float = 0.28
var _punish_low_stamina: bool = false

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _think_timer: float = 0.0
var _phase_timer: float = 0.0
var _tactic: String = "pull"
var _attack_cooldown: float = 0.9
var _react_rolled: bool = false
var _react_action: String = "none"
var _ukemi_rolled: bool = false
var _ukemi_do: bool = false
var _ground_cd: float = 0.4
var _ground_frame_rolled: bool = false
var _ground_framing: bool = false
var _stall_timer: float = 0.0
var _stall_ref_x: float = 0.0
var _stall_ref_dist: float = 0.0
var _stall_break_timer: float = 0.0
var _feint_roll_done: bool = false
var _feint_do: bool = false
var _bait_roll_done: bool = false
var _bait_do: bool = false
var _sub_def_win_rolled: bool = false
var _sub_def_win_do: bool = false
var _guard_posture_hold: float = 0.0
var _drill_timer: float = 0.85


func _init() -> void:
	_rng.randomize()
	set_difficulty(1)


func set_difficulty(level: int) -> void:
	difficulty = clampi(level, 0, 3)
	if difficulty == 0:
		# Cinturón Blanco (Principiante)
		_think_min = 0.65
		_think_max = 1.05
		_kuzushi_throw_thresh = 0.48
		_bogyo_chance = 0.35
		_kaeshi_chance = 0.06
		_attack_cd_min = 1.65
		_attack_cd_max = 2.45
		_grip_break_kuz = 0.65
		_dom_grip_chance = 0.12
		_grip_break_chance = 0.15
		_feint_chain_chance = 0.06
		_bite_feint_chance = 0.72
		_sig_throw_chance = 0.05
		_ground_tactics_chance = 0.10
		_def_posture_kuz = 0.42
		_sprawl_chance = 0.30
		_ukemi_chance = 0.05
		_punish_low_stamina = false
	elif difficulty == 1:
		# Cinturón Azul (Intermedio)
		_think_min = 0.44
		_think_max = 0.72
		_kuzushi_throw_thresh = 0.40
		_bogyo_chance = 0.54
		_kaeshi_chance = 0.14
		_attack_cd_min = 1.28
		_attack_cd_max = 1.95
		_grip_break_kuz = 0.56
		_dom_grip_chance = 0.32
		_grip_break_chance = 0.35
		_feint_chain_chance = 0.22
		_bite_feint_chance = 0.55
		_sig_throw_chance = 0.22
		_ground_tactics_chance = 0.30
		_def_posture_kuz = 0.33
		_sprawl_chance = 0.50
		_ukemi_chance = 0.28
		_punish_low_stamina = false
	elif difficulty == 2:
		# Cinturón Violeta (Avanzado)
		_think_min = 0.28
		_think_max = 0.48
		_kuzushi_throw_thresh = 0.34
		_bogyo_chance = 0.68
		_kaeshi_chance = 0.26
		_attack_cd_min = 0.96
		_attack_cd_max = 1.52
		_grip_break_kuz = 0.48
		_dom_grip_chance = 0.55
		_grip_break_chance = 0.58
		_feint_chain_chance = 0.48
		_bite_feint_chance = 0.36
		_sig_throw_chance = 0.48
		_ground_tactics_chance = 0.55
		_def_posture_kuz = 0.27
		_sprawl_chance = 0.68
		_ukemi_chance = 0.58
		_punish_low_stamina = false
	else:
		# Cinturón Negro (Maestro)
		_think_min = 0.16
		_think_max = 0.30
		_kuzushi_throw_thresh = 0.30
		_bogyo_chance = 0.84
		_kaeshi_chance = 0.40
		_attack_cd_min = 0.66
		_attack_cd_max = 1.10
		_grip_break_kuz = 0.38
		_dom_grip_chance = 0.78
		_grip_break_chance = 0.78
		_feint_chain_chance = 0.72
		_bite_feint_chance = 0.22
		_sig_throw_chance = 0.74
		_ground_tactics_chance = 0.80
		_def_posture_kuz = 0.23
		_sprawl_chance = 0.86
		_ukemi_chance = 0.86
		_punish_low_stamina = true


func get_kuzushi_threshold() -> float:
	return _kuzushi_throw_thresh


func get_bogyo_chance() -> float:
	return _bogyo_chance


func get_kaeshi_chance() -> float:
	return _kaeshi_chance


func get_sprawl_chance() -> float:
	return _sprawl_chance


func get_ukemi_chance() -> float:
	return _ukemi_chance


func get_dominant_grip_chance() -> float:
	return _dom_grip_chance


func get_grip_break_chance() -> float:
	return _grip_break_chance


func get_feint_chain_chance() -> float:
	return _feint_chain_chance


func get_bite_feint_chance() -> float:
	return _bite_feint_chance


func get_signature_throw_chance() -> float:
	return _sig_throw_chance


func get_ground_tactics_chance() -> float:
	return _ground_tactics_chance


func reset() -> void:
	_think_timer = _think_min * 0.8
	_phase_timer = 0.95 if difficulty < 2 else 0.65
	_tactic = "pull"
	_attack_cooldown = _attack_cd_min * 0.85
	_react_rolled = false
	_react_action = "none"
	_ukemi_rolled = false
	_ukemi_do = false
	_ground_cd = 0.35
	_ground_frame_rolled = false
	_ground_framing = false
	_stall_timer = 0.0
	_stall_ref_x = 0.0
	_stall_ref_dist = 0.0
	_stall_break_timer = 0.0
	_feint_roll_done = false
	_feint_do = false
	_bait_roll_done = false
	_bait_do = false
	_sub_def_win_rolled = false
	_sub_def_win_do = false
	_guard_posture_hold = 0.0
	_drill_timer = 0.85


func update_controls(self_j: Judoka, opp: Judoka, delta: float, is_wrestling: bool = false, is_sub_only: bool = false) -> void:
	if practice_drill == "defend_double_leg" and self_j.leg_takedowns_allowed:
		var dx_dl: float = opp.torso.global_position.x - self_j.torso.global_position.x
		var dist_dl: float = absf(dx_dl)
		var dir_dl: float = 1.0 if dx_dl >= 0.0 else -1.0
		_drill_timer -= delta
		if self_j.stun_timer > 0.0 or self_j.getup_timer > 0.0 or self_j.shoot_timer > 0.0:
			self_j.set_input(0.0, 0.0, false, false, false, false)
			return
		if dist_dl > Judoka.SHOOT_MAX_DIST - 10.0:
			self_j.set_input(dir_dl * 0.85, 0.0, false, false, false, false)
		elif dist_dl < 56.0:
			self_j.set_input(-dir_dl * 0.65, 0.0, false, false, false, false)
		elif _drill_timer <= 0.0 and self_j.throw_cooldown <= 0.0 and self_j.stamina >= Judoka.SHOOT_COST:
			_drill_timer = 2.2
			self_j.set_input(dir_dl * 0.3, 0.0, false, false, false, true)
		else:
			self_j.set_input(0.0, 0.0, false, false, false, false)
		return
	if practice_drill == "break_dominant_grip" and practice_mode != "light_sparring":
		var dx_bg: float = opp.torso.global_position.x - self_j.torso.global_position.x
		var dir_bg: float = 1.0 if dx_bg >= 0.0 else -1.0
		var dist_bg: float = absf(dx_bg)
		if not self_j.is_gripping and dist_bg <= self_j.get_grab_range() and self_j.grip_break_immunity_timer <= 0.0:
			self_j.set_input(0.0, 0.0, true, false, false, false)
		elif dist_bg > self_j.get_grab_range() - 4.0 and not self_j.is_gripping:
			self_j.set_input(dir_bg * 0.7, 0.0, false, false, false, false)
		else:
			self_j.set_input(0.0, 0.0, false, false, false, false)
		return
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
	var smart: bool = false

	var near_edge: bool = absf(self_j.torso.global_position.x) > 345.0
	var center_dir: float = -signf(self_j.torso.global_position.x)

	var falling_fast: bool = (self_j.thrown_timer > 0.0 or self_j.stun_timer > 0.0) and (self_j.torso.linear_velocity.y > 115.0 or self_j.head.linear_velocity.y > 115.0)
	if falling_fast:
		if not _ukemi_rolled:
			_ukemi_rolled = true
			var u_ch: float = 0.14 if practice_mode == "light_sparring" else _ukemi_chance
			_ukemi_do = _rng.randf() < u_ch
		if _ukemi_do and self_j.ukemi_window_timer <= 0.0 and (self_j.torso.global_position.y > -128.0 or self_j.head.global_position.y > -130.0):
			self_j.set_input(0.0, 0.90, false, false, false, false)
			return
	else:
		_ukemi_rolled = false
		_ukemi_do = false

	if _stall_break_timer > 0.0:
		_stall_break_timer = maxf(0.0, _stall_break_timer - delta)
	if self_j.stun_timer > 0.0 or self_j.getup_timer > 0.0 or self_j.tsukuri_timer > 0.0 or self_j.shoot_timer > 0.0:
		_stall_timer = 0.0
		_stall_ref_x = self_j.torso.global_position.x
		_stall_ref_dist = dist
	elif absf(self_j.torso.global_position.x - _stall_ref_x) < 18.0 and absf(dist - _stall_ref_dist) < 16.0:
		_stall_timer += delta
	else:
		_stall_timer = 0.0
		_stall_ref_x = self_j.torso.global_position.x
		_stall_ref_dist = dist

	if self_j.stun_timer > 0.0 or self_j.getup_timer > 0.0:
		self_j.set_input(0.0, 0.0, false, false, false)
		return

	if _stall_timer >= 2.0 and _stall_break_timer <= 0.0:
		_stall_timer = 0.0
		_stall_break_timer = 0.45
		if (self_j.is_gripping or opp.is_gripping) and self_j.grip_break_cooldown <= 0.0:
			move_x = center_dir if near_edge else -dir_to_opp
			grab = true
		elif near_edge:
			move_x = center_dir
		elif self_j.leg_takedowns_allowed and dist <= Judoka.SHOOT_MAX_DIST - 6.0 and self_j.throw_cooldown <= 0.0 and self_j.stamina >= Judoka.SHOOT_COST:
			shoot = true
			_attack_cooldown = _rng.randf_range(_attack_cd_min * 0.7, _attack_cd_max * 0.85)
		elif self_j.is_gripping and dist <= Judoka.THROW_MAX_DIST - 6.0 and self_j.throw_cooldown <= 0.0 and self_j.stamina >= Judoka.OSOTO_COST:
			if opp.kuzushi >= 0.0 and self_j.stamina >= Judoka.SEOI_COST:
				seoi = true
			else:
				osoto = true
			_attack_cooldown = _rng.randf_range(_attack_cd_min * 0.7, _attack_cd_max * 0.85)
		else:
			move_x = center_dir if near_edge else dir_to_opp
		self_j.set_input(move_x, 0.0, grab, seoi, osoto, shoot)
		return

	if self_j.can_feint_cancel():
		if not _feint_roll_done:
			_feint_roll_done = true
			_feint_do = _rng.randf() < _feint_chain_chance
		if _feint_do and self_j.tech_elapsed >= 0.04:
			self_j.set_input(0.0, 0.88, false, false, false, false)
			return
	else:
		_feint_roll_done = false
		_feint_do = false

	if self_j.feint_chain_window > 0.0 and self_j.throw_cooldown <= 0.0 and self_j.tsukuri_timer <= 0.0 and self_j.shoot_timer <= 0.0:
		var src_f: String = self_j.feint_source_tech
		if not self_j.leg_takedowns_allowed:
			if self_j.is_gripping:
				seoi = src_f == "osoto" and self_j.stamina >= Judoka.SEOI_COST
				osoto = src_f != "osoto" and self_j.stamina >= Judoka.OSOTO_COST
				self_j.set_input(dir_to_opp * 0.4, 0.0, false, seoi, osoto, false)
				return
		else:
			if (src_f == "double_leg" or src_f == "single_leg") and self_j.stamina >= Judoka.SHOOT_COST:
				shoot = true
				self_j.set_input(dir_to_opp * 0.5, 0.0, false, false, false, shoot)
				return
			elif (src_f == "seoi" or src_f == "osoto") and self_j.stamina >= Judoka.SHOOT_COST:
				shoot = true
				self_j.set_input(dir_to_opp * 0.5, 0.0, false, false, false, shoot)
				return

	if opp.feint_bait_listen_timer > 0.0:
		if not _bait_roll_done:
			_bait_roll_done = true
			_bait_do = _rng.randf() < _bite_feint_chance
		if _bait_do:
			self_j.set_input(0.0, 0.90, false, false, false, false)
			return
	else:
		_bait_roll_done = false
		_bait_do = false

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
		var phase_min: float = 0.90 if difficulty == 0 else (0.78 if difficulty == 1 else (0.64 if difficulty == 2 else 0.48))
		var phase_max: float = 1.55 if difficulty == 0 else (1.38 if difficulty == 1 else (1.16 if difficulty == 2 else 0.92))
		_phase_timer = _rng.randf_range(phase_min, phase_max)
		_tactic = "pull" if _rng.randf() < 0.54 else "push"

	var grab_dist: float = self_j.get_grab_range() - 8.0
	var dom_grip_eff: float = minf(0.95, _dom_grip_chance + (0.12 if archetype == "thrower" else 0.0))
	var sig_throw_eff: float = minf(0.95, _sig_throw_chance + (0.14 if archetype == "thrower" else (0.12 if (archetype == "wrestler" and self_j.leg_takedowns_allowed) else 0.0)))
	if not self_j.is_gripping:
		var shoot_prob: float = (0.03 if difficulty == 0 else (0.055 if difficulty == 1 else (0.085 if difficulty == 2 else 0.12))) * (2.2 if is_wrestling else (1.35 if is_sub_only else 1.0))
		if archetype == "wrestler" and self_j.leg_takedowns_allowed:
			shoot_prob *= 1.65
		elif archetype == "ground" and self_j.leg_takedowns_allowed:
			shoot_prob *= 1.35
		elif archetype == "thrower":
			shoot_prob *= 0.60
		if self_j.leg_takedowns_allowed and dist >= 88.0 and dist <= Judoka.SHOOT_MAX_DIST - 6.0 and not opp.is_low_posture() and _attack_cooldown <= 0.0 and self_j.throw_cooldown <= 0.0 and self_j.stamina >= Judoka.SHOOT_COST and _rng.randf() < shoot_prob:
			shoot = true
			_attack_cooldown = _rng.randf_range(_attack_cd_min, _attack_cd_max)
		elif dist > grab_dist:
			move_x = dir_to_opp
		elif dist < 44.0:
			move_x = -dir_to_opp * 0.45
		elif _think_timer <= 0.0:
			if opp.is_gripping and (opp.grip_tier == 2 or absf(self_j.kuzushi) > _grip_break_kuz) and self_j.grip_break_cooldown <= 0.0 and _rng.randf() < _grip_break_chance:
				move_x = -dir_to_opp
				grab = true
				_think_timer = _rng.randf_range(_think_min, _think_max)
			else:
				grab = true
				_think_timer = _rng.randf_range(_think_min, _think_max)
		if near_edge and signf(center_dir) != signf(move_x):
			move_x = center_dir
	else:
		if (opp.grip_tier == 2 or absf(self_j.kuzushi) > _grip_break_kuz) and opp.is_gripping and self_j.grip_break_cooldown <= 0.0 and _think_timer <= 0.0 and _rng.randf() < _grip_break_chance:
			move_x = -dir_to_opp
			grab = true
			_think_timer = _rng.randf_range(_think_min, _think_max)
		elif self_j.grip_tier == 1 and self_j.can_upgrade_grip() and _think_timer <= 0.0 and _rng.randf() < dom_grip_eff:
			move_x = dir_to_opp * 0.45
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
			if self_j.can_suplex() and _rng.randf() < sig_throw_eff:
				move_x = -dir_to_opp
				smart = true
				_attack_cooldown = _rng.randf_range(_attack_cd_min, _attack_cd_max)
			elif self_j.can_uchi_mata() and _rng.randf() < sig_throw_eff:
				move_x = dir_to_opp
				smart = true
				_attack_cooldown = _rng.randf_range(_attack_cd_min, _attack_cd_max)
			elif opp.kuzushi >= thresh and self_j.stamina >= Judoka.SEOI_COST:
				seoi = true
				_attack_cooldown = _rng.randf_range(_attack_cd_min, _attack_cd_max)
			elif opp.kuzushi <= -thresh and self_j.stamina >= Judoka.OSOTO_COST:
				osoto = true
				_attack_cooldown = _rng.randf_range(_attack_cd_min, _attack_cd_max)

	self_j.set_input(move_x, posture_y, grab, seoi, osoto, shoot, smart if self_j.is_gripping else false)


func update_ground_controls(self_j: Judoka, opp: Judoka, gj: GroundJudge, delta: float) -> void:
	if self_j == null or opp == null or gj == null or not gj.active:
		return
	var self_id: int = self_j.judoka_id
	if practice_drill == "escape_submission" and gj.sub_active and self_id == gj.sub_attacker_id:
		var err_dr: float = gj.sub_sweet_pos - gj.sub_attacker_cursor
		var mx_dr: float = signf(err_dr) if absf(err_dr) > 0.16 else 0.0
		gj.set_submission_input(self_id, mx_dr, 0.0, self_j.stamina > 8.0, false, false)
		self_j.set_input(0.0, 0.0, false, false, false, false, false, false)
		return
	if practice_mode == "idle":
		self_j.set_input(0.0, 0.0, false, false, false, false, false, false)
		gj.set_submission_input(self_id, 0.0, 0.0, false, false)
		return
	if practice_mode == "defensive":
		var def_post: float = 0.90 if (gj.sub_active or (gj.pin_enabled and gj.pin_active) or gj.raw_pos == GroundJudge.POS_MOUNT or gj.raw_pos == GroundJudge.POS_NORTH_SOUTH or gj.raw_pos == GroundJudge.POS_GUARD) else 0.0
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
		var s_def_just: bool = false
		if self_id == gj.sub_attacker_id:
			_sub_def_win_rolled = false
			_sub_def_win_do = false
			var err: float = gj.sub_sweet_pos - gj.sub_attacker_cursor
			var deadzone: float = 0.36 if difficulty == 0 else (0.23 if difficulty == 1 else (0.14 if difficulty == 2 else 0.06))
			if absf(err) > deadzone:
				s_mx = signf(err)
			var sq_min: float = 18.0 if difficulty == 0 else (12.0 if difficulty == 1 else (10.0 if difficulty == 2 else 8.0))
			var sq_prob: float = 0.58 if difficulty == 0 else (0.76 if difficulty == 1 else (0.88 if difficulty == 2 else 0.98))
			if stamina > sq_min and _rng.randf() < sq_prob:
				s_sq = true
		else:
			if gj.sub_def_window_timer > 0.0:
				if not _sub_def_win_rolled:
					_sub_def_win_rolled = true
					_sub_def_win_do = _rng.randf() < _ground_tactics_chance
				if _sub_def_win_do:
					s_mx = float(gj.sub_def_window_dir)
					s_def_just = true
			else:
				_sub_def_win_rolled = false
				_sub_def_win_do = false
			if not s_def_just:
				var away_dir: float = -signf(gj.sub_sweet_pos) if absf(gj.sub_sweet_pos) > 0.1 else 1.0
				if absf(gj.sub_defender_cursor - away_dir) > 0.15:
					s_mx = away_dir
			var def_prob: float = 0.42 if difficulty == 0 else (0.62 if difficulty == 1 else (0.78 if difficulty == 2 else 0.92))
			if s_def_just or _rng.randf() < def_prob:
				s_py = 0.90
			var esc_prob: float = 0.28 if difficulty == 0 else (0.44 if difficulty == 1 else (0.60 if difficulty == 2 else 0.80))
			if not s_def_just and _ground_cd <= 0.0 and stamina >= GroundJudge.SUB_ESCAPE_COST + 4.0 and _rng.randf() < esc_prob:
				s_esc = true
				_ground_cd = _rng.randf_range(0.65, 1.15)
		gj.set_submission_input(self_id, s_mx, s_py, s_sq, s_esc, s_def_just)
		self_j.set_input(0.0, s_py, false, false, false, false, false, false)
		return

	_sub_def_win_rolled = false
	_sub_def_win_do = false
	_guard_posture_hold = maxf(0.0, _guard_posture_hold - delta)
	var to_opp_x: float = signf(opp.torso.global_position.x - self_j.torso.global_position.x)
	var dist: float = self_j.torso.global_position.distance_to(opp.torso.global_position)
	var p1_ref: Judoka = opp if self_id == 2 else self_j
	var p2_ref: Judoka = self_j if self_id == 2 else opp
	var gt_eff: float = minf(0.95, _ground_tactics_chance + (0.15 if archetype == "ground" else 0.0))
	if self_j.ground_role == "top":
		move_x = to_opp_x * 0.85
		if not self_j.is_gripping and dist <= self_j.get_grab_range() + 18.0:
			grab = true
		if gj.current_pos == GroundJudge.POS_GUARD and gj.guard_posture < GroundJudge.GUARD_POSTURE_HIGH:
			if _guard_posture_hold <= 0.0 and _ground_cd <= 0.0 and _rng.randf() < gt_eff:
				_guard_posture_hold = _rng.randf_range(0.45, 0.85)
				_ground_cd = 0.65
			if _guard_posture_hold > 0.0 and stamina > 10.0:
				standup = true
		var top_sub_prob: float = 0.03 if difficulty == 0 else (0.06 if difficulty == 1 else (0.10 if difficulty == 2 else 0.15))
		if gj.ruleset_mode == "sub_only":
			top_sub_prob *= 1.85
		if archetype == "ground" and gj.submissions_allowed:
			top_sub_prob *= 1.85
		if gj.pin_enabled and (gj.current_pos == GroundJudge.POS_MOUNT or gj.current_pos == GroundJudge.POS_NORTH_SOUTH or gj.pin_active):
			posture_y = 0.90
		elif gj.can_attempt_submission(self_id, p1_ref, p2_ref) and _ground_cd <= 0.0 and _rng.randf() < top_sub_prob:
			sub_req = true
			_ground_cd = _rng.randf_range(0.85, 1.45)
		elif _ground_cd <= 0.0 and stamina >= 34.0 and dist <= 115.0:
			burst = true
			_ground_cd = _rng.randf_range(_attack_cd_min * 0.8, _attack_cd_max * 0.9)
		elif gj.stalling_timer > 3.5 and stamina >= Judoka.GROUND_STEP_COST:
			burst = true
	elif self_j.ground_role == "bottom":
		move_x = -to_opp_x * 0.7
		var upa_prob: float = 0.26 if difficulty == 0 else (0.42 if difficulty == 1 else (0.58 if difficulty == 2 else 0.74))
		if gj.current_pos == GroundJudge.POS_GUARD and _ground_cd <= 0.0:
			if gj.can_scissor_sweep(self_id, p1_ref, p2_ref) and _rng.randf() < gt_eff:
				if gj.try_guard_scissor_sweep(self_id, p1_ref, p2_ref):
					_ground_cd = _rng.randf_range(0.85, 1.35)
			elif gj.guard_posture > GroundJudge.GUARD_POSTURE_BROKEN and stamina >= GroundJudge.GUARD_POSTURE_BREAK_MIN_STAM and _rng.randf() < gt_eff:
				if gj.try_break_guard_posture(self_id, p1_ref, p2_ref):
					_ground_cd = _rng.randf_range(0.55, 0.95)
		if gj.pin_enabled and gj.pin_timer > 0.20:
			posture_y = 0.90
			if _ground_cd <= 0.0 and stamina >= Judoka.UPA_COST:
				burst = true
				_ground_cd = _rng.randf_range(0.55, 0.92)
		elif dist <= 105.0 and self_j.top_pressure_on_me > 0.35:
			posture_y = 0.88 if _rng.randf() < _sprawl_chance else 0.0
			if _ground_cd <= 0.0 and stamina >= Judoka.UPA_COST + 6.0 and _rng.randf() < upa_prob:
				burst = true
				_ground_cd = _rng.randf_range(0.65, 1.15)
		else:
			standup = true
			if _ground_cd <= 0.0 and gj.can_attempt_submission(self_id, p1_ref, p2_ref) and _rng.randf() < 0.08:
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
		gj.try_start_submission(self_id, p1_ref, p2_ref)
	self_j.set_input(move_x, posture_y, grab, false, false, false, burst, standup)
