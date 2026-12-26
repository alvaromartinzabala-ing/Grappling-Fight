class_name MatchController
extends Node2D

const SHIAI_JO_INNER_X: float = 390.0
const SHIAI_JO_OUT_X: float = 440.0
const TATAMI_OUTER_X: float = 680.0
const SPAWN_OFFSET_X: float = 128.0
const MATE_TIME_LIMIT: float = 1.5
const IPPON_SLOWMO_SCALE: float = 0.25
const IPPON_SLOWMO_REAL_SEC: float = 0.45
const ROUND_RESET_REAL_SEC: float = 2.0
const MATE_RESET_REAL_SEC: float = 1.15

const JUDOKA_SCENE: PackedScene = preload("res://scenes/judoka.tscn")

@onready var camera: Camera2D = $Camera2D
@onready var backdrop: Node2D = $DojoBackdrop
@onready var grip_overlay: Node2D = $GripOverlay
@onready var joints_root: Node2D = $Joints
@onready var sound_fx: SoundFx = $SoundFx

@onready var p1_score_label: Label = $HUD/TopBar/P1Panel/HBox/ScoreValue
@onready var p2_score_label: Label = $HUD/TopBar/P2Panel/HBox/ScoreValue
@onready var p1_waza_label: Label = $HUD/TopBar/P1Panel/HBox/WazaPips
@onready var p2_waza_label: Label = $HUD/TopBar/P2Panel/HBox/WazaPips
@onready var p1_kuzushi_bar: ColorRect = $HUD/TopBar/P1Panel/KuzushiTrack/Fill
@onready var p2_kuzushi_bar: ColorRect = $HUD/TopBar/P2Panel/KuzushiTrack/Fill
@onready var p1_stamina_bar: ColorRect = $HUD/TopBar/P1Panel/StaminaTrack/Fill
@onready var p2_stamina_bar: ColorRect = $HUD/TopBar/P2Panel/StaminaTrack/Fill
@onready var mode_label: Label = $HUD/TopBar/CenterPanel/ModeBadge
@onready var round_label: Label = $HUD/TopBar/CenterPanel/RoundInfo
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
var _slowmo_remaining: float = 0.0
var _reset_remaining: float = 0.0
var _banner_remaining: float = 0.0
var _shake_power: float = 0.0
var _last_usec: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


static func evaluate_fall_score(impact_speed: float, back_dot: float) -> String:
	if back_dot >= 0.58 and impact_speed >= 245.0:
		return "ippon"
	if (back_dot >= 0.42 and impact_speed >= 145.0) or (absf(back_dot) >= 0.30 and impact_speed >= 210.0):
		return "waza_ari"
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
	p1.throw_executed.connect(_on_throw_executed)
	p2.throw_executed.connect(_on_throw_executed)
	p1.throw_blocked.connect(_on_throw_blocked)
	p2.throw_blocked.connect(_on_throw_blocked)
	p1.kaeshi_executed.connect(_on_kaeshi_executed)
	p2.kaeshi_executed.connect(_on_kaeshi_executed)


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
		if j.throw_executed.is_connected(_on_throw_executed):
			j.throw_executed.disconnect(_on_throw_executed)
		if j.throw_blocked.is_connected(_on_throw_blocked):
			j.throw_blocked.disconnect(_on_throw_blocked)
		if j.kaeshi_executed.is_connected(_on_kaeshi_executed):
			j.kaeshi_executed.disconnect(_on_kaeshi_executed)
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

	if _slowmo_remaining > 0.0:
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


func _on_grip_changed(_judoka_id: int, active: bool) -> void:
	if active:
		sound_fx.play_grip()


func _on_grip_broken(_breaker_id: int) -> void:
	sound_fx.play_grip()
	_shake_power = maxf(_shake_power, 3.5)


