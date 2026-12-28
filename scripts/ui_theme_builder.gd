class_name UiThemeBuilder
extends RefCounted

const BG_DARK: Color = Color("1A1410")
const BG_ELEV: Color = Color("241C16")
const BG_DEEP: Color = Color("120E0B")
const GOLD: Color = Color("D9A94E")
const GOLD_BRIGHT: Color = Color("F0C86B")
const CRIMSON: Color = Color("A83228")
const CRIMSON_HOVER: Color = Color("C43E32")
const WASHI: Color = Color("F2E8D0")
const MUTED: Color = Color("B8AD96")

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


static func _make_box(bg: Color, border: Color, bw: int = 1, bw_bottom: int = 2, radius: int = 5, pad_h: float = 16.0, pad_v: float = 10.0) -> StyleBoxFlat:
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


static func make_primary_normal() -> StyleBoxFlat:
	return _make_box(CRIMSON, GOLD, 1, 3, 5, 22.0, 12.0)


static func make_primary_hover() -> StyleBoxFlat:
	return _make_box(CRIMSON_HOVER, GOLD_BRIGHT, 2, 3, 5, 22.0, 12.0)


static func make_primary_pressed() -> StyleBoxFlat:
	return _make_box(CRIMSON.darkened(0.24), GOLD, 2, 2, 5, 22.0, 12.0)


static func make_secondary_normal() -> StyleBoxFlat:
	return _make_box(BG_ELEV, GOLD.darkened(0.32), 1, 2, 5, 18.0, 10.0)


static func make_secondary_hover() -> StyleBoxFlat:
	return _make_box(BG_ELEV.lightened(0.10), GOLD_BRIGHT, 2, 3, 5, 18.0, 10.0)


static func make_mini_normal() -> StyleBoxFlat:
	return _make_box(Color(BG_ELEV.r, BG_ELEV.g, BG_ELEV.b, 0.72), Color(GOLD.r, GOLD.g, GOLD.b, 0.36), 1, 1, 4, 8.0, 3.0)


static func make_mini_hover() -> StyleBoxFlat:
	return _make_box(BG_ELEV.lightened(0.10), GOLD_BRIGHT, 1, 2, 4, 8.0, 3.0)


static func make_locked_button() -> StyleBoxFlat:
	return _make_box(Color(0.085, 0.068, 0.056, 0.85), Color(0.42, 0.35, 0.25, 0.45), 1, 1, 5, 16.0, 10.0)


static func make_selected_style() -> StyleBoxFlat:
	return _make_box(GOLD.darkened(0.35), GOLD_BRIGHT, 2, 3, 5, 18.0, 10.0)


static func make_card_style(selected: bool) -> StyleBoxFlat:
	if selected:
		return _make_box(Color(0.22, 0.16, 0.10, 0.96), GOLD_BRIGHT, 2, 4, 6, 14.0, 12.0)
	return _make_box(Color(0.11, 0.085, 0.07, 0.90), Color(0.45, 0.36, 0.24, 0.72), 1, 2, 6, 14.0, 12.0)


static func make_belt_style(belt_col: Color, selected: bool) -> StyleBoxFlat:
	var bg: Color = Color(0.24, 0.18, 0.11, 0.96) if selected else BG_ELEV
	# Keep the belt-colored bottom band independent of the gold focus outline.
	var sb: StyleBoxFlat = _make_box(bg, belt_col, 2 if selected else 1, 6, 5, 10.0, 10.0)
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
	theme.set_color("font_hover_color", "Button", Color("FFF8E7"))
	theme.set_color("font_focus_color", "Button", Color("FFF8E7"))
	theme.set_color("font_pressed_color", "Button", GOLD_BRIGHT)
	theme.set_color("font_disabled_color", "Button", MUTED.darkened(0.35))
	theme.set_stylebox("normal", "Button", make_secondary_normal())
	theme.set_stylebox("hover", "Button", make_secondary_hover())
	theme.set_stylebox("pressed", "Button", _make_box(BG_DEEP, GOLD, 2, 2, 5, 18.0, 10.0))
	theme.set_stylebox("focus", "Button", _make_box(Color(0.22, 0.17, 0.12, 0.0), GOLD_BRIGHT, 2, 2, 5, 18.0, 10.0))
	theme.set_stylebox("disabled", "Button", _make_box(BG_DEEP.lightened(0.04), MUTED.darkened(0.55), 1, 1, 5, 18.0, 10.0))

	theme.set_stylebox("panel", "PanelContainer", _make_box(Color(0.102, 0.078, 0.063, 0.90), GOLD.darkened(0.18), 2, 3, 6, 18.0, 14.0))

	var sl_bg: StyleBoxFlat = _make_box(BG_DEEP, GOLD.darkened(0.38), 1, 1, 4, 0.0, 5.0)
	var sl_fill: StyleBoxFlat = _make_box(GOLD, GOLD_BRIGHT, 0, 0, 4, 0.0, 5.0)
	var sl_hi: StyleBoxFlat = _make_box(GOLD_BRIGHT, WASHI, 0, 0, 4, 0.0, 5.0)
	theme.set_stylebox("slider", "HSlider", sl_bg)
	theme.set_stylebox("grabber_area", "HSlider", sl_fill)
	theme.set_stylebox("grabber_area_highlight", "HSlider", sl_hi)

	theme.set_font("font", "CheckButton", bold_font)
	theme.set_font_size("font_size", "CheckButton", 17)
	theme.set_color("font_color", "CheckButton", WASHI)
	theme.set_color("font_hover_color", "CheckButton", GOLD_BRIGHT)
	theme.set_color("font_focus_color", "CheckButton", GOLD_BRIGHT)
	theme.set_stylebox("normal", "CheckButton", _make_box(BG_ELEV, GOLD.darkened(0.35), 1, 2, 5, 14.0, 8.0))
	theme.set_stylebox("hover", "CheckButton", _make_box(BG_ELEV.lightened(0.08), GOLD_BRIGHT, 2, 2, 5, 14.0, 8.0))
	theme.set_stylebox("pressed", "CheckButton", _make_box(Color(0.24, 0.17, 0.11, 0.95), GOLD, 2, 2, 5, 14.0, 8.0))
	theme.set_stylebox("focus", "CheckButton", _make_box(Color(0.0, 0.0, 0.0, 0.0), GOLD_BRIGHT, 2, 2, 5, 14.0, 8.0))

	var sep := StyleBoxLine.new()
	sep.color = Color(GOLD.r, GOLD.g, GOLD.b, 0.42)
	sep.thickness = 1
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
	btn.add_theme_stylebox_override("focus", _make_box(Color(0.0, 0.0, 0.0, 0.0), GOLD_BRIGHT, 2, 2, 5, 22.0, 12.0))


static func apply_toggle_button(btn: Button, selected: bool) -> void:
	btn.add_theme_stylebox_override("normal", make_selected_style() if selected else make_secondary_normal())
	btn.add_theme_stylebox_override("hover", make_selected_style() if selected else make_secondary_hover())
	btn.add_theme_color_override("font_color", GOLD_BRIGHT if selected else WASHI)
