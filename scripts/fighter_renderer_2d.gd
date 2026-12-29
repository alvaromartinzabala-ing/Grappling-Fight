class_name FighterRenderer2D
extends RefCounted

const BELT_NODES: int = 7
const BELT_SEG_LEN: float = 6.4
const BELT_GRAVITY: float = 690.0
const BELT_MAT_Y: float = -2.0
const LIGHT_RIM_WARM: Color = Color("FFF3D6", 0.52)
const LIGHT_RIM_COOL: Color = Color("A8CBFF", 0.44)

var _spine_bend: float = 0.0
var _breath_phase: float = 0.0
var _tremor_phase: float = 0.0
var _belt_init: bool = false
var _belt_a_pos: Array[Vector2] = []
var _belt_a_prev: Array[Vector2] = []
var _belt_b_pos: Array[Vector2] = []
var _belt_b_prev: Array[Vector2] = []
var _ik_cache: Dictionary = {}
var _ik_dt: float = 1.0 / 60.0
var _last_ik_state: String = "stand"
var _ik_trans_blend: float = 1.0


func get_spine_bend() -> float:
	return _spine_bend


func _blend_ik_target(key: String, desired: Vector2, max_step: float = 18.0) -> Vector2:
	if not desired.is_finite():
		desired = Vector2.ZERO
	if not _ik_cache.has(key):
		_ik_cache[key] = desired
		return desired
	var prev: Vector2 = _ik_cache[key]
	if not prev.is_finite():
		_ik_cache[key] = desired
		return desired
	var rate: float = lerpf(8.5, 18.0, _ik_trans_blend)
	var alpha: float = minf(1.0, _ik_dt * rate)
	var step_v: Vector2 = (desired - prev) * alpha
	if step_v.length() > max_step:
		step_v = step_v.normalized() * max_step
	var res: Vector2 = prev + step_v
	_ik_cache[key] = res
	return res


func reset_belt(j: Judoka) -> void:
	if j == null or j.torso == null:
		return
	var f: float = float(j.facing)
	var knot_w: Vector2 = j.torso.to_global(Vector2(f * 6.5, 11.0))
	_belt_a_pos.clear()
	_belt_a_prev.clear()
	_belt_b_pos.clear()
	_belt_b_prev.clear()
	for i in range(BELT_NODES):
		var fi: float = float(i)
		var pa: Vector2 = knot_w + Vector2(-f * fi * 2.2, fi * BELT_SEG_LEN * 0.92)
		var pb: Vector2 = knot_w + Vector2(f * fi * 2.8, fi * BELT_SEG_LEN * 0.86)
		pa.y = minf(pa.y, BELT_MAT_Y)
		pb.y = minf(pb.y, BELT_MAT_Y)
		_belt_a_pos.append(pa)
		_belt_a_prev.append(pa)
		_belt_b_pos.append(pb)
		_belt_b_prev.append(pb)
	_belt_init = true
	_ik_cache.clear()
	_last_ik_state = "stand"
	_ik_trans_blend = 1.0


func step(delta: float, j: Judoka) -> void:
	if j == null or j.torso == null or delta <= 0.0:
		return
	var fatigue: float = clampf((100.0 - j.stamina) / 100.0, 0.0, 1.0)
	_ik_dt = clampf(delta, 0.001, 0.05)
	var cur_state: String = "ukemi" if j.ukemi_timer > 0.0 else ("sub" if (j.sub_locked_as_attacker or j.sub_locked_as_defender) else ("ground" if j.in_ground_exchange else ("fall" if j.stun_timer > 0.0 else ("throw" if (j.tsukuri_timer > 0.0 or j.shoot_timer > 0.0 or j.action_timer > 0.0) else ("getup" if j.getup_timer > 0.0 else "stand")))))
	if cur_state != _last_ik_state:
		_last_ik_state = cur_state
		_ik_trans_blend = 0.25
	else:
		_ik_trans_blend = minf(1.0, _ik_trans_blend + delta * 6.0)
	_breath_phase += delta * lerpf(2.8, 7.6, fatigue)
	_tremor_phase += delta * 42.0

	var f: float = float(j.facing)
	var sub_bend: float = 0.0
	if j.sub_locked_as_attacker and (j.active_sub_id == "armbar" or j.active_sub_id == "ankle_lock"):
		sub_bend = -0.32 * f
	elif j.sub_locked_as_attacker and (j.active_sub_id == "arm_triangle" or j.active_sub_id == "collar_choke"):
		sub_bend = 0.26 * f
	var entry_lean: float = (0.18 * f if j.tsukuri_timer > 0.0 else 0.0) + (0.30 * f if j.shoot_timer > 0.0 else 0.0)
	var slump_lean: float = clampf((40.0 - j.stamina) / 40.0, 0.0, 1.0) * 0.08 * f
	var target_bend: float = clampf(
		-j.torso.angular_velocity * 0.075
		+ j.move_input * f * 0.075
		+ entry_lean
		+ slump_lean
		+ (0.32 * f if j.active_technique == "seoi" else 0.0)
		+ (0.34 * f if j.active_technique == "uchi_mata" else 0.0)
		+ (-0.34 * f if j.active_technique == "suplex" else 0.0)
		+ (0.30 * f if j.active_technique == "osoto" else 0.0)
		+ (-0.26 * f if j.upa_flash > 0.0 else 0.0)
		+ (0.20 * f if j.ukemi_timer > 0.0 else 0.0)
		+ sub_bend,
		-0.38,
		0.38
	)
	_spine_bend = lerpf(_spine_bend, target_bend, minf(1.0, delta * 11.5))

	if j.attire_mode != "gi":
		return
	if not _belt_init or _belt_a_pos.size() != BELT_NODES:
		reset_belt(j)

	var knot_w: Vector2 = j.torso.to_global(Vector2(f * 6.5, 11.0))
	var wind_x: float = -j.torso.linear_velocity.x * 3.4 - j.torso.angular_velocity * 88.0
	_step_verlet_chain(_belt_a_pos, _belt_a_prev, knot_w + Vector2(-f * 2.0, 0.0), wind_x - f * 30.0, delta)
	_step_verlet_chain(_belt_b_pos, _belt_b_prev, knot_w + Vector2(f * 2.5, 0.0), wind_x + f * 38.0, delta)


