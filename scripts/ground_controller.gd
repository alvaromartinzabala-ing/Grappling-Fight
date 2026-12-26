class_name GroundController
extends RefCounted

signal position_changed(new_pos: String, top_id: int, bottom_id: int, pts: int, reason: String)
signal frame_blocked(defender_id: int, attacker_id: int)
signal sweep_completed(new_top_id: int, new_bottom_id: int)
signal escape_completed(escaper_id: int, new_pos: String)
signal submission_window_triggered(attacker_id: int, defender_id: int, sub_id: String)
signal stand_up_requested(player_id: int)
signal stalling_mate()

const POS_CLOSED_GUARD: String = "closed_guard"
const POS_SIDE_CONTROL: String = "side_control"
const POS_MOUNT: String = "mount"
const POS_BACK_CONTROL: String = "back_control"

const TRANSITION_DURATION: float = 0.38
const ADVANCE_COST: float = 22.0
const PRESSURE_COST_PER_SEC: float = 11.0
const FRAME_BLOCK_PENALTY: float = 14.0
const STANDUP_COST: float = 20.0
const ACTION_COOLDOWN: float = 0.32
const STALLING_LIMIT: float = 9.0
const STAMINA_REGEN: float = 16.0

const PTS_GUARD_PASS: int = 3
const PTS_MOUNT: int = 4
const PTS_BACK: int = 4
const PTS_SWEEP: int = 2

var active: bool = false
var position_id: String = POS_CLOSED_GUARD
var top_id: int = 1
var bottom_id: int = 2
var origin_x: float = 0.0
var control_progress: float = 0.0
var stalling_timer: float = 0.0
var attire_mode: String = "gi"
var p1_stamina: float = 100.0
var p2_stamina: float = 100.0

var top_transition_timer: float = 0.0
var bottom_transition_timer: float = 0.0
var top_pressuring: bool = false
var bottom_framing: bool = false
var top_move_x: float = 0.0
var bottom_move_x: float = 0.0
var top_transition_ratio: float = 0.0
var bottom_transition_ratio: float = 0.0
var frame_flash: float = 0.0
var advance_flash: float = 0.0
var sweep_flash: float = 0.0
var struggle_phase: float = 0.0

var _p1_cd: float = 0.0
var _p2_cd: float = 0.0
var _bottom_framed_during_pass: bool = false
var _inputs: Dictionary = {}


static func get_position_label(pos: String) -> String:
	if pos == POS_CLOSED_GUARD:
		return "GUARDIA CERRADA"
	if pos == POS_SIDE_CONTROL:
		return "CONTROL LATERAL"
	if pos == POS_MOUNT:
		return "MONTADA"
	if pos == POS_BACK_CONTROL:
		return "ESPALDA"
	return pos.to_upper()


static func select_submission(pos: String, attire: String) -> String:
	if pos == POS_BACK_CONTROL:
		return "collar_choke" if attire == "gi" else "rear_naked_choke"
	if pos == POS_MOUNT:
		return "armbar"
	if pos == POS_SIDE_CONTROL:
		return "collar_choke" if attire == "gi" else "kimura"
	return "triangle" if attire == "gi" else "guillotine"


func _init() -> void:
	_clear_inputs()


func _clear_inputs() -> void:
	_inputs = {
		1: {"mx": 0.0, "py": 0.0, "grab": false, "adv": false, "sub": false, "stand": false},
		2: {"mx": 0.0, "py": 0.0, "grab": false, "adv": false, "sub": false, "stand": false},
	}


func start(initial_top_id: int, world_x: float, attire: String, s1: float, s2: float) -> void:
	active = true
	position_id = POS_CLOSED_GUARD
	top_id = 1 if initial_top_id == 1 else 2
	bottom_id = 2 if top_id == 1 else 1
	origin_x = clampf(world_x, -320.0, 320.0)
	attire_mode = "nogi" if attire == "nogi" else "gi"
	p1_stamina = clampf(s1, 0.0, 100.0)
	p2_stamina = clampf(s2, 0.0, 100.0)
	control_progress = 0.0
	stalling_timer = 0.0
	top_transition_timer = 0.0
	bottom_transition_timer = 0.0
	top_pressuring = false
	bottom_framing = false
	top_move_x = 0.0
	bottom_move_x = 0.0
	top_transition_ratio = 0.0
	bottom_transition_ratio = 0.0
	frame_flash = 0.0
	advance_flash = 0.0
	sweep_flash = 0.0
	struggle_phase = 0.0
	_p1_cd = 0.0
	_p2_cd = 0.0
	_bottom_framed_during_pass = false
	_clear_inputs()


