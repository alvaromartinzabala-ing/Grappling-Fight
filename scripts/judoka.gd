class_name Judoka
extends Node2D

signal impact_reported(judoka_id: int, impact_speed: float, back_dot: float, body_part: String)
signal grip_changed(judoka_id: int, active: bool)
signal grip_broken(breaker_id: int)
signal grip_state_changed(player_id: int, event_type: String, tier: int)
signal feint_chain_event(player_id: int, event_type: String, from_tech: String, to_tech: String)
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
signal impact_consequence(judoka_id: int, kind: String, intensity: float, world_pos: Vector2)

const TOTAL_BODY_MASS: float = 17.25
const TARGET_TORSO_Y: float = -96.0
const WALK_SPEED: float = 205.0
const WALK_ACCEL_GAIN: float = 72.0
const WALK_FORCE: float = 9000.0
const STOP_BRAKE_GAIN: float = 48.0
const STOP_BRAKE_FORCE: float = 5400.0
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
const GRIP_STIFFNESS: float = 58.0
const GRIP_DAMPING: float = 13.5
const SECONDARY_GRIP_STIFFNESS: float = 42.0
const SECONDARY_GRIP_DAMPING: float = 11.5
const SWEAT_STAMINA_THRESHOLD: float = 35.0
const DOMINANT_GRIP_COST: float = 10.0
const DOMINANT_GRIP_MIN_STAMINA: float = 18.0
const DOMINANT_GRIP_COOLDOWN: float = 0.55
const DOMINANT_GRIP_RANGE_GI: float = 105.0
const DOMINANT_GRIP_RANGE_NOGI: float = 92.0
const DOMINANT_KUZUSHI_MULT: float = 1.18
const DOMINANT_TSUKURI_PENALTY: float = 0.025
const GRIP_BREAK_DEF_COST: float = 11.0
const GRIP_BREAK_ATT_COST: float = 14.0
const GRIP_BREAK_DOM_ATT_COST: float = 16.0
const GRIP_BREAK_IMMUNITY_GI: float = 0.50
const GRIP_BREAK_IMMUNITY_NOGI: float = 0.65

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
const UCHI_MATA_TSUKURI: float = 0.21
const UCHI_MATA_COST: float = 30.0
const UCHI_MATA_COOLDOWN: float = 0.74
const SUPLEX_TSUKURI: float = 0.23
const SUPLEX_MIN_ENTRY: float = 0.16
const SUPLEX_COST: float = 16.0
const SUPLEX_MIN_STAMINA: float = 22.0
const SUPLEX_MAX_DIST: float = 88.0
const SUPLEX_COOLDOWN: float = 0.80
const SUPLEX_SLAM_MULT: float = 1.15
const SINGLE_LEG_TRIP_COST: float = 28.0
const SINGLE_LEG_TRIP_COOLDOWN: float = 0.82
const FEINT_CANCEL_WINDOW: float = 0.13
const FEINT_CANCEL_COST: float = 6.0
const FEINT_CANCEL_MIN_STAMINA: float = 8.0
const FEINT_CANCEL_COOLDOWN: float = 0.70
const FEINT_CHAIN_WINDOW: float = 0.78
const FEINT_BAIT_REACT_WINDOW: float = 0.32
const FEINT_BAITED_DURATION: float = 0.58
const FEINT_BAIT_KUZUSHI: float = 0.16
const CHAIN_ENTRY_SPEEDUP: float = 0.04
const CHAIN_MIN_ENTRY_TIME: float = 0.15
const CHAIN_KUZUSHI_BONUS: float = 0.18
const CHAIN_BAITED_BLOCK_PENALTY: float = 0.14
const SEOI_COOLDOWN: float = 0.72
const OSOTO_COOLDOWN: float = 0.68
const FEINT_COOLDOWN: float = 0.32
const UPA_COST: float = 20.0
const UPA_COOLDOWN: float = 0.58
const GROUND_STEP_COST: float = 16.0
const GROUND_STEP_COOLDOWN: float = 0.52
const GROUND_GRIP_BREAK_BONUS: float = 28.0

const UKEMI_WINDOW_SEC: float = 0.22
const UKEMI_ANIM_SEC: float = 0.28
const HEAD_SLAM_SPEED_MIN: float = 148.0
const FACEPLANT_SPEED_MIN: float = 145.0
const HEAVY_FALL_SPEED_MIN: float = 155.0
const DAZED_HEAD_MIN: float = 0.65
const DAZED_HEAD_MAX: float = 0.95
const DAZED_HEAVY_MIN: float = 0.25
const DAZED_HEAVY_MAX: float = 0.40
const STAMINA_HEAD_MIN: float = 18.0
const STAMINA_HEAD_MAX: float = 26.0
const STAMINA_HEAVY_MIN: float = 10.0
const STAMINA_HEAVY_MAX: float = 15.0

const KP_HEIGHT: float = 3640.0
const KD_HEIGHT: float = 336.0
const MAX_UP_FORCE: float = 32000.0
const KP_TORSO: float = 406000.0
const KD_TORSO: float = 72000.0
const MAX_TORSO_TORQUE: float = 640000.0
const KP_GETUP: float = 308000.0
const KD_GETUP: float = 56000.0
const KP_LEG: float = 150000.0
const KD_LEG: float = 28000.0
const MAX_LEG_TORQUE: float = 315000.0
const KP_ARM: float = 38000.0
const KD_ARM: float = 7800.0
const MAX_ARM_TORQUE: float = 82000.0
const KP_HEAD: float = 16500.0
const KD_HEAD: float = 3400.0
const MAX_HEAD_TORQUE: float = 26000.0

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
var grip_tier: int = 0
var dominant_grip_cooldown: float = 0.0
var grip_break_immunity_timer: float = 0.0
var grip_dominant_flash: float = 0.0
var _sweat_slip_timer: float = 0.0
var throw_cooldown: float = 0.0
var grip_break_cooldown: float = 0.0
var stun_timer: float = 0.0
var getup_timer: float = 0.0
var _throw_pass_timer: float = 0.0
var _throw_pass_elapsed: float = 0.0
var _throw_pass_is_attacker: bool = false
var tsukuri_timer: float = 0.0
var tsukuri_technique: String = ""
var shoot_timer: float = 0.0
var shoot_technique: String = ""
var _opp_sprawled_during_shoot: bool = false
var action_timer: float = 0.0
var feint_timer: float = 0.0
var feint_cancel_cooldown: float = 0.0
var feint_chain_window: float = 0.0
var feint_source_tech: String = ""
var feint_bait_listen_timer: float = 0.0
var feint_baited_timer: float = 0.0
var chain_active: bool = false
var chain_flash_timer: float = 0.0
var _prev_posture_def: bool = false
var active_technique: String = ""
var thrown_timer: float = 0.0
var thrown_power: float = 0.0
var _thrown_by_suplex: bool = false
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
var dazed_timer: float = 0.0
var ukemi_timer: float = 0.0
var ukemi_flash: float = 0.0
var ukemi_window_timer: float = 0.0
var head_slam_flash: float = 0.0
var last_impact_kind: String = ""
var _impact_zone_cooldown: float = 0.0
var _prev_posture_low: bool = false
var in_ground_exchange: bool = false
var ground_role: String = ""
var ground_pos_label: String = ""
var top_pressure_on_me: float = 0.0
var standup_input: bool = false
var guard_sweep_resist_mult: float = 1.0
var framing_active: bool = false
var sprawling_active: bool = false
var sub_locked_as_attacker: bool = false
var sub_locked_as_defender: bool = false
var sub_squeeze_active: bool = false
var active_sub_id: String = ""
var sub_progress_vis: float = 0.0
var ground_sub_target_pos: Vector2 = Vector2.ZERO
var tech_phase: int = 0
var tech_elapsed: float = 0.0
var tech_duration: float = 0.0
var _double_leg_follow_timer: float = 0.0
var last_torso_vel: Vector2 = Vector2.ZERO
var last_head_vel: Vector2 = Vector2.ZERO

var is_gripping: bool = false
var is_secondary_gripping: bool = false
var secondary_grip_tension: float = 0.0
var is_downed: bool = false
var round_ended: bool = false
var _winner_grounded: bool = false
var is_winner: bool = false
var ambient_idle: bool = false
var _grip_joint: DampedSpringJoint2D
var _secondary_grip_joint: DampedSpringJoint2D
var _tech_tethers: Array[DampedSpringJoint2D] = []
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
var _renderer: FighterRenderer2D = FighterRenderer2D.new()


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
	_renderer.reset_belt(self)


func get_grab_range() -> float:
	return NOGI_GRAB_RANGE if attire_mode == "nogi" else GI_GRAB_RANGE


func get_grip_rest_len() -> float:
	return NOGI_GRIP_REST_LEN if attire_mode == "nogi" else GI_GRIP_REST_LEN


func get_grip_break_dist() -> float:
	if attire_mode == "nogi":
		if not in_ground_exchange and grip_tier == 2 and is_sweaty_slip():
			return NOGI_GRIP_BREAK_DIST * 0.90
		return NOGI_GRIP_BREAK_DIST
	if not in_ground_exchange and grip_tier == 2:
		return GI_GRIP_BREAK_DIST * 1.12
	return GI_GRIP_BREAK_DIST


func get_dominant_grip_range() -> float:
	return DOMINANT_GRIP_RANGE_NOGI if attire_mode == "nogi" else DOMINANT_GRIP_RANGE_GI


func get_grip_break_immunity_val() -> float:
	return GRIP_BREAK_IMMUNITY_NOGI if attire_mode == "nogi" else GRIP_BREAK_IMMUNITY_GI


func can_upgrade_grip() -> bool:
	if in_ground_exchange or round_ended or stun_timer > 0.0 or not is_gripping or grip_tier != 1:
		return false
	if dominant_grip_cooldown > 0.0 or stamina < DOMINANT_GRIP_MIN_STAMINA:
		return false
	if opponent == null or opponent.round_ended:
		return false
	return torso.global_position.distance_to(opponent.torso.global_position) <= get_dominant_grip_range()


func get_dominant_contact_world_pos() -> Vector2:
	if opponent == null:
		return get_lapel_world_pos()
	if attire_mode == "nogi":
		return opponent.torso.to_global(Vector2(float(opponent.facing) * 12.0, -6.0))
	return opponent.torso.to_global(Vector2(float(opponent.facing) * 10.0, -22.0))


func get_grip_break_cooldown_val() -> float:
	return NOGI_GRIP_BREAK_COOLDOWN if attire_mode == "nogi" else GI_GRIP_BREAK_COOLDOWN


func get_walk_speed_mult() -> float:
	return 1.08 if attire_mode == "nogi" else 1.0


