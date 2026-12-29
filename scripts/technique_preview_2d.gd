class_name TechniquePreview2D
extends Control

const CATEGORIES: Array[String] = ["throws", "ground", "subs"]

const TECHNIQUES: Array[Dictionary] = [
	# Proyecciones y Derribos (throws)
	{
		"id": "seoi", "cat": "throws", "name": "Seoi-nage",
		"modes": ["Judo", "Sub Only", "Grappling", "Wrestling"], "attires": ["GI", "NO-GI"],
		"key_slot": "throw", "key_note": "con agarre o kuzushi",
		"exec": "Con el rival desequilibrado (kuzushi), entra con cadera bajo su centro y gira sobre tu hombro.",
		"defend": "Pulsa S al ver el destello de entrada para bloquear (Bogyo) o responder con Kaeshi.",
		"control": "Cadera / Hombro",
	},
	{
		"id": "osoto", "cat": "throws", "name": "Osoto-gari",
		"modes": ["Judo", "Sub Only", "Grappling", "Wrestling"], "attires": ["GI", "NO-GI"],
		"key_slot": "osoto", "key_note": "atajo directo con agarre",
		"exec": "Carga el peso hacia atrás del rival y siega su pierna adelantada con un péndulo explosivo.",
		"defend": "Baja postura (S) para frenar el retroceso y evita quedar con el peso en los talones.",
		"control": "Talón / Solapa",
	},
	{
		"id": "double_leg", "cat": "throws", "name": "Double Leg",
		"modes": ["Sub Only", "Grappling", "Wrestling"], "attires": ["GI", "NO-GI"],
		"key_slot": "leg_attack", "key_note": "ilegal en Judo",
		"exec": "Baja el nivel, penetra hacia ambas piernas y empuja lateralmente para sentarlo en el tatami.",
		"defend": "Mantén S (Sprawl) en cuanto el atacante baje la cabeza para aplastar sus hombros.",
		"control": "Muslos / Cadera",
	},
	{
		"id": "single_leg", "cat": "throws", "name": "Single Leg",
		"modes": ["Sub Only", "Grappling", "Wrestling"], "attires": ["GI", "NO-GI"],
		"key_slot": "leg_attack", "key_note": "a media distancia · ilegal en Judo",
		"exec": "Asegura una pierna del rival con ambas manos, despega su base y barre el apoyo.",
		"defend": "Sprawl rápido (S) o encuadra distancia con A/D para romper el agarre en la rodilla.",
		"control": "Rodilla / Tobillo",
	},
	{
		"id": "kaeshi", "cat": "throws", "name": "Kaeshi",
		"modes": ["Judo", "Sub Only", "Grappling", "Wrestling"], "attires": ["GI", "NO-GI"],
		"key_slot": "throw", "key_note": "durante la ventana de Tsukuri rival",
		"exec": "Espera el aviso dorado de ataque enemigo y pulsa Proyectar para redirigir su propia fuerza.",
		"defend": "No ataques sin desequilibrar primero al oponente; recupera postura con A/D.",
		"control": "Centro de gravedad",
	},
	# Suelo (ground)
	{
		"id": "guard", "cat": "ground", "name": "Guardia",
		"modes": ["Sub Only", "Grappling", "Wrestling"], "attires": ["GI", "NO-GI"],
		"key_slot": "move", "key_note": "en suelo tras derribo",
		"exec": "Desde abajo usa A/D para fugarte de cadera y S para framing, frenando la presión rival.",
		"defend": "Desde arriba empuja con A/D y ejecuta Paso pesado para superar sus piernas.",
		"control": "Cadera / Marcos",
	},
	{
		"id": "mount", "cat": "ground", "name": "Montada",
		"modes": ["Sub Only", "Grappling", "Wrestling"], "attires": ["GI", "NO-GI"],
		"key_slot": "throw", "key_note": "arriba · +4 pts Grappling / Near Fall Wrestling",
		"exec": "Consolida el torso sobre el pecho rival manteniendo peso bajo y caderas pesadas.",
		"defend": "Protege codos con S y espera una brecha de stamina para lanzar Puente Upa.",
		"control": "Pecho / Clavículas",
	},
	{
		"id": "back_control", "cat": "ground", "name": "Espalda",
		"modes": ["Sub Only", "Grappling", "Wrestling"], "attires": ["GI", "NO-GI"],
		"key_slot": "move", "key_note": "arriba · +4 pts Grappling",
		"exec": "Rodea el tronco por detrás controlando ganchos en cadera para preparar Mataleón o Solapa.",
		"defend": "Pega la barbilla al pecho (S) y desliza hombros al tatami para romper el control.",
		"control": "Cuello / Ganchos",
	},
	{
		"id": "pin", "cat": "ground", "name": "Pin (Wrestling)",
		"modes": ["Wrestling"], "attires": ["GI", "NO-GI"],
		"key_slot": "grip", "key_note": "mantén presión 2.2 s en Montada",
		"exec": "Con el rival de espaldas y ventaja alta, mantén Agarrar o Atajo para completar la cuenta.",
		"defend": "Hacer puente (Proyectar/Upa) y Framing (S) frena y reinicia el contador.",
		"control": "Escápulas / Tatami",
	},
	{
		"id": "upa", "cat": "ground", "name": "Puente Upa / Escape",
		"modes": ["Sub Only", "Grappling", "Wrestling"], "attires": ["GI", "NO-GI"],
		"key_slot": "throw", "key_note": "desde abajo · W para ponerse de pie",
		"exec": "Clava talones y eleva cadera de golpe para invertir al rival; mantén W con poco peso encima.",
		"defend": "Ensancha tu base con Sprawl (S) en cuanto notes la elevación de cadera rival.",
		"control": "Base / Caderas",
	},
	# Sumisiones (subs)
	{
		"id": "guillotine", "cat": "subs", "name": "Guillotina",
		"modes": ["Sub Only", "Grappling"], "attires": ["GI", "NO-GI"],
		"key_slot": "leg_attack", "key_note": "en scramble o guardia · tap-out",
		"exec": "Atrapa la cabeza bajo tu axila, cierra el antebrazo bajo la barbilla y alinea con A/D apretando.",
		"defend": "Mantén S y desplaza tu cursor opuesto al punto dulce para reducir presión y escapar.",
		"control": "Cuello anterior",
	},
	{
		"id": "rear_naked_choke", "cat": "subs", "name": "Mataleón",
		"modes": ["Sub Only", "Grappling"], "attires": ["GI", "NO-GI"],
		"key_slot": "leg_attack", "key_note": "desde Espalda · tap-out",
		"exec": "Con ganchos puestos detrás del rival, desliza el antebrazo bajo el cuello y mantén presión.",
		"defend": "Defiende manos con S, busca el ángulo de escape y rompe la llave en ventana abierta.",
		"control": "Cuello posterior",
	},
	{
		"id": "arm_triangle", "cat": "subs", "name": "Triángulo de Brazo",
		"modes": ["Sub Only", "Grappling"], "attires": ["GI", "NO-GI"],
		"key_slot": "leg_attack", "key_note": "desde Montada · tap-out",
		"exec": "Cruza el brazo rival contra su propio cuello y baja el pecho encima para comprimir.",
		"defend": "No dejes tu brazo cruzado; pulsa S y gira hombro para crear espacio respirable.",
		"control": "Hombro + Cuello",
	},
	{
		"id": "ankle_lock", "cat": "subs", "name": "Llave de Tobillo",
		"modes": ["Sub Only", "Grappling"], "attires": ["GI", "NO-GI"],
		"key_slot": "leg_attack", "key_note": "desde Guardia · tap-out",
		"exec": "Envuelve el empeine rival bajo el antebrazo y extiende el arco lumbar manteniendo tensión.",
		"defend": "Carga peso hacia adelante (A/D) y defiende (S) para liberar el ángulo del talón.",
		"control": "Tendón / Tobillo",
	},
	{
		"id": "armbar", "cat": "subs", "name": "Armbar",
		"modes": ["Sub Only", "Grappling"], "attires": ["GI", "NO-GI"],
		"key_slot": "leg_attack", "key_note": "desde Montada · tap-out",
		"exec": "Pasa pierna sobre la cabeza rival, controla la muñeca y extiende el codo elevando cadera.",
		"defend": "Junta tus codos pronto con S y escapa antes de que se estire por completo el brazo.",
		"control": "Codo / Muñeca",
	},
	{
		"id": "collar_choke", "cat": "subs", "name": "Solapa (Gi)",
		"modes": ["Sub Only", "Grappling"], "attires": ["GI"],
		"key_slot": "leg_attack", "key_note": "exclusiva de GI (kimono)",
		"exec": "Usa las solapas del kimono cruzadas en X para cerrar la arteria con palanca constante.",
		"defend": "Rompe el agarre de cuello con S y evita ceder la espalda o montura en GI.",
		"control": "Solapa / Cuello",
	},
]

