class_name Judoka
extends Node2D

signal impact_reported(judoka_id: int, impact_speed: float, back_dot: float, body_part: String)
signal grip_changed(judoka_id: int, active: bool)
signal grip_broken(breaker_id: int)
signal tsukuri_started(judoka_id: int, technique: String)
signal shoot_started(judoka_id: int, technique: String)
signal shoot_blocked_illegal(judoka_id: int)
signal sprawl_executed(defender_id: int, attacker_id: int)
signal throw_executed(judoka_id: int, technique: String, power: float)
signal throw_blocked(attacker_id: int, defender_id: int, technique: String)
signal kaeshi_executed(defender_id: int, attacker_id: int, technique: String)
signal footstep_triggered(judoka_id: int, intensity: float)
signal upa_executed(judoka_id: int)
signal ground_step_executed(judoka_id: int)

const TARGET_TORSO_Y: float = -96.0
const WALK_SPEED: float = 205.0
const WALK_ACCEL_GAIN: float = 52.0
const WALK_FORCE: float = 6400.0
const STOP_BRAKE_GAIN: float = 34.0
const STOP_BRAKE_FORCE: float = 3800.0
const LOW_POSTURE_THRESHOLD: float = 0.35
const LOW_POSTURE_SPEED_MULT: float = 0.55
const LOW_POSTURE_KUZUSHI_RESIST: float = 0.55

const MAX_STAMINA: float = 100.0
const STAMINA_REGEN: float = 22.0
const GI_GRAB_RANGE: float = 82.0
const GI_GRIP_REST_LEN: float = 24.0
const GI_GRIP_BREAK_DIST: float = 104.0
const GI_GRIP_BREAK_COOLDOWN: float = 0.55
const NOGI_GRAB_RANGE: float = 70.0
const NOGI_GRIP_REST_LEN: float = 20.0
const NOGI_GRIP_BREAK_DIST: float = 90.0
const NOGI_GRIP_BREAK_COOLDOWN: float = 0.42
const GRIP_STIFFNESS: float = 46.0
const GRIP_DAMPING: float = 10.5
const SECONDARY_GRIP_STIFFNESS: float = 34.0
const SECONDARY_GRIP_DAMPING: float = 9.0
const SWEAT_STAMINA_THRESHOLD: float = 35.0

const THROW_MAX_DIST: float = 98.0
const TSUKURI_DURATION: float = 0.22
const SHOOT_MAX_DIST: float = 162.0
const SHOOT_ENTRY_DURATION: float = 0.24
const SHOOT_COST: float = 28.0
const SHOOT_COOLDOWN: float = 0.85
const GETUP_DURATION: float = 0.65
const SEOI_COST: float = 30.0
const OSOTO_COST: float = 26.0
const FEINT_COST: float = 8.0
const SEOI_COOLDOWN: float = 0.72
const OSOTO_COOLDOWN: float = 0.68
const FEINT_COOLDOWN: float = 0.32
const UPA_COST: float = 20.0
const UPA_COOLDOWN: float = 0.58
const GROUND_STEP_COST: float = 16.0
const GROUND_STEP_COOLDOWN: float = 0.52
const GROUND_GRIP_BREAK_BONUS: float = 28.0

const KP_HEIGHT: float = 2600.0
const KD_HEIGHT: float = 230.0
const MAX_UP_FORCE: float = 23000.0
const KP_TORSO: float = 290000.0
const KD_TORSO: float = 48000.0
const MAX_TORSO_TORQUE: float = 460000.0
const KP_GETUP: float = 220000.0
const KD_GETUP: float = 38000.0
const KP_LEG: float = 115000.0
const KD_LEG: float = 20000.0
const MAX_LEG_TORQUE: float = 240000.0
const KP_ARM: float = 32000.0
const KD_ARM: float = 6200.0
const MAX_ARM_TORQUE: float = 68000.0
const KP_HEAD: float = 14000.0
const KD_HEAD: float = 2600.0
const MAX_HEAD_TORQUE: float = 22000.0

const MAX_LINEAR_SPEED: float = 600.0
const MAX_ANGULAR_SPEED: float = 10.5
const MAX_JOINT_DRIFT: float = 6.0

const SHOULDER_X: float = 8.0
const HIP_X: float = 9.0
const TORSO_NECK_LOCAL: Vector2 = Vector2(0.0, -36.0)
const HEAD_NECK_LOCAL: Vector2 = Vector2(0.0, 16.0)
const LIMB_HIP_LOCAL: Vector2 = Vector2(0.0, -32.0)
const LIMB_SHOULDER_LOCAL: Vector2 = Vector2(0.0, -22.0)

const LEG_UPPER_LEN: float = 31.0
const LEG_LOWER_LEN: float = 30.0
const ARM_UPPER_LEN: float = 27.0
const ARM_LOWER_LEN: float = 26.0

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
var attire_mode: String = "gi"
var wrestling_singlet: bool = false
var leg_takedowns_allowed: bool = false
var _spawn_facing: int = 1

var move_input: float = 0.0
var posture_input: float = 0.0
var _grab_queued: bool = false
var _seoi_queued: bool = false
var _osoto_queued: bool = false
var _smart_queued: bool = false
var _shoot_queued: bool = false

var stamina: float = MAX_STAMINA
var kuzushi: float = 0.0
var grip_tension: float = 0.0
var throw_cooldown: float = 0.0
var grip_break_cooldown: float = 0.0
var stun_timer: float = 0.0
var getup_timer: float = 0.0
var _throw_pass_timer: float = 0.0
var tsukuri_timer: float = 0.0
var tsukuri_technique: String = ""
var shoot_timer: float = 0.0
var shoot_technique: String = ""
var _opp_sprawled_during_shoot: bool = false
var action_timer: float = 0.0
var feint_timer: float = 0.0
var active_technique: String = ""
var thrown_timer: float = 0.0
var thrown_power: float = 0.0
var walk_phase: float = 0.0
var _footstep_cooldown: float = 0.0
var _last_walk_sin_sign: int = 0
var age_timer: float = 0.0
var impact_debounce: float = 0.0
var grip_break_flash: float = 0.0
var bogyo_flash: float = 0.0
var kaeshi_flash: float = 0.0
var sprawl_flash: float = 0.0
var upa_flash: float = 0.0
var upa_cooldown: float = 0.0
var in_ground_exchange: bool = false
var ground_role: String = ""
var ground_pos_label: String = ""
var top_pressure_on_me: float = 0.0
var standup_input: bool = false
var framing_active: bool = false
var sprawling_active: bool = false
var sub_locked_as_attacker: bool = false
var sub_locked_as_defender: bool = false
var ground_sub_target_pos: Vector2 = Vector2.ZERO
var last_torso_vel: Vector2 = Vector2.ZERO
var last_head_vel: Vector2 = Vector2.ZERO

var is_gripping: bool = false
var is_secondary_gripping: bool = false
var secondary_grip_tension: float = 0.0
var is_downed: bool = false
var round_ended: bool = false
var is_winner: bool = false
var ambient_idle: bool = false
var _grip_joint: DampedSpringJoint2D
var _secondary_grip_joint: DampedSpringJoint2D
var _controls_enabled: bool = true

var _gi_main: Color = Color("f5f2ea")
var _gi_shade: Color = Color("d8d1c0")
var _gi_lapel: Color = Color("bdb49f")
var _gi_outline: Color = Color("433c34")
var _accent_col: Color = Color("3a3f47")
var _shorts_col: Color = Color("242830")
var _belt_color: Color = Color("1f1d1a")
var _skin_color: Color = Color("e3b992")
var _skin_shade: Color = Color("c5936b")
var _hair_color: Color = Color("1f1915")
var _belt_sway: float = 0.0


static func _clamp_ik_target(root_pt: Vector2, target_pt: Vector2, max_len: float) -> Vector2:
	return root_pt + (target_pt - root_pt).limit_length(max_len)


static func _solve_2bone_ik(root_pt: Vector2, target_pt: Vector2, len1: float, len2: float, bend_sign: float) -> Vector2:
	var to_target: Vector2 = target_pt - root_pt
	var max_reach: float = (len1 + len2) * 0.992
	var min_reach: float = absf(len1 - len2) + 0.5
	var dist: float = clampf(to_target.length(), min_reach, max_reach)
	var dir: Vector2 = to_target.normalized() if to_target.length_squared() > 0.0001 else Vector2.DOWN
	var cos_a: float = clampf((len1 * len1 + dist * dist - len2 * len2) / (2.0 * len1 * dist), -1.0, 1.0)
	var sin_a: float = sqrt(maxf(0.0, 1.0 - cos_a * cos_a))
	var perp := Vector2(-dir.y, dir.x) * bend_sign
	return root_pt + (dir * cos_a + perp * sin_a) * len1


func _ready() -> void:
	_spawn_facing = 1 if facing >= 0 else -1
	facing = _spawn_facing
	_setup_palette()
	_configure_collision_layers()
	_wire_part_drawers()
	_setup_contact_monitors()
	_bind_skeleton_once()
	_update_limb_z_indices()


func get_grab_range() -> float:
	return NOGI_GRAB_RANGE if attire_mode == "nogi" else GI_GRAB_RANGE


func get_grip_rest_len() -> float:
	return NOGI_GRIP_REST_LEN if attire_mode == "nogi" else GI_GRIP_REST_LEN


func get_grip_break_dist() -> float:
	return NOGI_GRIP_BREAK_DIST if attire_mode == "nogi" else GI_GRIP_BREAK_DIST


func get_grip_break_cooldown_val() -> float:
	return NOGI_GRIP_BREAK_COOLDOWN if attire_mode == "nogi" else GI_GRIP_BREAK_COOLDOWN


func get_walk_speed_mult() -> float:
	return 1.08 if attire_mode == "nogi" else 1.0


func get_throw_power_mult(tech: String) -> float:
	if tech == "seoi" or tech == "osoto":
		return 1.12 if attire_mode == "gi" else 1.0
	if tech == "double_leg" or tech == "single_leg":
		return 1.15 if attire_mode == "nogi" else 1.0
	return 1.0


func _setup_palette() -> void:
	if judoka_id == 1:
		if attire_mode == "nogi" and wrestling_singlet:
			_gi_main = Color("f4f1ea")
			_gi_shade = Color("d4cec1")
			_gi_lapel = Color("c93b2e")
			_gi_outline = Color("3a1916")
			_accent_col = Color("b83227")
			_shorts_col = Color("b83227")
		elif attire_mode == "nogi":
			_gi_main = Color("f0eee8")
			_gi_shade = Color("343942")
			_gi_lapel = Color("5c636e")
			_gi_outline = Color("1f2329")
			_accent_col = Color("2b3038")
			_shorts_col = Color("22262e")
		else:
			_gi_main = Color("f6f2e8")
			_gi_shade = Color("d8d0bd")
			_gi_lapel = Color("b9ae97")
			_gi_outline = Color("463d33")
			_accent_col = Color("d8d0bd")
			_shorts_col = Color("f6f2e8")
	else:
		if attire_mode == "nogi" and wrestling_singlet:
			_gi_main = Color("234c96")
			_gi_shade = Color("163469")
			_gi_lapel = Color("6ea8ff")
			_gi_outline = Color("0b162b")
			_accent_col = Color("122447")
			_shorts_col = Color("122447")
		elif attire_mode == "nogi":
			_gi_main = Color("1b325c")
			_gi_shade = Color("122342")
			_gi_lapel = Color("2aa0c4")
			_gi_outline = Color("0d172b")
			_accent_col = Color("2aa0c4")
			_shorts_col = Color("13213b")
		else:
			_gi_main = Color("2859ad")
			_gi_shade = Color("1b3f7d")
			_gi_lapel = Color("122c59")
			_gi_outline = Color("0f1d38")
			_accent_col = Color("1b3f7d")
			_shorts_col = Color("2859ad")


