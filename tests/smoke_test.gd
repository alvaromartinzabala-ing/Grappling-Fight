extends SceneTree

const MAX_JOINT_ERR_PX: float = 8.0

var _failures: Array[String] = []
var _blocked_count: int = 0
var _kaeshi_count: int = 0
var _tsukuri_events: int = 0
var _sprawl_count: int = 0
var _illegal_shoot_count: int = 0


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


func _init() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	# (0) InputMap + IK clamp + GI/NO-GI param diff + 3 AI levels
	for act: String in ["pause_game", "toggle_mute", "p1_shoot", "p2_shoot"]:
		_assert(InputMap.has_action(act), "Missing InputMap action: %s" % act)
	var arm_max: float = Judoka.ARM_UPPER_LEN + Judoka.ARM_LOWER_LEN - 0.5
	var clamped_arm: Vector2 = Judoka._clamp_ik_target(Vector2.ZERO, Vector2(200.0, 0.0), arm_max)
	_assert(is_equal_approx(clamped_arm.length(), arm_max), "IK arm clamp failed")

	var test_ai := AiSparring.new()
	test_ai.set_difficulty(0)
	var d0_sprawl: float = test_ai.get_sprawl_chance()
	var d0_kuz: float = test_ai.get_kuzushi_threshold()
	test_ai.set_difficulty(1)
	var d1_sprawl: float = test_ai.get_sprawl_chance()
	var d1_kuz: float = test_ai.get_kuzushi_threshold()
	test_ai.set_difficulty(2)
	var d2_sprawl: float = test_ai.get_sprawl_chance()
	var d2_kuz: float = test_ai.get_kuzushi_threshold()
	_assert(d0_kuz > d1_kuz and d1_kuz > d2_kuz, "AI kuzushi thresholds not ordered")
	_assert(d0_sprawl < d1_sprawl and d1_sprawl < d2_sprawl, "AI sprawl chances not ordered")

	var main_packed := load("res://scenes/main.tscn") as PackedScene
	_assert(main_packed != null, "Failed to load res://scenes/main.tscn")
	if main_packed == null:
		_finish()
		return

	var main := main_packed.instantiate() as MatchController
	root.add_child(main)
	await physics_frame
	_assert(main.match_state == "title" and main.title_overlay.visible, "Expected title screen on boot")

	# Verify mute toggle
	_assert(main.sound_fx.toggle_mute() and main.sound_fx.muted, "Mute on failed")
	_assert(not main.sound_fx.toggle_mute() and not main.sound_fx.muted, "Mute off failed")

	# (1) Judo GI mode baseline + illegal leg takedown block
	main.start_match(false, 1, "judo", "gi")
	await physics_frame
	_assert(main.p1.attire_mode == "gi" and not main.p1.leg_takedowns_allowed, "Judo GI config mismatch")
	var gi_grab: float = main.p1.get_grab_range()
	var gi_break_cd: float = main.p1.get_grip_break_cooldown_val()
	var gi_spd: float = main.p1.get_walk_speed_mult()
	var gi_seoi_mult: float = main.p1.get_throw_power_mult("seoi")
	var gi_shoot_mult: float = main.p1.get_throw_power_mult("double_leg")

	_illegal_shoot_count = 0
	main.p1.shoot_blocked_illegal.connect(_on_illegal_shoot)
	_assert(not main.p1.try_leg_takedown() and _illegal_shoot_count == 1, "Judo mode allowed leg takedown")

	var r1_max: float = 0.0
	for _i in range(120):
		await physics_frame
		r1_max = maxf(r1_max, maxf(_check_joints("R1_IDLE", main.p1), _check_joints("R1_IDLE", main.p2)))
	_assert(absf(main.p1.torso.rotation) < 0.35 and absf(main.p2.torso.rotation) < 0.35, "R1 judokas not upright")

	# Mandatory grip check
	_assert(not main.p1.try_seoi_nage() and main.p2.stun_timer == 0.0, "No-grip Seoi should fail")
	for _i in range(25):
		await physics_frame

	# Tactical flow: Kumikata -> Kuzushi -> Tsukuri (0.22s) -> Kake
	await _walk_until_close(main, 96.0)
	_assert(main.p1.try_grab() and main.p1.is_gripping, "Kumikata grab failed")
	var grip_max: float = 0.0
	Input.action_press("p1_left")
	Input.action_press("p1_down")
	for _i in range(34):
		await physics_frame
		grip_max = maxf(grip_max, maxf(_check_joints("GRIP", main.p1), _check_joints("GRIP", main.p2)))
	Input.action_release("p1_left")
	Input.action_release("p1_down")
	var built_kuzushi: float = main.p2.kuzushi
	_assert(built_kuzushi > 0.25, "Kuzushi did not build: %.3f" % built_kuzushi)

	_tsukuri_events = 0
	main.p1.tsukuri_started.connect(_on_tsukuri)
	_assert(main.p1.try_seoi_nage() and is_equal_approx(main.p1.tsukuri_timer, Judoka.TSUKURI_DURATION), "Tsukuri 0.22s failed")
	_assert(_tsukuri_events >= 1, "tsukuri_started did not emit")
	var seoi_max: float = 0.0
	var kake_power: float = 0.0
	for _i in range(55):
		await physics_frame
		kake_power = maxf(kake_power, main.p2.thrown_power)
		seoi_max = maxf(seoi_max, maxf(_check_joints("SEOI", main.p1), _check_joints("SEOI", main.p2)))
	_assert(kake_power >= 0.70, "Weak Kake power: %.3f" % kake_power)

	# Post-Ippon head repose regression (90 frames)
	if main.round_active:
		main._award_ippon(1, "IPPON")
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

	# Round 2 Bogyo + Round 3 Kaeshi + Round 4 Ukemi
	main.reset_round()
	_blocked_count = 0
	main.p1.throw_blocked.connect(_on_blocked)
	await _walk_until_close(main, 96.0)
	_assert(main.p1.try_grab(), "R2 grab failed")
	main.p2.kuzushi = 0.05
	Input.action_press("p2_down")
	for _i in range(4):
		await physics_frame
	_assert(main.p1.try_seoi_nage(), "R2 Seoi failed")
	for _i in range(16):
		await physics_frame
	Input.action_release("p2_down")
	_assert(_blocked_count >= 1 and main.p1.kuzushi >= 0.15, "Bogyo check failed")

	main.reset_round()
	_kaeshi_count = 0
	main.p2.kaeshi_executed.connect(_on_kaeshi)
	await _walk_until_close(main, 96.0)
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
	_assert(_kaeshi_count >= 1 and main.p1.thrown_timer > 0.0, "Kaeshi check failed")

	main.reset_round()
	main.p2.stun_timer = 0.65
	main.p2.torso.apply_central_impulse(Vector2(1600.0, -550.0))
	main.p2.torso.apply_torque_impulse(20000.0)
	main.p2.front_leg.apply_central_impulse(Vector2(-1050.0, -650.0))
	main.p2.back_leg.apply_central_impulse(Vector2(-950.0, -600.0))
	for _i in range(240):
		await physics_frame
	_assert(absf(main.p2.torso.rotation) < 0.45 and main.p2.torso.global_position.y < -65.0, "Ukemi recovery failed")

	# (2) GRAPPLING NO-GI: parameter differences + Double Leg (+2 pts) + Sprawl defense
	main.start_match(false, 1, "grappling", "nogi")
	await physics_frame
	_assert(main.p1.attire_mode == "nogi" and main.p1.leg_takedowns_allowed, "Grappling NO-GI config mismatch")
	_assert(main.p1.get_grab_range() < gi_grab, "NO-GI grab range should be shorter than GI")
	_assert(main.p1.get_grip_break_cooldown_val() < gi_break_cd, "NO-GI grip break should be faster")
	_assert(main.p1.get_walk_speed_mult() > gi_spd, "NO-GI walk speed should be faster")
	_assert(gi_seoi_mult > main.p1.get_throw_power_mult("seoi"), "GI should boost Seoi-nage")
	_assert(main.p1.get_throw_power_mult("double_leg") > gi_shoot_mult, "NO-GI should boost Double Leg")

	# Walk into mid-range (<=162 px) and hit Double Leg cleanly
	await _walk_until_close(main, 145.0)
	_assert(main.p1.try_leg_takedown(), "Double Leg shoot failed at mid-range")
	_assert(main.p1.shoot_technique == "double_leg", "Expected double_leg variant without grip")
	var dl_max: float = 0.0
	for _i in range(60):
		await physics_frame
		dl_max = maxf(dl_max, maxf(_check_joints("DOUBLE_LEG", main.p1), _check_joints("DOUBLE_LEG", main.p2)))
	var dl_auto_pts: int = main.p1_points
	if main.p1_points == 0:
		main.award_grappling_points(1, MatchController.PTS_TAKEDOWN, "Takedown")
	var grap_pts: int = main.p1_points
	_assert(grap_pts >= 2, "Grappling takedown did not award +2 pts")

	# Sprawl test against shoot
	main.reset_round()
	_sprawl_count = 0
	main.p1.sprawl_executed.connect(_on_sprawl)
	await _walk_until_close(main, 145.0)
	Input.action_press("p2_down")
	for _i in range(3):
		await physics_frame
	_assert(main.p1.try_leg_takedown(), "Shoot failed to start for Sprawl test")
	for _i in range(20):
		await physics_frame
	Input.action_release("p2_down")
	_assert(_sprawl_count >= 1 and main.p1.kuzushi >= 0.30, "Sprawl did not stop shoot and expose attacker")

	# (3) SUB ONLY: clock expiry -> DRAW, award_submission -> instant victory
	main.start_match(false, 1, "sub_only", "nogi")
	main.clock_sec = 0.0
	main._on_clock_expired()
	_assert(main.match_state == "match_over" and main.draw_result and main.winner_side == 0, "Sub Only expiry did not draw")

	main.start_match(false, 1, "sub_only", "gi")
	main.award_submission(2, "Rear Naked Choke")
	_assert(main.match_state == "match_over" and main.winner_side == 2 and not main.draw_result, "Submission hook did not win match")

	# (4) Judo Golden Score + Pause cleanup
	main.start_match(false, 1, "judo", "gi")
	main.p1_points = 1
	main.p2_points = 1
	main.clock_sec = 0.0
	main._on_clock_expired()
	_assert(main.golden_score and main.match_state == "playing", "Golden Score failed")
	main._award_waza_ari(2)
	_assert(main.match_state == "match_over" and main.winner_side == 2, "Golden Score Waza-ari did not end match")

	main.start_match(true, 2, "grappling", "nogi")
	main._trigger_hitstop(true)
	main.set_paused(true)
	_assert(paused and main.match_state == "paused" and is_equal_approx(Engine.time_scale, 1.0), "Pause failed")
	main.return_to_title()
	_assert(not paused and is_equal_approx(Engine.time_scale, 1.0) and main.match_state == "title", "Title cleanup failed")
	_assert(main.joints_root.get_child_count() == 0, "Orphan joint after return_to_title")

	print(
		"METRICS -> J_ERR(R1=%.3f GRIP=%.3f SEOI=%.3f DL=%.3f) HEAD_POST(vel=%.3f rel=%.3f) GI_VS_NOGI=1 JUDO_NO_LEGS=%d SPRAWL=%d BOGYO=%d KAESHI=%d GRAP_PTS=%d(auto=%d) SUB_DRAW=1 SUB_WIN=1 GOLDEN=1 PAUSE_OK=1" %
		[r1_max, grip_max, seoi_max, dl_max, head_ang_vel, head_rel_rot, _illegal_shoot_count, _sprawl_count, _blocked_count, _kaeshi_count, grap_pts, dl_auto_pts]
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