func _on_throw_executed(_judoka_id: int, _technique: String, power: float) -> void:
	if power > 0.0:
		sound_fx.play_grip()
		_shake_power = maxf(_shake_power, clampf(power * 4.5, 2.0, 9.0))


func _on_throw_blocked(_attacker_id: int, _defender_id: int, _technique: String) -> void:
	sound_fx.play_tatami_slam(0.28)
	_shake_power = maxf(_shake_power, 4.5)
	if round_active:
		_show_banner("BOGYO", "Entrada bloqueada", Color("8cd6ad"), 0.65)


func _on_kaeshi_executed(defender_id: int, _attacker_id: int, _technique: String) -> void:
	sound_fx.play_signal("waza_ari")
	_shake_power = maxf(_shake_power, 11.0)
	if round_active:
		var side_name: String = "BLANCO" if defender_id == 1 else "AZUL"
		_show_banner("KAESHI!", "Contraataque — %s" % side_name, Color("f5c556"), 0.95)


func _on_judoka_impact(judoka_id: int, impact_speed: float, back_dot: float, _body_part: String) -> void:
	var intensity: float = clampf((impact_speed - 80.0) / 360.0, 0.2, 1.0)
	sound_fx.play_tatami_slam(intensity)
	_shake_power = maxf(_shake_power, intensity * 14.0)
	if not round_active:
		return

	var fallen: Judoka = p1 if judoka_id == 1 else p2
	if fallen == null or not fallen.can_score_from_fall():
		return

	var result: String = evaluate_fall_score(impact_speed, back_dot)
	if result == "":
		return
	var winner_id: int = 2 if judoka_id == 1 else 1
	if result == "ippon":
		_award_ippon(winner_id, "IPPON")
	elif result == "waza_ari":
		_award_waza_ari(winner_id)


func _award_waza_ari(winner_id: int) -> void:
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
	sound_fx.play_signal("waza_ari")
	var side_name: String = "BLANCO" if winner_id == 1 else "AZUL"
	_show_banner("WAZA-ARI", side_name, Color("f0c45d"), 1.25)
	_update_hud()


func _award_ippon(winner_id: int, title: String) -> void:
	round_active = false
	p1.set_round_ended(winner_id)
	p2.set_round_ended(winner_id)
	_clear_all_grips()
	if winner_id == 1:
		p1_points += 1
	else:
		p2_points += 1
	Engine.time_scale = IPPON_SLOWMO_SCALE
	_slowmo_remaining = IPPON_SLOWMO_REAL_SEC
	_reset_remaining = ROUND_RESET_REAL_SEC
	_shake_power = maxf(_shake_power, 20.0)
	sound_fx.play_signal("ippon")
	var side_name: String = "BLANCO" if winner_id == 1 else "AZUL"
	_show_banner(title, "Punto para %s" % side_name, Color("f5c556"), 2.0)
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
	_slowmo_remaining = 0.0
	_reset_remaining = 0.0
	_p1_out_timer = 0.0
	_p2_out_timer = 0.0
	p1_waza_ari = 0
	p2_waza_ari = 0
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
	var p1_pos: Vector2 = p1.get_center_world_pos()
	var p2_pos: Vector2 = p2.get_center_world_pos()
	var midpoint_x: float = clampf((p1_pos.x + p2_pos.x) * 0.5, -240.0, 240.0)
	var midpoint_y: float = clampf(minf(p1_pos.y, p2_pos.y) * 0.38 - 108.0, -240.0, -82.0)
	var target_pos := Vector2(midpoint_x, midpoint_y)

	var dist: float = absf(p1_pos.x - p2_pos.x)
	var desired_zoom: float = clampf(1.18 - maxf(0.0, dist - 220.0) / 900.0, 0.78, 1.12)
	camera.position = camera.position.lerp(target_pos, minf(1.0, real_dt * 6.5))
	var z: float = lerpf(camera.zoom.x, desired_zoom, minf(1.0, real_dt * 5.0))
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

	_apply_kuzushi_bar(p1_kuzushi_bar, p1.kuzushi)
	_apply_kuzushi_bar(p2_kuzushi_bar, p2.kuzushi)
	p1_stamina_bar.size.x = 160.0 * clampf(p1.stamina / Judoka.MAX_STAMINA, 0.0, 1.0)
	p2_stamina_bar.size.x = 160.0 * clampf(p2.stamina / Judoka.MAX_STAMINA, 0.0, 1.0)