func _get_all_parts() -> Array[RigidBody2D]:
	return [torso, head, front_arm, back_arm, front_leg, back_leg]


func _get_all_pins() -> Array[PinJoint2D]:
	return [neck_joint, front_hip_joint, back_hip_joint, front_shoulder_joint, back_shoulder_joint]


func _is_facing_spawn_side() -> bool:
	return facing == _spawn_facing


func _get_lead_arm() -> RigidBody2D:
	return front_arm if _is_facing_spawn_side() else back_arm


func _get_trail_arm() -> RigidBody2D:
	return back_arm if _is_facing_spawn_side() else front_arm


func _get_lead_leg() -> RigidBody2D:
	return front_leg if _is_facing_spawn_side() else back_leg


func _get_trail_leg() -> RigidBody2D:
	return back_leg if _is_facing_spawn_side() else front_leg


func _update_limb_z_indices() -> void:
	var lead_arm_vis: Node2D = _get_lead_arm().get_node_or_null("Visual") as Node2D
	var trail_arm_vis: Node2D = _get_trail_arm().get_node_or_null("Visual") as Node2D
	var lead_leg_vis: Node2D = _get_lead_leg().get_node_or_null("Visual") as Node2D
	var trail_leg_vis: Node2D = _get_trail_leg().get_node_or_null("Visual") as Node2D
	if lead_arm_vis != null:
		lead_arm_vis.z_index = 3
	if lead_leg_vis != null:
		lead_leg_vis.z_index = 2
	if trail_leg_vis != null:
		trail_leg_vis.z_index = -1
	if trail_arm_vis != null:
		trail_arm_vis.z_index = -2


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
	_attach_drawer(back_arm, -2, _draw_arm.bind(back_arm))
	_attach_drawer(back_leg, -1, _draw_leg.bind(back_leg))
	_attach_drawer(torso, 0, _draw_torso)
	_attach_drawer(head, 1, _draw_head)
	_attach_drawer(front_leg, 2, _draw_leg.bind(front_leg))
	_attach_drawer(front_arm, 3, _draw_arm.bind(front_arm))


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
	front_leg.position = Vector2(f * HIP_X, -36.0)
	back_leg.position = Vector2(-f * HIP_X, -36.0)
	front_arm.position = Vector2(f * SHOULDER_X, -96.0)
	back_arm.position = Vector2(-f * SHOULDER_X, -96.0)

	for body: RigidBody2D in _get_all_parts():
		body.rotation = 0.0
		body.linear_velocity = Vector2.ZERO
		body.angular_velocity = 0.0
		body.sleeping = false

	_bind_pin(neck_joint, torso, head, Vector2(0.0, -132.0))
	_bind_pin(front_hip_joint, torso, front_leg, Vector2(f * HIP_X, -68.0))
	_bind_pin(back_hip_joint, torso, back_leg, Vector2(-f * HIP_X, -68.0))
	_bind_pin(front_shoulder_joint, torso, front_arm, Vector2(f * SHOULDER_X, -118.0))
	_bind_pin(back_shoulder_joint, torso, back_arm, Vector2(-f * SHOULDER_X, -118.0))


func _bind_pin(pin: PinJoint2D, body_a: RigidBody2D, body_b: RigidBody2D, local_pos: Vector2) -> void:
	pin.position = local_pos
	pin.softness = 0.0
	pin.bias = 0.2
	pin.disable_collision = true
	pin.node_a = body_a.get_path()
	pin.node_b = body_b.get_path()


func prepare_for_removal() -> void:
	set_controls_enabled(false)
	release_grip(false)
	if torso != null and is_instance_valid(torso) and torso.body_entered.is_connected(_on_torso_body_entered):
		torso.body_entered.disconnect(_on_torso_body_entered)
	if head != null and is_instance_valid(head) and head.body_entered.is_connected(_on_head_body_entered):
		head.body_entered.disconnect(_on_head_body_entered)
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


func set_round_ended(winner_id: int) -> void:
	round_ended = true
	is_winner = judoka_id == winner_id
	set_controls_enabled(false)
	tsukuri_timer = 0.0
	tsukuri_technique = ""
	shoot_timer = 0.0
	shoot_technique = ""
	feint_timer = 0.0
	action_timer = 0.0
	active_technique = ""
	getup_timer = 0.0
	release_grip(false)
	if not is_winner:
		is_downed = true


