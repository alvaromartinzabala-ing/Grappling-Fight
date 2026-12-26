class_name Judoka
extends Node2D

signal impact_reported(judoka_id: int, impact_speed: float, back_dot: float, body_part: String)
signal grip_changed(judoka_id: int, active: bool)
signal throw_executed(judoka_id: int, technique: String, power: float)

const GRAVITY_VAL: float = 980.0
const TARGET_TORSO_Y: float = -96.0
const WALK_SPEED: float = 195.0
const WALK_FORCE: float = 5400.0
const MAX_STAMINA: float = 100.0
const STAMINA_REGEN: float = 22.0
const GRAB_RANGE: float = 140.0
const GRIP_BREAK_DIST: float = 200.0
const THROW_RANGE: float = 182.0
const SEOI_COST: float = 30.0
const OSOTO_COST: float = 26.0
const SEOI_COOLDOWN: float = 0.72
const OSOTO_COOLDOWN: float = 0.68

const KP_HEIGHT: float = 2500.0
const KD_HEIGHT: float = 220.0
const MAX_UP_FORCE: float = 23000.0
const KP_TORSO: float = 285000.0
const KD_TORSO: float = 46000.0
const MAX_TORSO_TORQUE: float = 460000.0
const KP_LEG: float = 115000.0
const KD_LEG: float = 19000.0
const MAX_LEG_TORQUE: float = 240000.0
const KP_ARM: float = 44000.0
const KD_ARM: float = 7200.0
const MAX_ARM_TORQUE: float = 95000.0
const KP_HEAD: float = 36000.0
const KD_HEAD: float = 7500.0
const MAX_HEAD_TORQUE: float = 65000.0
const MAX_LINEAR_SPEED: float = 620.0
const MAX_ANGULAR_SPEED: float = 11.0
const MAX_JOINT_DRIFT: float = 6.0
const GRIP_STIFFNESS: float = 22.0
const GRIP_DAMPING: float = 6.0
const GRIP_REST_LEN: float = 22.0

const TORSO_NECK_LOCAL: Vector2 = Vector2(0.0, -36.0)
const HEAD_NECK_LOCAL: Vector2 = Vector2(0.0, 16.0)
const LIMB_HIP_LOCAL: Vector2 = Vector2(0.0, -32.0)
const LIMB_SHOULDER_LOCAL: Vector2 = Vector2(0.0, -22.0)

@export var judoka_id: int = 1
@export var facing: int = 1

@onready var torso: RigidBody2D = $Torso
@onready var head: RigidBody2D = $Head
@onready var front_arm: RigidBody2D = $FrontArm
@onready var back_arm: RigidBody2D = $BackArm
@onready var front_leg: RigidBody2D = $FrontLeg
@onready var back_leg: RigidBody2D = $BackLeg
@onready var neck_joint: PinJoint2D = $NeckJoint
@onready var front_hip_joint: PinJoint2D = $FrontHipJoint
@onready var back_hip_joint: PinJoint2D = $BackHipJoint
@onready var front_shoulder_joint: PinJoint2D = $FrontShoulderJoint
@onready var back_shoulder_joint: PinJoint2D = $BackShoulderJoint

var opponent: Judoka
var joint_container: Node2D
var _spawn_facing: int = 1

var move_input: float = 0.0
var posture_input: float = 0.0
var _grab_queued: bool = false
var _seoi_queued: bool = false
var _osoto_queued: bool = false

var stamina: float = MAX_STAMINA
var kuzushi: float = 0.0
var throw_cooldown: float = 0.0
var stun_timer: float = 0.0
var _throw_pass_timer: float = 0.0
var action_timer: float = 0.0
var active_technique: String = ""
var walk_phase: float = 0.0
var age_timer: float = 0.0
var impact_debounce: float = 0.0
var grip_break_flash: float = 0.0
var last_torso_vel: Vector2 = Vector2.ZERO
var last_head_vel: Vector2 = Vector2.ZERO

var is_gripping: bool = false
var _grip_joint: DampedSpringJoint2D
var _controls_enabled: bool = true

var _gi_main: Color = Color("f5f2ea")
var _gi_shade: Color = Color("d8d1c0")
var _gi_lapel: Color = Color("bdb49f")
var _belt_color: Color = Color("1f1d1a")
var _skin_color: Color = Color("e3b992")
var _skin_shade: Color = Color("c99870")
var _hair_color: Color = Color("221c18")

var _belt_sway: float = 0.0


func _ready() -> void:
	_spawn_facing = 1 if facing >= 0 else -1
	facing = _spawn_facing
	_setup_palette()
	_configure_collision_layers()
	_wire_part_drawers()
	_setup_contact_monitors()
	_bind_skeleton_once()


