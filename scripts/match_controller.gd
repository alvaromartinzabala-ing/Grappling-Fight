class_name MatchController
extends Node2D

const SHIAI_JO_INNER_X: float = 390.0
const SHIAI_JO_OUT_X: float = 440.0
const TATAMI_OUTER_X: float = 680.0
const SPAWN_OFFSET_X: float = 128.0
const MATE_TIME_LIMIT: float = 1.5
const HITSTOP_SCALE: float = 0.04
const HITSTOP_REAL_SEC: float = 0.065
const IPPON_SLOWMO_SCALE: float = 0.25
const IPPON_SLOWMO_REAL_SEC: float = 0.45
const ROUND_RESET_REAL_SEC: float = 2.0
const MATE_RESET_REAL_SEC: float = 1.15
const KUZUSHI_TRACK_W: float = 276.0
const STAMINA_TRACK_W: float = 214.0
const MAX_DUST_PARTICLES: int = 48

const JUDOKA_SCENE: PackedScene = preload("res://scenes/judoka.tscn")

@onready var camera: Camera2D = $Camera2D
@onready var backdrop: Node2D = $DojoBackdrop
@onready var grip_overlay: Node2D = $GripOverlay
@onready var joints_root: Node2D = $Joints
@onready var sound_fx: SoundFx = $SoundFx

@onready var p1_score_label: Label = $HUD/TopBar/P1Card/P1Panel/HBox/ScoreValue
@onready var p2_score_label: Label = $HUD/TopBar/P2Card/P2Panel/HBox/ScoreValue
@onready var p1_waza_label: Label = $HUD/TopBar/P1Card/P1Panel/HBox/WazaPips
@onready var p2_waza_label: Label = $HUD/TopBar/P2Card/P2Panel/HBox/WazaPips
@onready var p1_kuzushi_bar: ColorRect = $HUD/TopBar/P1Card/P1Panel/KuzushiTrack/Fill
@onready var p2_kuzushi_bar: ColorRect = $HUD/TopBar/P2Card/P2Panel/KuzushiTrack/Fill
@onready var p1_stamina_bar: ColorRect = $HUD/TopBar/P1Card/P1Panel/StaminaRow/StaminaTrack/Fill
@onready var p2_stamina_bar: ColorRect = $HUD/TopBar/P2Card/P2Panel/StaminaRow/StaminaTrack/Fill
@onready var mode_label: Label = $HUD/TopBar/CenterCard/CenterPanel/ModeBadge
@onready var round_label: Label = $HUD/TopBar/CenterCard/CenterPanel/RoundInfo
@onready var banner_label: Label = $HUD/BannerLabel
@onready var sub_banner_label: Label = $HUD/SubBannerLabel

var p1: Judoka
var p2: Judoka
var ai: AiSparring = AiSparring.new()

var vs_ai: bool = true
var p1_points: int = 0
var p2_points: int = 0
var p1_waza_ari: int = 0
var p2_waza_ari: int = 0
var round_number: int = 1
var round_active: bool = true

var _p1_out_timer: float = 0.0
var _p2_out_timer: float = 0.0
var _hitstop_remaining: float = 0.0
var _pending_slowmo_sec: float = 0.0
var _slowmo_remaining: float = 0.0
var _reset_remaining: float = 0.0
var _banner_remaining: float = 0.0
var _shake_power: float = 0.0
var _ippon_focus_active: bool = false
var _ippon_focus_pos: Vector2 = Vector2.ZERO
var _last_technique_name: String = ""
var _last_usec: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _vfx_particles: Array[Dictionary] = []
var _vfx_rings: Array[Dictionary] = []


static func evaluate_fall_score(impact_speed: float, back_dot: float) -> String:
	if back_dot >= 0.58 and impact_speed >= 245.0:
		return "ippon"
	if (back_dot >= 0.42 and impact_speed >= 145.0) or (absf(back_dot) >= 0.30 and impact_speed >= 210.0):
		return "waza_ari"
	return ""


static func _format_technique(tech: String) -> String:
	if tech == "seoi":
		return "Seoi-nage"
	if tech == "osoto":
		return "Osoto-gari"
	if tech == "kaeshi":
		return "Kaeshi-waza"
	return ""