func _step_verlet_chain(pos: Array[Vector2], prev: Array[Vector2], anchor: Vector2, whip_x: float, dt: float) -> void:
	var dt2: float = minf(dt, 0.025) * minf(dt, 0.025)
	pos[0] = anchor
	prev[0] = anchor
	for i in range(1, BELT_NODES):
		var cur: Vector2 = pos[i]
		var vel: Vector2 = (cur - prev[i]) * 0.94
		prev[i] = cur
		var next: Vector2 = cur + vel + Vector2(whip_x, BELT_GRAVITY) * dt2
		if next.y > BELT_MAT_Y:
			next.y = BELT_MAT_Y
			next.x = lerpf(next.x, cur.x, 0.35)
		pos[i] = next
	for _iter in range(3):
		pos[0] = anchor
		for i in range(1, BELT_NODES):
			var d: Vector2 = pos[i] - pos[i - 1]
			var dist: float = d.length()
			if dist < 0.001:
				continue
			var err: float = (dist - BELT_SEG_LEN) / dist
			if i == 1:
				pos[i] -= d * err
			else:
				pos[i - 1] += d * err * 0.42
				pos[i] -= d * err * 0.58
			if pos[i].y > BELT_MAT_Y:
				pos[i].y = BELT_MAT_Y


func _draw_sculpted_seg(vis: Node2D, a: Vector2, b: Vector2, w_a: float, w_mid: float, w_b: float, fill: Color, shade: Color, outline: Color, rim_col: Color, outline_w: float = 1.6) -> void:
	var d: Vector2 = b - a
	var length: float = d.length()
	if length < 0.5:
		return
	var dir: Vector2 = d / length
	var perp := Vector2(-dir.y, dir.x)
	var m1: Vector2 = a.lerp(b, 0.36)
	var m2: Vector2 = a.lerp(b, 0.70)
	var poly := PackedVector2Array([
		a + perp * w_a,
		m1 + perp * w_mid,
		m2 + perp * (w_mid * 0.88),
		b + perp * w_b,
		b - perp * w_b,
		m2 - perp * (w_mid * 0.84),
		m1 - perp * (w_mid * 0.94),
		a - perp * w_a,
	])
	vis.draw_colored_polygon(poly, fill)
	var shadow_poly := PackedVector2Array([
		a - perp * (w_a * 0.10),
		m1 - perp * (w_mid * 0.12),
		m2 - perp * (w_mid * 0.10),
		b - perp * (w_b * 0.05),
		b - perp * w_b,
		m2 - perp * (w_mid * 0.84),
		m1 - perp * (w_mid * 0.94),
		a - perp * w_a,
	])
	vis.draw_colored_polygon(shadow_poly, shade)
	vis.draw_line(a + perp * (w_a * 0.90), m1 + perp * (w_mid * 0.92), rim_col, 1.4)
	vis.draw_line(m1 + perp * (w_mid * 0.92), b + perp * (w_b * 0.90), rim_col, 1.2)
	var ring := PackedVector2Array()
	for pt: Vector2 in poly:
		ring.append(pt)
	ring.append(poly[0])
	vis.draw_polyline(ring, outline, outline_w)


func _rim_color(j: Judoka) -> Color:
	return LIGHT_RIM_WARM if j.judoka_id == 1 else LIGHT_RIM_COOL


func _fatigue_jitter(j: Judoka, scale_px: float) -> Vector2:
	if j.stamina >= 30.0 and not j.sub_locked_as_defender and j.dazed_timer <= 0.0:
		return Vector2.ZERO
	var daze_amp: float = 1.15 if j.dazed_timer > 0.0 else 0.0
	var amp: float = scale_px * maxf(daze_amp, 1.0 if j.sub_locked_as_defender else clampf((30.0 - j.stamina) / 30.0, 0.25, 1.0))
	return Vector2(sin(_tremor_phase + float(j.judoka_id) * 1.7) * amp, cos(_tremor_phase * 1.23) * amp * 0.6)