func _setup_palette() -> void:
	if judoka_id == 1:
		_gi_main = Color("f5f2ea")
		_gi_shade = Color("dad2c0")
		_gi_lapel = Color("bfb5a0")
	else:
		_gi_main = Color("2859ad")
		_gi_shade = Color("1c4282")
		_gi_lapel = Color("143061")


func _get_all_parts() -> Array[RigidBody2D]:
	return [torso, head, front_arm, back_arm, front_leg, back_leg]


func _configure_collision_layers() -> void:
	var own_layer: int = 2 if judoka_id == 1 else 4
	var mask: int = 1 if _throw_pass_timer > 0.0 else (1 | (4 if judoka_id == 1 else 2))
	for body: RigidBody2D in _get_all_parts():
		body.collision_layer = own_layer
		body.collision_mask = mask
		body.gravity_scale = 1.0
		body.can_sleep = false


func _set_throw_passthrough(duration: float) -> void:
	_throw_pass_timer = maxf(_throw_pass_timer, duration)
	for body: RigidBody2D in _get_all_parts():
		body.collision_mask = 1


func _setup_contact_monitors() -> void:
	torso.contact_monitor = true
	torso.max_contacts_reported = 6
	if not torso.body_entered.is_connected(_on_torso_body_entered):
		torso.body_entered.connect(_on_torso_body_entered)
	head.contact_monitor = true
	head.max_contacts_reported = 4
	if not head.body_entered.is_connected(_on_head_body_entered):
		head.body_entered.connect(_on_head_body_entered)


func _wire_part_drawers() -> void:
	_attach_drawer(back_arm, -2, _draw_arm.bind(back_arm, true))
	_attach_drawer(back_leg, -1, _draw_leg.bind(back_leg, true))
	_attach_drawer(torso, 0, _draw_torso)
	_attach_drawer(head, 1, _draw_head)
	_attach_drawer(front_leg, 2, _draw_leg.bind(front_leg, false))
	_attach_drawer(front_arm, 3, _draw_arm.bind(front_arm, false))


func _attach_drawer(body: RigidBody2D, z_ord: int, draw_fn: Callable) -> void:
	var existing: Node = body.get_node_or_null("Visual")
	if existing != null:
		existing.queue_free()
	var drawer := Node2D.new()
	drawer.name = "Visual"
	drawer.z_index = z_ord
	drawer.draw.connect(draw_fn)
	body.add_child(drawer)


func _bind_skeleton_once() -> void:
	var f: float = float(_spawn_facing)
	torso.position = Vector2(0.0, -96.0)
	head.position = Vector2(0.0, -148.0)
	front_leg.position = Vector2(f * 10.0, -36.0)
	back_leg.position = Vector2(-f * 10.0, -36.0)
	front_arm.position = Vector2(f * 9.0, -96.0)
	back_arm.position = Vector2(-f * 7.0, -96.0)

	for body: RigidBody2D in _get_all_parts():
		body.rotation = 0.0
		body.linear_velocity = Vector2.ZERO
		body.angular_velocity = 0.0
		body.sleeping = false

	_bind_pin(neck_joint, torso, head, Vector2(0.0, -132.0))
	_bind_pin(front_hip_joint, torso, front_leg, Vector2(f * 10.0, -68.0))
	_bind_pin(back_hip_joint, torso, back_leg, Vector2(-f * 10.0, -68.0))
	_bind_pin(front_shoulder_joint, torso, front_arm, Vector2(f * 9.0, -118.0))
	_bind_pin(back_shoulder_joint, torso, back_arm, Vector2(-f * 7.0, -118.0))


func _bind_pin(pin: PinJoint2D, body_a: RigidBody2D, body_b: RigidBody2D, local_pos: Vector2) -> void:
	pin.position = local_pos
	pin.softness = 0.0
	pin.bias = 0.65
	pin.disable_collision = true
	pin.node_a = body_a.get_path()
	pin.node_b = body_b.get_path()


func _get_all_pins() -> Array[PinJoint2D]:
	return [neck_joint, front_hip_joint, back_hip_joint, front_shoulder_joint, back_shoulder_joint]


func prepare_for_removal() -> void:
	set_controls_enabled(false)
	release_grip(false)
	for pin: PinJoint2D in _get_all_pins():
		if pin != null and is_instance_valid(pin):
			pin.node_a = NodePath()
			pin.node_b = NodePath()
	for body: RigidBody2D in _get_all_parts():
		if body != null and is_instance_valid(body):
			body.collision_layer = 0
			body.collision_mask = 0
			body.linear_velocity = Vector2.ZERO
			body.angular_velocity = 0.0
			body.freeze = true
	opponent = null
	joint_container = null


