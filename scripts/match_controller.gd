class_name MatchController
extends Node2D

const SHIAI_JO_INNER_X: float = 390.0
const SHIAI_JO_OUT_X: float = 440.0
const TATAMI_OUTER_X: float = 680.0
const SPAWN_OFFSET_X: float = 128.0
const MATE_TIME_LIMIT: float = 1.5
const JUDO_DURATION_SEC: float = 120.0
const GRAPPLING_DURATION_SEC: float = 180.0
const HITSTOP_SCALE: float = 0.04
const HITSTOP_REAL_SEC: float = 0.065
const IPPON_SLOWMO_SCALE: float = 0.25
const IPPON_SLOWMO_REAL_SEC: float = 0.45
const ROUND_RESET_REAL_SEC: float = 2.0
const TAKEDOWN_RESET_REAL_SEC: float = 1.6
const MATE_RESET_REAL_SEC: float = 1.15
const KUZUSHI_TRACK_W: float = 276.0
const STAMINA_TRACK_W: float = 214.0
const MAX_DUST_PARTICLES: int = 48

const PTS_TAKEDOWN: int = 2
const PTS_SWEEP: int = 2
const PTS_GUARD_PASS: int = 3
const PTS_MOUNT: int = 4
const PTS_BACK: int = 4

const JUDOKA_SCENE: PackedScene = preload("res://scenes/judoka.tscn")

@onready var camera: Camera2D = $Camera2D
@onready var backdrop: Node2D = $DojoBackdrop
@onready var grip_overlay: Node2D = $GripOverlay
@onready var joints_root: Node2D = $Joints
@onready var sound_fx: SoundFx = $SoundFx

@onready var top_bar: Control = $HUD/TopBar
@onready var controls_bar: Control = $HUD/ControlsBar
@onready var p1_score_label: Label = $HUD/TopBar/P1Card/P1Panel/HBox/ScoreValue
@onready var p2_score_label: Label = $HUD/TopBar/P2Card/P2Panel/HBox/ScoreValue
@onready var p1_waza_label: Label = $HUD/TopBar/P1Card/P1Panel/HBox/WazaPips
@onready var p2_waza_label: Label = $HUD/TopBar/P2Card/P2Panel/HBox/WazaPips
@onready var p1_kuzushi_bar: ColorRect = $HUD/TopBar/P1Card/P1Panel/KuzushiTrack/Fill
@onready var p2_kuzushi_bar: ColorRect = $HUD/TopBar/P2Card/P2Panel/KuzushiTrack/Fill
@onready var p1_stamina_bar: ColorRect = $HUD/TopBar/P1Card/P1Panel/StaminaRow/StaminaTrack/Fill
@onready var p2_stamina_bar: ColorRect = $HUD/TopBar/P2Card/P2Panel/StaminaRow/StaminaTrack/Fill
@onready var mode_label: Label = $HUD/TopBar/CenterCard/CenterPanel/ModeBadge
@onready var clock_label: Label = $HUD/TopBar/CenterCard/CenterPanel/ClockLabel
@onready var round_label: Label = $HUD/TopBar/CenterCard/CenterPanel/RoundInfo
@onready var banner_label: Label = $HUD/BannerLabel
@onready var sub_banner_label: Label = $HUD/SubBannerLabel