func draw_torso(j: Judoka, vis: Node2D) -> void:
	var f: float = float(j.facing)
	var fatigue: float = clampf((100.0 - j.stamina) / 100.0, 0.0, 1.0)
	var breath: float = sin(_breath_phase) * lerpf(1.0, 3.2, fatigue)
	var slump_y: float = clampf((40.0 - j.stamina) / 40.0, 0.0, 1.0) * 3.6
	var bend_x: float = _spine_bend * 11.0
	var rim: Color = _rim_color(j)

	# Upper neck stem so head/torso never gap at extreme rotation
	vis.draw_rect(Rect2(-6.5, -40.0 + slump_y * 0.5, 13.0, 12.0), j._skin_shade)

	var chest_w: float = 21.0 + breath * 0.55
	var waist_w: float = 16.5
	var hip_w: float = 18.5
	var pelvis := PackedVector2Array([
		Vector2(-waist_w, 8.0),
		Vector2(waist_w, 8.0),
		Vector2(hip_w, 37.0),
		Vector2(-hip_w, 37.0),
	])
	var sh_y: float = -30.0 + slump_y - breath * 0.45
	var chest := PackedVector2Array([
		Vector2(-chest_w + bend_x, sh_y),
		Vector2(-10.0 + bend_x, -35.0 + slump_y * 0.5 - breath * 0.35),
		Vector2(10.0 + bend_x, -35.0 + slump_y * 0.5 - breath * 0.35),
		Vector2(chest_w + bend_x, sh_y),
		Vector2(waist_w + 1.5, 12.0),
		Vector2(-waist_w - 1.5, 12.0),
	])
	var chest_shadow := PackedVector2Array([
		Vector2(-chest_w + bend_x, -30.0),
		Vector2(-f * 3.5 + bend_x, -34.0),
		Vector2(-f * 2.0, 12.0),
		Vector2(-waist_w - 1.5, 12.0),
	])
	if f < 0.0:
		chest_shadow = PackedVector2Array([
			Vector2(chest_w + bend_x, -30.0),
			Vector2(-f * 3.5 + bend_x, -34.0),
			Vector2(-f * 2.0, 12.0),
			Vector2(waist_w + 1.5, 12.0),
		])

	if j.attire_mode == "nogi" and j.wrestling_singlet:
		vis.draw_colored_polygon(chest, j._skin_color)
		vis.draw_colored_polygon(chest_shadow, j._skin_shade)
		var singlet_top := PackedVector2Array([
			Vector2(-chest_w * 0.88 + bend_x, -16.0),
			Vector2(chest_w * 0.88 + bend_x, -16.0),
			Vector2(waist_w + 1.0, 14.0),
			Vector2(-waist_w - 1.0, 14.0),
		])
		vis.draw_colored_polygon(singlet_top, j._gi_main)
		vis.draw_colored_polygon(pelvis, j._shorts_col)
		var stripe := PackedVector2Array([
			Vector2(f * 5.5 + bend_x, -16.0), Vector2(f * chest_w * 0.88 + bend_x, -16.0),
			Vector2(f * hip_w, 37.0), Vector2(f * 7.5, 37.0),
		])
		vis.draw_colored_polygon(stripe, j._accent_col)
		vis.draw_colored_polygon(PackedVector2Array([
			Vector2(-15.5 + bend_x, -33.0), Vector2(-9.0 + bend_x, -33.0),
			Vector2(-7.0 + bend_x, -15.0), Vector2(-14.5 + bend_x, -15.0),
		]), j._accent_col)
		vis.draw_colored_polygon(PackedVector2Array([
			Vector2(9.0 + bend_x, -33.0), Vector2(15.5 + bend_x, -33.0),
			Vector2(14.5 + bend_x, -15.0), Vector2(7.0 + bend_x, -15.0),
		]), j._accent_col)
		vis.draw_line(Vector2(-8.0 + bend_x, -16.0), Vector2(8.0 + bend_x, -16.0), j._gi_outline, 2.2)
		vis.draw_line(Vector2(-hip_w, 13.0), Vector2(hip_w, 13.0), j._gi_lapel, 2.5)
		vis.draw_line(Vector2(f * chest_w * 0.84 + bend_x, -15.0), Vector2(f * (waist_w + 0.5), 13.0), rim, 1.8)
		vis.draw_polyline(_close_poly(chest), j._gi_outline, 1.8)
		vis.draw_polyline(_close_poly(pelvis), j._gi_outline, 1.8)
	elif j.attire_mode == "nogi":
		vis.draw_colored_polygon(chest, j._gi_main)
		var comp_panel := PackedVector2Array([
			Vector2(f * 2.5 + bend_x, -34.0),
			Vector2(f * chest_w + bend_x, -30.0),
			Vector2(f * (waist_w + 1.5), 12.0),
			Vector2(f * 3.5, 12.0),
		])
		vis.draw_colored_polygon(comp_panel, j._accent_col)
		vis.draw_colored_polygon(chest_shadow, Color(j._gi_shade, 0.35))
		vis.draw_line(Vector2(-13.0 + bend_x, -31.0), Vector2(13.0 + bend_x, -31.0), j._gi_lapel, 3.0)
		vis.draw_line(Vector2(f * chest_w + bend_x, -29.0), Vector2(f * (waist_w + 1.0), 11.0), rim, 1.8)
		vis.draw_polyline(_close_poly(chest), j._gi_outline, 1.8)
		vis.draw_colored_polygon(pelvis, j._shorts_col)
		vis.draw_rect(Rect2(-waist_w - 0.8, 10.0, (waist_w + 0.8) * 2.0, 5.2), j._gi_lapel)
		vis.draw_line(Vector2(f * 11.0, 15.0), Vector2(f * 13.0, 35.0), j._accent_col.lightened(0.25), 2.0)
		vis.draw_polyline(_close_poly(pelvis), j._gi_outline, 1.8)
	else:
		# GI jacket with sashiko weave, lapel tension creases & Verlet black belt
		vis.draw_colored_polygon(pelvis, j._gi_main)
		var skirt_shade := PackedVector2Array([
			Vector2(-f * hip_w, 10.0), Vector2(-f * 2.0, 10.0),
			Vector2(-f * 3.0, 37.0), Vector2(-f * hip_w, 37.0),
		])
		vis.draw_colored_polygon(skirt_shade, j._gi_shade)
		vis.draw_colored_polygon(chest, j._gi_main)
		vis.draw_colored_polygon(chest_shadow, j._gi_shade)
		# Sashiko rice-grain weave hatching
		var weave_col: Color = j._gi_lapel.lerp(j._gi_main, 0.56)
		for row in range(4):
			var wy: float = -24.0 + float(row) * 8.2
			var wx0: float = -15.0 + bend_x * (1.0 - float(row) * 0.22)
			for col_i in range(5):
				var sx: float = wx0 + float(col_i) * 6.5
				vis.draw_line(Vector2(sx, wy), Vector2(sx + 3.0, wy + 1.0), weave_col, 1.1)
		# Crossed lapels
		var collar_b := PackedVector2Array([
			Vector2(-f * 10.5 + bend_x, -34.0), Vector2(f * 0.5 + bend_x, -34.0),
			Vector2(f * 9.5, 4.5), Vector2(f * 1.5, 8.5),
		])
		vis.draw_colored_polygon(collar_b, j._gi_lapel)
		var collar_f := PackedVector2Array([
			Vector2(f * 13.0 + bend_x, -34.0), Vector2(f * 2.5 + bend_x, -34.0),
			Vector2(-f * 5.8, 4.0), Vector2(f * 2.8, 8.5),
		])
		vis.draw_colored_polygon(collar_f, j._gi_main)
		vis.draw_line(Vector2(f * 13.0 + bend_x, -34.0), Vector2(-f * 5.0, 5.5), j._gi_outline, 2.1)
		vis.draw_line(Vector2(-f * 10.5 + bend_x, -34.0), Vector2(f * 9.0, 5.5), j._gi_lapel.darkened(0.22), 2.0)
		# Lapel tension folds when opponent grabs jacket
		if j.opponent != null and j.opponent.is_gripping:
			var lpt: Vector2 = vis.to_local(j.get_lapel_world_pos())
			var t_col: Color = j._gi_outline.lerp(j._gi_shade, 0.35)
			vis.draw_line(lpt, lpt + Vector2(-f * 12.0, 7.0), t_col, 1.4)
			vis.draw_line(lpt + Vector2(0.0, 3.0), lpt + Vector2(-f * 10.0, 14.0), t_col, 1.2)
		vis.draw_line(Vector2(f * chest_w + bend_x, -29.0), Vector2(f * (waist_w + 1.0), 11.0), rim, 1.9)
		vis.draw_polyline(_close_poly(pelvis), j._gi_outline, 1.8)
		vis.draw_polyline(_close_poly(chest), j._gi_outline, 1.8)
		# Belt band + Verlet tails resting naturally on tatami or whipping in air
		vis.draw_rect(Rect2(-waist_w - 2.0, 5.5, (waist_w + 2.0) * 2.0, 8.2), j._belt_color)
		vis.draw_rect(Rect2(-waist_w - 2.0, 5.5, (waist_w + 2.0) * 2.0, 8.2), Color("0e0c0a"), false, 1.2)
		vis.draw_line(Vector2(-waist_w - 1.0, 9.6), Vector2(waist_w + 1.0, 9.6), j._belt_color.lightened(0.16), 1.0)
		if _belt_init and _belt_a_pos.size() == BELT_NODES:
			_draw_belt_chain(vis, _belt_a_pos, j._belt_color)
			_draw_belt_chain(vis, _belt_b_pos, j._belt_color.lightened(0.05))
		var knot_x: float = f * 6.5
		vis.draw_rect(Rect2(knot_x - 5.2, 4.4, 10.4, 11.0), j._belt_color.lightened(0.09))
		vis.draw_rect(Rect2(knot_x - 5.2, 4.4, 10.4, 11.0), Color("0e0c0a"), false, 1.3)

	# Contact occlusion shadow right between stacked bodies (drawn onto bottom torso only)
	if j.ground_role == "bottom" and j.opponent != null:
		var dx_occ: float = absf(j.opponent.torso.global_position.x - j.torso.global_position.x)
		if dx_occ < 86.0 and j.opponent.torso.global_position.y < j.torso.global_position.y - 8.0:
			var occ_a: float = clampf((1.0 - dx_occ / 86.0) * 0.36, 0.08, 0.36)
			var local_opp: Vector2 = vis.to_local(j.opponent.torso.global_position)
			var occ_pts := PackedVector2Array()
			for i in range(14):
				var ang: float = TAU * float(i) / 14.0
				occ_pts.append(Vector2(clampf(local_opp.x, -14.0, 14.0) + cos(ang) * 20.0, clampf(local_opp.y, -18.0, 20.0) + sin(ang) * 16.0))
			vis.draw_colored_polygon(occ_pts, Color(0.06, 0.05, 0.04, occ_a))

	# Minimal tactile state rings
	if j.is_low_posture() and not j.round_ended and not j.in_ground_exchange:
		vis.draw_arc(Vector2(0.0, 12.0), 28.0, 0.28, PI - 0.28, 16, Color("6ca3d6", 0.52), 2.2)
	if j.framing_active and not j.round_ended:
		vis.draw_arc(Vector2(f * 12.0, -4.0), 26.0, -1.0, 1.0, 14, Color("72c79a", 0.62), 2.6)
	if j.upa_flash > 0.0:
		vis.draw_arc(Vector2(0.0, 16.0), 36.0, 0.0, TAU, 22, Color("5ad1eb", minf(1.0, j.upa_flash * 2.2)), 3.2)
	if j.bogyo_flash > 0.0:
		vis.draw_arc(Vector2(f * 14.0, -4.0), 25.0, -1.1, 1.1, 14, Color("72c79a", j.bogyo_flash * 2.4), 3.6)
	if j.sprawl_flash > 0.0:
		vis.draw_arc(Vector2(f * 10.0, 16.0), 34.0, -0.4, PI + 0.4, 20, Color("48c2e0", minf(1.0, j.sprawl_flash * 2.2)), 3.8)
	if j.kaeshi_flash > 0.0:
		vis.draw_arc(Vector2.ZERO, 35.0, 0.0, TAU, 24, Color("f5b942", minf(1.0, j.kaeshi_flash * 2.0)), 3.8)
	if j.ukemi_flash > 0.0:
		vis.draw_arc(Vector2(-f * 10.0, 6.0), 34.0, -0.2, PI + 0.2, 20, Color("8cd6ad", minf(1.0, j.ukemi_flash * 2.1)), 3.4)