func get_throw_power_mult(tech: String) -> float:
	if tech == "seoi" or tech == "osoto" or tech == "uchi_mata":
		return 1.12 if attire_mode == "gi" else 1.0
	if tech == "double_leg" or tech == "single_leg" or tech == "single_leg_trip":
		return 1.15 if attire_mode == "nogi" else 1.0
	if tech == "suplex":
		return 1.12 if attire_mode == "nogi" else 1.0
	return 1.0


func can_uchi_mata() -> bool:
	if in_ground_exchange or round_ended or stun_timer > 0.0 or not is_gripping or attire_mode != "gi":
		return false
	if stamina < UCHI_MATA_COST or throw_cooldown > 0.0 or tsukuri_timer > 0.0 or shoot_timer > 0.0 or opponent == null:
		return false
	var chain_ok: bool = feint_chain_window > 0.0 and (feint_source_tech == "seoi" or feint_source_tech == "osoto")
	var dom_ok: bool = grip_tier == 2 and (move_input * float(facing) > 0.15 or absf(kuzushi) >= 0.35 or absf(opponent.kuzushi) >= 0.35)
	return chain_ok or dom_ok


func can_suplex() -> bool:
	if in_ground_exchange or round_ended or stun_timer > 0.0 or not is_gripping or grip_tier != 2:
		return false
	if not leg_takedowns_allowed or attire_mode != "nogi" or stamina < SUPLEX_MIN_STAMINA:
		return false
	if throw_cooldown > 0.0 or tsukuri_timer > 0.0 or shoot_timer > 0.0 or opponent == null:
		return false
	return torso.global_position.distance_to(opponent.torso.global_position) <= SUPLEX_MAX_DIST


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
		var choke_front: bool = sub_locked_as_attacker and (active_sub_id == "guillotine" or active_sub_id == "arm_triangle" or active_sub_id == "rear_naked_choke" or active_sub_id == "collar_choke")
		lead_arm_vis.z_index = 4 if choke_front else 3
	if lead_leg_vis != null:
		var leg_front: bool = sub_locked_as_attacker and (active_sub_id == "armbar" or active_sub_id == "guillotine" or active_sub_id == "ankle_lock")
		lead_leg_vis.z_index = 4 if leg_front else 2
	if trail_leg_vis != null:
		trail_leg_vis.z_index = -1
	if trail_arm_vis != null:
		trail_arm_vis.z_index = -2
	var is_top_overlay: bool = in_ground_exchange and (ground_pos_label == "MONTADA" or ground_pos_label == "NORTE-SUR" or ground_pos_label == "ESPALDA")
	if is_top_overlay and ground_role == "top":
		z_index = 4
	elif is_top_overlay and ground_role == "bottom":
		z_index = -2
	elif sub_locked_as_attacker and (active_sub_id == "arm_triangle" or active_sub_id == "collar_choke"):
		z_index = 1
	else:
		z_index = 0
	_sync_sub_collision_mask()


func _should_bypass_opponent_collision() -> bool:
	if _throw_pass_timer > 0.0 or (opponent != null and is_instance_valid(opponent) and opponent._throw_pass_timer > 0.0) or sub_locked_as_attacker or sub_locked_as_defender:
		return true
	if in_ground_exchange and (ground_pos_label == "MONTADA" or ground_pos_label == "GUARDIA" or ground_pos_label == "ESPALDA" or ground_pos_label == "NORTE-SUR"):
		return true
	if round_ended and opponent != null and (_winner_grounded or opponent._winner_grounded):
		if torso.global_position.distance_to(opponent.torso.global_position) < 95.0:
			return true
	return false


func _configure_collision_layers() -> void:
	var own_layer: int = 2 if judoka_id == 1 else 4
	var mask: int = 1 if _should_bypass_opponent_collision() else (1 | (4 if judoka_id == 1 else 2))
	for body: RigidBody2D in _get_all_parts():
		body.collision_layer = own_layer
		body.collision_mask = mask
		body.gravity_scale = 1.0
		body.can_sleep = false


func _sync_sub_collision_mask() -> void:
	if torso == null or torso.collision_layer == 0:
		return
	var opp_layer: int = 4 if judoka_id == 1 else 2
	var desired_mask: int = 1 if _should_bypass_opponent_collision() else (1 | opp_layer)
	if torso.collision_mask != desired_mask:
		_configure_collision_layers()


func _set_throw_passthrough(duration: float) -> void:
	var participants: Array[Judoka] = [self]
	if opponent != null and is_instance_valid(opponent):
		participants.append(opponent)
	for fighter: Judoka in participants:
		if fighter._throw_pass_timer <= 0.0:
			fighter._throw_pass_elapsed = 0.0
		var remaining_budget: float = maxf(0.0, 0.45 - fighter._throw_pass_elapsed)
		fighter._throw_pass_timer = maxf(fighter._throw_pass_timer, minf(maxf(0.0, duration), remaining_budget))
		if fighter._throw_pass_timer > 0.0:
			for body: RigidBody2D in fighter._get_all_parts():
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
	pin.bias = 0.25
	if pin == neck_joint:
		pin.angular_limit_enabled = false
	pin.disable_collision = true
	pin.node_a = body_a.get_path()
	pin.node_b = body_b.get_path()


func prepare_for_removal() -> void:
	set_controls_enabled(false)
	_clear_tech_tethers()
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
	var was_on_mat: bool = in_ground_exchange or sub_locked_as_attacker or sub_locked_as_defender or torso.global_position.y > -65.0
	round_ended = true
	is_winner = judoka_id == winner_id
	_winner_grounded = is_winner and was_on_mat
	set_controls_enabled(false)
	tsukuri_timer = 0.0
	tsukuri_technique = ""
	shoot_timer = 0.0
	shoot_technique = ""
	feint_timer = 0.0
	action_timer = 0.0
	active_technique = ""
	getup_timer = 0.0
	_double_leg_follow_timer = 0.0
	tech_phase = 0
	tech_elapsed = 0.0
	tech_duration = 0.0
	in_ground_exchange = false
	ground_role = ""
	ground_pos_label = ""
	top_pressure_on_me = 0.0
	guard_sweep_resist_mult = 1.0
	standup_input = false
	framing_active = false
	sprawling_active = false
	sub_locked_as_attacker = false
	sub_locked_as_defender = false
	sub_squeeze_active = false
	active_sub_id = ""
	sub_progress_vis = 0.0
	ground_sub_target_pos = Vector2.ZERO
	_throw_pass_is_attacker = false
	dominant_grip_cooldown = 0.0
	grip_break_immunity_timer = 0.0
	grip_dominant_flash = 0.0
	_sweat_slip_timer = 0.0
	feint_cancel_cooldown = 0.0
	feint_chain_window = 0.0
	feint_source_tech = ""
	feint_bait_listen_timer = 0.0
	feint_baited_timer = 0.0
	chain_active = false
	chain_flash_timer = 0.0
	_prev_posture_def = false
	_thrown_by_suplex = false
	reset_combat_states()
	_clear_tech_tethers()
	release_grip(false)
	_update_limb_z_indices()
	if not is_winner:
		is_downed = true


func reset_combat_states() -> void:
	dazed_timer = 0.0
	ukemi_timer = 0.0
	ukemi_flash = 0.0
	ukemi_window_timer = 0.0
	head_slam_flash = 0.0
	_throw_pass_is_attacker = false
	grip_tier = 0
	dominant_grip_cooldown = 0.0
	grip_break_immunity_timer = 0.0
	grip_dominant_flash = 0.0
	_sweat_slip_timer = 0.0
	feint_cancel_cooldown = 0.0
	feint_chain_window = 0.0
	feint_source_tech = ""
	feint_bait_listen_timer = 0.0
	feint_baited_timer = 0.0
	chain_active = false
	chain_flash_timer = 0.0
	_prev_posture_def = false
	_thrown_by_suplex = false
	last_impact_kind = ""
	_impact_zone_cooldown = 0.0
	_prev_posture_low = false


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
		standup_input = false
		framing_active = false
		sprawling_active = false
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


func place_in_pose(world_center: Vector2, body_angle: float, leg_rel_angle: float = NAN) -> void:
	var pivot: Vector2 = torso.global_position
	var delta_rot: float = wrapf(body_angle - torso.rotation, -PI, PI)
	var transforms: Array[Transform2D] = []
	var max_bottom_y: float = -9999.0
	var parts: Array[RigidBody2D] = _get_all_parts()
	var torso_xf := Transform2D(body_angle, world_center)
	var f: float = float(facing)
	for part: RigidBody2D in parts:
		var xf: Transform2D
		if not is_nan(leg_rel_angle) and (part == front_leg or part == back_leg):
			var hip_sign: float = f if part == _get_lead_leg() else -f
			var hip_w: Vector2 = torso_xf * Vector2(hip_sign * HIP_X, 28.0)
			var leg_rot: float = body_angle + leg_rel_angle
			var leg_origin: Vector2 = hip_w - LIMB_HIP_LOCAL.rotated(leg_rot)
			xf = Transform2D(leg_rot, leg_origin)
		else:
			var rel: Vector2 = (part.global_position - pivot).rotated(delta_rot)
			xf = Transform2D(part.global_rotation + delta_rot, world_center + rel)
		transforms.append(xf)
		var pad: float = 15.0 if part == head else ((20.0 + absf(cos(xf.get_rotation())) * 14.0) if (part == front_leg or part == back_leg) else 20.0)
		max_bottom_y = maxf(max_bottom_y, xf.origin.y + pad)
	var lift_y: float = minf(0.0, -2.0 - max_bottom_y)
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
	_renderer.reset_belt(self)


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
	if sub_id == "armbar":
		return get_anatomical_anchor("elbow_front")
	if sub_id == "ankle_lock":
		return get_anatomical_anchor("ankle_front")
	return get_anatomical_anchor("neck")