func get_joint_deviations() -> Dictionary:
	var f: float = float(_spawn_facing)
	return {
		"head": torso.to_global(TORSO_NECK_LOCAL).distance_to(head.to_global(HEAD_NECK_LOCAL)),
		"front_arm": torso.to_global(Vector2(f * 9.0, -22.0)).distance_to(front_arm.to_global(LIMB_SHOULDER_LOCAL)),
		"back_arm": torso.to_global(Vector2(-f * 7.0, -22.0)).distance_to(back_arm.to_global(LIMB_SHOULDER_LOCAL)),
		"front_leg": torso.to_global(Vector2(f * 10.0, 28.0)).distance_to(front_leg.to_global(LIMB_HIP_LOCAL)),
		"back_leg": torso.to_global(Vector2(-f * 10.0, 28.0)).distance_to(back_leg.to_global(LIMB_HIP_LOCAL)),
	}


func get_max_joint_deviation() -> float:
	var devs: Dictionary = get_joint_deviations()
	var mx: float = 0.0
	for val: Variant in devs.values():
		mx = maxf(mx, float(val))
	return mx


func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled
	if not enabled:
		move_input = 0.0
		posture_input = 0.0
		_grab_queued = false
		_seoi_queued = false
		_osoto_queued = false


func set_input(move_x: float, posture_y: float, grab_just: bool, seoi_just: bool, osoto_just: bool) -> void:
	if not _controls_enabled:
		return
	move_input = clampf(move_x, -1.0, 1.0)
	posture_input = clampf(posture_y, -1.0, 1.0)
	if grab_just:
		_grab_queued = true
	if seoi_just:
		_seoi_queued = true
	if osoto_just:
		_osoto_queued = true


func get_back_dot() -> float:
	var back_vec: Vector2 = Vector2(-float(facing), 0.0).rotated(torso.rotation)
	return back_vec.dot(Vector2.DOWN)


func get_hand_world_pos() -> Vector2:
	return front_arm.to_global(Vector2(0.0, 24.0))


func get_lapel_world_pos() -> Vector2:
	return torso.to_global(Vector2(float(facing) * 14.0, -16.0))


func get_center_world_pos() -> Vector2:
	return torso.global_position


func _physics_process(delta: float) -> void:
	age_timer += delta
	if throw_cooldown > 0.0:
		throw_cooldown = maxf(0.0, throw_cooldown - delta)
	if stun_timer > 0.0:
		stun_timer = maxf(0.0, stun_timer - delta)
	if _throw_pass_timer > 0.0:
		_throw_pass_timer = maxf(0.0, _throw_pass_timer - delta)
		if _throw_pass_timer <= 0.0:
			var full_mask: int = 1 | (4 if judoka_id == 1 else 2)
			for body: RigidBody2D in _get_all_parts():
				body.collision_mask = full_mask
	if action_timer > 0.0:
		action_timer = maxf(0.0, action_timer - delta)
		if action_timer <= 0.0:
			active_technique = ""
	if impact_debounce > 0.0:
		impact_debounce = maxf(0.0, impact_debounce - delta)
	if grip_break_flash > 0.0:
		grip_break_flash = maxf(0.0, grip_break_flash - delta)

	stamina = minf(MAX_STAMINA, stamina + STAMINA_REGEN * delta)

	if opponent != null and stun_timer <= 0.0 and action_timer <= 0.0 and absf(torso.rotation) < 0.72:
		var dx: float = opponent.torso.global_position.x - torso.global_position.x
		if absf(dx) > 48.0:
			facing = 1 if dx >= 0.0 else -1

	_process_actions(delta)
	_update_kuzushi(delta)
	_update_grip(delta)
	_apply_balance_pd(delta)
	_enforce_safety_limits()

	last_torso_vel = torso.linear_velocity
	last_head_vel = head.linear_velocity
	_belt_sway = lerpf(_belt_sway, clampf(-torso.linear_velocity.x * 0.045, -18.0, 18.0), minf(1.0, delta * 9.0))
	_queue_redraw_all()


func _queue_redraw_all() -> void:
	for body: RigidBody2D in _get_all_parts():
		var vis: CanvasItem = body.get_node_or_null("Visual") as CanvasItem
		if vis != null:
			vis.queue_redraw()


func _process_actions(_delta: float) -> void:
	if _grab_queued:
		_grab_queued = false
		if stun_timer <= 0.0:
			_handle_grab_action()
	if _seoi_queued:
		_seoi_queued = false
		if stun_timer <= 0.0 and throw_cooldown <= 0.0:
			try_seoi_nage()
	if _osoto_queued:
		_osoto_queued = false
		if stun_timer <= 0.0 and throw_cooldown <= 0.0:
			try_osoto_gari()