func _format_waza_pips(count: int) -> String:
	return "Waza-ari: %s %s" % ["●" if count >= 1 else "○", "●" if count >= 2 else "○"]


func _apply_kuzushi_bar(fill: ColorRect, val: float) -> void:
	var track_w: float = 160.0
	var half_w: float = track_w * 0.5
	var mag: float = clampf(absf(val), 0.0, 1.0)
	var bar_w: float = maxf(2.0, mag * half_w)
	fill.size.x = bar_w
	if val >= 0.0:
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
	# Warm traditional plaster wall background
	backdrop.draw_rect(Rect2(-1200.0, -760.0, 2400.0, 760.0), Color("efe5d1"))
	backdrop.draw_rect(Rect2(-1200.0, -760.0, 2400.0, 120.0), Color("e2d4b8"))

	# Shoji lattice window panels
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

	# Structural cedar pillars and baseboard
	var pillar_xs: Array[float] = [-670.0, -100.0, 80.0, 650.0]
	for px: float in pillar_xs:
		backdrop.draw_rect(Rect2(px, -760.0, 22.0, 760.0), Color("5b3d2b"))
		backdrop.draw_rect(Rect2(px + 15.0, -760.0, 7.0, 760.0), Color("462d1f"))
	backdrop.draw_rect(Rect2(-1200.0, -90.0, 2400.0, 90.0), Color("4b3324"))
	backdrop.draw_rect(Rect2(-1200.0, -92.0, 2400.0, 6.0), Color("704f37"))

	# Minimal hanging scroll (kakemono) centered on back wall
	backdrop.draw_rect(Rect2(-56.0, -370.0, 112.0, 198.0), Color("c4b28f"))
	backdrop.draw_rect(Rect2(-44.0, -352.0, 88.0, 160.0), Color("f7f2e6"))
	backdrop.draw_rect(Rect2(-64.0, -376.0, 128.0, 8.0), Color("3c281b"))
	backdrop.draw_rect(Rect2(-64.0, -174.0, 128.0, 9.0), Color("3c281b"))
	# Abstract brush emblem (enso circle + vertical kanji stroke)
	backdrop.draw_arc(Vector2(0.0, -295.0), 22.0, 0.25, TAU - 0.15, 28, Color("29231f"), 4.2)
	backdrop.draw_line(Vector2(-16.0, -252.0), Vector2(18.0, -252.0), Color("29231f"), 3.6)
	backdrop.draw_line(Vector2(0.0, -264.0), Vector2(0.0, -214.0), Color("29231f"), 4.0)
	backdrop.draw_line(Vector2(-14.0, -226.0), Vector2(14.0, -226.0), Color("29231f"), 3.2)
	backdrop.draw_rect(Rect2(16.0, -218.0, 10.0, 10.0), Color("b83a2d"))

	# Sub-floor wood deck under tatami
	backdrop.draw_rect(Rect2(-1200.0, 0.0, 2400.0, 400.0), Color("3e2b1f"))
	# Outer safety apron mat
	backdrop.draw_rect(Rect2(-TATAMI_OUTER_X, 0.0, TATAMI_OUTER_X * 2.0, 42.0), Color("8d7f55"))
	# Red danger zone (shiai-jo boundary)
	backdrop.draw_rect(Rect2(-SHIAI_JO_OUT_X, 0.0, SHIAI_JO_OUT_X * 2.0, 42.0), Color("b53a2c"))
	# Inner olive/straw combat tatami
	backdrop.draw_rect(Rect2(-SHIAI_JO_INNER_X, 0.0, SHIAI_JO_INNER_X * 2.0, 42.0), Color("b3b473"))

	# Alternating tatami mat seams and weave lines
	var mat_w: float = 130.0
	for i in range(-3, 3):
		var mx: float = float(i) * mat_w
		var shade: Color = Color("b7b878") if (i % 2 == 0) else Color("a6a868")
		backdrop.draw_rect(Rect2(mx, 0.0, mat_w, 42.0), shade)
		backdrop.draw_line(Vector2(mx, 0.0), Vector2(mx, 42.0), Color("4f593b"), 2.4)
		for wy in range(1, 5):
			var yy: float = float(wy) * 8.0
			backdrop.draw_line(Vector2(mx + 2.0, yy), Vector2(mx + mat_w - 2.0, yy), Color("96985e", 0.45), 1.0)

	# Starting position markers (white & blue tapes on tatami)
	backdrop.draw_rect(Rect2(-SPAWN_OFFSET_X - 24.0, 1.0, 48.0, 6.0), Color("f5f2ea"))
	backdrop.draw_rect(Rect2(SPAWN_OFFSET_X - 24.0, 1.0, 48.0, 6.0), Color("2859ad"))
	# Crisp dark bottom trim
	backdrop.draw_line(Vector2(-TATAMI_OUTER_X, 42.0), Vector2(TATAMI_OUTER_X, 42.0), Color("2e2016"), 3.0)
	backdrop.draw_line(Vector2(-TATAMI_OUTER_X, 0.0), Vector2(TATAMI_OUTER_X, 0.0), Color("454c33"), 2.0)

	# Soft contact shadows beneath judokas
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
	if p1 == null or p2 == null:
		return
	_draw_grip_link(p1, p2)
	_draw_grip_link(p2, p1)
	_draw_tsukuri_ring(p1)
	_draw_tsukuri_ring(p2)
	_draw_kuzushi_hint(p1)
	_draw_kuzushi_hint(p2)
	_draw_out_warning(p1, _p1_out_timer)
	_draw_out_warning(p2, _p2_out_timer)