func get_anatomical_anchor(anchor_id: String) -> Vector2:
	var f: float = float(facing)
	var lead_arm: RigidBody2D = _get_lead_arm()
	var trail_arm: RigidBody2D = _get_trail_arm()
	var lead_leg: RigidBody2D = _get_lead_leg()
	var trail_leg: RigidBody2D = _get_trail_leg()
	var bend_x: float = _renderer.get_spine_bend() * 11.0 if _renderer != null else 0.0
	match anchor_id:
		"head":
			return head.global_position
		"neck":
			return head.to_global(Vector2(0.0, 12.0))
		"collar":
			return torso.to_global(Vector2(f * 13.0 + bend_x, -22.0))
		"shoulder_front":
			return torso.to_global(Vector2(f * SHOULDER_X + bend_x, -22.0))
		"elbow_front":
			return lead_arm.to_global(Vector2(0.0, 2.0))
		"wrist_front":
			return lead_arm.to_global(Vector2(0.0, 22.0))
		"wrist_back":
			return trail_arm.to_global(Vector2(0.0, 22.0))
		"chest":
			return torso.to_global(Vector2(f * 6.0 + bend_x, -8.0))
		"hip":
			return torso.to_global(Vector2(0.0, 24.0))
		"back_waist":
			return torso.to_global(Vector2(-f * 14.0, 12.0))
		"thigh_front":
			return lead_leg.to_global(Vector2(0.0, -14.0))
		"thigh_back":
			return trail_leg.to_global(Vector2(0.0, -14.0))
		"knee_front":
			return lead_leg.to_global(Vector2(0.0, 2.0))
		"knee_back":
			return trail_leg.to_global(Vector2(0.0, 2.0))
		"ankle_front":
			return lead_leg.to_global(Vector2(0.0, 24.0))
		"ankle_back":
			return trail_leg.to_global(Vector2(0.0, 24.0))
		_:
			return torso.global_position


func _attach_tech_tether(my_body: RigidBody2D, opp_body: RigidBody2D, rest_len: float, stiffness: float, damping: float) -> void:
	if joint_container == null or my_body == null or opp_body == null:
		return
	var j := DampedSpringJoint2D.new()
	j.name = "TechTether_%d_%d" % [judoka_id, _tech_tethers.size()]
	j.position = my_body.global_position
	var d: Vector2 = opp_body.global_position - my_body.global_position
	if d.length_squared() < 1.0:
		d = Vector2(float(facing), 0.0)
	j.rotation = d.angle() - PI * 0.5
	j.length = clampf(d.length(), rest_len, 120.0)
	j.rest_length = rest_len
	j.stiffness = stiffness
	j.damping = damping
	j.disable_collision = true
	joint_container.add_child(j)
	j.node_a = my_body.get_path()
	j.node_b = opp_body.get_path()
	_tech_tethers.append(j)


func _clear_tech_tethers() -> void:
	for tj: DampedSpringJoint2D in _tech_tethers:
		if tj != null and is_instance_valid(tj):
			tj.node_a = NodePath()
			tj.node_b = NodePath()
			var p: Node = tj.get_parent()
			if p != null:
				p.remove_child(tj)
			tj.queue_free()
	_tech_tethers.clear()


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

	if not (sub_locked_as_attacker and sub_squeeze_active):
		var regen_mult: float = 0.45 if dazed_timer > 0.0 else 1.0
		stamina = minf(MAX_STAMINA, stamina + STAMINA_REGEN * regen_mult * delta)

	var posture_low_now: bool = posture_input > LOW_POSTURE_THRESHOLD
	var falling_fast: bool = (thrown_timer > 0.0 or stun_timer > 0.0 or absf(torso.rotation) > 0.55) and (torso.linear_velocity.y > 105.0 or head.linear_velocity.y > 105.0 or last_torso_vel.y > 105.0 or last_head_vel.y > 105.0)
	if not round_ended and posture_low_now and not _prev_posture_low and falling_fast:
		ukemi_window_timer = UKEMI_WINDOW_SEC
	_prev_posture_low = posture_low_now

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
	_apply_anatomical_limits()
	_enforce_safety_limits()
	_check_ground_slam()
	_renderer.step(delta, self)

	last_torso_vel = torso.linear_velocity
	last_head_vel = head.linear_velocity
	_belt_sway = lerpf(_belt_sway, clampf(-torso.linear_velocity.x * 0.048, -19.0, 19.0), minf(1.0, delta * 9.0))
	_queue_redraw_all()


func _tick_timers(delta: float) -> void:
	if throw_cooldown > 0.0:
		throw_cooldown = maxf(0.0, throw_cooldown - delta)
	if grip_break_cooldown > 0.0:
		grip_break_cooldown = maxf(0.0, grip_break_cooldown - delta)
	if dominant_grip_cooldown > 0.0:
		dominant_grip_cooldown = maxf(0.0, dominant_grip_cooldown - delta)
	if grip_break_immunity_timer > 0.0:
		grip_break_immunity_timer = maxf(0.0, grip_break_immunity_timer - delta)
	if grip_dominant_flash > 0.0:
		grip_dominant_flash = maxf(0.0, grip_dominant_flash - delta)
	if stun_timer > 0.0:
		stun_timer = maxf(0.0, stun_timer - delta)
	if getup_timer > 0.0:
		getup_timer = maxf(0.0, getup_timer - delta)
	if feint_timer > 0.0:
		feint_timer = maxf(0.0, feint_timer - delta)
	if feint_cancel_cooldown > 0.0:
		feint_cancel_cooldown = maxf(0.0, feint_cancel_cooldown - delta)
	if feint_chain_window > 0.0:
		feint_chain_window = maxf(0.0, feint_chain_window - delta)
		if feint_chain_window <= 0.0:
			feint_source_tech = ""
	if feint_bait_listen_timer > 0.0:
		feint_bait_listen_timer = maxf(0.0, feint_bait_listen_timer - delta)
		if opponent != null and opponent.posture_input > LOW_POSTURE_THRESHOLD and opponent.stun_timer <= 0.0 and opponent.feint_baited_timer <= 0.0:
			opponent._mark_baited(feint_source_tech)
			feint_bait_listen_timer = 0.0
	if feint_baited_timer > 0.0:
		feint_baited_timer = maxf(0.0, feint_baited_timer - delta)
	if chain_flash_timer > 0.0:
		chain_flash_timer = maxf(0.0, chain_flash_timer - delta)
	if _footstep_cooldown > 0.0:
		_footstep_cooldown = maxf(0.0, _footstep_cooldown - delta)
	if thrown_timer > 0.0:
		thrown_timer = maxf(0.0, thrown_timer - delta)
		if thrown_timer <= 0.0:
			thrown_power = 0.0
			_thrown_by_suplex = false
	if action_timer > 0.0:
		action_timer = maxf(0.0, action_timer - delta)
		tech_elapsed += delta
		if active_technique == "double_leg":
			tech_phase = 1 if tech_elapsed < 0.18 else (2 if tech_elapsed < 0.44 else 3)
		elif active_technique == "single_leg" or active_technique == "single_leg_trip":
			tech_phase = 1 if tech_elapsed < 0.18 else (2 if tech_elapsed < 0.48 else 3)
		elif active_technique == "seoi" or active_technique == "uchi_mata" or active_technique == "suplex":
			tech_phase = 1 if tech_elapsed < 0.24 else (2 if tech_elapsed < 0.52 else 3)
		elif active_technique == "osoto":
			tech_phase = 1 if tech_elapsed < 0.22 else (2 if tech_elapsed < 0.54 else 3)
		if action_timer <= 0.0 and tsukuri_timer <= 0.0 and shoot_timer <= 0.0:
			active_technique = ""
			tech_phase = 0
			tech_elapsed = 0.0
			tech_duration = 0.0
			_clear_tech_tethers()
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
	if dazed_timer > 0.0:
		dazed_timer = maxf(0.0, dazed_timer - delta)
	if ukemi_timer > 0.0:
		ukemi_timer = maxf(0.0, ukemi_timer - delta)
	if ukemi_flash > 0.0:
		ukemi_flash = maxf(0.0, ukemi_flash - delta)
	if ukemi_window_timer > 0.0:
		ukemi_window_timer = maxf(0.0, ukemi_window_timer - delta)
	if head_slam_flash > 0.0:
		head_slam_flash = maxf(0.0, head_slam_flash - delta)
	if _impact_zone_cooldown > 0.0:
		_impact_zone_cooldown = maxf(0.0, _impact_zone_cooldown - delta)
	if _double_leg_follow_timer > 0.0:
		_double_leg_follow_timer = maxf(0.0, _double_leg_follow_timer - delta)
		if opponent != null and not round_ended:
			var dx_f: float = opponent.torso.global_position.x - torso.global_position.x
			var follow_gain: float = 24.0 if opponent.torso.global_position.y > -72.0 else 4.5
			var follow_cap: float = 760.0 if opponent.torso.global_position.y > -72.0 else 220.0
			var ax_f: float = clampf(dx_f * follow_gain, -follow_cap, follow_cap)
			for ap_f: RigidBody2D in _get_all_parts():
				ap_f.apply_central_force(Vector2(ax_f * ap_f.mass, 0.0))
			var tgt_ang: float = float(facing) * 0.72
			var a_err_f: float = wrapf(tgt_ang - torso.rotation, -PI, PI)
			torso.apply_torque(clampf(a_err_f * 48000.0 - torso.angular_velocity * 12000.0, -68000.0, 68000.0))
	if _throw_pass_timer > 0.0:
		if _throw_pass_is_attacker and _throw_pass_timer <= 0.25 and opponent != null and is_instance_valid(opponent):
			var sep_vec: Vector2 = torso.global_position - opponent.torso.global_position
			if sep_vec.length() < 70.0:
				var sep_sign: float = signf(sep_vec.x) if absf(sep_vec.x) > 2.0 else (-float(facing) if facing != 0 else -1.0)
				var sep_dir := Vector2(sep_sign, 0.0)
				for part_sep: RigidBody2D in _get_all_parts():
					part_sep.apply_central_force(sep_dir * (4000.0 * part_sep.mass))
		var pass_dt: float = minf(delta, _throw_pass_timer)
		_throw_pass_elapsed = minf(0.45, _throw_pass_elapsed + pass_dt)
		_throw_pass_timer = maxf(0.0, _throw_pass_timer - delta)
		if _throw_pass_timer <= 0.0:
			_throw_pass_elapsed = 0.0
			_throw_pass_is_attacker = false
			_sync_sub_collision_mask()
			if opponent != null and is_instance_valid(opponent):
				opponent._sync_sub_collision_mask()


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
		feint_chain_window = 0.0
		feint_source_tech = ""
		feint_bait_listen_timer = 0.0
		feint_baited_timer = 0.0
		chain_active = false
		chain_flash_timer = 0.0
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

	var def_now: bool = posture_input > LOW_POSTURE_THRESHOLD
	var def_just: bool = def_now and not _prev_posture_def
	_prev_posture_def = def_now
	if def_just and can_feint_cancel():
		try_feint_cancel()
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
	if in_ground_exchange:
		if is_gripping:
			if move_input * float(-facing) > 0.2 or is_secondary_gripping:
				release_grip(true)
				return
			if not try_secondary_grab():
				release_grip(true)
			return
		try_grab()
		return
	var retreating: bool = move_input * float(-facing) > 0.2
	var defending: bool = posture_input > LOW_POSTURE_THRESHOLD
	if opponent != null and opponent.is_gripping and (retreating or defending):
		try_grip_break()
		return
	if is_gripping:
		if retreating:
			release_grip(true)
			return
		if grip_tier == 1 and can_upgrade_grip():
			try_dominant_grip()
			return
		if is_secondary_gripping or not try_secondary_grab():
			release_grip(true)
		return
	try_grab()