func _draw_belt_chain(vis: Node2D, chain: Array[Vector2], col: Color) -> void:
	var pts := PackedVector2Array()
	for wp: Vector2 in chain:
		pts.append(vis.to_local(wp))
	for i in range(pts.size() - 1):
		var w: float = lerpf(5.8, 3.6, float(i) / float(pts.size() - 1))
		vis.draw_line(pts[i], pts[i + 1], Color("0e0c0a"), w + 1.8)
		vis.draw_line(pts[i], pts[i + 1], col, w)


func _close_poly(poly: PackedVector2Array) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for pt: Vector2 in poly:
		ring.append(pt)
	if poly.size() > 0:
		ring.append(poly[0])
	return ring


func draw_head(j: Judoka, vis: Node2D) -> void:
	var f: float = float(j.facing)
	var rim: Color = _rim_color(j)
	var dazed: bool = j.dazed_timer > 0.0 or j.head_slam_flash > 0.0
	var head_off: Vector2 = _fatigue_jitter(j, 1.35) if dazed else Vector2.ZERO
	if j.ukemi_timer > 0.0:
		head_off += Vector2(f * 3.0, 4.2)
	vis.draw_rect(Rect2(-6.0 + head_off.x * 0.4, 8.5, 12.0, 11.0), j._skin_shade)
	# Sculpted cranium + strong jaw contour
	var skull := PackedVector2Array([
		Vector2(-f * 13.5, -5.0) + head_off,
		Vector2(-f * 9.0, -14.8) + head_off,
		Vector2(f * 3.5, -15.4) + head_off,
		Vector2(f * 13.2, -8.0) + head_off,
		Vector2(f * 14.2, 1.5) + head_off,
		Vector2(f * 11.8, 10.6) + head_off,
		Vector2(f * 4.0, 14.2) + head_off,
		Vector2(-f * 6.5, 11.8) + head_off,
		Vector2(-f * 13.2, 4.0) + head_off,
	])
	vis.draw_colored_polygon(skull, j._skin_color)
	if j.head_slam_flash > 0.0:
		vis.draw_colored_polygon(skull, Color(0.84, 0.34, 0.24, minf(0.32, j.head_slam_flash * 0.6)))
	var jaw_shade := PackedVector2Array([
		Vector2(-f * 13.2, 4.0) + head_off, Vector2(-f * 6.5, 11.8) + head_off,
		Vector2(f * 4.0, 14.2) + head_off, Vector2(f * 2.5, 8.2) + head_off,
		Vector2(-f * 7.0, 3.0) + head_off, Vector2(-f * 12.8, -1.0) + head_off,
	])
	vis.draw_colored_polygon(jaw_shade, j._skin_shade)
	vis.draw_polyline(_close_poly(skull), j._skin_shade.darkened(0.24), 1.5)
	# Serious short hair crop
	var hair := PackedVector2Array([
		Vector2(-f * 14.2, 3.2) + head_off,
		Vector2(-f * 14.6, -5.8) + head_off,
		Vector2(-f * 10.0, -15.6) + head_off,
		Vector2(f * 4.2, -16.2) + head_off,
		Vector2(f * 13.6, -9.2) + head_off,
		Vector2(f * 10.8, -5.6) + head_off,
		Vector2(f * 0.5, -7.2) + head_off,
		Vector2(-f * 7.5, -2.5) + head_off,
		Vector2(-f * 11.5, 3.5) + head_off,
	])
	vis.draw_colored_polygon(hair, j._hair_color)
	vis.draw_arc(Vector2(f * 2.0, -1.5) + head_off, 14.2, -PI * 0.72, -PI * 0.16, 12, rim, 1.5)
	# Ear & expressive brow/eye/nose/mouth
	vis.draw_circle(Vector2(-f * 3.0, 2.2) + head_off, 3.1, j._skin_shade)
	if dazed:
		vis.draw_line(Vector2(f * 3.8, -4.0) + head_off, Vector2(f * 11.8, -0.2) + head_off, j._hair_color, 2.5)
		vis.draw_line(Vector2(f * 6.2, 0.2) + head_off, Vector2(f * 10.8, 2.0) + head_off, j._hair_color, 2.0)
		vis.draw_line(Vector2(f * 6.2, 2.2) + head_off, Vector2(f * 10.8, 0.4) + head_off, j._hair_color, 1.7)
		vis.draw_line(Vector2(f * 6.4, 7.6) + head_off, Vector2(f * 11.6, 5.6) + head_off, j._skin_shade.darkened(0.45), 1.9)
	else:
		vis.draw_line(Vector2(f * 4.2, -3.2) + head_off, Vector2(f * 11.6, -1.2) + head_off, j._hair_color, 2.2)
		vis.draw_line(Vector2(f * 6.8, 0.9) + head_off, Vector2(f * 10.5, 0.9) + head_off, j._hair_color, 1.8)
		vis.draw_line(Vector2(f * 7.0, 6.8) + head_off, Vector2(f * 11.4, 6.3) + head_off, j._skin_shade.darkened(0.38), 1.4)
	vis.draw_line(Vector2(f * 13.3, 0.5) + head_off, Vector2(f * 14.6, 3.6) + head_off, j._skin_shade.darkened(0.28), 1.4)


