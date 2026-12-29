class_name MenuFxOverlay
extends Control

const SLATE_TOP: Color = Color("11151D")
const SLATE_BOT: Color = Color("161B26")
const CRIMSON: Color = Color("D63A32")
const GOLD: Color = Color("E5B857")
const GOLD_BRIGHT: Color = Color("F7D47A")
const WASHI: Color = Color("F2EFE7")

var _sweeps: Array[Dictionary] = []
var _bursts: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _ribbon_text: String = ""
var _ribbon_anchor: Vector2 = Vector2.ZERO
var _ribbon_alpha: float = 0.0
var _ribbon_slide: float = 0.0
var _ribbon_active: bool = false
var _ribbon_accent: Color = GOLD
var _wipe_active: bool = false
var _wipe_t: float = 0.0
var _wipe_dur: float = 0.28
var _wipe_accent: Color = CRIMSON
var _flash_t: float = 0.0
var _flash_dur: float = 0.26
var _flash_accent: Color = GOLD_BRIGHT
var _font_bold: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_font_bold = UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH)


func shutdown() -> void:
	_sweeps.clear()
	_bursts.clear()
	_sparks.clear()
	_ribbon_text = ""
	_ribbon_active = false
	_ribbon_alpha = 0.0
	_wipe_active = false
	_wipe_t = 0.0
	_flash_t = 0.0
	set_process(false)


func trigger_vs_flash(accent: Color = GOLD_BRIGHT, duration: float = 0.26) -> void:
	_flash_dur = maxf(0.12, duration)
	_flash_t = _flash_dur
	_flash_accent = accent
	queue_redraw()


func play_diagonal_wipe(duration: float = 0.28, accent: Color = CRIMSON) -> void:
	_wipe_dur = clampf(duration, 0.18, 0.45)
	_wipe_t = 0.0
	_wipe_accent = accent
	_wipe_active = true
	queue_redraw()


func get_wipe_progress() -> float:
	if not _wipe_active:
		return -1.0
	return clampf(_wipe_t / maxf(0.001, _wipe_dur), 0.0, 1.0)


func is_wipe_active() -> bool:
	return _wipe_active


func clear_ribbon() -> void:
	_ribbon_active = false
	_ribbon_text = ""


func clear_wipe() -> void:
	_wipe_active = false
	_wipe_t = 0.0
	_flash_t = 0.0
	queue_redraw()


func trigger_hover_fx(btn: Control, context_tag: String = "", accent: Color = GOLD_BRIGHT) -> void:
	if btn == null or not is_instance_valid(btn):
		return
	var rect: Rect2 = btn.get_global_rect()
	if rect.size.x < 2.0 or rect.size.y < 2.0:
		rect = Rect2(btn.global_position, Vector2(maxf(120.0, btn.custom_minimum_size.x), maxf(36.0, btn.custom_minimum_size.y)))
	_sweeps.append({
		"rect": rect,
		"t": 0.0,
		"dur": 0.28,
		"color": accent,
	})
	if context_tag != "" and rect.position.y > 8.0:
		_ribbon_text = context_tag
		_ribbon_anchor = Vector2(rect.end.x + 18.0, rect.get_center().y)
		_ribbon_accent = accent
		_ribbon_active = true
		_ribbon_slide = 1.0
	queue_redraw()


func trigger_click_fx(btn: Control, accent: Color = GOLD_BRIGHT) -> void:
	if btn == null or not is_instance_valid(btn):
		return
	var rect: Rect2 = btn.get_global_rect()
	if rect.size.x < 2.0 or rect.size.y < 2.0:
		rect = Rect2(btn.global_position, Vector2(maxf(120.0, btn.custom_minimum_size.x), maxf(36.0, btn.custom_minimum_size.y)))
	var center: Vector2 = rect.get_center()
	_bursts.append({
		"rect": rect,
		"t": 0.0,
		"dur": 0.28,
		"color": accent,
	})
	for i in range(10):
		var ang: float = TAU * float(i) / 10.0 + (0.18 if i % 2 == 0 else -0.12)
		var spd: float = 115.0 + float((i * 37) % 95)
		var start_x: float = lerpf(rect.position.x + 8.0, rect.end.x - 8.0, float(i) / 9.0)
		var start_y: float = center.y + (-8.0 if i % 2 == 0 else 8.0)
		_sparks.append({
			"pos": Vector2(start_x, start_y),
			"vel": Vector2(cos(ang) * spd + 45.0, sin(ang) * spd * 0.55),
			"len": 10.0 + float((i * 11) % 10),
			"t": 0.0,
			"dur": 0.24 + float(i % 3) * 0.04,
			"color": GOLD_BRIGHT if i % 2 == 0 else CRIMSON.lightened(0.18),
		})
	queue_redraw()


