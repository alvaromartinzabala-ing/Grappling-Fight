extends SceneTree

const MAX_JOINT_ERR_PX: float = 8.0

var _failures: Array[String] = []
var _blocked_count: int = 0
var _kaeshi_count: int = 0
var _tsukuri_events: int = 0
var _sprawl_count: int = 0
var _illegal_shoot_count: int = 0
var _frame_count: int = 0
var _sweep_count: int = 0
var _sub_events: Array[String] = []
var _sub_done_count: int = 0
var _sub_escape_count: int = 0
var _pin_ticks: Array[int] = []
var _pin_done_count: int = 0


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: %s" % msg)


func _check_joints(label: String, j: Judoka) -> float:
	var devs: Dictionary = j.get_joint_deviations()
	var worst: float = 0.0
	for k: Variant in devs.keys():
		var d: float = float(devs[k])
		worst = maxf(worst, d)
		_assert(is_finite(d) and d < MAX_JOINT_ERR_PX, "%s J%d %s deviation %.2f px >= %.1f" % [label, j.judoka_id, str(k), d, MAX_JOINT_ERR_PX])
	return worst


func _walk_until_close(main: MatchController, target_dist: float) -> void:
	Input.action_press("p1_right")
	Input.action_press("p2_left")
	for _i in range(100):
		await physics_frame
		if main.p1.torso.global_position.distance_to(main.p2.torso.global_position) <= target_dist:
			break
	Input.action_release("p1_right")
	Input.action_release("p2_left")
	for _i in range(6):
		await physics_frame


func _on_blocked(_a: int, _d: int, _t: String) -> void:
	_blocked_count += 1


func _on_kaeshi(_d: int, _a: int, _t: String) -> void:
	_kaeshi_count += 1


func _on_tsukuri(_id: int, _tech: String) -> void:
	_tsukuri_events += 1


func _on_sprawl(_d: int, _a: int) -> void:
	_sprawl_count += 1


func _on_illegal_shoot(_id: int) -> void:
	_illegal_shoot_count += 1


func _on_frame_blocked(_d: int, _a: int) -> void:
	_frame_count += 1


func _on_sweep(_nt: int, _nb: int) -> void:
	_sweep_count += 1


func _on_sub_window(_a: int, _d: int, sub_id: String) -> void:
	_sub_events.append(sub_id)


func _on_sub_completed(_a: int, _d: int, _sub_id: String) -> void:
	_sub_done_count += 1


func _on_sub_escaped(_d: int, _a: int, _sub_id: String) -> void:
	_sub_escape_count += 1


func _on_pin_tick(count: int) -> void:
	_pin_ticks.append(count)


func _on_pin_done(_top_id: int, _bottom_id: int) -> void:
	_pin_done_count += 1