func try_dominant_grip() -> bool:
	if not can_upgrade_grip():
		return false
	stamina = maxf(0.0, stamina - DOMINANT_GRIP_COST)
	dominant_grip_cooldown = DOMINANT_GRIP_COOLDOWN
	var f: float = float(facing)
	if opponent.grip_tier == 2:
		opponent.grip_tier = 1
		opponent.grip_dominant_flash = 0.0
		opponent.grip_state_changed.emit(opponent.judoka_id, "neutral", 1)
		torso.apply_central_impulse(Vector2(-f * 180.0, 0.0))
		opponent.torso.apply_central_impulse(Vector2(f * 180.0, 0.0))
	grip_tier = 2
	grip_dominant_flash = 0.55
	grip_tension = maxf(grip_tension, 0.55)
	grip_state_changed.emit(judoka_id, "dominant", 2)
	return true


func try_grip_break() -> bool:
	if opponent == null or not opponent.is_gripping or grip_break_cooldown > 0.0:
		return false
	var opp_had_dom: bool = opponent.grip_tier == 2
	var opp_imm: float = opponent.get_grip_break_immunity_val()
	stamina = maxf(0.0, stamina - GRIP_BREAK_DEF_COST)
	opponent.stamina = maxf(0.0, opponent.stamina - (GRIP_BREAK_DOM_ATT_COST if opp_had_dom else GRIP_BREAK_ATT_COST))
	opponent.release_grip(true)
	opponent.grip_break_immunity_timer = opp_imm
	grip_break_cooldown = get_grip_break_cooldown_val()
	grip_break_flash = 0.30
	kuzushi = move_toward(kuzushi, 0.0, 0.22)
	var f: float = float(facing)
	var opp_dv := Vector2(f * 105.0, -6.0)
	var my_dv := Vector2(-f * 68.0, -6.0)
	for op: RigidBody2D in opponent._get_all_parts():
		op.apply_central_impulse(opp_dv * op.mass)
	for mp: RigidBody2D in _get_all_parts():
		mp.apply_central_impulse(my_dv * mp.mass)
	opponent.kuzushi = clampf(opponent.kuzushi - 0.14, -1.0, 1.0)
	grip_broken.emit(judoka_id)
	grip_state_changed.emit(opponent.judoka_id, "broken", 0)
	return true


func try_grab() -> bool:
	if opponent == null or opponent.round_ended or is_gripping or stun_timer > 0.0 or round_ended or grip_break_immunity_timer > 0.0:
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
	grip_tier = 1
	grip_tension = 0.25
	grip_changed.emit(judoka_id, true)
	grip_state_changed.emit(judoka_id, "neutral", 1)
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
	_clear_tech_tethers()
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
	grip_tier = 0
	grip_dominant_flash = 0.0
	_sweat_slip_timer = 0.0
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
		grip_tier = 0
		grip_dominant_flash = 0.0
		_sweat_slip_timer = 0.0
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
	if attire_mode == "nogi" and grip_tier == 2 and is_sweaty_slip():
		_sweat_slip_timer += delta
		if _sweat_slip_timer >= 0.85:
			_sweat_slip_timer = 0.0
			grip_tier = 1
			grip_dominant_flash = 0.0
			grip_state_changed.emit(judoka_id, "neutral", 1)
	else:
		_sweat_slip_timer = 0.0
	var dom_mult: float = DOMINANT_KUZUSHI_MULT if grip_tier == 2 else 1.0
	var resist: float = LOW_POSTURE_KUZUSHI_RESIST if (opponent.is_low_posture() and opponent.dazed_timer <= 0.0) else 1.0
	var toward_me: Vector2 = (torso.global_position - opponent.torso.global_position).normalized()
	var pull_strength: float = move_input * float(-facing)
	var target_tension: float = clampf((dist - get_grip_rest_len()) / 55.0, 0.15, 0.55)
	if pull_strength > 0.2:
		opponent.torso.apply_central_force(toward_me * 1380.0 * pull_strength * leverage)
		opponent.kuzushi = clampf(opponent.kuzushi + 1.15 * pull_strength * leverage * resist * dom_mult * delta, -1.0, 1.0)
		target_tension = maxf(target_tension, clampf(0.65 + pull_strength * 0.35, 0.0, 1.0))
	elif move_input * float(facing) > 0.2:
		var push_strength: float = move_input * float(facing)
		opponent.torso.apply_central_force(-toward_me * 1290.0 * push_strength * leverage)
		opponent.kuzushi = clampf(opponent.kuzushi - 1.18 * push_strength * leverage * resist * dom_mult * delta, -1.0, 1.0)
		target_tension = maxf(target_tension, clampf(0.60 + push_strength * 0.35, 0.0, 1.0))
	if posture_input > LOW_POSTURE_THRESHOLD:
		var dir_k: float = 1.0 if opponent.kuzushi >= -0.05 else -1.0
		opponent.kuzushi = clampf(opponent.kuzushi + 0.28 * dir_k * leverage * resist * dom_mult * delta, -1.0, 1.0)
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


func can_feint_cancel() -> bool:
	if in_ground_exchange or round_ended or stun_timer > 0.0:
		return false
	if feint_cancel_cooldown > 0.0 or stamina < FEINT_CANCEL_MIN_STAMINA:
		return false
	return (tsukuri_timer > 0.0 or shoot_timer > 0.0) and tech_elapsed <= FEINT_CANCEL_WINDOW


func _mark_baited(src_tech: String) -> void:
	if feint_baited_timer > 0.0:
		return
	feint_baited_timer = FEINT_BAITED_DURATION
	var shift: float = -FEINT_BAIT_KUZUSHI if (src_tech == "seoi" or src_tech == "single_leg") else FEINT_BAIT_KUZUSHI
	kuzushi = clampf(kuzushi + shift, -1.0, 1.0)
	feint_chain_event.emit(judoka_id, "baited", src_tech, "")


func try_feint_cancel() -> bool:
	if not can_feint_cancel():
		return false
	var src_tech: String = tsukuri_technique if tsukuri_timer > 0.0 else shoot_technique
	stamina = maxf(0.0, stamina - FEINT_CANCEL_COST)
	feint_cancel_cooldown = FEINT_CANCEL_COOLDOWN
	tsukuri_timer = 0.0
	tsukuri_technique = ""
	shoot_timer = 0.0
	shoot_technique = ""
	_opp_sprawled_during_shoot = false
	action_timer = 0.14
	feint_timer = 0.18
	active_technique = ""
	tech_phase = 0
	tech_elapsed = 0.0
	tech_duration = 0.0
	_clear_tech_tethers()
	throw_cooldown = minf(throw_cooldown, 0.12)
	feint_source_tech = src_tech
	feint_chain_window = FEINT_CHAIN_WINDOW
	feint_bait_listen_timer = FEINT_BAIT_REACT_WINDOW
	chain_active = false
	var f: float = float(facing)
	var step_dv := Vector2(-f * 52.0, -8.0)
	for mp: RigidBody2D in _get_all_parts():
		mp.apply_central_impulse(step_dv * mp.mass)
	if opponent != null and opponent.posture_input > LOW_POSTURE_THRESHOLD and opponent.stun_timer <= 0.0:
		opponent._mark_baited(src_tech)
		feint_bait_listen_timer = 0.0
	feint_chain_event.emit(judoka_id, "feint", src_tech, "")
	return true


func try_uchi_mata() -> bool:
	if opponent == null or not is_gripping or attire_mode != "gi":
		return false
	return _start_throw("uchi_mata", UCHI_MATA_COST, UCHI_MATA_COOLDOWN)


func try_suplex() -> bool:
	if not leg_takedowns_allowed:
		shoot_blocked_illegal.emit(judoka_id)
		return false
	if opponent == null or not is_gripping or grip_tier != 2 or attire_mode != "nogi":
		return false
	if stamina < SUPLEX_MIN_STAMINA or torso.global_position.distance_to(opponent.torso.global_position) > SUPLEX_MAX_DIST:
		return false
	return _start_throw("suplex", SUPLEX_COST, SUPLEX_COOLDOWN)


func try_smart_throw() -> bool:
	if opponent == null or not is_gripping:
		return try_seoi_nage()
	if can_suplex() and move_input * float(-facing) > 0.2:
		return try_suplex()
	if can_uchi_mata() and (move_input * float(facing) > 0.2 or (feint_chain_window > 0.0 and (feint_source_tech == "seoi" or feint_source_tech == "osoto"))):
		return try_uchi_mata()
	if feint_chain_window > 0.0 and feint_source_tech != "":
		if feint_source_tech == "seoi":
			return try_osoto_gari()
		elif feint_source_tech == "osoto":
			return try_seoi_nage()
	if move_input * float(-facing) > 0.2:
		return try_seoi_nage()
	if move_input * float(facing) > 0.2:
		return try_osoto_gari()
	return try_seoi_nage() if opponent.kuzushi >= 0.0 else try_osoto_gari()