func get_joint_deviations() -> Dictionary:
	var f: float = float(_spawn_facing)
	return {
		"head": torso.to_global(TORSO_NECK_LOCAL).distance_to(head.to_global(HEAD_NECK_LOCAL)),
		"front_arm": torso.to_global(Vector2(f * SHOULDER_X, -22.0)).distance_to(front_arm.to_global(LIMB_SHOULDER_LOCAL)),
		"back_arm": torso.to_global(Vector2(-f * SHOULDER_X, -22.0)).distance_to(back_arm.to_global(LIMB_SHOULDER_LOCAL)),
		"front_leg": torso.to_global(Vector2(f * HIP_X, 28.0)).distance_to(front_leg.to_global(LIMB_HIP_LOCAL)),
		"back_leg": torso.to_global(Vector2(-f * HIP_X, 28.0)).distance_to(back_leg.to_global(LIMB_HIP_LOCAL)),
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
		_smart_queued = false
		_shoot_queued = false


func set_input(move_x: float, posture_y: float, grab_just: bool, seoi_just: bool, osoto_just: bool, shoot_just: bool = false, smart_just: bool = false, standup_held: bool = false) -> void:
	if not _controls_enabled or round_ended:
		return
	move_input = clampf(move_x, -1.0, 1.0)
	posture_input = clampf(posture_y, -1.0, 1.0)
	standup_input = standup_held or posture_y < -0.45
	if grab_just:
		_grab_queued = true
	if seoi_just:
		_seoi_queued = true
	if osoto_just:
		_osoto_queued = true
	if smart_just:
		_smart_queued = true
	if shoot_just:
		_shoot_queued = true


func get_torso_height_above_mat() -> float:
	return maxf(0.0, -torso.global_position.y)


func get_back_mat_alignment() -> float:
	return maxf(0.0, get_back_dot())


func get_torso_center() -> Vector2:
	return torso.global_position


func is_physically_down() -> bool:
	return get_torso_height_above_mat() < 64.0 or absf(torso.rotation) > 0.78


func is_facing_opponent(opp: Judoka) -> bool:
	if opp == null:
		return true
	var dx: float = opp.torso.global_position.x - torso.global_position.x
	if absf(dx) < 8.0:
		return true
	return dx * float(facing) >= 0.0


func place_in_pose(world_center: Vector2, body_angle: float) -> void:
	var pivot: Vector2 = torso.global_position
	var delta_rot: float = wrapf(body_angle - torso.rotation, -PI, PI)
	var transforms: Array[Transform2D] = []
	var max_bottom_y: float = -9999.0
	for part: RigidBody2D in _get_all_parts():
		var rel: Vector2 = (part.global_position - pivot).rotated(delta_rot)
		var xf := Transform2D(part.global_rotation + delta_rot, world_center + rel)
		transforms.append(xf)
		var pad: float = 15.0 if part == head else 20.0
		max_bottom_y = maxf(max_bottom_y, xf.origin.y + pad)
	var lift_y: float = minf(0.0, -2.0 - max_bottom_y)
	var parts: Array[RigidBody2D] = _get_all_parts()
	for i in range(parts.size()):
		var part: RigidBody2D = parts[i]
		var xf: Transform2D = transforms[i]
		xf.origin.y += lift_y
		PhysicsServer2D.body_set_state(part.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, xf)
		PhysicsServer2D.body_set_state(part.get_rid(), PhysicsServer2D.BODY_STATE_LINEAR_VELOCITY, Vector2.ZERO)
		PhysicsServer2D.body_set_state(part.get_rid(), PhysicsServer2D.BODY_STATE_ANGULAR_VELOCITY, 0.0)
		part.global_transform = xf
		part.linear_velocity = Vector2.ZERO
		part.angular_velocity = 0.0


func is_low_posture() -> bool:
	return posture_input > LOW_POSTURE_THRESHOLD


func get_back_dot() -> float:
	var back_vec: Vector2 = Vector2(-float(facing), 0.0).rotated(torso.rotation)
	return back_vec.dot(Vector2.DOWN)


func get_hand_world_pos() -> Vector2:
	if is_gripping and opponent != null:
		return opponent.get_lapel_world_pos()
	return _get_lead_arm().to_global(Vector2(0.0, 24.0))


func get_lapel_world_pos() -> Vector2:
	return torso.to_global(Vector2(float(facing) * 14.0, -16.0))


func get_secondary_target_world_pos() -> Vector2:
	if in_ground_exchange:
		return torso.to_global(Vector2(-float(facing) * 6.0, 14.0))
	return _get_lead_arm().to_global(Vector2(0.0, 12.0))


func get_joint_target_pos(sub_id: String) -> Vector2:
	if sub_id == "armbar" or sub_id == "kimura":
		return _get_lead_arm().to_global(Vector2(0.0, 2.0))
	return head.to_global(Vector2(0.0, 12.0))


func get_active_grip_count() -> int:
	return (1 if is_gripping else 0) + (1 if is_secondary_gripping else 0)


func is_sweaty_slip() -> bool:
	return attire_mode == "nogi" and stamina < SWEAT_STAMINA_THRESHOLD


func get_center_world_pos() -> Vector2:
	return torso.global_position


func mark_thrown(power: float) -> void:
	thrown_timer = 1.6
	thrown_power = maxf(thrown_power, power)


func can_score_from_fall() -> bool:
	return thrown_power >= 0.55 and (thrown_timer > 0.0 or absf(kuzushi) >= 0.45)


func _physics_process(delta: float) -> void:
	age_timer += delta
	_tick_timers(delta)

	stamina = minf(MAX_STAMINA, stamina + STAMINA_REGEN * delta)

	if stun_timer <= 0.0 and not in_ground_exchange and tsukuri_timer <= 0.0 and shoot_timer <= 0.0 and action_timer <= 0.0 and absf(torso.rotation) < 0.72 and not round_ended and opponent != null:
		var dx: float = opponent.torso.global_position.x - torso.global_position.x
		if absf(dx) > 42.0:
			var next_facing: int = 1 if dx >= 0.0 else -1
			if next_facing != facing:
				facing = next_facing
				_update_limb_z_indices()
	elif not round_ended and in_ground_exchange and opponent != null and stun_timer <= 0.0 and ground_role == "top":
		var dx_g: float = opponent.torso.global_position.x - torso.global_position.x
		if absf(dx_g) > 28.0:
			var nf: int = 1 if dx_g >= 0.0 else -1
			if nf != facing:
				facing = nf
				_update_limb_z_indices()

	_process_actions()
	_tick_tsukuri(delta)
	_tick_shoot(delta)
	_update_kuzushi(delta)
	_update_grip(delta)
	_update_downed_and_getup(delta)
	_apply_balance_pd(delta)
	_enforce_safety_limits()
	_check_ground_slam()

	last_torso_vel = torso.linear_velocity
	last_head_vel = head.linear_velocity
	_belt_sway = lerpf(_belt_sway, clampf(-torso.linear_velocity.x * 0.048, -19.0, 19.0), minf(1.0, delta * 9.0))
	_queue_redraw_all()


func _tick_timers(delta: float) -> void:
	if throw_cooldown > 0.0:
		throw_cooldown = maxf(0.0, throw_cooldown - delta)
	if grip_break_cooldown > 0.0:
		grip_break_cooldown = maxf(0.0, grip_break_cooldown - delta)
	if stun_timer > 0.0:
		stun_timer = maxf(0.0, stun_timer - delta)
	if getup_timer > 0.0:
		getup_timer = maxf(0.0, getup_timer - delta)
	if feint_timer > 0.0:
		feint_timer = maxf(0.0, feint_timer - delta)
	if _footstep_cooldown > 0.0:
		_footstep_cooldown = maxf(0.0, _footstep_cooldown - delta)
	if thrown_timer > 0.0:
		thrown_timer = maxf(0.0, thrown_timer - delta)
		if thrown_timer <= 0.0:
			thrown_power = 0.0
	if action_timer > 0.0:
		action_timer = maxf(0.0, action_timer - delta)
		if action_timer <= 0.0 and tsukuri_timer <= 0.0 and shoot_timer <= 0.0:
			active_technique = ""
	if impact_debounce > 0.0:
		impact_debounce = maxf(0.0, impact_debounce - delta)
	if grip_break_flash > 0.0:
		grip_break_flash = maxf(0.0, grip_break_flash - delta)
	if bogyo_flash > 0.0:
		bogyo_flash = maxf(0.0, bogyo_flash - delta)
	if kaeshi_flash > 0.0:
		kaeshi_flash = maxf(0.0, kaeshi_flash - delta)
	if sprawl_flash > 0.0:
		sprawl_flash = maxf(0.0, sprawl_flash - delta)
	if upa_flash > 0.0:
		upa_flash = maxf(0.0, upa_flash - delta)
	if upa_cooldown > 0.0:
		upa_cooldown = maxf(0.0, upa_cooldown - delta)
	if _throw_pass_timer > 0.0:
		_throw_pass_timer = maxf(0.0, _throw_pass_timer - delta)
		if _throw_pass_timer <= 0.0:
			var full_mask: int = 1 | (4 if judoka_id == 1 else 2)
			for body: RigidBody2D in _get_all_parts():
				body.collision_mask = full_mask


func _update_downed_and_getup(_delta: float) -> void:
	if round_ended:
		if not is_winner:
			is_downed = true
			getup_timer = 0.0
		return

	if stun_timer > 0.0:
		is_downed = true
		getup_timer = 0.0
		return

	if in_ground_exchange:
		is_downed = false
		getup_timer = 0.0
		return

	var tilt: float = absf(torso.rotation)
	if tilt >= 0.45:
		if getup_timer <= 0.0:
			getup_timer = GETUP_DURATION
		is_downed = false
	elif tilt < 0.32 and torso.global_position.y < -68.0:
		getup_timer = 0.0
		is_downed = false
	elif getup_timer > 0.0 and tilt < 0.38:
		getup_timer = 0.0
		is_downed = false


func _queue_redraw_all() -> void:
	for body: RigidBody2D in _get_all_parts():
		var vis: CanvasItem = body.get_node_or_null("Visual") as CanvasItem
		if vis != null:
			vis.queue_redraw()


func _process_actions() -> void:
	if round_ended or stun_timer > 0.0:
		_grab_queued = false
		_seoi_queued = false
		_osoto_queued = false
		_smart_queued = false
		_shoot_queued = false
		return

	if in_ground_exchange:
		_shoot_queued = false
		if sub_locked_as_attacker or sub_locked_as_defender:
			_grab_queued = false
			_seoi_queued = false
			_osoto_queued = false
			_smart_queued = false
			return
		if _grab_queued:
			_grab_queued = false
			_handle_grab_action()
		if _smart_queued or _seoi_queued or _osoto_queued:
			_smart_queued = false
			_seoi_queued = false
			_osoto_queued = false
			_execute_ground_burst()
		return

	var can_kaeshi: bool = opponent != null and not opponent.round_ended and not is_downed and opponent.tsukuri_timer > 0.0 and absf(kuzushi) < 0.28 and torso.global_position.distance_to(opponent.torso.global_position) <= THROW_MAX_DIST + 20.0
	if can_kaeshi and (_grab_queued or _seoi_queued or _osoto_queued or _smart_queued):
		var counter_tech: String = "seoi" if _seoi_queued else ("osoto" if _osoto_queued else opponent.tsukuri_technique)
		_grab_queued = false
		_seoi_queued = false
		_osoto_queued = false
		_smart_queued = false
		_shoot_queued = false
		_execute_kaeshi(counter_tech)
		return

	if _grab_queued:
		_grab_queued = false
		_handle_grab_action()
	if _shoot_queued:
		_shoot_queued = false
		try_leg_takedown()
	if _smart_queued:
		_smart_queued = false
		if throw_cooldown <= 0.0 and tsukuri_timer <= 0.0 and shoot_timer <= 0.0:
			try_smart_throw()
	if _seoi_queued:
		_seoi_queued = false
		if throw_cooldown <= 0.0 and tsukuri_timer <= 0.0 and shoot_timer <= 0.0:
			try_seoi_nage()
	if _osoto_queued:
		_osoto_queued = false
		if throw_cooldown <= 0.0 and tsukuri_timer <= 0.0 and shoot_timer <= 0.0:
			try_osoto_gari()


func _execute_kaeshi(counter_tech: String) -> void:
	if opponent == null:
		return
	var tech: String = counter_tech if counter_tech != "" else "seoi"
	opponent.tsukuri_timer = 0.0
	opponent.tsukuri_technique = ""
	opponent.action_timer = 0.0
	opponent.active_technique = ""
	throw_cooldown = SEOI_COOLDOWN
	action_timer = 0.42
	active_technique = tech
	kaeshi_flash = 0.52
	stamina = maxf(0.0, stamina - 16.0)
	_execute_kake(opponent, tech, 0.72, true)
	kaeshi_executed.emit(judoka_id, opponent.judoka_id, tech)


func _handle_grab_action() -> void:
	if is_gripping:
		if move_input * float(-facing) > 0.2 or is_secondary_gripping:
			release_grip(true)
			return
		if not try_secondary_grab():
			release_grip(true)
		return
	if opponent != null and opponent.is_gripping and move_input * float(-facing) > 0.2:
		try_grip_break()
		return
	try_grab()


func try_grip_break() -> bool:
	if opponent == null or not opponent.is_gripping or grip_break_cooldown > 0.0:
		return false
	opponent.release_grip(true)
	grip_break_cooldown = get_grip_break_cooldown_val()
	grip_break_flash = 0.30
	kuzushi = move_toward(kuzushi, 0.0, 0.22)
	var f: float = float(facing)
	opponent.torso.apply_central_impulse(Vector2(f * 650.0, -40.0))
	torso.apply_central_impulse(Vector2(-f * 420.0, -40.0))
	opponent.kuzushi = clampf(opponent.kuzushi - 0.14, -1.0, 1.0)
	grip_broken.emit(judoka_id)
	return true


func try_grab() -> bool:
	if opponent == null or opponent.round_ended or is_gripping or stun_timer > 0.0 or round_ended:
		return false
	var lead_arm: RigidBody2D = _get_lead_arm()
	var grab_rng: float = get_grab_range()
	var rest_len: float = get_grip_rest_len()
	var hand_pos: Vector2 = lead_arm.to_global(Vector2(0.0, 24.0))
	var lapel_pos: Vector2 = opponent.get_lapel_world_pos()
	var torso_dist: float = torso.global_position.distance_to(opponent.torso.global_position)
	if hand_pos.distance_to(lapel_pos) > grab_rng or torso_dist > get_grip_break_dist() - 6.0:
		return false
	if joint_container == null:
		return false
	var joint := DampedSpringJoint2D.new()
	joint.name = "GripJoint_%d" % judoka_id
	joint.position = hand_pos
	var dir_vec: Vector2 = lapel_pos - hand_pos
	if dir_vec.length_squared() < 1.0:
		dir_vec = Vector2(float(facing), 0.0)
	joint.rotation = dir_vec.angle() - PI * 0.5
	joint.length = clampf(dir_vec.length(), rest_len, grab_rng)
	joint.rest_length = rest_len
	joint.stiffness = GRIP_STIFFNESS
	joint.damping = GRIP_DAMPING
	joint.disable_collision = true
	joint_container.add_child(joint)
	joint.node_a = lead_arm.get_path()
	joint.node_b = opponent.torso.get_path()
	_grip_joint = joint
	is_gripping = true
	grip_tension = 0.25
	grip_changed.emit(judoka_id, true)
	return true


func try_secondary_grab() -> bool:
	if opponent == null or opponent.round_ended or not is_gripping or is_secondary_gripping or stun_timer > 0.0 or round_ended:
		return false
	var trail_arm: RigidBody2D = _get_trail_arm()
	var grab_rng: float = get_grab_range() + (18.0 if in_ground_exchange else 12.0)
	var rest_len: float = get_grip_rest_len() + 6.0
	var hand_pos: Vector2 = trail_arm.to_global(Vector2(0.0, 24.0))
	var target_pos: Vector2 = opponent.get_secondary_target_world_pos()
	var torso_dist: float = torso.global_position.distance_to(opponent.torso.global_position)
	if hand_pos.distance_to(target_pos) > grab_rng or torso_dist > get_grip_break_dist() + (GROUND_GRIP_BREAK_BONUS if in_ground_exchange else 4.0):
		return false
	if joint_container == null:
		return false
	var joint := DampedSpringJoint2D.new()
	joint.name = "SecondaryGripJoint_%d" % judoka_id
	joint.position = hand_pos
	var dir_vec: Vector2 = target_pos - hand_pos
	if dir_vec.length_squared() < 1.0:
		dir_vec = Vector2(float(facing), 0.0)
	joint.rotation = dir_vec.angle() - PI * 0.5
	joint.length = clampf(dir_vec.length(), rest_len, grab_rng)
	joint.rest_length = rest_len
	joint.stiffness = SECONDARY_GRIP_STIFFNESS * (0.65 if is_sweaty_slip() else 1.0)
	joint.damping = SECONDARY_GRIP_DAMPING * (0.78 if is_sweaty_slip() else 1.0)
	joint.disable_collision = true
	joint_container.add_child(joint)
	joint.node_a = trail_arm.get_path()
	joint.node_b = (opponent.torso if in_ground_exchange else opponent._get_lead_arm()).get_path()
	_secondary_grip_joint = joint
	is_secondary_gripping = true
	secondary_grip_tension = 0.25
	return true


func release_secondary_grip() -> void:
	if _secondary_grip_joint != null and is_instance_valid(_secondary_grip_joint):
		_secondary_grip_joint.node_a = NodePath()
		_secondary_grip_joint.node_b = NodePath()
		var p: Node = _secondary_grip_joint.get_parent()
		if p != null:
			p.remove_child(_secondary_grip_joint)
		_secondary_grip_joint.queue_free()
	_secondary_grip_joint = null
	secondary_grip_tension = 0.0
	is_secondary_gripping = false


func release_grip(emit_evt: bool = true) -> void:
	release_secondary_grip()
	if _grip_joint != null and is_instance_valid(_grip_joint):
		_grip_joint.node_a = NodePath()
		_grip_joint.node_b = NodePath()
		var p: Node = _grip_joint.get_parent()
		if p != null:
			p.remove_child(_grip_joint)
		_grip_joint.queue_free()
	_grip_joint = null
	grip_tension = 0.0
	var was_gripping: bool = is_gripping
	is_gripping = false
	if was_gripping and emit_evt:
		grip_changed.emit(judoka_id, false)


func _get_grip_leverage() -> float:
	if opponent == null or not opponent.is_gripping:
		return 1.0
	var adv: float = 1.0
	if posture_input > opponent.posture_input + 0.15:
		adv += 0.32
	elif opponent.posture_input > posture_input + 0.15:
		adv -= 0.25
	adv += clampf((stamina - opponent.stamina) / 100.0 * 0.35, -0.25, 0.35)
	return clampf(adv, 0.62, 1.48)


func _update_grip(delta: float) -> void:
	if not is_gripping:
		grip_tension = move_toward(grip_tension, 0.0, delta * 4.0)
		return
	if opponent == null or _grip_joint == null or not is_instance_valid(_grip_joint) or round_ended:
		release_grip(true)
		return
	var hand_pos: Vector2 = _get_lead_arm().to_global(Vector2(0.0, 24.0))
	var lapel_pos: Vector2 = opponent.get_lapel_world_pos()
	var dist: float = hand_pos.distance_to(lapel_pos)
	var torso_dist: float = torso.global_position.distance_to(opponent.torso.global_position)
	var break_dist: float = get_grip_break_dist() + (GROUND_GRIP_BREAK_BONUS if in_ground_exchange else 0.0)
	if torso_dist > break_dist or dist > break_dist:
		release_grip(true)
		grip_broken.emit(judoka_id)
		return
	if in_ground_exchange:
		grip_tension = lerpf(grip_tension, clampf((dist - get_grip_rest_len()) / 60.0, 0.22, 0.72), minf(1.0, delta * 8.0))
		if is_secondary_gripping:
			if _secondary_grip_joint == null or not is_instance_valid(_secondary_grip_joint):
				release_secondary_grip()
			else:
				var sg_d: float = _get_trail_arm().to_global(Vector2(0.0, 24.0)).distance_to(opponent.get_secondary_target_world_pos())
				var sg_brk: float = break_dist + 10.0 - (12.0 if is_sweaty_slip() else 0.0)
				if sg_d > sg_brk or torso_dist > sg_brk:
					release_secondary_grip()
				else:
					_secondary_grip_joint.stiffness = SECONDARY_GRIP_STIFFNESS * (0.65 if is_sweaty_slip() else 1.0)
					secondary_grip_tension = lerpf(secondary_grip_tension, clampf((sg_d - get_grip_rest_len()) / 56.0, 0.20, 0.80), minf(1.0, delta * 8.0))
		return
	var leverage: float = _get_grip_leverage()
	if is_secondary_gripping:
		leverage = clampf(leverage + (0.14 if not is_sweaty_slip() else 0.06), 0.62, 1.62)
	if is_secondary_gripping:
		if _secondary_grip_joint == null or not is_instance_valid(_secondary_grip_joint) or opponent == null or round_ended:
			release_secondary_grip()
		else:
			var sec_hand: Vector2 = _get_trail_arm().to_global(Vector2(0.0, 24.0))
			var sec_tgt: Vector2 = opponent.get_secondary_target_world_pos()
			var sec_dist: float = sec_hand.distance_to(sec_tgt)
			var sec_break: float = break_dist + 8.0 - (12.0 if is_sweaty_slip() else 0.0)
			if sec_dist > sec_break or torso_dist > sec_break:
				release_secondary_grip()
			else:
				_secondary_grip_joint.stiffness = SECONDARY_GRIP_STIFFNESS * (0.65 if is_sweaty_slip() else 1.0)
				_secondary_grip_joint.damping = SECONDARY_GRIP_DAMPING * (0.78 if is_sweaty_slip() else 1.0)
				secondary_grip_tension = lerpf(secondary_grip_tension, clampf((sec_dist - get_grip_rest_len()) / 52.0, 0.18, 0.88), minf(1.0, delta * 9.0))
	else:
		secondary_grip_tension = move_toward(secondary_grip_tension, 0.0, delta * 4.0)
	var resist: float = LOW_POSTURE_KUZUSHI_RESIST if opponent.is_low_posture() else 1.0
	var toward_me: Vector2 = (torso.global_position - opponent.torso.global_position).normalized()
	var pull_strength: float = move_input * float(-facing)
	var target_tension: float = clampf((dist - get_grip_rest_len()) / 55.0, 0.15, 0.55)
	if pull_strength > 0.2:
		opponent.torso.apply_central_force(toward_me * 1050.0 * pull_strength * leverage)
		opponent.kuzushi = clampf(opponent.kuzushi + 1.15 * pull_strength * leverage * resist * delta, -1.0, 1.0)
		target_tension = maxf(target_tension, clampf(0.65 + pull_strength * 0.35, 0.0, 1.0))
	elif move_input * float(facing) > 0.2:
		var push_strength: float = move_input * float(facing)
		opponent.torso.apply_central_force(-toward_me * 980.0 * push_strength * leverage)
		opponent.kuzushi = clampf(opponent.kuzushi - 1.18 * push_strength * leverage * resist * delta, -1.0, 1.0)
		target_tension = maxf(target_tension, clampf(0.60 + push_strength * 0.35, 0.0, 1.0))
	if posture_input > LOW_POSTURE_THRESHOLD:
		var dir_k: float = 1.0 if opponent.kuzushi >= -0.05 else -1.0
		opponent.kuzushi = clampf(opponent.kuzushi + 0.28 * dir_k * leverage * resist * delta, -1.0, 1.0)
	grip_tension = lerpf(grip_tension, target_tension, minf(1.0, delta * 10.0))


func _update_kuzushi(delta: float) -> void:
	var tilt_signal: float = sin(torso.rotation) * float(-facing)
	if absf(tilt_signal) > 0.16:
		kuzushi = clampf(kuzushi + tilt_signal * 0.65 * delta, -1.0, 1.0)
	else:
		var decay: float = 0.52 if not (opponent != null and opponent.is_gripping) else 0.28
		kuzushi = move_toward(kuzushi, 0.0, decay * delta)


func try_seoi_nage() -> bool:
	return _start_throw("seoi", SEOI_COST, SEOI_COOLDOWN)


func try_osoto_gari() -> bool:
	return _start_throw("osoto", OSOTO_COST, OSOTO_COOLDOWN)


func try_smart_throw() -> bool:
	if opponent == null or not is_gripping:
		return try_seoi_nage()
	if move_input * float(-facing) > 0.2:
		return try_seoi_nage()
	if move_input * float(facing) > 0.2:
		return try_osoto_gari()
	return try_seoi_nage() if opponent.kuzushi >= 0.0 else try_osoto_gari()


func try_leg_takedown() -> bool:
	if not leg_takedowns_allowed:
		shoot_blocked_illegal.emit(judoka_id)
		return false
	if opponent == null or round_ended or stun_timer > 0.0 or throw_cooldown > 0.0 or tsukuri_timer > 0.0 or shoot_timer > 0.0:
		return false
	if stamina < SHOOT_COST:
		return false
	var dist: float = torso.global_position.distance_to(opponent.torso.global_position)
	if dist > SHOOT_MAX_DIST:
		stamina = maxf(0.0, stamina - FEINT_COST)
		throw_cooldown = FEINT_COOLDOWN
		torso.apply_central_impulse(Vector2(float(facing) * 460.0, 80.0))
		throw_executed.emit(judoka_id, "shoot_feint", 0.0)
		return false
	stamina -= SHOOT_COST
	throw_cooldown = SHOOT_COOLDOWN
	shoot_timer = SHOOT_ENTRY_DURATION
	_opp_sprawled_during_shoot = opponent.is_low_posture()
	shoot_technique = "single_leg" if (is_gripping or dist < 98.0) else "double_leg"
	active_technique = shoot_technique
	action_timer = 0.52
	torso.apply_central_impulse(Vector2(float(facing) * 780.0, 220.0))
	shoot_started.emit(judoka_id, shoot_technique)
	return true


func _start_throw(tech: String, cost: float, cd: float) -> bool:
	if opponent == null or round_ended or stun_timer > 0.0 or throw_cooldown > 0.0 or tsukuri_timer > 0.0 or shoot_timer > 0.0:
		return false
	var dist: float = torso.global_position.distance_to(opponent.torso.global_position)
	if not is_gripping or dist > THROW_MAX_DIST:
		stamina = maxf(0.0, stamina - FEINT_COST)
		throw_cooldown = FEINT_COOLDOWN
		feint_timer = 0.20
		action_timer = 0.20
		active_technique = tech
		torso.apply_central_impulse(Vector2(float(facing) * 380.0, -30.0))
		throw_executed.emit(judoka_id, tech + "_feint", 0.0)
		return false
	if stamina < cost:
		return false
	stamina -= cost
	throw_cooldown = cd
	tsukuri_timer = TSUKURI_DURATION
	tsukuri_technique = tech
	active_technique = tech
	action_timer = 0.48
	var f: float = float(facing)
	if tech == "seoi":
		torso.apply_central_impulse(Vector2(0.0, 260.0))
		torso.apply_torque_impulse(f * 2200.0)
	else:
		torso.apply_central_impulse(Vector2(f * 360.0, -60.0))
		_get_lead_leg().apply_torque_impulse(-f * 4200.0)
	tsukuri_started.emit(judoka_id, tech)
	return true


func _tick_tsukuri(delta: float) -> void:
	if tsukuri_timer <= 0.0:
		return
	tsukuri_timer -= delta
	if tsukuri_timer > 0.0:
		return
	var tech: String = tsukuri_technique
	tsukuri_technique = ""
	if opponent == null or round_ended or opponent.round_ended or stun_timer > 0.0:
		return
	var dist: float = torso.global_position.distance_to(opponent.torso.global_position)
	if not is_gripping or dist > THROW_MAX_DIST + 20.0:
		return

	var fav_kuzushi: float = maxf(0.0, opponent.kuzushi) if tech == "seoi" else maxf(0.0, -opponent.kuzushi)
	if opponent.is_low_posture() and fav_kuzushi < 0.32:
		bogyo_flash = 0.18
		opponent.bogyo_flash = 0.42
		kuzushi = clampf(kuzushi + 0.25, -1.0, 1.0)
		action_timer = 0.22
		torso.apply_central_impulse(Vector2(float(-facing) * 520.0, 0.0))
		throw_blocked.emit(judoka_id, opponent.judoka_id, tech)
		return

	_execute_kake(opponent, tech, fav_kuzushi, false)


func _tick_shoot(delta: float) -> void:
	if shoot_timer <= 0.0:
		return
	if opponent != null and opponent.is_low_posture() and opponent.stun_timer <= 0.0:
		_opp_sprawled_during_shoot = true
	shoot_timer -= delta
	if shoot_timer > 0.0:
		return
	var tech: String = shoot_technique
	shoot_technique = ""
	if opponent == null or round_ended or opponent.round_ended or stun_timer > 0.0:
		return

	if _opp_sprawled_during_shoot and opponent.stun_timer <= 0.0:
		_opp_sprawled_during_shoot = false
		active_technique = ""
		action_timer = 0.28
		kuzushi = 0.35
		throw_cooldown = 0.55
		var f_s: float = float(facing)
		torso.apply_central_impulse(Vector2(-f_s * 680.0, 260.0))
		opponent.torso.apply_central_impulse(Vector2(f_s * 260.0, -40.0))
		opponent.sprawl_flash = 0.48
		sprawl_executed.emit(opponent.judoka_id, judoka_id)
		return

	_opp_sprawled_during_shoot = false
	var dist: float = torso.global_position.distance_to(opponent.torso.global_position)
	if dist > SHOOT_MAX_DIST + 26.0:
		return
	_execute_leg_kake(opponent, tech)


func _execute_leg_kake(target: Judoka, tech: String) -> void:
	var base_power: float = 1.10 if tech == "double_leg" else 1.02
	var power: float = base_power * get_throw_power_mult(tech)
	var f: float = float(facing)
	target.stun_timer = maxf(target.stun_timer, 1.08)
	target.getup_timer = 0.0
	target._set_throw_passthrough(0.32)
	target.kuzushi = -1.0
	target.mark_thrown(power)
	target.release_grip(false)
	release_grip(false)

	var lead_l: RigidBody2D = target._get_lead_leg()
	var trail_l: RigidBody2D = target._get_trail_leg()
	if tech == "double_leg":
		var base_dv := Vector2(f * 365.0, -135.0) * power
		var torque_imp: float = clampf(f * 5400.0 * power, -9500.0, 9500.0)
		target.torso.apply_central_impulse(base_dv * target.torso.mass)
		target.head.apply_central_impulse(base_dv * target.head.mass)
		target.front_arm.apply_central_impulse(base_dv * target.front_arm.mass)
		target.back_arm.apply_central_impulse(base_dv * target.back_arm.mass)
		lead_l.apply_central_impulse(Vector2(-f * 180.0, -240.0) * power * lead_l.mass)
		trail_l.apply_central_impulse(Vector2(-f * 165.0, -225.0) * power * trail_l.mass)
		target.torso.apply_torque_impulse(torque_imp)
		target.head.apply_torque_impulse(clampf(torque_imp * 0.12, -1100.0, 1100.0))
	else:
		var base_dv := Vector2(f * 290.0, -140.0) * power
		var torque_imp: float = clampf(f * 5100.0 * power, -9200.0, 9200.0)
		target.torso.apply_central_impulse(base_dv * target.torso.mass)
		target.head.apply_central_impulse(base_dv * target.head.mass)
		target.front_arm.apply_central_impulse(base_dv * target.front_arm.mass)
		target.back_arm.apply_central_impulse(base_dv * target.back_arm.mass)
		lead_l.apply_central_impulse(Vector2(-f * 200.0, -300.0) * power * lead_l.mass)
		trail_l.apply_central_impulse(Vector2(-f * 120.0, -140.0) * power * trail_l.mass)
		target.torso.apply_torque_impulse(torque_imp)
		target.head.apply_torque_impulse(clampf(torque_imp * 0.12, -1100.0, 1100.0))

	throw_executed.emit(judoka_id, tech, power)


func _execute_kake(target: Judoka, tech: String, fav_kuzushi: float, is_kaeshi: bool) -> void:
	var power: float
	var stun_dur: float
	var pass_dur: float
	if fav_kuzushi < 0.25:
		power = 0.42
		stun_dur = 0.36
		pass_dur = 0.0
	elif fav_kuzushi < 0.55:
		power = lerpf(0.76, 1.00, (fav_kuzushi - 0.25) / 0.30)
		stun_dur = 0.95
		pass_dur = 0.32
	else:
		power = lerpf(1.12, 1.32, clampf((fav_kuzushi - 0.55) / 0.45, 0.0, 1.0))
		stun_dur = 1.25
		pass_dur = 0.45 if tech == "seoi" else 0.35

	power *= get_throw_power_mult(tech)
	var f: float = float(facing)
	target.stun_timer = maxf(target.stun_timer, stun_dur)
	target.getup_timer = 0.0
	if pass_dur > 0.0:
		target._set_throw_passthrough(pass_dur)
	target.kuzushi = 1.0 if tech == "seoi" else -1.0
	target.mark_thrown(power)
	target.release_grip(false)
	release_grip(false)

	var lead_l: RigidBody2D = target._get_lead_leg()
	var trail_l: RigidBody2D = target._get_trail_leg()
	if tech == "seoi":
		var base_dv := Vector2(-f * 365.0, -315.0) * power
		var torque_imp: float = clampf(-f * 6900.0 * power, -10800.0, 10800.0)
		target.torso.apply_central_impulse(base_dv * target.torso.mass)
		target.head.apply_central_impulse(base_dv * target.head.mass)
		target.front_arm.apply_central_impulse(base_dv * target.front_arm.mass)
		target.back_arm.apply_central_impulse(base_dv * target.back_arm.mass)
		lead_l.apply_central_impulse((base_dv + Vector2(f * 80.0, -55.0)) * lead_l.mass)
		trail_l.apply_central_impulse((base_dv + Vector2(f * 70.0, -50.0)) * trail_l.mass)
		target.torso.apply_torque_impulse(torque_imp)
		target.head.apply_torque_impulse(clampf(torque_imp * 0.14, -1500.0, 1500.0))
		lead_l.apply_torque_impulse(clampf(torque_imp * 0.22, -2400.0, 2400.0))
		trail_l.apply_torque_impulse(clampf(torque_imp * 0.18, -2000.0, 2000.0))
	else:
		var base_dv := Vector2(f * 340.0, -95.0) * power
		var torque_imp: float = clampf(f * 4900.0 * power, -9000.0, 9000.0)
		target.torso.apply_central_impulse(base_dv * target.torso.mass)
		target.head.apply_central_impulse(base_dv * target.head.mass)
		target.front_arm.apply_central_impulse(base_dv * target.front_arm.mass)
		target.back_arm.apply_central_impulse(base_dv * target.back_arm.mass)
		lead_l.apply_central_impulse(Vector2(-f * 235.0, -205.0) * power * lead_l.mass)
		trail_l.apply_central_impulse(Vector2(-f * 205.0, -185.0) * power * trail_l.mass)
		target.torso.apply_torque_impulse(torque_imp)
		target.head.apply_torque_impulse(clampf(torque_imp * 0.12, -1100.0, 1100.0))
		lead_l.apply_torque_impulse(clampf(torque_imp * 0.24, -2200.0, 2200.0))
		trail_l.apply_torque_impulse(clampf(torque_imp * 0.20, -1800.0, 1800.0))

	if not is_kaeshi:
		throw_executed.emit(judoka_id, tech, power)


func _apply_passive_repose_damping() -> void:
	torso.angular_damp = 4.2
	head.angular_damp = 8.0
	front_arm.angular_damp = 6.5
	back_arm.angular_damp = 6.5
	front_leg.angular_damp = 5.0
	back_leg.angular_damp = 5.0
	torso.linear_damp = 1.6 if round_ended else 0.9


func _restore_active_damping() -> void:
	torso.angular_damp = 2.0
	head.angular_damp = 2.8
	front_arm.angular_damp = 2.2
	back_arm.angular_damp = 2.2
	front_leg.angular_damp = 2.0
	back_leg.angular_damp = 2.0
	torso.linear_damp = 0.65


func _execute_ground_burst() -> void:
	if opponent == null or upa_cooldown > 0.0:
		return
	var dir_to_opp: float = 1.0 if opponent.torso.global_position.x >= torso.global_position.x else -1.0
	if ground_role == "top":
		if stamina < GROUND_STEP_COST:
			return
		stamina = maxf(0.0, stamina - GROUND_STEP_COST)
		upa_cooldown = GROUND_STEP_COOLDOWN
		var step_dv := Vector2(dir_to_opp * 155.0, 55.0)
		for part: RigidBody2D in _get_all_parts():
			part.apply_central_impulse(step_dv * part.mass)
		torso.apply_torque_impulse(dir_to_opp * 4800.0)
		if is_gripping:
			opponent.torso.apply_central_impulse(Vector2(dir_to_opp * 60.0, 90.0))
		ground_step_executed.emit(judoka_id)
	else:
		if stamina < UPA_COST:
			return
		stamina = maxf(0.0, stamina - UPA_COST)
		upa_cooldown = UPA_COOLDOWN
		upa_flash = 0.44
		var bridge_dir: float = move_input if absf(move_input) > 0.2 else -dir_to_opp
		# Coordinated whole-body hip-bridge explosion (Upa) preserves joint integrity
		var my_dv := Vector2(bridge_dir * 205.0, -335.0)
		for part: RigidBody2D in _get_all_parts():
			part.apply_central_impulse(my_dv * part.mass)
		torso.apply_torque_impulse(-bridge_dir * 5400.0)
		var dist_opp: float = torso.global_position.distance_to(opponent.torso.global_position)
		if dist_opp <= 116.0:
			var resist: float = 0.56 if opponent.sprawling_active else 1.0
			var opp_dv := Vector2(bridge_dir * 275.0 * resist, -345.0 * resist)
			for opp_part: RigidBody2D in opponent._get_all_parts():
				opp_part.apply_central_impulse(opp_dv * opp_part.mass)
			opponent.torso.apply_torque_impulse(bridge_dir * 6200.0 * resist)
		upa_executed.emit(judoka_id)


func _apply_ground_pd(delta: float) -> void:
	framing_active = ground_role == "bottom" and posture_input > LOW_POSTURE_THRESHOLD and not sub_locked_as_defender
	sprawling_active = ground_role == "top" and posture_input > LOW_POSTURE_THRESHOLD and not sub_locked_as_attacker

	if sprawling_active:
		torso.linear_damp = 4.2
		torso.angular_damp = 6.5
		if stamina > 4.0:
			stamina = maxf(0.0, stamina - 5.0 * delta)
	else:
		torso.linear_damp = 1.85 if is_sweaty_slip() else 2.6
		torso.angular_damp = 4.0 if is_sweaty_slip() else 4.6
	head.angular_damp = 6.0
	front_arm.angular_damp = 4.8
	back_arm.angular_damp = 4.8
	front_leg.angular_damp = 4.8
	back_leg.angular_damp = 4.8

	var opp_dir: float = 1.0
	var dist_to_opp: float = 999.0
	var to_opp := Vector2.RIGHT
	if opponent != null:
		var diff: Vector2 = opponent.torso.global_position - torso.global_position
		dist_to_opp = diff.length()
		opp_dir = 1.0 if diff.x >= 0.0 else -1.0
		to_opp = diff / maxf(dist_to_opp, 0.001)

	var f: float = float(facing)
	if ground_role == "top":
		if absf(move_input) > 0.08:
			torso.apply_central_force(Vector2(move_input * 4800.0, 950.0))
		if sprawling_active:
			torso.apply_central_force(Vector2(0.0, 2400.0))
		elif dist_to_opp <= 110.0:
			torso.apply_central_force(Vector2(opp_dir * 650.0, 1400.0))
		var top_tilt_goal: float = clampf(opp_dir * 0.65, -1.25, 1.25)
		var top_err: float = wrapf(top_tilt_goal - torso.rotation, -PI, PI)
		torso.apply_torque(clampf(top_err * 95000.0 - torso.angular_velocity * 18000.0, -180000.0, 180000.0))
	elif ground_role == "bottom":
		if absf(move_input) > 0.08:
			torso.apply_central_force(Vector2(move_input * 4200.0, -1200.0))
			torso.apply_torque(-move_input * 36000.0)
		if framing_active and opponent != null and dist_to_opp <= 112.0:
			var push_away: Vector2 = -to_opp
			torso.apply_central_force(Vector2(push_away.x * 1250.0, 0.0))
			opponent.torso.apply_central_force(Vector2(-push_away.x * 2250.0, -900.0))
			if top_pressure_on_me > 0.35:
				stamina = maxf(0.0, stamina - 4.0 * delta)
	else:
		if absf(move_input) > 0.08:
			torso.apply_central_force(Vector2(move_input * 4200.0, -640.0))

	# Real physical stand-up push scaled by body mass to overcome gravity cleanly
	if standup_input:
		var freedom: float = clampf(1.0 - top_pressure_on_me * 0.68, 0.25, 1.0)
		var f_up: float = -17200.0 * freedom
		for part: RigidBody2D in _get_all_parts():
			part.apply_central_force(Vector2(0.0, f_up * (part.mass / 13.2)))
		var u_err: float = wrapf(0.0 - torso.rotation, -PI, PI)
		torso.apply_torque(clampf(u_err * KP_GETUP * freedom - torso.angular_velocity * KD_GETUP, -MAX_TORSO_TORQUE * 0.72, MAX_TORSO_TORQUE * 0.72))
		if top_pressure_on_me > 0.40:
			stamina = maxf(0.0, stamina - 12.0 * delta)
	elif is_physically_down() and dist_to_opp > 110.0 and absf(torso.global_position.x) > 335.0:
		# Corner face-down anti-stall safety
		var center_dir: float = -signf(torso.global_position.x)
		torso.apply_central_force(Vector2(center_dir * 900.0, -1400.0))
		torso.apply_torque(clampf(wrapf(0.0 - torso.rotation, -PI, PI) * 85000.0, -120000.0, 120000.0))

	_apply_relative_limb_pd(head, clampf(-torso.rotation * 0.12, -0.22, 0.22), KP_HEAD * 0.65, KD_HEAD, MAX_HEAD_TORQUE * 0.65, 0.65)
	var lead_arm: RigidBody2D = _get_lead_arm()
	var trail_arm: RigidBody2D = _get_trail_arm()
	var lead_leg: RigidBody2D = _get_lead_leg()
	var trail_leg: RigidBody2D = _get_trail_leg()
	var arm_target: float = -f * 1.15 if framing_active else (-f * 0.85 if sprawling_active else -f * 0.55)
	var leg_target: float = -f * 0.72 if ground_role == "bottom" else (f * 0.45 if sprawling_active else -f * 0.25)
	_apply_relative_limb_pd(lead_arm, arm_target, KP_ARM * 0.75, KD_ARM, MAX_ARM_TORQUE * 0.75, 0.85)
	_apply_relative_limb_pd(trail_arm, arm_target * 0.85, KP_ARM * 0.65, KD_ARM, MAX_ARM_TORQUE * 0.65, 0.75)
	_apply_relative_limb_pd(lead_leg, leg_target, KP_LEG * 0.55, KD_LEG, MAX_LEG_TORQUE * 0.55, 0.75)
	_apply_relative_limb_pd(trail_leg, -leg_target * 0.65, KP_LEG * 0.45, KD_LEG, MAX_LEG_TORQUE * 0.45, 0.65)


func _apply_balance_pd(delta: float) -> void:
	if round_ended and not is_winner:
		framing_active = false
		sprawling_active = false
		_apply_passive_repose_damping()
		return
	if stun_timer > 0.0:
		framing_active = false
		sprawling_active = false
		_apply_passive_repose_damping()
		return
	if in_ground_exchange:
		_apply_ground_pd(delta)
		return
	framing_active = false
	sprawling_active = false
	var motors_off: bool = is_downed
	if motors_off:
		_apply_passive_repose_damping()
		return

	_restore_active_damping()
	var f: float = float(facing)
	var is_getting_up: bool = getup_timer > 0.0 and not round_ended
	var is_shooting: bool = active_technique == "double_leg" or active_technique == "single_leg"
	var tilt: float = absf(torso.rotation)
	var kuzushi_mult: float = clampf(1.0 - absf(kuzushi) * 0.30, 0.58, 1.0)
	var tilt_mult: float = 1.0 if is_getting_up else clampf(1.0 - maxf(0.0, tilt - 0.55) / 0.85, 0.0, 1.0)
	var posture_factor: float = tilt_mult * kuzushi_mult

	var foot_bottom: float = maxf(front_leg.global_position.y, back_leg.global_position.y) + 36.0
	var grounded: bool = foot_bottom >= -18.0 or is_getting_up

	var crouch_offset: float = posture_input * 20.0
	if active_technique == "seoi":
		crouch_offset = 30.0
	elif is_shooting:
		crouch_offset = 34.0
	elif ambient_idle:
		crouch_offset = 5.0 + sin(age_timer * 2.4 + float(judoka_id) * 1.4) * 3.8
	var target_y: float = TARGET_TORSO_Y + clampf(crouch_offset, -10.0, 36.0)

	if grounded and posture_factor > 0.05:
		var height_err: float = target_y - torso.global_position.y
		var kp_h: float = 1900.0 if is_getting_up else KP_HEIGHT
		var kd_h: float = 180.0 if is_getting_up else KD_HEIGHT
		var fy: float = height_err * kp_h - torso.linear_velocity.y * kd_h
		fy = clampf(fy, -MAX_UP_FORCE, 4500.0) * posture_factor
		torso.apply_central_force(Vector2(0.0, fy))

		if not is_getting_up and not round_ended and absf(move_input) > 0.05:
			var speed_mult: float = get_walk_speed_mult()
			if is_low_posture():
				speed_mult *= LOW_POSTURE_SPEED_MULT
			if is_gripping:
				speed_mult *= 0.78
			var desired_vx: float = move_input * WALK_SPEED * speed_mult
			var vx_err: float = desired_vx - torso.linear_velocity.x
			var fx: float = clampf(vx_err * WALK_ACCEL_GAIN, -WALK_FORCE, WALK_FORCE) * posture_factor
			torso.apply_central_force(Vector2(fx, 0.0))
			walk_phase += delta * (7.4 * absf(move_input) * speed_mult) * signf(move_input * f)
			var cur_sin: float = sin(walk_phase)
			var cur_sign: int = 1 if cur_sin >= 0.0 else -1
			if absf(cur_sin) > 0.78 and cur_sign != _last_walk_sin_sign and _footstep_cooldown <= 0.0:
				_last_walk_sin_sign = cur_sign
				_footstep_cooldown = 0.24
				footstep_triggered.emit(judoka_id, clampf(absf(torso.linear_velocity.x) / WALK_SPEED, 0.35, 1.0))
		elif not is_getting_up:
			var fx_brake: float = clampf(-torso.linear_velocity.x * STOP_BRAKE_GAIN, -STOP_BRAKE_FORCE, STOP_BRAKE_FORCE) * posture_factor
			torso.apply_central_force(Vector2(fx_brake, 0.0))
			walk_phase = lerpf(walk_phase, 0.0, minf(1.0, delta * 9.0))
			_last_walk_sin_sign = 0

	var target_torso_rot: float = 0.0 if is_getting_up else (move_input * 0.10 + kuzushi * -0.24 * f)
	if ambient_idle and not is_getting_up:
		target_torso_rot = f * 0.07 + sin(age_timer * 1.7 + float(judoka_id)) * 0.032
	if not is_getting_up and active_technique == "seoi":
		target_torso_rot = f * 0.44
	elif not is_getting_up and active_technique == "osoto":
		target_torso_rot = f * 0.22
	elif not is_getting_up and is_shooting:
		target_torso_rot = f * 0.62
	var torso_err: float = wrapf(target_torso_rot - torso.rotation, -PI, PI)
	var kp_t: float = KP_GETUP if is_getting_up else KP_TORSO
	var kd_t: float = KD_GETUP if is_getting_up else KD_TORSO
	torso.apply_torque(clampf(torso_err * kp_t - torso.angular_velocity * kd_t, -MAX_TORSO_TORQUE, MAX_TORSO_TORQUE) * posture_factor)

	var head_rel_target: float = clampf(-torso.rotation * 0.10, -0.24, 0.24)
	_apply_relative_limb_pd(head, head_rel_target, KP_HEAD, KD_HEAD, MAX_HEAD_TORQUE, maxf(0.35, posture_factor))

	var walk_swing: float = sin(walk_phase) * 0.28 if (not is_getting_up and not round_ended and absf(move_input) > 0.05) else 0.0
	var lead_leg: RigidBody2D = _get_lead_leg()
	var trail_leg: RigidBody2D = _get_trail_leg()
	var lead_leg_rel: float = clampf(walk_swing, -1.05, 1.05)
	var trail_leg_rel: float = clampf(-walk_swing, -1.05, 1.05)
	if not is_getting_up and active_technique == "osoto":
		lead_leg_rel = -f * 0.90 if (tsukuri_timer > 0.0 or action_timer > 0.18) else f * 0.36
	elif not is_getting_up and active_technique == "seoi":
		lead_leg_rel = -f * 0.32
		trail_leg_rel = f * 0.32
	elif not is_getting_up and is_shooting:
		lead_leg_rel = -f * 0.55
		trail_leg_rel = f * 0.68
	_apply_relative_limb_pd(lead_leg, lead_leg_rel, KP_LEG, KD_LEG, MAX_LEG_TORQUE, posture_factor)
	_apply_relative_limb_pd(trail_leg, trail_leg_rel, KP_LEG, KD_LEG, MAX_LEG_TORQUE, posture_factor)

	var lead_arm: RigidBody2D = _get_lead_arm()
	var trail_arm: RigidBody2D = _get_trail_arm()
	var lead_arm_rel: float = -f * 0.45
	var trail_arm_rel: float = -f * 0.30
	if ambient_idle and not is_getting_up:
		var sway: float = sin(age_timer * 2.4 + float(judoka_id) * 0.9) * 0.14
		lead_arm_rel = -f * (0.62 + sway)
		trail_arm_rel = -f * (0.38 - sway * 0.6)
	if not is_getting_up and active_technique == "seoi":
		lead_arm_rel = -f * 1.75
		trail_arm_rel = -f * 1.55
	elif not is_getting_up and active_technique == "osoto":
		lead_arm_rel = -f * 1.15
		trail_arm_rel = -f * 0.90
	elif not is_getting_up and is_shooting:
		lead_arm_rel = -f * 1.25
		trail_arm_rel = -f * 1.10
	elif not is_getting_up and is_gripping and opponent != null:
		var aim_vec: Vector2 = opponent.get_lapel_world_pos() - lead_arm.global_position
		var global_aim: float = aim_vec.angle() - PI * 0.5
		lead_arm_rel = clampf(wrapf(global_aim - torso.rotation, -PI, PI), -2.15, 2.15)

	_apply_relative_limb_pd(lead_arm, lead_arm_rel, KP_ARM, KD_ARM, MAX_ARM_TORQUE, posture_factor)
	_apply_relative_limb_pd(trail_arm, trail_arm_rel, KP_ARM, KD_ARM, MAX_ARM_TORQUE, posture_factor)


func _apply_relative_limb_pd(body: RigidBody2D, rel_target: float, kp: float, kd: float, max_t: float, factor: float) -> void:
	var rel_rot: float = wrapf(body.rotation - torso.rotation, -PI, PI)
	var err: float = rel_target - rel_rot
	var rel_ang_vel: float = body.angular_velocity - torso.angular_velocity
	var tq: float = clampf(err * kp - rel_ang_vel * kd, -max_t, max_t) * factor
	body.apply_torque(tq)


func _enforce_safety_limits() -> void:
	for body: RigidBody2D in _get_all_parts():
		if body.linear_velocity.length() > MAX_LINEAR_SPEED:
			body.linear_velocity = body.linear_velocity.normalized() * MAX_LINEAR_SPEED
		body.angular_velocity = clampf(body.angular_velocity, -MAX_ANGULAR_SPEED, MAX_ANGULAR_SPEED)

	var neck_rel: float = wrapf(head.rotation - torso.rotation, -PI, PI)
	if absf(neck_rel) > 0.36:
		var clamped_rot: float = torso.rotation + clampf(neck_rel, -0.36, 0.36)
		var neck_world: Vector2 = torso.to_global(TORSO_NECK_LOCAL)
		var head_origin: Vector2 = neck_world - HEAD_NECK_LOCAL.rotated(clamped_rot)
		var xf := Transform2D(clamped_rot, head_origin)
		PhysicsServer2D.body_set_state(head.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, xf)
		head.angular_velocity = lerpf(head.angular_velocity, torso.angular_velocity, 0.85)
		head.linear_velocity = head.linear_velocity.lerp(torso.linear_velocity, 0.65)

	if stun_timer > 0.0 or is_downed or (round_ended and not is_winner):
		head.angular_velocity *= 0.86
		front_arm.angular_velocity *= 0.90
		back_arm.angular_velocity *= 0.90

	var f: float = float(_spawn_facing)
	_guard_joint_anchor(head, TORSO_NECK_LOCAL, HEAD_NECK_LOCAL)
	_guard_joint_anchor(front_arm, Vector2(f * SHOULDER_X, -22.0), LIMB_SHOULDER_LOCAL)
	_guard_joint_anchor(back_arm, Vector2(-f * SHOULDER_X, -22.0), LIMB_SHOULDER_LOCAL)
	_guard_joint_anchor(front_leg, Vector2(f * HIP_X, 28.0), LIMB_HIP_LOCAL)
	_guard_joint_anchor(back_leg, Vector2(-f * HIP_X, 28.0), LIMB_HIP_LOCAL)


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


func _check_ground_slam() -> void:
	if round_ended or age_timer < 0.45 or impact_debounce > 0.0 or thrown_timer <= 0.0 or thrown_power < 0.55:
		return
	var is_low: bool = torso.global_position.y >= -46.0
	var is_down_angle: bool = absf(get_back_dot()) >= 0.40 or absf(torso.rotation) >= 0.80
	if not (is_low and is_down_angle):
		return
	var speed: float = maxf(absf(last_torso_vel.y), last_torso_vel.length() * 0.65)
	if speed < 105.0 and absf(torso.rotation) < 0.85:
		return
	impact_debounce = 0.55
	impact_reported.emit(judoka_id, maxf(speed, 120.0), get_back_dot(), "torso_slam")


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


func _draw_tapered_limb(vis: Node2D, a: Vector2, b: Vector2, wa: float, wb: float, fill: Color, outline: Color) -> void:
	var d: Vector2 = b - a
	var dir: Vector2 = d.normalized() if d.length_squared() > 0.001 else Vector2.DOWN
	var perp := Vector2(-dir.y, dir.x)
	var poly := PackedVector2Array([
		a + perp * wa,
		a - perp * wa,
		b - perp * wb,
		b + perp * wb,
	])
	vis.draw_colored_polygon(poly, fill)
	var ring := PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[0]])
	vis.draw_polyline(ring, outline, 1.5)


