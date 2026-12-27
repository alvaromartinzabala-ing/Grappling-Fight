class_name GroundController
extends RefCounted

signal position_changed(new_pos: String, top_id: int, bottom_id: int, pts: int, reason: String)
signal frame_blocked(defender_id: int, attacker_id: int)
signal sweep_completed(new_top_id: int, new_bottom_id: int)
signal escape_completed(escaper_id: int, new_pos: String)
signal submission_window_triggered(attacker_id: int, defender_id: int, sub_id: String)
signal submission_completed(attacker_id: int, defender_id: int, sub_id: String)
signal submission_escaped(defender_id: int, attacker_id: int, sub_id: String)
signal pin_count_tick(count: int)
signal pin_completed(top_id: int, bottom_id: int)
signal stand_up_requested(player_id: int)
signal stalling_mate()

const POS_CLOSED_GUARD: String = "closed_guard"
const POS_SIDE_CONTROL: String = "side_control"
const POS_MOUNT: String = "mount"
const POS_BACK_CONTROL: String = "back_control"

const SUB_RNC: String = "rear_naked_choke"
const SUB_COLLAR: String = "collar_choke"
const SUB_ARMBAR: String = "armbar"
const SUB_GUILLOTINE: String = "guillotine"
const SUB_TRIANGLE: String = "triangle"

const TRANSITION_DURATION: float = 0.42
const ADVANCE_COST: float = 22.0
const PRESSURE_COST_PER_SEC: float = 11.0
const FRAME_BLOCK_PENALTY: float = 14.0
const STANDUP_COST: float = 20.0
const ACTION_COOLDOWN: float = 0.32
const STALLING_LIMIT: float = 9.0
const STAMINA_REGEN: float = 16.0

const SUB_START_PROGRESS: float = 0.28
const SUB_ENTRY_COST: float = 16.0
const SUB_SQUEEZE_DRAIN: float = 16.0
const SUB_ESCAPE_COST: float = 18.0
const SUB_ESCAPE_COOLDOWN: float = 0.65

const PIN_DURATION: float = 2.2
const PIN_TICK_1: float = 0.75
const PIN_TICK_2: float = 1.50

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
var wrestling_singlet: bool = false
var submissions_allowed: bool = true
var pin_enabled: bool = false
var pin_timer: float = 0.0
var _pin_ticks_sent: int = 0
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

var sub_active: bool = false
var sub_id: String = ""
var sub_attacker_id: int = 1
var sub_defender_id: int = 2
var sub_progress: float = 0.0
var sub_sweet_pos: float = 0.0
var sub_attacker_cursor: float = 0.0
var sub_defender_cursor: float = 0.0
var sub_escape_flash: float = 0.0
var _sub_sweet_phase: float = 0.0
var _sub_escape_cd: float = 0.0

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


static func get_submission_label(sid: String) -> String:
	if sid == SUB_RNC:
		return "MATALEÓN"
	if sid == SUB_ARMBAR:
		return "ARMBAR"
	if sid == SUB_GUILLOTINE:
		return "GUILLOTINA"
	if sid == SUB_TRIANGLE:
		return "TRIÁNGULO"
	if sid == SUB_COLLAR:
		return "COLLAR CHOKE"
	return sid.to_upper()


static func select_submission(pos: String, attire: String, attacker_is_bottom: bool = false) -> String:
	if attacker_is_bottom and pos == POS_CLOSED_GUARD:
		return SUB_TRIANGLE
	if pos == POS_BACK_CONTROL:
		return SUB_COLLAR if attire == "gi" else SUB_RNC
	if pos == POS_MOUNT:
		return SUB_ARMBAR
	if pos == POS_SIDE_CONTROL:
		return SUB_COLLAR if attire == "gi" else SUB_ARMBAR
	return SUB_GUILLOTINE


func _init() -> void:
	_clear_inputs()


func _clear_inputs() -> void:
	_inputs = {
		1: {"mx": 0.0, "py": 0.0, "grab": false, "adv": false, "sub": false, "stand": false},
		2: {"mx": 0.0, "py": 0.0, "grab": false, "adv": false, "sub": false, "stand": false},
	}


