class_name UiThemeBuilder
extends RefCounted

const BG_DARK: Color = Color("11151D")
const BG_ELEV: Color = Color("181E2B")
const BG_DEEP: Color = Color("0B0E14")
const GOLD: Color = Color("E5B857")
const GOLD_BRIGHT: Color = Color("F7D47A")
const CRIMSON: Color = Color("D63A32")
const CRIMSON_HOVER: Color = Color("EA4C43")
const WASHI: Color = Color("F2EFE7")
const MUTED: Color = Color("9AA3B5")

const FONT_REGULAR_PATH: String = "res://assets/fonts/DejaVuSansCondensed.ttf"
const FONT_BOLD_PATH: String = "res://assets/fonts/DejaVuSansCondensed-Bold.ttf"
const THEME_PATH: String = "res://resources/dojo_theme.tres"


static func load_font(path: String) -> Font:
	if ResourceLoader.exists(path):
		var f: Font = load(path) as Font
		if f != null:
			return f
	var sys := SystemFont.new()
	sys.font_names = PackedStringArray(["DejaVu Sans Condensed", "Liberation Sans Narrow", "Noto Sans", "Sans-Serif"])
	if path == FONT_BOLD_PATH:
		sys.font_weight = 700
	return sys


static func _make_box(bg: Color, border: Color, bw: int = 1, bw_bottom: int = 2, radius: int = 4, pad_h: float = 16.0, pad_v: float = 10.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = bw
	sb.border_width_top = bw
	sb.border_width_right = bw
	sb.border_width_bottom = bw_bottom
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_right = radius
	sb.corner_radius_bottom_left = radius
	sb.content_margin_left = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_right = pad_h
	sb.content_margin_bottom = pad_v
	return sb


static func make_panel_transparent(pad_l: float, pad_t: float, pad_r: float, pad_b: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	sb.content_margin_left = pad_l
	sb.content_margin_top = pad_t
	sb.content_margin_right = pad_r
	sb.content_margin_bottom = pad_b
	return sb


static func make_hero_button(state: String = "normal") -> StyleBoxFlat:
	var bg: Color = CRIMSON
	var border: Color = GOLD
	var lw: int = 6
	var bw_b: int = 3
	if state == "hover":
		bg = CRIMSON_HOVER
		border = GOLD_BRIGHT
		lw = 8
		bw_b = 3
	elif state == "pressed":
		bg = CRIMSON.darkened(0.24)
		border = GOLD
		lw = 6
		bw_b = 1
	var sb := _make_box(bg, border, 0, bw_b, 3, 22.0, 12.0)
	sb.border_width_left = lw
	sb.border_width_top = 1
	sb.border_width_right = 1
	return sb


static func make_nav_ribbon(state: String = "normal") -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.corner_radius_top_left = 2
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_right = 4
	sb.corner_radius_bottom_left = 2
	sb.content_margin_left = 18.0
	sb.content_margin_top = 8.0
	sb.content_margin_right = 16.0
	sb.content_margin_bottom = 8.0
	if state == "hover":
		sb.bg_color = Color(0.15, 0.20, 0.29, 0.92)
		sb.border_color = GOLD_BRIGHT
		sb.border_width_left = 6
		sb.border_width_bottom = 2
	elif state == "pressed":
		sb.bg_color = Color(0.22, 0.11, 0.11, 0.94)
		sb.border_color = CRIMSON
		sb.border_width_left = 6
		sb.border_width_bottom = 1
	else:
		sb.bg_color = Color(0.095, 0.125, 0.18, 0.56)
		sb.border_color = Color(0.42, 0.48, 0.60, 0.55)
		sb.border_width_left = 3
		sb.border_width_bottom = 1
	return sb


static func make_broadcast_card(accent: Color = GOLD) -> StyleBoxFlat:
	var sb := _make_box(Color(0.067, 0.085, 0.125, 0.90), Color(0.32, 0.37, 0.48, 0.55), 1, 2, 4, 14.0, 10.0)
	sb.border_width_top = 4
	sb.border_color = accent
	return sb


static func make_pill_button(hover: bool = false) -> StyleBoxFlat:
	var bg: Color = Color(0.18, 0.22, 0.31, 0.94) if hover else Color(0.08, 0.105, 0.155, 0.86)
	var bd: Color = GOLD_BRIGHT if hover else Color(GOLD.r, GOLD.g, GOLD.b, 0.62)
	return _make_box(bg, bd, 1, 2 if hover else 1, 14, 14.0, 5.0)


static func make_primary_normal() -> StyleBoxFlat:
	return make_hero_button("normal")


static func make_primary_hover() -> StyleBoxFlat:
	return make_hero_button("hover")


static func make_primary_pressed() -> StyleBoxFlat:
	return make_hero_button("pressed")


static func make_secondary_normal() -> StyleBoxFlat:
	var sb := _make_box(BG_ELEV, Color(0.36, 0.42, 0.54, 0.62), 1, 2, 3, 16.0, 9.0)
	sb.border_width_left = 3
	return sb


static func make_secondary_hover() -> StyleBoxFlat:
	var sb := _make_box(Color(0.15, 0.20, 0.29, 0.96), GOLD_BRIGHT, 1, 2, 3, 16.0, 9.0)
	sb.border_width_left = 5
	return sb


static func make_mini_normal() -> StyleBoxFlat:
	return _make_box(Color(0.09, 0.118, 0.17, 0.80), Color(GOLD.r, GOLD.g, GOLD.b, 0.34), 1, 1, 3, 8.0, 3.0)


static func make_mini_hover() -> StyleBoxFlat:
	return _make_box(Color(0.16, 0.21, 0.30, 0.95), GOLD_BRIGHT, 1, 2, 3, 8.0, 3.0)


static func make_locked_button() -> StyleBoxFlat:
	var sb := _make_box(Color(0.065, 0.082, 0.118, 0.72), Color(0.34, 0.38, 0.46, 0.38), 1, 1, 3, 18.0, 8.0)
	sb.border_width_left = 3
	return sb


static func make_selected_style() -> StyleBoxFlat:
	var sb := _make_box(Color(0.24, 0.18, 0.09, 0.96), GOLD_BRIGHT, 1, 3, 3, 16.0, 9.0)
	sb.border_width_left = 5
	return sb


static func make_card_style(selected: bool) -> StyleBoxFlat:
	if selected:
		var sb_sel := _make_box(Color(0.15, 0.13, 0.09, 0.96), GOLD_BRIGHT, 1, 3, 4, 14.0, 11.0)
		sb_sel.border_width_left = 5
		return sb_sel
	var sb := _make_box(Color(0.075, 0.095, 0.138, 0.90), Color(0.34, 0.39, 0.50, 0.55), 1, 2, 4, 14.0, 11.0)
	sb.border_width_left = 3
	return sb


static func make_belt_style(belt_col: Color, selected: bool) -> StyleBoxFlat:
	var bg: Color = Color(0.17, 0.20, 0.27, 0.96) if selected else BG_ELEV
	# Keep the belt-colored bottom band independent of the gold focus outline.
	var sb: StyleBoxFlat = _make_box(bg, belt_col, 2 if selected else 1, 6, 4, 10.0, 10.0)
	sb.border_color = belt_col
	sb.border_width_bottom = 6
	return sb


static func build_dojo_theme() -> Theme:
	var theme := Theme.new()
	var reg_font: Font = load_font(FONT_REGULAR_PATH)
	var bold_font: Font = load_font(FONT_BOLD_PATH)

	theme.default_font = reg_font
	theme.default_font_size = 16

	theme.set_color("font_color", "Label", WASHI)
	theme.set_font("font", "Label", reg_font)
	theme.set_font_size("font_size", "Label", 16)

	theme.set_font("font", "Button", bold_font)
	theme.set_font_size("font_size", "Button", 18)
	theme.set_color("font_color", "Button", WASHI)
	theme.set_color("font_hover_color", "Button", Color("FFFBF0"))
	theme.set_color("font_focus_color", "Button", Color("FFFBF0"))
	theme.set_color("font_pressed_color", "Button", GOLD_BRIGHT)
	theme.set_color("font_disabled_color", "Button", MUTED.darkened(0.32))
	theme.set_stylebox("normal", "Button", make_secondary_normal())
	theme.set_stylebox("hover", "Button", make_secondary_hover())
	theme.set_stylebox("pressed", "Button", _make_box(BG_DEEP, CRIMSON, 1, 2, 3, 16.0, 9.0))
	theme.set_stylebox("focus", "Button", _make_box(Color(0.0, 0.0, 0.0, 0.0), GOLD_BRIGHT, 1, 2, 3, 16.0, 9.0))
	theme.set_stylebox("disabled", "Button", make_locked_button())

	var modal_sb := _make_box(Color(0.067, 0.082, 0.114, 0.94), Color(GOLD.r, GOLD.g, GOLD.b, 0.72), 1, 3, 5, 20.0, 16.0)
	modal_sb.border_width_top = 4
	theme.set_stylebox("panel", "PanelContainer", modal_sb)

	var sl_bg: StyleBoxFlat = _make_box(BG_DEEP, Color(0.36, 0.42, 0.54, 0.55), 1, 1, 3, 0.0, 5.0)
	var sl_fill: StyleBoxFlat = _make_box(CRIMSON, GOLD, 0, 0, 3, 0.0, 5.0)
	var sl_hi: StyleBoxFlat = _make_box(GOLD_BRIGHT, WASHI, 0, 0, 3, 0.0, 5.0)
	theme.set_stylebox("slider", "HSlider", sl_bg)
	theme.set_stylebox("grabber_area", "HSlider", sl_fill)
	theme.set_stylebox("grabber_area_highlight", "HSlider", sl_hi)

	theme.set_font("font", "CheckButton", bold_font)
	theme.set_font_size("font_size", "CheckButton", 17)
	theme.set_color("font_color", "CheckButton", WASHI)
	theme.set_color("font_hover_color", "CheckButton", GOLD_BRIGHT)
	theme.set_color("font_focus_color", "CheckButton", GOLD_BRIGHT)
	theme.set_stylebox("normal", "CheckButton", _make_box(BG_ELEV, Color(0.36, 0.42, 0.54, 0.58), 1, 2, 3, 14.0, 8.0))
	theme.set_stylebox("hover", "CheckButton", _make_box(Color(0.15, 0.20, 0.29, 0.96), GOLD_BRIGHT, 1, 2, 3, 14.0, 8.0))
	theme.set_stylebox("pressed", "CheckButton", _make_box(Color(0.20, 0.14, 0.09, 0.95), GOLD, 1, 2, 3, 14.0, 8.0))
	theme.set_stylebox("focus", "CheckButton", _make_box(Color(0.0, 0.0, 0.0, 0.0), GOLD_BRIGHT, 1, 2, 3, 14.0, 8.0))

	var sep := StyleBoxLine.new()
	sep.color = Color(GOLD.r, GOLD.g, GOLD.b, 0.50)
	sep.thickness = 2
	theme.set_stylebox("separator", "HSeparator", sep)

	return theme


static func get_dojo_theme() -> Theme:
	if ResourceLoader.exists(THEME_PATH):
		var loaded: Theme = load(THEME_PATH) as Theme
		if loaded != null:
			return loaded
	return build_dojo_theme()


static func apply_primary_button(btn: Button) -> void:
	btn.add_theme_font_override("font", load_font(FONT_BOLD_PATH))
	btn.add_theme_stylebox_override("normal", make_primary_normal())
	btn.add_theme_stylebox_override("hover", make_primary_hover())
	btn.add_theme_stylebox_override("pressed", make_primary_pressed())
	btn.add_theme_stylebox_override("focus", _make_box(Color(0.0, 0.0, 0.0, 0.0), GOLD_BRIGHT, 2, 2, 3, 22.0, 12.0))


static func apply_nav_button(btn: Button) -> void:
	btn.add_theme_font_override("font", load_font(FONT_BOLD_PATH))
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_stylebox_override("normal", make_nav_ribbon("normal"))
	btn.add_theme_stylebox_override("hover", make_nav_ribbon("hover"))
	btn.add_theme_stylebox_override("pressed", make_nav_ribbon("pressed"))
	btn.add_theme_stylebox_override("focus", make_nav_ribbon("hover"))


static func apply_toggle_button(btn: Button, selected: bool) -> void:
	btn.add_theme_stylebox_override("normal", make_selected_style() if selected else make_secondary_normal())
	btn.add_theme_stylebox_override("hover", make_selected_style() if selected else make_secondary_hover())
	btn.add_theme_color_override("font_color", GOLD_BRIGHT if selected else WASHI)