func _get_world_leg_target(j: Judoka, body: RigidBody2D, is_lead: bool) -> Vector2:
	var f: float = float(j.facing)
	var opp: Judoka = j.opponent
	if opp != null and j.sub_locked_as_attacker:
		match j.active_sub_id:
			"armbar":
				return opp.get_anatomical_anchor("chest" if is_lead else "collar")
			"rear_naked_choke":
				return opp.get_anatomical_anchor("thigh_front" if is_lead else "thigh_back")
			"guillotine":
				return opp.get_anatomical_anchor("hip" if is_lead else "back_waist")
			"arm_triangle":
				var th_at: Vector2 = body.to_global(Vector2(0.0, -32.0))
				return Vector2(th_at.x - f * (58.0 if is_lead else 46.0), -5.0)
			"collar_choke":
				var th_cc: Vector2 = body.to_global(Vector2(0.0, -32.0))
				return Vector2(th_cc.x - f * (26.0 if is_lead else 14.0), -10.5)
			"ankle_lock":
				return opp.get_anatomical_anchor("hip" if is_lead else "thigh_back")
	if opp != null and j.sub_locked_as_defender and (j.active_sub_id == "armbar" or j.active_sub_id == "arm_triangle" or j.active_sub_id == "collar_choke"):
		# The non-trapped leg stays folded low, clearly separated from the top-side attacker.
		var d_hip: Vector2 = j.torso.global_position
		return Vector2(d_hip.x + float(-j.facing) * (48.0 if is_lead else 32.0), -5.5)
	if opp != null and j.sub_locked_as_defender and j.active_sub_id == "guillotine":
		var d_hip_g: Vector2 = j.torso.global_position
		return Vector2(d_hip_g.x - f * (40.0 if is_lead else 28.0), -5.5)
	if opp != null and j.sub_locked_as_defender and j.active_sub_id == "ankle_lock":
		if is_lead:
			return opp.get_anatomical_anchor("chest")
		var d_hip_ak: Vector2 = j.torso.global_position
		return Vector2(d_hip_ak.x + float(-j.facing) * 28.0, -6.5)
	if opp != null and j.ground_role == "top" and j.ground_pos_label == "MONTADA" and not j.sub_locked_as_attacker:
		var th_m: Vector2 = body.to_global(Vector2(0.0, -32.0))
		return Vector2(th_m.x - f * (30.0 if is_lead else 18.0), -10.5)
	if opp != null and j.ground_pos_label == "GUARDIA" and not j.sub_locked_as_attacker and not j.sub_locked_as_defender:
		if j.ground_role == "bottom":
			return opp.get_anatomical_anchor("hip" if is_lead else "back_waist")
		elif j.ground_role == "top":
			var th_g: Vector2 = body.to_global(Vector2(0.0, -32.0))
			return Vector2(th_g.x - f * (28.0 if is_lead else 16.0), -10.5)
	if opp != null and j.ground_pos_label == "ESPALDA" and not j.sub_locked_as_attacker and not j.sub_locked_as_defender:
		if j.ground_role == "top":
			return opp.get_anatomical_anchor("thigh_front" if is_lead else "thigh_back")
		elif j.ground_role == "bottom":
			var d_hip_bc: Vector2 = j.torso.global_position
			return Vector2(d_hip_bc.x + f * (44.0 if is_lead else 30.0), -10.5)
	if opp != null and j.ground_pos_label == "NORTE-SUR" and not j.sub_locked_as_attacker and not j.sub_locked_as_defender:
		var hip_ns: Vector2 = body.to_global(Vector2(0.0, -32.0))
		if j.ground_role == "top":
			return Vector2(hip_ns.x - f * (48.0 if is_lead else 34.0), -10.5)
		elif j.ground_role == "bottom":
			return Vector2(hip_ns.x + f * (42.0 if is_lead else 28.0), -10.5)
	if opp != null and j.active_technique == "osoto" and is_lead and (j.tech_phase == 1 or j.tech_phase == 2):
		return opp.get_anatomical_anchor("ankle_front") + Vector2(f * 18.0, -8.0)
	if j.active_technique == "uchi_mata" and not is_lead and (j.tech_phase == 1 or j.tech_phase == 2):
		return j.torso.to_global(Vector2(-f * 42.0, 4.0))
	if opp != null and j.active_technique == "single_leg_trip" and is_lead and (j.tech_phase == 1 or j.tech_phase == 2):
		return opp.get_anatomical_anchor("ankle_front") + Vector2(f * 10.0, -4.0)
	if j.sprawling_active:
		var hip_w: Vector2 = body.to_global(Vector2(0.0, -32.0))
		return Vector2(hip_w.x - f * (56.0 if is_lead else 44.0), -5.5)
	var is_shooting: bool = j.active_technique == "double_leg" or j.active_technique == "single_leg" or j.active_technique == "single_leg_trip"
	var leg_trapped: bool = opp != null and (((opp.active_technique == "single_leg" or opp.active_technique == "single_leg_trip") and is_lead) or (opp.active_technique == "double_leg" and opp.tech_phase >= 2)) and opp.shoot_timer > 0.0
	if leg_trapped:
		var lift_y: float = 12.0 if (opp.active_technique == "single_leg" or opp.active_technique == "single_leg_trip") else 28.0
		var reach_x: float = 40.0 if (opp.active_technique == "single_leg" or opp.active_technique == "single_leg_trip") else 26.0
		return opp.torso.to_global(Vector2(float(opp.facing) * reach_x, lift_y))
	var grounded_ik: bool = j.stun_timer <= 0.0 and not j.is_downed and absf(j.torso.rotation) < 0.78 and j.active_technique != "osoto" and j.active_technique != "uchi_mata"
	if grounded_ik:
		var hip_world: Vector2 = body.to_global(Vector2(0.0, -32.0))
		var stance_x: float = f * (6.0 if is_lead else -5.0)
		var flex_y: float = 0.0
		if j.is_low_posture() or j.active_technique == "seoi" or is_shooting:
			stance_x = f * (15.0 if is_lead else -19.0)
			flex_y = -2.2
		elif j.tsukuri_timer > 0.0 or j.shoot_timer > 0.0:
			stance_x = f * (18.0 if is_lead else -16.0)
			flex_y = -2.8
		var ankle_world := Vector2(hip_world.x + stance_x, -5.5 + flex_y)
		if absf(j.move_input) > 0.08 and not j.round_ended:
			var swing_val: float = sin(j.walk_phase) * (1.0 if is_lead else -1.0)
			ankle_world.x += swing_val * 7.0
			ankle_world.y -= maxf(0.0, swing_val) * 5.2
		return ankle_world
	return body.to_global(Vector2(0.0, 26.0))