func _ready() -> void:
	_rng.randomize()
	_last_usec = Time.get_ticks_usec()
	backdrop.draw.connect(_draw_dojo)
	grip_overlay.draw.connect(_draw_overlay)
	_spawn_judokas()
	_update_hud()
	_show_banner("HAJIME!", "Comienza el combate", Color("f4ead4"), 1.05)
	sound_fx.play_signal("start")
	backdrop.queue_redraw()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _spawn_judokas() -> void:
	p1 = JUDOKA_SCENE.instantiate() as Judoka
	p2 = JUDOKA_SCENE.instantiate() as Judoka
	p1.name = "JudokaP1_R%d" % round_number
	p2.name = "JudokaP2_R%d" % round_number
	p1.judoka_id = 1
	p1.facing = 1
	p1.opponent = p2
	p1.joint_container = joints_root
	p1.position = Vector2(-SPAWN_OFFSET_X, 0.0)
	p2.judoka_id = 2
	p2.facing = -1
	p2.opponent = p1
	p2.joint_container = joints_root
	p2.position = Vector2(SPAWN_OFFSET_X, 0.0)
	add_child(p1)
	add_child(p2)
	p1.impact_reported.connect(_on_judoka_impact)
	p2.impact_reported.connect(_on_judoka_impact)
	p1.grip_changed.connect(_on_grip_changed)
	p2.grip_changed.connect(_on_grip_changed)
	p1.grip_broken.connect(_on_grip_broken)
	p2.grip_broken.connect(_on_grip_broken)
	p1.tsukuri_started.connect(_on_tsukuri_started)
	p2.tsukuri_started.connect(_on_tsukuri_started)
	p1.throw_executed.connect(_on_throw_executed)
	p2.throw_executed.connect(_on_throw_executed)
	p1.throw_blocked.connect(_on_throw_blocked)
	p2.throw_blocked.connect(_on_throw_blocked)
	p1.kaeshi_executed.connect(_on_kaeshi_executed)
	p2.kaeshi_executed.connect(_on_kaeshi_executed)
	p1.footstep_triggered.connect(_on_footstep)
	p2.footstep_triggered.connect(_on_footstep)


func _clear_all_grips() -> void:
	if joints_root == null:
		return
	for child: Node in joints_root.get_children():
		if child is Joint2D:
			var j := child as Joint2D
			j.node_a = NodePath()
			j.node_b = NodePath()
		joints_root.remove_child(child)
		child.queue_free()


func _destroy_judokas() -> void:
	_clear_all_grips()
	for j: Judoka in [p1, p2]:
		if j == null or not is_instance_valid(j):
			continue
		if j.impact_reported.is_connected(_on_judoka_impact):
			j.impact_reported.disconnect(_on_judoka_impact)
		if j.grip_changed.is_connected(_on_grip_changed):
			j.grip_changed.disconnect(_on_grip_changed)
		if j.grip_broken.is_connected(_on_grip_broken):
			j.grip_broken.disconnect(_on_grip_broken)
		if j.tsukuri_started.is_connected(_on_tsukuri_started):
			j.tsukuri_started.disconnect(_on_tsukuri_started)
		if j.throw_executed.is_connected(_on_throw_executed):
			j.throw_executed.disconnect(_on_throw_executed)
		if j.throw_blocked.is_connected(_on_throw_blocked):
			j.throw_blocked.disconnect(_on_throw_blocked)
		if j.kaeshi_executed.is_connected(_on_kaeshi_executed):
			j.kaeshi_executed.disconnect(_on_kaeshi_executed)
		if j.footstep_triggered.is_connected(_on_footstep):
			j.footstep_triggered.disconnect(_on_footstep)
		j.prepare_for_removal()
		if j.get_parent() == self:
			remove_child(j)
		j.queue_free()
	p1 = null
	p2 = null


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_ai") and not event.is_echo():
		vs_ai = not vs_ai
		ai.reset()
		_update_hud()
		_show_banner("VS IA" if vs_ai else "2P LOCAL", "", Color("f2dfb8"), 0.8)
	elif event.is_action_pressed("restart_round") and not event.is_echo():
		reset_round()