@onready var title_overlay: Control = $HUD/TitleOverlay
@onready var btn_rule_judo: Button = $HUD/TitleOverlay/Center/TitleCard/VBox/RulesetRow/RuleJudo
@onready var btn_rule_sub: Button = $HUD/TitleOverlay/Center/TitleCard/VBox/RulesetRow/RuleSubOnly
@onready var btn_rule_grappling: Button = $HUD/TitleOverlay/Center/TitleCard/VBox/RulesetRow/RuleGrappling
@onready var btn_attire_gi: Button = $HUD/TitleOverlay/Center/TitleCard/VBox/AttireRow/AttireGi
@onready var btn_attire_nogi: Button = $HUD/TitleOverlay/Center/TitleCard/VBox/AttireRow/AttireNoGi
@onready var btn_mode_ai: Button = $HUD/TitleOverlay/Center/TitleCard/VBox/ModeRow/ModeVSAI
@onready var btn_mode_2p: Button = $HUD/TitleOverlay/Center/TitleCard/VBox/ModeRow/Mode2P
@onready var diff_section: Control = $HUD/TitleOverlay/Center/TitleCard/VBox/DiffSection
@onready var btn_diff_0: Button = $HUD/TitleOverlay/Center/TitleCard/VBox/DiffSection/DiffRow/Diff0
@onready var btn_diff_1: Button = $HUD/TitleOverlay/Center/TitleCard/VBox/DiffSection/DiffRow/Diff1
@onready var btn_diff_2: Button = $HUD/TitleOverlay/Center/TitleCard/VBox/DiffSection/DiffRow/Diff2
@onready var btn_start: Button = $HUD/TitleOverlay/Center/TitleCard/VBox/StartBtn
@onready var btn_quit: Button = $HUD/TitleOverlay/Center/TitleCard/VBox/QuitBtn

@onready var pause_overlay: Control = $HUD/PauseOverlay
@onready var btn_resume: Button = $HUD/PauseOverlay/Center/PauseCard/VBox/ResumeBtn
@onready var btn_restart_match: Button = $HUD/PauseOverlay/Center/PauseCard/VBox/RestartMatchBtn
@onready var btn_mute: Button = $HUD/PauseOverlay/Center/PauseCard/VBox/MuteBtn
@onready var btn_menu: Button = $HUD/PauseOverlay/Center/PauseCard/VBox/MenuBtn

@onready var over_overlay: Control = $HUD/MatchOverOverlay
@onready var winner_label: Label = $HUD/MatchOverOverlay/Center/OverCard/VBox/WinnerLabel
@onready var final_score_label: Label = $HUD/MatchOverOverlay/Center/OverCard/VBox/FinalScoreLabel
@onready var stats_label: Label = $HUD/MatchOverOverlay/Center/OverCard/VBox/StatsLabel
@onready var btn_rematch: Button = $HUD/MatchOverOverlay/Center/OverCard/VBox/RematchBtn
@onready var btn_over_menu: Button = $HUD/MatchOverOverlay/Center/OverCard/VBox/OverMenuBtn

var p1: Judoka
var p2: Judoka
var ai: AiSparring = AiSparring.new()

var match_state: String = "title"
var ruleset_mode: String = "judo"
var attire_mode: String = "gi"
var vs_ai: bool = true
var ai_difficulty: int = 1
var target_points: int = 3
var golden_score: bool = false
var draw_result: bool = false
var clock_sec: float = JUDO_DURATION_SEC
var winner_side: int = 0
var win_reason: String = ""

var p1_points: int = 0
var p2_points: int = 0
var p1_waza_ari: int = 0
var p2_waza_ari: int = 0
var round_number: int = 1
var round_active: bool = false

var stats: Dictionary = {
	"p1_ippon": 0, "p2_ippon": 0,
	"p1_waza": 0, "p2_waza": 0,
	"p1_bogyo": 0, "p2_bogyo": 0,
	"p1_kaeshi": 0, "p2_kaeshi": 0,
	"p1_sprawl": 0, "p2_sprawl": 0,
}

var _p1_out_timer: float = 0.0
var _p2_out_timer: float = 0.0
var _hitstop_remaining: float = 0.0
var _pending_slowmo_sec: float = 0.0
var _slowmo_remaining: float = 0.0
var _saved_time_scale: float = 1.0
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
var _style_selected: StyleBoxFlat
var _style_normal: StyleBoxFlat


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
	if tech == "double_leg":
		return "Double Leg"
	if tech == "single_leg":
		return "Single Leg"
	return ""


static func _format_clock(seconds: float) -> String:
	var s: int = maxi(0, int(ceilf(seconds)))
	var mins: int = s / 60
	var secs: int = s % 60
	return "%02d:%02d" % [mins, secs]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_last_usec = Time.get_ticks_usec()
	_init_button_styles()
	_wire_ui()
	backdrop.draw.connect(_draw_dojo)
	grip_overlay.draw.connect(_draw_overlay)
	ai.set_difficulty(ai_difficulty)
	return_to_title()
	backdrop.queue_redraw()