func start(initial_top_id: int, world_x: float, attire: String, s1: float, s2: float, initial_pos: String = POS_CLOSED_GUARD) -> void:
	active = true
	position_id = initial_pos
	top_id = 1 if initial_top_id == 1 else 2
	bottom_id = 2 if top_id == 1 else 1
	origin_x = clampf(world_x, -320.0, 320.0)
	attire_mode = "nogi" if attire == "nogi" else "gi"
	p1_stamina = clampf(s1, 0.0, 100.0)
	p2_stamina = clampf(s2, 0.0, 100.0)
	control_progress = 0.0
	stalling_timer = 0.0
	pin_timer = 0.0
	_pin_ticks_sent = 0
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
	sub_active = false
	sub_id = ""
	sub_progress = 0.0
	sub_sweet_pos = 0.0
	sub_attacker_cursor = 0.0
	sub_defender_cursor = 0.0
	sub_escape_flash = 0.0
	_sub_sweet_phase = 0.0
	_sub_escape_cd = 0.0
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
	sub_active = false
	sub_id = ""
	sub_progress = 0.0
	pin_timer = 0.0
	_pin_ticks_sent = 0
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
	entry["sub"] = sub_just
	entry["stand"] = bool(entry["stand"]) or standup_just


func can_attempt_submission(pid: int) -> bool:
	if not active or not submissions_allowed or sub_active or get_stamina(pid) < SUB_ENTRY_COST + 6.0:
		return false
	if pid == top_id:
		if position_id == POS_MOUNT or position_id == POS_BACK_CONTROL:
			return control_progress >= 0.25
		if position_id == POS_CLOSED_GUARD:
			return control_progress >= 0.30
		return control_progress >= 0.45
	if pid == bottom_id and position_id == POS_CLOSED_GUARD and control_progress <= -0.35:
		return true
	return false


func can_stand_up(pid: int) -> bool:
	if not active or sub_active or pid != bottom_id or get_stamina(pid) < STANDUP_COST:
		return false
	if position_id == POS_CLOSED_GUARD and control_progress <= -0.25:
		return true
	if pin_enabled and position_id == POS_SIDE_CONTROL and control_progress <= -0.15:
		return true
	return false


func step(delta: float) -> void:
	if not active:
		return

	struggle_phase += delta
	_p1_cd = maxf(0.0, _p1_cd - delta)
	_p2_cd = maxf(0.0, _p2_cd - delta)
	frame_flash = maxf(0.0, frame_flash - delta)
	advance_flash = maxf(0.0, advance_flash - delta)
	sweep_flash = maxf(0.0, sweep_flash - delta)
	sub_escape_flash = maxf(0.0, sub_escape_flash - delta)

	if sub_active:
		_step_submission(delta)
		return

	if not (pin_enabled and pin_timer > 0.0):
		stalling_timer += delta
	p1_stamina = minf(100.0, p1_stamina + STAMINA_REGEN * delta)
	p2_stamina = minf(100.0, p2_stamina + STAMINA_REGEN * delta)

	var top_in: Dictionary = _inputs[top_id]
	var bot_in: Dictionary = _inputs[bottom_id]
	var top_grab: bool = bool(top_in["grab"])
	var top_adv: bool = bool(top_in["adv"])
	var top_sub: bool = bool(top_in["sub"])
	var bot_posture: float = float(bot_in["py"])
	var bot_adv: bool = bool(bot_in["adv"])
	var bot_sub: bool = bool(bot_in["sub"])
	var bot_stand: bool = bool(bot_in["stand"])
	top_in["adv"] = false
	top_in["sub"] = false
	bot_in["adv"] = false
	bot_in["sub"] = false
	bot_in["stand"] = false

	top_move_x = float(top_in["mx"])
	bottom_move_x = float(bot_in["mx"])
	bottom_framing = bot_posture > 0.35
	var top_pin_press: bool = pin_enabled and top_sub and not top_grab
	top_pressuring = (top_grab or top_pin_press) and get_stamina(top_id) > 6.0 and top_transition_timer <= 0.0
	if top_pressuring:
		_set_stamina(top_id, get_stamina(top_id) - PRESSURE_COST_PER_SEC * delta)
		var rate: float = 0.68 if attire_mode == "gi" else 0.55
		if bottom_framing:
			rate *= 0.55
		control_progress = minf(0.95, control_progress + rate * delta)

	if pin_enabled:
		if _step_pin(delta, top_pressuring):
			return

	if top_transition_timer > 0.0 and bot_posture > 0.35:
		_bottom_framed_during_pass = true

	if top_adv and _get_cd(top_id) <= 0.0 and top_transition_timer <= 0.0 and get_stamina(top_id) >= ADVANCE_COST:
		_set_stamina(top_id, get_stamina(top_id) - ADVANCE_COST)
		_set_cd(top_id, ACTION_COOLDOWN)
		top_transition_timer = TRANSITION_DURATION
		_bottom_framed_during_pass = bot_posture > 0.35

	if bot_adv and _get_cd(bottom_id) <= 0.0 and bottom_transition_timer <= 0.0 and get_stamina(bottom_id) >= ADVANCE_COST:
		_set_stamina(bottom_id, get_stamina(bottom_id) - ADVANCE_COST)
		_set_cd(bottom_id, ACTION_COOLDOWN)
		bottom_transition_timer = TRANSITION_DURATION

	if top_sub and can_attempt_submission(top_id):
		_start_submission(top_id, bottom_id, select_submission(position_id, attire_mode, false))
		return
	if bot_sub and can_attempt_submission(bottom_id):
		_start_submission(bottom_id, top_id, select_submission(position_id, attire_mode, true))
		return

	if bot_stand and can_stand_up(bottom_id):
		_set_stamina(bottom_id, get_stamina(bottom_id) - STANDUP_COST)
		active = false
		stand_up_requested.emit(bottom_id)
		return

	if top_transition_timer > 0.0:
		top_transition_timer -= delta
		if top_transition_timer <= 0.0:
			_resolve_top_advance()

	if bottom_transition_timer > 0.0:
		bottom_transition_timer -= delta
		if bottom_transition_timer <= 0.0:
			_resolve_bottom_action(top_pressuring)

	if not top_pressuring and top_transition_timer <= 0.0 and bottom_transition_timer <= 0.0:
		control_progress = move_toward(control_progress, 0.0, 0.08 * delta)

	top_transition_ratio = clampf(1.0 - top_transition_timer / TRANSITION_DURATION, 0.0, 1.0) if top_transition_timer > 0.0 else 0.0
	bottom_transition_ratio = clampf(1.0 - bottom_transition_timer / TRANSITION_DURATION, 0.0, 1.0) if bottom_transition_timer > 0.0 else 0.0

	if stalling_timer >= STALLING_LIMIT:
		active = false
		stalling_mate.emit()