func _get_world_arm_target(j: Judoka, body: RigidBody2D, is_lead: bool) -> Vector2:
	var f: float = float(j.facing)
	var opp: Judoka = j.opponent
	if j.ukemi_timer > 0.0 and not is_lead:
		return Vector2(j.torso.global_position.x - f * 48.0, -4.0)
	if opp != null and j.sub_locked_as_attacker:
		match j.active_sub_id:
			"armbar":
				var w_pt: Vector2 = opp.get_anatomical_anchor("wrist_front")
				return w_pt if is_lead else (w_pt + Vector2(-f * 4.0, -4.0))
			"rear_naked_choke":
				return (opp.get_anatomical_anchor("neck") + Vector2(f * 5.0, -2.0)) if is_lead else (opp.get_anatomical_anchor("head") + Vector2(-f * 10.0, -6.0))
			"guillotine":
				var g_neck: Vector2 = opp.get_anatomical_anchor("neck")
				return g_neck if is_lead else (g_neck + Vector2(f * 2.0, -5.0))
			"arm_triangle":
				var at_neck: Vector2 = opp.get_anatomical_anchor("neck")
				return at_neck if is_lead else (opp.get_anatomical_anchor("head") + Vector2(f * 6.0, -6.0))
			"ankle_lock":
				var ank_pt: Vector2 = opp.get_anatomical_anchor("ankle_front")
				return ank_pt if is_lead else (ank_pt + Vector2(-f * 6.0, -4.0))
			"collar_choke":
				return (opp.get_anatomical_anchor("collar") + Vector2(0.0, -4.0)) if is_lead else (opp.get_anatomical_anchor("neck") + Vector2(-f * 8.0, 2.0))
	if opp != null and j.sub_locked_as_defender:
		if j.active_sub_id == "armbar" and is_lead:
			return opp.get_anatomical_anchor("hip")
		elif j.active_sub_id == "arm_triangle":
			if is_lead:
				return j.get_anatomical_anchor("neck") + Vector2(-f * 6.0, 2.0)
			return j.get_anatomical_anchor("shoulder_front")
		elif j.active_sub_id == "rear_naked_choke":
			return j.get_anatomical_anchor("neck") + Vector2(float(opp.facing) * 4.0, 2.0 if is_lead else 7.0)
		elif j.active_sub_id == "guillotine":
			return opp.get_anatomical_anchor("chest" if is_lead else "shoulder_front")
		return opp.get_anatomical_anchor("chest" if is_lead else "collar")
	if opp != null and j.active_technique == "double_leg" and (j.tech_phase == 1 or j.tech_phase == 2):
		return opp.get_anatomical_anchor("knee_front" if is_lead else "knee_back")
	if opp != null and (j.active_technique == "single_leg" or j.active_technique == "single_leg_trip") and (j.tech_phase == 1 or j.tech_phase == 2):
		return opp.get_anatomical_anchor("knee_front" if is_lead else "ankle_front")
	if opp != null and j.active_technique == "uchi_mata" and (j.tech_phase == 1 or j.tech_phase == 2):
		return opp.get_anatomical_anchor("collar" if is_lead else "elbow_front")
	if opp != null and j.active_technique == "suplex" and (j.tech_phase == 1 or j.tech_phase == 2):
		return opp.get_anatomical_anchor("back_waist" if is_lead else "chest")
	if opp != null and j.active_technique == "seoi" and (j.tech_phase == 1 or j.tech_phase == 2):
		# Hook tight against own shoulder/chest — NEVER overhead military press
		return j.torso.to_global(Vector2(f * (12.0 if is_lead else 5.0), -22.0 if is_lead else -6.0))
	if opp != null and opp.active_technique == "seoi" and j.thrown_timer > 0.0:
		return j.torso.to_global(Vector2(f * 10.0, -8.0))
	if opp != null and j.ground_role == "top" and j.ground_pos_label == "MONTADA" and not j.sub_locked_as_attacker:
		return opp.get_anatomical_anchor("neck" if is_lead else "chest")
	if opp != null and j.ground_pos_label == "GUARDIA" and not j.sub_locked_as_attacker and not j.sub_locked_as_defender:
		if j.ground_role == "top":
			return opp.get_anatomical_anchor("hip" if is_lead else "thigh_front")
		elif j.ground_role == "bottom":
			return opp.get_anatomical_anchor("shoulder_front" if is_lead else "collar")
	if opp != null and j.ground_pos_label == "ESPALDA" and not j.sub_locked_as_attacker and not j.sub_locked_as_defender:
		if j.ground_role == "top":
			return opp.get_anatomical_anchor("chest" if is_lead else "shoulder_front")
		elif j.ground_role == "bottom":
			return j.get_anatomical_anchor("chest")
	if opp != null and j.ground_pos_label == "NORTE-SUR" and not j.sub_locked_as_attacker and not j.sub_locked_as_defender:
		if j.ground_role == "top":
			return opp.torso.to_global(Vector2(float(opp.facing) * 6.0, 4.0)) if is_lead else opp.get_anatomical_anchor("shoulder_front")
		elif j.ground_role == "bottom":
			return opp.get_anatomical_anchor("hip" if is_lead else "shoulder_front")
	if opp != null and j.active_technique == "osoto" and (j.tech_phase == 1 or j.tech_phase == 2):
		return opp.get_anatomical_anchor("collar" if is_lead else "elbow_front")
	if j.framing_active and opp != null:
		return opp.get_anatomical_anchor("chest" if is_lead else "shoulder_front")
	if is_lead and j.is_gripping and opp != null:
		return opp.get_anatomical_anchor("collar")
	if not is_lead and j.is_secondary_gripping and opp != null:
		return opp.get_secondary_target_world_pos()
	if j.stun_timer <= 0.0 and not j.is_downed:
		if j.active_technique == "seoi":
			return j.torso.to_global(Vector2(f * (12.0 if is_lead else 5.0), -22.0 if is_lead else -6.0))
		elif j.active_technique == "osoto":
			return j.torso.to_global(Vector2(f * (34.0 if is_lead else 26.0), -20.0))
		elif j.active_technique == "double_leg" or j.active_technique == "single_leg" or j.active_technique == "single_leg_trip":
			return j.torso.to_global(Vector2(f * (38.0 if is_lead else 30.0), 16.0))
		elif j.active_technique == "uchi_mata":
			return j.torso.to_global(Vector2(f * (36.0 if is_lead else 26.0), -18.0))
		elif j.active_technique == "suplex":
			return j.torso.to_global(Vector2(f * (22.0 if is_lead else 14.0), -4.0))
		elif not j.round_ended:
			return j.torso.to_global(Vector2(f * (29.0 if is_lead else 18.0), -10.0 if is_lead else -2.0))
	return body.to_global(Vector2(f * 5.0, 22.0))