func stop() -> void:
	active = false
	top_transition_timer = 0.0
	bottom_transition_timer = 0.0
	top_pressuring = false
	bottom_framing = false
	top_move_x = 0.0
	bottom_move_x = 0.0
	top_transition_ratio = 0.0
	bottom_transition_ratio = 0.0
	_bottom_framed_during_pass = false
	_clear_inputs()


func get_stamina(pid: int) -> float:
	return p1_stamina if pid == 1 else p2_stamina


func _set_stamina(pid: int, val: float) -> void:
	var clamped: float = clampf(val, 0.0, 100.0)
	if pid == 1:
		p1_stamina = clamped
	else:
		p2_stamina = clamped


func _get_cd(pid: int) -> float:
	return _p1_cd if pid == 1 else _p2_cd


func _set_cd(pid: int, val: float) -> void:
	if pid == 1:
		_p1_cd = maxf(0.0, val)
	else:
		_p2_cd = maxf(0.0, val)


func set_player_input(
	pid: int,
	move_x: float,
	posture_y: float,
	grab_just: bool,
	advance_or_sweep_just: bool,
	sub_just: bool,
	standup_just: bool
) -> void:
	if pid != 1 and pid != 2:
		return
	var entry: Dictionary = _inputs[pid]
	entry["mx"] = clampf(move_x, -1.0, 1.0)
	entry["py"] = clampf(posture_y, -1.0, 1.0)
	entry["grab"] = grab_just
	entry["adv"] = bool(entry["adv"]) or advance_or_sweep_just
	entry["sub"] = bool(entry["sub"]) or sub_just
	entry["stand"] = bool(entry["stand"]) or standup_just


func can_attempt_submission(pid: int) -> bool:
	if not active or pid != top_id:
		return false
	if position_id == POS_MOUNT or position_id == POS_BACK_CONTROL:
		return control_progress >= 0.25
	if position_id == POS_CLOSED_GUARD:
		return control_progress >= 0.30
	return control_progress >= 0.45


func can_stand_up(pid: int) -> bool:
	return active and pid == bottom_id and position_id == POS_CLOSED_GUARD and control_progress <= -0.25 and get_stamina(pid) >= STANDUP_COST


func step(delta: float) -> void:
	if not active:
		return

	struggle_phase += delta
	stalling_timer += delta
	_p1_cd = maxf(0.0, _p1_cd - delta)
	_p2_cd = maxf(0.0, _p2_cd - delta)
	frame_flash = maxf(0.0, frame_flash - delta)
	advance_flash = maxf(0.0, advance_flash - delta)
	sweep_flash = maxf(0.0, sweep_flash - delta)

	p1_stamina = minf(100.0, p1_stamina + STAMINA_REGEN * delta)
	p2_stamina = minf(100.0, p2_stamina + STAMINA_REGEN * delta)

	var top_in: Dictionary = _inputs[top_id]
	var bot_in: Dictionary = _inputs[bottom_id]
	var top_grab: bool = bool(top_in["grab"])
	var top_adv: bool = bool(top_in["adv"])
	var top_sub: bool = bool(top_in["sub"])
	var bot_posture: float = float(bot_in["py"])
	var bot_adv: bool = bool(bot_in["adv"])
	var bot_stand: bool = bool(bot_in["stand"])
	top_in["adv"] = false
	top_in["sub"] = false
	bot_in["adv"] = false
	bot_in["stand"] = false

	# Top pressure (J/U)
	top_move_x = float(top_in["mx"])
	bottom_move_x = float(bot_in["mx"])
	bottom_framing = bot_posture > 0.35
	top_pressuring = top_grab and get_stamina(top_id) > 6.0 and top_transition_timer <= 0.0
	if top_pressuring:
		_set_stamina(top_id, get_stamina(top_id) - PRESSURE_COST_PER_SEC * delta)
		var rate: float = 0.68 if attire_mode == "gi" else 0.55
		if bottom_framing:
			rate *= 0.55
		control_progress = minf(0.95, control_progress + rate * delta)

	# Bottom framing tracks active pass window
	if top_transition_timer > 0.0 and bot_posture > 0.35:
		_bottom_framed_during_pass = true

	# Start top advance / pass (K/I)
	if top_adv and _get_cd(top_id) <= 0.0 and top_transition_timer <= 0.0 and get_stamina(top_id) >= ADVANCE_COST:
		_set_stamina(top_id, get_stamina(top_id) - ADVANCE_COST)
		_set_cd(top_id, ACTION_COOLDOWN)
		top_transition_timer = TRANSITION_DURATION
		_bottom_framed_during_pass = bot_posture > 0.35

	# Start bottom sweep / escape (K/I)
	if bot_adv and _get_cd(bottom_id) <= 0.0 and bottom_transition_timer <= 0.0 and get_stamina(bottom_id) >= ADVANCE_COST:
		_set_stamina(bottom_id, get_stamina(bottom_id) - ADVANCE_COST)
		_set_cd(bottom_id, ACTION_COOLDOWN)
		bottom_transition_timer = TRANSITION_DURATION

	# Top submission hook (L/O)
	if top_sub and can_attempt_submission(top_id):
		var sub_id: String = select_submission(position_id, attire_mode)
		stalling_timer = maxf(0.0, stalling_timer - 1.5)
		submission_window_triggered.emit(top_id, bottom_id, sub_id)

	# Bottom stand-up (H/P)
	if bot_stand and can_stand_up(bottom_id):
		_set_stamina(bottom_id, get_stamina(bottom_id) - STANDUP_COST)
		active = false
		stand_up_requested.emit(bottom_id)
		return

	# Resolve top transition window
	if top_transition_timer > 0.0:
		top_transition_timer -= delta
		if top_transition_timer <= 0.0:
			_resolve_top_advance()

	# Resolve bottom sweep/escape window
	if bottom_transition_timer > 0.0:
		bottom_transition_timer -= delta
		if bottom_transition_timer <= 0.0:
			_resolve_bottom_action(top_grab)

	# Gentle drift back toward 0 when completely idle
	if not top_grab and top_transition_timer <= 0.0 and bottom_transition_timer <= 0.0:
		control_progress = move_toward(control_progress, 0.0, 0.08 * delta)

	top_transition_ratio = clampf(1.0 - top_transition_timer / TRANSITION_DURATION, 0.0, 1.0) if top_transition_timer > 0.0 else 0.0
	bottom_transition_ratio = clampf(1.0 - bottom_transition_timer / TRANSITION_DURATION, 0.0, 1.0) if bottom_transition_timer > 0.0 else 0.0

	if stalling_timer >= STALLING_LIMIT:
		active = false
		stalling_mate.emit()