func _exit_tree() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0


func _init_button_styles() -> void:
	_style_selected = StyleBoxFlat.new()
	_style_selected.bg_color = Color(0.28, 0.21, 0.12, 0.96)
	_style_selected.border_width_left = 2
	_style_selected.border_width_top = 2
	_style_selected.border_width_right = 2
	_style_selected.border_width_bottom = 2
	_style_selected.border_color = Color(0.92, 0.74, 0.34, 0.95)
	_style_selected.corner_radius_top_left = 4
	_style_selected.corner_radius_top_right = 4
	_style_selected.corner_radius_bottom_right = 4
	_style_selected.corner_radius_bottom_left = 4

	_style_normal = StyleBoxFlat.new()
	_style_normal.bg_color = Color(0.14, 0.12, 0.1, 0.85)
	_style_normal.border_width_left = 1
	_style_normal.border_width_top = 1
	_style_normal.border_width_right = 1
	_style_normal.border_width_bottom = 1
	_style_normal.border_color = Color(0.42, 0.36, 0.28, 0.65)
	_style_normal.corner_radius_top_left = 4
	_style_normal.corner_radius_top_right = 4
	_style_normal.corner_radius_bottom_right = 4
	_style_normal.corner_radius_bottom_left = 4


func _wire_ui() -> void:
	btn_rule_judo.pressed.connect(_on_select_ruleset.bind("judo"))
	btn_rule_sub.pressed.connect(_on_select_ruleset.bind("sub_only"))
	btn_rule_grappling.pressed.connect(_on_select_ruleset.bind("grappling"))
	btn_attire_gi.pressed.connect(_on_select_attire.bind("gi"))
	btn_attire_nogi.pressed.connect(_on_select_attire.bind("nogi"))
	btn_mode_ai.pressed.connect(_on_select_mode.bind(true))
	btn_mode_2p.pressed.connect(_on_select_mode.bind(false))
	btn_diff_0.pressed.connect(_on_select_diff.bind(0))
	btn_diff_1.pressed.connect(_on_select_diff.bind(1))
	btn_diff_2.pressed.connect(_on_select_diff.bind(2))
	btn_start.pressed.connect(_on_start_pressed)
	btn_quit.pressed.connect(_on_quit_pressed)

	btn_resume.pressed.connect(_on_resume_pressed)
	btn_restart_match.pressed.connect(_on_start_pressed)
	btn_mute.pressed.connect(_on_toggle_mute)
	btn_menu.pressed.connect(return_to_title)

	btn_rematch.pressed.connect(_on_start_pressed)
	btn_over_menu.pressed.connect(return_to_title)


func _on_select_ruleset(mode: String) -> void:
	ruleset_mode = mode
	_refresh_title_buttons()


func _on_select_attire(attire: String) -> void:
	attire_mode = attire
	_refresh_title_buttons()
	if match_state == "title":
		_destroy_judokas()
		_spawn_judokas()
		p1.set_controls_enabled(false)
		p2.set_controls_enabled(false)


func _on_select_mode(use_ai: bool) -> void:
	vs_ai = use_ai
	_refresh_title_buttons()


func _on_select_diff(level: int) -> void:
	ai_difficulty = clampi(level, 0, 2)
	ai.set_difficulty(ai_difficulty)
	_refresh_title_buttons()


func _on_start_pressed() -> void:
	start_match(vs_ai, ai_difficulty, ruleset_mode, attire_mode)


func _on_resume_pressed() -> void:
	set_paused(false)


func _on_quit_pressed() -> void:
	get_tree().quit()


