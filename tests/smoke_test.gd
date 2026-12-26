extends SceneTree

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: %s" % msg)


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
	# Switch to 2P idle mode to verify baseline upright standing stability
	main.vs_ai = false

	await physics_frame
	_assert(main.p1 != null and main.p2 != null, "Judokas failed to instantiate")
	if main.p1 == null or main.p2 == null:
		_finish()
		return

	# Validate collision layers: P1=2 mask=5, P2=4 mask=3
	_assert(main.p1.torso.collision_layer == 2 and main.p1.torso.collision_mask == 5, "P1 collision layer/mask mismatch")
	_assert(main.p2.torso.collision_layer == 4 and main.p2.torso.collision_mask == 3, "P2 collision layer/mask mismatch")

	# Advance 120 physics frames (~2s simulated) without input
	for _i in range(120):
		await physics_frame

	for j: Judoka in [main.p1, main.p2]:
		var pos: Vector2 = j.torso.global_position
		_assert(is_finite(pos.x) and is_finite(pos.y), "Judoka %d position is NaN/Inf" % j.judoka_id)
		_assert(absf(pos.x) < 620.0, "Judoka %d escaped tatami X: %f" % [j.judoka_id, pos.x])
		_assert(pos.y > -260.0 and pos.y < -40.0, "Judoka %d not upright on tatami Y: %f" % [j.judoka_id, pos.y])
		_assert(absf(j.torso.rotation) < 0.45, "Judoka %d tilted excessively: %f rad" % [j.judoka_id, j.torso.rotation])

	# Test Kumikata grab when bringing judokas within range
	main.p1.reset_at(Vector2(-52.0, 0.0), 1)
	main.p2.reset_at(Vector2(52.0, 0.0), -1)
	for _i in range(6):
		await physics_frame
	var grabbed: bool = main.p1.try_grab()
	_assert(grabbed and main.p1.is_gripping, "Kumikata grab failed at close range")
	for _i in range(10):
		await physics_frame
	_assert(main.p1.is_gripping, "Kumikata grip broke prematurely")
	main.p1.release_grip(false)
	_assert(not main.p1.is_gripping, "Kumikata release failed")

	# Test Seoi-nage execution + scoring logic helper
	main.p2.kuzushi = 0.65
	var threw: bool = main.p1.try_seoi_nage()
	_assert(threw, "Seoi-nage failed to execute")
	for _i in range(25):
		await physics_frame
	_assert(is_finite(main.p2.torso.global_position.x) and is_finite(main.p2.torso.global_position.y), "P2 NaN after throw")

	# Verify pure scoring thresholds
	_assert(MatchController.evaluate_fall_score(300.0, 0.85) == "ippon", "Expected ippon for hard flat back fall")
	_assert(MatchController.evaluate_fall_score(180.0, 0.50) == "waza_ari", "Expected waza_ari for medium angled fall")
	_assert(MatchController.evaluate_fall_score(90.0, 0.10) == "", "Expected no score for soft upright contact")

	# Verify stateful scoring transitions (Waza-ari x2 => Ippon)
	main.reset_round()
	main._award_waza_ari(1)
	_assert(main.p1_waza_ari == 1 and main.round_active, "First Waza-ari did not register correctly")
	main._award_waza_ari(1)
	_assert(main.p1_points == 1 and not main.round_active, "Two Waza-ari did not award Ippon")
	Engine.time_scale = 1.0

	# Verify Osoto-gari executes cleanly after reset
	main.reset_round()
	main.p1.reset_at(Vector2(-52.0, 0.0), 1)
	main.p2.reset_at(Vector2(52.0, 0.0), -1)
	main.p2.kuzushi = -0.65
	for _i in range(4):
		await physics_frame
	var swept: bool = main.p1.try_osoto_gari()
	_assert(swept, "Osoto-gari failed to execute")
	for _i in range(15):
		await physics_frame

	# Clean up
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