func try_leg_takedown(tech_override: String = "") -> bool:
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
	var chosen_tech: String = tech_override
	if chosen_tech != "single_leg" and chosen_tech != "double_leg" and chosen_tech != "single_leg_trip":
		var trip_cond: bool = (is_gripping or dist < 108.0) and ((feint_chain_window > 0.0 and feint_source_tech != "single_leg_trip") or (absf(opponent.kuzushi) >= 0.42 and absf(move_input) > 0.2))
		if trip_cond:
			chosen_tech = "single_leg_trip"
		elif feint_chain_window > 0.0 and feint_source_tech == "double_leg":
			chosen_tech = "single_leg"
		elif feint_chain_window > 0.0 and feint_source_tech == "single_leg":
			chosen_tech = "double_leg"
		else:
			chosen_tech = "single_leg" if (is_gripping or dist < 98.0) else "double_leg"
	var is_chain: bool = feint_chain_window > 0.0 and feint_source_tech != "" and chosen_tech != feint_source_tech
	var from_t: String = feint_source_tech
	if feint_chain_window > 0.0:
		feint_chain_window = 0.0
		feint_source_tech = ""
		feint_bait_listen_timer = 0.0
	chain_active = is_chain
	stamina -= SINGLE_LEG_TRIP_COST if chosen_tech == "single_leg_trip" else SHOOT_COST
	throw_cooldown = SINGLE_LEG_TRIP_COOLDOWN if chosen_tech == "single_leg_trip" else SHOOT_COOLDOWN
	shoot_timer = maxf(CHAIN_MIN_ENTRY_TIME, SHOOT_ENTRY_DURATION - (CHAIN_ENTRY_SPEEDUP if is_chain else 0.0))
	_opp_sprawled_during_shoot = opponent.is_low_posture() and not (is_chain and opponent.feint_baited_timer > 0.0)
	shoot_technique = chosen_tech
	active_technique = shoot_technique
	tech_phase = 1
	tech_elapsed = 0.0
	tech_duration = 0.78 if shoot_technique == "double_leg" else 0.80
	action_timer = tech_duration
	_clear_tech_tethers()
	if shoot_technique == "double_leg":
		_attach_tech_tether(_get_lead_arm(), opponent._get_lead_leg(), 16.0, 28.0, 7.5)
		_attach_tech_tether(_get_trail_arm(), opponent._get_trail_leg(), 16.0, 28.0, 7.5)
	else:
		_attach_tech_tether(_get_lead_arm(), opponent._get_lead_leg(), 14.0, 32.0, 8.0)
	_set_throw_passthrough(0.32)
	var entry_dv := Vector2(float(facing) * 205.0, 125.0)
	for ep: RigidBody2D in _get_all_parts():
		ep.apply_central_impulse(entry_dv * ep.mass)
	torso.apply_torque_impulse(float(facing) * 6900.0)
	if is_chain:
		chain_flash_timer = 0.35
		feint_chain_event.emit(judoka_id, "chain", from_t, chosen_tech)
	shoot_started.emit(judoka_id, shoot_technique)
	return true


func _start_throw(tech: String, cost: float, cd: float) -> bool:
	if tech == "suplex" and not leg_takedowns_allowed:
		shoot_blocked_illegal.emit(judoka_id)
		return false
	if opponent == null or round_ended or stun_timer > 0.0 or throw_cooldown > 0.0 or tsukuri_timer > 0.0 or shoot_timer > 0.0:
		return false
	var dist: float = torso.global_position.distance_to(opponent.torso.global_position)
	var max_d: float = SUPLEX_MAX_DIST if tech == "suplex" else THROW_MAX_DIST
	if not is_gripping or dist > max_d:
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
	var is_chain: bool = feint_chain_window > 0.0 and feint_source_tech != "" and tech != feint_source_tech
	var from_t: String = feint_source_tech
	if feint_chain_window > 0.0:
		feint_chain_window = 0.0
		feint_source_tech = ""
		feint_bait_listen_timer = 0.0
	chain_active = is_chain
	stamina -= cost
	throw_cooldown = cd
	var raw_tsukuri: float = UCHI_MATA_TSUKURI if tech == "uchi_mata" else (SUPLEX_TSUKURI if tech == "suplex" else TSUKURI_DURATION)
	var min_entry: float = SUPLEX_MIN_ENTRY if tech == "suplex" else CHAIN_MIN_ENTRY_TIME
	var base_tsukuri: float = maxf(0.17, raw_tsukuri - (DOMINANT_TSUKURI_PENALTY if grip_tier == 2 else 0.0))
	tsukuri_timer = maxf(min_entry, base_tsukuri - (CHAIN_ENTRY_SPEEDUP if is_chain else 0.0))
	tsukuri_technique = tech
	active_technique = tech
	tech_phase = 1
	tech_elapsed = 0.0
	tech_duration = 0.85
	action_timer = 0.85
	var f: float = float(facing)
	if tech == "seoi":
		torso.apply_central_impulse(Vector2(f * 220.0, 560.0))
		torso.apply_torque_impulse(f * 5100.0)
	elif tech == "uchi_mata":
		_set_throw_passthrough(0.32)
		torso.apply_central_impulse(Vector2(f * 260.0, 320.0))
		torso.apply_torque_impulse(f * 5800.0)
		_get_trail_leg().apply_torque_impulse(f * 7800.0)
	elif tech == "suplex":
		_set_throw_passthrough(0.32)
		torso.apply_central_impulse(Vector2(-f * 210.0, -80.0))
		torso.apply_torque_impulse(-f * 6400.0)
	else:
		_set_throw_passthrough(0.32)
		torso.apply_central_impulse(Vector2(f * 560.0, -52.0))
		torso.apply_torque_impulse(f * 5900.0)
		_get_lead_leg().apply_torque_impulse(-f * 8800.0)
		opponent.torso.apply_torque_impulse(f * 5100.0)
	if is_chain:
		chain_flash_timer = 0.35
		feint_chain_event.emit(judoka_id, "chain", from_t, tech)
	tsukuri_started.emit(judoka_id, tech)
	return true


func _tick_tsukuri(delta: float) -> void:
	if tsukuri_timer <= 0.0:
		return
	if tsukuri_technique == "osoto" and opponent != null and opponent.stun_timer <= 0.0:
		opponent.torso.apply_torque(float(facing) * 162000.0)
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

	var used_chain: bool = chain_active
	chain_active = false
	var fav_kuzushi: float = maxf(0.0, opponent.kuzushi) if (tech == "seoi" or tech == "suplex") else maxf(0.0, -opponent.kuzushi)
	if used_chain:
		fav_kuzushi = minf(1.0, fav_kuzushi + CHAIN_KUZUSHI_BONUS)
	var block_thresh: float = (0.38 if opponent.grip_tier == 2 else 0.32) - (CHAIN_BAITED_BLOCK_PENALTY if (used_chain and opponent.feint_baited_timer > 0.0) else 0.0)
	if opponent.is_low_posture() and opponent.dazed_timer <= 0.0 and fav_kuzushi < block_thresh:
		bogyo_flash = 0.18
		opponent.bogyo_flash = 0.42
		kuzushi = clampf(kuzushi + 0.25, -1.0, 1.0)
		action_timer = 0.22
		torso.apply_central_impulse(Vector2(float(-facing) * 700.0, 0.0))
		throw_blocked.emit(judoka_id, opponent.judoka_id, tech)
		return

	_execute_kake(opponent, tech, fav_kuzushi, false)


func _tick_shoot(delta: float) -> void:
	if shoot_timer <= 0.0:
		return
	if opponent != null and opponent.is_low_posture() and opponent.stun_timer <= 0.0 and opponent.dazed_timer <= 0.0 and not (chain_active and opponent.feint_baited_timer > 0.0):
		_opp_sprawled_during_shoot = true
	if opponent != null and not _opp_sprawled_during_shoot and (shoot_technique == "single_leg" or shoot_technique == "single_leg_trip"):
		opponent._get_lead_leg().apply_central_force(Vector2(-float(facing) * 980.0, -7000.0))
		opponent._get_trail_leg().apply_central_force(Vector2(0.0, 5400.0))
		var sep_s: float = absf(opponent.torso.global_position.x - torso.global_position.x)
		if sep_s < 42.0:
			for sp_p: RigidBody2D in _get_all_parts():
				sp_p.apply_central_force(Vector2(-float(facing) * 140.0 * sp_p.mass, 0.0))
	elif opponent != null and not _opp_sprawled_during_shoot and shoot_technique == "double_leg":
		opponent._get_lead_leg().apply_central_force(Vector2(float(facing) * 840.0, -2300.0))
		opponent._get_trail_leg().apply_central_force(Vector2(float(facing) * 840.0, -2300.0))
	shoot_timer -= delta
	if shoot_timer > 0.0:
		return
	var tech: String = shoot_technique
	shoot_technique = ""
	if opponent == null or round_ended or opponent.round_ended or stun_timer > 0.0:
		_clear_tech_tethers()
		return

	var used_chain_s: bool = chain_active
	chain_active = false
	if _opp_sprawled_during_shoot and opponent.stun_timer <= 0.0 and not (used_chain_s and opponent.feint_baited_timer > 0.0):
		_opp_sprawled_during_shoot = false
		_clear_tech_tethers()
		active_technique = ""
		tech_phase = 0
		action_timer = 0.28
		kuzushi = 0.35
		throw_cooldown = 0.55
		var f_s: float = float(facing)
		torso.apply_central_impulse(Vector2(-f_s * 910.0, 340.0))
		opponent.torso.apply_central_impulse(Vector2(f_s * 340.0, -52.0))
		opponent.sprawl_flash = 0.48
		sprawl_executed.emit(opponent.judoka_id, judoka_id)
		return

	_opp_sprawled_during_shoot = false
	var dist: float = torso.global_position.distance_to(opponent.torso.global_position)
	if dist > SHOOT_MAX_DIST + 26.0:
		_clear_tech_tethers()
		return
	_execute_leg_kake(opponent, tech)