func _process(delta: float) -> void:
	var dirty: bool = false
	var idx: int = _sweeps.size() - 1
	while idx >= 0:
		var sw: Dictionary = _sweeps[idx]
		var nt: float = float(sw["t"]) + delta
		if nt >= float(sw["dur"]):
			_sweeps.remove_at(idx)
		else:
			sw["t"] = nt
		dirty = true
		idx -= 1

	idx = _bursts.size() - 1
	while idx >= 0:
		var b: Dictionary = _bursts[idx]
		var nt_b: float = float(b["t"]) + delta
		if nt_b >= float(b["dur"]):
			_bursts.remove_at(idx)
		else:
			b["t"] = nt_b
		dirty = true
		idx -= 1

	idx = _sparks.size() - 1
	while idx >= 0:
		var sp: Dictionary = _sparks[idx]
		var nt_s: float = float(sp["t"]) + delta
		if nt_s >= float(sp["dur"]):
			_sparks.remove_at(idx)
		else:
			sp["t"] = nt_s
			sp["pos"] = Vector2(sp["pos"]) + Vector2(sp["vel"]) * delta
			sp["vel"] = Vector2(sp["vel"]) * 0.90
		dirty = true
		idx -= 1

	if _ribbon_active:
		if _ribbon_alpha < 0.999 or _ribbon_slide > 0.001:
			dirty = true
		_ribbon_alpha = minf(1.0, _ribbon_alpha + delta * 9.5)
		_ribbon_slide = move_toward(_ribbon_slide, 0.0, delta * 7.2)
	elif _ribbon_alpha > 0.001:
		_ribbon_alpha = maxf(0.0, _ribbon_alpha - delta * 8.0)
		dirty = true

	if _wipe_active:
		_wipe_t += delta
		if _wipe_t >= _wipe_dur:
			_wipe_active = false
			_wipe_t = 0.0
		dirty = true

	if _flash_t > 0.0:
		_flash_t = maxf(0.0, _flash_t - delta)
		dirty = true

	if dirty:
		queue_redraw()