func _draw_tsukuri_ring(j: Judoka) -> void:
	if j.tsukuri_timer <= 0.0:
		return
	var ratio: float = clampf(1.0 - j.tsukuri_timer / Judoka.TSUKURI_DURATION, 0.0, 1.0)
	var col: Color = Color("f2b84b") if j.tsukuri_technique == "seoi" else Color("e06b4f")
	var center: Vector2 = j.torso.global_position
	grip_overlay.draw_arc(center, 36.0 + (1.0 - ratio) * 14.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 24, col, 3.6)


func _draw_grip_link(attacker: Judoka, defender: Judoka) -> void:
	if not attacker.is_gripping:
		return
	var a: Vector2 = attacker.get_hand_world_pos()
	var b: Vector2 = defender.get_lapel_world_pos()
	var tension_col: Color = Color("e8b94f") if attacker.judoka_id == 1 else Color("77b5f0")
	grip_overlay.draw_line(a, b, Color(0.12, 0.09, 0.07, 0.45), 5.0)
	grip_overlay.draw_line(a, b, tension_col, 2.6)
	grip_overlay.draw_circle(b, 5.5, tension_col)
	grip_overlay.draw_arc(b, 5.5, 0.0, TAU, 12, Color("29211a"), 1.5)


func _draw_kuzushi_hint(j: Judoka) -> void:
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


func _draw_out_warning(j: Judoka, timer_val: float) -> void:
	if timer_val <= 0.05:
		return
	var ratio: float = clampf(timer_val / MATE_TIME_LIMIT, 0.0, 1.0)
	var pos: Vector2 = Vector2(j.torso.global_position.x, -195.0)
	grip_overlay.draw_arc(pos, 14.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 20, Color("d94b3b"), 4.0)