func _refresh_title_buttons() -> void:
	btn_rule_judo.add_theme_stylebox_override("normal", _style_selected if ruleset_mode == "judo" else _style_normal)
	btn_rule_sub.add_theme_stylebox_override("normal", _style_selected if ruleset_mode == "sub_only" else _style_normal)
	btn_rule_grappling.add_theme_stylebox_override("normal", _style_selected if ruleset_mode == "grappling" else _style_normal)
	btn_attire_gi.add_theme_stylebox_override("normal", _style_selected if attire_mode == "gi" else _style_normal)
	btn_attire_nogi.add_theme_stylebox_override("normal", _style_selected if attire_mode == "nogi" else _style_normal)
	btn_mode_ai.add_theme_stylebox_override("normal", _style_selected if vs_ai else _style_normal)
	btn_mode_2p.add_theme_stylebox_override("normal", _style_selected if not vs_ai else _style_normal)
	diff_section.visible = vs_ai
	btn_diff_0.add_theme_stylebox_override("normal", _style_selected if ai_difficulty == 0 else _style_normal)
	btn_diff_1.add_theme_stylebox_override("normal", _style_selected if ai_difficulty == 1 else _style_normal)
	btn_diff_2.add_theme_stylebox_override("normal", _style_selected if ai_difficulty == 2 else _style_normal)


func _reset_stats() -> void:
	stats = {
		"p1_ippon": 0, "p2_ippon": 0,
		"p1_waza": 0, "p2_waza": 0,
		"p1_bogyo": 0, "p2_bogyo": 0,
		"p1_kaeshi": 0, "p2_kaeshi": 0,
		"p1_sprawl": 0, "p2_sprawl": 0,
	}


func start_match(use_ai: bool, ai_diff: int, ruleset: String = "judo", attire: String = "gi") -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	_saved_time_scale = 1.0
	_hitstop_remaining = 0.0
	_pending_slowmo_sec = 0.0
	_slowmo_remaining = 0.0
	_reset_remaining = 0.0
	_ippon_focus_active = false

	vs_ai = use_ai
	ai_difficulty = clampi(ai_diff, 0, 2)
	ai.set_difficulty(ai_difficulty)
	ruleset_mode = ruleset if ruleset in ["judo", "sub_only", "grappling"] else "judo"
	attire_mode = "nogi" if attire == "nogi" else "gi"
	target_points = 3 if ruleset_mode == "judo" else 0
	golden_score = false
	draw_result = false
	winner_side = 0
	win_reason = ""
	clock_sec = JUDO_DURATION_SEC if ruleset_mode == "judo" else GRAPPLING_DURATION_SEC
	p1_points = 0
	p2_points = 0
	p1_waza_ari = 0
	p2_waza_ari = 0
	round_number = 0
	_reset_stats()

	match_state = "playing"
	title_overlay.visible = false
	pause_overlay.visible = false
	over_overlay.visible = false
	top_bar.visible = true
	controls_bar.visible = true
	reset_round()


func return_to_title() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	_saved_time_scale = 1.0
	_hitstop_remaining = 0.0
	_pending_slowmo_sec = 0.0
	_slowmo_remaining = 0.0
	_reset_remaining = 0.0
	_banner_remaining = 0.0
	_ippon_focus_active = false
	_last_technique_name = ""
	golden_score = false
	draw_result = false
	round_active = false
	match_state = "title"
	_vfx_particles.clear()
	_vfx_rings.clear()
	_destroy_judokas()
	round_number = 1
	_spawn_judokas()
	p1.set_controls_enabled(false)
	p2.set_controls_enabled(false)

	title_overlay.visible = true
	pause_overlay.visible = false
	over_overlay.visible = false
	top_bar.visible = false
	controls_bar.visible = false
	banner_label.visible = false
	sub_banner_label.visible = false
	_refresh_title_buttons()
	_update_mute_button()


func set_paused(paused: bool) -> void:
	if paused:
		if match_state != "playing":
			return
		_saved_time_scale = Engine.time_scale
		Engine.time_scale = 1.0
		get_tree().paused = true
		match_state = "paused"
		pause_overlay.visible = true
		_update_mute_button()
	else:
		if match_state != "paused":
			return
		get_tree().paused = false
		if _hitstop_remaining > 0.0 or _slowmo_remaining > 0.0:
			Engine.time_scale = _saved_time_scale
		else:
			Engine.time_scale = 1.0
		_saved_time_scale = 1.0
		match_state = "playing"
		pause_overlay.visible = false


func _on_toggle_mute() -> void:
	sound_fx.toggle_mute()
	_update_mute_button()


func _update_mute_button() -> void:
	btn_mute.text = "SONIDO: OFF" if sound_fx.muted else "SONIDO: ON"


func _leg_takedowns_enabled() -> bool:
	return ruleset_mode != "judo"


