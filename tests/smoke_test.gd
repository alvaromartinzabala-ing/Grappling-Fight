extends SceneTree

const MAX_JOINT_ERR_PX: float = 8.0

var _failures: Array[String] = []
var _blocked_count: int = 0
var _kaeshi_count: int = 0
var _tsukuri_events: int = 0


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


func _init() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	# (0) Verify new InputMap actions and static IK clamp helper
	_assert(InputMap.has_action("pause_game"), "Missing pause_game InputMap action")
	_assert(InputMap.has_action("toggle_mute"), "Missing toggle_mute InputMap action")
	var arm_max: float = Judoka.ARM_UPPER_LEN + Judoka.ARM_LOWER_LEN - 0.5
	var clamped_arm: Vector2 = Judoka._clamp_ik_target(Vector2.ZERO, Vector2(200.0, 0.0), arm_max)
	_assert(is_equal_approx(clamped_arm.length(), arm_max), "IK arm clamp failed: %.2f != %.2f" % [clamped_arm.length(), arm_max])
	var leg_max: float = Judoka.LEG_UPPER_LEN + Judoka.LEG_LOWER_LEN - 0.5
	var clamped_leg: Vector2 = Judoka._clamp_ik_target(Vector2(10.0, -32.0), Vector2(10.0, 260.0), leg_max)
	_assert(is_equal_approx(clamped_leg.distance_to(Vector2(10.0, -32.0)), leg_max), "IK leg clamp failed")

	# (0b) Verify 3 AI difficulty levels
	var test_ai := AiSparring.new()
	test_ai.set_difficulty(0)
	var d0_kuz: float = test_ai.get_kuzushi_threshold()
	var d0_bogyo: float = test_ai.get_bogyo_chance()
	var d0_kaeshi: float = test_ai.get_kaeshi_chance()
	test_ai.set_difficulty(1)
	var d1_kuz: float = test_ai.get_kuzushi_threshold()
	var d1_bogyo: float = test_ai.get_bogyo_chance()
	var d1_kaeshi: float = test_ai.get_kaeshi_chance()
	test_ai.set_difficulty(2)
	var d2_kuz: float = test_ai.get_kuzushi_threshold()
	var d2_bogyo: float = test_ai.get_bogyo_chance()
	var d2_kaeshi: float = test_ai.get_kaeshi_chance()
	_assert(d0_kuz > d1_kuz and d1_kuz > d2_kuz, "AI kuzushi thresholds not ordered")
	_assert(d0_bogyo < d1_bogyo and d1_bogyo < d2_bogyo, "AI bogyo chances not ordered")
	_assert(d0_kaeshi < d1_kaeshi and d1_kaeshi < d2_kaeshi, "AI kaeshi chances not ordered")

	var main_packed := load("res://scenes/main.tscn") as PackedScene
	_assert(main_packed != null, "Failed to load res://scenes/main.tscn")
	if main_packed == null:
		_finish()
		return

	var main := main_packed.instantiate() as MatchController
	_assert(main != null, "Main scene root is not MatchController")
	if main == null:
		_finish()
		return

	root.add_child(main)
	await physics_frame
	_assert(main.match_state == "title", "Expected initial match_state == 'title'")
	_assert(main.title_overlay.visible, "TitleOverlay should be visible on boot")

	# Sound mute check
	_assert(main.sound_fx.toggle_mute() and main.sound_fx.muted, "Mute toggle on failed")
	_assert(not main.sound_fx.toggle_mute() and not main.sound_fx.muted, "Mute toggle off failed")

	# Start standard match (2P, diff 1, A 3 Ippon) for physical regressions
	main.start_match(false, 1, false)
	_assert(main.match_state == "playing" and main.round_number == 1, "start_match did not enter playing round 1")
	_assert(not main.title_overlay.visible and main.top_bar.visible, "Overlays/HUD visibility wrong after start_match")
	await physics_frame

	# (1) Round 1 idle baseline (120 frames) + collision layer verification
	_assert(main.p1.torso.collision_layer == 2 and main.p1.torso.collision_mask == 5, "P1 collision layer/mask mismatch")
	_assert(main.p2.torso.collision_layer == 4 and main.p2.torso.collision_mask == 3, "P2 collision layer/mask mismatch")
	var r1_max: float = 0.0
	for _i in range(120):
		await physics_frame
		r1_max = maxf(r1_max, maxf(_check_joints("R1_IDLE", main.p1), _check_joints("R1_IDLE", main.p2)))
	_assert(absf(main.p1.torso.rotation) < 0.35 and absf(main.p2.torso.rotation) < 0.35, "R1 judokas not upright")

	# (3) Mandatory grip check
	_assert(not main.p1.try_seoi_nage(), "Seoi-nage succeeded without grip")
	_assert(main.p2.thrown_timer == 0.0 and main.p2.stun_timer == 0.0, "No-grip feint affected opponent")
	for _i in range(25):
		await physics_frame

	# (4a) Tactical flow: Kumikata -> Kuzushi -> Tsukuri (0.22s) -> Kake
	await _walk_until_close(main, 96.0)
	_assert(main.p1.try_grab() and main.p1.is_gripping, "Kumikata grab failed at close range")
	_assert(main.joints_root.get_child_count() == 1, "Expected 1 DampedSpringJoint2D after grab")

	var grip_max: float = 0.0
	Input.action_press("p1_left")
	Input.action_press("p1_down")
	for _i in range(34):
		await physics_frame
		grip_max = maxf(grip_max, maxf(_check_joints("GRIP", main.p1), _check_joints("GRIP", main.p2)))
	Input.action_release("p1_left")
	Input.action_release("p1_down")
	var built_kuzushi: float = main.p2.kuzushi
	_assert(built_kuzushi > 0.25, "Expected kuzushi > 0.25 from pull, got %.3f" % built_kuzushi)

	_tsukuri_events = 0
	main.p1.tsukuri_started.connect(_on_tsukuri)
	var seoi_started: bool = main.p1.try_seoi_nage()
	_assert(seoi_started and is_equal_approx(main.p1.tsukuri_timer, Judoka.TSUKURI_DURATION), "Seoi-nage did not enter 0.22s Tsukuri")
	_assert(_tsukuri_events >= 1, "tsukuri_started signal did not emit")
	var seoi_max: float = 0.0
	var kake_power: float = 0.0
	for _i in range(55):
		await physics_frame
		kake_power = maxf(kake_power, main.p2.thrown_power)
		seoi_max = maxf(seoi_max, maxf(_check_joints("SEOI", main.p1), _check_joints("SEOI", main.p2)))
	_assert(kake_power >= 0.70, "Expected solid Kake power >= 0.70, got %.3f" % kake_power)
	_assert(main.joints_root.get_child_count() == 0, "Orphan DampedSpringJoint2D after Seoi-nage")

	# Dynamic z_index check when facing inverts
	main.p1.facing = -1
	main.p1._update_limb_z_indices()
	var z_lead_arm: int = (main.p1._get_lead_arm().get_node("Visual") as Node2D).z_index
	var z_trail_arm: int = (main.p1._get_trail_arm().get_node("Visual") as Node2D).z_index
	var z_lead_leg: int = (main.p1._get_lead_leg().get_node("Visual") as Node2D).z_index
	var z_trail_leg: int = (main.p1._get_trail_leg().get_node("Visual") as Node2D).z_index
	_assert(z_lead_arm == 3 and z_trail_arm == -2 and z_lead_leg == 2 and z_trail_leg == -1, "Dynamic z_index mismatch")

	# (2) Helicopter-head regression post-Ippon (90 frames repose)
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
	_assert(head_ang_vel < 1.5, "Post-Ippon head angular_velocity too high: %.3f" % head_ang_vel)
	_assert(head_rel_rot < 0.55, "Post-Ippon head relative rotation too high: %.3f" % head_rel_rot)

	# (4b) Round 2 transition + Bogyo block test
	var old_p1: Judoka = main.p1
	main.reset_round()
	_assert(main.p1 != old_p1 and main.round_number == 2, "Round 2 did not re-instantiate cleanly")
	_assert(main.joints_root.get_child_count() == 0, "Orphan joint after Round 2 reset")
	await physics_frame
	var r2_f1_max: float = maxf(_check_joints("R2_F1", main.p1), _check_joints("R2_F1", main.p2))
	var r2_idle_max: float = r2_f1_max
	for _i in range(60):
		await physics_frame
		r2_idle_max = maxf(r2_idle_max, maxf(_check_joints("R2_IDLE", main.p1), _check_joints("R2_IDLE", main.p2)))

	_blocked_count = 0
	main.p1.throw_blocked.connect(_on_blocked)
	await _walk_until_close(main, 96.0)
	_assert(main.p1.try_grab(), "R2 grab failed for Bogyo test")
	main.p2.kuzushi = 0.05
	Input.action_press("p2_down")
	for _i in range(4):
		await physics_frame
	_assert(main.p1.try_seoi_nage(), "R2 Seoi-nage failed to enter Tsukuri")
	for _i in range(16):
		await physics_frame
	Input.action_release("p2_down")
	_assert(_blocked_count >= 1, "Bogyo block did not trigger")
	_assert(main.p1.kuzushi >= 0.15, "Attacker not exposed after Bogyo block: %.3f" % main.p1.kuzushi)

	# (4c) Round 3 Kaeshi-waza counter during Tsukuri
	main.reset_round()
	_kaeshi_count = 0
	main.p2.kaeshi_executed.connect(_on_kaeshi)
	await _walk_until_close(main, 96.0)
	_assert(main.p1.try_grab(), "R3 grab failed for Kaeshi test")
	main.p2.kuzushi = 0.0
	_assert(main.p1.try_seoi_nage(), "R3 Seoi-nage failed to enter Tsukuri")
	for _i in range(3):
		await physics_frame
	Input.action_press("p2_grab")
	await physics_frame
	Input.action_release("p2_grab")
	for _i in range(20):
		await physics_frame
	_assert(_kaeshi_count >= 1, "Kaeshi-waza did not trigger during Tsukuri")
	_assert(main.p1.thrown_timer > 0.0 and main.p1.stun_timer > 0.0, "Attacker not countered by Kaeshi-waza")

	# (5) Ukemi / Recovery after knockdown while round_active == true
	main.reset_round()
	main.p2.stun_timer = 0.65
	main.p2.kuzushi = -0.6
	main.p2.torso.apply_central_impulse(Vector2(1600.0, -550.0))
	main.p2.torso.apply_torque_impulse(20000.0)
	main.p2.front_leg.apply_central_impulse(Vector2(-1050.0, -650.0))
	main.p2.back_leg.apply_central_impulse(Vector2(-950.0, -600.0))
	var saw_tilt: bool = false
	var peak_tilt: float = 0.0
	for _i in range(60):
		await physics_frame
		var t: float = absf(main.p2.torso.rotation)
		peak_tilt = maxf(peak_tilt, t)
		if t > 0.55:
			saw_tilt = true
	for _i in range(180):
		await physics_frame
	var r4_rot: float = absf(main.p2.torso.rotation)
	var r4_y: float = main.p2.torso.global_position.y
	_assert(saw_tilt, "Knockdown did not tilt P2 past 0.55 rad (peak=%.2f)" % peak_tilt)
	_assert(r4_rot < 0.45 and r4_y < -65.0, "P2 failed to recover upright: rot=%.3f y=%.1f" % [r4_rot, r4_y])

	# (6) Golden Score test: tied at 0:00 -> golden_score == true -> single Waza-ari ends match
	main.start_match(false, 1, false)
	main.p1_points = 1
	main.p2_points = 1
	main.clock_sec = 0.0
	main._on_clock_expired()
	_assert(main.golden_score and main.match_state == "playing", "Tied clock expiry did not enter Golden Score")
	main._award_waza_ari(2)
	_assert(main.match_state == "match_over" and main.winner_side == 2, "Golden Score Waza-ari did not end match for P2")
	_assert(main.over_overlay.visible, "MatchOverOverlay not visible after Golden Score victory")

	# (7) 3-point victory + stats consistency
	main.start_match(false, 1, false)
	main._award_ippon(1, "IPPON")
	main.reset_round()
	main._award_ippon(1, "IPPON")
	main.reset_round()
	main._award_ippon(1, "IPPON")
	_assert(main.match_state == "match_over" and main.winner_side == 1, "3-point victory did not trigger match_over for P1")
	_assert(main.p1_points == 3 and int(main.stats["p1_ippon"]) == 3, "Stats inconsistent on 3-point victory")

	# (8) Pause during hitstop/slowmo + return to title cleanly
	main.start_match(true, 2, false)
	main._trigger_hitstop(true)
	_assert(is_equal_approx(Engine.time_scale, MatchController.HITSTOP_SCALE), "Hitstop did not lower time_scale")
	main.set_paused(true)
	_assert(paused and main.match_state == "paused" and is_equal_approx(Engine.time_scale, 1.0), "Pause state/time_scale mismatch")
	main.return_to_title()
	_assert(not paused and is_equal_approx(Engine.time_scale, 1.0), "return_to_title left tree paused or slow time_scale")
	_assert(main.match_state == "title" and main.joints_root.get_child_count() == 0, "return_to_title state/joints dirty")

	print(
		"METRICS -> J_ERR(R1=%.3f GRIP=%.3f SEOI=%.3f R2_F1=%.3f R2_60=%.3f) HEAD_POST(vel=%.3f rel=%.3f) TSUKURI=%d Z_OK=1 IK_CLAMP=1 AI_LVLS=3 GOLDEN=1 WIN3=1 PAUSE_OK=1 KUZ=%.3f KAKE=%.2f BOGYO=%d KAESHI=%d GETUP(peak=%.2f rot=%.3f y=%.1f)" %
		[r1_max, grip_max, seoi_max, r2_f1_max, r2_idle_max, head_ang_vel, head_rel_rot, _tsukuri_events, built_kuzushi, kake_power, _blocked_count, _kaeshi_count, peak_tilt, r4_rot, r4_y]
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
