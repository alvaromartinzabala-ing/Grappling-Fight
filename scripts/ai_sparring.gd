class_name AiSparring
extends RefCounted

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _think_timer: float = 0.0
var _phase_timer: float = 0.0
var _tactic: String = "pull"
var _attack_cooldown: float = 0.8


func _init() -> void:
	_rng.randomize()


func reset() -> void:
	_think_timer = 0.2
	_phase_timer = 0.9
	_tactic = "pull"
	_attack_cooldown = 0.75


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

	var near_edge: bool = absf(self_j.torso.global_position.x) > 350.0
	var center_dir: float = -signf(self_j.torso.global_position.x)

	if self_j.stun_timer > 0.0:
		self_j.set_input(0.0, 0.3, false, false, false)
		return

	if _phase_timer <= 0.0:
		_phase_timer = _rng.randf_range(0.65, 1.25)
		_tactic = "pull" if _rng.randf() < 0.54 else "push"

	if not self_j.is_gripping:
		if dist > 112.0:
			move_x = dir_to_opp
		elif dist < 68.0:
			move_x = -dir_to_opp * 0.45
		elif _think_timer <= 0.0:
			if opp.is_gripping and absf(self_j.kuzushi) > 0.5:
				move_x = -dir_to_opp
				grab = true
				_think_timer = 0.55
			else:
				grab = true
				_think_timer = _rng.randf_range(0.32, 0.58)
		if near_edge and signf(center_dir) != signf(move_x):
			move_x = center_dir
	else:
		if _tactic == "pull":
			move_x = -dir_to_opp
			posture_y = 0.45
		else:
			move_x = dir_to_opp
			posture_y = -0.15

		if near_edge:
			move_x = center_dir

		if _attack_cooldown <= 0.0 and self_j.throw_cooldown <= 0.0 and dist < 152.0:
			if opp.kuzushi > 0.34 and self_j.stamina >= Judoka.SEOI_COST:
				seoi = true
				_attack_cooldown = _rng.randf_range(1.15, 1.75)
			elif opp.kuzushi < -0.34 and self_j.stamina >= Judoka.OSOTO_COST:
				osoto = true
				_attack_cooldown = _rng.randf_range(1.10, 1.70)
			elif _think_timer <= 0.0 and _rng.randf() < 0.28 and self_j.stamina >= 40.0:
				if _rng.randf() < 0.5:
					seoi = true
				else:
					osoto = true
				_attack_cooldown = _rng.randf_range(1.25, 1.95)
				_think_timer = 0.65

	if absf(self_j.kuzushi) > 0.58 and opp.is_gripping and _think_timer <= 0.0:
		move_x = -dir_to_opp
		grab = true
		_think_timer = 0.55

	self_j.set_input(move_x, posture_y, grab, seoi, osoto)