func _handle_grab_action() -> void:
	if is_gripping:
		release_grip(true)
		return
	if opponent != null and opponent.is_gripping and move_input * float(-facing) > 0.2:
		opponent.release_grip(true)
		grip_break_flash = 0.28
		opponent.front_arm.apply_central_impulse(Vector2(float(-opponent.facing) * 260.0, -90.0))
		opponent.kuzushi = clampf(opponent.kuzushi - 0.16, -1.0, 1.0)
		return
	try_grab()


func try_grab() -> bool:
	if opponent == null or is_gripping or stun_timer > 0.0:
		return false
	var hand_pos: Vector2 = get_hand_world_pos()
	var lapel_pos: Vector2 = opponent.get_lapel_world_pos()
	var torso_dist: float = torso.global_position.distance_to(opponent.torso.global_position)
	if hand_pos.distance_to(lapel_pos) > GRAB_RANGE and torso_dist > GRAB_RANGE + 20.0:
		return false
	if joint_container == null:
		return false
	var joint := DampedSpringJoint2D.new()
	joint.name = "GripJoint_%d" % judoka_id
	joint.global_position = hand_pos
	var dir_vec: Vector2 = lapel_pos - hand_pos
	if dir_vec.length_squared() < 1.0:
		dir_vec = Vector2(float(facing), 0.0)
	joint.global_rotation = dir_vec.angle() - PI * 0.5
	joint.length = clampf(dir_vec.length(), GRIP_REST_LEN, GRAB_RANGE)
	joint.rest_length = GRIP_REST_LEN
	joint.stiffness = GRIP_STIFFNESS
	joint.damping = GRIP_DAMPING
	joint.disable_collision = true
	joint_container.add_child(joint)
	joint.node_a = front_arm.get_path()
	joint.node_b = opponent.torso.get_path()
	_grip_joint = joint
	is_gripping = true
	grip_changed.emit(judoka_id, true)
	return true


func release_grip(emit_evt: bool = true) -> void:
	if _grip_joint != null and is_instance_valid(_grip_joint):
		_grip_joint.node_a = NodePath()
		_grip_joint.node_b = NodePath()
		var p: Node = _grip_joint.get_parent()
		if p != null:
			p.remove_child(_grip_joint)
		_grip_joint.queue_free()
	_grip_joint = null
	var was_gripping: bool = is_gripping
	is_gripping = false
	if was_gripping and emit_evt:
		grip_changed.emit(judoka_id, false)


func _update_grip(delta: float) -> void:
	if not is_gripping:
		return
	if opponent == null or _grip_joint == null or not is_instance_valid(_grip_joint):
		release_grip(true)
		return
	var hand_pos: Vector2 = get_hand_world_pos()
	var lapel_pos: Vector2 = opponent.get_lapel_world_pos()
	var dist: float = hand_pos.distance_to(lapel_pos)
	if dist > GRIP_BREAK_DIST:
		release_grip(true)
		return
	var toward_me: Vector2 = (torso.global_position - opponent.torso.global_position).normalized()
	var pull_strength: float = move_input * float(-facing)
	if pull_strength > 0.2:
		opponent.torso.apply_central_force(toward_me * 1150.0 * pull_strength)
		opponent.kuzushi = clampf(opponent.kuzushi + 1.05 * pull_strength * delta, -1.0, 1.0)
	elif move_input * float(facing) > 0.2:
		var push_strength: float = move_input * float(facing)
		opponent.torso.apply_central_force(-toward_me * 1050.0 * push_strength)
		opponent.kuzushi = clampf(opponent.kuzushi - 1.10 * push_strength * delta, -1.0, 1.0)
	if posture_input > 0.25:
		opponent.kuzushi = clampf(opponent.kuzushi + 0.30 * signf(opponent.kuzushi if absf(opponent.kuzushi) > 0.05 else 1.0) * delta, -1.0, 1.0)


func _update_kuzushi(delta: float) -> void:
	var tilt_signal: float = sin(torso.rotation) * float(-facing)
	if absf(tilt_signal) > 0.16:
		kuzushi = clampf(kuzushi + tilt_signal * 0.65 * delta, -1.0, 1.0)
	else:
		var decay: float = 0.52 if not (opponent != null and opponent.is_gripping) else 0.28
		kuzushi = move_toward(kuzushi, 0.0, decay * delta)