func _execute_leg_kake(target: Judoka, tech: String) -> void:
	_clear_tech_tethers()
	var base_power: float = 1.12 if tech == "double_leg" else 1.04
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
		# Coordinated whole-body shear + matched rotational impulse keeps joints tight (< 6 px)
		var base_dv := Vector2(f * 155.0, -25.0) * power
		var torso_dv := base_dv + Vector2(f * 16.0, 14.0) * power
		var leg_dv := base_dv + Vector2(-f * 18.0, -28.0) * power
		var torque_imp: float = clampf(f * 7600.0 * power, -7800.0, 7800.0)
		target.torso.apply_central_impulse(torso_dv * target.torso.mass)
		target.head.apply_central_impulse(torso_dv * target.head.mass)
		target.front_arm.apply_central_impulse(torso_dv * target.front_arm.mass)
		target.back_arm.apply_central_impulse(torso_dv * target.back_arm.mass)
		lead_l.apply_central_impulse(leg_dv * lead_l.mass)
		trail_l.apply_central_impulse((leg_dv + Vector2(f * 5.0, 5.0)) * trail_l.mass)
		target.torso.apply_torque_impulse(torque_imp)
		target.head.apply_torque_impulse(clampf(torque_imp * 0.16, -1250.0, 1250.0))
		target.front_arm.apply_torque_impulse(clampf(torque_imp * 0.14, -1090.0, 1090.0))
		target.back_arm.apply_torque_impulse(clampf(torque_imp * 0.14, -1090.0, 1090.0))
		lead_l.apply_torque_impulse(clampf(torque_imp * 0.28, -2200.0, 2200.0))
		trail_l.apply_torque_impulse(clampf(torque_imp * 0.26, -2050.0, 2050.0))
		# Drive attacker cleanly forward ABOVE opponent's falling waist so attacker lands ON TOP without deep overlap
		_set_throw_passthrough(0.45)
		_double_leg_follow_timer = 0.72
		var att_dv := Vector2(f * 204.0, -148.0)
		for ap: RigidBody2D in _get_all_parts():
			ap.linear_velocity.y = minf(ap.linear_velocity.y, -10.0)
			ap.apply_central_impulse(att_dv * ap.mass)
		torso.apply_torque_impulse(f * 1550.0)
		head.apply_torque_impulse(f * 220.0)
		front_arm.apply_torque_impulse(f * 190.0)
		back_arm.apply_torque_impulse(f * 190.0)
		front_leg.apply_torque_impulse(f * 360.0)
		back_leg.apply_torque_impulse(f * 360.0)
	elif tech == "single_leg_trip":
		var base_dv_t := Vector2(f * 205.0, -75.0) * power
		var torque_imp_t: float = clampf(f * 7400.0 * power, -9800.0, 9800.0)
		target.torso.apply_central_impulse(base_dv_t * target.torso.mass)
		target.head.apply_central_impulse(base_dv_t * target.head.mass)
		target.front_arm.apply_central_impulse(base_dv_t * target.front_arm.mass)
		target.back_arm.apply_central_impulse(base_dv_t * target.back_arm.mass)
		lead_l.apply_central_impulse(Vector2(-f * 195.0, -245.0) * power * lead_l.mass)
		trail_l.apply_central_impulse(Vector2(-f * 105.0, -100.0) * power * trail_l.mass)
		target.torso.apply_torque_impulse(torque_imp_t)
		target.head.apply_torque_impulse(clampf(torque_imp_t * 0.14, -1380.0, 1380.0))
		target.front_arm.apply_torque_impulse(clampf(torque_imp_t * 0.12, -1200.0, 1200.0))
		target.back_arm.apply_torque_impulse(clampf(torque_imp_t * 0.12, -1200.0, 1200.0))
		_set_throw_passthrough(0.45)
		_throw_pass_is_attacker = true
		target._throw_pass_is_attacker = false
		var att_dv_t := Vector2(f * 185.0, 75.0)
		for ap_t: RigidBody2D in _get_all_parts():
			ap_t.linear_velocity.y = maxf(ap_t.linear_velocity.y, 0.0)
			ap_t.apply_central_impulse(att_dv_t * ap_t.mass)
		torso.apply_torque_impulse(f * 840.0)
	else:
		var base_dv := Vector2(f * 260.0, -140.0) * power
		var torque_imp: float = clampf(f * 7200.0 * power, -12200.0, 12200.0)
		target.torso.apply_central_impulse(base_dv * target.torso.mass)
		target.head.apply_central_impulse(base_dv * target.head.mass)
		target.front_arm.apply_central_impulse(base_dv * target.front_arm.mass)
		target.back_arm.apply_central_impulse(base_dv * target.back_arm.mass)
		lead_l.apply_central_impulse(Vector2(-f * 210.0, -340.0) * power * lead_l.mass)
		trail_l.apply_central_impulse(Vector2(-f * 130.0, -155.0) * power * trail_l.mass)
		target.torso.apply_torque_impulse(torque_imp)
		target.head.apply_torque_impulse(clampf(torque_imp * 0.14, -1450.0, 1450.0))
		target.front_arm.apply_torque_impulse(clampf(torque_imp * 0.12, -1250.0, 1250.0))
		target.back_arm.apply_torque_impulse(clampf(torque_imp * 0.12, -1250.0, 1250.0))
		_set_throw_passthrough(0.45)
		var att_dv_s := Vector2(f * 195.0, 95.0)
		for ap: RigidBody2D in _get_all_parts():
			ap.linear_velocity.y = maxf(ap.linear_velocity.y, 0.0)
			ap.apply_central_impulse(att_dv_s * ap.mass)
		torso.apply_torque_impulse(f * 920.0)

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
		pass_dur = 0.42
	else:
		power = lerpf(1.12, 1.32, clampf((fav_kuzushi - 0.55) / 0.45, 0.0, 1.0))
		stun_dur = 1.25
		pass_dur = 0.45 if (tech == "seoi" or tech == "uchi_mata" or tech == "suplex") else 0.40

	power *= get_throw_power_mult(tech)
	var f: float = float(facing)
	target.stun_timer = maxf(target.stun_timer, stun_dur)
	target.getup_timer = 0.0
	if pass_dur > 0.0:
		target._set_throw_passthrough(pass_dur)
		_throw_pass_is_attacker = true
		target._throw_pass_is_attacker = false
	target.kuzushi = 1.0 if (tech == "seoi" or tech == "suplex") else -1.0
	target._thrown_by_suplex = tech == "suplex"
	target.mark_thrown(power)
	target.release_grip(false)
	release_grip(false)

	var lead_l: RigidBody2D = target._get_lead_leg()
	var trail_l: RigidBody2D = target._get_trail_leg()
	if tech == "seoi":
		var base_dv := Vector2(-f * 320.0, -175.0) * power
		var torque_imp: float = clampf(-f * 10200.0 * power, -14200.0, 14200.0)
		target.torso.apply_central_impulse(base_dv * target.torso.mass)
		target.head.apply_central_impulse(base_dv * target.head.mass)
		target.front_arm.apply_central_impulse(base_dv * target.front_arm.mass)
		target.back_arm.apply_central_impulse(base_dv * target.back_arm.mass)
		lead_l.apply_central_impulse((base_dv + Vector2(f * 80.0, -55.0)) * lead_l.mass)
		trail_l.apply_central_impulse((base_dv + Vector2(f * 70.0, -50.0)) * trail_l.mass)
		target.torso.apply_torque_impulse(torque_imp)
		target.head.apply_torque_impulse(clampf(torque_imp * 0.15, -2000.0, 2000.0))
		target.front_arm.apply_torque_impulse(clampf(torque_imp * 0.13, -1750.0, 1750.0))
		target.back_arm.apply_torque_impulse(clampf(torque_imp * 0.13, -1750.0, 1750.0))
		lead_l.apply_torque_impulse(clampf(torque_imp * 0.22, -3100.0, 3100.0))
		trail_l.apply_torque_impulse(clampf(torque_imp * 0.18, -2600.0, 2600.0))
	elif tech == "uchi_mata":
		var base_dv_u := Vector2(f * 285.0, -190.0) * power
		var torque_imp_u: float = clampf(f * 10000.0 * power, -13800.0, 13800.0)
		target.torso.apply_central_impulse(base_dv_u * target.torso.mass)
		target.head.apply_central_impulse(base_dv_u * target.head.mass)
		target.front_arm.apply_central_impulse(base_dv_u * target.front_arm.mass)
		target.back_arm.apply_central_impulse(base_dv_u * target.back_arm.mass)
		lead_l.apply_central_impulse((base_dv_u + Vector2(-f * 85.0, -90.0)) * lead_l.mass)
		trail_l.apply_central_impulse((base_dv_u + Vector2(-f * 70.0, -75.0)) * trail_l.mass)
		target.torso.apply_torque_impulse(torque_imp_u)
		target.head.apply_torque_impulse(clampf(torque_imp_u * 0.15, -1950.0, 1950.0))
		target.front_arm.apply_torque_impulse(clampf(torque_imp_u * 0.13, -1700.0, 1700.0))
		target.back_arm.apply_torque_impulse(clampf(torque_imp_u * 0.13, -1700.0, 1700.0))
		lead_l.apply_torque_impulse(clampf(torque_imp_u * 0.22, -3000.0, 3000.0))
		trail_l.apply_torque_impulse(clampf(torque_imp_u * 0.18, -2500.0, 2500.0))
	elif tech == "suplex":
		var base_dv_sx := Vector2(-f * 255.0, -235.0) * power
		var torque_imp_sx: float = clampf(-f * 11200.0 * power, -14200.0, 14200.0)
		target.torso.apply_central_impulse(base_dv_sx * target.torso.mass)
		target.head.apply_central_impulse(base_dv_sx * target.head.mass)
		target.front_arm.apply_central_impulse(base_dv_sx * target.front_arm.mass)
		target.back_arm.apply_central_impulse(base_dv_sx * target.back_arm.mass)
		lead_l.apply_central_impulse((base_dv_sx + Vector2(f * 65.0, -65.0)) * lead_l.mass)
		trail_l.apply_central_impulse((base_dv_sx + Vector2(f * 55.0, -55.0)) * trail_l.mass)
		target.torso.apply_torque_impulse(torque_imp_sx)
		target.head.apply_torque_impulse(clampf(torque_imp_sx * 0.15, -2000.0, 2000.0))
		target.front_arm.apply_torque_impulse(clampf(torque_imp_sx * 0.13, -1750.0, 1750.0))
		target.back_arm.apply_torque_impulse(clampf(torque_imp_sx * 0.13, -1750.0, 1750.0))
		lead_l.apply_torque_impulse(clampf(torque_imp_sx * 0.22, -3100.0, 3100.0))
		trail_l.apply_torque_impulse(clampf(torque_imp_sx * 0.18, -2600.0, 2600.0))
		var att_arch := Vector2(-f * 65.0, -35.0)
		for ap_sx: RigidBody2D in _get_all_parts():
			ap_sx.apply_central_impulse(att_arch * ap_sx.mass)
		torso.apply_torque_impulse(-f * 2400.0)
	else:
		var base_dv := Vector2(f * 340.0, -95.0) * power
		var torque_imp: float = clampf(f * 6600.0 * power, -12000.0, 12000.0)
		target.torso.apply_central_impulse(base_dv * target.torso.mass)
		target.head.apply_central_impulse(base_dv * target.head.mass)
		target.front_arm.apply_central_impulse(base_dv * target.front_arm.mass)
		target.back_arm.apply_central_impulse(base_dv * target.back_arm.mass)
		lead_l.apply_central_impulse(Vector2(-f * 235.0, -205.0) * power * lead_l.mass)
		trail_l.apply_central_impulse(Vector2(-f * 205.0, -185.0) * power * trail_l.mass)
		target.torso.apply_torque_impulse(torque_imp)
		target.head.apply_torque_impulse(clampf(torque_imp * 0.14, -1500.0, 1500.0))
		target.front_arm.apply_torque_impulse(clampf(torque_imp * 0.12, -1350.0, 1350.0))
		target.back_arm.apply_torque_impulse(clampf(torque_imp * 0.12, -1350.0, 1350.0))
		lead_l.apply_torque_impulse(clampf(torque_imp * 0.24, -2860.0, 2860.0))
		trail_l.apply_torque_impulse(clampf(torque_imp * 0.20, -2340.0, 2340.0))

	if not is_kaeshi:
		throw_executed.emit(judoka_id, tech, power)