func _spawn_judokas() -> void:
	var allow_legs: bool = _leg_takedowns_enabled()
	p1 = JUDOKA_SCENE.instantiate() as Judoka
	p2 = JUDOKA_SCENE.instantiate() as Judoka
	p1.name = "JudokaP1_R%d" % round_number
	p2.name = "JudokaP2_R%d" % round_number
	p1.process_mode = Node.PROCESS_MODE_PAUSABLE
	p2.process_mode = Node.PROCESS_MODE_PAUSABLE
	p1.judoka_id = 1
	p1.facing = 1
	p1.attire_mode = attire_mode
	p1.leg_takedowns_allowed = allow_legs
	p1.opponent = p2
	p1.joint_container = joints_root
	p1.position = Vector2(-SPAWN_OFFSET_X, 0.0)
	p2.judoka_id = 2
	p2.facing = -1
	p2.attire_mode = attire_mode
	p2.leg_takedowns_allowed = allow_legs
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
	p1.shoot_started.connect(_on_shoot_started)
	p2.shoot_started.connect(_on_shoot_started)
	p1.shoot_blocked_illegal.connect(_on_shoot_blocked_illegal)
	p2.shoot_blocked_illegal.connect(_on_shoot_blocked_illegal)
	p1.sprawl_executed.connect(_on_sprawl_executed)
	p2.sprawl_executed.connect(_on_sprawl_executed)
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
		if j.shoot_started.is_connected(_on_shoot_started):
			j.shoot_started.disconnect(_on_shoot_started)
		if j.shoot_blocked_illegal.is_connected(_on_shoot_blocked_illegal):
			j.shoot_blocked_illegal.disconnect(_on_shoot_blocked_illegal)
		if j.sprawl_executed.is_connected(_on_sprawl_executed):
			j.sprawl_executed.disconnect(_on_sprawl_executed)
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
	if event.is_echo():
		return
	if event.is_action_pressed("toggle_mute"):
		_on_toggle_mute()
		return
	if event.is_action_pressed("pause_game"):
		if match_state == "playing":
			set_paused(true)
		elif match_state == "paused":
			set_paused(false)
		return
	if match_state == "title" and event.is_action_pressed("ui_accept"):
		start_match(vs_ai, ai_difficulty, ruleset_mode, attire_mode)
		return
	if match_state != "playing":
		return
	if event.is_action_pressed("toggle_ai"):
		vs_ai = not vs_ai
		ai.reset()
		_update_hud()
		_show_banner("VS IA" if vs_ai else "2P LOCAL", "", Color("f2dfb8"), 0.8)
	elif event.is_action_pressed("restart_round"):
		reset_round()


func _process(_delta: float) -> void:
	var now_us: int = Time.get_ticks_usec()
	var real_dt: float = clampf(float(now_us - _last_usec) / 1000000.0, 0.0, 0.1)
	_last_usec = now_us

	if match_state == "playing":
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

		if round_active:
			_tick_clock(real_dt)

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


func _tick_clock(dt: float) -> void:
	if golden_score:
		clock_sec += dt
		return
	clock_sec = maxf(0.0, clock_sec - dt)
	if clock_sec <= 0.0:
		_on_clock_expired()


func _on_clock_expired() -> void:
	if ruleset_mode == "sub_only":
		_finish_draw()
		return
	if p1_points > p2_points:
		_finish_match(1, "")
	elif p2_points > p1_points:
		_finish_match(2, "")
	elif ruleset_mode == "judo" and p1_waza_ari > p2_waza_ari:
		_finish_match(1, "")
	elif ruleset_mode == "judo" and p2_waza_ari > p1_waza_ari:
		_finish_match(2, "")
	else:
		golden_score = true
		clock_sec = 0.0
		sound_fx.play_signal("ippon")
		_show_banner("GOLDEN SCORE", "El próximo punto gana el combate", Color("f5c556"), 1.6)
		_update_hud()