func try_seoi_nage() -> bool:
	if opponent == null or stamina < SEOI_COST or throw_cooldown > 0.0:
		return false
	stamina -= SEOI_COST
	throw_cooldown = SEOI_COOLDOWN
	action_timer = 0.44
	active_technique = "seoi"
	torso.apply_central_impulse(Vector2(0.0, 420.0))
	torso.apply_torque_impulse(float(facing) * 3200.0)

	var dist: float = torso.global_position.distance_to(opponent.torso.global_position)
	var power: float = 0.0
	if dist <= THROW_RANGE:
		power = 0.68
		if is_gripping:
			power += 0.44
		if opponent.kuzushi > 0.18:
			power += opponent.kuzushi * 0.58
		if posture_input > 0.25:
			power += 0.18
		var f: float = float(facing)
		opponent.stun_timer = maxf(opponent.stun_timer, 1.20)
		opponent._set_throw_passthrough(0.45)
		opponent.kuzushi = 1.0
		opponent.release_grip(false)
		release_grip(false)
		var power_s: float = clampf(power, 0.55, 1.45)
		var base_dv := Vector2(-f * 360.0, -310.0) * power_s
		var torque_imp: float = clampf(-f * 6800.0 * power_s, -10500.0, 10500.0)
		opponent.torso.apply_central_impulse(base_dv * opponent.torso.mass)
		opponent.head.apply_central_impulse(base_dv * opponent.head.mass)
		opponent.front_arm.apply_central_impulse(base_dv * opponent.front_arm.mass)
		opponent.back_arm.apply_central_impulse(base_dv * opponent.back_arm.mass)
		opponent.front_leg.apply_central_impulse((base_dv + Vector2(f * 80.0, -55.0)) * opponent.front_leg.mass)
		opponent.back_leg.apply_central_impulse((base_dv + Vector2(f * 70.0, -50.0)) * opponent.back_leg.mass)
		opponent.torso.apply_torque_impulse(torque_imp)
		opponent.head.apply_torque_impulse(clampf(torque_imp * 0.14, -1800.0, 1800.0))
		opponent.front_leg.apply_torque_impulse(clampf(torque_imp * 0.22, -2600.0, 2600.0))
		opponent.back_leg.apply_torque_impulse(clampf(torque_imp * 0.18, -2200.0, 2200.0))
	throw_executed.emit(judoka_id, "seoi", power)
	return true


func try_osoto_gari() -> bool:
	if opponent == null or stamina < OSOTO_COST or throw_cooldown > 0.0:
		return false
	stamina -= OSOTO_COST
	throw_cooldown = OSOTO_COOLDOWN
	action_timer = 0.40
	active_technique = "osoto"
	var f: float = float(facing)
	torso.apply_central_impulse(Vector2(f * 520.0, -120.0))
	front_leg.apply_torque_impulse(-f * 6800.0)

	var dist: float = torso.global_position.distance_to(opponent.torso.global_position)
	var power: float = 0.0
	if dist <= THROW_RANGE + 10.0:
		power = 0.66
		if is_gripping:
			power += 0.40
		if opponent.kuzushi < -0.18:
			power += (-opponent.kuzushi) * 0.62
		if posture_input < -0.2:
			power += 0.14
		opponent.stun_timer = maxf(opponent.stun_timer, 1.05)
		opponent._set_throw_passthrough(0.32)
		opponent.kuzushi = -1.0
		opponent.release_grip(false)
		release_grip(false)
		var base_dv := Vector2(f * 340.0, -95.0) * clampf(power, 0.5, 1.5)
		var torque_imp: float = clampf(f * 4800.0 * power, -9000.0, 9000.0)
		opponent.torso.apply_central_impulse(base_dv * opponent.torso.mass)
		opponent.head.apply_central_impulse(base_dv * opponent.head.mass)
		opponent.front_arm.apply_central_impulse(base_dv * opponent.front_arm.mass)
		opponent.back_arm.apply_central_impulse(base_dv * opponent.back_arm.mass)
		opponent.front_leg.apply_central_impulse(Vector2(-f * 240.0, -210.0) * clampf(power, 0.5, 1.5) * opponent.front_leg.mass)
		opponent.back_leg.apply_central_impulse(Vector2(-f * 210.0, -190.0) * clampf(power, 0.5, 1.5) * opponent.back_leg.mass)
		opponent.torso.apply_torque_impulse(torque_imp)
		opponent.head.apply_torque_impulse(clampf(torque_imp * 0.12, -1200.0, 1200.0))
		opponent.front_leg.apply_torque_impulse(clampf(torque_imp * 0.24, -2200.0, 2200.0))
		opponent.back_leg.apply_torque_impulse(clampf(torque_imp * 0.20, -1800.0, 1800.0))
	throw_executed.emit(judoka_id, "osoto", power)
	return true