func _apply_passive_repose_damping() -> void:
	torso.angular_damp = 5.4
	head.angular_damp = 16.0
	front_arm.angular_damp = 8.2
	back_arm.angular_damp = 8.2
	front_leg.angular_damp = 6.5
	back_leg.angular_damp = 6.5
	torso.linear_damp = 1.95 if round_ended else 1.35


func _restore_active_damping() -> void:
	torso.angular_damp = 2.6
	head.angular_damp = 3.8
	front_arm.angular_damp = 2.9
	back_arm.angular_damp = 2.9
	front_leg.angular_damp = 2.6
	back_leg.angular_damp = 2.6
	torso.linear_damp = 0.78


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
		var my_dv := Vector2(bridge_dir * 205.0, -405.0)
		for part: RigidBody2D in _get_all_parts():
			part.apply_central_impulse(my_dv * part.mass)
		torso.apply_torque_impulse(-bridge_dir * 7200.0)
		var dist_opp: float = torso.global_position.distance_to(opponent.torso.global_position)
		if dist_opp <= 116.0:
			var resist: float = (0.56 if opponent.sprawling_active else 1.0) * guard_sweep_resist_mult
			var opp_dv := Vector2(bridge_dir * 275.0 * resist, -395.0 * resist)
			for opp_part: RigidBody2D in opponent._get_all_parts():
				opp_part.apply_central_impulse(opp_dv * opp_part.mass)
			opponent.torso.apply_torque_impulse(bridge_dir * 8100.0 * resist)
		upa_executed.emit(judoka_id)


func _apply_ground_pd(delta: float) -> void:
	if round_ended:
		framing_active = false
		sprawling_active = false
		_apply_passive_repose_damping()
		return
	framing_active = ground_role == "bottom" and posture_input > LOW_POSTURE_THRESHOLD and not sub_locked_as_defender
	sprawling_active = ground_role == "top" and posture_input > LOW_POSTURE_THRESHOLD and not sub_locked_as_attacker

	if sprawling_active:
		torso.linear_damp = 4.4
		torso.angular_damp = 7.2
		if stamina > 4.0:
			stamina = maxf(0.0, stamina - 5.0 * delta)
	else:
		torso.linear_damp = 1.95 if is_sweaty_slip() else 2.65
		torso.angular_damp = 4.4 if is_sweaty_slip() else 5.2
	head.angular_damp = 7.6
	front_arm.angular_damp = 5.8
	back_arm.angular_damp = 5.8
	front_leg.angular_damp = 5.8
	back_leg.angular_damp = 5.8

	var opp_dir: float = 1.0
	var dist_to_opp: float = 999.0
	var to_opp := Vector2.RIGHT
	if opponent != null:
		var diff: Vector2 = opponent.torso.global_position - torso.global_position
		dist_to_opp = diff.length()
		opp_dir = 1.0 if diff.x >= 0.0 else -1.0
		to_opp = diff / maxf(dist_to_opp, 0.001)

	var f: float = float(facing)
	var daze_g: float = 0.62 if dazed_timer > 0.0 else 1.0
	var guided_top: bool = ground_role == "top" and (ground_pos_label == "GUARDIA" or ground_pos_label == "NORTE-SUR")
	if ground_role == "top":
		if absf(move_input) > 0.08:
			torso.apply_central_force(Vector2(move_input * 6700.0 * daze_g, 1300.0))
		if sprawling_active:
			torso.apply_central_force(Vector2(0.0, 3300.0))
		elif dist_to_opp <= 110.0 and not guided_top:
			torso.apply_central_force(Vector2(opp_dir * 900.0, 1950.0))
		# Never stay standing upright above a downed opponent during ground exchanges
		if torso.global_position.y < -70.0:
			var settle_fy: float = clampf((-56.0 - torso.global_position.y) * 260.0 - torso.linear_velocity.y * 90.0, 0.0, 7400.0)
			torso.apply_central_force(Vector2(0.0, settle_fy))
		if not guided_top:
			var top_tilt_goal: float = clampf(opp_dir * 0.62, -1.25, 1.25)
			var top_err: float = wrapf(top_tilt_goal - torso.rotation, -PI, PI)
			torso.apply_torque(clampf(top_err * 132000.0 - torso.angular_velocity * 25000.0, -250000.0, 250000.0))
	elif ground_role == "bottom":
		if absf(move_input) > 0.08:
			torso.apply_central_force(Vector2(move_input * 5800.0 * daze_g, -1650.0 * daze_g))
			torso.apply_torque(-move_input * 49000.0 * daze_g)
		if framing_active and opponent != null and dist_to_opp <= 112.0:
			var push_away: Vector2 = -to_opp
			torso.apply_central_force(Vector2(push_away.x * 1700.0 * daze_g, 0.0))
			opponent.torso.apply_central_force(Vector2(-push_away.x * 3050.0 * daze_g, -1220.0 * daze_g))
			if top_pressure_on_me > 0.35:
				stamina = maxf(0.0, stamina - 4.0 * delta)
	else:
		if absf(move_input) > 0.08:
			torso.apply_central_force(Vector2(move_input * 5800.0 * daze_g, -880.0 * daze_g))

	# Real physical stand-up push scaled by body mass to overcome gravity cleanly
	var overlapping_downed: bool = ground_role == "top" and opponent != null and absf(torso.global_position.x - opponent.torso.global_position.x) < 62.0
	var rising_guard_posture: bool = ground_role == "top" and ground_pos_label == "GUARDIA"
	if standup_input and not overlapping_downed and not rising_guard_posture:
		var freedom: float = clampf(1.0 - top_pressure_on_me * 0.68, 0.25, 1.0) * daze_g
		var f_up: float = -22500.0 * freedom
		for part: RigidBody2D in _get_all_parts():
			part.apply_central_force(Vector2(0.0, f_up * (part.mass / TOTAL_BODY_MASS)))
		var u_err: float = wrapf(0.0 - torso.rotation, -PI, PI)
		torso.apply_torque(clampf(u_err * KP_GETUP * freedom - torso.angular_velocity * KD_GETUP, -MAX_TORSO_TORQUE * 0.72, MAX_TORSO_TORQUE * 0.72))
		if top_pressure_on_me > 0.40:
			stamina = maxf(0.0, stamina - 12.0 * delta)
	elif standup_input and overlapping_downed:
		var slide_dir: float = -1.0 if torso.global_position.x <= opponent.torso.global_position.x else 1.0
		torso.apply_central_force(Vector2(slide_dir * 4200.0, 1200.0))
	elif is_physically_down() and dist_to_opp > 110.0 and absf(torso.global_position.x) > 335.0:
		# Corner face-down anti-stall safety
		var center_dir: float = -signf(torso.global_position.x)
		torso.apply_central_force(Vector2(center_dir * 1240.0, -1920.0))
		torso.apply_torque(clampf(wrapf(0.0 - torso.rotation, -PI, PI) * 118000.0, -165000.0, 165000.0))

	_apply_relative_limb_pd(head, clampf(-torso.rotation * 0.12, -0.22, 0.22), KP_HEAD * 0.65, KD_HEAD, MAX_HEAD_TORQUE * 0.65, 0.65)
	var lead_arm: RigidBody2D = _get_lead_arm()
	var trail_arm: RigidBody2D = _get_trail_arm()
	var lead_leg: RigidBody2D = _get_lead_leg()
	var trail_leg: RigidBody2D = _get_trail_leg()
	var arm_target: float = -f * 1.15 if framing_active else (-f * 0.85 if sprawling_active else -f * 0.55)
	var leg_target: float = -f * 0.72 if ground_role == "bottom" else (f * 0.34 if sprawling_active else -f * 0.25)
	_apply_relative_limb_pd(lead_arm, arm_target, KP_ARM * 0.75, KD_ARM, MAX_ARM_TORQUE * 0.75, 0.85)
	_apply_relative_limb_pd(trail_arm, arm_target * 0.85, KP_ARM * 0.65, KD_ARM, MAX_ARM_TORQUE * 0.65, 0.75)
	var guided_guard_bot: bool = ground_role == "bottom" and ground_pos_label == "GUARDIA"
	if not guided_top and not guided_guard_bot:
		_apply_relative_limb_pd(lead_leg, leg_target, KP_LEG * 0.55, KD_LEG, MAX_LEG_TORQUE * 0.55, 0.75)
		_apply_relative_limb_pd(trail_leg, -leg_target * 0.65, KP_LEG * 0.45, KD_LEG, MAX_LEG_TORQUE * 0.45, 0.65)


func _apply_balance_pd(delta: float) -> void:
	if round_ended:
		framing_active = false
		sprawling_active = false
		in_ground_exchange = false
		ground_role = ""
		ground_pos_label = ""
		top_pressure_on_me = 0.0
		standup_input = false
		if not is_winner or _winner_grounded:
			_apply_passive_repose_damping()
			return
	if stun_timer > 0.0:
		framing_active = false
		sprawling_active = false
		_apply_passive_repose_damping()
		return
	if in_ground_exchange and not round_ended:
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
	var is_shooting: bool = active_technique == "double_leg" or active_technique == "single_leg" or active_technique == "single_leg_trip"
	var tilt: float = absf(torso.rotation)
	var kuzushi_mult: float = clampf(1.0 - absf(kuzushi) * 0.30, 0.58, 1.0)
	var tilt_mult: float = 1.0 if is_getting_up else clampf(1.0 - maxf(0.0, tilt - 0.55) / 0.85, 0.0, 1.0)
	var posture_factor: float = tilt_mult * kuzushi_mult

	var foot_bottom: float = maxf(front_leg.global_position.y, back_leg.global_position.y) + 36.0
	var grounded: bool = (foot_bottom >= -18.0 and not (round_ended and not is_winner)) or is_getting_up

	var crouch_offset: float = posture_input * 20.0
	var opp_down_under: bool = not round_ended and active_technique == "" and not is_getting_up and opponent != null and opponent.is_physically_down() and absf(torso.global_position.x - opponent.torso.global_position.x) < 62.0
	if active_technique == "seoi":
		crouch_offset = 48.0
	elif active_technique == "uchi_mata":
		crouch_offset = 24.0
	elif active_technique == "suplex":
		crouch_offset = 10.0
	elif _double_leg_follow_timer > 0.0:
		crouch_offset = 18.0
	elif is_shooting:
		crouch_offset = 48.0
	elif opp_down_under:
		crouch_offset = 42.0
	elif ambient_idle:
		crouch_offset = 5.0 + sin(age_timer * 2.4 + float(judoka_id) * 1.4) * 3.8
	var target_y: float = TARGET_TORSO_Y + clampf(crouch_offset, -10.0, 52.0)

	if grounded and posture_factor > 0.05:
		var height_err: float = target_y - torso.global_position.y
		var daze_b: float = 0.62 if dazed_timer > 0.0 else 1.0
		var kp_h: float = (2660.0 * daze_b) if is_getting_up else KP_HEIGHT
		var kd_h: float = 250.0 if is_getting_up else KD_HEIGHT
		var fy: float = height_err * kp_h - torso.linear_velocity.y * kd_h
		fy = clampf(fy, -MAX_UP_FORCE, 6300.0) * posture_factor
		torso.apply_central_force(Vector2(0.0, fy))

		if not is_getting_up and not round_ended and absf(move_input) > 0.05:
			var speed_mult: float = get_walk_speed_mult() * daze_b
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
	if opp_down_under:
		target_torso_rot = f * 0.45
	if ambient_idle and not is_getting_up:
		target_torso_rot = f * 0.07 + sin(age_timer * 1.7 + float(judoka_id)) * 0.032
	if not is_getting_up and active_technique == "seoi":
		target_torso_rot = f * 0.88
	elif not is_getting_up and active_technique == "uchi_mata":
		target_torso_rot = f * 0.92
	elif not is_getting_up and active_technique == "suplex":
		target_torso_rot = -f * 0.72
	elif not is_getting_up and active_technique == "osoto":
		target_torso_rot = f * 0.68
	elif not is_getting_up and is_shooting:
		target_torso_rot = f * 0.85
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
		lead_leg_rel = -f * 0.98 if (tsukuri_timer > 0.0 or action_timer > 0.20) else f * 0.44
	elif not is_getting_up and active_technique == "uchi_mata":
		lead_leg_rel = -f * 0.18
		trail_leg_rel = f * 0.92
	elif not is_getting_up and active_technique == "suplex":
		lead_leg_rel = f * 0.42
		trail_leg_rel = f * 0.28
	elif not is_getting_up and active_technique == "single_leg_trip":
		lead_leg_rel = -f * 0.72
		trail_leg_rel = f * 0.48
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
	elif not is_getting_up and active_technique == "uchi_mata":
		lead_arm_rel = -f * 1.45
		trail_arm_rel = -f * 1.25
	elif not is_getting_up and active_technique == "suplex":
		lead_arm_rel = -f * 0.95
		trail_arm_rel = -f * 0.85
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