func _physics_process(delta: float) -> void:
	if get_tree().paused or match_state != "playing":
		return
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
			Input.is_action_just_pressed("p1_osoto"),
			Input.is_action_just_pressed("p1_shoot")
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
				Input.is_action_just_pressed("p2_osoto"),
				Input.is_action_just_pressed("p2_shoot")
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
	if match_state != "playing":
		return
	sound_fx.play_footstep(intensity)
	var j: Judoka = p1 if judoka_id == 1 else p2
	if j != null:
		_spawn_dust(Vector2(j.torso.global_position.x, -1.0), 2, 0.35 * intensity, 0.65)


func _on_grip_changed(_judoka_id: int, active: bool) -> void:
	if active and match_state == "playing":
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


func _on_shoot_started(_judoka_id: int, technique: String) -> void:
	sound_fx.play_entry()
	_last_technique_name = _format_technique(technique)


func _on_shoot_blocked_illegal(_judoka_id: int) -> void:
	if round_active and match_state == "playing":
		_show_banner("SIN PIERNAS", "Prohibido en modo Judo", Color("e07b63"), 0.65)


func _on_sprawl_executed(defender_id: int, _attacker_id: int) -> void:
	var key: String = "p1_sprawl" if defender_id == 1 else "p2_sprawl"
	stats[key] = int(stats[key]) + 1
	sound_fx.play_block()
	_shake_power = maxf(_shake_power, 8.5)
	var def_j: Judoka = p1 if defender_id == 1 else p2
	if def_j != null:
		_spawn_ring(Vector2(def_j.torso.global_position.x, -10.0), 68.0, Color("48c2e0"), 0.36)
		_spawn_dust(Vector2(def_j.torso.global_position.x, -2.0), 8, 0.9, 1.0)
	if round_active:
		_show_banner("SPRAWL!", "Defensa de derribo a pierna", Color("5ad1eb"), 0.85)


func _on_throw_executed(_judoka_id: int, technique: String, power: float) -> void:
	if power > 0.0:
		_last_technique_name = _format_technique(technique)
		sound_fx.play_entry()
		_shake_power = maxf(_shake_power, clampf(power * 4.8, 2.5, 9.5))


func _on_throw_blocked(_attacker_id: int, defender_id: int, _technique: String) -> void:
	var key: String = "p1_bogyo" if defender_id == 1 else "p2_bogyo"
	stats[key] = int(stats[key]) + 1
	sound_fx.play_block()
	_shake_power = maxf(_shake_power, 5.0)
	var def_j: Judoka = p1 if defender_id == 1 else p2
	if def_j != null:
		_spawn_ring(def_j.torso.global_position, 56.0, Color("72c79a"), 0.32)
		_spawn_dust(Vector2(def_j.torso.global_position.x, -2.0), 5, 0.65, 0.85)
	if round_active:
		_show_banner("BOGYO", "Entrada bloqueada", Color("8cd6ad"), 0.68)


func _on_kaeshi_executed(defender_id: int, _attacker_id: int, technique: String) -> void:
	var key: String = "p1_kaeshi" if defender_id == 1 else "p2_kaeshi"
	stats[key] = int(stats[key]) + 1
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
	if match_state != "playing":
		return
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
	if ruleset_mode == "grappling":
		award_grappling_points(winner_id, PTS_TAKEDOWN, "Takedown")
	elif ruleset_mode == "sub_only":
		round_active = false
		_reset_remaining = TAKEDOWN_RESET_REAL_SEC
		_trigger_hitstop(false)
		sound_fx.play_signal("waza_ari")
		var sub_txt: String = _last_technique_name if _last_technique_name != "" else "Sin puntos en Sub Only"
		_show_banner("TAKEDOWN", sub_txt, Color("5ad1eb"), 1.45)
	else:
		if result == "ippon":
			_award_ippon(winner_id, "IPPON")
		elif result == "waza_ari":
			_award_waza_ari(winner_id, impact_speed)