func _draw_torso() -> void:
	var vis: Node2D = torso.get_node("Visual") as Node2D
	var f: float = float(facing)
	if attire_mode == "nogi" and wrestling_singlet:
		vis.draw_rect(Rect2(-16.5, -30.0, 33.0, 14.0), _skin_color)
		var singlet := PackedVector2Array([
			Vector2(-17.0, -18.0), Vector2(17.0, -18.0),
			Vector2(18.0, 38.0), Vector2(-18.0, 38.0),
		])
		vis.draw_colored_polygon(singlet, _gi_main)
		var stripe := PackedVector2Array([
			Vector2(f * 6.0, -18.0), Vector2(f * 17.0, -18.0),
			Vector2(f * 18.0, 38.0), Vector2(f * 8.0, 38.0),
		])
		vis.draw_colored_polygon(stripe, _accent_col)
		vis.draw_rect(Rect2(-13.5, -32.0, 5.5, 16.0), _accent_col)
		vis.draw_rect(Rect2(8.0, -32.0, 5.5, 16.0), _accent_col)
		vis.draw_rect(Rect2(-18.0, 14.0, 36.0, 24.0), _shorts_col)
		vis.draw_line(Vector2(-18.0, 14.0), Vector2(18.0, 14.0), _gi_lapel, 2.5)
		vis.draw_polyline(PackedVector2Array([singlet[0], singlet[1], singlet[2], singlet[3], singlet[0]]), _gi_outline, 1.8)
	elif attire_mode == "nogi":
		var rash := PackedVector2Array([
			Vector2(-18.5, -31.0),
			Vector2(18.5, -31.0),
			Vector2(17.5, 16.0),
			Vector2(-17.5, 16.0),
		])
		vis.draw_colored_polygon(rash, _gi_main)
		var side_panel := PackedVector2Array([
			Vector2(f * 3.0, -31.0),
			Vector2(f * 18.5, -31.0),
			Vector2(f * 17.5, 16.0),
			Vector2(f * 4.5, 16.0),
		])
		vis.draw_colored_polygon(side_panel, _accent_col)
		vis.draw_line(Vector2(-18.0, -28.0), Vector2(18.0, -28.0), _gi_lapel, 3.2)
		vis.draw_polyline(PackedVector2Array([rash[0], rash[1], rash[2], rash[3], rash[0]]), _gi_outline, 1.8)
		# Grappling shorts waistband and hip block
		vis.draw_rect(Rect2(-18.5, 12.0, 37.0, 26.0), _shorts_col)
		vis.draw_rect(Rect2(-18.5, 12.0, 37.0, 5.0), _gi_lapel)
		vis.draw_rect(Rect2(-18.5, 12.0, 37.0, 26.0), _gi_outline, false, 1.8)
	else:
		var jacket := PackedVector2Array([
			Vector2(-19.5, -32.0),
			Vector2(19.5, -32.0),
			Vector2(21.5, 16.0),
			Vector2(18.0, 38.0),
			Vector2(-18.0, 38.0),
			Vector2(-21.5, 16.0),
		])
		vis.draw_colored_polygon(jacket, _gi_main)
		var chest_shade := PackedVector2Array([
			Vector2(f * 3.0, -32.0),
			Vector2(f * 19.5, -32.0),
			Vector2(f * 21.5, 14.0),
			Vector2(f * 18.0, 38.0),
			Vector2(-f * 4.0, 38.0),
			Vector2(f * 2.0, 0.0),
		])
		vis.draw_colored_polygon(chest_shade, _gi_shade)
		vis.draw_line(Vector2(-14.0, -18.0), Vector2(14.0, -18.0), _gi_lapel.lerp(_gi_main, 0.55), 1.0)
		vis.draw_line(Vector2(-16.0, -6.0), Vector2(16.0, -6.0), _gi_lapel.lerp(_gi_main, 0.55), 1.0)
		var collar_back := PackedVector2Array([
			Vector2(-f * 10.0, -32.0), Vector2(f * 0.5, -32.0), Vector2(f * 9.0, 4.0), Vector2(f * 1.5, 8.0),
		])
		vis.draw_colored_polygon(collar_back, _gi_lapel)
		var collar_front := PackedVector2Array([
			Vector2(f * 12.5, -32.0), Vector2(f * 2.5, -32.0), Vector2(-f * 6.0, 3.5), Vector2(f * 2.5, 8.0),
		])
		vis.draw_colored_polygon(collar_front, _gi_main)
		vis.draw_line(Vector2(f * 12.5, -32.0), Vector2(-f * 5.0, 5.5), _gi_outline, 2.0)
		vis.draw_line(Vector2(-f * 10.0, -32.0), Vector2(f * 8.5, 5.5), _gi_lapel.darkened(0.2), 2.0)
		vis.draw_line(Vector2(f * 3.0, 14.0), Vector2(f * 5.0, 37.5), _gi_lapel.darkened(0.15), 1.6)
		vis.draw_polyline(PackedVector2Array([
			Vector2(-19.5, -32.0), Vector2(19.5, -32.0), Vector2(21.5, 16.0), Vector2(18.0, 38.0),
			Vector2(-18.0, 38.0), Vector2(-21.5, 16.0), Vector2(-19.5, -32.0)
		]), _gi_outline, 1.8)
		vis.draw_rect(Rect2(-21.5, 5.5, 43.0, 8.5), _belt_color)
		vis.draw_line(Vector2(-21.5, 9.75), Vector2(21.5, 9.75), _belt_color.lightened(0.14), 1.0)
		var knot_x: float = f * 7.0
		var tail_a := PackedVector2Array([
			Vector2(knot_x - 2.0, 13.0), Vector2(knot_x - 8.5 + _belt_sway * 0.6, 30.0),
			Vector2(knot_x - 2.5 + _belt_sway * 0.6, 31.0), Vector2(knot_x + 2.0, 13.0),
		])
		var tail_b := PackedVector2Array([
			Vector2(knot_x + 1.0, 13.0), Vector2(knot_x + 5.0 + _belt_sway * 0.8, 28.0),
			Vector2(knot_x + 10.5 + _belt_sway * 0.8, 27.0), Vector2(knot_x + 4.5, 13.0),
		])
		vis.draw_colored_polygon(tail_a, _belt_color)
		vis.draw_colored_polygon(tail_b, _belt_color)
		vis.draw_rect(Rect2(knot_x - 5.0, 4.5, 10.0, 11.0), _belt_color.lightened(0.08))
		vis.draw_rect(Rect2(knot_x - 5.0, 4.5, 10.0, 11.0), Color("0e0c0a"), false, 1.3)

	if is_low_posture() and not round_ended and not in_ground_exchange:
		vis.draw_arc(Vector2(0.0, 12.0), 28.0, 0.28, PI - 0.28, 16, Color("6ca3d6", 0.55), 2.4)
	if framing_active and not round_ended:
		vis.draw_arc(Vector2(f * 12.0, -4.0), 26.0, -1.0, 1.0, 14, Color("72c79a", 0.62), 2.8)
	if upa_flash > 0.0:
		vis.draw_arc(Vector2(0.0, 16.0), 36.0, 0.0, TAU, 22, Color("5ad1eb", minf(1.0, upa_flash * 2.2)), 3.6)
	if bogyo_flash > 0.0:
		vis.draw_arc(Vector2(f * 14.0, -4.0), 25.0, -1.1, 1.1, 14, Color("72c79a", bogyo_flash * 2.4), 3.8)
	if sprawl_flash > 0.0:
		vis.draw_arc(Vector2(f * 10.0, 16.0), 34.0, -0.4, PI + 0.4, 20, Color("48c2e0", minf(1.0, sprawl_flash * 2.2)), 4.2)
	if kaeshi_flash > 0.0:
		vis.draw_arc(Vector2.ZERO, 35.0, 0.0, TAU, 24, Color("f5b942", minf(1.0, kaeshi_flash * 2.0)), 4.0)