func _apply_balance_pd(delta: float) -> void:
	var tilt: float = absf(torso.rotation)
	var stun_mult: float = 0.10 if stun_timer > 0.0 else 1.0
	var tilt_mult: float = clampf(1.0 - maxf(0.0, tilt - 0.55) / 0.85, 0.0, 1.0)
	var kuzushi_mult: float = clampf(1.0 - absf(kuzushi) * 0.32, 0.55, 1.0)
	var posture_factor: float = stun_mult * tilt_mult * kuzushi_mult

	var foot_bottom: float = maxf(front_leg.global_position.y, back_leg.global_position.y) + 36.0
	var grounded: bool = foot_bottom >= -18.0

	var crouch_offset: float = posture_input * 18.0
	if active_technique == "seoi":
		crouch_offset = 30.0
	var target_y: float = TARGET_TORSO_Y + clampf(crouch_offset, -10.0, 32.0)

	if grounded and posture_factor > 0.05:
		var height_err: float = target_y - torso.global_position.y
		var fy: float = height_err * KP_HEIGHT - torso.linear_velocity.y * KD_HEIGHT
		fy = clampf(fy, -MAX_UP_FORCE, 5000.0) * posture_factor
		torso.apply_central_force(Vector2(0.0, fy))

		if absf(move_input) > 0.05:
			var desired_vx: float = move_input * WALK_SPEED * (0.72 if is_gripping else 1.0)
			var vx_err: float = desired_vx - torso.linear_velocity.x
			var fx: float = clampf(vx_err * 38.0, -WALK_FORCE, WALK_FORCE) * posture_factor
			torso.apply_central_force(Vector2(fx, 0.0))
			walk_phase += delta * (7.2 * absf(move_input)) * signf(move_input * float(facing))
		else:
			var fx_brake: float = clampf(-torso.linear_velocity.x * 22.0, -2400.0, 2400.0) * posture_factor
			torso.apply_central_force(Vector2(fx_brake, 0.0))
			walk_phase = lerpf(walk_phase, 0.0, minf(1.0, delta * 6.0))

	var f: float = float(facing)
	var target_torso_rot: float = move_input * 0.11 + kuzushi * -0.24 * f
	if active_technique == "seoi":
		target_torso_rot = f * 0.48
	elif active_technique == "osoto":
		target_torso_rot = f * 0.24
	var torso_err: float = wrapf(target_torso_rot - torso.rotation, -PI, PI)
	var torso_torque: float = clampf(
		torso_err * KP_TORSO - torso.angular_velocity * KD_TORSO,
		-MAX_TORSO_TORQUE,
		MAX_TORSO_TORQUE
	) * posture_factor
	torso.apply_torque(torso_torque)

	var head_err: float = wrapf(torso.rotation * 0.35 - head.rotation, -PI, PI)
	head.apply_torque(clampf(head_err * KP_HEAD - head.angular_velocity * KD_HEAD, -MAX_HEAD_TORQUE, MAX_HEAD_TORQUE) * maxf(0.18, posture_factor))

	var walk_swing: float = sin(walk_phase) * 0.30 if absf(move_input) > 0.05 else 0.0
	var front_leg_target: float = walk_swing
	var back_leg_target: float = -walk_swing
	if active_technique == "osoto":
		front_leg_target = -f * 0.92 if action_timer > 0.18 else f * 0.38
	elif active_technique == "seoi":
		front_leg_target = -f * 0.34
		back_leg_target = f * 0.34
	_apply_limb_pd(front_leg, front_leg_target, KP_LEG, KD_LEG, MAX_LEG_TORQUE, posture_factor)
	_apply_limb_pd(back_leg, back_leg_target, KP_LEG, KD_LEG, MAX_LEG_TORQUE, posture_factor)

	var front_arm_target: float = -f * 0.85 if is_gripping else -f * 0.52
	var back_arm_target: float = -f * 0.42
	if active_technique == "seoi":
		front_arm_target = -f * 1.85
		back_arm_target = -f * 1.65
	elif active_technique == "osoto":
		front_arm_target = -f * 1.25
		back_arm_target = -f * 0.95
	elif opponent != null and is_gripping:
		var aim_vec: Vector2 = opponent.get_lapel_world_pos() - front_arm.global_position
		front_arm_target = wrapf(aim_vec.angle() - PI * 0.5, -PI, PI)

	_apply_limb_pd(front_arm, front_arm_target, KP_ARM, KD_ARM, MAX_ARM_TORQUE, maxf(0.25, posture_factor))
	_apply_limb_pd(back_arm, back_arm_target, KP_ARM, KD_ARM, MAX_ARM_TORQUE, maxf(0.25, posture_factor))


func _apply_limb_pd(body: RigidBody2D, target_rot: float, kp: float, kd: float, max_t: float, factor: float) -> void:
	var err: float = wrapf(target_rot - body.rotation, -PI, PI)
	var tq: float = clampf(err * kp - body.angular_velocity * kd, -max_t, max_t) * factor
	body.apply_torque(tq)