func draw_leg(j: Judoka, body: RigidBody2D, vis: Node2D) -> void:
	var is_lead: bool = body == j._get_lead_leg()
	var f: float = float(j.facing)
	var col: Color = j._gi_main if is_lead else j._gi_shade
	var col_shade: Color = j._gi_shade if is_lead else j._gi_shade.darkened(0.18)
	var skin_col: Color = j._skin_color if is_lead else j._skin_shade
	var skin_dark: Color = j._skin_shade if is_lead else j._skin_shade.darkened(0.18)
	if j.sub_locked_as_defender and j.active_sub_id == "ankle_lock" and not is_lead:
		skin_col = j._skin_shade.darkened(0.12)
		skin_dark = j._skin_shade.darkened(0.38)
	var rim: Color = _rim_color(j) if is_lead else Color(0.0, 0.0, 0.0, 0.0)
	var hip := Vector2(0.0, -32.0)

	var raw_world: Vector2 = _get_world_leg_target(j, body, is_lead)
	raw_world.y = minf(raw_world.y, -9.5)
	var raw_ankle: Vector2 = body.to_local(raw_world)
	if raw_ankle.distance_to(hip) <= 14.0:
		raw_ankle = Vector2(0.0, 26.0)
	var ankle: Vector2 = _blend_ik_target("leg_f" if is_lead else "leg_b", raw_ankle, 22.0)
	ankle += _fatigue_jitter(j, 0.8)
	var ankle_w: Vector2 = body.to_global(ankle)
	if ankle_w.y > -9.5:
		ankle_w.y = -9.5
		ankle = body.to_local(ankle_w)
	ankle = Judoka._clamp_ik_target(hip, ankle, Judoka.LEG_UPPER_LEN + Judoka.LEG_LOWER_LEN - 0.5)
	# Pole-locked bend sign prevents knee inversion across hip midline
	var knee_pole: float = -f
	if j.sub_locked_as_attacker and j.active_sub_id == "armbar" and is_lead:
		knee_pole = f
	var knee: Vector2 = Judoka._solve_2bone_ik(hip, ankle, Judoka.LEG_UPPER_LEN, Judoka.LEG_LOWER_LEN, knee_pole)
	var knee_w: Vector2 = body.to_global(knee)
	if knee_w.y > -9.0:
		knee_w.y = -9.0
		knee = body.to_local(knee_w)

	if j.attire_mode == "nogi":
		var shorts_col: Color = j._shorts_col if is_lead else j._shorts_col.darkened(0.22)
		var mid_thigh: Vector2 = hip.lerp(knee, 0.70)
		_draw_sculpted_seg(vis, hip, mid_thigh, 11.4, 10.6, 9.2, shorts_col, shorts_col.darkened(0.18), j._gi_outline, rim, 1.6)
		_draw_sculpted_seg(vis, mid_thigh, knee, 8.2, 7.6, 6.8, skin_col, skin_dark, j._skin_shade.darkened(0.24), rim, 1.3)
		_draw_sculpted_seg(vis, knee, ankle, 7.0, 7.8, 4.9, skin_col, skin_dark, j._skin_shade.darkened(0.24), rim, 1.3)
		vis.draw_circle(knee, 6.6, skin_col)
		vis.draw_arc(knee, 6.4, -0.7, 0.7, 8, j._skin_shade.darkened(0.2), 1.2)
		var s_dir: Vector2 = (mid_thigh - hip).normalized()
		var s_perp := Vector2(-s_dir.y, s_dir.x)
		vis.draw_line(mid_thigh - s_perp * 9.0, mid_thigh + s_perp * 9.0, j._gi_lapel, 2.0)
	else:
		_draw_sculpted_seg(vis, hip, knee, 11.8, 11.2, 9.8, col, col_shade, j._gi_outline, rim, 1.6)
		_draw_sculpted_seg(vis, knee, ankle, 9.8, 9.2, 8.0, col, col_shade, j._gi_outline, rim, 1.6)
		vis.draw_circle(knee, 9.0, col)
		vis.draw_line(knee + Vector2(-f * 4.5, 0.0), knee + Vector2(f * 3.8, 2.0), j._gi_lapel.darkened(0.25), 1.6)
		var shin_dir: Vector2 = (ankle - knee).normalized()
		var shin_perp := Vector2(-shin_dir.y, shin_dir.x)
		vis.draw_line(ankle - shin_dir * 3.6 - shin_perp * 8.0, ankle - shin_dir * 3.6 + shin_perp * 8.0, j._gi_lapel.darkened(0.18), 2.0)

	# Bare foot with arch & toe slope
	var foot_poly := PackedVector2Array([
		ankle + Vector2(-f * 6.0, -1.2),
		ankle + Vector2(f * 5.2, -1.2),
		ankle + Vector2(f * 14.0, 5.8),
		ankle + Vector2(f * 12.6, 9.4),
		ankle + Vector2(f * 2.0, 8.6),
		ankle + Vector2(-f * 6.6, 9.4),
	])
	vis.draw_colored_polygon(foot_poly, skin_col)
	vis.draw_polyline(_close_poly(foot_poly), j._skin_shade.darkened(0.26), 1.3)