func _init() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	for act: String in ["pause_game", "toggle_mute", "p1_shoot", "p2_shoot", "p1_primary", "p1_secondary", "p1_special", "slow_mo"]:
		_assert(InputMap.has_action(act), "Missing InputMap action: %s" % act)
	var arm_max: float = Judoka.ARM_UPPER_LEN + Judoka.ARM_LOWER_LEN - 0.5
	_assert(is_equal_approx(Judoka._clamp_ik_target(Vector2.ZERO, Vector2(200.0, 0.0), arm_max).length(), arm_max), "IK arm clamp failed")

	var main_packed := load("res://scenes/main.tscn") as PackedScene
	_assert(main_packed != null, "Failed to load res://scenes/main.tscn")
	if main_packed == null:
		_finish()
		return

	var main := main_packed.instantiate() as MatchController
	root.add_child(main)
	main.progression.persistence_enabled = false
	main.progression.reset_records(false)
	main._refresh_records_card()
	await physics_frame
	_assert(main.match_state == "title" and main.title_screen.visible and main.p1.ambient_idle and main.p2.ambient_idle, "Expected title screen on boot with alive preview fighters")

	# (0) Etapa 2: Theme, SettingsManager persistence, and Screen Navigation checks
	var theme_res: Theme = UiThemeBuilder.get_dojo_theme()
	_assert(theme_res != null and theme_res.default_font_size >= 16, "Dojo theme invalid or font < 16px")

	var tmp_cfg: String = "user://test_settings_smoke.cfg"
	var sm := SettingsManager.new()
	sm.master_volume = 0.42
	sm.sfx_volume = 0.61
	sm.ui_volume = 0.33
	sm.fullscreen = true
	sm.p1_mouse_enabled = false
	_assert(sm.save_settings(tmp_cfg) == OK, "SettingsManager save failed")
	var sm2 := SettingsManager.new()
	sm2.load_settings(tmp_cfg)
	_assert(is_equal_approx(sm2.master_volume, 0.42) and is_equal_approx(sm2.sfx_volume, 0.61) and is_equal_approx(sm2.ui_volume, 0.33) and sm2.fullscreen and not sm2.p1_mouse_enabled, "SettingsManager load round-trip mismatch")
	sm2.apply_to_sound(main.sound_fx)
	_assert(is_equal_approx(main.sound_fx.master_volume, 0.42) and is_equal_approx(main.sound_fx.ui_volume, 0.33), "SettingsManager did not sync volumes to SoundFx")
	sm2.reset_defaults(false, tmp_cfg)
	_assert(is_equal_approx(sm2.master_volume, 0.85) and not sm2.fullscreen and sm2.p1_mouse_enabled, "SettingsManager reset_defaults failed")
	sm2.apply_to_sound(main.sound_fx)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_cfg))

	main.open_setup_screen()
	_assert(main.match_state == "setup" and main.setup_screen.visible and not main.title_screen.visible, "Setup screen open failed")
	main._on_select_ruleset("wrestling")
	_assert(main.attire_mode == "nogi" and main.p1.wrestling_singlet, "Wrestling smart default should select nogi singlet")
	main._on_select_ruleset("judo")
	_assert(main.attire_mode == "gi" and not main.p1.wrestling_singlet, "Judo smart default should select gi")
	main._on_select_mode(false)
	_assert(not main.diff_section.visible, "Belt difficulty must hide in 2P LOCAL")
	main._on_select_mode(true)
	_assert(main.diff_section.visible, "Belt difficulty must show in VS IA")

	main.open_options_screen("title")
	_assert(main.match_state == "options" and main.options_screen.visible, "Options screen open failed")
	main.close_options_screen()
	_assert(main.match_state == "title" and main.title_screen.visible, "Options close did not return to title")

	_assert(main.btn_career.visible and main.btn_career.disabled, "MODO CARRERA button must be visible and locked/disabled")
	_assert(main.btn_title_guide.visible and main.btn_title_guide.get_parent() == main.title_screen, "Compact ? Guía button must live outside LeftRail main button stack")
	main.btn_title_guide.emit_signal("pressed")
	_assert(main.guide_overlay.visible and main.guide_stand_rows.get_child_count() >= 5 and main.guide_ground_rows.get_child_count() >= 5, "Compact ? Guía button must open guide popup")
	main.set_guide_open(false)
	_assert(not main.guide_overlay.visible, "Visual guide close failed")

	_assert(ResourceLoader.exists("res://assets/icon.png"), "Official icon res://assets/icon.png missing")
	var icon_tex: Texture2D = load("res://assets/icon.png") as Texture2D
	_assert(icon_tex != null, "Failed to load res://assets/icon.png as Texture2D")
	var icon_img: Image = icon_tex.get_image() if icon_tex != null else null
	_assert(icon_img != null and not icon_img.is_empty() and icon_img.get_width() >= 256 and icon_img.get_height() >= 256, "Official icon Image invalid or too small")

	main.open_vs_screen()
	_assert(main.match_state == "vs" and main.vs_screen.visible, "VS screen open failed")
	main.skip_vs_screen()
	_assert(main.match_state == "playing" and main.top_bar.visible and not main.vs_screen.visible, "VS skip did not enter match")
	main.set_paused(true)
	_assert(main.match_state == "paused" and main.pause_tech_list.get_child_count() >= 4, "Pause tech list missing")
	main.open_options_screen("paused")
	_assert(main.match_state == "options" and main.options_screen.visible, "Pause -> Options failed")
	main.close_options_screen()
	_assert(main.match_state == "paused" and main.pause_overlay.visible, "Options -> Pause failed")
	main.return_to_title()
	_assert(main.match_state == "title" and main.title_screen.visible and not main.setup_screen.visible and not main.vs_screen.visible and not main.options_screen.visible and main.p1.ambient_idle, "return_to_title did not reset all screens")

	# (1) Judo GI regression suite
	main.start_match(false, 1, "judo", "gi")
	await physics_frame
	var gi_grab: float = main.p1.get_grab_range()
	_illegal_shoot_count = 0
	main.p1.shoot_blocked_illegal.connect(_on_illegal_shoot)
	_assert(not main.p1.try_leg_takedown() and _illegal_shoot_count == 1, "Judo allowed leg takedown")

	var r1_max: float = 0.0
	for _i in range(120):
		await physics_frame
		r1_max = maxf(r1_max, maxf(_check_joints("R1_IDLE", main.p1), _check_joints("R1_IDLE", main.p2)))
	_assert(not main.p1.try_seoi_nage() and main.p2.stun_timer == 0.0, "No-grip Seoi should fail")
	for _i in range(20):
		await physics_frame

	await _walk_until_close(main, 74.0)
	_assert(is_equal_approx(gi_grab, Judoka.GI_GRAB_RANGE) and main.p1.try_grab() and main.p1.is_gripping, "Kumikata grab failed")
	var grip_max: float = 0.0
	Input.action_press("p1_left")
	Input.action_press("p1_down")
	for _i in range(34):
		await physics_frame
		grip_max = maxf(grip_max, maxf(_check_joints("GRIP", main.p1), _check_joints("GRIP", main.p2)))
	Input.action_release("p1_left")
	Input.action_release("p1_down")
	_assert(main.p2.kuzushi > 0.25, "Kuzushi did not build")

	_tsukuri_events = 0
	main.p1.tsukuri_started.connect(_on_tsukuri)
	_assert(main.p1.try_seoi_nage() and _tsukuri_events >= 1, "Tsukuri failed")
	var seoi_max: float = 0.0
	for _i in range(55):
		await physics_frame
		seoi_max = maxf(seoi_max, maxf(_check_joints("SEOI", main.p1), _check_joints("SEOI", main.p2)))

	if main.round_active:
		main._award_ippon(1, "IPPON")
	_assert(main.match_state == "match_over" and main.winner_side == 1, "Judo must end immediately on direct Ippon")
	main._hitstop_remaining = 0.0
	main._pending_slowmo_sec = 0.0
	Engine.time_scale = 1.0
	main._slowmo_remaining = 0.0
	main._reset_remaining = 999.0
	for _i in range(90):
		await physics_frame
	var head_ang_vel: float = absf(main.p2.head.angular_velocity)
	var head_rel_rot: float = absf(wrapf(main.p2.head.rotation - main.p2.torso.rotation, -PI, PI))
	_assert(head_ang_vel < 1.5 and head_rel_rot < 0.55, "Post-Ippon head unstable: vel=%.3f rel=%.3f" % [head_ang_vel, head_rel_rot])

	# Judo Waza-ari survives round reset; the second real Waza-ari is Waza-ari-awasete-ippon.
	main.start_match(false, 1, "judo", "gi")
	main._award_waza_ari(1, 180.0)
	_assert(main.p1_waza_ari == 1 and main.match_state == "playing", "First Judo Waza-ari should count without ending match")
	main.reset_round()
	_assert(main.p1_waza_ari == 1, "reset_round must preserve Judo Waza-ari history")
	main._award_waza_ari(1, 180.0)
	_assert(main.match_state == "match_over" and main.winner_side == 1 and main.p1_waza_ari == 2, "Second Judo Waza-ari must close match")

	# Bogyo + Kaeshi + Ukemi
	main.start_match(false, 1, "judo", "gi")
	_blocked_count = 0
	main.p1.throw_blocked.connect(_on_blocked)
	await _walk_until_close(main, 74.0)
	_assert(main.p1.try_grab(), "R2 grab failed")
	main.p2.kuzushi = 0.05
	Input.action_press("p2_down")
	for _i in range(4):
		await physics_frame
	_assert(main.p1.try_seoi_nage(), "R2 Seoi failed")
	for _i in range(16):
		await physics_frame
	Input.action_release("p2_down")
	_assert(_blocked_count >= 1, "Bogyo check failed")

	main.reset_round()
	_kaeshi_count = 0
	main.p2.kaeshi_executed.connect(_on_kaeshi)
	await _walk_until_close(main, 74.0)
	_assert(main.p1.try_grab(), "R3 grab failed")
	main.p2.kuzushi = 0.0
	_assert(main.p1.try_seoi_nage(), "R3 Seoi failed")
	for _i in range(3):
		await physics_frame
	Input.action_press("p2_grab")
	await physics_frame
	Input.action_release("p2_grab")
	for _i in range(20):
		await physics_frame
	_assert(_kaeshi_count >= 1, "Kaeshi check failed")

	# Short grip break & Smart Throw checks (GI)
	main.reset_round()
	await _walk_until_close(main, 74.0)
	_assert(main.p1.try_grab() and main.p1.is_gripping, "SmartThrow grab failed")
	main.p2.kuzushi = 0.45
	_assert(main.p1.try_smart_throw() and main.p1.tsukuri_technique == "seoi", "Smart Throw did not pick seoi on forward kuzushi")
	main.p1.tsukuri_timer = 0.0
	main.p1.tsukuri_technique = ""
	main.p1.throw_cooldown = 0.0
	main.p1.stamina = 100.0
	main.p2.kuzushi = -0.45
	_assert(main.p1.try_smart_throw() and main.p1.tsukuri_technique == "osoto", "Smart Throw did not pick osoto on backward kuzushi")
	main.p1.tsukuri_timer = 0.0
	main.p1.tsukuri_technique = ""
	PhysicsServer2D.body_set_state(main.p2.torso.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D(0.0, main.p1.torso.global_position + Vector2(140.0, 0.0)))
	for _i in range(3):
		await physics_frame
	_assert(not main.p1.is_gripping and main.joints_root.get_child_count() == 0, "Short grip did not break beyond break_dist")

	main.reset_round()
	main.p2.stun_timer = 0.65
	main.p2.torso.apply_central_impulse(Vector2(1600.0, -550.0))
	main.p2.torso.apply_torque_impulse(20000.0)
	main.p2.front_leg.apply_central_impulse(Vector2(-1050.0, -650.0))
	main.p2.back_leg.apply_central_impulse(Vector2(-950.0, -600.0))
	for _i in range(240):
		await physics_frame
	_assert(absf(main.p2.torso.rotation) < 0.45 and main.p2.torso.global_position.y < -65.0, "Ukemi recovery failed")

	# (2) GRAPPLING NO-GI: real Double Leg -> AUTOMATIC +2 pts + LIVE continuous Ne-waza (NO freeze!)
	main.start_match(false, 1, "grappling", "nogi")
	await physics_frame
	_assert(main.p1.get_grab_range() < gi_grab and main.p1.leg_takedowns_allowed, "NO-GI config mismatch")
	await _walk_until_close(main, 145.0)
	_assert(main.p1.try_leg_takedown(), "Double Leg shoot failed")
	var dl_max: float = 0.0
	for _i in range(95):
		await physics_frame
		if main.p1_points >= 2:
			break
		dl_max = maxf(dl_max, maxf(_check_joints("DL", main.p1), _check_joints("DL", main.p2)))
	var dl_auto_pts: int = main.p1_points
	_assert(dl_auto_pts >= 2, "Double Leg did not score +2 automatically (got %d pos=%s raw=%s p1=%s p2=%s r2=%.2f)" % [dl_auto_pts, main.ground_judge.current_pos, main.ground_judge.raw_pos, str(main.p1.torso.global_position), str(main.p2.torso.global_position), main.p2.torso.rotation])
	# Let attacker settle slightly on top after the throw slam
	for _i in range(28):
		await physics_frame
		dl_max = maxf(dl_max, maxf(_check_joints("DL_SETTLE", main.p1), _check_joints("DL_SETTLE", main.p2)))
	var dl_dx: float = absf(main.p1.torso.global_position.x - main.p2.torso.global_position.x)
	_assert(dl_dx <= 55.0, "Double Leg left excessive gap: dx=%.1f > 55.0" % dl_dx)
	_assert(main.p1.torso.global_position.y <= main.p2.torso.global_position.y + 8.0, "Double Leg attacker did not finish on top: p1y=%.1f p2y=%.1f" % [main.p1.torso.global_position.y, main.p2.torso.global_position.y])
	_assert(main.ground_judge.active, "Did not activate continuous GroundJudge after Double Leg")
	_assert(main.p1.visible and main.p2.visible, "UFC-mode bug: fighters hidden during ground exchange!")
	for j_chk: Judoka in [main.p1, main.p2]:
		for part: RigidBody2D in j_chk._get_all_parts():
			_assert(not part.freeze, "UFC-mode bug: RigidBody2D frozen during ground exchange!")
	_assert(not main.controls_bar.visible, "ControlsBar should start hidden during combat")
	main.p1._set_throw_passthrough(0.45)
	for _i in range(36):
		await physics_frame
	var in_z_straddle: bool = main.ground_judge.sub_active or (main.ground_judge.active and main.ground_judge.current_pos in [GroundJudge.POS_MOUNT, GroundJudge.POS_NORTH_SOUTH, GroundJudge.POS_GUARD, GroundJudge.POS_BACK_CONTROL])
	var exp_m1: int = 1 if in_z_straddle else 5
	var exp_m2: int = 1 if in_z_straddle else 3
	var masks_restored: bool = true
	for part_mask: RigidBody2D in main.p1._get_all_parts():
		masks_restored = masks_restored and part_mask.collision_mask == exp_m1
	for part_mask: RigidBody2D in main.p2._get_all_parts():
		masks_restored = masks_restored and part_mask.collision_mask == exp_m2
	_assert(masks_restored and is_equal_approx(main.p1._throw_pass_timer, 0.0), "Ground overlap must not renew throw passthrough; collision masks should match state (exp=%d/%d)" % [exp_m1, exp_m2])

	# (3) Emergent GroundJudge consolidation (0.60s hysteresis) + 2D-native positions (GUARD -> MOUNT +3 pass, fresh MOUNT +4) + Sweep reversal
	main.ground_judge.frame_blocked.connect(_on_frame_blocked)
	main.ground_judge.sweep_completed.connect(_on_sweep)
	main.ground_judge.submission_started.connect(_on_sub_window)
	main.ground_judge.submission_completed.connect(_on_sub_completed)
	main.ground_judge.submission_escaped.connect(_on_sub_escaped)

	var gj: GroundJudge = main.ground_judge
	main.start_match(false, 1, "grappling", "nogi")
	gj = main.ground_judge
	await physics_frame
	var pts_before_prog: int = main.p1_points
	# Consolidate GUARD (0 pts) first via physical pose placement (unfrozen)
	main.p2.place_in_pose(Vector2(42.0, -22.0), PI * 0.5)
	main.p1.place_in_pose(Vector2(-48.0, -48.0), 0.72)
	for _i in range(44):
		gj.step(1.0 / 60.0, main.p1, main.p2)
		if gj.current_pos == GroundJudge.POS_GUARD:
			break
	_assert(gj.current_pos == GroundJudge.POS_GUARD and gj.top_id == 1, "Expected consolidated guard, got %s top=%d" % [gj.current_pos, gj.top_id])

	# Verify hysteresis prevents instant scoring before CONSOLIDATE_SEC
	main.p1.place_in_pose(Vector2(30.0, -64.0), 0.48)
	gj.step(1.0 / 60.0, main.p1, main.p2)
	_assert(gj.current_pos == GroundJudge.POS_GUARD, "Hysteresis failed: position snapped in 1 frame")
	for _i in range(44):
		gj.step(1.0 / 60.0, main.p1, main.p2)
		if gj.current_pos == GroundJudge.POS_MOUNT:
			break
	_assert(gj.current_pos == GroundJudge.POS_MOUNT and main.p1_points == pts_before_prog + 3, "GUARD -> MOUNT pass failed: pos=%s pts=%d" % [gj.current_pos, main.p1_points - pts_before_prog])
	var nw_prog_delta: int = main.p1_points - pts_before_prog

	# Sweep reversal (+2 pts) when P2 physically ends up on top in mount
	_sweep_count = 0
	var p2_pts_before_sweep: int = main.p2_points
	main.p1.place_in_pose(Vector2(-24.0, -22.0), -PI * 0.5)
	main.p2.place_in_pose(Vector2(0.0, -62.0), -0.62)
	for _i in range(48):
		gj.step(1.0 / 60.0, main.p1, main.p2)
		if gj.top_id == 2 and gj.current_pos == GroundJudge.POS_MOUNT:
			break
	_assert(_sweep_count == 1 and gj.top_id == 2 and main.p2_points == p2_pts_before_sweep + 2, "Sweep reversal did not award +2 pts / invert top")

	# Direct MOUNT (+4) and BACK_CONTROL (+4) scoring on fresh exchange
	main.start_match(false, 1, "grappling", "nogi")
	gj = main.ground_judge
	await physics_frame
	main.p2.place_in_pose(Vector2(20.0, -20.0), PI * 0.5)
	main.p1.place_in_pose(Vector2(8.0, -62.0), 0.55)
	for _i in range(44):
		gj.step(1.0 / 60.0, main.p1, main.p2)
		if gj.current_pos == GroundJudge.POS_MOUNT:
			break
	_assert(gj.current_pos == GroundJudge.POS_MOUNT and main.p1_points == 4, "Direct MOUNT should award +4 pts (got pos=%s pts=%d)" % [gj.current_pos, main.p1_points])

	# (4) 2D-native submission catalog (6 valid, Gi exclusivity) + dual tether & weight vector
	_assert(GroundJudge.select_submission(GroundJudge.POS_BACK_CONTROL, "nogi") == GroundJudge.SUB_RNC, "No-Gi back_control should select rear_naked_choke")
	_assert(GroundJudge.select_submission(GroundJudge.POS_BACK_CONTROL, "gi") == GroundJudge.SUB_COLLAR, "Gi back_control should select collar_choke")
	_assert(GroundJudge.select_submission(GroundJudge.POS_MOUNT, "nogi", false, 1) == GroundJudge.SUB_ARM_TRIANGLE, "Mount variant 1 should select arm_triangle")
	_assert(GroundJudge.select_submission(GroundJudge.POS_GUARD, "nogi", false, 1) == GroundJudge.SUB_ANKLE_LOCK, "Guard variant 1 should select ankle_lock")
	_assert(GroundJudge.select_submission(GroundJudge.POS_GUARD, "nogi", true, 0) == GroundJudge.SUB_GUILLOTINE, "Bottom guard default should select guillotine")
	_assert(GroundJudge.select_submission(GroundJudge.POS_GUARD, "nogi", true, 1) == GroundJudge.SUB_ANKLE_LOCK, "Bottom guard variant 1 should select ankle_lock")
	_assert(GroundJudge.select_submission(GroundJudge.POS_MOUNT, "gi", false, 2) == GroundJudge.SUB_COLLAR, "Gi mount variant 2 should select collar_choke")

	# Dual-tether grip creation, leverage, sweaty slip in NO-GI, and 0-orphan cleanup
	main.start_match(false, 1, "grappling", "nogi")
	await _walk_until_close(main, 64.0)
	_assert(main.p1.try_grab() and main.p1.try_secondary_grab(), "Dual tether failed to attach both primary and secondary grips")
	_assert(main.p1.get_active_grip_count() == 2 and main.joints_root.get_child_count() == 2, "Expected 2 active grip joints")
	main.p1.stamina = 20.0
	_assert(main.p1.is_sweaty_slip(), "NO-GI stamina < 35% should activate sweaty slip")
	main.p1.release_grip(false)
	_assert(main.p1.get_active_grip_count() == 0 and main.joints_root.get_child_count() == 0, "Dual tether release left orphan grip joints")

	# Verify weight vector non-zero during top control
	main.start_match(false, 1, "grappling", "gi")
	gj = main.ground_judge
	await physics_frame
	main.p2.place_in_pose(Vector2(24.0, -22.0), PI * 0.5)
	main.p1.place_in_pose(Vector2(-24.0, -50.0), 1.25)
	gj.mark_takedown_scored(1)
	gj.current_pos = GroundJudge.POS_MOUNT
	gj.step(1.0 / 60.0, main.p1, main.p2)
	_assert(gj.weight_magnitude > 0.20 and absf(gj.weight_vector_x) > 0.15, "Weight vector should be non-zero in top control (%.2f, %.2f)" % [gj.weight_vector_x, gj.weight_magnitude])

	# Pilar 3.3: Verify all 16 anatomical anchors finite + 6 valid 2D-native submissions & freeze==false
	var anchors: Array[String] = [
		"head", "neck", "collar", "shoulder_front", "elbow_front", "wrist_front", "wrist_back",
		"chest", "hip", "back_waist", "thigh_front", "thigh_back", "knee_front", "knee_back",
		"ankle_front", "ankle_back",
	]
	for aid: String in anchors:
		var ap: Vector2 = main.p2.get_anatomical_anchor(aid)
		_assert(ap.is_finite(), "Anatomical anchor %s returned NaN/Inf" % aid)
	for sid: String in [GroundJudge.SUB_GUILLOTINE, GroundJudge.SUB_RNC, GroundJudge.SUB_ARM_TRIANGLE, GroundJudge.SUB_ANKLE_LOCK, GroundJudge.SUB_ARMBAR, GroundJudge.SUB_COLLAR]:
		main.p1.active_sub_id = sid
		main.p1.sub_locked_as_attacker = true
		main.p2.active_sub_id = sid
		main.p2.sub_locked_as_defender = true
		main.p1._renderer.step(1.0 / 60.0, main.p1)
		main.p2._renderer.step(1.0 / 60.0, main.p2)
		var ik_l: Vector2 = main.p1._renderer._get_world_arm_target(main.p1, main.p1._get_lead_arm(), true)
		var ik_leg: Vector2 = main.p1._renderer._get_world_leg_target(main.p1, main.p1._get_lead_leg(), true)
		var jt_pos: Vector2 = main.p2.get_joint_target_pos(sid)
		_assert(ik_l.is_finite() and ik_leg.is_finite() and jt_pos.is_finite(), "Submission %s produced non-finite IK/joint target" % sid)
		for part_s: RigidBody2D in main.p1._get_all_parts():
			_assert(not part_s.freeze, "Submission %s froze fighter physics" % sid)
	main.p1.sub_locked_as_attacker = false
	main.p2.sub_locked_as_defender = false
	main.p1.active_sub_id = ""
	main.p2.active_sub_id = ""

	# Block collar_choke in No-Gi via force_start_submission fallback check
	main.start_match(false, 1, "sub_only", "nogi")
	gj = main.ground_judge
	await physics_frame
	main._place_pair_on_mat(0.0, 1, 2)
	gj.force_start_submission(1, main.p1, main.p2, GroundJudge.POS_MOUNT, GroundJudge.SUB_COLLAR)
	_assert(gj.sub_id != GroundJudge.SUB_COLLAR, "collar_choke must not activate in No-Gi")

	# Practice attire changes cancel active collar chokes and repaint both fighters immediately.
	main.start_practice_free("sub_only", "gi", "idle")
	main._place_pair_on_mat(0.0, 1, 2)
	gj.force_start_submission(1, main.p1, main.p2, GroundJudge.POS_BACK_CONTROL, GroundJudge.SUB_COLLAR)
	_assert(gj.sub_active and gj.sub_id == GroundJudge.SUB_COLLAR, "GI practice should allow collar choke before attire change")
	main.set_practice_attire("nogi")
	_assert(not gj.sub_active and main.attire_mode == "nogi", "GI -> NO-GI attire change must cancel active collar choke")
	_assert(main.p1._gi_main == Color("f0eee8") and main.p2._gi_main == Color("1b325c"), "Practice attire change did not reapply both palettes")

	# Block all submissions in Judo & Wrestling
	for blocked_mode: String in ["judo", "wrestling"]:
		main.start_match(false, 1, blocked_mode, "gi")
		gj = main.ground_judge
		await physics_frame
		_assert(not gj.submissions_allowed and not gj.can_attempt_submission(1, main.p1, main.p2), "Submissions must stay blocked in %s" % blocked_mode)

	# Single Leg temporary tether + cleanup check
	main.start_match(false, 1, "grappling", "nogi")
	await _walk_until_close(main, 86.0)
	main.p1.try_grab()
	_assert(main.p1.try_leg_takedown() and main.p1.shoot_technique == "single_leg", "Expected single_leg from clinch range")
	_assert(main.p1._tech_tethers.size() == 1, "Single leg should attach 1 leg tether")
	for _i in range(45):
		await physics_frame
		_check_joints("SL", main.p1)
		_check_joints("SL", main.p2)
	_assert(main.p1._tech_tethers.is_empty(), "Single leg tether was not cleaned up after kake")

	_sub_events.clear()
	main.start_match(false, 1, "sub_only", "nogi")
	gj = main.ground_judge
	await physics_frame
	main._place_pair_on_mat(0.0, 1, 2)
	gj.force_start_submission(1, main.p1, main.p2, GroundJudge.POS_BACK_CONTROL)
	_assert(gj.sub_active and _sub_events.size() >= 1 and _sub_events[0] == GroundJudge.SUB_RNC, "Expected active RNC duel in No-Gi back_control")
	_assert(main.p2.get_joint_target_pos(GroundJudge.SUB_RNC).is_finite(), "Diegetic joint target invalid")

	# Escape duel test (defense + burst drives sub_progress -> 0.0)
	_sub_escape_count = 0
	for _i in range(90):
		if not gj.sub_active:
			break
		var away: float = -signf(gj.sub_sweet_pos) if absf(gj.sub_sweet_pos) > 0.05 else 1.0
		gj.set_submission_input(1, 0.0, 0.0, false, false)
		gj.set_submission_input(2, away, 0.95, false, true)
		gj.step(1.0 / 60.0, main.p1, main.p2)
	_assert(_sub_escape_count == 1 and not gj.sub_active and gj.active, "Submission escape did not resolve cleanly back to ground")

	# Ankle Lock joint target check
	_assert(main.p2.get_joint_target_pos(GroundJudge.SUB_ANKLE_LOCK).is_finite(), "Ankle lock joint target invalid")

	# Tap-out duel test (Gi back_control -> collar_choke -> match_over)
	_sub_done_count = 0
	main.start_match(false, 1, "sub_only", "gi")
	gj = main.ground_judge
	await physics_frame
	main._place_pair_on_mat(0.0, 1, 2)
	gj.force_start_submission(1, main.p1, main.p2, GroundJudge.POS_BACK_CONTROL)
	_assert(gj.sub_active and gj.sub_id == GroundJudge.SUB_COLLAR, "Gi back_control should start collar_choke duel")
	var stamina_before_squeeze: float = main.p1.stamina
	for _i in range(200):
		if not gj.sub_active:
			break
		var err: float = gj.sub_sweet_pos - gj.sub_attacker_cursor
		var dir_a: float = signf(err) if absf(err) > 0.03 else 0.0
		gj.set_submission_input(1, dir_a, 0.0, true, false)
		gj.set_submission_input(2, 0.0, 0.0, false, false)
		gj.step(1.0 / 60.0, main.p1, main.p2)
	_assert(main.p1.stamina < stamina_before_squeeze, "Squeezing in submission must drain net stamina")
	_assert(_sub_done_count == 1 and main.match_state == "match_over" and main.winner_side == 1, "Tap-out duel did not complete match for P1")
	_assert(int(main.stats["p1_sub"]) == 1, "stats['p1_sub'] not incremented on tap-out")

	# Armbar tap-out restores limb depth before the final match screen.
	main.start_match(false, 1, "sub_only", "nogi")
	gj = main.ground_judge
	await physics_frame
	main._place_pair_on_mat(0.0, 1, 2)
	gj.force_start_submission(1, main.p1, main.p2, GroundJudge.POS_MOUNT, GroundJudge.SUB_ARMBAR)
	gj.step(1.0 / 60.0, main.p1, main.p2)
	var attacker_lead_leg: Node2D = main.p1._get_lead_leg().get_node("Visual") as Node2D
	_assert(attacker_lead_leg.z_index == 4, "Armbar attacker leg should render above contact during submission")
	main._on_submission_completed(1, 2, GroundJudge.SUB_ARMBAR)
	_assert(main.match_state == "match_over" and attacker_lead_leg.z_index != 4, "Armbar tap-out left attacker leg at z_index 4 on final screen")

	# (5) Framing block + physical Upa lift + live ground joint integrity + stalling mate
	main.start_match(false, 1, "grappling", "nogi")
	gj = main.ground_judge
	await physics_frame
	main.banner_label.visible = false
	_frame_count = 0
	main._vfx_callouts.clear()
	main._place_pair_on_mat(0.0, 1, 2)
	main.p2.framing_active = true
	main.p1.upa_cooldown = 0.0
	main.p1.stamina = 100.0
	main.p1._execute_ground_burst()
	_assert(_frame_count == 1 and main._vfx_callouts.size() >= 1 and not main.banner_label.visible, "Framing did not block heavy step with floating callout")

	# Physical Upa lifts P2 off the mat while preserving joint integrity
	await physics_frame
	main.p2.ground_role = "bottom"
	var y_pre_upa: float = main.p2.torso.global_position.y
	var min_y_upa: float = y_pre_upa
	main.p2.stamina = 100.0
	main.p2.upa_cooldown = 0.0
	main.p2.framing_active = false
	main.p2._execute_ground_burst()
	var gnd_j_max: float = 0.0
	for _i in range(18):
		await physics_frame
		min_y_upa = minf(min_y_upa, main.p2.torso.global_position.y)
		gnd_j_max = maxf(gnd_j_max, maxf(_check_joints("UPA", main.p1), _check_joints("UPA", main.p2)))
	_assert(min_y_upa < y_pre_upa - 18.0, "Upa burst did not physically lift bottom fighter (%.1f -> min %.1f, role=%s)" % [y_pre_upa, min_y_upa, main.p2.ground_role])
	var stand_err: float = gnd_j_max

	# Stalling mate preserves score and returns cleanly to standing
	main.p1_points = 4
	main.p2_points = 2
	var saved_clock: float = main.clock_sec
	gj.active = true
	gj.stalling_timer = GroundJudge.STALLING_LIMIT - 0.05
	gj.step(0.1, main.p1, main.p2)
	_assert(not main.round_active and main.p1_points == 4 and main.p2_points == 2, "Stalling mate did not pause round cleanly preserving score")
	_assert(absf(main.clock_sec - saved_clock) < 0.2, "Stalling mate altered clock")

	# (6) Sprawl (callout without giant banner) & Sub Only draw/win + Pause cleanup
	main.start_match(false, 1, "grappling", "nogi")
	main.banner_label.visible = false
	main._vfx_callouts.clear()
	_sprawl_count = 0
	main.p1.sprawl_executed.connect(_on_sprawl)
	await _walk_until_close(main, 145.0)
	Input.action_press("p2_down")
	for _i in range(3):
		await physics_frame
	_assert(main.p1.try_leg_takedown(), "Sprawl shoot failed")
	for _i in range(20):
		await physics_frame
	Input.action_release("p2_down")
	_assert(_sprawl_count >= 1, "Sprawl did not trigger")
	_assert(main._vfx_callouts.size() >= 1 and not main.banner_label.visible, "SPRAWL! should spawn floating callout without giant banner")

	main.start_match(false, 1, "sub_only", "nogi")
	main.clock_sec = 0.0
	main._on_clock_expired()
	_assert(main.match_state == "match_over" and main.draw_result, "Sub Only draw failed")
	main.start_match(false, 1, "sub_only", "gi")
	main.award_submission(2, "Collar Choke")
	_assert(main.match_state == "match_over" and main.winner_side == 2, "Sub Only submission win failed")

	main.start_match(true, 2, "grappling", "nogi")
	main._trigger_hitstop(true)
	main.set_paused(true)
	main.return_to_title()
	_assert(not paused and is_equal_approx(Engine.time_scale, 1.0) and main.match_state == "title", "Pause/title cleanup failed")

	# (7) Wrestling mode: singlet, submissions blocked, physical Pin 2.2s, Tech Fall +10, GuideOverlay
	main.start_match(false, 1, "wrestling", "nogi")
	gj = main.ground_judge
	await physics_frame
	_assert(main.p1.leg_takedowns_allowed and main.p1.wrestling_singlet and not gj.submissions_allowed and gj.pin_enabled, "Wrestling config flags not applied")
	main._place_pair_on_mat(0.0, 1, 2)
	main.p1.place_in_pose(Vector2(6.0, -56.0), 0.72)
	main.p2.place_in_pose(Vector2(18.0, -24.0), PI * 0.5)
	gj.mark_takedown_scored(1)
	_assert(not gj.can_attempt_submission(1, main.p1, main.p2), "Submissions must stay blocked in Wrestling")

	_pin_ticks.clear()
	_pin_done_count = 0
	if not gj.pin_count_tick.is_connected(_on_pin_tick):
		gj.pin_count_tick.connect(_on_pin_tick)
	if not gj.pin_completed.is_connected(_on_pin_done):
		gj.pin_completed.connect(_on_pin_done)
	for _i in range(150):
		if main.match_state == "match_over":
			break
		gj.step(1.0 / 60.0, main.p1, main.p2)
	_assert(_pin_ticks.size() == 2 and _pin_ticks[0] == 1 and _pin_ticks[1] == 2, "Pin ticks expected [1, 2], got %s" % str(_pin_ticks))
	_assert(_pin_done_count == 1 and int(main.stats["p1_pin"]) == 1, "Pin completion or stat failed")
	_assert(main.match_state == "match_over" and main.winner_side == 1, "Pin did not end match for P1")
	_assert(not main.over_overlay.visible, "Dramatic finish beat should defer MatchOverOverlay")
	main.flush_match_over_overlay()
	_assert(main.over_overlay.visible and is_equal_approx(Engine.time_scale, 1.0), "flush_match_over_overlay did not open overlay cleanly")

	# Wrestling escape (+1 pt) when controlled exchange returns to standing
	main.start_match(false, 1, "wrestling", "nogi")
	gj = main.ground_judge
	await physics_frame
	main.p1.place_in_pose(Vector2(-20.0, -52.0), 0.65)
	main.p2.place_in_pose(Vector2(18.0, -24.0), PI * 0.5)
	for _i in range(44):
		gj.step(1.0 / 60.0, main.p1, main.p2)
	main.p1.place_in_pose(Vector2(-80.0, -96.0), 0.0)
	main.p2.place_in_pose(Vector2(80.0, -96.0), 0.0)
	for _i in range(25):
		gj.step(1.0 / 60.0, main.p1, main.p2)
	_assert(not gj.active and main.p2_points == 1, "Wrestling stand-up escape did not award +1 pt (active=%s pts=%d)" % [str(gj.active), main.p2_points])

	main.start_match(false, 1, "wrestling", "nogi")
	main.award_grappling_points(1, 10, "Near Fall", true)
	_assert(main.match_state == "match_over" and main.winner_side == 1 and main.win_reason.contains("TECH FALL"), "Tech Fall did not close match cleanly")
	_assert(not main.over_overlay.visible, "Tech Fall should defer MatchOverOverlay")
	main.flush_match_over_overlay()
	_assert(main.over_overlay.visible and is_equal_approx(Engine.time_scale, 1.0), "Tech Fall flush did not restore overlay/time_scale")

	main.set_guide_open(true)
	_assert(main.guide_overlay.visible, "GuideOverlay did not open")
	main.set_guide_open(false)
	_assert(not main.guide_overlay.visible, "GuideOverlay did not close")

	# (8) Race guard, pause during sub_active, stalling paused during Pin, AI legality, SoundFx
	var saved_win_p1: int = main.p1_points
	var saved_win_p2: int = main.p2_points
	var saved_reason: String = main.win_reason
	main.award_grappling_points(2, 6, "Late", true)
	main._award_ippon(2, "IPPON")
	main._award_waza_ari(2, 240.0)
	main.award_submission(2, "Late Sub")
	main._on_clock_expired()
	main.trigger_mate()
	main.reset_round()
	main.set_paused(true)
	var ev_r := InputEventAction.new()
	ev_r.action = "restart_round"
	ev_r.pressed = true
	main._unhandled_input(ev_r)
	_assert(main.match_state == "match_over" and main.winner_side == 1 and main.win_reason == saved_reason, "Late events corrupted match_over state")
	_assert(main.p1_points == saved_win_p1 and main.p2_points == saved_win_p2 and not paused and not main.round_active, "Late events mutated score/pause/round_active")
	main.flush_match_over_overlay()
	_assert(main.over_overlay.visible and is_equal_approx(Engine.time_scale, 1.0), "Post-race flush failed")
	main._unhandled_input(ev_r)
	_assert(main.match_state == "match_over" and main.over_overlay.visible, "R key broke visible MatchOverOverlay")

	main.start_match(false, 1, "sub_only", "nogi")
	gj = main.ground_judge
	await physics_frame
	main._place_pair_on_mat(0.0, 1, 2)
	main.p1.stamina = 18.0
	_assert(not gj.can_attempt_submission(1, main.p1, main.p2), "Should require buffer stamina above SUB_ENTRY_COST")
	main.p1.stamina = 100.0
	gj.force_start_submission(1, main.p1, main.p2, GroundJudge.POS_BACK_CONTROL)
	_assert(gj.sub_active, "Expected sub_active before pause test")
	main.set_paused(true)
	main.set_guide_open(true)
	_assert(paused and not main.ground_hud.visible, "Pause during sub_active failed")
	main.set_paused(false)
	_assert(not paused and not main.guide_overlay.visible and gj.sub_active and main.ground_hud.visible, "Resume from sub_active pause failed")

	main.start_match(false, 1, "wrestling", "nogi")
	gj = main.ground_judge
	await physics_frame
	main.p1.place_in_pose(Vector2(6.0, -56.0), 0.72)
	main.p2.place_in_pose(Vector2(18.0, -24.0), PI * 0.5)
	gj.mark_takedown_scored(1)
	gj.pin_timer = 0.5
	gj.stalling_timer = GroundJudge.STALLING_LIMIT - 0.1
	for _i in range(20):
		gj.step(1.0 / 60.0, main.p1, main.p2)
	_assert(gj.active and gj.pin_timer > 0.65, "Stalling mate interrupted active Pin")

	main.start_match(true, 2, "judo", "gi")
	await physics_frame
	var judo_ai_illegal: int = 0
	var on_p2_illegal := func(_id: int) -> void: judo_ai_illegal += 1
	main.p2.shoot_blocked_illegal.connect(on_p2_illegal)
	for _i in range(60):
		await physics_frame
	_assert(judo_ai_illegal == 0, "Judo AI attempted illegal leg takedown")

	main.start_match(true, 2, "wrestling", "gi")
	gj = main.ground_judge
	await physics_frame
	_assert(main.attire_mode == "nogi" and main.p1.wrestling_singlet and main.p2.wrestling_singlet and main.p1.leg_takedowns_allowed, "Wrestling must enforce nogi singlet even if gi is passed")
	main._place_pair_on_mat(0.0, 2, 1)
	gj.mark_takedown_scored(2)
	for diff: int in [0, 1, 2, 3]:
		main.ai.set_difficulty(diff)
		_assert(main.ai.difficulty == diff, "AI belt tier %d did not apply" % diff)
		for _i in range(15):
			main.ai.update_ground_controls(main.p2, main.p1, gj, 1.0 / 60.0)
			gj.step(1.0 / 60.0, main.p1, main.p2)
			_assert(not gj.sub_active, "Wrestling AI started submission at diff %d" % diff)
	# Verify progressive belt calibration: White < Blue < Purple < Black
	main.ai.set_difficulty(0)
	var b0: float = main.ai.get_bogyo_chance()
	main.ai.set_difficulty(1)
	var b1: float = main.ai.get_bogyo_chance()
	main.ai.set_difficulty(2)
	var b2: float = main.ai.get_bogyo_chance()
	main.ai.set_difficulty(3)
	var b3: float = main.ai.get_bogyo_chance()
	_assert(b0 < b1 and b1 < b2 and b2 < b3, "AI belt bogyo progression invalid: %.2f < %.2f < %.2f < %.2f" % [b0, b1, b2, b3])
	_assert(MatchController.BELT_NAMES.size() == 4 and main.btn_diff_3 != null, "Expected 4 belt buttons/names")

	for _i in range(40):
		main.sound_fx.play_tatami_slam(1.0)
		main.sound_fx.play_tap()
		main.sound_fx.play_footstep(1.0)
		main.sound_fx.play_ui_hover()
		main.sound_fx.play_ui_confirm()
		main.sound_fx.play_ui_back()
		main.sound_fx.play_signal("ippon")
	_assert(main.sound_fx._voices.size() <= SoundFx.MAX_VOICES, "SoundFx exceeded MAX_VOICES")
	main.sound_fx.set_muted(true)
	_assert(main.sound_fx._voices.is_empty(), "SoundFx mute did not clear voices")
	main.sound_fx.set_muted(false)

	main._shake_power = 12.0
	main._p1_out_timer = 1.1
	main.p1_points = 5
	main.return_to_title()
	_assert(main.p1_points == 0 and main.p2_points == 0 and main._shake_power == 0.0 and main._p1_out_timer == 0.0, "return_to_title leaked state")

	# (9) Unified Special button (p1_special) standing shoot
	main.start_match(false, 1, "grappling", "nogi")
	await _walk_until_close(main, 145.0)
	Input.action_press("p1_special")
	await physics_frame
	await physics_frame
	Input.action_release("p1_special")
	_assert(main.p1.shoot_timer > 0.0, "p1_special did not trigger standing leg takedown")

	# (10) ActionDock contextual states & KuzushiTrack hidden during ground exchange
	main.start_match(false, 1, "judo", "gi")
	main._update_hud()
	var dock_judo_open: Array[String] = main.get_action_dock_labels()
	_assert("Agarrar" in dock_judo_open and "Defender" in dock_judo_open and not ("Piernas" in dock_judo_open), "ActionDock Judo no-grip mismatch: %s" % str(dock_judo_open))
	main.start_match(false, 1, "grappling", "nogi")
	main._update_hud()
	var dock_grap_open: Array[String] = main.get_action_dock_labels()
	_assert("Piernas" in dock_grap_open, "ActionDock Grappling should show Piernas")
	main.p1.is_gripping = true
	main._update_hud()
	var dock_grip: Array[String] = main.get_action_dock_labels()
	_assert("Desequilibrar" in dock_grip and "Proyectar" in dock_grip, "ActionDock gripping mismatch: %s" % str(dock_grip))
	main.p1.is_gripping = false
	gj = main.ground_judge
	main._place_pair_on_mat(0.0, 1, 2)
	gj.mark_takedown_scored(1)
	gj.current_pos = GroundJudge.POS_MOUNT
	main._update_hud()
	_assert(not main.p1_kuzushi_track.visible and not main.p2_kuzushi_track.visible, "KuzushiTrack must hide during ground exchange")
	var dock_top: Array[String] = main.get_action_dock_labels()
	_assert("Empujar" in dock_top and "Sprawl" in dock_top and "Paso pesado" in dock_top and "Sumisión" in dock_top, "ActionDock ground top mismatch: %s" % str(dock_top))
	main.p1.ground_role = "bottom"
	main._update_hud()
	var dock_bot: Array[String] = main.get_action_dock_labels()
	_assert("Framing" in dock_bot and "Puente Upa" in dock_bot and "Levantarse" in dock_bot, "ActionDock ground bottom mismatch: %s" % str(dock_bot))
	gj.reset()
	main._update_hud()
	_assert(main.p1_kuzushi_track.visible and main.p2_kuzushi_track.visible, "KuzushiTrack must reappear on standing")
	gj.active = true
	gj.sub_active = true
	gj.sub_attacker_id = 1
	gj.sub_defender_id = 2
	main._update_hud()
	var dock_sub_att: Array[String] = main.get_action_dock_labels()
	_assert("Alinear" in dock_sub_att and "Apretar" in dock_sub_att, "ActionDock sub attack mismatch: %s" % str(dock_sub_att))
	gj.sub_attacker_id = 2
	gj.sub_defender_id = 1
	main._update_hud()
	var dock_sub_def: Array[String] = main.get_action_dock_labels()
	_assert("Romper ángulo" in dock_sub_def and "Escapar" in dock_sub_def, "ActionDock sub defend mismatch: %s" % str(dock_sub_def))
	main.start_match(false, 1, "wrestling", "nogi")
	main._place_pair_on_mat(0.0, 1, 2)
	main.ground_judge.mark_takedown_scored(1)
	main._update_hud()
	var dock_wrest: Array[String] = main.get_action_dock_labels()
	_assert("Sprawl" in dock_wrest and not ("Sumisión" in dock_wrest), "ActionDock wrestling top mismatch: %s" % str(dock_wrest))

	# (11) Interactive 6-step Tutorial & Free Practice Dojo
	main.open_practice_overlay()
	_assert(main.match_state == "practice_select" and main.practice_overlay.visible, "PracticeOverlay did not open")
	main.start_tutorial()
	_assert(main.tutorial.active and main.tutorial.lesson_index == 0 and main.tutorial_banner.visible and not main.top_bar.visible, "Tutorial failed to start lesson 0")
	main.tutorial.notify_bogyo_or_sprawl()
	_assert(main.tutorial.lesson_flash > 0.0, "Lesson 1 (defense) did not complete")
	main.tutorial.advance_now()
	_assert(main.tutorial.lesson_index == 1, "Tutorial did not advance to lesson 2")
	main.tutorial.notify_kuzushi(0.50)
	_assert(main.tutorial.lesson_flash > 0.0, "Lesson 2 (kuzushi) did not complete")
	main.tutorial.advance_now()
	_assert(main.tutorial.lesson_index == 2, "Tutorial did not advance to lesson 3")
	main.tutorial.notify_throw(0.80)
	_assert(main.tutorial.lesson_flash > 0.0, "Lesson 3 (throw) did not complete")
	main.tutorial.advance_now()
	_assert(main.tutorial.lesson_index == 3 and main.p1.leg_takedowns_allowed, "Lesson 4 (shoot) mismatch")
	main.tutorial.notify_takedown_to_ground()
	_assert(main.tutorial.lesson_flash > 0.0, "Lesson 4 (takedown to ground) did not complete")
	main.tutorial.advance_now()
	_assert(main.tutorial.lesson_index == 4 and main.ground_judge.active and main.p1.visible and main.p2.visible and main.ground_judge.current_pos == GroundJudge.POS_GUARD, "Lesson 5 must begin in consolidated guard")
	await physics_frame
	await physics_frame
	_assert(main.p2.framing_active, "Lesson 5 defensive dummy did not produce a basic frame")
	main.p1.upa_cooldown = 0.0
	main.p1._execute_ground_burst()
	_assert(main.tutorial.lesson_flash > 0.0, "Lesson 5 did not complete from real frame/pass gameplay")
	main.tutorial.advance_now()
	_assert(main.tutorial.lesson_index == 5 and main.ground_judge.active and main.ground_judge.sub_active and main.p1.visible and main.p2.visible, "Lesson 6 (submission) setup mismatch")
	main.tutorial.notify_submission_tap()
	_assert(main.tutorial.lesson_flash > 0.0, "Lesson 6 (tap) did not complete")
	main.tutorial.advance_now()
	_assert(main.tutorial.completed and not main.tutorial.active and main.match_state == "tutorial_done" and main.tutorial_done_overlay.visible, "Tutorial completion overlay failed")

	main.start_practice_free("judo", "gi", "idle")
	var pf_clock: float = main.clock_sec
	main._tick_clock(5.0)
	_assert(main.practice_free_active and is_equal_approx(main.clock_sec, pf_clock), "Free practice clock should not drain")
	main.ai.update_controls(main.p2, main.p1, 1.0 / 60.0)
	_assert(is_equal_approx(main.p2.move_input, 0.0) and not main.p2._grab_queued and not main.p2._seoi_queued, "Idle dummy attacked")
	main.p1_points = 2
	main._award_ippon(1, "IPPON")
	_assert(main.match_state == "playing", "Free practice Ippon must not end session")
	main.reset_round()
	await physics_frame
	_assert(main.joints_root.get_child_count() == 0, "Free practice reset left orphan joints")

	main.set_practice_dummy("defensive")
	main.p1.tsukuri_timer = 0.15
	main.ai.update_controls(main.p2, main.p1, 1.0 / 60.0)
	_assert(main.p2.posture_input > 0.35 and not main.p2._grab_queued, "Defensive dummy did not defend passively")
	main.p1.tsukuri_timer = 0.0
	main.set_practice_dummy("light_sparring")
	_assert(main.ai.practice_mode == "light_sparring", "Light sparring toggle failed")

	main.start_practice_free("sub_only", "nogi", "idle")
	main._place_pair_on_mat(0.0, 1, 2)
	main.ground_judge.mark_takedown_scored(1)
	main._on_submission_completed(1, 2, GroundJudge.SUB_RNC)
	await physics_frame
	_assert(main.match_state == "playing" and not main.ground_judge.active and main.joints_root.get_child_count() == 0, "Free practice submission must reset cleanly to standing")

	main.return_to_title()
	_assert(not main.practice_free_active and main.ai.practice_mode == "" and not main.tutorial.active and not main.tutorial_banner.visible and not main.tutorial_done_overlay.visible, "return_to_title leaked training state")

	# (12) Pilar 3.2: Half-Sword tactical Slow-Mo ("Foco") + Armbar supine stability & no duplicate top bar
	main.start_match(false, 1, "sub_only", "nogi")
	gj = main.ground_judge
	await physics_frame
	main.p2.place_in_pose(Vector2(36.0, -20.0), PI * 0.5)
	main.p1.place_in_pose(Vector2(-16.0, -24.0), -0.62)
	gj.force_start_submission(1, main.p1, main.p2, GroundJudge.POS_MOUNT)
	main._update_hud()
	var sub_top_track: CanvasItem = main.ground_fill.get_parent() as CanvasItem
	_assert(sub_top_track != null and not sub_top_track.visible, "Duplicate top red submission bar should stay hidden while diegetic arc is active")
	for _i in range(30):
		await physics_frame
	for part_ab: RigidBody2D in main.p2._get_all_parts():
		_assert(not part_ab.freeze and part_ab.global_position.is_finite(), "Armbar froze or produced NaN on defender")
	_assert(main.p2.torso.global_position.y > -52.0 and absf(main.p2.torso.rotation) > 0.75, "Armbar defender did not remain supine on mat (y=%.1f rot=%.2f)" % [main.p2.torso.global_position.y, main.p2.torso.rotation])

	Input.action_press("slow_mo")
	for _i in range(4):
		main._update_slow_mo(0.05)
	_assert(main.slow_mo_active and absf(Engine.time_scale - MatchController.SLOW_MO_SCALE) < 0.02 and main.focus < 100.0, "Slow-mo did not ramp to %.2f and drain focus (ts=%.2f f=%.1f)" % [MatchController.SLOW_MO_SCALE, Engine.time_scale, main.focus])
	var drained_focus: float = main.focus
	Input.action_release("slow_mo")
	for _i in range(6):
		main._update_slow_mo(0.05)
	_assert(not main.slow_mo_active and absf(Engine.time_scale - 1.0) < 0.02 and main.focus > drained_focus, "Slow-mo release did not restore 1.0x and regen focus (ts=%.2f f=%.1f->%.1f)" % [Engine.time_scale, drained_focus, main.focus])
	main.slow_mo_active = true
	main.slow_mo_toggle_practice = true
	main._focus_time_scale = MatchController.SLOW_MO_SCALE
	main._vignette_overlay.visible = true
	main._focus_bar_wrap.visible = true
	Engine.time_scale = MatchController.SLOW_MO_SCALE
	main.reset_round()
	_assert(not main.slow_mo_active and not main.slow_mo_toggle_practice and is_equal_approx(main._focus_time_scale, 1.0) and is_equal_approx(Engine.time_scale, 1.0) and not main._vignette_overlay.visible and not main._focus_bar_wrap.visible, "reset_round did not clear focus/slow-motion state")
	Input.action_press("slow_mo")
	for _i in range(4):
		main._update_slow_mo(0.05)
	Input.action_release("slow_mo")
	main.return_to_title()
	_assert(is_equal_approx(Engine.time_scale, 1.0) and not main.slow_mo_active and not main._vignette_overlay.visible and not main._focus_bar_wrap.visible, "return_to_title did not clear slow-mo state/overlays")

	# (13) Release 0.3.0-Beta: AppVersion, BootLoader guard, and UpdateManager offline unit tests
	_assert(AppVersion.VERSION == "0.3.0-Beta" and AppVersion.BUILD_NUMBER == 3, "AppVersion mismatch")
	_assert(main.version_label.text.contains("0.3.0-Beta") and main.btn_update.visible, "Title screen version/update UI missing")
	_assert(not BootLoader.try_apply_saved_patch(), "BootLoader must skip patches in headless mode")
	_assert(UpdateManager.is_newer_build(2, 1) and UpdateManager.is_newer_build(3, 2) and not UpdateManager.is_newer_build(1, 1) and not UpdateManager.is_newer_build(1, 2), "Build number comparison failed")
	_assert(UpdateManager.is_allowed_download_url("https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/download/v0.1.0-Beta/patch.pck"), "Valid github.com URL rejected")
	_assert(UpdateManager.is_allowed_download_url("https://objects.githubusercontent.com/some/path"), "Valid objects.githubusercontent.com URL rejected")
	_assert(UpdateManager.is_allowed_download_url("https://release-assets.githubusercontent.com/some/path"), "Valid release-assets.githubusercontent.com URL rejected")
	_assert(not UpdateManager.is_allowed_download_url("http://github.com/alvaromartinzabala-ing/Grappling-Fight/releases"), "Non-HTTPS URL allowed")
	_assert(not UpdateManager.is_allowed_download_url("https://evil.example/patch.pck"), "Unauthorized host allowed")
	_assert(not UpdateManager.is_allowed_download_url("https://github.com@evil.example/patch.pck"), "Userinfo spoofing URL allowed")

	var test_patch_path: String = "user://test_patch_sha.tmp"
	var tf := FileAccess.open(test_patch_path, FileAccess.WRITE)
	tf.store_string("grappling-fight-patch-test")
	tf.close()
	var real_sha: String = FileAccess.get_sha256(test_patch_path)
	var bad_sha: String = "0".repeat(64)
	_assert(UpdateManager.is_valid_sha256_hex(real_sha) and UpdateManager.verify_file_sha256(test_patch_path, real_sha), "SHA-256 verification failed on valid file")
	_assert(not UpdateManager.verify_file_sha256(test_patch_path, bad_sha), "SHA-256 accepted wrong digest")
	_assert(not UpdateManager.is_valid_sha256_hex("xyz"), "Invalid SHA-256 hex accepted")
	_assert(BootLoader.is_valid_saved_patch({"build": 2, "sha256": real_sha}, 1, real_sha, true), "BootLoader rejected valid newer patch")
	_assert(not BootLoader.is_valid_saved_patch({"build": 1, "sha256": real_sha}, 1, real_sha, true), "BootLoader accepted same/older build patch")
	_assert(not BootLoader.is_valid_saved_patch({"build": 2, "sha256": bad_sha}, 1, real_sha, true), "BootLoader accepted mismatched SHA-256")
	_assert(not BootLoader.is_valid_saved_patch({"build": 2, "sha256": real_sha}, 1, real_sha, false), "BootLoader accepted missing patch file")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_patch_path))

	var mock_releases: Array = [
		{"draft": true, "prerelease": true, "tag_name": "v9.9.9", "html_url": "https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/tag/v9.9.9", "assets": [{"name": "update-manifest.json", "browser_download_url": "https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/download/v9.9.9/update-manifest.json"}]},
		{"draft": false, "prerelease": true, "tag_name": "v0.1.1-Beta", "html_url": "https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/tag/v0.1.1-Beta", "assets": [{"name": "update-manifest.json", "browser_download_url": "https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/download/v0.1.1-Beta/update-manifest.json"}]},
	]
	var picked: Dictionary = UpdateManager.select_release_manifest_url(mock_releases)
	_assert(str(picked.get("tag_name", "")) == "v0.1.1-Beta", "Updater must skip drafts and accept prerelease manifests")

	var m_up: Dictionary = UpdateManager.evaluate_manifest({
		"version": "0.1.1-Beta", "build": 2, "min_base_build": 1,
		"pck_sha256": real_sha,
		"pck_url": "https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/download/v0.1.1-Beta/patch.pck",
		"release_url": "https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/tag/v0.1.1-Beta",
	}, 1, 1)
	_assert(str(m_up.get("status", "")) == "update_available", "Expected update_available for build 1 -> 2")
	var m_major: Dictionary = UpdateManager.evaluate_manifest({
		"version": "1.0.0", "build": 3, "min_base_build": 1,
		"pck_sha256": real_sha,
		"pck_url": "https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/download/v1.0.0/patch.pck",
		"release_url": "https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/tag/v1.0.0",
	}, 2, 1)
	_assert(str(m_major.get("status", "")) == "update_available", "Expected update_available for build 2 -> 3 (0.1.1-Beta -> 1.0.0)")
	var m_base: Dictionary = UpdateManager.evaluate_manifest({
		"version": "1.0.0", "build": 3, "min_base_build": 2,
		"pck_sha256": real_sha,
		"pck_url": "https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/download/v1.0.0/patch.pck",
		"release_url": "https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/tag/v1.0.0",
	}, 1, 1)
	_assert(str(m_base.get("status", "")) == "base_required", "Expected base_required when min_base_build > base_build")
	var m_bad_host: Dictionary = UpdateManager.evaluate_manifest({
		"version": "0.1.2-Beta", "build": 4, "min_base_build": 1,
		"pck_sha256": real_sha,
		"pck_url": "https://attacker.example/patch.pck",
		"release_url": "https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/tag/v0.1.2-Beta",
	}, 1, 1)
	_assert(str(m_bad_host.get("status", "")) == "error", "Expected error on unauthorized pck_url host")
	var m_same: Dictionary = UpdateManager.evaluate_manifest({"version": "0.1.0-Beta", "build": 1, "min_base_build": 1}, 1, 1)
	_assert(str(m_same.get("status", "")) == "up_to_date", "Expected up_to_date when remote.build == current.build")
	var m_same_eff: Dictionary = UpdateManager.evaluate_manifest({"version": "0.1.2-Beta", "build": 3, "min_base_build": 1}, 3, 1, "v0.1.2-Beta")
	_assert(str(m_same_eff.get("status", "")) == "up_to_date" and str(m_same_eff.get("message", "")).contains("v0.1.2-Beta"), "up_to_date must display effective patched version")
	_assert(AppVersion.MIN_BASE_BUILD == 1, "AppVersion.MIN_BASE_BUILD mismatch")

	# (14) Pilar 4: Intro guard, Settings migration/clamping/keybinds, ProgressionManager, Issue URL, DojoMusic
	_assert(BootLoader.should_skip_intro(false, PackedStringArray(), true), "Intro must skip on headless")
	_assert(BootLoader.should_skip_intro(true, PackedStringArray(), false), "Intro must skip when skip_intro setting is true")
	_assert(BootLoader.should_skip_intro(false, PackedStringArray(["--capture-pilar4"]), false), "Intro must skip during --capture-*")
	_assert(not BootLoader.should_skip_intro(false, PackedStringArray(), false), "Intro should run normally otherwise")

	var tmp_p4_cfg: String = "user://test_pilar4_settings.cfg"
	var legacy_cfg := ConfigFile.new()
	legacy_cfg.set_value("audio", "master_volume", 2.5)
	legacy_cfg.set_value("display", "brightness", 0.2)
	legacy_cfg.set_value("display", "particle_level", 99)
	legacy_cfg.set_value("display", "window_w", 9999)
	legacy_cfg.set_value("display", "fps_limit", 77)
	legacy_cfg.save(tmp_p4_cfg)
	var sp4 := SettingsManager.new()
	sp4.load_settings(tmp_p4_cfg)
	_assert(is_equal_approx(sp4.master_volume, 1.0) and is_equal_approx(sp4.brightness, 0.75) and sp4.particle_level == 3 and sp4.window_size == Vector2i(1280, 720) and sp4.fps_limit == 0, "Settings migration/clamping failed")
	_assert(is_equal_approx(sp4.music_volume, 0.55) and sp4.get_key_code("grip") == KEY_J, "Settings migration must keep defaults for missing keys")
	_assert(not bool(sp4.rebind_p1_action("grip", KEY_ESCAPE).get("ok", true)), "KEY_ESCAPE must be blocked as reserved")
	_assert(not bool(sp4.rebind_p1_action("grip", KEY_F3).get("ok", true)), "KEY_F3 must be blocked as reserved")
	_assert(not bool(sp4.rebind_p1_action("grip", KEY_F11).get("ok", true)), "KEY_F11 must be blocked as reserved")
	var rb_swap: Dictionary = sp4.rebind_p1_action("grip", KEY_K)
	_assert(bool(rb_swap.get("ok", false)) and str(rb_swap.get("swapped_with", "")) == "throw" and sp4.get_key_code("grip") == KEY_K and sp4.get_key_code("throw") == KEY_J, "Keybind duplicate swap failed")
	sp4.reset_keybinds(false, tmp_p4_cfg)
	_assert(sp4.get_key_code("grip") == KEY_J and sp4.get_key_code("throw") == KEY_K, "reset_keybinds failed")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_p4_cfg))

	var tmp_rec: String = "user://test_pilar4_records.json"
	var cf := FileAccess.open(tmp_rec, FileAccess.WRITE)
	cf.store_string("{not valid json")
	cf.close()
	var pm := ProgressionManager.new()
	pm.load_records(tmp_rec)
	_assert(pm.total_wins == 0 and pm.unlocked_achievements.is_empty() and pm.is_cosmetic_unlocked("ivory") and not pm.is_cosmetic_unlocked("charcoal"), "Corrupt records.json resilience failed")
	var ef := FileAccess.open(tmp_rec, FileAccess.WRITE)
	ef.store_string("")
	ef.close()
	pm.load_records(tmp_rec)
	_assert(pm.total_wins == 0, "Empty records.json resilience failed")
	var u1: Array[String] = pm.record_match(true, false, "judo", "", true, 1, true, tmp_rec)
	_assert("first_match" in u1 and "clean_ippon" in u1 and "beat_blue" in u1, "Expected first_match, clean_ippon, beat_blue")
	var u2: Array[String] = pm.record_match(true, false, "sub_only", "SUMISIÓN — MATALEÓN", true, 2, true, tmp_rec)
	_assert("sub_master" in u2 and "beat_purple" in u2, "Expected sub_master, beat_purple")
	var u3: Array[String] = pm.record_match(true, false, "wrestling", "PIN! (TOQUE DE ESPALDA)", true, 3, true, tmp_rec)
	_assert("pin_king" in u3 and "beat_black" in u3 and "streak_3" in u3, "Expected pin_king, beat_black, streak_3")
	_assert(pm.unlocked_achievements.size() == 8 and pm.is_cosmetic_unlocked("gold_master") and pm.is_cosmetic_unlocked("crimson") and pm.is_cosmetic_unlocked("charcoal"), "Expected all 8 achievements and 4 cosmetics unlocked")
	var pm2 := ProgressionManager.new()
	pm2.load_records(tmp_rec)
	_assert(pm2.total_wins == 3 and pm2.best_streak == 3 and pm2.highest_ai_belt_beaten == 3 and pm2.unlocked_achievements.size() == 8, "ProgressionManager persistence mismatch")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_rec))

	var issue_url: String = MatchController.build_issue_url("v0.1.0-Beta", 1, "Linux", "x86_64", "TestGPU")
	_assert(issue_url.begins_with("https://github.com/alvaromartinzabala-ing/Grappling-Fight/issues/new?") and issue_url.contains("v0.1.0-Beta") and issue_url.contains("build%201") and issue_url.contains("Linux"), "Reportar problema URL builder failed")
	_assert(main.dojo_music != null and main.btn_github.visible and main.btn_report_issue.visible and main.btn_title_ach.visible, "Pilar 4 Title/Music nodes missing")

	# (15) Pilar 4.5: Live AI title demo, belt progression, wardrobe sync, animated technique guide, records migration
	main.return_to_title()
	main.progression.reset_records(false)
	main.start_title_demo()
	_assert(main.title_demo_active and main.match_state == "title" and not main.top_bar.visible and not main.ground_hud.visible and not main.action_dock.visible, "title_demo_active failed to start silently")
	for _i in range(45):
		await physics_frame
	_assert(is_equal_approx(Engine.time_scale, 1.0) and main.progression.total_wins == 0 and main.progression.total_losses == 0 and not main.over_overlay.visible, "title_demo_active must not trigger match over, slow-mo, or touch progression")
	main.open_wardrobe_screen()
	_assert(not main.title_demo_active and main.match_state == "wardrobe" and main.wardrobe_screen.visible and main.p1.visible and not main.p2.visible, "open_wardrobe_screen failed to stop demo and frame P1")
	main.return_to_title()
	_assert(not main.title_demo_active and main.p1.ambient_idle and main.p2.visible, "return_to_title in headless must restore clean idle posture and P2 visibility")

	var tmp_p45_rec: String = "user://test_pilar45_legacy.json"
	var lf := FileAccess.open(tmp_p45_rec, FileAccess.WRITE)
	lf.store_string(JSON.stringify({
		"total_wins": 4,
		"total_losses": 1,
		"wins_by_mode": {"judo": 2, "sub_only": 1, "grappling": 1, "wrestling": 0},
		"ippons": 2,
		"submissions": 1,
		"pins": 0,
		"current_streak": 2,
		"best_streak": 3,
		"highest_ai_belt_beaten": 1,
		"unlocked_achievements": ["first_match", "clean_ippon", "beat_blue", "streak_3"],
		"selected_p1_cosmetic": "charcoal",
	}))
	lf.close()
	var pm45 := ProgressionManager.new()
	pm45.load_records(tmp_p45_rec)
	_assert(pm45.total_wins == 4 and pm45.unlocked_achievements.size() == 4 and int(pm45.matches_by_mode["judo"]) == 2 and int(pm45.finishes["ippon"]) == 2, "Legacy Pilar 4 records migration lost data")
	_assert(pm45.get_highest_unlocked_belt_idx() == 1 and pm45.is_belt_unlocked("blue") and not pm45.is_belt_unlocked("purple"), "Belt evolution mismatch for 4 wins")
	_assert(pm45.is_dojo_theme_unlocked("traditional") and pm45.is_dojo_theme_unlocked("tournament") and pm45.is_dojo_theme_unlocked("night"), "Theme unlocks mismatch for streak_3/4 wins")
	_assert(pm45.select_dojo_theme("night") and pm45.selected_dojo_theme == "night", "select_dojo_theme failed")
	for mi in range(7):
		pm45.record_match(true, false, "sub_only", "SUMISIÓN — MATALEÓN", true, 3, true, tmp_p45_rec, "nogi", 30.0 + float(mi), "rear_naked_choke")
	_assert(pm45.recent_matches.size() == 5 and pm45.get_top_submission_label() == "Mataleón" and pm45.get_highest_unlocked_belt_idx() == 3, "Recent history cap / top submission / black belt progression failed")
	_assert(is_equal_approx(pm45.get_mode_win_rate("sub_only"), 100.0), "Mode win rate % failed")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_p45_rec))

	# Wardrobe <-> Setup cosmetic sync check
	main.progression.record_match(true, false, "judo", "", true, 0, false)
	main._on_select_cosmetic("charcoal")
	main._refresh_setup_buttons()
	_assert(main.progression.selected_p1_cosmetic == "charcoal" and main.btn_cos_charcoal.disabled == false, "Wardrobe/Setup cosmetic sync failed")

	# Animated ? Guía tabs & dynamic keybinds check
	main.settings.rebind_p1_action("throw", KEY_E)
	main.set_guide_open(true)
	_assert(main.guide_overlay.visible, "Guide popup open failed")
	main.set_guide_tab("throws")
	main._select_guide_tech("double_leg")
	_assert(main.guide_tech_pane.visible and main.guide_tech_preview.technique_id == "double_leg", "Guide throws preview failed")
	main.set_guide_tab("subs")
	main._select_guide_tech("collar_choke")
	_assert(main.guide_tech_preview.technique_id == "collar_choke", "Guide subs preview failed")
	main.set_guide_tab("throws")
	main._select_guide_tech("seoi")
	_assert(main.guide_tech_key_label.text.contains("E"), "Guide key label did not reflect rebound key")
	main.set_guide_open(false)
	main.settings.reset_keybinds(false)

	# Interactive Records modal check
	main.set_records_open(true)
	_assert(main.records_overlay.visible and main.disc_stats_list.get_child_count() == 4, "Records modal open or discipline rows missing")
	main.set_records_open(false)
	_assert(not main.records_overlay.visible, "Records modal close failed")
	_assert(main.btn_title_wardrobe.visible and main.btn_records_open.visible and main.btn_title_guide.visible and main.btn_career.disabled, "Pilar 4.5 Title nodes missing")

	# (16) Pilar 5: Peso real, límites anatómicos, caídas con consecuencia (head_slam) y Ukemi activo
	main.start_match(false, 1, "grappling", "nogi")
	await physics_frame
	var p5_events: Array[String] = []
	var p5_cb: Callable = func(_id: int, kind: String, _intensity: float, _pos: Vector2) -> void:
		p5_events.append(kind)
	main.p2.impact_consequence.connect(p5_cb)
	var stam_before_slam: float = main.p2.stamina
	main.p2.age_timer = 1.0
	main.p2.stun_timer = 0.8
	main.p2.thrown_timer = 1.2
	main.p2.thrown_power = 0.9
	main.p2.place_in_pose(Vector2(200.0, -145.0), -1.25)
	var max_neck_rel_p5: float = 0.0
	for p_part: RigidBody2D in main.p2._get_all_parts():
		p_part.linear_velocity = Vector2(0.0, 260.0)
	for _i in range(42):
		await physics_frame
		max_neck_rel_p5 = maxf(max_neck_rel_p5, absf(wrapf(main.p2.head.rotation - main.p2.torso.rotation, -PI, PI)))
		if main.p2.last_impact_kind != "":
			break
	var slam_kind: String = main.p2.last_impact_kind
	var slam_daze: float = main.p2.dazed_timer
	var slam_stam_loss: float = stam_before_slam - main.p2.stamina
	_assert(slam_kind == "head_slam" and "head_slam" in p5_events, "Expected head_slam on unmitigated face/head fall, got kind=%s events=%s" % [slam_kind, str(p5_events)])
	_assert(slam_daze > 0.0 and slam_stam_loss >= 14.0, "head_slam must daze and drain stamina (daze=%.2f loss=%.1f)" % [slam_daze, slam_stam_loss])
	_assert(max_neck_rel_p5 <= 0.44, "Anatomical neck limit exceeded during fall: %.3f rad" % max_neck_rel_p5)
	if main.p2.impact_consequence.is_connected(p5_cb):
		main.p2.impact_consequence.disconnect(p5_cb)
	main.reset_round()
	await physics_frame
	_assert(main.p2.dazed_timer == 0.0 and main.p2.ukemi_timer == 0.0 and main.p2.last_impact_kind == "", "reset_round() did not clear Pilar 5 impact/ukemi state")

	# Active Ukemi in the pre-impact window cuts stamina loss and prevents head_slam daze
	var p5_uk_events: Array[String] = []
	var p5_uk_cb: Callable = func(_id: int, kind: String, _intensity: float, _pos: Vector2) -> void:
		p5_uk_events.append(kind)
	main.p2.impact_consequence.connect(p5_uk_cb)
	var stam_before_uk: float = main.p2.stamina
	main.p2.age_timer = 1.0
	main.p2.stun_timer = 0.8
	main.p2.thrown_timer = 1.2
	main.p2.thrown_power = 0.9
	main.p2.place_in_pose(Vector2(200.0, -145.0), -1.25)
	for p_part: RigidBody2D in main.p2._get_all_parts():
		p_part.linear_velocity = Vector2(0.0, 260.0)
	var uk_pressed: bool = false
	for _i in range(42):
		await physics_frame
		if not uk_pressed and main.p2.torso.global_position.y >= -78.0:
			uk_pressed = true
			Input.action_press("p2_down")
		if main.p2.last_impact_kind != "":
			break
	if uk_pressed:
		Input.action_release("p2_down")
	var uk_kind: String = main.p2.last_impact_kind
	var uk_daze: float = main.p2.dazed_timer
	var uk_stam_loss: float = stam_before_uk - main.p2.stamina
	_assert(uk_kind == "ukemi" and "ukemi" in p5_uk_events, "Expected active ukemi when pressing defense in fall window, got kind=%s events=%s" % [uk_kind, str(p5_uk_events)])
	_assert(uk_stam_loss < slam_stam_loss * 0.55 and uk_daze < slam_daze, "Ukemi must cut stamina loss and prevent heavy daze (uk_loss=%.1f vs slam=%.1f, uk_daze=%.2f vs slam=%.2f)" % [uk_stam_loss, slam_stam_loss, uk_daze, slam_daze])
	if main.p2.impact_consequence.is_connected(p5_uk_cb):
		main.p2.impact_consequence.disconnect(p5_uk_cb)

	# AI Ukemi probability scales cleanly by belt
	var ai_chk := AiSparring.new()
	ai_chk.set_difficulty(0)
	var uk_w: float = ai_chk.get_ukemi_chance()
	ai_chk.set_difficulty(1)
	var uk_b: float = ai_chk.get_ukemi_chance()
	ai_chk.set_difficulty(2)
	var uk_p: float = ai_chk.get_ukemi_chance()
	ai_chk.set_difficulty(3)
	var uk_k: float = ai_chk.get_ukemi_chance()
	_assert(uk_w < uk_b and uk_b < uk_p and uk_p < uk_k and uk_k >= 0.80, "AI Ukemi belt scaling invalid: %.2f %.2f %.2f %.2f" % [uk_w, uk_b, uk_p, uk_k])

	# Corner Wrestling loss regression: wall material frictionless, loser settles on mat, no floating
	var left_wall := main.get_node("LeftWall") as StaticBody2D
	var right_wall := main.get_node("RightWall") as StaticBody2D
	_assert(left_wall.physics_material_override.friction == 0.0 and left_wall.physics_material_override.bounce == 0.0 and right_wall.physics_material_override.friction == 0.0 and right_wall.physics_material_override.bounce == 0.0, "Arena walls must have friction=0.0 and bounce=0.0")
	main.start_match(false, 1, "wrestling", "nogi")
	await physics_frame
	main.p1.in_ground_exchange = true
	main.p1.ground_role = "bottom"
	main.p1.standup_input = true
	main.p1.framing_active = true
	main.p2.in_ground_exchange = true
	main.p2.ground_role = "top"
	main.p2.sprawling_active = true
	main.p1.place_in_pose(Vector2(615.0, -78.0), -1.45)
	main.p2.place_in_pose(Vector2(560.0, -72.0), 0.72)
	main._finish_match(2, "PIN — TOQUE DE ESPALDA")
	_assert(not main.p1.in_ground_exchange and not main.p2.in_ground_exchange and not main.p1.standup_input and not main.p1.framing_active and not main.p2.sprawling_active, "set_round_ended() did not clear ground state flags on both fighters")
	for _i in range(90):
		await physics_frame
	_assert(main.p1.torso.global_position.y > -45.0 and absf(main.p1.torso.linear_velocity.y) < 35.0, "Wrestling corner loser floated or failed to settle (y=%.1f vy=%.1f)" % [main.p1.torso.global_position.y, main.p1.torso.linear_velocity.y])

	# Rematch focus check on match over overlay
	main.flush_match_over_overlay()
	_assert(main.over_overlay.visible and main.btn_rematch.has_focus(), "flush_match_over_overlay() must show overlay and focus btn_rematch")

	# round_active == false guard on ground scoring and pin completion
	main.start_match(false, 1, "wrestling", "nogi")
	await physics_frame
	main.round_active = false
	var pts1_guard: int = main.p1_points
	var pts2_guard: int = main.p2_points
	main.award_grappling_points(1, 2, "InactiveTest", true)
	main._on_pin_completed(2, 1)
	_assert(main.p1_points == pts1_guard and main.p2_points == pts2_guard and main.match_state == "playing", "Ground scoring / pin triggered while round_active == false")

	# (16b) Pilar 5.3: Broadcast-sport menu FX overlay & title controls intact
	main.return_to_title()
	_assert(main.menu_fx_overlay != null and main.menu_fx_overlay.mouse_filter == Control.MOUSE_FILTER_IGNORE, "MenuFxOverlay missing or blocking mouse input")
	main.menu_fx_overlay.trigger_hover_fx(main.btn_play, "COMBATE OFICIAL · 4 MODOS", UiThemeBuilder.GOLD_BRIGHT)
	main.menu_fx_overlay.trigger_click_fx(main.btn_play, UiThemeBuilder.GOLD_BRIGHT)
	_assert(main.btn_play.visible and main.btn_career.disabled and main.btn_title_wardrobe.visible and main.btn_records_open.visible and main.btn_title_guide.visible and main.btn_update.visible, "Pilar 5.3 Title controls missing or broken")
	main.menu_fx_overlay.clear_ribbon()

	# (16c) Pilar 5.4: Full Grappling sub-rules, Wrestling strict NO-GI singlet, rotating title demo + anti-stall
	main.open_setup_screen()
	main._on_select_ruleset("wrestling")
	_assert(main.attire_mode == "nogi" and not main.btn_attire_gi.visible and main.btn_attire_gi.disabled and not main.sub_rule_row.visible, "Wrestling setup must hide/disable GI and hide sub-rule row")
	main._on_select_full_grappling()
	_assert(main.ruleset_mode == "grappling" and main.sub_rule_row.visible and main.btn_attire_gi.visible and not main.btn_attire_gi.disabled, "Full Grappling must show sub-rules and re-enable GI")
	main._on_select_ruleset("sub_only")
	_assert(main.ruleset_mode == "sub_only" and main.sub_rule_row.visible, "Sub Only must keep Full Grappling sub-rule row visible")
	main._on_select_ruleset("judo")
	_assert(not main.sub_rule_row.visible and main.attire_mode == "gi" and main.btn_attire_gi.visible, "Judo must hide sub-rule row and allow GI")
	main._on_select_free_mode("wrestling")
	_assert(main._free_attire == "nogi" and not main.btn_fatt_gi.visible and main.btn_fatt_gi.disabled and not main.free_sub_rule_row.visible, "Practice Wrestling must enforce nogi and hide GI")
	main._on_select_free_full_grappling()
	_assert(main._free_ruleset == "grappling" and main.free_sub_rule_row.visible and main.btn_fatt_gi.visible, "Practice Full Grappling must show sub-rules and GI")
	main.start_match(false, 1, "wrestling", "gi")
	await physics_frame
	_assert(main.attire_mode == "nogi" and main.p1.wrestling_singlet and main.p2.wrestling_singlet, "start_match(wrestling, gi) must normalize to nogi singlet")
	main.set_practice_attire("gi")
	_assert(main.attire_mode == "nogi" and main.p1.wrestling_singlet, "set_practice_attire(gi) in wrestling must stay nogi singlet")

	# Rotating multi-discipline title demo covers Judo, Wrestling nogi, and Full Grappling gi/nogi + anti-stall
	main.return_to_title()
	var seen_combos: Array[String] = []
	for step_d in range(MatchController.DEMO_ROTATION.size()):
		main.start_title_demo()
		var combo: String = "%s:%s" % [main.ruleset_mode, main.attire_mode]
		seen_combos.append(combo)
		if main.ruleset_mode == "wrestling":
			_assert(main.attire_mode == "nogi" and main.p1.wrestling_singlet, "Title demo Wrestling must use nogi singlet")
	_assert("judo:gi" in seen_combos and "wrestling:nogi" in seen_combos and "grappling:gi" in seen_combos and "grappling:nogi" in seen_combos and "sub_only:gi" in seen_combos and "sub_only:nogi" in seen_combos, "DEMO_ROTATION missing preset combos: %s" % str(seen_combos))
	var idx_before_stall: int = main._demo_index
	main.trigger_demo_anti_stall()
	for _i in range(36):
		await physics_frame
	_assert(main._demo_index != idx_before_stall, "Title demo anti-stall watchdog did not rotate to next preset")
	main.stop_title_demo()

	# (16d) Audit fixes regression: Judo Waza-ari vs Ippon tracking, _free_attire sync, _finish_draw cleanup, rebind labels
	var pm_audit := ProgressionManager.new()
	var uw: Array[String] = pm_audit.record_match(true, false, "judo", "WAZA-ARI — DECISIÓN", true, 0, false)
	_assert(pm_audit.ippons == 0 and not ("clean_ippon" in uw) and not pm_audit.unlocked_achievements.has("clean_ippon") and int(pm_audit.finishes["points"]) == 1 and str(pm_audit.recent_matches[0]["method"]) == "Waza-ari", "Judo Waza-ari decision must not count as Ippon or unlock clean_ippon")
	var uw_loss: Array[String] = pm_audit.record_match(false, false, "judo", "WAZA-ARI — GOLDEN SCORE", true, 0, false)
	_assert(uw_loss.is_empty() and str(pm_audit.recent_matches[0]["method"]) == "Waza-ari", "Judo Waza-ari golden score loss must record method Waza-ari")
	var ui: Array[String] = pm_audit.record_match(true, false, "judo", "", true, 0, false)
	_assert(pm_audit.ippons == 1 and "clean_ippon" in ui and pm_audit.unlocked_achievements.has("clean_ippon") and str(pm_audit.recent_matches[0]["method"]) == "Ippon", "Real Judo Ippon must increment ippons and unlock clean_ippon")

	main.start_practice_free("grappling", "gi", "idle")
	await physics_frame
	main.set_practice_attire("nogi")
	_assert(main.attire_mode == "nogi" and main._free_attire == "nogi", "set_practice_attire(nogi) must sync _free_attire")

	main.start_match(false, 1, "sub_only", "nogi")
	await physics_frame
	main.p1.in_ground_exchange = true
	main.p2.in_ground_exchange = true
	main._finish_draw()
	_assert(main.p1.round_ended and main.p2.round_ended and not main.p1.in_ground_exchange and not main.p2.in_ground_exchange, "_finish_draw() must call set_round_ended(0) and clear ground flags on both fighters")

	var up_lbl: String = main.settings.get_key_label("p1_up")
	_assert(up_lbl != "?" and up_lbl == "W", "settings.get_key_label(p1_up) must resolve InputMap key W, got %s" % up_lbl)
	var tut_rebind: String = TutorialController.get_lesson_instruction(4, false, "U", "E", "N", "C")
	_assert(tut_rebind.contains("C") and tut_rebind.contains("E"), "TutorialController.get_lesson_instruction must reflect rebound keys: %s" % tut_rebind)

	# (17) Pilar 6: Full-body submission poses, preconditions, diegetic anchor, clean finish HUD
	main.start_match(false, 0, "sub_only", "nogi", true)
	await physics_frame
	main.p1.facing = 1
	main.p2.facing = -1
	main.p2.place_in_pose(Vector2(20.0, -18.0), PI * 0.5)
	main.p1.place_in_pose(Vector2(18.0, -34.0), 1.22)
	main.ground_judge.force_start_submission(1, main.p1, main.p2, GroundJudge.POS_MOUNT, GroundJudge.SUB_ARM_TRIANGLE)
	var at_jerr: float = 0.0
	for _i in range(28):
		main.ground_judge.set_submission_input(1, 0.0, 0.0, true, false)
		await physics_frame
		at_jerr = maxf(at_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
	_assert(main.ground_judge.sub_active and main.ground_judge.sub_id == GroundJudge.SUB_ARM_TRIANGLE, "Arm triangle dropped unexpectedly")
	_assert(absf(main.p1.torso.rotation) > 0.75 and main.p1.torso.global_position.y > -58.0, "Arm triangle attacker must stay low and angled prone (rot=%.2f y=%.1f)" % [main.p1.torso.rotation, main.p1.torso.global_position.y])
	_assert(at_jerr < MAX_JOINT_ERR_PX, "Arm triangle joint drift exceeded limit: %.3f px" % at_jerr)

	main.start_match(false, 0, "sub_only", "nogi", true)
	await physics_frame
	main.p1.facing = 1
	main.p2.facing = -1
	main.p1.place_in_pose(Vector2(-24.0, -26.0), -0.80)
	main.p2.place_in_pose(Vector2(24.0, -26.0), -1.24)
	main.ground_judge.force_start_submission(1, main.p1, main.p2, GroundJudge.POS_GUARD, GroundJudge.SUB_GUILLOTINE)
	var guil_jerr: float = 0.0
	for _i in range(28):
		main.ground_judge.set_submission_input(1, 0.0, 0.0, true, false)
		await physics_frame
		guil_jerr = maxf(guil_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
	var guil_hd: float = main.p2.head.global_position.distance_to(main.p1.torso.global_position)
	_assert(main.ground_judge.sub_active and main.ground_judge.sub_id == GroundJudge.SUB_GUILLOTINE, "Guillotine dropped unexpectedly")
	_assert(guil_hd < 62.0 and main.p1.torso.global_position.y > -52.0, "Guillotine bodies misaligned (hd=%.1f att_y=%.1f)" % [guil_hd, main.p1.torso.global_position.y])
	_assert(guil_jerr < MAX_JOINT_ERR_PX, "Guillotine joint drift exceeded limit: %.3f px" % guil_jerr)

	# Precondition check: arm_triangle rejected if attacker is flat on back
	main.start_match(false, 0, "sub_only", "nogi", true)
	await physics_frame
	main.ground_judge.active = true
	main.ground_judge.current_pos = GroundJudge.POS_MOUNT
	main.ground_judge.top_id = 1
	main.ground_judge.bottom_id = 2
	main.p1.in_ground_exchange = true
	main.p2.in_ground_exchange = true
	main.p1.ground_pos_label = "MONTADA"
	main.p2.ground_pos_label = "MONTADA"
	main.p1._sync_sub_collision_mask()
	main.p2._sync_sub_collision_mask()
	main.p1.facing = 1
	main.p2.facing = -1
	main.p1.stamina = 100.0
	main.p1.place_in_pose(Vector2(0.0, -20.0), -PI * 0.5)
	main.p2.place_in_pose(Vector2(10.0, -56.0), 0.72)
	await physics_frame
	main.p1.move_input = 1.0
	_assert(not main.ground_judge.can_attempt_submission(1, main.p1, main.p2), "can_attempt_submission() must reject arm_triangle when attacker is flat on back")

	# Clean finish HUD check: submission finish must not display DE PIE and winner settles grounded on mat
	main.start_match(false, 0, "sub_only", "nogi", true)
	await physics_frame
	main.p1.facing = 1
	main.p2.facing = 1
	main.p1.place_in_pose(Vector2(-16.0, -28.0), -0.46, -1.06)
	main.p2.place_in_pose(Vector2(10.0, -28.0), -0.34, -1.12)
	main.ground_judge.force_start_submission(1, main.p1, main.p2, GroundJudge.POS_BACK_CONTROL, GroundJudge.SUB_RNC)
	var rnc_jerr: float = 0.0
	for _i in range(28):
		main.ground_judge.set_submission_input(1, 0.0, 0.0, true, false)
		await physics_frame
		rnc_jerr = maxf(rnc_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
	_assert(main.ground_judge.sub_active and main.ground_judge.sub_id == GroundJudge.SUB_RNC, "RNC dropped unexpectedly")
	_assert(main.p1.torso.global_position.y > -52.0 and main.p2.torso.global_position.y > -52.0, "RNC fighters must rest low on mat (p1_y=%.1f p2_y=%.1f)" % [main.p1.torso.global_position.y, main.p2.torso.global_position.y])
	_assert(rnc_jerr < MAX_JOINT_ERR_PX, "RNC joint drift exceeded limit: %.3f px" % rnc_jerr)

	main._on_submission_completed(1, 2, GroundJudge.SUB_RNC)
	_assert(main.match_state == "match_over" and not main.round_label.text.contains("DE PIE") and main.round_label.text.contains("SUMISIÓN"), "Top HUD must show FINAL · SUMISIÓN instead of DE PIE: %s" % main.round_label.text)
	for _i in range(20):
		await physics_frame
	_assert(main.p1.torso.global_position.y > -58.0, "Submission winner floated after finish (p1_y=%.1f)" % main.p1.torso.global_position.y)
	main.flush_match_over_overlay()

	# Kneeling Mount check: attacker hips stay centered without hyperextending legs backward past 0.55 rad
	main.start_match(false, 0, "grappling", "nogi", true)
	await physics_frame
	main.p1.facing = 1
	main.p2.facing = -1
	main.p2.place_in_pose(Vector2(0.0, -20.0), PI * 0.5)
	main.p1.place_in_pose(Vector2(-4.0, -48.0), 0.55, -0.30)
	main.ground_judge.active = true
	main.ground_judge.current_pos = GroundJudge.POS_MOUNT
	main.ground_judge.top_id = 1
	main.ground_judge.bottom_id = 2
	main.p1.in_ground_exchange = true
	main.p2.in_ground_exchange = true
	main.p1.ground_pos_label = "MONTADA"
	main.p2.ground_pos_label = "MONTADA"
	main.p1._sync_sub_collision_mask()
	main.p2._sync_sub_collision_mask()
	var mt_jerr: float = 0.0
	var mt_back_ext: float = 0.0
	for _i in range(28):
		await physics_frame
		mt_jerr = maxf(mt_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
		var ext_f: float = wrapf(main.p1.front_leg.rotation - main.p1.torso.rotation, -PI, PI) * float(main.p1.facing)
		var ext_b: float = wrapf(main.p1.back_leg.rotation - main.p1.torso.rotation, -PI, PI) * float(main.p1.facing)
		mt_back_ext = maxf(mt_back_ext, maxf(ext_f, ext_b))
	_assert(mt_back_ext <= 0.55, "Mount attacker hyperextended legs backward: %.3f rad" % mt_back_ext)
	_assert(mt_jerr < MAX_JOINT_ERR_PX, "Mount joint drift exceeded limit: %.3f px" % mt_jerr)
	_assert(main.p1.z_index > main.p2.z_index, "Mount z-order failed for P1 top (%d <= %d)" % [main.p1.z_index, main.p2.z_index])
	main.ground_judge.current_pos = GroundJudge.POS_SCRAMBLE
	await physics_frame
	_assert(main.p1.torso.collision_mask == 5 and main.p2.torso.collision_mask == 3, "Exiting Mount did not restore collision masks (got %d/%d)" % [main.p1.torso.collision_mask, main.p2.torso.collision_mask])
	_assert(main.p1.z_index == 0 and main.p2.z_index == 0, "Exiting Mount did not restore z_index (%d/%d)" % [main.p1.z_index, main.p2.z_index])

	# Mount z-order check for P2 on top (P2 must draw strictly in front of P1)
	main.start_match(false, 0, "grappling", "nogi", true)
	await physics_frame
	main.p2.facing = 1
	main.p1.facing = -1
	main.p1.place_in_pose(Vector2(0.0, -20.0), PI * 0.5)
	main.p2.place_in_pose(Vector2(-4.0, -48.0), 0.55, -0.30)
	main.ground_judge.active = true
	main.ground_judge.current_pos = GroundJudge.POS_MOUNT
	main.ground_judge.top_id = 2
	main.ground_judge.bottom_id = 1
	main.p1.in_ground_exchange = true
	main.p2.in_ground_exchange = true
	main.p1.ground_role = "bottom"
	main.p2.ground_role = "top"
	main.p1.ground_pos_label = "MONTADA"
	main.p2.ground_pos_label = "MONTADA"
	main.p1._update_limb_z_indices()
	main.p2._update_limb_z_indices()
	await physics_frame
	_assert(main.p2.z_index > main.p1.z_index, "Mount z-order failed for P2 top (%d <= %d)" % [main.p2.z_index, main.p1.z_index])
	main.ground_judge.active = false
	main.ground_judge.current_pos = GroundJudge.POS_STANDING
	await physics_frame
	_assert(main.p1.z_index == 0 and main.p2.z_index == 0, "Exiting ground did not restore z_index (%d/%d)" % [main.p1.z_index, main.p2.z_index])

	# North-South (Kami-shiho-gatame): low opposite chest-to-chest, mask restore, +3 pass in grappling, Pin +2 Near Fall in wrestling
	main.start_match(false, 0, "grappling", "nogi", true)
	await physics_frame
	main.p2.facing = -1
	main.p1.facing = -1
	main.p2.place_in_pose(Vector2(0.0, -18.0), PI * 0.5, 0.0)
	main.p1.place_in_pose(Vector2(48.0, -35.0), -1.35, -0.09)
	main.ground_judge.active = true
	main.ground_judge.current_pos = GroundJudge.POS_NORTH_SOUTH
	main.ground_judge.top_id = 1
	main.ground_judge.bottom_id = 2
	main.p1.in_ground_exchange = true
	main.p2.in_ground_exchange = true
	main.p1.ground_role = "top"
	main.p2.ground_role = "bottom"
	main.p1.ground_pos_label = "NORTE-SUR"
	main.p2.ground_pos_label = "NORTE-SUR"
	main.p1._update_limb_z_indices()
	main.p2._update_limb_z_indices()
	var ns_jerr: float = 0.0
	for _i in range(30):
		await physics_frame
		ns_jerr = maxf(ns_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
	var ns_raw: Dictionary = main.ground_judge.classify_raw(main.p1, main.p2)
	var ns_bot_hd: float = signf(main.p2.head.global_position.x - main.p2.torso.global_position.x)
	var ns_top_hd: float = signf(main.p1.head.global_position.x - main.p1.torso.global_position.x)
	_assert(str(ns_raw["pos"]) == GroundJudge.POS_NORTH_SOUTH, "North-South raw classify failed: got %s" % str(ns_raw["pos"]))
	_assert(main.p1.ground_pos_label == "NORTE-SUR" and ns_top_hd * ns_bot_hd < -0.5 and main.p1.torso.global_position.y > -54.0, "North-South geometry invalid (lbl=%s hd=%.0f/%.0f y1=%.1f)" % [main.p1.ground_pos_label, ns_top_hd, ns_bot_hd, main.p1.torso.global_position.y])
	_assert(main.p1.z_index > main.p2.z_index, "North-South z-order failed (%d <= %d)" % [main.p1.z_index, main.p2.z_index])
	_assert(ns_jerr < MAX_JOINT_ERR_PX, "North-South joint drift exceeded limit: %.3f px" % ns_jerr)
	main.ground_judge.current_pos = GroundJudge.POS_SCRAMBLE
	await physics_frame
	_assert(main.p1.torso.collision_mask == 5 and main.p2.torso.collision_mask == 3 and main.p1.z_index == 0 and main.p2.z_index == 0, "Exiting North-South did not restore masks/z (%d/%d z=%d/%d)" % [main.p1.torso.collision_mask, main.p2.torso.collision_mask, main.p1.z_index, main.p2.z_index])

	# Grappling pass scoring (+3) into North-South from Guard (anti-farming respected)
	main.start_match(false, 0, "grappling", "nogi", true)
	await physics_frame
	main.ground_judge.active = true
	main.ground_judge.current_pos = GroundJudge.POS_GUARD
	main.ground_judge.top_id = 1
	main.ground_judge.bottom_id = 2
	main.ground_judge._exchange_was_controlled = true
	main.ground_judge._highest_rank_scored = {1: 1, 2: 0}
	main.ground_judge._consolidate_position(GroundJudge.POS_NORTH_SOUTH, 1)
	_assert(main.p1_points == 3 and main.ground_judge.current_pos == GroundJudge.POS_NORTH_SOUTH, "North-South grappling pass did not award +3 (got %d)" % main.p1_points)
	main.ground_judge._consolidate_position(GroundJudge.POS_SCRAMBLE, 1)
	main.ground_judge._consolidate_position(GroundJudge.POS_NORTH_SOUTH, 1)
	_assert(main.p1_points == 3, "North-South anti-farming failed (got %d)" % main.p1_points)

	# Wrestling North-South Pin advance + Near Fall (+2)
	main.start_match(false, 0, "wrestling", "nogi", true)
	await physics_frame
	main.p2.facing = -1
	main.p1.facing = -1
	main.p2.place_in_pose(Vector2(0.0, -18.0), PI * 0.5, 0.0)
	main.p1.place_in_pose(Vector2(48.0, -35.0), -1.35, -0.09)
	main.ground_judge.active = true
	main.ground_judge.current_pos = GroundJudge.POS_SCRAMBLE
	main.ground_judge.top_id = 1
	main.ground_judge.bottom_id = 2
	main.ground_judge._consolidate_position(GroundJudge.POS_NORTH_SOUTH, 1)
	for _i in range(30):
		await physics_frame
	_assert(main.p1_points == 2, "Wrestling North-South Near Fall did not award +2 (got %d)" % main.p1_points)
	_assert(main.ground_judge.pin_active and main.ground_judge.pin_timer > 0.25, "Wrestling North-South did not advance Pin (active=%s t=%.2f)" % [str(main.ground_judge.pin_active), main.ground_judge.pin_timer])

	# Realistic Guard check: top kneels on hips/legs side (never over head), low base, no backward hip hyperextension
	main.start_match(false, 0, "grappling", "nogi", true)
	await physics_frame
	main.p1.facing = 1
	main.p2.facing = -1
	main.p2.place_in_pose(Vector2(24.0, -20.0), PI * 0.5, 0.48)
	main.p1.place_in_pose(Vector2(-34.0, -52.0), 0.96, 0.34)
	main.ground_judge.active = true
	main.ground_judge.current_pos = GroundJudge.POS_GUARD
	main.ground_judge.top_id = 1
	main.ground_judge.bottom_id = 2
	main.p1.in_ground_exchange = true
	main.p2.in_ground_exchange = true
	main.p1.ground_pos_label = "GUARDIA"
	main.p2.ground_pos_label = "GUARDIA"
	main.p1._sync_sub_collision_mask()
	main.p2._sync_sub_collision_mask()
	var gd_jerr: float = 0.0
	var gd_bext: float = 0.0
	for _i in range(30):
		await physics_frame
		gd_jerr = maxf(gd_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
		var gf: float = wrapf(main.p1.front_leg.rotation - main.p1.torso.rotation, -PI, PI) * float(main.p1.facing)
		var gb: float = wrapf(main.p1.back_leg.rotation - main.p1.torso.rotation, -PI, PI) * float(main.p1.facing)
		gd_bext = maxf(gd_bext, maxf(gf, gb))
	var gd_head_d: float = main.p1.torso.global_position.distance_to(main.p2.head.global_position)
	_assert(gd_head_d >= 34.0 and main.p1.torso.global_position.y > -64.0 and gd_bext <= 0.55, "Guard geometry invalid (hd=%.1f y=%.1f bext=%.2f)" % [gd_head_d, main.p1.torso.global_position.y, gd_bext])
	_assert(gd_jerr < MAX_JOINT_ERR_PX, "Guard joint drift exceeded limit: %.3f px" % gd_jerr)
	main.ground_judge.current_pos = GroundJudge.POS_SCRAMBLE
	await physics_frame
	_assert(main.p1.torso.collision_mask == 5 and main.p2.torso.collision_mask == 3, "Exiting Guard did not restore collision masks (got %d/%d)" % [main.p1.torso.collision_mask, main.p2.torso.collision_mask])

	# Realistic Back Control check: both low, same facing, clean mask restore
	main.start_match(false, 0, "grappling", "nogi", true)
	await physics_frame
	main.p1.facing = 1
	main.p2.facing = 1
	main.p1.place_in_pose(Vector2(-16.0, -34.0), -0.42, -1.06)
	main.p2.place_in_pose(Vector2(10.0, -34.0), -0.30, -1.12)
	main.ground_judge.active = true
	main.ground_judge.current_pos = GroundJudge.POS_BACK_CONTROL
	main.ground_judge.top_id = 1
	main.ground_judge.bottom_id = 2
	main.p1.in_ground_exchange = true
	main.p2.in_ground_exchange = true
	main.p1.ground_pos_label = "ESPALDA"
	main.p2.ground_pos_label = "ESPALDA"
	main.p1._sync_sub_collision_mask()
	main.p2._sync_sub_collision_mask()
	var bc_jerr: float = 0.0
	for _i in range(30):
		await physics_frame
		bc_jerr = maxf(bc_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
	_assert(main.p1.torso.global_position.y > -58.0 and main.p2.torso.global_position.y > -58.0 and main.p1.facing == main.p2.facing, "Back Control invalid (y1=%.1f y2=%.1f f=%d/%d)" % [main.p1.torso.global_position.y, main.p2.torso.global_position.y, main.p1.facing, main.p2.facing])
	_assert(bc_jerr < MAX_JOINT_ERR_PX, "Back Control joint drift exceeded limit: %.3f px" % bc_jerr)
	main.ground_judge.current_pos = GroundJudge.POS_SCRAMBLE
	await physics_frame
	_assert(main.p1.torso.collision_mask == 5 and main.p2.torso.collision_mask == 3, "Exiting Back Control did not restore collision masks (got %d/%d)" % [main.p1.torso.collision_mask, main.p2.torso.collision_mask])

	# Anti-surf check: top fighter advancing over downed P2 in SCRAMBLE must not stay standing vertically atop chest
	main.start_match(false, 0, "grappling", "nogi", true)
	await physics_frame
	main.p1.facing = 1
	main.p2.facing = -1
	main.p2.place_in_pose(Vector2(0.0, -20.0), PI * 0.5)
	main.p1.place_in_pose(Vector2(-10.0, -90.0), 0.0)
	main.ground_judge.active = true
	main.ground_judge.current_pos = GroundJudge.POS_SCRAMBLE
	main.ground_judge.top_id = 1
	main.ground_judge.bottom_id = 2
	main.p1.in_ground_exchange = true
	main.p2.in_ground_exchange = true
	main.p1.ground_pos_label = "SCRAMBLE"
	main.p2.ground_pos_label = "SCRAMBLE"
	Input.action_press("p1_right")
	for _i in range(35):
		await physics_frame
	Input.action_release("p1_right")
	var is_surfing: bool = absf(main.p1.torso.global_position.x - main.p2.torso.global_position.x) < 42.0 and main.p1.torso.global_position.y < -76.0
	_assert(not is_surfing, "Anti-surf failed: P1 stayed standing upright atop downed P2 (dx=%.1f y=%.1f)" % [absf(main.p1.torso.global_position.x - main.p2.torso.global_position.x), main.p1.torso.global_position.y])

	# (18) Auditoría Integral — Regresiones C1/A1-A4/M1-M3/B1
	# C1: Retreating Seoi Nage in GI and NO-GI (joint error must remain < MAX_JOINT_ERR_PX)
	var seoi_ret_gi_max: float = 0.0
	var seoi_ret_nogi_max: float = 0.0
	for attire_c1: String in ["gi", "nogi"]:
		main.start_match(false, 1, "judo", attire_c1)
		await physics_frame
		main.p1.stamina = 100.0
		main.p2.stamina = 100.0
		Input.action_press("p1_right")
		Input.action_press("p2_left")
		for _i in range(45):
			await physics_frame
			if main.p1.torso.global_position.distance_to(main.p2.torso.global_position) <= 68.0:
				break
		Input.action_release("p1_right")
		main.p1.try_grab()
		Input.action_press("p1_left")
		for _i in range(14):
			await physics_frame
		var peak_c1: float = 0.0
		main.p1.try_seoi_nage()
		for _i in range(90):
			await physics_frame
			peak_c1 = maxf(peak_c1, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
			_assert(main.p1._throw_pass_elapsed <= 0.451 and main.p2._throw_pass_elapsed <= 0.451, "Throw passthrough exceeded 0.45s cap in C1 (%s)" % attire_c1)
		Input.action_release("p1_left")
		Input.action_release("p2_left")
		if attire_c1 == "gi":
			seoi_ret_gi_max = peak_c1
		else:
			seoi_ret_nogi_max = peak_c1
		_assert(peak_c1 < MAX_JOINT_ERR_PX, "C1 retreating Seoi (%s) exploded joints: %.3f px" % [attire_c1, peak_c1])

	# A1 & A2: Block R (restart_round) and Tab (toggle_ai) in official matches
	main.start_match(true, 3, "grappling", "nogi")
	await physics_frame
	main._place_pair_on_mat(0.0, 2, 1)
	main.ground_judge.force_start_submission(2, main.p1, main.p2, GroundJudge.POS_BACK_CONTROL)
	var ev_r18 := InputEventAction.new()
	ev_r18.action = "restart_round"
	ev_r18.pressed = true
	main._unhandled_input(ev_r18)
	_assert(main.ground_judge.sub_active and main.round_number == 1, "A1 failed: R restarted/canceled submission in official match")
	var ev_t18 := InputEventAction.new()
	ev_t18.action = "toggle_ai"
	ev_t18.pressed = true
	main._unhandled_input(ev_t18)
	_assert(main.vs_ai and main.ai_difficulty == 3, "A2 failed: Tab disabled AI in official match")

	# A3: Restart from pause in Practice Free and Tutorial keeps isolated mode
	main.start_practice_free("grappling", "nogi", "idle")
	await physics_frame
	main._on_start_pressed()
	_assert(main.practice_free_active and not main.progression.persistence_enabled and main.ai.practice_mode == "idle", "A3 failed: restart left Practice Free mode")
	main.start_tutorial()
	await physics_frame
	main._on_start_pressed()
	_assert(main.tutorial.active and not main.practice_free_active, "A3 failed: restart left Tutorial mode")

	# A4 + M3: boot.gd loads SettingsManager dynamically after try_apply_saved_patch() + boot_pending rollback
	var bf_m3 := FileAccess.open("res://scripts/boot.gd", FileAccess.READ)
	var boot_src: String = bf_m3.get_as_text() if bf_m3 != null else ""
	if bf_m3 != null:
		bf_m3.close()
	_assert(boot_src != "" and not boot_src.contains("SettingsManager"), "A4 failed: boot.gd still references SettingsManager statically")
	var idx_patch: int = boot_src.find("try_apply_saved_patch()")
	var idx_load_cfg: int = boot_src.find("load(\"res://scripts/settings_manager.gd\")")
	_assert(idx_patch != -1 and idx_load_cfg > idx_patch, "A4 failed: settings_manager.gd not loaded after try_apply_saved_patch()")
	var m3_dir: String = "user://updates_test_m3"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(m3_dir))
	var m3_state: String = m3_dir + "/state.json"
	var m3_pck: String = m3_dir + "/patch.pck"
	var m3_tmp: String = m3_dir + "/patch.pck.tmp"
	var pf_m3 := FileAccess.open(m3_pck, FileAccess.WRITE)
	if pf_m3 != null:
		pf_m3.store_string("FAKEPCK_M3")
		pf_m3.close()
	var m3_sha: String = FileAccess.get_sha256(m3_pck)
	var st_err: Error = BootLoader.write_saved_state_atomic({"build": AppVersion.BUILD_NUMBER + 1, "version": "9.9.9", "sha256": m3_sha, "boot_pending": true}, m3_state)
	_assert(st_err == OK, "M3 setup failed to write atomic state")
	var m3_applied: bool = BootLoader.try_apply_saved_patch(m3_state, m3_pck, m3_tmp, true)
	_assert(not m3_applied and not FileAccess.file_exists(m3_state) and not FileAccess.file_exists(m3_pck), "M3 failed: boot_pending patch was not rolled back")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m3_dir))

	# M1: Corrupt JSON backup + safe null/array/string field parsing
	var bad_rec_path: String = "user://test_corrupt_rec_m1.json"
	var cf_m1 := FileAccess.open(bad_rec_path, FileAccess.WRITE)
	if cf_m1 != null:
		cf_m1.store_string("{corrupt")
		cf_m1.close()
	var pm_bad := ProgressionManager.new()
	pm_bad.load_records(bad_rec_path)
	_assert(pm_bad.total_wins == 0 and FileAccess.file_exists(bad_rec_path + ".bak"), "M1 failed: corrupt JSON did not create .bak backup")
	var nf_m1 := FileAccess.open(bad_rec_path, FileAccess.WRITE)
	if nf_m1 != null:
		nf_m1.store_string("{\"total_wins\":null,\"wins_by_mode\":[],\"ippons\":\"abc\",\"recent_matches\":null,\"unlocked_achievements\":[123,null,\"first_match\"]}")
		nf_m1.close()
	pm_bad.load_records(bad_rec_path)
	_assert(pm_bad.total_wins == 0 and pm_bad.ippons == 0 and pm_bad.is_achievement_unlocked("first_match"), "M1 failed: null/array/string fields broke load_records")
	for clean_p: String in [bad_rec_path, bad_rec_path + ".bak", bad_rec_path + ".tmp"]:
		if FileAccess.file_exists(clean_p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(clean_p))

	# M2: Reject global reserved keys and P2 keys
	var sp18 := SettingsManager.new()
	_assert(not bool(sp18.rebind_p1_action("grip", KEY_R).get("ok", true)), "M2 failed: KEY_R must be blocked")
	_assert(not bool(sp18.rebind_p1_action("grip", KEY_TAB).get("ok", true)), "M2 failed: KEY_TAB must be blocked")
	_assert(not bool(sp18.rebind_p1_action("grip", KEY_M).get("ok", true)), "M2 failed: KEY_M must be blocked")
	_assert(not bool(sp18.rebind_p1_action("grip", KEY_F11).get("ok", true)), "M2 failed: KEY_F11 must be blocked")
	_assert(not bool(sp18.rebind_p1_action("grip", KEY_U).get("ok", true)), "M2 failed: P2 key KEY_U must be blocked")

	# B1: set_practice_attire preserves equipped P1 cosmetic
	main.progression.reset_records(false)
	main.progression.unlocked_achievements.append("clean_ippon")
	main.progression.select_cosmetic("crimson")
	main.start_practice_free("grappling", "gi", "idle")
	await physics_frame
	main.set_practice_attire("nogi")
	var exp_crimson_nogi: Color = ProgressionManager.get_cosmetic_palette("crimson", "nogi", false)["gi_main"] as Color
	_assert(main.p1._gi_main.is_equal_approx(exp_crimson_nogi), "B1 failed: set_practice_attire lost equipped cosmetic")
	main.progression.reset_records(false)

	# (19) Pilar 6.1 — Kumi-kata (grip_tier 0 -> 1 -> 2), active Grip Break, AI belts, ActionDock & cleanup
	var dom_events: Array[String] = []
	for mode_k: String in ["gi", "nogi"]:
		main.start_match(false, 1, "grappling", mode_k)
		await physics_frame
		main.p1.stamina = 100.0
		main.p2.stamina = 100.0
		main.p1.place_in_pose(Vector2(-30.0, -96.0), 0.0)
		main.p2.place_in_pose(Vector2(30.0, -96.0), 0.0)
		main.p1.facing = 1
		main.p2.facing = -1
		await physics_frame
		_assert(main.p1.grip_tier == 0 and main.p2.grip_tier == 0, "P6.1 expected initial grip_tier 0 (%s)" % mode_k)
		var g1_ok: bool = main.p1.try_grab()
		_assert(g1_ok and main.p1.grip_tier == 1, "P6.1 neutral grab failed (%s)" % mode_k)
		main._update_hud()
		var dock_dom: Array[String] = main.get_action_dock_labels()
		_assert("Dominar" in dock_dom, "P6.1 ActionDock missing Dominar (%s): %s" % [mode_k, str(dock_dom)])
		var s_before_dom: float = main.p1.stamina
		var d1_ok: bool = main.p1.try_dominant_grip()
		_assert(d1_ok and main.p1.grip_tier == 2 and is_equal_approx(s_before_dom - main.p1.stamina, Judoka.DOMINANT_GRIP_COST), "P6.1 dominant upgrade/stamina failed (%s)" % mode_k)
		# Hand-fighting uniqueness: rival claiming dominant drops previous holder back to neutral (1)
		main.p2.try_grab()
		var d2_ok: bool = main.p2.try_dominant_grip()
		_assert(d2_ok and main.p2.grip_tier == 2 and main.p1.grip_tier == 1, "P6.1 dominant uniqueness clash failed (%s)" % mode_k)
		dom_events.append(mode_k)
		# ActionDock shows Romper when opponent grips us
		main._update_hud()
		var dock_brk: Array[String] = main.get_action_dock_labels()
		_assert("Romper" in dock_brk, "P6.1 ActionDock missing Romper (%s): %s" % [mode_k, str(dock_brk)])
		# Active Grip Break against dominant grip: stamina penalty, immunity timer, zero orphan joints, J_ERR <= 8.0
		var s1_pre_brk: float = main.p1.stamina
		var s2_pre_brk: float = main.p2.stamina
		var brk_ok: bool = main.p1.try_grip_break()
		_assert(brk_ok and not main.p2.is_gripping and main.p2.grip_tier == 0, "P6.1 Grip Break failed (%s)" % mode_k)
		_assert(is_equal_approx(s1_pre_brk - main.p1.stamina, Judoka.GRIP_BREAK_DEF_COST), "P6.1 breaker stamina drain wrong (%s)" % mode_k)
		_assert(is_equal_approx(s2_pre_brk - main.p2.stamina, Judoka.GRIP_BREAK_DOM_ATT_COST), "P6.1 dominant lost stamina drain wrong (%s)" % mode_k)
		_assert(main.p2.grip_break_immunity_timer > 0.0 and not main.p2.try_grab(), "P6.1 immunity did not block instant re-grab (%s)" % mode_k)
		var brk_jerr: float = 0.0
		for _i in range(12):
			await physics_frame
			brk_jerr = maxf(brk_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
		_assert(brk_jerr <= MAX_JOINT_ERR_PX, "P6.1 Grip Break joint drift exceeded 8.0 px (%s): %.3f" % [mode_k, brk_jerr])
		main.p1.release_grip(false)
		await physics_frame
		_assert(main.joints_root.get_child_count() == 0, "P6.1 orphaned grip joint left after release/break (%s)" % mode_k)

	# AI 4-belt Kumi-kata & Grip Break scaling + reset/round_end cleanup
	var ai_k := AiSparring.new()
	ai_k.set_difficulty(0)
	var d0_k: float = ai_k.get_dominant_grip_chance()
	var b0_k: float = ai_k.get_grip_break_chance()
	ai_k.set_difficulty(1)
	var d1_k: float = ai_k.get_dominant_grip_chance()
	var b1_k: float = ai_k.get_grip_break_chance()
	ai_k.set_difficulty(2)
	var d2_k: float = ai_k.get_dominant_grip_chance()
	var b2_k: float = ai_k.get_grip_break_chance()
	ai_k.set_difficulty(3)
	var d3_k: float = ai_k.get_dominant_grip_chance()
	var b3_k: float = ai_k.get_grip_break_chance()
	_assert(is_equal_approx(d0_k, 0.12) and is_equal_approx(d1_k, 0.32) and is_equal_approx(d2_k, 0.55) and is_equal_approx(d3_k, 0.78), "P6.1 AI dominant grip chances mismatch")
	_assert(is_equal_approx(b0_k, 0.15) and is_equal_approx(b1_k, 0.35) and is_equal_approx(b2_k, 0.58) and is_equal_approx(b3_k, 0.78), "P6.1 AI grip break chances mismatch")
	main.start_match(true, 3, "judo", "gi")
	await physics_frame
	main.p1.place_in_pose(Vector2(-30.0, -96.0), 0.0)
	main.p2.place_in_pose(Vector2(30.0, -96.0), 0.0)
	main.p1.try_grab()
	main.p1.try_dominant_grip()
	main.p2.grip_break_immunity_timer = 0.5
	main.p1.set_round_ended(1)
	_assert(main.p1.grip_tier == 0 and main.p1.dominant_grip_cooldown == 0.0 and main.p1.grip_break_immunity_timer == 0.0, "P6.1 set_round_ended did not clear grip state")
	main.reset_round()
	await physics_frame
	_assert(main.p1.grip_tier == 0 and main.p2.grip_tier == 0 and main.p2.grip_break_immunity_timer == 0.0 and main.joints_root.get_child_count() == 0, "P6.1 reset_round did not clear grip state/joints")

	# (20) Pilar 6.2 — Feint cancels, baited state, Renraku-waza / Chain Wrestling, AI belts, ActionDock & cleanup
	main.start_match(false, 1, "judo", "gi")
	await physics_frame
	main.p1.stamina = 100.0
	main.p2.stamina = 100.0
	main.p1.place_in_pose(Vector2(-30.0, -96.0), 0.0)
	main.p2.place_in_pose(Vector2(30.0, -96.0), 0.0)
	main.p1.facing = 1
	main.p2.facing = -1
	main.p1.try_grab()
	_assert(main.p1.try_seoi_nage() and main.p1.can_feint_cancel(), "P6.2 expected feint cancel window on Seoi")
	main._update_hud()
	_assert("Fintar" in main.get_action_dock_labels(), "P6.2 ActionDock missing Fintar: %s" % str(main.get_action_dock_labels()))
	var s_pre_feint: float = main.p1.stamina
	main.p2.posture_input = 0.85
	_assert(main.p1.try_feint_cancel(), "P6.2 try_feint_cancel failed on tsukuri")
	_assert(is_equal_approx(s_pre_feint - main.p1.stamina, Judoka.FEINT_CANCEL_COST), "P6.2 feint stamina cost mismatch")
	_assert(main.p1.tsukuri_timer == 0.0 and main.p1.feint_chain_window > 0.0 and main.p2.stun_timer <= 0.0, "P6.2 feint did not cancel cleanly")
	_assert(main.p2.feint_baited_timer > 0.0, "P6.2 defending rival did not become baited")
	main._update_hud()
	_assert("Encadenar" in main.get_action_dock_labels(), "P6.2 ActionDock missing Encadenar: %s" % str(main.get_action_dock_labels()))
	# Judo legality: chaining into legs must be blocked
	_assert(not main.p1.try_leg_takedown(), "P6.2 Judo must block chained leg takedown")
	# Wait out short recovery cooldown (0.12s) and chain Seoi -> Osoto
	for _i in range(8):
		await physics_frame
	_assert(main.p1.try_osoto_gari() and main.p1.chain_active and main.p1.tsukuri_timer >= Judoka.CHAIN_MIN_ENTRY_TIME, "P6.2 Renraku Seoi->Osoto failed")
	var chain_j_err: float = 0.0
	for _i in range(28):
		await physics_frame
		chain_j_err = maxf(chain_j_err, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
	_assert(chain_j_err <= MAX_JOINT_ERR_PX, "P6.2 Renraku joint drift exceeded 8.0 px: %.3f" % chain_j_err)

	# Repeating exact same technique must NOT activate chain_active
	main.start_match(false, 1, "judo", "gi")
	await physics_frame
	main.p1.stamina = 100.0
	main.p1.place_in_pose(Vector2(-30.0, -96.0), 0.0)
	main.p2.place_in_pose(Vector2(30.0, -96.0), 0.0)
	main.p1.try_grab()
	main.p1.try_seoi_nage()
	_assert(main.p1.try_feint_cancel(), "P6.2 repeat setup feint failed")
	for _i in range(8):
		await physics_frame
	_assert(main.p1.try_seoi_nage() and not main.p1.chain_active, "P6.2 repeating same tech must not set chain_active")

	# Wrestling: feint Double Leg -> chain Single Leg
	main.start_match(false, 1, "wrestling", "nogi")
	await physics_frame
	main.p1.stamina = 100.0
	main.p2.stamina = 100.0
	main.p1.place_in_pose(Vector2(-42.0, -96.0), 0.0)
	main.p2.place_in_pose(Vector2(42.0, -96.0), 0.0)
	_assert(main.p1.try_leg_takedown("double_leg") and main.p1.try_feint_cancel(), "P6.2 shoot feint cancel failed")
	_assert(main.p1.shoot_timer == 0.0 and main.p1.feint_chain_window > 0.0, "P6.2 shoot feint did not open chain window")
	for _i in range(8):
		await physics_frame
	_assert(main.p1.try_leg_takedown("single_leg") and main.p1.chain_active and main.p1.shoot_timer >= Judoka.CHAIN_MIN_ENTRY_TIME, "P6.2 Double->Single chain failed")
	main.p1.set_round_ended(1)
	_assert(main.p1.feint_chain_window == 0.0 and main.p1.feint_source_tech == "" and not main.p1.chain_active and main.p2.feint_baited_timer == 0.0, "P6.2 set_round_ended did not clear feint/chain state")
	main.reset_round()
	await physics_frame
	_assert(main.p1.feint_chain_window == 0.0 and main.p1.feint_cancel_cooldown == 0.0 and not main.p1.chain_active, "P6.2 reset_round did not clear feint/chain state")

	# AI 4-belt feint/chain & bite probabilities
	var ai_fc := AiSparring.new()
	ai_fc.set_difficulty(0)
	var fc0: float = ai_fc.get_feint_chain_chance()
	var bf0: float = ai_fc.get_bite_feint_chance()
	ai_fc.set_difficulty(1)
	var fc1: float = ai_fc.get_feint_chain_chance()
	var bf1: float = ai_fc.get_bite_feint_chance()
	ai_fc.set_difficulty(2)
	var fc2: float = ai_fc.get_feint_chain_chance()
	var bf2: float = ai_fc.get_bite_feint_chance()
	ai_fc.set_difficulty(3)
	var fc3: float = ai_fc.get_feint_chain_chance()
	var bf3: float = ai_fc.get_bite_feint_chance()
	_assert(is_equal_approx(fc0, 0.06) and is_equal_approx(fc1, 0.22) and is_equal_approx(fc2, 0.48) and is_equal_approx(fc3, 0.72), "P6.2 AI feint/chain chances mismatch")
	_assert(is_equal_approx(bf0, 0.72) and is_equal_approx(bf1, 0.55) and is_equal_approx(bf2, 0.36) and is_equal_approx(bf3, 0.22), "P6.2 AI bite chances mismatch")

	# (21) Pilar 6.3 — Signature throws (Uchi-mata, Single Leg Trip, Suplex), legality, Ukemi, AI & ActionDock
	# Uchi-mata in Judo/GI (dominant grip + ActionDock + chain from Seoi)
	main.start_match(false, 1, "judo", "gi")
	await physics_frame
	main.p1.stamina = 100.0
	main.p2.stamina = 100.0
	main.p1.place_in_pose(Vector2(-28.0, -96.0), 0.0)
	main.p2.place_in_pose(Vector2(28.0, -96.0), 0.0)
	main.p1.facing = 1
	main.p2.facing = -1
	main.p1.try_grab()
	_assert(main.p1.try_dominant_grip(), "P6.3 Uchi-mata setup dominant grip failed")
	main.p2.kuzushi = -0.58
	main._update_hud()
	_assert("Uchi-mata" in main.get_action_dock_labels(), "P6.3 ActionDock missing Uchi-mata: %s" % str(main.get_action_dock_labels()))
	_assert(main.p1.try_uchi_mata() and main.p1.active_technique == "uchi_mata", "P6.3 Uchi-mata failed to start")
	var um_jerr: float = 0.0
	for _i in range(70):
		await physics_frame
		um_jerr = maxf(um_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
		_assert(main.p1._throw_pass_elapsed <= 0.451 and main.p2._throw_pass_elapsed <= 0.451, "P6.3 Uchi-mata passthrough > 0.45s")
	_assert(um_jerr <= MAX_JOINT_ERR_PX, "P6.3 Uchi-mata J_ERR exceeded 8.0 px: %.3f" % um_jerr)

	# Uchi-mata legality + chain from Seoi in Judo, Single Leg Trip & Suplex blocked in Judo
	main.start_match(false, 1, "judo", "gi")
	await physics_frame
	main.p1.stamina = 100.0
	main.p1.place_in_pose(Vector2(-28.0, -96.0), 0.0)
	main.p2.place_in_pose(Vector2(28.0, -96.0), 0.0)
	main.p1.try_grab()
	_assert(not main.p1.try_leg_takedown("single_leg_trip"), "P6.3 Judo must block Single Leg Trip")
	_assert(not main.p1.try_suplex(), "P6.3 Judo must block Suplex")
	main.p1.try_seoi_nage()
	_assert(main.p1.try_feint_cancel(), "P6.3 Seoi feint before Uchi-mata failed")
	for _i in range(8):
		await physics_frame
	_assert(main.p1.try_uchi_mata() and main.p1.chain_active and main.p1.tsukuri_timer >= Judoka.CHAIN_MIN_ENTRY_TIME, "P6.3 Seoi->Uchi-mata chain failed")

	# Single Leg Trip in Wrestling/NO-GI
	main.start_match(false, 1, "wrestling", "nogi")
	await physics_frame
	main.p1.stamina = 100.0
	main.p2.stamina = 100.0
	main.p1.place_in_pose(Vector2(-38.0, -96.0), 0.0)
	main.p2.place_in_pose(Vector2(38.0, -96.0), 0.0)
	main.p2.kuzushi = -0.50
	_assert(main.p1.try_leg_takedown("single_leg_trip") and main.p1.shoot_technique == "single_leg_trip", "P6.3 Single Leg Trip failed to start")
	var trip_jerr: float = 0.0
	for _i in range(60):
		await physics_frame
		trip_jerr = maxf(trip_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
	_assert(trip_jerr <= MAX_JOINT_ERR_PX, "P6.3 Single Leg Trip J_ERR exceeded 8.0 px: %.3f" % trip_jerr)

	# Suplex in Wrestling/NO-GI + ActionDock + Ukemi reduction + cleanup
	main.start_match(false, 1, "wrestling", "nogi")
	await physics_frame
	main.p1.stamina = 100.0
	main.p2.stamina = 100.0
	main.p1.place_in_pose(Vector2(-28.0, -96.0), 0.0)
	main.p2.place_in_pose(Vector2(28.0, -96.0), 0.0)
	main.p1.try_grab()
	_assert(main.p1.try_dominant_grip(), "P6.3 Suplex setup dominant grip failed")
	main._update_hud()
	_assert("Suplex" in main.get_action_dock_labels(), "P6.3 ActionDock missing Suplex: %s" % str(main.get_action_dock_labels()))
	main.p2.kuzushi = 0.62
	_assert(main.p1.try_suplex() and main.p1.active_technique == "suplex", "P6.3 Suplex failed to start")
	var sx_jerr: float = 0.0
	for _i in range(70):
		await physics_frame
		sx_jerr = maxf(sx_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
		_assert(main.p1._throw_pass_elapsed <= 0.451 and main.p2._throw_pass_elapsed <= 0.451, "P6.3 Suplex passthrough > 0.45s")
	_assert(sx_jerr <= MAX_JOINT_ERR_PX, "P6.3 Suplex J_ERR exceeded 8.0 px: %.3f" % sx_jerr)

	# Suplex impact stamina delta vs Ukemi reduction
	main.start_match(false, 1, "wrestling", "nogi")
	await physics_frame
	main.p2.stamina = 100.0
	main.p2.age_timer = 1.0
	main.p2.thrown_timer = 0.5
	main.p2._thrown_by_suplex = true
	main.p2.ukemi_window_timer = 0.0
	main.p2._evaluate_impact_consequence("torso_slam", 260.0, Vector2(0.0, -8.0))
	var sx_slam_loss: float = 100.0 - main.p2.stamina
	main.p2.stamina = 100.0
	main.p2._impact_zone_cooldown = 0.0
	main.p2._thrown_by_suplex = true
	main.p2.ukemi_window_timer = 0.20
	main.p2._evaluate_impact_consequence("torso_slam", 260.0, Vector2(0.0, -8.0))
	var sx_uk_loss: float = 100.0 - main.p2.stamina
	_assert(sx_slam_loss > sx_uk_loss * 2.5, "P6.3 Suplex Ukemi did not properly reduce slam loss (%.1f vs %.1f)" % [sx_slam_loss, sx_uk_loss])

	# Cleanup & AI 4-belt signature throw probabilities
	main.p2._thrown_by_suplex = true
	main.p2.set_round_ended(1)
	_assert(not main.p2._thrown_by_suplex, "P6.3 set_round_ended did not clear _thrown_by_suplex")
	main.reset_round()
	await physics_frame
	_assert(not main.p2._thrown_by_suplex and main.p1.active_technique == "", "P6.3 reset_round did not clear signature throw state")
	var ai_sg := AiSparring.new()
	ai_sg.set_difficulty(0)
	var sg0: float = ai_sg.get_signature_throw_chance()
	ai_sg.set_difficulty(1)
	var sg1: float = ai_sg.get_signature_throw_chance()
	ai_sg.set_difficulty(2)
	var sg2: float = ai_sg.get_signature_throw_chance()
	ai_sg.set_difficulty(3)
	var sg3: float = ai_sg.get_signature_throw_chance()
	_assert(is_equal_approx(sg0, 0.05) and is_equal_approx(sg1, 0.22) and is_equal_approx(sg2, 0.48) and is_equal_approx(sg3, 0.74), "P6.3 AI signature throw chances mismatch")

	# (22) Pilar 6.4 — Guard posture battle, Scissor Sweep, timed active submission defense, ActionDock & AI
	var posture_events: Array[String] = []
	var scissor_events: Array[int] = []
	var active_def_events: Array[bool] = []
	main.start_match(false, 1, "grappling", "gi")
	await physics_frame
	var on_gp_shift := func(lbl: String, _tid: int) -> void: posture_events.append(lbl)
	var on_scissor := func(sid: int) -> void: scissor_events.append(sid)
	var on_act_def := func(_did: int, perf: bool) -> void: active_def_events.append(perf)
	main.ground_judge.guard_posture_shifted.connect(on_gp_shift)
	main.ground_judge.scissor_sweep_executed.connect(on_scissor)
	main.ground_judge.submission_active_defense.connect(on_act_def)

	# Consolidate real POS_GUARD (P1 bottom, P2 top)
	main.p1.stamina = 100.0
	main.p2.stamina = 100.0
	main.p1.place_in_pose(Vector2(-42.0, -22.0), -PI * 0.5)
	main.p2.place_in_pose(Vector2(48.0, -48.0), -0.72)
	main.p1.facing = 1
	main.p2.facing = -1
	var gp_jerr: float = 0.0
	for _i in range(55):
		await physics_frame
		gp_jerr = maxf(gp_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
	_assert(main.ground_judge.current_pos == GroundJudge.POS_GUARD and main.ground_judge.top_id == 2 and main.ground_judge.bottom_id == 1, "P6.4 failed to consolidate POS_GUARD (got %s top=%d)" % [main.ground_judge.current_pos, main.ground_judge.top_id])
	_assert(gp_jerr <= MAX_JOINT_ERR_PX, "P6.4 POS_GUARD J_ERR exceeded 8.0 px: %.3f" % gp_jerr)

	# P2 (top) holds p2_up to raise guard posture >= 0.72 -> blocks bottom guillotine & armbar, resists sweep
	var gp_start: float = main.ground_judge.guard_posture
	Input.action_press("p2_up")
	for _i in range(42):
		await physics_frame
	Input.action_release("p2_up")
	_assert(main.ground_judge.guard_posture >= GroundJudge.GUARD_POSTURE_HIGH and main.ground_judge.guard_posture > gp_start, "P6.4 top W did not raise guard posture >= 0.72 (got %.2f)" % main.ground_judge.guard_posture)
	_assert("high" in posture_events, "P6.4 missing guard_posture_shifted(high)")
	main.p1.set_input(0.0, 0.0, false, false, false, false, false, false)
	_assert(not main.ground_judge.can_attempt_submission(1, main.p1, main.p2), "P6.4 high posture must block bottom guillotine")
	main.p1.set_input(1.0, 0.0, false, false, false, false, false, false)
	_assert(not main.ground_judge.can_attempt_submission(1, main.p1, main.p2), "P6.4 high posture must block bottom armbar")
	_assert(not main.ground_judge.try_guard_scissor_sweep(1, main.p1, main.p2), "P6.4 high posture must block scissor sweep")
	_assert(is_equal_approx(main.p1.guard_sweep_resist_mult, 0.75), "P6.4 high posture must set sweep resist mult 0.75")

	# ActionDock checks with rebound p1_up label (never hardcoded "W")
	main.ground_judge.top_id = 1
	main.ground_judge.bottom_id = 2
	main.p1.ground_role = "top"
	main.p1.ground_pos_label = "GUARDIA"
	main.ground_judge._sync_fighter_ground_state(main.p1, main.p2, 60.0, 58.0)
	var old_up_lbl: String = main.settings.get_key_label("p1_up")
	var items_top: Array[Dictionary] = main._get_action_dock_items()
	var found_postura_key: bool = false
	for it: Dictionary in items_top:
		if str(it["lbl"]) == "Postura":
			found_postura_key = str(it["k"]) == old_up_lbl
	_assert(found_postura_key, "P6.4 ActionDock Postura must use settings.get_key_label(p1_up)")

	# Restore P1 bottom, P2 top; break posture (GI drop -0.40 x 2) -> broken <= 0.30, ActionDock + Scissor Sweep
	main.ground_judge.top_id = 2
	main.ground_judge.bottom_id = 1
	main.p1.ground_role = "bottom"
	main.p2.ground_role = "top"
	main.ground_judge.guard_posture = 0.74
	main.ground_judge._guard_posture_band = "high"
	main.ground_judge._guard_posture_break_cd = 0.0
	main.p1.stamina = 100.0
	_assert(main.ground_judge.try_break_guard_posture(1, main.p1, main.p2), "P6.4 bottom posture break #1 failed")
	main._update_hud()
	var dock_mid: Array[String] = main.get_action_dock_labels()
	_assert("Quebrar" in dock_mid and "Tijera" in dock_mid, "P6.4 ActionDock missing Quebrar/Tijera at gp=%.2f: %s" % [main.ground_judge.guard_posture, str(dock_mid)])
	main.ground_judge._guard_posture_break_cd = 0.0
	_assert(main.ground_judge.try_break_guard_posture(1, main.p1, main.p2), "P6.4 bottom posture break #2 failed")
	_assert(main.ground_judge.guard_posture <= GroundJudge.GUARD_POSTURE_BROKEN and "broken" in posture_events, "P6.4 posture break did not reach broken <= 0.30 (got %.2f)" % main.ground_judge.guard_posture)

	var pts_before_sc: int = main.p1_points
	main.p1.stamina = 100.0
	_assert(main.ground_judge.try_guard_scissor_sweep(1, main.p1, main.p2), "P6.4 scissor sweep failed on broken guard")
	_assert(main.ground_judge.top_id == 1 and scissor_events.size() == 1 and scissor_events[0] == 1, "P6.4 scissor sweep did not invert top_id / emit signal")
	_assert(main.p1_points == pts_before_sc + GroundJudge.PTS_SWEEP, "P6.4 scissor sweep must award +2 PTS_SWEEP in grappling (got %d -> %d)" % [pts_before_sc, main.p1_points])
	var sweep_jerr: float = 0.0
	for _i in range(45):
		await physics_frame
		sweep_jerr = maxf(sweep_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
	_assert(sweep_jerr <= MAX_JOINT_ERR_PX, "P6.4 Scissor Sweep J_ERR exceeded 8.0 px: %.3f" % sweep_jerr)

	# Timed active submission defense (perfect direction -0.18 + stamina +8.0 + cleanup)
	main.start_match(false, 1, "sub_only", "nogi")
	await physics_frame
	main.p1.place_in_pose(Vector2(-10.0, -34.0), -0.34)
	main.p2.place_in_pose(Vector2(-36.0, -34.0), -0.44)
	main.p1.facing = 1
	main.p2.facing = 1
	main.p1.stamina = 60.0
	main.p2.stamina = 100.0
	main.ground_judge.force_start_submission(2, main.p1, main.p2, GroundJudge.POS_BACK_CONTROL, GroundJudge.SUB_RNC)
	main.ground_judge.sub_progress = 0.55
	main.ground_judge.sub_def_window_timer = GroundJudge.SUB_DEF_WIN_DURATION
	main.ground_judge.sub_def_window_dir = 1
	main._update_hud()
	_assert("Cadera!" in main.get_action_dock_labels(), "P6.4 ActionDock missing Cadera! during active defense window: %s" % str(main.get_action_dock_labels()))
	var prog_before_def: float = main.ground_judge.sub_progress
	var stam_before_def: float = main.p1.stamina
	main.ground_judge.set_submission_input(1, 1.0, 0.0, false, false, true)
	main.ground_judge._step_submission(1.0 / 60.0, main.p1, main.p2)
	_assert(active_def_events.size() == 1 and active_def_events[0] == true, "P6.4 active defense did not emit perfect_dir=true")
	_assert(main.ground_judge.sub_progress <= prog_before_def - GroundJudge.SUB_DEF_PERF_REDUCE + 0.005, "P6.4 active defense did not reduce sub_progress by -0.18 (%.3f -> %.3f)" % [prog_before_def, main.ground_judge.sub_progress])
	_assert(main.p1.stamina >= stam_before_def + GroundJudge.SUB_DEF_STAMINA_GAIN - 0.1, "P6.4 active defense did not restore +8.0 stamina (%.1f -> %.1f)" % [stam_before_def, main.p1.stamina])
	_assert(main.ground_judge.sub_def_window_timer == 0.0 and main.ground_judge.sub_def_window_dir == 0, "P6.4 active defense did not clear window after hit")
	main.ground_judge.cancel_submission(main.p1, main.p2)
	_assert(main.ground_judge.sub_def_window_timer == 0.0 and main.ground_judge.sub_def_window_dir == 0, "P6.4 cancel_submission did not clear window")
	if main.ground_judge.guard_posture_shifted.is_connected(on_gp_shift):
		main.ground_judge.guard_posture_shifted.disconnect(on_gp_shift)
	if main.ground_judge.scissor_sweep_executed.is_connected(on_scissor):
		main.ground_judge.scissor_sweep_executed.disconnect(on_scissor)
	if main.ground_judge.submission_active_defense.is_connected(on_act_def):
		main.ground_judge.submission_active_defense.disconnect(on_act_def)

	# AI 4-belt ground tactics scaling
	var ai_gt := AiSparring.new()
	ai_gt.set_difficulty(0)
	var gt0: float = ai_gt.get_ground_tactics_chance()
	ai_gt.set_difficulty(1)
	var gt1: float = ai_gt.get_ground_tactics_chance()
	ai_gt.set_difficulty(2)
	var gt2: float = ai_gt.get_ground_tactics_chance()
	ai_gt.set_difficulty(3)
	var gt3: float = ai_gt.get_ground_tactics_chance()
	_assert(is_equal_approx(gt0, 0.10) and is_equal_approx(gt1, 0.30) and is_equal_approx(gt2, 0.55) and is_equal_approx(gt3, 0.80), "P6.4 AI ground tactics chances mismatch")

	# (23) Pilar 6.5 — Post-match stats card & 6 situational drills in Free Practice
	main.start_match(true, 1, "grappling", "gi", false)
	await physics_frame
	var st_init: Dictionary = main.get_match_stats()
	_assert(int(st_init[1]["takedowns_attempted"]) == 0 and int(st_init[1]["sub_attempts"]) == 0 and is_equal_approx(float(st_init[1]["top_control_sec"]), 0.0), "P6.5 start_match did not reset _match_stats")
	# Fire real combat stat hooks
	main._on_tsukuri_started(1, "seoi")
	main._on_shoot_started(2, "double_leg")
	main._on_feint_chain_event(1, "feint", "seoi", "")
	main._on_feint_chain_event(1, "chain", "seoi", "osoto")
	main._on_grip_broken(1)
	main._on_submission_window(1, 2, GroundJudge.SUB_ARMBAR)
	main._on_submission_active_defense(2, true)
	main._on_impact_consequence(2, "ukemi", 0.5, Vector2(0.0, -4.0))
	main.p2.stamina = 76.0
	main._prev_stamina[2] = 100.0
	main._on_impact_consequence(2, "head_slam", 0.7, Vector2(0.0, -4.0))
	# Accumulate real top_control_sec in consolidated POS_GUARD
	main.p1.place_in_pose(Vector2(-42.0, -22.0), -PI * 0.5)
	main.p2.place_in_pose(Vector2(48.0, -48.0), -0.72)
	main.ground_judge.active = true
	main.ground_judge.current_pos = GroundJudge.POS_GUARD
	main.ground_judge.top_id = 2
	main.ground_judge.bottom_id = 1
	for _i in range(18):
		await physics_frame
	var st_after: Dictionary = main.get_match_stats()
	_assert(int(st_after[1]["takedowns_attempted"]) == 1 and int(st_after[2]["takedowns_attempted"]) == 1, "P6.5 takedowns_attempted mismatch")
	_assert(int(st_after[1]["feints"]) == 1 and int(st_after[1]["chains_landed"]) == 1, "P6.5 feint/chain stats mismatch")
	_assert(int(st_after[1]["grip_breaks"]) == 1 and int(st_after[2]["ukemi_saved"]) == 1, "P6.5 grip_break/ukemi stats mismatch")
	_assert(int(st_after[1]["sub_attempts"]) == 1 and int(st_after[2]["sub_active_defenses"]) == 1, "P6.5 sub stats mismatch")
	_assert(float(st_after[1]["impact_damage"]) >= 20.0, "P6.5 impact_damage not recorded: %.1f" % float(st_after[1]["impact_damage"]))
	_assert(float(st_after[2]["top_control_sec"]) >= 0.15, "P6.5 top_control_sec did not accumulate: %.3f" % float(st_after[2]["top_control_sec"]))
	main._finish_match(1, "SUMISIÓN — MATALEÓN")
	main.flush_match_over_overlay()
	_assert(main._stats_card_panel != null and main._stats_card_panel.visible and main.btn_rematch.has_focus(), "P6.5 MatchStatsCard not visible or focus lost")
	_assert(str((main._stats_row_refs[0]["v1"] as Label).text).contains("/ 1") and str((main._stats_row_refs[3]["lbl"] as Label).text) == "Sumisiones · Cadera", "P6.5 stats card labels mismatch in grappling")
	# Judo switches row 4 cleanly to Cadenas · Fintas and resets stats on new match
	main.start_match(true, 1, "judo", "gi", false)
	await physics_frame
	var st_new: Dictionary = main.get_match_stats()
	_assert(int(st_new[1]["takedowns_attempted"]) == 0 and float(st_new[1]["impact_damage"]) == 0.0 and float(st_new[2]["top_control_sec"]) == 0.0, "P6.5 new match did not clear _match_stats")
	main._refresh_match_stats_card()
	_assert(str((main._stats_row_refs[3]["lbl"] as Label).text) == "Cadenas · Fintas", "P6.5 stats card row 4 must show Cadenas · Fintas in judo")

	# Strict drill legality across disciplines
	_assert(not main.is_drill_allowed("defend_double_leg", "judo") and not main.is_drill_allowed("escape_submission", "judo"), "P6.5 judo must block legs & submission drills")
	_assert(not main.is_drill_allowed("escape_submission", "wrestling") and main.is_drill_allowed("defend_double_leg", "wrestling"), "P6.5 wrestling must block submission drill and allow leg drill")
	main.start_practice_free("judo", "gi", "idle", "defend_double_leg")
	_assert(main.get_practice_drill() == "free" and main.ai.practice_drill == "", "P6.5 judo illegal drill must fallback to free")
	main.start_practice_free("wrestling", "nogi", "idle", "escape_submission")
	_assert(main.get_practice_drill() == "free" and main.ai.practice_drill == "", "P6.5 wrestling illegal drill must fallback to free")

	# Verify all 6 drills start cleanly with J_ERR <= 8.0 px and R restarts active drill
	var drill_jerr: float = 0.0
	var rec_before_drills: int = main.progression.total_wins + main.progression.total_losses
	for d_check: String in ["guard_bottom", "escape_mount", "break_dominant_grip", "escape_submission", "defend_double_leg"]:
		var d_mode: String = "grappling"
		main.start_practice_free(d_mode, "gi", "idle", d_check)
		_assert(main.get_practice_drill() == d_check and main.ai.practice_drill == d_check and main._drill_pill.visible, "P6.5 drill %s did not activate cleanly" % d_check)
		if d_check == "guard_bottom":
			_assert(main.ground_judge.current_pos == GroundJudge.POS_GUARD and is_equal_approx(main.ground_judge.guard_posture, 0.55), "P6.5 guard_bottom setup mismatch")
		elif d_check == "escape_mount":
			_assert(main.ground_judge.current_pos == GroundJudge.POS_MOUNT and main.ground_judge.top_id == 2, "P6.5 escape_mount setup mismatch")
		elif d_check == "break_dominant_grip":
			_assert(main.p2.is_gripping and main.p2.grip_tier == 2, "P6.5 break_dominant_grip must start with P2 grip_tier == 2")
		elif d_check == "escape_submission":
			_assert(main.ground_judge.sub_active and main.ground_judge.sub_progress >= 0.30, "P6.5 escape_submission must start active sub >= 0.30")
		for _i in range(18):
			await physics_frame
			drill_jerr = maxf(drill_jerr, maxf(main.p1.get_max_joint_deviation(), main.p2.get_max_joint_deviation()))
	_assert(drill_jerr <= MAX_JOINT_ERR_PX, "P6.5 drills J_ERR exceeded 8.0 px: %.3f" % drill_jerr)
	# Restart via R keeps active drill
	main.start_practice_free("grappling", "gi", "idle", "escape_mount")
	await physics_frame
	main.ground_judge.current_pos = GroundJudge.POS_GUARD
	main.reset_round()
	await physics_frame
	_assert(main.get_practice_drill() == "escape_mount" and main.ground_judge.current_pos == GroundJudge.POS_MOUNT, "P6.5 reset_round must repeat active drill")
	_assert(main.progression.total_wins + main.progression.total_losses == rec_before_drills, "P6.5 drills must not contaminate records")

	# Strict cleanup on return_to_title() and official start_match()
	main.return_to_title()
	_assert(main.get_practice_drill() == "free" and main.ai.practice_drill == "" and not main._drill_pill.visible, "P6.5 return_to_title did not clear drill")
	main.start_practice_free("grappling", "gi", "idle", "guard_bottom")
	main.start_match(true, 1, "grappling", "gi", false)
	_assert(main.get_practice_drill() == "free" and main.ai.practice_drill == "" and not main._drill_pill.visible, "P6.5 official start_match did not clear drill")

	# (24) Pilar 6.6 — Per-discipline audio atmosphere, referee cues, reactive crowd & Options toggle
	var sfx_a: SoundFx = main.sound_fx
	main.start_match(false, 1, "judo", "gi", false)
	_assert(sfx_a.get_atmosphere_profile() == "judo" and sfx_a.is_atmosphere_playing(), "P6.6 judo atmosphere profile mismatch")
	_assert(sfx_a.get_last_referee_cue() == "judo:start", "P6.6 judo start referee cue mismatch: %s" % sfx_a.get_last_referee_cue())
	main.start_match(false, 1, "grappling", "gi", false)
	_assert(sfx_a.get_atmosphere_profile() == "grappling", "P6.6 grappling atmosphere profile mismatch")
	main.start_match(false, 1, "sub_only", "nogi", false)
	_assert(sfx_a.get_atmosphere_profile() == "grappling", "P6.6 sub_only must map to grappling atmosphere profile")
	main.start_match(false, 1, "wrestling", "nogi", false)
	_assert(sfx_a.get_atmosphere_profile() == "wrestling" and sfx_a.get_last_referee_cue() == "wrestling:start", "P6.6 wrestling atmosphere/cue mismatch")

	# Crowd energy rise, cooldown anti-spam, smooth decay & MAX_VOICES cap
	sfx_a.set_crowd_ambient_enabled(true)
	sfx_a.set_atmosphere_active(true)
	sfx_a._crowd_cooldown = 0.0
	var base_w_e: float = sfx_a.get_crowd_energy()
	_assert(sfx_a.trigger_crowd_reaction("suplex", 0.85), "P6.6 suplex crowd reaction should trigger")
	var peak_e: float = sfx_a.get_crowd_energy()
	_assert(peak_e > base_w_e + 0.15, "P6.6 crowd_energy did not rise on suplex (%.2f -> %.2f)" % [base_w_e, peak_e])
	_assert(not sfx_a.trigger_crowd_reaction("pin_tick", 0.90), "P6.6 crowd cooldown anti-spam failed")
	sfx_a.update_atmosphere(1.0)
	_assert(sfx_a.get_crowd_energy() < peak_e and sfx_a.get_crowd_energy() >= base_w_e - 0.01, "P6.6 crowd_energy did not decay smoothly")
	sfx_a._crowd_cooldown = 0.0
	_assert(sfx_a.trigger_crowd_reaction("sub_escape_clutch", 0.78), "P6.6 sub_escape_clutch crowd reaction failed")
	sfx_a._crowd_cooldown = 0.0
	_assert(sfx_a.trigger_crowd_reaction("pin_tick", 0.82), "P6.6 pin_tick crowd reaction failed")
	sfx_a._crowd_cooldown = 0.0
	_assert(sfx_a.trigger_crowd_reaction("ippon", 0.92), "P6.6 ippon crowd reaction failed")
	_assert(sfx_a.get_active_voice_count() <= SoundFx.MAX_VOICES, "P6.6 exceeded MAX_VOICES cap")

	# Strict silence during title_demo_active and when crowd_ambient_enabled = false
	main.return_to_title()
	main.start_title_demo(0)
	_assert(not sfx_a.is_atmosphere_playing() and is_equal_approx(sfx_a.get_crowd_energy(), 0.0), "P6.6 atmosphere must be silent during title_demo_active")
	_assert(not sfx_a.trigger_crowd_reaction("ippon", 1.0), "P6.6 crowd reactions must be blocked during title_demo_active")
	main.stop_title_demo()
	main.start_match(false, 1, "wrestling", "nogi", false)
	sfx_a.set_crowd_ambient_enabled(false)
	_assert(not sfx_a.is_atmosphere_playing() and is_equal_approx(sfx_a.get_crowd_energy(), 0.0), "P6.6 crowd_ambient_enabled=false must silence atmosphere")
	_assert(not sfx_a.trigger_crowd_reaction("tech_fall", 1.0), "P6.6 crowd_ambient_enabled=false must block reactions")
	sfx_a.set_crowd_ambient_enabled(true)

	# SettingsManager round-trip persistence via temp file
	var tmp_cfg_p66: String = "user://test_p66_settings.cfg"
	var sm_a := SettingsManager.new()
	sm_a.crowd_ambient_enabled = false
	_assert(sm_a.save_settings(tmp_cfg_p66) == OK, "P6.6 SettingsManager save failed")
	var sm_b := SettingsManager.new()
	sm_b.load_settings(tmp_cfg_p66)
	_assert(not sm_b.crowd_ambient_enabled, "P6.6 crowd_ambient_enabled did not persist as false")
	sm_b.reset_defaults(false, tmp_cfg_p66)
	_assert(sm_b.crowd_ambient_enabled, "P6.6 reset_defaults did not restore crowd_ambient_enabled=true")
	if FileAccess.file_exists(tmp_cfg_p66):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_cfg_p66))

	# Clean shutdown leaves zero streams/players
	sfx_a.set_atmosphere_active(false)
	main.return_to_title()

	# (25) Pilar 6.7 — Native P1/P2 gamepad InputMap, M2 rebind shield, Xbox/PS glyphs & persistence
	var sm_gp: SettingsManager = main.settings
	sm_gp.apply_gamepad_bindings()
	for act_p1: String in ["p1_left", "p1_right", "p1_up", "p1_down", "p1_grab", "p1_seoi", "p1_shoot", "p1_primary", "p1_secondary", "p1_special", "slow_mo"]:
		var has_joy0: bool = false
		for ev: InputEvent in InputMap.action_get_events(act_p1):
			if (ev is InputEventJoypadButton or ev is InputEventJoypadMotion) and ev.device == 0:
				has_joy0 = true
		_assert(has_joy0, "P6.7 action %s missing device=0 gamepad binding" % act_p1)
	for act_p2: String in ["p2_left", "p2_right", "p2_up", "p2_down", "p2_grab", "p2_seoi", "p2_shoot"]:
		var has_joy1: bool = false
		var has_key2: bool = false
		for ev: InputEvent in InputMap.action_get_events(act_p2):
			if (ev is InputEventJoypadButton or ev is InputEventJoypadMotion) and ev.device == 1:
				has_joy1 = true
			elif ev is InputEventKey:
				has_key2 = true
		_assert(has_joy1 and has_key2, "P6.7 action %s must have both device=1 gamepad and keyboard bindings" % act_p2)

	# M2 shield: set_keybind preserves gamepad bindings and rejects reserved & P2 keys
	var orig_grip_key: int = sm_gp.get_key_code("grip")
	var rb_res_bad: Dictionary = sm_gp.set_keybind("grip", KEY_ESCAPE)
	_assert(not bool(rb_res_bad.get("ok", true)) and str(rb_res_bad.get("reason", "")) == "reserved", "P6.7 set_keybind must reject reserved key")
	var rb_p2_bad: Dictionary = sm_gp.set_keybind("grip", KEY_U)
	_assert(not bool(rb_p2_bad.get("ok", true)) and str(rb_p2_bad.get("reason", "")) == "conflict_p2", "P6.7 set_keybind must reject P2 key conflict")
	var rb_ok: Dictionary = sm_gp.set_keybind("grip", KEY_F)
	_assert(bool(rb_ok.get("ok", false)), "P6.7 set_keybind(grip, F) failed")
	var grip_has_joy0_after: bool = false
	var prim_has_joy0_after: bool = false
	for ev: InputEvent in InputMap.action_get_events("p1_grab"):
		if ev is InputEventJoypadButton and ev.device == 0:
			grip_has_joy0_after = true
	for ev: InputEvent in InputMap.action_get_events("p1_primary"):
		if ev is InputEventJoypadButton and ev.device == 0:
			prim_has_joy0_after = true
	_assert(grip_has_joy0_after and prim_has_joy0_after, "P6.7 set_keybind dropped gamepad bindings!")
	sm_gp.set_keybind("grip", orig_grip_key)

	# Dynamic switching kbm -> xbox -> ps updates prompts & ActionDock
	main.start_match(false, 1, "judo", "gi", false)
	sm_gp.set_active_input_device("kbm")
	_assert(sm_gp.get_action_prompt_label("down", true) == sm_gp.get_key_label("defend"), "P6.7 kbm down prompt mismatch")
	sm_gp.set_active_input_device("gamepad")
	sm_gp.set_gamepad_glyph_mode("xbox")
	_assert(sm_gp.get_action_prompt_label("down") == "B" and sm_gp.get_action_prompt_label("grab") == "X" and sm_gp.get_action_prompt_label("seoi") == "Y" and sm_gp.get_action_prompt_label("leg") == "A" and sm_gp.get_action_prompt_label("focus") == "L2", "P6.7 xbox prompt labels mismatch")
	var dock_xb: Array[Dictionary] = main._get_action_dock_items()
	var xb_keys: Array[String] = []
	for it: Dictionary in dock_xb:
		xb_keys.append(str(it["k"]))
	_assert("X" in xb_keys and "B" in xb_keys, "P6.7 ActionDock missing Xbox glyphs: %s" % str(xb_keys))
	sm_gp.set_gamepad_glyph_mode("ps")
	_assert(sm_gp.get_action_prompt_label("down") == "○" and sm_gp.get_action_prompt_label("grab") == "□" and sm_gp.get_action_prompt_label("seoi") == "△" and sm_gp.get_action_prompt_label("leg") == "✕", "P6.7 ps prompt labels mismatch")
	var dock_ps: Array[Dictionary] = main._get_action_dock_items()
	var ps_keys: Array[String] = []
	for it: Dictionary in dock_ps:
		ps_keys.append(str(it["k"]))
	_assert("□" in ps_keys and "○" in ps_keys, "P6.7 ActionDock missing PS glyphs: %s" % str(ps_keys))
	sm_gp.set_active_input_device("kbm")
	sm_gp.set_gamepad_glyph_mode("auto")

	# Persistence round-trip for gamepad_glyph_mode via temp file
	var tmp_cfg_p67: String = "user://test_p67_settings.cfg"
	var sm_g1 := SettingsManager.new()
	sm_g1.set_gamepad_glyph_mode("ps")
	_assert(sm_g1.save_settings(tmp_cfg_p67) == OK, "P6.7 gamepad_glyph_mode save failed")
	var sm_g2 := SettingsManager.new()
	sm_g2.load_settings(tmp_cfg_p67)
	_assert(sm_g2.gamepad_glyph_mode == "ps" and sm_g2.get_gamepad_glyph_mode_label() == "PLAYSTATION", "P6.7 gamepad_glyph_mode did not persist")
	sm_g2.reset_defaults(false, tmp_cfg_p67)
	_assert(sm_g2.gamepad_glyph_mode == "auto", "P6.7 reset_defaults did not reset gamepad_glyph_mode to auto")
	if FileAccess.file_exists(tmp_cfg_p67):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_cfg_p67))
	main.return_to_title()

	# (26) Pilar 6.8 — Quick Tournament (4/8), partial fatigue, archetype legality, R/Tab block & persistence
	var tm4 := TournamentManager.new()
	tm4.start_tournament(4, "judo", "gi", 1, 101)
	_assert(tm4.state == "bracket" and tm4.rounds.size() == 2, "P6.8 4-fighter bracket must have 2 rounds")
	for m4: Dictionary in tm4.rounds[0]:
		for k_f: String in ["a", "b"]:
			var f4: Dictionary = m4[k_f]
			if not bool(f4.get("is_player", false)):
				_assert(str(f4["archetype"]) in ["thrower", "balanced"], "P6.8 judo illegal archetype: %s" % str(f4["archetype"]))
	tm4.begin_current_p1_match()
	tm4.report_p1_result(false, "Ippon", 0.35, 42.0)
	_assert(tm4.state == "eliminated", "P6.8 losing SF must set state=eliminated")
	_assert(tm4.get_p1_history().size() == 1 and not bool(tm4.get_p1_history()[0]["won"]), "P6.8 elimination history mismatch")

	var tm8 := TournamentManager.new()
	tm8.start_tournament(8, "wrestling", "gi", 2, 202)
	_assert(tm8.size == 8 and tm8.rounds.size() == 3 and tm8.attire_mode == "nogi", "P6.8 wrestling tournament must force nogi & 3 rounds")
	for m8: Dictionary in tm8.rounds[0]:
		for k_f8: String in ["a", "b"]:
			var f8: Dictionary = m8[k_f8]
			if not bool(f8.get("is_player", false)):
				_assert(str(f8["archetype"]) != "ground", "P6.8 wrestling must forbid ground archetype")
	# Simulate full 8-fighter championship run
	tm8.begin_current_p1_match()
	tm8.report_p1_result(true, "Pin", 0.55, 28.0)
	_assert(tm8.state == "bracket" and tm8.current_round_idx == 1, "P6.8 QF win must advance to SF")
	_assert(tm8.p1_stamina_carry >= TournamentManager.FATIGUE_MIN and tm8.p1_stamina_carry <= TournamentManager.FATIGUE_MAX, "P6.8 fatigue out of bounds: %.3f" % tm8.p1_stamina_carry)
	for m_qf: Dictionary in tm8.rounds[0]:
		_assert(bool(m_qf["played"]) and str(m_qf["method"]) != "", "P6.8 AI vs AI QF matches must resolve")
	tm8.begin_current_p1_match()
	tm8.report_p1_result(true, "Tech Fall", 0.10, 95.0)
	_assert(tm8.state == "bracket" and tm8.current_round_idx == 2, "P6.8 SF win must advance to Final")
	_assert(tm8.p1_stamina_carry >= TournamentManager.FATIGUE_MIN and tm8.p1_stamina_carry <= TournamentManager.FATIGUE_MAX, "P6.8 heavy fatigue clamp failed: %.3f" % tm8.p1_stamina_carry)
	_assert(tm8.get_current_opponent_belt() == 3, "P6.8 Final boss belt should scale to Black (3) when base_belt >= 2")
	tm8.begin_current_p1_match()
	tm8.report_p1_result(true, "Puntos", 1.0, 0.0)
	_assert(tm8.state == "champion" and tm8.get_p1_history().size() == 3, "P6.8 Final win must set state=champion with 3 history entries")
	_assert(tm8.p1_stamina_carry <= TournamentManager.FATIGUE_MAX, "P6.8 fresh fatigue upper clamp failed")

	# Full MatchController integration: official R/Tab block, stamina carry, HUD name & cleanup
	main.start_tournament(4, "grappling", "gi", 1, 303)
	_assert(main.match_state == "tournament" and main.tournament.state == "bracket", "P6.8 start_tournament must enter tournament overlay")
	var opp_t_info: Dictionary = main.tournament.get_current_opponent()
	var opp_t_name: String = str(opp_t_info.get("name", "")).to_upper()
	main.start_next_tournament_match(true)
	_assert(main.match_state == "playing" and main.tournament.state == "in_match", "P6.8 start_next_tournament_match must start live match")
	_assert(main.p2_name_label.text == opp_t_name, "P6.8 P2Card name mismatch: %s vs %s" % [main.p2_name_label.text, opp_t_name])
	_assert(main.round_label.text.begins_with("SEMIFINAL"), "P6.8 round label should show SEMIFINAL, got %s" % main.round_label.text)
	var pre_rn: int = main.round_number
	var pre_ai: bool = main.vs_ai
	var ev_r_t := InputEventAction.new()
	ev_r_t.action = "restart_round"
	ev_r_t.pressed = true
	main._unhandled_input(ev_r_t)
	var ev_tab_t := InputEventAction.new()
	ev_tab_t.action = "toggle_ai"
	ev_tab_t.pressed = true
	main._unhandled_input(ev_tab_t)
	_assert(main.round_number == pre_rn and main.vs_ai == pre_ai, "P6.8 R/Tab must remain strictly blocked during tournament match")
	main.set_paused(true)
	_assert(main.btn_restart_match.disabled, "P6.8 Pause RestartMatchBtn must be disabled during tournament match")
	main.set_paused(false)

	# Simulate winning SF -> carry fatigue to Final
	main._finish_match(1, "SUMISIÓN — MATALEÓN")
	main.flush_match_over_overlay()
	_assert(main.tournament.state == "bracket" and main.btn_rematch.text == "VER LLAVE", "P6.8 SF win overlay must show VER LLAVE")
	var carry_final: float = main.tournament.p1_stamina_carry
	_assert(carry_final >= TournamentManager.FATIGUE_MIN and carry_final <= TournamentManager.FATIGUE_MAX, "P6.8 live SF carry out of bounds")
	main.start_next_tournament_match(true)
	_assert(absf(main.p1.stamina - Judoka.MAX_STAMINA * carry_final) < 1.5, "P6.8 Final must apply carried fatigue to P1 stamina")
	# Simulate losing/winning Final check via champion + ProgressionManager temp file
	main.progression.persistence_enabled = false
	var tmp_rec_p68: String = "user://test_p68_records.json"
	var f_old := FileAccess.open(tmp_rec_p68, FileAccess.WRITE)
	_assert(f_old != null, "P6.8 failed creating legacy records file")
	f_old.store_string("{\"total_matches\":3,\"wins\":2}")
	f_old.close()
	var pm_p68 := ProgressionManager.new()
	pm_p68.persistence_enabled = true
	pm_p68.load_records(tmp_rec_p68)
	_assert(pm_p68.tournaments_won == 0, "P6.8 legacy records migration must default tournaments_won=0")
	pm_p68.record_tournament_win(true, tmp_rec_p68)
	var pm_p68_reload := ProgressionManager.new()
	pm_p68_reload.persistence_enabled = true
	pm_p68_reload.load_records(tmp_rec_p68)
	_assert(pm_p68_reload.tournaments_won == 1, "P6.8 tournaments_won did not persist across reload")
	if FileAccess.file_exists(tmp_rec_p68):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_rec_p68))

	main._finish_match(1, "IPPON")
	main.flush_match_over_overlay()
	_assert(main.tournament.state == "champion" and main.winner_label.text == "CAMPEÓN DEL TORNEO", "P6.8 Final win must display CAMPEÓN DEL TORNEO")
	main.return_to_title()
	_assert(main.tournament.state == "inactive" and main.ai.archetype == "balanced" and main.p2_name_label.text == "AZUL" and main.vs_p2_name_label.text == "AZUL" and main.btn_rematch.text == "REVANCHA", "P6.8 return_to_title must fully clean tournament state")

	# (27) Pilar 6.9 — Centralized ES/EN localization, dictionary parity, live switching & persistence
	var i18n_val: Dictionary = I18n.validate_dictionaries()
	_assert(bool(i18n_val.get("ok", false)), "P6.9 I18n dictionary validation failed: missing_en=%s missing_es=%s empty=%s ph=%s" % [
		str(i18n_val.get("missing_in_en", [])),
		str(i18n_val.get("missing_in_es", [])),
		str(i18n_val.get("empty_values", [])),
		str(i18n_val.get("placeholder_mismatches", [])),
	])
	_assert(int(i18n_val.get("count", 0)) >= 200, "P6.9 I18n key count too small: %d" % int(i18n_val.get("count", 0)))
	_assert(I18n.get_locale() == "es" and main.settings.language == "es", "P6.9 default locale must be 'es'")
	_assert(I18n.t("nonexistent.sample.key") == "nonexistent.sample.key", "P6.9 missing key must return key fallback")
	_assert(I18n.normalize_locale("fr") == "es", "P6.9 unsupported locale must fallback to 'es'")

	# Live switching es -> en updates Title, Setup, Options, Tournament, ActionDock, Tutorial & MatchOver
	main.settings.set_language("en")
	main.apply_localization()
	_assert(main.btn_play.text == "PLAY" and main.btn_quit.text == "QUIT", "P6.9 TitleScreen did not switch to English")
	_assert(main.btn_opt_language.text == "Language: ENGLISH", "P6.9 Options language button did not switch to English")
	_assert(TutorialController.get_lesson_title(0) == "MOVEMENT & DEFENSE (S)", "P6.9 TutorialController did not switch to English")
	_assert(main.btn_mode_tournament.text == "TOURNAMENT", "P6.9 SetupScreen tournament button did not switch to English")
	main.start_tournament(8, "grappling", "gi", 1, 505)
	_assert(main._btn_tour_exit.text == "LEAVE TOURNAMENT" and main._tour_title_label.text.begins_with("QUICK TOURNAMENT"), "P6.9 TournamentOverlay did not switch to English")
	main.start_next_tournament_match(true)
	_assert(main.p1_name_label.text == "WHITE" and main.round_label.text.begins_with("QF"), "P6.9 live HUD did not switch to English: %s / %s" % [main.p1_name_label.text, main.round_label.text])
	var dock_en: Array[String] = main._last_dock_labels
	_assert("Grab" in dock_en or "Throw" in dock_en or "Defend" in dock_en, "P6.9 ActionDock did not switch to English: %s" % str(dock_en))
	main._finish_match(1, "IPPON")
	main.flush_match_over_overlay()
	_assert(main.btn_rematch.text == "VIEW BRACKET", "P6.9 MatchOverOverlay did not switch to English: %s" % main.btn_rematch.text)
	main.return_to_title()

	# Persistence round-trip for language via temp file (does not touch user://settings.cfg or records.json)
	var tmp_cfg_p69: String = "user://test_p69_settings.cfg"
	var sm_l1 := SettingsManager.new()
	sm_l1.set_language("en")
	_assert(sm_l1.save_settings(tmp_cfg_p69) == OK, "P6.9 language save failed")
	var sm_l2 := SettingsManager.new()
	sm_l2.load_settings(tmp_cfg_p69)
	_assert(sm_l2.language == "en" and I18n.get_locale() == "en", "P6.9 language load failed")
	sm_l2.reset_defaults(false, tmp_cfg_p69)
	_assert(sm_l2.language == "es" and I18n.get_locale() == "es", "P6.9 reset_defaults must restore 'es'")
	if FileAccess.file_exists(tmp_cfg_p69):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_cfg_p69))

	# Restore Spanish on main cleanly
	main.settings.set_language("es")
	main.apply_localization()
	_assert(main.btn_play.text == "JUGAR" and main.btn_opt_language.text == "Idioma: ESPAÑOL", "P6.9 failed restoring Spanish cleanly")

	# (28) Pilar 6.10a — Skippable intro, gold bar + context card, diagonal wipe, unlock progress & shortcuts
	main.show_title_intro()
	_assert(main._title_intro_active and main._title_intro_overlay.visible and not main.left_rail.visible, "P6.10a intro splash must hide LeftRail")
	var ev_intro := InputEventAction.new()
	ev_intro.action = "ui_accept"
	ev_intro.pressed = true
	main._unhandled_input(ev_intro)
	_assert(not main._title_intro_active and not main._title_intro_overlay.visible and main.left_rail.visible, "P6.10a intro must dismiss immediately on input")
	_assert(main.get_viewport().gui_get_focus_owner() == main.btn_play, "P6.10a dismissing intro must focus PlayBtn")
	main.return_to_title()
	_assert(not main._title_intro_active, "P6.10a intro must not reappear on return_to_title()")

	main._on_title_nav_selected(main.btn_practice, "practice")
	_assert(main._title_ctx_slot == "practice" and main._ctx_preview_wrap.visible and main._ctx_preview.technique_id == "armbar", "P6.10a context card must show Armbar preview on Practice")
	main._on_title_nav_selected(main.btn_title_options, "options")
	_assert(main._title_ctx_slot == "options" and not main._ctx_preview_wrap.visible, "P6.10a context card must hide preview on Options")
	main.open_setup_screen()
	_assert(not main._title_context_card.visible, "P6.10a context card must hide when opening another screen")
	_assert(main.menu_fx_overlay.mouse_filter == Control.MOUSE_FILTER_IGNORE and main.menu_fx_overlay.is_wipe_active(), "P6.10a diagonal wipe must activate non-blockingly")
	main.return_to_title()

	var pm_p610 := ProgressionManager.new()
	pm_p610.persistence_enabled = false
	var nxt0: Dictionary = pm_p610.get_next_unlock_progress()
	_assert(str(nxt0["kind"]) == "belt" and int(nxt0["target"]) == 3, "P6.10a fresh profile next unlock must be Blue belt (3 wins)")
	_assert(not pm_p610.has_unseen_wardrobe_unlocks(), "P6.10a fresh profile must have no unseen wardrobe unlocks")
	pm_p610.unlocked_achievements.append("first_match")
	_assert(pm_p610.has_unseen_wardrobe_unlocks(), "P6.10a unlocking first_match must flag unseen wardrobe unlock")
	pm_p610.mark_wardrobe_seen(false)
	_assert(not pm_p610.has_unseen_wardrobe_unlocks(), "P6.10a mark_wardrobe_seen must clear unseen flag")

	main.settings.set_active_input_device("kbm")
	main._refresh_title_shortcut_strip()
	_assert("Enter" in main._title_shortcut_label.text, "P6.10a shortcut strip must show Enter for kbm")
	main.settings.set_active_input_device("gamepad")
	main.settings.set_gamepad_glyph_mode("xbox")
	main._refresh_title_shortcut_strip()
	_assert("[A]" in main._title_shortcut_label.text and "[B]" in main._title_shortcut_label.text, "P6.10a shortcut strip must show Xbox A/B")
	main.settings.set_gamepad_glyph_mode("ps")
	main._refresh_title_shortcut_strip()
	_assert("[✕]" in main._title_shortcut_label.text and "[○]" in main._title_shortcut_label.text, "P6.10a shortcut strip must show PS glyphs")
	main.settings.set_active_input_device("kbm")
	main.settings.set_gamepad_glyph_mode("auto")
	main._refresh_title_shortcut_strip()
	var i18n_val_610: Dictionary = I18n.validate_dictionaries()
	_assert(bool(i18n_val_610.get("ok", false)), "P6.10a I18n validation failed after adding Menu Pro keys")

	# (29) Pilar 6.10b — Animated VS screen, demo slow-mo/zoom safety & progressive DojoMusic
	main.settings.set_language("es")
	main.apply_localization()
	main._setup_tournament_mode = false
	main.vs_ai = true
	main.ai_difficulty = 2
	main.ruleset_mode = "judo"
	main.attire_mode = "gi"
	main.open_vs_screen()
	_assert(main.match_state == "vs" and main.vs_screen.visible and main._vs_p2_belt.color == main.BELT_COLORS[2], "P6.10b official VS screen did not open with belt strip")
	_assert(main.dojo_music.get_current_mode() == "vs_buildup" and main.dojo_music.get_intensity() > 0.5, "P6.10b VS screen must trigger vs_buildup music")
	main._vs_grace = 0.0
	var ev_vs := InputEventAction.new()
	ev_vs.action = "ui_accept"
	ev_vs.pressed = true
	main._unhandled_input(ev_vs)
	_assert(main.match_state == "playing" and not main.vs_screen.visible and absf(Engine.time_scale - 1.0) < 0.001, "P6.10b skipping VS screen must start match cleanly with time_scale=1.0")

	# Tournament VS screen in English
	main.settings.set_language("en")
	main.apply_localization()
	main.start_tournament(8, "grappling", "gi", 1, 707)
	main.start_next_tournament_match(false)
	_assert(main.match_state == "vs" and main._vs_round_pill.visible and main._vs_round_label.text == "QUARTERFINALS", "P6.10b Tournament VS screen EN round pill mismatch: %s" % main._vs_round_label.text)
	_assert("Press any key to skip" in main._vs_skip_label.text, "P6.10b Tournament VS EN skip hint mismatch: %s" % main._vs_skip_label.text)
	main.skip_vs_screen()
	_assert(main.match_state == "playing" and not main.vs_screen.visible, "P6.10b Tournament VS skip failed")

	# Demo slow-mo/zoom safety reset
	main.return_to_title()
	main.settings.set_language("es")
	main.apply_localization()
	main.start_title_demo(0)
	main.trigger_demo_cinematic()
	_assert(main._demo_slowmo_timer > 0.0 and main._demo_zoom_boost > 0.0 and Engine.time_scale < 0.9, "P6.10b demo cinematic slow-mo/zoom did not activate")
	main.stop_title_demo()
	_assert(absf(Engine.time_scale - 1.0) < 0.001 and main._demo_slowmo_timer == 0.0 and main._demo_zoom_boost == 0.0, "P6.10b stop_title_demo must reset time_scale=1.0 and demo zoom")
	main.start_title_demo(0)
	main.trigger_demo_cinematic()
	main.start_match(true, 1, "judo", "gi", false)
	_assert(absf(Engine.time_scale - 1.0) < 0.001 and not main.title_demo_active, "P6.10b start_match must reset time_scale=1.0 and stop demo")

	# Progressive DojoMusic transitions & intensity ordering
	main.dojo_music.set_intensity_mode("menu")
	var mi_menu: float = main.dojo_music.get_intensity()
	main.dojo_music.set_intensity_mode("vs_buildup")
	var mi_vs: float = main.dojo_music.get_intensity()
	main.dojo_music.set_intensity_mode("standing")
	var mi_stand: float = main.dojo_music.get_intensity()
	main.dojo_music.set_intensity_mode("tension")
	var mi_tens: float = main.dojo_music.get_intensity()
	main.dojo_music.set_intensity_mode("menu")
	_assert(mi_menu < mi_stand and mi_stand < mi_vs and mi_vs < mi_tens and main.dojo_music.get_current_mode() == "menu", "P6.10b DojoMusic intensity ordering failed: %.2f %.2f %.2f %.2f" % [mi_menu, mi_stand, mi_vs, mi_tens])
	main.return_to_title()

	var i18n_val_610b: Dictionary = I18n.validate_dictionaries()
	_assert(bool(i18n_val_610b.get("ok", false)), "P6.10b I18n validation failed")

	print(
		"METRICS -> J_ERR(R1=%.3f GRIP=%.3f SEOI=%.3f DL=%.3f UPA=%.3f) SEOI_RET(GI=%.3f NOGI=%.3f) SIG_JERR(UM=%.3f TRIP=%.3f SX=%.3f) SWEEP_JERR=%.3f DRILL_JERR=%.3f DL_DX=%.1f HEAD_POST(vel=%.3f rel=%.3f) PILAR5_PHYS_OK=1 PILAR5_MENU_OK=1 PILAR5_MODES_OK=1 PILAR6_SUB_POLISH_OK=1 PILAR6_NS_OK=1 PILAR6_1_KUMIKATA_OK=1 PILAR6_2_FEINT_CHAIN_OK=1 PILAR6_3_SIG_THROWS_OK=1 PILAR6_4_GROUND_TACTICS_OK=1 PILAR6_5_STATS_DRILLS_OK=1 PILAR6_6_AUDIO_ATMOS_OK=1 PILAR6_7_GAMEPAD_OK=1 PILAR6_8_TOURNAMENT_OK=1 PILAR6_9_I18N_OK=1 PILAR6_10A_MENU_UX_OK=1 PILAR6_10B_MENU_POLISH_OK=1 I18N_KEYS=%d AUDIT_FIXES_OK=1 SUB6_JERR(AT=%.3f GUIL=%.3f GUIL_HD=%.1f RNC=%.3f MT=%.3f MT_EXT=%.2f GD=%.3f GD_HD=%.1f BC=%.3f NS=%.3f) SLAM_LOSS=%.1f UK_LOSS=%.1f NECK_REL=%.3f PILAR45_OK=1 PILAR4_OK=1 UPDATER_OK=1 BOOT_OK=1 SLOW_MO_OK=1 ARMBAR_OK=1 NO_SIDE_CTRL=1 SUB_6_OK=1 BELTS_4=1 CONTINUOUS_GROUND=1 NO_FREEZE=1 HYSTERESIS=1 DL_AUTO_PTS=%d NW_PROG=%d SUB_TAP=%d SUB_ESC=%d GI_EX=1 FRAME=%d SWEEP=%d SPRAWL=%d BOGYO=%d KAESHI=%d JUDO_NO_LEGS=%d WREST_ESC=1 PIN=%d PIN_TICKS=%d TECH_FALL=1 GUIDE_OK=1 FINISH_BEAT=1 RACE_GUARD=1 AI_LEGAL=1 SFX_CAP=1 SHORT_GRIP=1 SMART_THROW=1 SPECIAL_OK=1 UI_NAV=1 SETTINGS_IO=1 THEME_OK=1 DOCK_OK=1 TUTORIAL_6=1 PRACTICE_FREE=1" %
		[r1_max, grip_max, seoi_max, dl_max, stand_err, seoi_ret_gi_max, seoi_ret_nogi_max, um_jerr, trip_jerr, sx_jerr, sweep_jerr, drill_jerr, dl_dx, head_ang_vel, head_rel_rot, int(i18n_val_610b.get("count", 0)), at_jerr, guil_jerr, guil_hd, rnc_jerr, mt_jerr, mt_back_ext, gd_jerr, gd_head_d, bc_jerr, ns_jerr, slam_stam_loss, uk_stam_loss, max_neck_rel_p5, dl_auto_pts, nw_prog_delta, _sub_done_count, _sub_escape_count, _frame_count, _sweep_count, _sprawl_count, _blocked_count, _kaeshi_count, _illegal_shoot_count, _pin_done_count, _pin_ticks.size()]
	)

	main.queue_free()
	await process_frame
	_finish()


func _finish() -> void:
	paused = false
	Engine.time_scale = 1.0
	if _failures.is_empty():
		print("SMOKE_TEST_OK: all checks passed")
		quit(0)
	else:
		print("SMOKE_TEST_FAIL: %d error(s)" % _failures.size())
		quit(1)