func _process(_delta: float) -> void:
	var now_us: int = Time.get_ticks_usec()
	var real_dt: float = clampf(float(now_us - _last_usec) / 1000000.0, 0.0, 0.1)
	_last_usec = now_us

	if _hitstop_remaining > 0.0:
		_hitstop_remaining -= real_dt
		if _hitstop_remaining <= 0.0:
			if _pending_slowmo_sec > 0.0:
				Engine.time_scale = IPPON_SLOWMO_SCALE
				_slowmo_remaining = _pending_slowmo_sec
				_pending_slowmo_sec = 0.0
			else:
				Engine.time_scale = 1.0
	elif _slowmo_remaining > 0.0:
		_slowmo_remaining -= real_dt
		if _slowmo_remaining <= 0.0:
			Engine.time_scale = 1.0

	if _banner_remaining > 0.0:
		_banner_remaining -= real_dt
		var pop: float = 1.0 + maxf(0.0, _banner_remaining - 0.8) * 0.18
		banner_label.scale = Vector2(pop, pop)
		if _banner_remaining <= 0.0 and round_active:
			banner_label.visible = false
			sub_banner_label.visible = false

	if _reset_remaining > 0.0:
		_reset_remaining -= real_dt
		if _reset_remaining <= 0.0:
			reset_round()

	_update_vfx(real_dt)
	_update_camera(real_dt)
	_update_hud()
	backdrop.queue_redraw()
	grip_overlay.queue_redraw()


func _physics_process(delta: float) -> void:
	if p1 == null or p2 == null:
		return

	if round_active:
		var p1_x: float = Input.get_axis("p1_left", "p1_right")
		var p1_y: float = Input.get_axis("p1_up", "p1_down")
		p1.set_input(
			p1_x,
			p1_y,
			Input.is_action_just_pressed("p1_grab"),
			Input.is_action_just_pressed("p1_seoi"),
			Input.is_action_just_pressed("p1_osoto")
		)

		if vs_ai:
			ai.update_controls(p2, p1, delta)
		else:
			var p2_x: float = Input.get_axis("p2_left", "p2_right")
			var p2_y: float = Input.get_axis("p2_up", "p2_down")
			p2.set_input(
				p2_x,
				p2_y,
				Input.is_action_just_pressed("p2_grab"),
				Input.is_action_just_pressed("p2_seoi"),
				Input.is_action_just_pressed("p2_osoto")
			)

		_check_out_of_bounds(delta)


func _check_out_of_bounds(delta: float) -> void:
	if absf(p1.torso.global_position.x) > SHIAI_JO_OUT_X:
		_p1_out_timer += delta
	else:
		_p1_out_timer = maxf(0.0, _p1_out_timer - delta * 2.0)

	if absf(p2.torso.global_position.x) > SHIAI_JO_OUT_X:
		_p2_out_timer += delta
	else:
		_p2_out_timer = maxf(0.0, _p2_out_timer - delta * 2.0)

	if _p1_out_timer > MATE_TIME_LIMIT or _p2_out_timer > MATE_TIME_LIMIT:
		trigger_mate()


func _spawn_dust(pos: Vector2, count: int, speed_scale: float, size_scale: float) -> void:
	for _i in range(count):
		if _vfx_particles.size() >= MAX_DUST_PARTICLES:
			_vfx_particles.remove_at(0)
		_vfx_particles.append({
			"pos": pos + Vector2(_rng.randf_range(-10.0, 10.0), _rng.randf_range(-4.0, 2.0)),
			"vel": Vector2(_rng.randf_range(-105.0, 105.0) * speed_scale, _rng.randf_range(-78.0, -18.0) * speed_scale),
			"r": _rng.randf_range(3.5, 7.5) * size_scale,
			"life": 0.0,
			"max_life": _rng.randf_range(0.28, 0.56),
			"color": Color("dfd5bc") if _rng.randf() < 0.6 else Color("c7b996"),
		})


func _spawn_ring(pos: Vector2, r_end: float, col: Color, dur: float) -> void:
	_vfx_rings.append({
		"pos": pos,
		"r0": 10.0,
		"r1": r_end,
		"color": col,
		"life": 0.0,
		"max_life": dur,
	})


func _update_vfx(real_dt: float) -> void:
	var idx: int = _vfx_particles.size() - 1
	while idx >= 0:
		var pt: Dictionary = _vfx_particles[idx]
		var life: float = float(pt["life"]) + real_dt
		var max_life: float = float(pt["max_life"])
		if life >= max_life:
			_vfx_particles.remove_at(idx)
		else:
			var vel: Vector2 = pt["vel"]
			pt["pos"] = Vector2(pt["pos"]) + vel * real_dt
			pt["vel"] = vel * maxf(0.0, 1.0 - real_dt * 3.8)
			pt["life"] = life
		idx -= 1

	idx = _vfx_rings.size() - 1
	while idx >= 0:
		var rg: Dictionary = _vfx_rings[idx]
		var life_r: float = float(rg["life"]) + real_dt
		if life_r >= float(rg["max_life"]):
			_vfx_rings.remove_at(idx)
		else:
			rg["life"] = life_r
		idx -= 1