func _apply_anatomical_limits() -> void:
	var tone_mult: float = 1.0
	if round_ended and not is_winner:
		tone_mult = 0.35
	elif stun_timer > 0.0:
		tone_mult = 0.58
	elif dazed_timer > 0.0:
		tone_mult = 0.72

	var f: float = float(facing)
	# Active Ukemi tucks chin and throws free arm down to absorb breakfall
	if ukemi_timer > 0.0 and not round_ended:
		_apply_relative_limb_pd(head, f * 0.25, 19500.0, 2400.0, 24000.0, 1.0)
		var slap_arm: RigidBody2D = _get_trail_arm()
		_apply_relative_limb_pd(slap_arm, -f * 0.92, KP_ARM * 1.35, KD_ARM * 1.1, MAX_ARM_TORQUE * 1.2, 1.0)
	else:
		# Stable wrt head inertia (~152) and dt=1/60: kd*dt/I = 0.35 < 0.5
		_apply_soft_joint_limit(head, -0.18, 0.18, 26000.0 * maxf(0.75, tone_mult), 3200.0, 26000.0)

	if in_ground_exchange and not round_ended and active_technique == "" and action_timer <= 0.0 and stun_timer <= 0.0:
		var hip_lo: float = -1.35 if facing >= 0 else -0.38
		var hip_hi: float = 0.38 if facing >= 0 else 1.35
		for leg: RigidBody2D in [front_leg, back_leg]:
			_apply_soft_joint_limit(leg, hip_lo, hip_hi, KP_LEG * 0.38 * tone_mult, KD_LEG * 0.55, MAX_LEG_TORQUE * 0.65)
	else:
		for leg: RigidBody2D in [front_leg, back_leg]:
			_apply_soft_joint_limit(leg, -0.96, 0.96, KP_LEG * 0.38 * tone_mult, KD_LEG * 0.55, MAX_LEG_TORQUE * 0.65)
	for arm: RigidBody2D in [front_arm, back_arm]:
		_apply_soft_joint_limit(arm, -1.85, 1.85, KP_ARM * 0.48 * tone_mult, KD_ARM * 0.65, MAX_ARM_TORQUE * 0.75)


func _apply_soft_joint_limit(body: RigidBody2D, lo: float, hi: float, kp: float, kd: float, max_t: float) -> void:
	var rel: float = wrapf(body.rotation - torso.rotation, -PI, PI)
	if rel >= lo and rel <= hi:
		return
	var clamped: float = clampf(rel, lo, hi)
	var err: float = clamped - rel
	var rel_ang_vel: float = body.angular_velocity - torso.angular_velocity
	body.apply_torque(clampf(err * kp - rel_ang_vel * kd, -max_t, max_t))


func _evaluate_impact_consequence(body_part: String, speed: float, world_pos: Vector2) -> void:
	if round_ended or age_timer < 0.45 or _impact_zone_cooldown > 0.0:
		return
	var front_down: float = Vector2(float(facing), 0.0).rotated(torso.rotation).dot(Vector2.DOWN)
	var is_head_hit: bool = (body_part == "head" and speed >= HEAD_SLAM_SPEED_MIN) or ((body_part == "torso" or body_part == "torso_slam") and front_down >= 0.48 and speed >= FACEPLANT_SPEED_MIN) or (head.global_position.y >= -24.0 and absf(last_head_vel.y) >= HEAD_SLAM_SPEED_MIN)
	var is_heavy_hit: bool = not is_head_hit and speed >= HEAVY_FALL_SPEED_MIN and (thrown_timer > 0.0 or absf(torso.rotation) >= 0.55 or absf(get_back_dot()) >= 0.35)
	if not is_head_hit and not is_heavy_hit:
		return

	var norm: float = clampf((speed - (HEAD_SLAM_SPEED_MIN if is_head_hit else HEAVY_FALL_SPEED_MIN)) / 240.0, 0.0, 1.0)
	var base_cost: float = lerpf(STAMINA_HEAD_MIN, STAMINA_HEAD_MAX, norm) if is_head_hit else lerpf(STAMINA_HEAVY_MIN, STAMINA_HEAVY_MAX, norm)
	var was_suplex: bool = _thrown_by_suplex
	_thrown_by_suplex = false
	if ukemi_window_timer > 0.0:
		ukemi_window_timer = 0.0
		ukemi_timer = UKEMI_ANIM_SEC
		ukemi_flash = 0.52
		last_impact_kind = "ukemi"
		_impact_zone_cooldown = 0.55
		stamina = maxf(0.0, stamina - base_cost * 0.30)
		stun_timer = maxf(0.0, stun_timer - 0.25)
		var slap_pos: Vector2 = _get_trail_arm().to_global(Vector2(0.0, 22.0))
		impact_consequence.emit(judoka_id, "ukemi", norm, Vector2(slap_pos.x, -2.0))
		return
	if was_suplex:
		base_cost *= SUPLEX_SLAM_MULT

	if is_head_hit:
		dazed_timer = maxf(dazed_timer, lerpf(DAZED_HEAD_MIN, DAZED_HEAD_MAX, norm))
		head_slam_flash = 0.58
		stamina = maxf(0.0, stamina - base_cost)
		kuzushi = clampf(kuzushi + (0.45 if front_down >= 0.0 else -0.45), -1.0, 1.0)
		last_impact_kind = "head_slam"
		_impact_zone_cooldown = 0.65
		impact_consequence.emit(judoka_id, "head_slam", norm, head.global_position)
	else:
		dazed_timer = maxf(dazed_timer, lerpf(DAZED_HEAVY_MIN, DAZED_HEAVY_MAX, norm))
		stamina = maxf(0.0, stamina - base_cost)
		last_impact_kind = "heavy_fall"
		_impact_zone_cooldown = 0.55
		impact_consequence.emit(judoka_id, "heavy_fall", norm, world_pos)


func _check_ground_slam() -> void:
	if round_ended or age_timer < 0.45 or impact_debounce > 0.0 or thrown_timer <= 0.0 or thrown_power < 0.55:
		return
	var is_low: bool = torso.global_position.y >= (-58.0 if absf(torso.rotation) >= 1.05 else -46.0)
	var is_down_angle: bool = absf(get_back_dot()) >= 0.40 or absf(torso.rotation) >= 0.80
	if not (is_low and is_down_angle):
		return
	var speed: float = maxf(absf(last_torso_vel.y), last_torso_vel.length() * 0.65)
	if speed < 105.0 and absf(torso.rotation) < 0.85:
		return
	impact_debounce = 0.55
	_evaluate_impact_consequence("torso_slam", maxf(speed, absf(last_head_vel.y)), torso.global_position)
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
	if absf(wrapf(head.rotation - torso.rotation, -PI, PI)) > 0.16:
		head.angular_velocity = lerpf(head.angular_velocity, torso.angular_velocity, 0.78)
	impact_debounce = 0.22 if (absf(get_back_dot()) < 0.22 and absf(torso.rotation) < 0.85) else 0.55
	_evaluate_impact_consequence("torso", speed, torso.global_position)
	impact_reported.emit(judoka_id, speed, get_back_dot(), "torso")


func _on_head_body_entered(body: Node) -> void:
	var col_obj := body as CollisionObject2D
	if col_obj == null or (col_obj.collision_layer & 1) == 0:
		return
	if age_timer < 0.45:
		return
	head.angular_velocity = lerpf(head.angular_velocity, torso.angular_velocity, 0.94)
	var raw_speed: float = maxf(absf(last_head_vel.y), last_head_vel.length() * 0.72)
	if raw_speed >= HEAD_SLAM_SPEED_MIN:
		_evaluate_impact_consequence("head", raw_speed, head.global_position)
	if impact_debounce > 0.0:
		return
	var speed: float = absf(last_head_vel.y)
	if speed < 155.0:
		return
	impact_debounce = 0.22 if (absf(get_back_dot()) < 0.22 and absf(torso.rotation) < 0.85) else 0.55
	impact_reported.emit(judoka_id, speed * 0.85, get_back_dot(), "head")


func _draw_torso() -> void:
	_renderer.draw_torso(self, torso.get_node("Visual") as Node2D)


func _draw_head() -> void:
	_renderer.draw_head(self, head.get_node("Visual") as Node2D)


func _draw_leg(body: RigidBody2D) -> void:
	_renderer.draw_leg(self, body, body.get_node("Visual") as Node2D)


func _draw_arm(body: RigidBody2D) -> void:
	_renderer.draw_arm(self, body, body.get_node("Visual") as Node2D)
