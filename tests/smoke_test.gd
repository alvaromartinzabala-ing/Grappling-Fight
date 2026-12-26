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
	main.vs_ai = false
	await physics_frame

	# (1) Round 1 idle baseline (120 frames) + collision layer verification
	_assert(main.p1.torso.collision_layer == 2 and main.p1.torso.collision_mask == 5, "P1 collision layer/mask mismatch")
	_assert(main.p2.torso.collision_layer == 4 and main.p2.torso.collision_mask == 3, "P2 collision layer/mask mismatch")
	var r1_max: float = 0.0
	for _i in range(120):
		await physics_frame
		r1_max = maxf(r1_max, maxf(_check_joints("R1_IDLE", main.p1), _check_joints("R1_IDLE", main.p2)))
	_assert(absf(main.p1.torso.rotation) < 0.35 and absf(main.p2.torso.rotation) < 0.35, "R1 judokas not upright")

	# (3) Mandatory grip: Seoi-nage without grip must NOT throw opponent
	var raw_seoi: bool = main.p1.try_seoi_nage()
	_assert(not raw_seoi, "Seoi-nage succeeded without grip")
	_assert(main.p2.thrown_timer == 0.0 and main.p2.stun_timer == 0.0, "No-grip feint affected opponent")
	for _i in range(25):
		await physics_frame

	# (4a) Tactical flow: Kumikata -> Kuzushi -> Tsukuri -> Kake (Seoi-nage)
	await _walk_until_close(main, 96.0)
	var grabbed: bool = main.p1.try_grab()
	_assert(grabbed and main.p1.is_gripping, "Kumikata grab failed at close range")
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
	_assert(seoi_started and is_equal_approx(main.p1.tsukuri_timer, Judoka.TSUKURI_DURATION), "Seoi-nage did not enter 0.22s Tsukuri phase")
	_assert(_tsukuri_events >= 1, "tsukuri_started signal did not emit")
	var seoi_max: float = 0.0
	var kake_power: float = 0.0
	for _i in range(55):
		await physics_frame
		kake_power = maxf(kake_power, main.p2.thrown_power)
		seoi_max = maxf(seoi_max, maxf(_check_joints("SEOI", main.p1), _check_joints("SEOI", main.p2)))
	_assert(kake_power >= 0.70, "Expected solid Kake power >= 0.70, got %.3f" % kake_power)
	_assert(main.joints_root.get_child_count() == 0, "Orphan DampedSpringJoint2D after Seoi-nage")

	# (1b) Dynamic z_index check when facing inverts
	main.p1.facing = -1
	main.p1._update_limb_z_indices()
	var z_lead_arm: int = (main.p1._get_lead_arm().get_node("Visual") as Node2D).z_index
	var z_trail_arm: int = (main.p1._get_trail_arm().get_node("Visual") as Node2D).z_index
	var z_lead_leg: int = (main.p1._get_lead_leg().get_node("Visual") as Node2D).z_index
	var z_trail_leg: int = (main.p1._get_trail_leg().get_node("Visual") as Node2D).z_index
	_assert(z_lead_arm == 3 and z_trail_arm == -2 and z_lead_leg == 2 and z_trail_leg == -1, "Dynamic z_index mismatch on inverted facing")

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
	_assert(_blocked_count >= 1, "Bogyo block did not trigger against low-kuzushi throw")
	_assert(main.p1.kuzushi >= 0.15, "Attacker not exposed after Bogyo block: %.3f" % main.p1.kuzushi)

	# (4c) Round 3 Kaeshi-waza counter during Tsukuri window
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
	_assert(_kaeshi_count >= 1, "Kaeshi-waza counter did not trigger during Tsukuri")
	_assert(main.p1.thrown_timer > 0.0 and main.p1.stun_timer > 0.0, "Attacker was not countered by Kaeshi-waza")

	# (5) Ukemi / Recovery after knockdown while round_active == true
	main.reset_round()
	var r4_joints_before: int = main.joints_root.get_child_count()
	_assert(r4_joints_before == 0, "Orphan joint in Round 4")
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
	_assert(saw_tilt, "Knockdown test did not tilt P2 past 0.55 rad (peak=%.2f)" % peak_tilt)
	_assert(r4_rot < 0.45 and r4_y < -65.0, "P2 failed to recover upright: rot=%.3f y=%.1f" % [r4_rot, r4_y])

	print(
		"METRICS -> J_ERR(R1=%.3f GRIP=%.3f SEOI=%.3f R2_F1=%.3f R2_60=%.3f) HEAD_POST(vel=%.3f rel=%.3f) TSUKURI_EVT=%d Z_OK=1 KUZ=%.3f KAKE=%.2f BOGYO=%d KAESHI=%d GETUP(peak=%.2f rot=%.3f y=%.1f)" %
		[r1_max, grip_max, seoi_max, r2_f1_max, r2_idle_max, head_ang_vel, head_rel_rot, _tsukuri_events, built_kuzushi, kake_power, _blocked_count, _kaeshi_count, peak_tilt, r4_rot, r4_y]
	)

	main.queue_free()
	await process_frame
	_finish()


func _finish() -> void:
	Engine.time_scale = 1.0
	if _failures.is_empty():
		print("SMOKE_TEST_OK: all checks passed")
		quit(0)
	else:
		print("SMOKE_TEST_FAIL: %d error(s)" % _failures.size())
		quit(1)