func draw_arm(j: Judoka, body: RigidBody2D, vis: Node2D) -> void:
	var is_lead: bool = body == j._get_lead_arm()
	var f: float = float(j.facing)
	var col: Color = j._gi_main if is_lead else j._gi_shade
	var col_shade: Color = j._gi_shade if is_lead else j._gi_shade.darkened(0.18)
	var skin_col: Color = j._skin_color if is_lead else j._skin_shade
	var skin_dark: Color = j._skin_shade if is_lead else j._skin_shade.darkened(0.18)
	var rim: Color = _rim_color(j) if is_lead else Color(0.0, 0.0, 0.0, 0.0)
	var shoulder := Vector2(0.0, -22.0)

	var raw_hand: Vector2 = body.to_local(_get_world_arm_target(j, body, is_lead))
	var hand: Vector2 = _blend_ik_target("arm_f" if is_lead else "arm_b", raw_hand, 26.0)
	hand += _fatigue_jitter(j, 1.0)
	hand = Judoka._clamp_ik_target(shoulder, hand, Judoka.ARM_UPPER_LEN + Judoka.ARM_LOWER_LEN - 0.5)
	var elbow_pole: float = f
	var elbow: Vector2 = Judoka._solve_2bone_ik(shoulder, hand, Judoka.ARM_UPPER_LEN, Judoka.ARM_LOWER_LEN, elbow_pole)

	if j.attire_mode == "nogi" and j.wrestling_singlet:
		vis.draw_circle(shoulder, 8.6, skin_col)
		_draw_sculpted_seg(vis, shoulder, elbow, 8.0, 8.4, 6.4, skin_col, skin_dark, j._skin_shade.darkened(0.24), rim, 1.4)
		_draw_sculpted_seg(vis, elbow, hand, 6.0, 6.6, 4.4, skin_col, skin_dark, j._skin_shade.darkened(0.24), rim, 1.4)
		vis.draw_circle(elbow, 6.2, skin_col)
		vis.draw_arc(elbow, 6.2, 0.0, TAU, 12, j._skin_shade.darkened(0.22), 1.0)
	elif j.attire_mode == "nogi":
		var rash_col: Color = j._accent_col if is_lead else j._accent_col.darkened(0.22)
		var short_sleeve_end: Vector2 = shoulder.lerp(elbow, 0.58)
		_draw_sculpted_seg(vis, shoulder, short_sleeve_end, 9.2, 8.8, 7.6, rash_col, rash_col.darkened(0.20), j._gi_outline, rim, 1.6)
		_draw_sculpted_seg(vis, short_sleeve_end, elbow, 6.8, 7.2, 5.4, skin_col, skin_dark, j._skin_shade.darkened(0.24), rim, 1.3)
		_draw_sculpted_seg(vis, elbow, hand, 5.6, 6.2, 4.2, skin_col, skin_dark, j._skin_shade.darkened(0.24), rim, 1.3)
		vis.draw_circle(elbow, 5.2, skin_col)
	else:
		_draw_sculpted_seg(vis, shoulder, elbow, 10.0, 9.4, 8.2, col, col_shade, j._gi_outline, rim, 1.6)
		var cuff_pt: Vector2 = elbow + (hand - elbow) * 0.72
		_draw_sculpted_seg(vis, elbow, cuff_pt, 8.4, 8.0, 7.0, col, col_shade, j._gi_outline, rim, 1.6)
		vis.draw_circle(elbow, 7.8, col)
		vis.draw_line(elbow - Vector2(f * 3.0, 2.0), elbow + Vector2(f * 3.2, 2.2), j._gi_lapel.darkened(0.25), 1.5)
		_draw_sculpted_seg(vis, cuff_pt, hand, 5.4, 5.2, 4.4, skin_col, skin_dark, j._skin_shade.darkened(0.24), rim, 1.3)

	vis.draw_circle(hand, 6.8, skin_col)
	vis.draw_arc(hand, 6.8, 0.0, TAU, 16, j._skin_shade.darkened(0.28), 1.4)
	if is_lead and j.is_gripping:
		vis.draw_arc(hand, 8.4, 0.0, TAU, 16, Color("e3b24c"), 2.0)
	elif not is_lead and j.is_secondary_gripping:
		vis.draw_arc(hand, 7.6, 0.0, TAU, 16, Color("5ad1eb") if j.is_sweaty_slip() else Color("e3b24c"), 1.8)
	if j.grip_break_flash > 0.0 and is_lead:
		vis.draw_arc(hand, 13.5, 0.0, TAU, 16, Color("e06a4a", j.grip_break_flash * 3.0), 2.6)
	if j.ukemi_timer > 0.10 and not is_lead:
		vis.draw_arc(hand, 12.0 + (0.28 - j.ukemi_timer) * 42.0, 0.0, TAU, 14, Color("8cd6ad", clampf(j.ukemi_timer * 3.2, 0.0, 0.85)), 2.4)