func _draw_head() -> void:
	var vis: Node2D = head.get_node("Visual") as Node2D
	var f: float = float(facing)
	vis.draw_rect(Rect2(-5.5, 10.0, 11.0, 8.0), _skin_shade)
	vis.draw_circle(Vector2.ZERO, 14.8, _skin_color)
	vis.draw_arc(Vector2.ZERO, 14.8, 0.0, TAU, 24, _skin_shade.darkened(0.18), 1.5)
	var hair_pts := PackedVector2Array()
	for i in range(13):
		var a: float = lerpf(PI * 0.88, TAU * 0.96, float(i) / 12.0)
		var r: float = 15.6 if i > 0 and i < 12 else 14.4
		var pt := Vector2(cos(a) * r, sin(a) * r - 1.2)
		if f < 0.0:
			pt.x = -pt.x
		hair_pts.append(pt)
	hair_pts.append(Vector2(-f * 13.5, 3.0))
	vis.draw_colored_polygon(hair_pts, _hair_color)
	vis.draw_circle(Vector2(-f * 2.8, 2.0), 3.1, _skin_shade)
	vis.draw_line(Vector2(f * 3.0, 10.5), Vector2(f * 11.0, 8.0), _skin_shade.darkened(0.12), 1.5)
	vis.draw_line(Vector2(f * 4.0, -3.2), Vector2(f * 11.8, -1.3), _hair_color, 2.1)
	vis.draw_line(Vector2(f * 6.5, 0.8), Vector2(f * 10.4, 0.8), _hair_color, 1.8)
	vis.draw_line(Vector2(f * 13.5, 0.5), Vector2(f * 14.7, 3.6), _skin_shade.darkened(0.25), 1.4)
	vis.draw_line(Vector2(f * 7.2, 6.2), Vector2(f * 11.6, 5.7), _skin_shade.darkened(0.35), 1.4)