func award_grappling_points(winner_id: int, pts: int, reason: String) -> void:
	if winner_id == 1:
		p1_points += pts
	else:
		p2_points += pts
	round_active = false
	var fallen: Judoka = p2 if winner_id == 1 else p1
	if fallen != null:
		_spawn_ring(Vector2(fallen.torso.global_position.x, -8.0), 92.0, Color("f0c45d"), 0.45)
	if p1 != null and p2 != null:
		p1.set_round_ended(winner_id)
		p2.set_round_ended(winner_id)
	_clear_all_grips()
	sound_fx.play_signal("waza_ari")
	_shake_power = maxf(_shake_power, 14.0)
	if golden_score:
		_finish_match(winner_id, reason)
		return
	_trigger_hitstop(false)
	_reset_remaining = TAKEDOWN_RESET_REAL_SEC
	var side_name: String = "BLANCO" if winner_id == 1 else "AZUL"
	var tech_suffix: String = "" if _last_technique_name == "" else " · %s" % _last_technique_name
	_show_banner("+%d PTS" % pts, "%s · %s%s" % [side_name, reason, tech_suffix], Color("f5c556"), 1.5)
	_update_hud()


func award_submission(winner_id: int, sub_name: String) -> void:
	if match_state != "playing":
		return
	sound_fx.play_signal("ippon")
	_shake_power = maxf(_shake_power, 18.0)
	_finish_match(winner_id, "SUMISIÓN — %s" % sub_name)


func _award_waza_ari(winner_id: int, impact_speed: float = 180.0) -> void:
	var fallen: Judoka = p2 if winner_id == 1 else p1
	if fallen != null:
		_spawn_ring(Vector2(fallen.torso.global_position.x, -8.0), 76.0, Color("f0c45d"), 0.42)
	var stat_key: String = "p1_waza" if winner_id == 1 else "p2_waza"
	stats[stat_key] = int(stats[stat_key]) + 1
	if winner_id == 1:
		p1_waza_ari += 1
		if golden_score:
			p1_points += 1
			_finish_match(1, "")
			return
		if p1_waza_ari >= 2:
			_award_ippon(1, "IPPON")
			sub_banner_label.text = "Waza-ari Awasete Ippon — BLANCO"
			return
	else:
		p2_waza_ari += 1
		if golden_score:
			p2_points += 1
			_finish_match(2, "")
			return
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
	var stat_key: String = "p1_ippon" if winner_id == 1 else "p2_ippon"
	stats[stat_key] = int(stats[stat_key]) + 1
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

	sound_fx.play_signal("ippon")
	_shake_power = maxf(_shake_power, 20.0)
	if ruleset_mode == "judo" and (golden_score or p1_points >= target_points or p2_points >= target_points):
		_finish_match(winner_id, "")
		return

	_trigger_hitstop(true)
	_reset_remaining = ROUND_RESET_REAL_SEC
	var side_name: String = "BLANCO" if winner_id == 1 else "AZUL"
	var sub: String = "Punto para %s" % side_name if _last_technique_name == "" else "%s · %s" % [side_name, _last_technique_name]
	_show_banner(title, sub, Color("f5c556"), 2.0)
	_update_hud()


func _finish_draw() -> void:
	round_active = false
	winner_side = 0
	draw_result = true
	win_reason = "Sin sumisión"
	match_state = "match_over"
	Engine.time_scale = 1.0
	_saved_time_scale = 1.0
	_hitstop_remaining = 0.0
	_pending_slowmo_sec = 0.0
	_slowmo_remaining = 0.0
	_reset_remaining = 0.0
	if p1 != null and p2 != null:
		p1.set_controls_enabled(false)
		p2.set_controls_enabled(false)
	_clear_all_grips()
	banner_label.visible = false
	sub_banner_label.visible = false
	winner_label.text = "EMPATE — SIN SUMISIÓN"
	final_score_label.text = "SUBMISSION ONLY"
	_write_stats_text()
	over_overlay.visible = true
	_update_hud()


func _finish_match(win_id: int, reason: String) -> void:
	round_active = false
	winner_side = win_id
	draw_result = false
	win_reason = reason
	match_state = "match_over"
	Engine.time_scale = 1.0
	_saved_time_scale = 1.0
	_hitstop_remaining = 0.0
	_pending_slowmo_sec = 0.0
	_slowmo_remaining = 0.0
	_reset_remaining = 0.0
	if p1 != null and p2 != null:
		p1.set_round_ended(win_id)
		p2.set_round_ended(win_id)
	_clear_all_grips()

	banner_label.visible = false
	sub_banner_label.visible = false
	var win_name: String = "BLANCO" if win_id == 1 else "AZUL"
	if reason.begins_with("SUMISIÓN"):
		winner_label.text = "VICTORIA POR SUMISIÓN — %s" % win_name
		final_score_label.text = reason
	else:
		winner_label.text = "VICTORIA — %s" % win_name
		var score_line: String = "%d — %d" % [p1_points, p2_points]
		if golden_score:
			score_line += "  ·  GOLDEN SCORE"
		final_score_label.text = score_line
	_write_stats_text()
	over_overlay.visible = true
	_update_hud()