func _start_submission(attacker_id: int, defender_id: int, sid: String) -> void:
	if not submissions_allowed:
		return
	_set_stamina(attacker_id, get_stamina(attacker_id) - SUB_ENTRY_COST)
	sub_active = true
	sub_id = sid
	sub_attacker_id = attacker_id
	sub_defender_id = defender_id
	sub_progress = SUB_START_PROGRESS
	_sub_sweet_phase = 0.0
	sub_sweet_pos = 0.0
	sub_attacker_cursor = 0.0
	sub_defender_cursor = 0.45
	_sub_escape_cd = 0.0
	top_transition_timer = 0.0
	bottom_transition_timer = 0.0
	top_transition_ratio = 0.0
	bottom_transition_ratio = 0.0
	stalling_timer = 0.0
	_clear_inputs()
	submission_window_triggered.emit(attacker_id, defender_id, sid)


func _step_submission(delta: float) -> void:
	_sub_escape_cd = maxf(0.0, _sub_escape_cd - delta)
	var att_in: Dictionary = _inputs[sub_attacker_id]
	var def_in: Dictionary = _inputs[sub_defender_id]
	var att_mx: float = float(att_in["mx"])
	var def_mx: float = float(def_in["mx"])
	var att_squeeze: bool = bool(att_in["grab"]) or bool(att_in["sub"])
	var def_posture: float = float(def_in["py"])
	var def_escape: bool = bool(def_in["adv"])
	def_in["adv"] = false
	att_in["adv"] = false
	att_in["stand"] = false
	def_in["stand"] = false

	var is_collar: bool = sub_id == SUB_COLLAR and attire_mode == "gi"
	_sub_sweet_phase += delta * (1.42 if is_collar else 1.65)
	sub_sweet_pos = sin(_sub_sweet_phase) * 0.72
	sub_attacker_cursor = clampf(sub_attacker_cursor + att_mx * 1.95 * delta, -1.0, 1.0)
	sub_defender_cursor = clampf(sub_defender_cursor + def_mx * 1.95 * delta, -1.0, 1.0)

	var att_stam: float = get_stamina(sub_attacker_id)
	var def_stam: float = get_stamina(sub_defender_id)
	var align: float = clampf(1.0 - absf(sub_attacker_cursor - sub_sweet_pos) / 0.55, 0.0, 1.0)
	var angle_break: float = clampf(absf(sub_defender_cursor - sub_sweet_pos) / 1.15, 0.0, 1.0)

	if att_squeeze and att_stam > 2.0:
		var drain_mult: float = 0.85 if is_collar else 1.0
		att_stam = maxf(0.0, att_stam - SUB_SQUEEZE_DRAIN * drain_mult * delta)
		_set_stamina(sub_attacker_id, att_stam)
		var stam_adv: float = clampf(1.0 + (att_stam - def_stam) / 100.0 * 0.25, 0.72, 1.32)
		var collar_bonus: float = 0.06 if is_collar else 0.0
		sub_progress += ((0.14 + align * 0.54) * stam_adv + collar_bonus) * delta
	else:
		var decay: float = 0.11 if is_collar else 0.16
		sub_progress -= decay * delta
		att_stam = minf(100.0, att_stam + 6.0 * delta)
		_set_stamina(sub_attacker_id, att_stam)

	if def_posture > 0.35 and def_stam > 4.0:
		def_stam = maxf(0.0, def_stam - 6.0 * delta)
		_set_stamina(sub_defender_id, def_stam)
		sub_progress -= (0.14 + angle_break * 0.24) * delta
	else:
		def_stam = minf(100.0, def_stam + 8.0 * delta)
		_set_stamina(sub_defender_id, def_stam)

	if def_escape and _sub_escape_cd <= 0.0 and def_stam >= SUB_ESCAPE_COST:
		_sub_escape_cd = SUB_ESCAPE_COOLDOWN
		def_stam = maxf(0.0, def_stam - SUB_ESCAPE_COST)
		_set_stamina(sub_defender_id, def_stam)
		sub_progress -= 0.24 + angle_break * 0.14
		sub_escape_flash = 0.36

	sub_progress = clampf(sub_progress, 0.0, 1.0)
	if sub_progress >= 1.0:
		var a_win: int = sub_attacker_id
		var d_lose: int = sub_defender_id
		var sid_win: String = sub_id
		sub_active = false
		active = false
		_clear_inputs()
		submission_completed.emit(a_win, d_lose, sid_win)
	elif sub_progress <= 0.0 or att_stam <= 2.0:
		var a_fail: int = sub_attacker_id
		var d_esc: int = sub_defender_id
		var sid_esc: String = sub_id
		sub_active = false
		sub_id = ""
		sub_progress = 0.0
		var penalty_dir: float = -1.0 if a_fail == top_id else 1.0
		control_progress = clampf(control_progress + penalty_dir * 0.35, -1.0, 1.0)
		_clear_inputs()
		submission_escaped.emit(d_esc, a_fail, sid_esc)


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