func _draw_leg(body: RigidBody2D) -> void:
	var vis: Node2D = body.get_node("Visual") as Node2D
	var is_lead: bool = body == _get_lead_leg()
	var f: float = float(facing)
	var col: Color = _gi_main if is_lead else _gi_shade
	var skin_col: Color = _skin_color if is_lead else _skin_shade
	var hip := Vector2(0.0, -32.0)

	var ankle := Vector2(0.0, 26.0)
	var is_shooting: bool = active_technique == "double_leg" or active_technique == "single_leg"
	var grounded_ik: bool = stun_timer <= 0.0 and not is_downed and absf(torso.rotation) < 0.72 and active_technique != "osoto"
	if grounded_ik:
		var hip_world: Vector2 = body.to_global(hip)
		var stance_x: float = f * (6.0 if is_lead else -5.0)
		if is_low_posture() or active_technique == "seoi" or is_shooting:
			stance_x = f * (13.0 if is_lead else -14.0)
		var ankle_world := Vector2(hip_world.x + stance_x, -9.0)
		if absf(move_input) > 0.08 and not round_ended:
			var swing_val: float = sin(walk_phase) * (1.0 if is_lead else -1.0)
			ankle_world.x += swing_val * 6.0
			ankle_world.y -= maxf(0.0, swing_val) * 7.0
		var local_target: Vector2 = body.to_local(ankle_world)
		if local_target.distance_to(hip) > 18.0:
			ankle = local_target

	ankle = _clamp_ik_target(hip, ankle, LEG_UPPER_LEN + LEG_LOWER_LEN - 0.5)
	var knee: Vector2 = _solve_2bone_ik(hip, ankle, LEG_UPPER_LEN, LEG_LOWER_LEN, -f)

	if attire_mode == "nogi":
		var shorts_col: Color = _shorts_col if is_lead else _shorts_col.darkened(0.22)
		var mid_thigh: Vector2 = hip.lerp(knee, 0.72)
		_draw_tapered_limb(vis, hip, mid_thigh, 10.6, 9.2, shorts_col, _gi_outline)
		_draw_tapered_limb(vis, mid_thigh, knee, 7.6, 6.8, skin_col, _skin_shade.darkened(0.22))
		_draw_tapered_limb(vis, knee, ankle, 6.8, 5.2, skin_col, _skin_shade.darkened(0.22))
		vis.draw_circle(knee, 6.4, skin_col)
		vis.draw_arc(knee, 6.4, -0.8, 0.8, 8, _skin_shade.darkened(0.2), 1.2)
		var s_dir: Vector2 = (mid_thigh - hip).normalized()
		var s_perp := Vector2(-s_dir.y, s_dir.x)
		vis.draw_line(mid_thigh - s_perp * 9.0, mid_thigh + s_perp * 9.0, _gi_lapel, 2.0)
	else:
		_draw_tapered_limb(vis, hip, knee, 11.2, 9.6, col, _gi_outline)
		_draw_tapered_limb(vis, knee, ankle, 9.6, 8.2, col, _gi_outline)
		vis.draw_circle(knee, 8.8, col)
		vis.draw_line(knee + Vector2(-f * 4.5, 0.0), knee + Vector2(f * 3.5, 2.0), _gi_lapel.darkened(0.25), 1.6)
		var shin_dir: Vector2 = (ankle - knee).normalized()
		var shin_perp := Vector2(-shin_dir.y, shin_dir.x)
		vis.draw_line(ankle - shin_dir * 3.5 - shin_perp * 8.0, ankle - shin_dir * 3.5 + shin_perp * 8.0, _gi_lapel.darkened(0.18), 2.0)

	var foot_poly := PackedVector2Array([
		ankle + Vector2(-f * 5.8, -1.0),
		ankle + Vector2(f * 5.5, -1.0),
		ankle + Vector2(f * 13.5, 6.2),
		ankle + Vector2(f * 12.2, 9.5),
		ankle + Vector2(-f * 6.5, 9.5),
	])
	vis.draw_colored_polygon(foot_poly, skin_col)
	vis.draw_polyline(PackedVector2Array([foot_poly[0], foot_poly[1], foot_poly[2], foot_poly[3], foot_poly[4], foot_poly[0]]), _skin_shade.darkened(0.25), 1.3)