func _trigger_hitstop(chain_slowmo: bool) -> void:
	Engine.time_scale = HITSTOP_SCALE
	_hitstop_remaining = HITSTOP_REAL_SEC
	_pending_slowmo_sec = IPPON_SLOWMO_REAL_SEC if chain_slowmo else 0.0


func _on_footstep(judoka_id: int, intensity: float) -> void:
	sound_fx.play_footstep(intensity)
	var j: Judoka = p1 if judoka_id == 1 else p2
	if j != null:
		_spawn_dust(Vector2(j.torso.global_position.x, -1.0), 2, 0.35 * intensity, 0.65)


func _on_grip_changed(_judoka_id: int, active: bool) -> void:
	if active:
		sound_fx.play_grip()


func _on_grip_broken(breaker_id: int) -> void:
	sound_fx.play_grip_break()
	_shake_power = maxf(_shake_power, 4.0)
	var j: Judoka = p1 if breaker_id == 1 else p2
	if j != null:
		_spawn_ring(j.torso.global_position, 42.0, Color("e3845d"), 0.24)


func _on_tsukuri_started(_judoka_id: int, technique: String) -> void:
	sound_fx.play_entry()
	_last_technique_name = _format_technique(technique)


func _on_throw_executed(_judoka_id: int, technique: String, power: float) -> void:
	if power > 0.0:
		_last_technique_name = _format_technique(technique)
		sound_fx.play_entry()
		_shake_power = maxf(_shake_power, clampf(power * 4.8, 2.5, 9.5))


func _on_throw_blocked(_attacker_id: int, defender_id: int, _technique: String) -> void:
	sound_fx.play_block()
	_shake_power = maxf(_shake_power, 5.0)
	var def_j: Judoka = p1 if defender_id == 1 else p2
	if def_j != null:
		_spawn_ring(def_j.torso.global_position, 56.0, Color("72c79a"), 0.32)
		_spawn_dust(Vector2(def_j.torso.global_position.x, -2.0), 5, 0.65, 0.85)
	if round_active:
		_show_banner("BOGYO", "Entrada bloqueada", Color("8cd6ad"), 0.68)


func _on_kaeshi_executed(defender_id: int, _attacker_id: int, technique: String) -> void:
	_last_technique_name = "Kaeshi — %s" % _format_technique(technique)
	sound_fx.play_signal("waza_ari")
	_shake_power = maxf(_shake_power, 12.0)
	_trigger_hitstop(false)
	var def_j: Judoka = p1 if defender_id == 1 else p2
	if def_j != null:
		_spawn_ring(def_j.torso.global_position, 82.0, Color("f5c556"), 0.42)
		_spawn_dust(Vector2(def_j.torso.global_position.x, -2.0), 7, 0.85, 1.0)
	if round_active:
		var side_name: String = "BLANCO" if defender_id == 1 else "AZUL"
		_show_banner("KAESHI!", "%s · %s" % [side_name, _last_technique_name], Color("f5c556"), 1.0)


func _on_judoka_impact(judoka_id: int, impact_speed: float, back_dot: float, _body_part: String) -> void:
	var intensity: float = clampf((impact_speed - 80.0) / 360.0, 0.2, 1.0)
	sound_fx.play_tatami_slam(intensity)
	_shake_power = maxf(_shake_power, intensity * 14.5)
	var fallen: Judoka = p1 if judoka_id == 1 else p2
	if fallen != null:
		_spawn_dust(Vector2(fallen.torso.global_position.x, -2.0), int(round(lerpf(4.0, 12.0, intensity))), lerpf(0.5, 1.35, intensity), lerpf(0.8, 1.35, intensity))
	if not round_active:
		return
	if fallen == null or not fallen.can_score_from_fall():
		return

	var result: String = evaluate_fall_score(impact_speed, back_dot)
	if result == "":
		return
	var winner_id: int = 2 if judoka_id == 1 else 1
	if result == "ippon":
		_award_ippon(winner_id, "IPPON")
	elif result == "waza_ari":
		_award_waza_ari(winner_id, impact_speed)