func _step_pin(delta: float, top_holding: bool) -> bool:
	var valid_pos: bool = position_id == POS_SIDE_CONTROL or position_id == POS_MOUNT
	if not valid_pos or control_progress < 0.40:
		pin_timer = 0.0
		_pin_ticks_sent = 0
		return false
	if control_progress >= 0.55 and top_holding:
		pin_timer += delta
	else:
		pin_timer = maxf(0.0, pin_timer - 1.2 * delta)
	if bottom_framing:
		pin_timer = maxf(0.0, pin_timer - 0.65 * delta)
	if pin_timer < PIN_TICK_1:
		_pin_ticks_sent = 0
	elif pin_timer >= PIN_TICK_1 and _pin_ticks_sent < 1:
		_pin_ticks_sent = 1
		pin_count_tick.emit(1)
	elif pin_timer >= PIN_TICK_2 and _pin_ticks_sent < 2:
		_pin_ticks_sent = 2
		pin_count_tick.emit(2)
	if pin_timer >= PIN_DURATION:
		var t_win: int = top_id
		var b_lose: int = bottom_id
		pin_timer = PIN_DURATION
		active = false
		pin_completed.emit(t_win, b_lose)
		return true
	return false


func _resolve_bottom_action(top_pressuring_now: bool) -> void:
	if pin_enabled:
		pin_timer = maxf(0.0, pin_timer - 0.90)
	var push: float
	if top_pressuring_now:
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