func _enforce_safety_limits() -> void:
	for body: RigidBody2D in _get_all_parts():
		if body.linear_velocity.length() > MAX_LINEAR_SPEED:
			body.linear_velocity = body.linear_velocity.normalized() * MAX_LINEAR_SPEED
		body.angular_velocity = clampf(body.angular_velocity, -MAX_ANGULAR_SPEED, MAX_ANGULAR_SPEED)

	var f: float = float(_spawn_facing)
	_guard_joint_anchor(head, TORSO_NECK_LOCAL, HEAD_NECK_LOCAL)
	_guard_joint_anchor(front_arm, Vector2(f * 9.0, -22.0), LIMB_SHOULDER_LOCAL)
	_guard_joint_anchor(back_arm, Vector2(-f * 7.0, -22.0), LIMB_SHOULDER_LOCAL)
	_guard_joint_anchor(front_leg, Vector2(f * 10.0, 28.0), LIMB_HIP_LOCAL)
	_guard_joint_anchor(back_leg, Vector2(-f * 10.0, 28.0), LIMB_HIP_LOCAL)


func _guard_joint_anchor(limb: RigidBody2D, torso_local: Vector2, limb_local: Vector2) -> void:
	var torso_anchor: Vector2 = torso.to_global(torso_local)
	var limb_anchor: Vector2 = limb.to_global(limb_local)
	var diff: Vector2 = torso_anchor - limb_anchor
	if diff.length() <= MAX_JOINT_DRIFT:
		return
	var target_origin: Vector2 = limb.global_position + diff * 0.95
	var xf := Transform2D(limb.global_rotation, target_origin)
	PhysicsServer2D.body_set_state(limb.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, xf)
	limb.linear_velocity = limb.linear_velocity.lerp(torso.linear_velocity, 0.75)


func _on_torso_body_entered(body: Node) -> void:
	var col_obj := body as CollisionObject2D
	if col_obj == null or (col_obj.collision_layer & 1) == 0:
		return
	if age_timer < 0.45 or impact_debounce > 0.0:
		return
	var speed: float = maxf(absf(last_torso_vel.y), last_torso_vel.length() * 0.65)
	if speed < 95.0:
		return
	impact_debounce = 0.55
	impact_reported.emit(judoka_id, speed, get_back_dot(), "torso")


func _on_head_body_entered(body: Node) -> void:
	var col_obj := body as CollisionObject2D
	if col_obj == null or (col_obj.collision_layer & 1) == 0:
		return
	if age_timer < 0.45 or impact_debounce > 0.0:
		return
	var speed: float = absf(last_head_vel.y)
	if speed < 155.0:
		return
	impact_debounce = 0.55
	impact_reported.emit(judoka_id, speed * 0.85, get_back_dot(), "head")


func _draw_torso() -> void:
	var vis: Node2D = torso.get_node("Visual") as Node2D
	var f: float = float(facing)
	var jacket := PackedVector2Array([
		Vector2(-19, -31),
		Vector2(19, -31),
		Vector2(21, 18),
		Vector2(17, 36),
		Vector2(-17, 36),
		Vector2(-21, 18),
	])
	vis.draw_colored_polygon(jacket, _gi_main)
	vis.draw_polyline(PackedVector2Array([
		Vector2(-19, -31), Vector2(19, -31), Vector2(21, 18), Vector2(17, 36),
		Vector2(-17, 36), Vector2(-21, 18), Vector2(-19, -31)
	]), _gi_lapel, 2.0)

	var chest_side := PackedVector2Array([
		Vector2(f * 3, -31),
		Vector2(f * 19, -31),
		Vector2(f * 20, 12),
		Vector2(f * 16, 36),
		Vector2(f * -4, 36),
		Vector2(f * 2, 0),
	])
	vis.draw_colored_polygon(chest_side, _gi_shade)

	var collar_back := PackedVector2Array([
		Vector2(-f * 9, -31),
		Vector2(f * 1, -31),
		Vector2(f * 9, 4),
		Vector2(f * 1, 8),
	])
	vis.draw_colored_polygon(collar_back, _gi_lapel)

	var collar_front := PackedVector2Array([
		Vector2(f * 12, -31),
		Vector2(f * 2, -31),
		Vector2(f * -5, 3),
		Vector2(f * 3, 7),
	])
	vis.draw_colored_polygon(collar_front, _gi_main)
	vis.draw_line(Vector2(f * 12, -31), Vector2(f * -4, 5), _gi_lapel, 2.6)
	vis.draw_line(Vector2(-f * 9, -31), Vector2(f * 8, 5), _gi_lapel, 2.2)

	vis.draw_rect(Rect2(-21, 6, 42, 8.5), _belt_color)
	var knot_x: float = f * 7.0
	vis.draw_rect(Rect2(knot_x - 4.5, 5.0, 9.0, 10.5), _belt_color.lightened(0.08))
	var tail_a := PackedVector2Array([
		Vector2(knot_x - 2.0, 13.0),
		Vector2(knot_x - 7.0 + _belt_sway * 0.55, 29.0),
		Vector2(knot_x - 2.0 + _belt_sway * 0.55, 30.0),
		Vector2(knot_x + 2.0, 13.0),
	])
	var tail_b := PackedVector2Array([
		Vector2(knot_x + 1.0, 13.0),
		Vector2(knot_x + 5.0 + _belt_sway * 0.72, 27.0),
		Vector2(knot_x + 10.0 + _belt_sway * 0.72, 26.0),
		Vector2(knot_x + 4.5, 13.0),
	])
	vis.draw_colored_polygon(tail_a, _belt_color)
	vis.draw_colored_polygon(tail_b, _belt_color)