func _award_waza_ari(winner_id: int, impact_speed: float = 180.0) -> void:
	var fallen: Judoka = p2 if winner_id == 1 else p1
	if fallen != null:
		_spawn_ring(Vector2(fallen.torso.global_position.x, -8.0), 76.0, Color("f0c45d"), 0.42)
	if winner_id == 1:
		p1_waza_ari += 1
		if p1_waza_ari >= 2:
			_award_ippon(1, "IPPON")
			sub_banner_label.text = "Waza-ari Awasete Ippon — BLANCO"
			return
	else:
		p2_waza_ari += 1
		if p2_waza_ari >= 2:
			_award_ippon(2, "IPPON")
			sub_banner_label.text = "Waza-ari Awasete Ippon — AZUL"
			return
	if impact_speed >= 190.0:
		_trigger_hitstop(false)
	sound_fx.play_signal("waza_ari")
	var side_name: String = "BLANCO" if winner_id == 1 else "AZUL"
	var sub: String = side_name if _last_technique_name == "" else "%s · %s" % [side_name, _last_technique_name]
	_show_banner("WAZA-ARI", sub, Color("f0c45d"), 1.25)
	_update_hud()


func _award_ippon(winner_id: int, title: String) -> void:
	round_active = false
	var fallen: Judoka = p2 if winner_id == 1 else p1
	if fallen != null:
		_ippon_focus_active = true
		_ippon_focus_pos = fallen.torso.global_position
		_spawn_ring(Vector2(fallen.torso.global_position.x, -8.0), 120.0, Color("f5c556"), 0.56)
		_spawn_dust(Vector2(fallen.torso.global_position.x, -2.0), 12, 1.35, 1.35)
	p1.set_round_ended(winner_id)
	p2.set_round_ended(winner_id)
	_clear_all_grips()
	if winner_id == 1:
		p1_points += 1
	else:
		p2_points += 1
	_trigger_hitstop(true)
	_reset_remaining = ROUND_RESET_REAL_SEC
	_shake_power = maxf(_shake_power, 20.0)
	sound_fx.play_signal("ippon")
	var side_name: String = "BLANCO" if winner_id == 1 else "AZUL"
	var sub: String = "Punto para %s" % side_name if _last_technique_name == "" else "%s · %s" % [side_name, _last_technique_name]
	_show_banner(title, sub, Color("f5c556"), 2.0)
	_update_hud()


func trigger_mate() -> void:
	if not round_active:
		return
	round_active = false
	p1.set_controls_enabled(false)
	p2.set_controls_enabled(false)
	_clear_all_grips()
	_reset_remaining = MATE_RESET_REAL_SEC
	sound_fx.play_signal("mate")
	_show_banner("MATE", "Fuera de tatami — regreso al centro", Color("ef8e63"), 1.15)


func reset_round() -> void:
	Engine.time_scale = 1.0
	_hitstop_remaining = 0.0
	_pending_slowmo_sec = 0.0
	_slowmo_remaining = 0.0
	_reset_remaining = 0.0
	_ippon_focus_active = false
	_last_technique_name = ""
	_p1_out_timer = 0.0
	_p2_out_timer = 0.0
	p1_waza_ari = 0
	p2_waza_ari = 0
	_vfx_particles.clear()
	_vfx_rings.clear()
	round_number += 1
	round_active = true
	_destroy_judokas()
	_spawn_judokas()
	ai.reset()
	sound_fx.play_signal("start")
	_show_banner("HAJIME!", "Asalto %d" % round_number, Color("f4ead4"), 0.9)
	_update_hud()


func _show_banner(title: String, subtitle: String, color: Color, duration: float) -> void:
	banner_label.text = title
	banner_label.modulate = color
	banner_label.visible = true
	banner_label.pivot_offset = banner_label.size * 0.5
	sub_banner_label.text = subtitle
	sub_banner_label.visible = subtitle != ""
	_banner_remaining = duration