func _resolve_top_advance() -> void:
	if _bottom_framed_during_pass:
		_bottom_framed_during_pass = false
		_set_stamina(top_id, get_stamina(top_id) - FRAME_BLOCK_PENALTY)
		control_progress = clampf(control_progress - 0.28, -1.0, 1.0)
		frame_flash = 0.44
		frame_blocked.emit(bottom_id, top_id)
		return

	var boost: float = 0.78 if attire_mode == "gi" else 0.72
	control_progress = clampf(control_progress + boost, -1.0, 1.0)
	if control_progress >= 1.0:
		advance_position()


func _resolve_bottom_action(top_pressuring: bool) -> void:
	var push: float
	if top_pressuring:
		push = 0.36 if attire_mode == "gi" else 0.42
	else:
		push = 0.74
	control_progress = clampf(control_progress - push, -1.0, 1.0)
	if control_progress <= -1.0:
		trigger_bottom_reversal()


func advance_position() -> void:
	stalling_timer = 0.0
	advance_flash = 0.45
	if position_id == POS_CLOSED_GUARD:
		position_id = POS_SIDE_CONTROL
		control_progress = 0.0
		position_changed.emit(position_id, top_id, bottom_id, PTS_GUARD_PASS, "Pasaje de Guardia")
	elif position_id == POS_SIDE_CONTROL:
		position_id = POS_MOUNT
		control_progress = 0.0
		position_changed.emit(position_id, top_id, bottom_id, PTS_MOUNT, "Montada")
	elif position_id == POS_MOUNT:
		position_id = POS_BACK_CONTROL
		control_progress = 0.0
		position_changed.emit(position_id, top_id, bottom_id, PTS_BACK, "Toma de Espalda")
	else:
		control_progress = 0.65
		position_changed.emit(position_id, top_id, bottom_id, 0, "Control de Espalda")


func trigger_bottom_reversal() -> void:
	stalling_timer = 0.0
	sweep_flash = 0.50
	if position_id == POS_CLOSED_GUARD:
		var old_top: int = top_id
		top_id = bottom_id
		bottom_id = old_top
		position_id = POS_SIDE_CONTROL
		control_progress = 0.0
		sweep_completed.emit(top_id, bottom_id)
		position_changed.emit(position_id, top_id, bottom_id, PTS_SWEEP, "Barrido")
		return

	if position_id == POS_BACK_CONTROL:
		position_id = POS_MOUNT
	elif position_id == POS_MOUNT:
		position_id = POS_SIDE_CONTROL
	else:
		position_id = POS_CLOSED_GUARD
	control_progress = -0.15
	escape_completed.emit(bottom_id, position_id)
	position_changed.emit(position_id, top_id, bottom_id, 0, "Escape")