func _draw_head() -> void:
	var vis: Node2D = head.get_node("Visual") as Node2D
	var f: float = float(facing)
	vis.draw_circle(Vector2.ZERO, 15.0, _skin_color)
	vis.draw_arc(Vector2.ZERO, 15.0, 0.0, TAU, 24, _skin_shade, 1.5)
	var hair_pts := PackedVector2Array()
	for i in range(13):
		var a: float = lerpf(PI * 0.92, TAU * 0.94, float(i) / 12.0)
		var r: float = 15.8 if i > 0 and i < 12 else 14.5
		var pt := Vector2(cos(a) * r, sin(a) * r - 1.0)
		if f < 0.0:
			pt.x = -pt.x
		hair_pts.append(pt)
	hair_pts.append(Vector2(-f * 13.0, 2.0))
	vis.draw_colored_polygon(hair_pts, _hair_color)
	vis.draw_circle(Vector2(-f * 2.5, 2.0), 3.0, _skin_shade)
	vis.draw_line(Vector2(f * 5.0, -2.5), Vector2(f * 11.5, -1.5), _hair_color, 1.8)
	vis.draw_circle(Vector2(f * 9.0, 1.2), 1.5, _hair_color)


func _draw_leg(body: RigidBody2D, is_back: bool) -> void:
	var vis: Node2D = body.get_node("Visual") as Node2D
	var f: float = float(facing)
	var col: Color = _gi_shade if is_back else _gi_main
	var pants := PackedVector2Array([
		Vector2(-10.5, -33.0),
		Vector2(10.5, -33.0),
		Vector2(9.2, 23.0),
		Vector2(-9.2, 23.0),
	])
	vis.draw_colored_polygon(pants, col)
	vis.draw_polyline(PackedVector2Array([
		Vector2(-10.5, -33.0), Vector2(10.5, -33.0), Vector2(9.2, 23.0), Vector2(-9.2, 23.0), Vector2(-10.5, -33.0)
	]), _gi_lapel, 1.6)
	vis.draw_line(Vector2(-9.2, 20.5), Vector2(9.2, 20.5), _gi_lapel, 2.0)

	var foot_col: Color = _skin_shade if is_back else _skin_color
	var foot := PackedVector2Array([
		Vector2(-f * 6.5, 23.0),
		Vector2(f * 6.5, 23.0),
		Vector2(f * 13.5, 31.5),
		Vector2(f * 12.5, 35.5),
		Vector2(-f * 7.0, 35.5),
	])
	vis.draw_colored_polygon(foot, foot_col)
	vis.draw_line(Vector2(-f * 7.0, 35.5), Vector2(f * 12.5, 35.5), _skin_shade, 1.4)


func _draw_arm(body: RigidBody2D, is_back: bool) -> void:
	var vis: Node2D = body.get_node("Visual") as Node2D
	var col: Color = _gi_shade if is_back else _gi_main
	var sleeve := PackedVector2Array([
		Vector2(-9.0, -25.0),
		Vector2(9.0, -25.0),
		Vector2(8.0, 14.0),
		Vector2(-8.0, 14.0),
	])
	vis.draw_colored_polygon(sleeve, col)
	vis.draw_polyline(PackedVector2Array([
		Vector2(-9.0, -25.0), Vector2(9.0, -25.0), Vector2(8.0, 14.0), Vector2(-8.0, 14.0), Vector2(-9.0, -25.0)
	]), _gi_lapel, 1.5)
	var skin_col: Color = _skin_shade if is_back else _skin_color
	vis.draw_circle(Vector2(0.0, 21.0), 7.2, skin_col)
	if not is_back and is_gripping:
		vis.draw_arc(Vector2(0.0, 21.0), 8.2, 0.0, TAU, 16, Color("e6b84d"), 2.0)
	if grip_break_flash > 0.0 and not is_back:
		vis.draw_arc(Vector2(0.0, 21.0), 13.0, 0.0, TAU, 16, Color("f06c4e", grip_break_flash * 3.0), 2.5)