func _draw() -> void:
	var vp_xform: Transform2D = get_global_transform_with_canvas().affine_inverse()
	for sw: Dictionary in _sweeps:
		var gr: Rect2 = sw["rect"]
		var r := Rect2(vp_xform * gr.position, gr.size)
		var p: float = clampf(float(sw["t"]) / float(sw["dur"]), 0.0, 1.0)
		var ease_p: float = 1.0 - pow(1.0 - p, 3.0)
		var band_w: float = maxf(36.0, r.size.x * 0.24)
		var sx: float = lerpf(r.position.x - band_w * 1.2, r.end.x + band_w * 0.4, ease_p)
		var skew: float = 16.0
		var col: Color = sw["color"]
		var alpha: float = sin(p * PI) * 0.42
		var poly := PackedVector2Array([
			Vector2(clampf(sx, r.position.x, r.end.x), r.position.y),
			Vector2(clampf(sx + band_w, r.position.x, r.end.x), r.position.y),
			Vector2(clampf(sx + band_w - skew, r.position.x, r.end.x), r.end.y),
			Vector2(clampf(sx - skew, r.position.x, r.end.x), r.end.y),
		])
		draw_colored_polygon(poly, Color(col.r, col.g, col.b, alpha))
		# Crisp leading highlight hairline
		var lead_x_top: float = clampf(sx + band_w, r.position.x, r.end.x)
		var lead_x_bot: float = clampf(sx + band_w - skew, r.position.x, r.end.x)
		if lead_x_top > r.position.x + 1.0 and lead_x_top < r.end.x - 1.0:
			draw_line(Vector2(lead_x_top, r.position.y), Vector2(lead_x_bot, r.end.y), Color(1.0, 0.96, 0.84, alpha * 1.65), 2.0)

	for b: Dictionary in _bursts:
		var gr_b: Rect2 = b["rect"]
		var rb := Rect2(vp_xform * gr_b.position, gr_b.size)
		var pb: float = clampf(float(b["t"]) / float(b["dur"]), 0.0, 1.0)
		var grow: float = (1.0 - pow(1.0 - pb, 3.0)) * 22.0
		var ab: float = (1.0 - pb) * 0.92
		var cb: Color = b["color"]
		var ex := Rect2(rb.position - Vector2(grow, grow * 0.45), rb.size + Vector2(grow * 2.0, grow * 0.9))
		draw_rect(ex, Color(cb.r, cb.g, cb.b, ab), false, lerpf(3.2, 1.0, pb))
		# Diagonal speed slashes emerging from right flank
		var slash_x: float = rb.end.x + 6.0 + grow * 1.5
		var cy: float = rb.get_center().y
		draw_line(Vector2(slash_x, cy - 12.0), Vector2(slash_x + 18.0, cy - 22.0), Color(GOLD_BRIGHT.r, GOLD_BRIGHT.g, GOLD_BRIGHT.b, ab), 2.4)
		draw_line(Vector2(slash_x + 4.0, cy + 4.0), Vector2(slash_x + 26.0, cy + 2.0), Color(CRIMSON.r, CRIMSON.g, CRIMSON.b, ab), 2.6)
		draw_line(Vector2(slash_x, cy + 14.0), Vector2(slash_x + 16.0, cy + 24.0), Color(WASHI.r, WASHI.g, WASHI.b, ab * 0.8), 1.8)

	for sp: Dictionary in _sparks:
		var ps: float = clampf(float(sp["t"]) / float(sp["dur"]), 0.0, 1.0)
		var p_loc: Vector2 = vp_xform * Vector2(sp["pos"])
		var v_dir: Vector2 = Vector2(sp["vel"]).normalized()
		var seg_len: float = float(sp["len"]) * (1.0 - ps * 0.5)
		var cs: Color = sp["color"]
		draw_line(p_loc - v_dir * seg_len, p_loc, Color(cs.r, cs.g, cs.b, (1.0 - ps) * 0.95), lerpf(2.8, 0.8, ps))

	if _ribbon_alpha > 0.01 and _ribbon_text != "" and _font_bold != null:
		var vp_sz: Vector2 = size if size.x > 10.0 else get_viewport_rect().size
		var anchor_l: Vector2 = vp_xform * _ribbon_anchor
		var fsize: int = 13
		var str_sz: Vector2 = _font_bold.get_string_size(_ribbon_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
		var pad_x: float = 16.0
		var box_w: float = str_sz.x + pad_x * 2.0
		var box_h: float = 28.0
		var bx: float = anchor_l.x + 36.0 + _ribbon_slide * 18.0
		var max_x: float = maxf(24.0, vp_sz.x - box_w - 24.0)
		bx = clampf(bx, 24.0, max_x)
		var by: float = clampf(anchor_l.y - box_h * 0.5, 24.0, maxf(24.0, vp_sz.y - box_h - 24.0))
		var skew_r: float = 10.0
		var card := PackedVector2Array([
			Vector2(bx + skew_r, by),
			Vector2(bx + box_w + skew_r, by),
			Vector2(bx + box_w, by + box_h),
			Vector2(bx, by + box_h),
		])
		draw_colored_polygon(card, Color(0.06, 0.08, 0.12, 0.90 * _ribbon_alpha))
		var acc_bar := PackedVector2Array([
			Vector2(bx + skew_r, by),
			Vector2(bx + skew_r + 5.0, by),
			Vector2(bx + 5.0, by + box_h),
			Vector2(bx, by + box_h),
		])
		draw_colored_polygon(acc_bar, Color(_ribbon_accent.r, _ribbon_accent.g, _ribbon_accent.b, _ribbon_alpha))
		draw_polyline(PackedVector2Array([card[0], card[1], card[2], card[3], card[0]]), Color(GOLD.r, GOLD.g, GOLD.b, 0.45 * _ribbon_alpha), 1.2)
		draw_string(_font_bold, Vector2(bx + pad_x + 2.0, by + box_h * 0.5 + 4.5), _ribbon_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color(WASHI.r, WASHI.g, WASHI.b, _ribbon_alpha))

	if _wipe_active:
		var vp_w_sz: Vector2 = size if size.x > 10.0 else get_viewport_rect().size
		var pw: float = clampf(_wipe_t / maxf(0.001, _wipe_dur), 0.0, 1.0)
		var ease_w: float = 1.0 - pow(1.0 - pw, 2.2) if pw < 0.5 else pow((pw - 0.5) * 2.0, 1.8) * 0.5 + 0.5
		var band_width: float = vp_w_sz.x * 0.52
		var skew_w: float = 210.0
		var center_x: float = lerpf(-band_width - skew_w, vp_w_sz.x + band_width + skew_w, ease_w)
		var left_top: float = center_x - band_width * 0.5 + skew_w * 0.5
		var right_top: float = center_x + band_width * 0.5 + skew_w * 0.5
		var left_bot: float = center_x - band_width * 0.5 - skew_w * 0.5
		var right_bot: float = center_x + band_width * 0.5 - skew_w * 0.5
		var fade_w: float = clampf(sin(pw * PI) * 1.35, 0.0, 1.0)
		var sash := PackedVector2Array([
			Vector2(left_top, -4.0),
			Vector2(right_top, -4.0),
			Vector2(right_bot, vp_w_sz.y + 4.0),
			Vector2(left_bot, vp_w_sz.y + 4.0),
		])
		draw_colored_polygon(sash, Color(0.05, 0.07, 0.11, 0.94 * fade_w))
		draw_line(Vector2(right_top - 12.0, -4.0), Vector2(right_bot - 12.0, vp_w_sz.y + 4.0), Color(_wipe_accent.r, _wipe_accent.g, _wipe_accent.b, 0.95 * fade_w), 7.0)
		draw_line(Vector2(right_top, -4.0), Vector2(right_bot, vp_w_sz.y + 4.0), Color(GOLD_BRIGHT.r, GOLD_BRIGHT.g, GOLD_BRIGHT.b, 0.96 * fade_w), 4.0)
		draw_line(Vector2(left_top, -4.0), Vector2(left_bot, vp_w_sz.y + 4.0), Color(GOLD.r, GOLD.g, GOLD.b, 0.88 * fade_w), 3.5)
		draw_line(Vector2(left_top + 10.0, -4.0), Vector2(left_bot + 10.0, vp_w_sz.y + 4.0), Color(_wipe_accent.r, _wipe_accent.g, _wipe_accent.b, 0.85 * fade_w), 5.0)

	if _flash_t > 0.0:
		var vp_f: Vector2 = size if size.x > 10.0 else get_viewport_rect().size
		var fp: float = clampf(_flash_t / maxf(0.001, _flash_dur), 0.0, 1.0)
		var f_cy: float = vp_f.y * 0.5
		draw_rect(Rect2(Vector2.ZERO, vp_f), Color(_flash_accent.r, _flash_accent.g, _flash_accent.b, 0.16 * fp))
		var h_band: float = lerpf(8.0, 52.0, fp)
		draw_rect(Rect2(0.0, f_cy - h_band * 0.5, vp_f.x, h_band), Color(CRIMSON.r, CRIMSON.g, CRIMSON.b, 0.22 * fp))
		draw_line(Vector2(0.0, f_cy), Vector2(vp_f.x, f_cy), Color(GOLD_BRIGHT.r, GOLD_BRIGHT.g, GOLD_BRIGHT.b, 0.42 * fp), 2.0)


static func draw_title_rail_chrome(target: Control, rail_size: Vector2) -> void:
	if target == null or rail_size.x < 10.0 or rail_size.y < 10.0:
		return
	var h: float = rail_size.y
	var top_x: float = rail_size.x + 28.0
	var bot_x: float = rail_size.x - 36.0
	# Soft drop shadow extending onto the live dojo sparing arena
	var sh_poly := PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(top_x + 24.0, 0.0),
		Vector2(bot_x + 24.0, h),
		Vector2(0.0, h),
	])
	target.draw_colored_polygon(sh_poly, Color(0.02, 0.03, 0.05, 0.42))

	# Primary diagonal slate silhouette
	var main_poly := PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(top_x, 0.0),
		Vector2(bot_x, h),
		Vector2(0.0, h),
	])
	target.draw_colored_polygon(main_poly, Color(SLATE_TOP.r, SLATE_TOP.g, SLATE_TOP.b, 0.94))

	# Lower-half subtle tonal band for championship depth
	var band_poly := PackedVector2Array([
		Vector2(0.0, h * 0.34),
		Vector2(lerpf(top_x, bot_x, 0.34), h * 0.34),
		Vector2(bot_x, h),
		Vector2(0.0, h),
	])
	target.draw_colored_polygon(band_poly, Color(SLATE_BOT.r, SLATE_BOT.g, SLATE_BOT.b, 0.56))

	# Subtle angled speed/canvas hatch lines across panel interior
	for i in range(18):
		var y0: float = float(i) * 48.0 - 40.0
		var x_lim_top: float = lerpf(top_x, bot_x, clampf(y0 / h, 0.0, 1.0)) - 22.0
		var y1: float = y0 + 180.0
		var x0: float = maxf(0.0, x_lim_top - 280.0)
		var x_end: float = maxf(0.0, lerpf(top_x, bot_x, clampf(y1 / h, 0.0, 1.0)) - 14.0)
		target.draw_line(Vector2(x0, y0), Vector2(x_end, y1), Color(1.0, 1.0, 1.0, 0.025), 2.0)

	# Upper-left crimson diagonal energy flash behind title emblem
	var flash_poly := PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(minf(top_x - 36.0, 290.0), 0.0),
		Vector2(0.0, 195.0),
	])
	target.draw_colored_polygon(flash_poly, Color(CRIMSON.r, CRIMSON.g, CRIMSON.b, 0.16))

	# Crisp double diagonal edge stripe: Crimson inner + Champion Gold outer
	target.draw_line(Vector2(top_x - 10.0, 0.0), Vector2(bot_x - 10.0, h), Color(CRIMSON.r, CRIMSON.g, CRIMSON.b, 0.92), 4.5)
	target.draw_line(Vector2(top_x, 0.0), Vector2(bot_x, h), Color(GOLD.r, GOLD.g, GOLD.b, 0.95), 3.0)
	target.draw_line(Vector2(top_x + 7.0, 0.0), Vector2(bot_x + 7.0, h), Color(GOLD_BRIGHT.r, GOLD_BRIGHT.g, GOLD_BRIGHT.b, 0.25), 1.4)


static func draw_side_panel_chrome(target: Control, panel_size: Vector2) -> void:
	if target == null or panel_size.x < 10.0 or panel_size.y < 10.0:
		return
	var h: float = panel_size.y
	var top_x: float = panel_size.x + 16.0
	var bot_x: float = panel_size.x - 34.0
	var sh_poly := PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(top_x + 18.0, 0.0),
		Vector2(bot_x + 18.0, h),
		Vector2(0.0, h),
	])
	target.draw_colored_polygon(sh_poly, Color(0.02, 0.03, 0.05, 0.36))
	var main_poly := PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(top_x, 0.0),
		Vector2(bot_x, h),
		Vector2(0.0, h),
	])
	target.draw_colored_polygon(main_poly, Color(SLATE_TOP.r, SLATE_TOP.g, SLATE_TOP.b, 0.94))
	target.draw_line(Vector2(top_x - 8.0, 0.0), Vector2(bot_x - 8.0, h), Color(CRIMSON.r, CRIMSON.g, CRIMSON.b, 0.85), 3.5)
	target.draw_line(Vector2(top_x, 0.0), Vector2(bot_x, h), Color(GOLD.r, GOLD.g, GOLD.b, 0.90), 2.5)