func _update_camera(real_dt: float) -> void:
	if p1 == null or p2 == null:
		return
	var target_pos: Vector2
	var desired_zoom: float
	if _ippon_focus_active:
		target_pos = Vector2(clampf(_ippon_focus_pos.x, -300.0, 300.0), clampf(_ippon_focus_pos.y - 38.0, -190.0, -68.0))
		desired_zoom = 1.24
	else:
		var p1_pos: Vector2 = p1.get_center_world_pos()
		var p2_pos: Vector2 = p2.get_center_world_pos()
		var midpoint_x: float = clampf((p1_pos.x + p2_pos.x) * 0.5, -240.0, 240.0)
		var midpoint_y: float = clampf(minf(p1_pos.y, p2_pos.y) * 0.38 - 108.0, -240.0, -82.0)
		target_pos = Vector2(midpoint_x, midpoint_y)
		var dist: float = absf(p1_pos.x - p2_pos.x)
		desired_zoom = clampf(1.18 - maxf(0.0, dist - 220.0) / 900.0, 0.78, 1.12)

	camera.position = camera.position.lerp(target_pos, minf(1.0, real_dt * 6.5))
	var z: float = lerpf(camera.zoom.x, desired_zoom, minf(1.0, real_dt * 4.8))
	camera.zoom = Vector2(z, z)

	if _shake_power > 0.05:
		camera.offset = Vector2(
			_rng.randf_range(-_shake_power, _shake_power),
			_rng.randf_range(-_shake_power * 0.7, _shake_power * 0.7)
		)
		_shake_power = lerpf(_shake_power, 0.0, minf(1.0, real_dt * 11.0))
	else:
		camera.offset = Vector2.ZERO
		_shake_power = 0.0


func _update_hud() -> void:
	if p1 == null or p2 == null:
		return
	p1_score_label.text = str(p1_points)
	p2_score_label.text = str(p2_points)
	p1_waza_label.text = _format_waza_pips(p1_waza_ari)
	p2_waza_label.text = _format_waza_pips(p2_waza_ari)
	mode_label.text = "VS IA" if vs_ai else "2P LOCAL"
	round_label.text = "RONDA %d" % round_number

	_apply_kuzushi_bar(p1_kuzushi_bar, p1.kuzushi, 1.0)
	_apply_kuzushi_bar(p2_kuzushi_bar, p2.kuzushi, -1.0)
	p1_stamina_bar.size.x = STAMINA_TRACK_W * clampf(p1.stamina / Judoka.MAX_STAMINA, 0.0, 1.0)
	p2_stamina_bar.size.x = STAMINA_TRACK_W * clampf(p2.stamina / Judoka.MAX_STAMINA, 0.0, 1.0)


func _format_waza_pips(count: int) -> String:
	return "Waza-ari: %s %s" % ["●" if count >= 1 else "○", "●" if count >= 2 else "○"]


func _apply_kuzushi_bar(fill: ColorRect, val: float, dir_sign: float) -> void:
	var half_w: float = KUZUSHI_TRACK_W * 0.5
	var mag: float = clampf(absf(val), 0.0, 1.0)
	var bar_w: float = maxf(2.0, mag * half_w)
	fill.size.x = bar_w
	if val * dir_sign >= 0.0:
		fill.position.x = half_w
	else:
		fill.position.x = half_w - bar_w
	if mag < 0.32:
		fill.color = Color("7fb069")
	elif mag < 0.62:
		fill.color = Color("e3b24c")
	else:
		fill.color = Color("cc4d3b")


