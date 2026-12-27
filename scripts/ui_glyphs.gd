class_name UiGlyphs
extends RefCounted


class ModeIcon extends Control:
	var mode_id: String = "judo"
	var accent: Color = UiThemeBuilder.GOLD

	func _init(p_mode: String = "judo") -> void:
		mode_id = p_mode
		custom_minimum_size = Vector2(36.0, 36.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var r: float = minf(size.x, size.y) * 0.42
		draw_circle(c, r + 1.5, Color(0.08, 0.06, 0.05, 0.72))
		draw_arc(c, r + 1.5, 0.0, TAU, 24, accent, 2.0)
		if mode_id == "judo":
			# Torii gate silhouette
			draw_line(c + Vector2(-r * 0.65, -r * 0.35), c + Vector2(r * 0.65, -r * 0.35), UiThemeBuilder.WASHI, 2.8)
			draw_line(c + Vector2(-r * 0.48, -r * 0.08), c + Vector2(r * 0.48, -r * 0.08), UiThemeBuilder.WASHI, 2.0)
			draw_line(c + Vector2(-r * 0.38, -r * 0.32), c + Vector2(-r * 0.38, r * 0.55), accent, 2.4)
			draw_line(c + Vector2(r * 0.38, -r * 0.32), c + Vector2(r * 0.38, r * 0.55), accent, 2.4)
		elif mode_id == "sub_only":
			# Locked triangle choke ring
			var pts := PackedVector2Array([
				c + Vector2(0.0, -r * 0.58),
				c + Vector2(r * 0.56, r * 0.42),
				c + Vector2(-r * 0.56, r * 0.42),
				c + Vector2(0.0, -r * 0.58),
			])
			draw_polyline(pts, accent, 2.4)
			draw_circle(c + Vector2(0.0, r * 0.08), r * 0.16, UiThemeBuilder.CRIMSON)
		elif mode_id == "grappling":
			# Interlocked diagonal diamond (points + ground)
			var d_pts := PackedVector2Array([
				c + Vector2(0.0, -r * 0.55),
				c + Vector2(r * 0.55, 0.0),
				c + Vector2(0.0, r * 0.55),
				c + Vector2(-r * 0.55, 0.0),
				c + Vector2(0.0, -r * 0.55),
			])
			draw_polyline(d_pts, UiThemeBuilder.WASHI, 2.2)
			draw_line(c + Vector2(-r * 0.32, 0.0), c + Vector2(r * 0.32, 0.0), accent, 2.4)
			draw_line(c + Vector2(0.0, -r * 0.32), c + Vector2(0.0, r * 0.32), accent, 2.4)
		else:
			# Wrestling mat circle + center slash
			draw_circle(c, r * 0.56, Color("234c96"))
			draw_arc(c, r * 0.56, 0.0, TAU, 20, UiThemeBuilder.WASHI, 2.0)
			draw_arc(c, r * 0.25, 0.0, TAU, 16, UiThemeBuilder.CRIMSON, 2.4)


class MouseGlyph extends Control:
	var highlight: String = "left"

	func _init(p_highlight: String = "left") -> void:
		highlight = p_highlight
		custom_minimum_size = Vector2(28.0, 36.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w: float = 20.0
		var h: float = 30.0
		var x0: float = (size.x - w) * 0.5
		var y0: float = (size.y - h) * 0.5
		draw_rect(Rect2(x0, y0, w, h), UiThemeBuilder.BG_DEEP)
		if highlight == "left":
			draw_rect(Rect2(x0 + 2.0, y0 + 2.0, w * 0.5 - 2.5, 11.0), UiThemeBuilder.GOLD)
		elif highlight == "right":
			draw_rect(Rect2(x0 + w * 0.5 + 0.5, y0 + 2.0, w * 0.5 - 2.5, 11.0), UiThemeBuilder.GOLD)
		elif highlight == "mid":
			draw_rect(Rect2(x0 + w * 0.5 - 2.5, y0 + 3.0, 5.0, 9.0), UiThemeBuilder.GOLD)
		draw_rect(Rect2(x0, y0, w, h), UiThemeBuilder.WASHI, false, 1.8)
		draw_line(Vector2(x0, y0 + 13.0), Vector2(x0 + w, y0 + 13.0), UiThemeBuilder.WASHI, 1.4)
		draw_line(Vector2(x0 + w * 0.5, y0), Vector2(x0 + w * 0.5, y0 + 13.0), UiThemeBuilder.WASHI, 1.4)


static func make_keycap(label_text: String, accent_border: Color = UiThemeBuilder.GOLD) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = UiThemeBuilder.BG_DEEP
	sb.border_color = accent_border
	sb.border_width_left = 1
	sb.border_width_top = 1
	sb.border_width_right = 2
	sb.border_width_bottom = 3
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_right = 4
	sb.corner_radius_bottom_left = 4
	sb.content_margin_left = 9.0
	sb.content_margin_top = 4.0
	sb.content_margin_right = 9.0
	sb.content_margin_bottom = 4.0
	pc.add_theme_stylebox_override("panel", sb)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lbl := Label.new()
	lbl.text = label_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH))
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", UiThemeBuilder.WASHI)
	pc.add_child(lbl)
	return pc