func _write_stats_text() -> void:
	stats_label.text = "BLANCO  vs  AZUL\nIppon: %d — %d   ·   Waza-ari: %d — %d\nBogyo: %d — %d   ·   Kaeshi: %d — %d\nSprawl: %d — %d" % [
		int(stats["p1_ippon"]), int(stats["p2_ippon"]),
		int(stats["p1_waza"]), int(stats["p2_waza"]),
		int(stats["p1_bogyo"]), int(stats["p2_bogyo"]),
		int(stats["p1_kaeshi"]), int(stats["p2_kaeshi"]),
		int(stats["p1_sprawl"]), int(stats["p2_sprawl"]),
	]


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
	_saved_time_scale = 1.0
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
	if _ippon_focus_active and match_state == "playing":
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

	if _shake_power > 0.05 and match_state == "playing":
		camera.offset = Vector2(
			_rng.randf_range(-_shake_power, _shake_power),
			_rng.randf_range(-_shake_power * 0.7, _shake_power * 0.7)
		)
		_shake_power = lerpf(_shake_power, 0.0, minf(1.0, real_dt * 11.0))
	else:
		camera.offset = Vector2.ZERO
		if match_state != "paused":
			_shake_power = 0.0


func _update_hud() -> void:
	if p1 == null or p2 == null:
		return
	var show_waza: bool = ruleset_mode == "judo"
	p1_waza_label.visible = show_waza
	p2_waza_label.visible = show_waza
	if ruleset_mode == "sub_only":
		p1_score_label.text = "SUB"
		p2_score_label.text = "SUB"
	else:
		p1_score_label.text = str(p1_points)
		p2_score_label.text = str(p2_points)
	p1_waza_label.text = _format_waza_pips(p1_waza_ari)
	p2_waza_label.text = _format_waza_pips(p2_waza_ari)

	var rule_tag: String = "JUDO" if ruleset_mode == "judo" else ("SUB ONLY" if ruleset_mode == "sub_only" else "GRAPPLING")
	var att_tag: String = "NO-GI" if attire_mode == "nogi" else "GI"
	mode_label.text = "%s · %s" % [rule_tag, att_tag]
	round_label.text = "RONDA %d · %s" % [round_number, "VS IA" if vs_ai else "2P"]

	if golden_score:
		clock_label.text = "GOLDEN %s" % _format_clock(clock_sec)
		clock_label.add_theme_color_override("font_color", Color("f5c556"))
	else:
		clock_label.text = _format_clock(clock_sec)
		clock_label.add_theme_color_override("font_color", Color("e86d54") if clock_sec <= 15.0 else Color("f7f0db"))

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
	_draw_shoot_ring(p1)
	_draw_shoot_ring(p2)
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
	grip_overlay.draw_arc(j.torso.global_position, 36.0 + (1.0 - ratio) * 14.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 24, col, 3.8)


func _draw_shoot_ring(j: Judoka) -> void:
	if j.shoot_timer <= 0.0:
		return
	var ratio: float = clampf(1.0 - j.shoot_timer / Judoka.SHOOT_ENTRY_DURATION, 0.0, 1.0)
	var col: Color = Color("48c2e0") if j.shoot_technique == "double_leg" else Color("f0b44c")
	var center: Vector2 = Vector2(j.torso.global_position.x, j.torso.global_position.y + 18.0)
	grip_overlay.draw_arc(center, 34.0 + (1.0 - ratio) * 18.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 24, col, 4.0)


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
	grip_overlay.draw_arc(Vector2(j.torso.global_position.x, -195.0), 14.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 20, Color("d94b3b"), 4.0)