const P1_BODY: Color = Color("F2E8D0")
const P1_SHADE: Color = Color("C8BEAA")
const P1_OUT: Color = Color("1E1813")
const P2_BODY: Color = Color("346FD1")
const P2_SHADE: Color = Color("1E468A")
const P2_OUT: Color = Color("0D192E")
const GOLD_COL: Color = Color("E6B856")
const RED_COL: Color = Color("D94B3B")

var technique_id: String = "seoi"
var compact_mode: bool = false
var _phase: float = 0.0
var _font: Font


static func get_techniques_by_category(cat: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: Dictionary in TECHNIQUES:
		if str(t["cat"]) == cat:
			out.append(t)
	return out


static func get_technique(tid: String) -> Dictionary:
	for t: Dictionary in TECHNIQUES:
		if str(t["id"]) == tid:
			return t
	return TECHNIQUES[0]


func set_technique(tid: String) -> void:
	technique_id = tid
	_phase = 0.0
	queue_redraw()


func _ready() -> void:
	_font = UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_phase = fmod(_phase + delta * 0.42, 1.0)
	queue_redraw()


func _draw_fighter(
	hip: Vector2,
	shoulder: Vector2,
	head: Vector2,
	elbow: Vector2,
	hand: Vector2,
	knee: Vector2,
	foot: Vector2,
	body_col: Color,
	shade_col: Color,
	out_col: Color,
	belt_col: Color
) -> void:
	# Back silhouette outline pass
	draw_line(hip, knee, out_col, 14.0, true)
	draw_line(knee, foot, out_col, 12.0, true)
	draw_line(hip, shoulder, out_col, 20.0, true)
	draw_line(shoulder, elbow, out_col, 11.5, true)
	draw_line(elbow, hand, out_col, 10.0, true)
	draw_circle(head, 12.5, out_col)

	# Colored fill pass
	draw_line(hip, knee, shade_col, 9.5, true)
	draw_line(knee, foot, body_col, 8.0, true)
	draw_line(hip, shoulder, body_col, 15.0, true)
	draw_line(shoulder, elbow, body_col, 7.5, true)
	draw_line(elbow, hand, Color("D9A782"), 6.2, true)
	draw_circle(hand, 4.0, Color("D9A782"))
	draw_circle(foot, 4.2, Color("D9A782"))
	draw_circle(head, 10.0, Color("D9A782"))
	draw_arc(head, 10.0, -PI * 0.9, -PI * 0.1, 10, Color("241F1B"), 3.2)

	# Subtle belt mark near hip
	var belt_dir: Vector2 = (shoulder - hip).normalized()
	var belt_perp: Vector2 = Vector2(-belt_dir.y, belt_dir.x)
	draw_line(hip - belt_perp * 7.5 + belt_dir * 4.0, hip + belt_perp * 7.5 + belt_dir * 4.0, belt_col, 4.6)


func _draw_arrow(from_pt: Vector2, to_pt: Vector2, col: Color) -> void:
	draw_line(from_pt, to_pt, col, 2.8, true)
	var d: Vector2 = (to_pt - from_pt).normalized()
	var p: Vector2 = Vector2(-d.y, d.x)
	draw_colored_polygon(PackedVector2Array([to_pt, to_pt - d * 10.0 + p * 5.0, to_pt - d * 10.0 - p * 5.0]), col)


func _draw_pulse_point(pt: Vector2, col: Color) -> void:
	var wave: float = 0.5 + 0.5 * sin(_phase * TAU * 2.0)
	draw_arc(pt, 9.0 + wave * 9.0, 0.0, TAU, 24, Color(col.r, col.g, col.b, 0.85 - wave * 0.4), 2.2)
	draw_circle(pt, 4.2, col)


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 10.0 or h < 10.0:
		return

	# Dojo mat frame backdrop
	draw_rect(Rect2(Vector2.ZERO, size), Color("16120E"))
	draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color("D9A94E", 0.55), false, 2.0)
	var mat_y: float = h - 42.0
	draw_rect(Rect2(2.0, mat_y, w - 4.0, 40.0), Color("7A774C"))
	draw_line(Vector2(2.0, mat_y), Vector2(w - 2.0, mat_y), Color("A83228"), 3.0)
	var mid_x: float = w * 0.5
	draw_line(Vector2(mid_x - 180.0, mat_y + 18.0), Vector2(mid_x + 180.0, mat_y + 18.0), Color("4F4E32", 0.5), 1.5)

	# Smooth eased loop 0 -> 1 -> 0
	var s: float = 0.5 - 0.5 * cos(_phase * TAU)
	var act: float = clampf(smoothstep(0.18, 0.72, _phase) * (1.0 - smoothstep(0.86, 1.0, _phase)), 0.0, 1.0)
	var cx: float = mid_x
	var focus_pt := Vector2(cx, mat_y - 54.0)

	match technique_id:
		"seoi":
			var p1_hip := Vector2(cx - 32.0 + act * 22.0, mat_y - 58.0 + act * 14.0)
			var p1_sh := p1_hip + Vector2(10.0 + act * 28.0, -48.0 + act * 12.0)
			var p2_hip := Vector2(cx + 30.0 - act * 68.0, mat_y - 60.0 - sin(act * PI) * 52.0 + act * 42.0)
			var p2_sh := p2_hip + Vector2(-8.0 - act * 42.0, -46.0 + act * 48.0)
			_draw_fighter(p2_hip, p2_sh, p2_sh + Vector2(0.0, -16.0), p2_sh + Vector2(-18.0, 12.0), p1_sh, p2_hip + Vector2(-14.0, 30.0), Vector2(p2_hip.x - 6.0, minf(mat_y - 2.0, p2_hip.y + 58.0)), P2_BODY, P2_SHADE, P2_OUT, Color("204080"))
			_draw_fighter(p1_hip, p1_sh, p1_sh + Vector2(10.0, -15.0), p1_sh + Vector2(22.0, 8.0), p2_sh, p1_hip + Vector2(18.0, 26.0), Vector2(p1_hip.x - 6.0, mat_y - 2.0), P1_BODY, P1_SHADE, P1_OUT, Color("1F1D1A"))
			focus_pt = p1_sh
			_draw_arrow(Vector2(cx + 42.0, mat_y - 122.0), Vector2(cx - 72.0, mat_y - 98.0), GOLD_COL)
		"osoto":
			var p1_hip := Vector2(cx - 34.0 + act * 18.0, mat_y - 60.0)
			var p1_sh := p1_hip + Vector2(18.0 * act, -48.0 + act * 14.0)
			var leg_swing: float = lerpf(0.0, 44.0, act)
			var p2_hip := Vector2(cx + 30.0 + act * 26.0, mat_y - 58.0 + act * 36.0)
			var p2_sh := p2_hip + Vector2(act * 44.0, -48.0 + act * 38.0)
			_draw_fighter(p2_hip, p2_sh, p2_sh + Vector2(10.0, -14.0), p2_sh + Vector2(-16.0, 12.0), p1_sh, p2_hip + Vector2(-14.0 - act * 22.0, 28.0), Vector2(p2_hip.x - 16.0 - act * 42.0, mat_y - 4.0 - act * 16.0), P2_BODY, P2_SHADE, P2_OUT, Color("204080"))
			_draw_fighter(p1_hip, p1_sh, p1_sh + Vector2(10.0, -16.0), p1_sh + Vector2(24.0, 8.0), p2_sh, p1_hip + Vector2(24.0 + leg_swing * 0.5, 22.0 - act * 8.0), Vector2(p1_hip.x + 12.0 + leg_swing, mat_y - 2.0 - act * 18.0), P1_BODY, P1_SHADE, P1_OUT, Color("1F1D1A"))
			focus_pt = Vector2(p2_hip.x - 12.0, mat_y - 24.0)
			_draw_arrow(Vector2(cx + 22.0, mat_y - 118.0), Vector2(cx + 96.0, mat_y - 84.0), GOLD_COL)
		"double_leg", "single_leg":
			var low_y: float = 18.0 * act
			var p1_hip := Vector2(cx - 88.0 + act * 62.0, mat_y - 52.0 + low_y)
			var p1_sh := p1_hip + Vector2(36.0 + act * 14.0, -28.0 + act * 12.0)
			var p2_hip := Vector2(cx + 28.0 + act * 44.0, mat_y - 60.0 + act * 38.0)
			var p2_sh := p2_hip + Vector2(act * 28.0, -48.0 + act * 26.0)
			var grip_y: float = 34.0 if technique_id == "double_leg" else 22.0
			_draw_fighter(p2_hip, p2_sh, p2_sh + Vector2(4.0, -16.0), p2_sh + Vector2(-18.0, 14.0), p1_sh, p2_hip + Vector2(-10.0, 26.0), Vector2(p2_hip.x + 12.0, mat_y - 2.0), P2_BODY, P2_SHADE, P2_OUT, Color("204080"))
			_draw_fighter(p1_hip, p1_sh, p1_sh + Vector2(14.0, -8.0), p1_sh + Vector2(20.0, 10.0), Vector2(p2_hip.x - 8.0, p2_hip.y + grip_y * 0.5), p1_hip + Vector2(12.0, 26.0), Vector2(p1_hip.x - 18.0, mat_y - 2.0), P1_BODY, P1_SHADE, P1_OUT, Color("1F1D1A"))
			focus_pt = Vector2(p2_hip.x - 8.0, p2_hip.y + grip_y * 0.45)
			_draw_arrow(Vector2(cx - 72.0, mat_y - 84.0), Vector2(cx + 42.0, mat_y - 84.0), GOLD_COL)
		"kaeshi":
			var p2_hip := Vector2(cx + 12.0 - act * 38.0, mat_y - 54.0 + act * 32.0)
			var p2_sh := p2_hip + Vector2(-24.0 - act * 20.0, -34.0 + act * 30.0)
			var p1_hip := Vector2(cx - 32.0 + act * 18.0, mat_y - 62.0)
			var p1_sh := p1_hip + Vector2(-12.0 + act * 20.0, -48.0)
			_draw_fighter(p2_hip, p2_sh, p2_sh + Vector2(-10.0, -14.0), p2_sh + Vector2(18.0, 8.0), p1_sh, p2_hip + Vector2(14.0, 28.0), Vector2(p2_hip.x + 28.0, mat_y - 2.0), P2_BODY, P2_SHADE, P2_OUT, Color("204080"))
			_draw_fighter(p1_hip, p1_sh, p1_sh + Vector2(8.0, -16.0), p1_sh + Vector2(20.0, 10.0), p2_hip, p1_hip + Vector2(16.0, 30.0), Vector2(p1_hip.x - 10.0, mat_y - 2.0), P1_BODY, P1_SHADE, P1_OUT, Color("1F1D1A"))
			focus_pt = p1_sh + Vector2(16.0, 8.0)
			_draw_arrow(Vector2(cx + 44.0, mat_y - 98.0), Vector2(cx - 56.0, mat_y - 98.0), GOLD_COL)
		"guard", "upa":
			var lift: float = sin(act * PI) * 28.0 if technique_id == "upa" else s * 8.0
			var p1_hip := Vector2(cx - 8.0, mat_y - 16.0 - lift)
			var p1_sh := Vector2(cx - 56.0, mat_y - 16.0 - lift * 0.2)
			var p2_hip := Vector2(cx + 28.0 - act * (42.0 if technique_id == "upa" else 8.0), mat_y - 46.0 - lift * 0.6)
			var p2_sh := p2_hip + Vector2(-42.0, -34.0 + s * 8.0)
			_draw_fighter(p1_hip, p1_sh, p1_sh + Vector2(-16.0, -4.0), p1_sh + Vector2(18.0, -20.0), p2_sh + Vector2(0.0, 8.0), Vector2(cx + 22.0, mat_y - 46.0 - lift * 0.8), Vector2(cx + 42.0, mat_y - 2.0), P1_BODY, P1_SHADE, P1_OUT, Color("1F1D1A"))
			_draw_fighter(p2_hip, p2_sh, p2_sh + Vector2(-12.0, -10.0), p2_sh + Vector2(10.0, 22.0), p1_sh + Vector2(16.0, -8.0), p2_hip + Vector2(28.0, 22.0), Vector2(p2_hip.x + 50.0, mat_y - 2.0), P2_BODY, P2_SHADE, P2_OUT, Color("204080"))
			focus_pt = p1_hip
			_draw_arrow(p1_hip + Vector2(0.0, -12.0), p1_hip + Vector2(0.0 if technique_id == "upa" else -46.0, -52.0 if technique_id == "upa" else -16.0), GOLD_COL)
		"mount", "pin", "arm_triangle":
			var press: float = s * 10.0
			var p2_hip := Vector2(cx + 16.0, mat_y - 16.0)
			var p2_sh := Vector2(cx - 42.0, mat_y - 16.0)
			var p1_hip := Vector2(cx + 6.0, mat_y - 36.0 + press * 0.4)
			var p1_sh := Vector2(cx - 38.0, mat_y - 68.0 + press)
			_draw_fighter(p2_hip, p2_sh, p2_sh + Vector2(-18.0, -4.0), p2_sh + Vector2(14.0, -20.0), p1_sh + Vector2(4.0, 8.0), Vector2(cx + 46.0, mat_y - 36.0), Vector2(cx + 70.0, mat_y - 2.0), P2_BODY, P2_SHADE, P2_OUT, Color("204080"))
			_draw_fighter(p1_hip, p1_sh, p1_sh + Vector2(-12.0, -8.0), p1_sh + Vector2(10.0, 24.0), p2_sh + Vector2(4.0, -8.0), Vector2(cx + 18.0, mat_y - 8.0), Vector2(cx + 46.0, mat_y - 2.0), P1_BODY, P1_SHADE, P1_OUT, Color("1F1D1A"))
			focus_pt = p2_sh + Vector2(4.0, -8.0) if technique_id == "arm_triangle" else p2_sh
			_draw_arrow(p1_sh + Vector2(0.0, -26.0), p2_sh + Vector2(0.0, -26.0), RED_COL if technique_id != "mount" else GOLD_COL)
		"back_control", "rear_naked_choke", "collar_choke":
			var squeeze: float = s * 8.0
			var p2_hip := Vector2(cx + 10.0, mat_y - 24.0)
			var p2_sh := Vector2(cx + 30.0, mat_y - 72.0)
			var p1_hip := Vector2(cx - 16.0, mat_y - 24.0)
			var p1_sh := Vector2(cx + 6.0 + squeeze * 0.4, mat_y - 76.0)
			_draw_fighter(p1_hip, p1_sh, p1_sh + Vector2(4.0, -16.0), p1_sh + Vector2(26.0, 4.0), p2_sh + Vector2(8.0, -10.0), Vector2(cx + 32.0, mat_y - 18.0), Vector2(cx + 58.0, mat_y - 6.0), P1_BODY, P1_SHADE, P1_OUT, Color("1F1D1A"))
			_draw_fighter(p2_hip, p2_sh, p2_sh + Vector2(6.0, -16.0), p2_sh + Vector2(18.0, 12.0), p2_sh + Vector2(26.0, -2.0), Vector2(cx + 46.0, mat_y - 20.0), Vector2(cx + 76.0, mat_y - 2.0), P2_BODY, P2_SHADE, P2_OUT, Color("204080"))
			focus_pt = p2_sh + Vector2(6.0, -8.0)
			_draw_arrow(Vector2(cx - 32.0, mat_y - 98.0), focus_pt + Vector2(-12.0, -10.0), RED_COL if technique_id != "back_control" else GOLD_COL)
		"armbar":
			var pull: float = s * 10.0
			var p2_hip := Vector2(cx + 52.0, mat_y - 16.0)
			var p2_sh := Vector2(cx - 8.0, mat_y - 16.0)
			var wrist := Vector2(cx - 56.0 - pull, mat_y - 54.0 + pull * 0.3)
			var p1_hip := Vector2(cx - 28.0, mat_y - 24.0)
			var p1_sh := Vector2(cx - 64.0 - pull, mat_y - 50.0)
			_draw_fighter(p2_hip, p2_sh, p2_sh + Vector2(-16.0, -4.0), p2_sh.lerp(wrist, 0.5), wrist, Vector2(cx + 80.0, mat_y - 36.0), Vector2(cx + 104.0, mat_y - 2.0), P2_BODY, P2_SHADE, P2_OUT, Color("204080"))
			_draw_fighter(p1_hip, p1_sh, p1_sh + Vector2(-10.0, -12.0), p1_sh + Vector2(16.0, 10.0), wrist, Vector2(cx + 4.0, mat_y - 42.0), Vector2(cx + 22.0, mat_y - 6.0), P1_BODY, P1_SHADE, P1_OUT, Color("1F1D1A"))
			focus_pt = p2_sh.lerp(wrist, 0.5)
			_draw_arrow(wrist, p1_sh + Vector2(-18.0, -14.0), RED_COL)
		"guillotine":
			var lift: float = s * 10.0
			var p1_hip := Vector2(cx - 42.0, mat_y - 52.0)
			var p1_sh := p1_hip + Vector2(-8.0 * s, -48.0 - lift * 0.3)
			var p2_head := p1_sh + Vector2(22.0, 12.0)
			var p2_sh := p2_head + Vector2(14.0, 14.0)
			var p2_hip := p2_sh + Vector2(44.0, 26.0)
			_draw_fighter(p2_hip, p2_sh, p2_head, p2_sh + Vector2(-10.0, 18.0), p1_hip, p2_hip + Vector2(14.0, 24.0), Vector2(p2_hip.x + 36.0, mat_y - 2.0), P2_BODY, P2_SHADE, P2_OUT, Color("204080"))
			_draw_fighter(p1_hip, p1_sh, p1_sh + Vector2(6.0, -16.0), p1_sh + Vector2(26.0, 10.0), p2_head + Vector2(-4.0, 8.0), p1_hip + Vector2(18.0, 28.0), Vector2(p1_hip.x - 10.0, mat_y - 2.0), P1_BODY, P1_SHADE, P1_OUT, Color("1F1D1A"))
			focus_pt = p2_head
			_draw_arrow(p2_head + Vector2(0.0, 12.0), p2_head + Vector2(-24.0, -28.0), RED_COL)
		"ankle_lock":
			var arch: float = s * 12.0
			var p2_hip := Vector2(cx + 68.0, mat_y - 16.0)
			var p2_sh := Vector2(cx + 112.0, mat_y - 18.0)
			var ankle := Vector2(cx - 22.0, mat_y - 36.0)
			var p1_hip := Vector2(cx - 32.0, mat_y - 16.0)
			var p1_sh := Vector2(cx - 66.0 - arch, mat_y - 44.0 + arch * 0.4)
			_draw_fighter(p2_hip, p2_sh, p2_sh + Vector2(14.0, -8.0), p2_sh + Vector2(-14.0, -14.0), p2_hip, Vector2(cx + 22.0, mat_y - 28.0), ankle, P2_BODY, P2_SHADE, P2_OUT, Color("204080"))
			_draw_fighter(p1_hip, p1_sh, p1_sh + Vector2(-10.0, -12.0), p1_sh + Vector2(24.0, 12.0), ankle, Vector2(cx + 16.0, mat_y - 42.0), Vector2(cx + 46.0, mat_y - 8.0), P1_BODY, P1_SHADE, P1_OUT, Color("1F1D1A"))
			focus_pt = ankle
			_draw_arrow(ankle, p1_sh + Vector2(-16.0, -8.0), RED_COL)

	_draw_pulse_point(focus_pt, RED_COL if get_technique(technique_id)["cat"] == "subs" or technique_id == "pin" else GOLD_COL)

	if _font != null and not compact_mode:
		var t_info: Dictionary = get_technique(technique_id)
		var tag_txt: String = "CONTROL: %s" % str(t_info.get("control", "")).to_upper()
		draw_string(_font, Vector2(14.0, 24.0), tag_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("D9A94E", 0.92))
		draw_string(_font, Vector2(w - 150.0, 24.0), "P1 BLANCO · P2 AZUL", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("B8AD96", 0.85))