func _draw_arm(body: RigidBody2D) -> void:
	var vis: Node2D = body.get_node("Visual") as Node2D
	var is_lead: bool = body == _get_lead_arm()
	var f: float = float(facing)
	var col: Color = _gi_main if is_lead else _gi_shade
	var skin_col: Color = _skin_color if is_lead else _skin_shade
	var shoulder := Vector2(0.0, -22.0)

	var hand := Vector2(f * 5.0, 22.0)
	if is_lead and is_gripping:
		hand = body.to_local(opponent.get_lapel_world_pos())
	elif not is_lead and is_secondary_gripping and opponent != null:
		hand = body.to_local(opponent.get_secondary_target_world_pos())
	elif (sub_locked_as_attacker or sub_locked_as_defender) and opponent != null:
		hand = body.to_local(ground_sub_target_pos)
	elif framing_active and opponent != null:
		hand = body.to_local(opponent.torso.global_position)
	elif stun_timer <= 0.0 and not is_downed:
		if active_technique == "seoi":
			hand = body.to_local(torso.to_global(Vector2(f * (16.0 if is_lead else 7.0), -44.0)))
		elif active_technique == "osoto":
			hand = body.to_local(torso.to_global(Vector2(f * (34.0 if is_lead else 26.0), -20.0)))
		elif active_technique == "double_leg" or active_technique == "single_leg":
			hand = body.to_local(torso.to_global(Vector2(f * (38.0 if is_lead else 30.0), 16.0)))
		elif not round_ended:
			hand = body.to_local(torso.to_global(Vector2(f * (29.0 if is_lead else 18.0), -10.0 if is_lead else -2.0)))

	hand = _clamp_ik_target(shoulder, hand, ARM_UPPER_LEN + ARM_LOWER_LEN - 0.5)
	var elbow: Vector2 = _solve_2bone_ik(shoulder, hand, ARM_UPPER_LEN, ARM_LOWER_LEN, f)

	if attire_mode == "nogi" and wrestling_singlet:
		_draw_tapered_limb(vis, shoulder, elbow, 7.6, 6.2, skin_col, _skin_shade.darkened(0.24))
		_draw_tapered_limb(vis, elbow, hand, 5.8, 4.6, skin_col, _skin_shade.darkened(0.24))
		vis.draw_circle(elbow, 5.4, skin_col)
	elif attire_mode == "nogi":
		var rash_col: Color = _accent_col if is_lead else _accent_col.darkened(0.22)
		var short_sleeve_end: Vector2 = shoulder.lerp(elbow, 0.58)
		_draw_tapered_limb(vis, shoulder, short_sleeve_end, 8.8, 7.6, rash_col, _gi_outline)
		_draw_tapered_limb(vis, short_sleeve_end, elbow, 6.2, 5.4, skin_col, _skin_shade.darkened(0.22))
		_draw_tapered_limb(vis, elbow, hand, 5.4, 4.4, skin_col, _skin_shade.darkened(0.22))
		vis.draw_circle(elbow, 5.2, skin_col)
	else:
		_draw_tapered_limb(vis, shoulder, elbow, 9.5, 8.2, col, _gi_outline)
		var forearm_vec: Vector2 = hand - elbow
		var cuff_pt: Vector2 = elbow + forearm_vec * 0.72
		_draw_tapered_limb(vis, elbow, cuff_pt, 8.2, 7.0, col, _gi_outline)
		vis.draw_circle(elbow, 7.6, col)
		vis.draw_line(elbow - Vector2(f * 3.0, 2.0), elbow + Vector2(f * 3.0, 2.0), _gi_lapel.darkened(0.25), 1.5)
		_draw_tapered_limb(vis, cuff_pt, hand, 5.2, 4.6, skin_col, _skin_shade.darkened(0.25))

	vis.draw_circle(hand, 6.8, skin_col)
	vis.draw_arc(hand, 6.8, 0.0, TAU, 16, _skin_shade.darkened(0.28), 1.4)
	if is_lead and is_gripping:
		vis.draw_arc(hand, 8.4, 0.0, TAU, 16, Color("e3b24c"), 2.0)
	elif not is_lead and is_secondary_gripping:
		vis.draw_arc(hand, 7.6, 0.0, TAU, 16, Color("5ad1eb") if is_sweaty_slip() else Color("e3b24c"), 1.8)
	if grip_break_flash > 0.0 and is_lead:
		vis.draw_arc(hand, 13.5, 0.0, TAU, 16, Color("e06a4a", grip_break_flash * 3.0), 2.6)
