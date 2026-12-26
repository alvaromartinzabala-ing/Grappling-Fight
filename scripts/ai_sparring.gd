class_name AiSparring
extends RefCounted

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _think_timer: float = 0.0
var _phase_timer: float = 0.0
var _tactic: String = "pull"
var _attack_cooldown: float = 0.9
var _react_rolled: bool = false
var _react_action: String = "none"


func _init() -> void:
	_rng.randomize()


func reset() -> void:
	_think_timer = 0.25
	_phase_timer = 0.95
	_tactic = "pull"
	_attack_cooldown = 0.85
	_react_rolled = false
	_react_action = "none"


func update_controls(self_j: Judoka, opp: Judoka, delta: float) -> void:
	_think_timer -= delta
	_phase_timer -= delta
	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta

	var dx: float = opp.torso.global_position.x - self_j.torso.global_position.x
	var dist: float = absf(dx)
	var dir_to_opp: float = 1.0 if dx >= 0.0 else -1.0
	var move_x: float = 0.0
	var posture_y: float = 0.0
	var grab: bool = false
	var seoi: bool = false
	var osoto: bool = false

	var near_edge: bool = absf(self_j.torso.global_position.x) > 345.0
	var center_dir: float = -signf(self_j.torso.global_position.x)

	if self_j.stun_timer > 0.0 or self_j.getup_timer > 0.0:
		self_j.set_input(0.0, 0.0, false, false, false)
		return

	# Reactive defense or occasional Kaeshi-waza during opponent's Tsukuri window
	if opp.tsukuri_timer > 0.0:
		if not _react_rolled:
			_react_rolled = true
			var roll: float = _rng.randf()
			if absf(self_j.kuzushi) < 0.28 and roll < 0.24:
				_react_action = "kaeshi"
			elif roll < 0.72:
				_react_action = "bogyo"
			else:
				_react_action = "none"
		if _react_action == "kaeshi":
			grab = true
			self_j.set_input(0.0, 0.4, grab, false, false)
			return
		elif _react_action == "bogyo":
			self_j.set_input(0.0, 0.85, false, false, false)
			return
	else:
		_react_rolled = false
		_react_action = "none"

	if _phase_timer <= 0.0:
		_phase_timer = _rng.randf_range(0.75, 1.35)
		_tactic = "pull" if _rng.randf() < 0.55 else "push"

	if not self_j.is_gripping:
		if dist > 102.0:
			move_x = dir_to_opp
		elif dist < 64.0:
			move_x = -dir_to_opp * 0.45
		elif _think_timer <= 0.0:
			if opp.is_gripping and absf(self_j.kuzushi) > 0.50 and self_j.grip_break_cooldown <= 0.0:
				move_x = -dir_to_opp
				grab = true
				_think_timer = 0.58
			else:
				grab = true
				_think_timer = _rng.randf_range(0.32, 0.55)
		if near_edge and signf(center_dir) != signf(move_x):
			move_x = center_dir
	else:
		if absf(self_j.kuzushi) > 0.52 and opp.is_gripping and self_j.grip_break_cooldown <= 0.0 and _think_timer <= 0.0:
			move_x = -dir_to_opp
			grab = true
			_think_timer = 0.58
		elif absf(self_j.kuzushi) > 0.28:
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

		if _attack_cooldown <= 0.0 and self_j.throw_cooldown <= 0.0 and dist <= Judoka.THROW_MAX_DIST - 6.0:
			if opp.kuzushi >= 0.35 and self_j.stamina >= Judoka.SEOI_COST:
				seoi = true
				_attack_cooldown = _rng.randf_range(1.15, 1.80)
			elif opp.kuzushi <= -0.35 and self_j.stamina >= Judoka.OSOTO_COST:
				osoto = true
				_attack_cooldown = _rng.randf_range(1.10, 1.75)

	self_j.set_input(move_x, posture_y, grab, seoi, osoto)
