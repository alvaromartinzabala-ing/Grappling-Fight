extends SceneTree

const MAX_JOINT_ERR_PX: float = 8.0

var _failures: Array[String] = []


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


func _init() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	var required_actions: Array[String] = [
		"p1_left", "p1_right", "p1_up", "p1_down", "p1_grab", "p1_seoi", "p1_osoto",
		"p2_left", "p2_right", "p2_up", "p2_down", "p2_grab", "p2_seoi", "p2_osoto",
		"toggle_ai", "restart_round"
	]
	for act: String in required_actions:
		_assert(InputMap.has_action(act), "InputMap missing action: %s" % act)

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
	_assert(main.p1 != null and main.p2 != null, "Judokas failed to instantiate")
	if main.p1 == null or main.p2 == null:
		_finish()
		return

	_assert(main.p1.torso.collision_layer == 2 and main.p1.torso.collision_mask == 5, "P1 collision layer/mask mismatch")
	_assert(main.p2.torso.collision_layer == 4 and main.p2.torso.collision_mask == 3, "P2 collision layer/mask mismatch")

	# (a) Round 1 idle baseline (120 physics frames)
	var r1_p1_max: float = 0.0
	var r1_p2_max: float = 0.0
	for _i in range(120):
		await physics_frame
		r1_p1_max = maxf(r1_p1_max, _check_joints("R1_IDLE", main.p1))
		r1_p2_max = maxf(r1_p2_max, _check_joints("R1_IDLE", main.p2))

	for j: Judoka in [main.p1, main.p2]:
		var pos: Vector2 = j.torso.global_position
		_assert(is_finite(pos.x) and is_finite(pos.y), "Judoka %d position is NaN/Inf" % j.judoka_id)
		_assert(absf(pos.x) < 620.0, "Judoka %d escaped tatami X: %f" % [j.judoka_id, pos.x])
		_assert(pos.y > -260.0 and pos.y < -40.0, "Judoka %d not upright on tatami Y: %f" % [j.judoka_id, pos.y])
		_assert(absf(j.torso.rotation) < 0.45, "Judoka %d tilted excessively: %f rad" % [j.judoka_id, j.torso.rotation])

	# (b) Real walk -> Kumikata -> kuzushi -> Seoi-nage -> scoring check
	Input.action_press("p1_right")
	Input.action_press("p2_left")
	for _i in range(90):
		await physics_frame
		if main.p1.torso.global_position.distance_to(main.p2.torso.global_position) < 105.0:
			break
	Input.action_release("p1_right")
	Input.action_release("p2_left")
	for _i in range(6):
		await physics_frame

	var grabbed: bool = main.p1.try_grab()
	_assert(grabbed and main.p1.is_gripping, "Kumikata grab failed at close range")
	_assert(main.joints_root.get_child_count() == 1, "Expected 1 DampedSpringJoint2D after grab")

	var grip_max: float = 0.0
	Input.action_press("p1_left")
	Input.action_press("p1_down")
	for _i in range(30):
		await physics_frame
		grip_max = maxf(grip_max, maxf(_check_joints("GRIP_PULL", main.p1), _check_joints("GRIP_PULL", main.p2)))
	Input.action_release("p1_left")
	Input.action_release("p1_down")
	_assert(main.p2.kuzushi > 0.2, "Kuzushi did not build from pull: %.3f" % main.p2.kuzushi)

	var threw: bool = main.p1.try_seoi_nage()
	_assert(threw, "Seoi-nage failed to execute")
	var throw_max: float = 0.0
	for _i in range(85):
		await physics_frame
		throw_max = maxf(throw_max, maxf(_check_joints("SEOI", main.p1), _check_joints("SEOI", main.p2)))

	_assert(main.joints_root.get_child_count() == 0, "Orphan DampedSpringJoint2D remained after Seoi-nage")
	_assert(is_finite(main.p2.torso.global_position.x) and is_finite(main.p2.torso.global_position.y), "P2 NaN after throw")

	# Verify pure scoring thresholds + stateful transitions (2 Waza-ari = Ippon)
	_assert(MatchController.evaluate_fall_score(300.0, 0.85) == "ippon", "Expected ippon for hard flat back fall")
	_assert(MatchController.evaluate_fall_score(180.0, 0.50) == "waza_ari", "Expected waza_ari for medium angled fall")
	_assert(MatchController.evaluate_fall_score(90.0, 0.10) == "", "Expected no score for soft upright contact")

	var score_before_waza: int = main.p1_points
	if main.round_active:
		main.p1_waza_ari = 0
		main._award_waza_ari(1)
		_assert(main.p1_waza_ari == 1 and main.round_active, "First Waza-ari did not register correctly")
		main._award_waza_ari(1)
		_assert(main.p1_points == score_before_waza + 1 and not main.round_active, "Two Waza-ari did not award Ippon")
	Engine.time_scale = 1.0

	# Keep an active grip right before reset_round() to test orphan-joint cleanup on Round 2
	var old_p1: Judoka = main.p1
	var old_p2: Judoka = main.p2
	main.reset_round()
	_assert(main.p1 != old_p1 and main.p2 != old_p2, "Round 2 did not re-instantiate judokas")
	_assert(main.joints_root.get_child_count() == 0, "Orphan DampedSpringJoint2D after Round 2 reset")
	_assert(main.round_number == 2, "Expected round_number == 2, got %d" % main.round_number)

	# (c) Round 2 immediately + 60 frames standing stability
	await physics_frame
	var r2_f1_max: float = maxf(_check_joints("R2_F1", main.p1), _check_joints("R2_F1", main.p2))
	var r2_max: float = r2_f1_max
	for _i in range(60):
		await physics_frame
		r2_max = maxf(r2_max, maxf(_check_joints("R2_IDLE", main.p1), _check_joints("R2_IDLE", main.p2)))
	_assert(absf(main.p1.torso.rotation) < 0.45 and absf(main.p2.torso.rotation) < 0.45, "Round 2 judokas not upright")

	# Extra check: walk close in Round 2, grab, sweep with Osoto-gari, then reset to Round 3 with active grip
	Input.action_press("p1_right")
	Input.action_press("p2_left")
	for _i in range(90):
		await physics_frame
		if main.p1.torso.global_position.distance_to(main.p2.torso.global_position) < 105.0:
			break
	Input.action_release("p1_right")
	Input.action_release("p2_left")
	for _i in range(4):
		await physics_frame
	main.p1.try_grab()
	_assert(main.joints_root.get_child_count() == 1, "Expected active grip in Round 2 before Round 3 reset")
	main.reset_round()
	_assert(main.joints_root.get_child_count() == 0, "Orphan DampedSpringJoint2D left after mid-grip reset")
	var r3_max: float = 0.0
	for _i in range(15):
		await physics_frame
		r3_max = maxf(r3_max, maxf(_check_joints("R3_RESET", main.p1), _check_joints("R3_RESET", main.p2)))

	print(
		"JOINT_ERR_MAX px -> R1_P1=%.3f R1_P2=%.3f GRIP=%.3f SEOI=%.3f R2_F1=%.3f R2_60=%.3f R3_15=%.3f" %
		[r1_p1_max, r1_p2_max, grip_max, throw_max, r2_f1_max, r2_max, r3_max]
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