func _draw_dojo() -> void:
	backdrop.draw_rect(Rect2(-1200.0, -760.0, 2400.0, 760.0), Color("efe5d1"))
	backdrop.draw_rect(Rect2(-1200.0, -760.0, 2400.0, 120.0), Color("e2d4b8"))

	var panel_xs: Array[float] = [-540.0, -320.0, 120.0, 340.0]
	for px: float in panel_xs:
		backdrop.draw_rect(Rect2(px, -360.0, 200.0, 270.0), Color("f7f1e3"))
		backdrop.draw_rect(Rect2(px, -360.0, 200.0, 270.0), Color("6e4c36"), false, 5.0)
		for gx in range(1, 4):
			var lx: float = px + float(gx) * 50.0
			backdrop.draw_line(Vector2(lx, -360.0), Vector2(lx, -90.0), Color("9a7759"), 2.0)
		for gy in range(1, 5):
			var ly: float = -360.0 + float(gy) * 54.0
			backdrop.draw_line(Vector2(px, ly), Vector2(px + 200.0, ly), Color("9a7759"), 2.0)

	var pillar_xs: Array[float] = [-670.0, -100.0, 80.0, 650.0]
	for px: float in pillar_xs:
		backdrop.draw_rect(Rect2(px, -760.0, 22.0, 760.0), Color("5b3d2b"))
		backdrop.draw_rect(Rect2(px + 15.0, -760.0, 7.0, 760.0), Color("462d1f"))
	backdrop.draw_rect(Rect2(-1200.0, -90.0, 2400.0, 90.0), Color("4b3324"))
	backdrop.draw_rect(Rect2(-1200.0, -92.0, 2400.0, 6.0), Color("704f37"))

	backdrop.draw_rect(Rect2(-56.0, -370.0, 112.0, 198.0), Color("c4b28f"))
	backdrop.draw_rect(Rect2(-44.0, -352.0, 88.0, 160.0), Color("f7f2e6"))
	backdrop.draw_rect(Rect2(-64.0, -376.0, 128.0, 8.0), Color("3c281b"))
	backdrop.draw_rect(Rect2(-64.0, -174.0, 128.0, 9.0), Color("3c281b"))
	backdrop.draw_arc(Vector2(0.0, -295.0), 22.0, 0.25, TAU - 0.15, 28, Color("29231f"), 4.2)
	backdrop.draw_line(Vector2(-16.0, -252.0), Vector2(18.0, -252.0), Color("29231f"), 3.6)
	backdrop.draw_line(Vector2(0.0, -264.0), Vector2(0.0, -214.0), Color("29231f"), 4.0)
	backdrop.draw_line(Vector2(-14.0, -226.0), Vector2(14.0, -226.0), Color("29231f"), 3.2)
	backdrop.draw_rect(Rect2(16.0, -218.0, 10.0, 10.0), Color("b83a2d"))

	backdrop.draw_rect(Rect2(-1200.0, 0.0, 2400.0, 400.0), Color("3e2b1f"))
	backdrop.draw_rect(Rect2(-TATAMI_OUTER_X, 0.0, TATAMI_OUTER_X * 2.0, 42.0), Color("8d7f55"))
	backdrop.draw_rect(Rect2(-SHIAI_JO_OUT_X, 0.0, SHIAI_JO_OUT_X * 2.0, 42.0), Color("b53a2c"))
	backdrop.draw_rect(Rect2(-SHIAI_JO_INNER_X, 0.0, SHIAI_JO_INNER_X * 2.0, 42.0), Color("b3b473"))

	var mat_w: float = 130.0
	for i in range(-3, 3):
		var mx: float = float(i) * mat_w
		var shade: Color = Color("b7b878") if (i % 2 == 0) else Color("a6a868")
		backdrop.draw_rect(Rect2(mx, 0.0, mat_w, 42.0), shade)
		backdrop.draw_line(Vector2(mx, 0.0), Vector2(mx, 42.0), Color("4f593b"), 2.4)
		for wy in range(1, 5):
			var yy: float = float(wy) * 8.0
			backdrop.draw_line(Vector2(mx + 2.0, yy), Vector2(mx + mat_w - 2.0, yy), Color("96985e", 0.45), 1.0)

	backdrop.draw_rect(Rect2(-SPAWN_OFFSET_X - 24.0, 1.0, 48.0, 6.0), Color("f5f2ea"))
	backdrop.draw_rect(Rect2(SPAWN_OFFSET_X - 24.0, 1.0, 48.0, 6.0), Color("2859ad"))
	backdrop.draw_line(Vector2(-TATAMI_OUTER_X, 42.0), Vector2(TATAMI_OUTER_X, 42.0), Color("2e2016"), 3.0)
	backdrop.draw_line(Vector2(-TATAMI_OUTER_X, 0.0), Vector2(TATAMI_OUTER_X, 0.0), Color("454c33"), 2.0)

	if p1 != null:
		_draw_shadow(p1)
	if p2 != null:
		_draw_shadow(p2)


func _draw_shadow(j: Judoka) -> void:
	var h: float = maxf(0.0, -j.torso.global_position.y - 30.0)
	var scale_s: float = clampf(1.0 - h / 320.0, 0.35, 1.0)
	var rx: float = 34.0 * scale_s
	var ry: float = 6.5 * scale_s
	var cx: float = j.torso.global_position.x
	var pts := PackedVector2Array()
	for i in range(18):
		var a: float = TAU * float(i) / 18.0
		pts.append(Vector2(cx + cos(a) * rx, 5.0 + sin(a) * ry))
	backdrop.draw_colored_polygon(pts, Color(0.14, 0.11, 0.08, 0.28 * scale_s))


func _draw_overlay() -> void:
	_draw_vfx()
	if p1 == null or p2 == null:
		return
	_draw_grip_link(p1, p2)
	_draw_grip_link(p2, p1)
	_draw_tsukuri_ring(p1)
	_draw_tsukuri_ring(p2)
	_draw_kuzushi_hint(p1, p2)
	_draw_kuzushi_hint(p2, p1)
	_draw_out_warning(p1, _p1_out_timer)
	_draw_out_warning(p2, _p2_out_timer)


func _draw_vfx() -> void:
	for pt: Dictionary in _vfx_particles:
		var t: float = clampf(float(pt["life"]) / maxf(float(pt["max_life"]), 0.001), 0.0, 1.0)
		var col: Color = pt["color"]
		col.a = (1.0 - t) * 0.58
		var r: float = float(pt["r"]) * (0.7 + t * 0.9)
		grip_overlay.draw_circle(pt["pos"], r, col)

	for rg: Dictionary in _vfx_rings:
		var t_r: float = clampf(float(rg["life"]) / maxf(float(rg["max_life"]), 0.001), 0.0, 1.0)
		var col_r: Color = rg["color"]
		col_r.a = (1.0 - t_r) * 0.85
		var rad: float = lerpf(float(rg["r0"]), float(rg["r1"]), 1.0 - pow(1.0 - t_r, 2.2))
		grip_overlay.draw_arc(rg["pos"], rad, 0.0, TAU, 32, col_r, lerpf(4.5, 1.2, t_r))


func _draw_grip_link(attacker: Judoka, defender: Judoka) -> void:
	if not attacker.is_gripping:
		return
	var a: Vector2 = attacker._get_lead_arm().to_global(Vector2(0.0, 16.0))
	var b: Vector2 = defender.get_lapel_world_pos()
	var tension: float = clampf(attacker.grip_tension, 0.0, 1.0)
	var base_col: Color = Color("e3b84f") if attacker.judoka_id == 1 else Color("77b5f0")
	var hot_col: Color = Color("d95b3c")
	var tension_col: Color = base_col.lerp(hot_col, maxf(0.0, (tension - 0.35) / 0.65))
	var lw: float = lerpf(2.2, 4.2, tension)
	grip_overlay.draw_line(a, b, Color(0.12, 0.09, 0.07, 0.45), lw + 2.4)
	grip_overlay.draw_line(a, b, tension_col, lw)
	grip_overlay.draw_circle(b, 5.2 + tension * 1.4, tension_col)
	grip_overlay.draw_arc(b, 5.2 + tension * 1.4, 0.0, TAU, 12, Color("29211a"), 1.5)


func _draw_tsukuri_ring(j: Judoka) -> void:
	if j.tsukuri_timer <= 0.0:
		return
	var ratio: float = clampf(1.0 - j.tsukuri_timer / Judoka.TSUKURI_DURATION, 0.0, 1.0)
	var col: Color = Color("f2b84b") if j.tsukuri_technique == "seoi" else Color("e06b4f")
	var center: Vector2 = j.torso.global_position
	grip_overlay.draw_arc(center, 36.0 + (1.0 - ratio) * 14.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 24, col, 3.8)


func _draw_kuzushi_hint(j: Judoka, attacker: Judoka) -> void:
	var mag: float = absf(j.kuzushi)
	if mag < 0.28:
		return
	var base: Vector2 = Vector2(j.torso.global_position.x, j.torso.global_position.y - 84.0)
	var dir_x: float = signf(j.kuzushi) * float(j.facing)
	var col: Color = Color("e3b24c") if mag < 0.6 else Color("cc4d3b")
	var tip: Vector2 = base + Vector2(dir_x * (12.0 + mag * 18.0), 0.0)
	grip_overlay.draw_line(base, tip, col, 3.0)
	grip_overlay.draw_line(tip, tip + Vector2(-dir_x * 6.0, -5.0), col, 2.4)
	grip_overlay.draw_line(tip, tip + Vector2(-dir_x * 6.0, 5.0), col, 2.4)

	if attacker != null and attacker.is_gripping and mag >= 0.35 and round_active:
		var tag: String = "SEOI" if j.kuzushi >= 0.35 else "OSOTO"
		var tag_col: Color = Color("f0c45d") if tag == "SEOI" else Color("e06b4f")
		var font: Font = ThemeDB.fallback_font
		var text_pos: Vector2 = base + Vector2(-18.0, -10.0)
		grip_overlay.draw_string_outline(font, text_pos, tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 3, Color("1d1611"))
		grip_overlay.draw_string(font, text_pos, tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, tag_col)


func _draw_out_warning(j: Judoka, timer_val: float) -> void:
	if timer_val <= 0.05:
		return
	var ratio: float = clampf(timer_val / MATE_TIME_LIMIT, 0.0, 1.0)
	var pos: Vector2 = Vector2(j.torso.global_position.x, -195.0)
	grip_overlay.draw_arc(pos, 14.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 20, Color("d94b3b"), 4.0)
