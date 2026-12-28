class_name TutorialController
extends RefCounted

signal lesson_started(index: int, title: String, instruction: String)
signal lesson_completed(index: int, title: String)
signal tutorial_finished()

const TOTAL_LESSONS: int = 6
const COMPLETE_BEAT_SEC: float = 1.05

var active: bool = false
var completed: bool = false
var lesson_index: int = 0
var progress: float = 0.0
var lesson_flash: float = 0.0
var dummy_attack_timer: float = 1.2
var _mouse_enabled: bool = true


static func get_lesson_title(idx: int) -> String:
	match idx:
		0: return "MOVIMIENTO Y DEFENSA (S)"
		1: return "AGARRE Y DESEQUILIBRIO"
		2: return "PROYECCIÓN DE PIE"
		3: return "DERRIBO A PIERNA"
		4: return "SUELO: PRESIÓN Y PASE"
		5: return "FINALIZAR POR SUMISIÓN"
		_: return "ENTRENAMIENTO"


static func get_lesson_instruction(
	idx: int,
	mouse_enabled: bool,
	key_grab: String = "J",
	key_throw: String = "K",
	key_spec: String = "H",
	key_def: String = "S"
) -> String:
	var k_grab: String = ("Clic Izq / " + key_grab) if mouse_enabled else key_grab
	var k_throw: String = ("Clic Der / " + key_throw) if mouse_enabled else key_throw
	var k_spec: String = ("Espacio / " + key_spec) if mouse_enabled else key_spec
	match idx:
		0: return "Acércate (A/D) y mantén %s para bloquear el ataque (BOGYO o SPRAWL)." % key_def
		1: return "Agarra con %s y tira o empuja (A/D) hasta desequilibrar al rival." % k_grab
		2: return "Con agarre y desequilibrio, proyecta al rival con %s." % k_throw
		3: return "Conecta un derribo a pierna con %s para ir al suelo." % k_spec
		4: return "Mantén %s (sprawl/framing), empuja con A/D y pulsa %s (paso pesado o puente Upa)." % [key_def, k_throw]
		5: return "Pulsa %s / L cerca del rival en la lona, alinea con A/D en oro y mantén %s hasta TAP!" % [k_spec, k_grab]
		_: return ""


func start(mouse_enabled: bool = true) -> void:
	_mouse_enabled = mouse_enabled
	active = true
	completed = false
	lesson_index = 0
	progress = 0.0
	lesson_flash = 0.0
	dummy_attack_timer = 1.1
	lesson_started.emit(lesson_index, get_lesson_title(lesson_index), get_lesson_instruction(lesson_index, _mouse_enabled))


func stop() -> void:
	active = false
	lesson_flash = 0.0
	progress = 0.0


func set_mouse_enabled(mouse_enabled: bool) -> void:
	_mouse_enabled = mouse_enabled


func get_current_title() -> String:
	return get_lesson_title(lesson_index)


func get_current_instruction(
	mouse_enabled: bool = _mouse_enabled,
	key_grab: String = "J",
	key_throw: String = "K",
	key_spec: String = "H",
	key_def: String = "S"
) -> String:
	return get_lesson_instruction(lesson_index, mouse_enabled, key_grab, key_throw, key_spec, key_def)


func skip_lesson() -> void:
	if not active:
		return
	lesson_flash = 0.0
	advance_now()


func complete_current_lesson() -> void:
	if not active or lesson_flash > 0.0:
		return
	progress = 1.0
	lesson_flash = COMPLETE_BEAT_SEC
	lesson_completed.emit(lesson_index, get_lesson_title(lesson_index))


func advance_now() -> void:
	if not active:
		return
	lesson_flash = 0.0
	progress = 0.0
	lesson_index += 1
	dummy_attack_timer = 1.2
	if lesson_index >= TOTAL_LESSONS:
		active = false
		completed = true
		tutorial_finished.emit()
		return
	lesson_started.emit(lesson_index, get_lesson_title(lesson_index), get_lesson_instruction(lesson_index, _mouse_enabled))


func step(delta: float) -> void:
	if not active:
		return
	if lesson_flash > 0.0:
		lesson_flash = maxf(0.0, lesson_flash - delta)
		if lesson_flash <= 0.0:
			advance_now()
		return
	if lesson_index == 0:
		dummy_attack_timer = maxf(0.0, dummy_attack_timer - delta)


func notify_bogyo_or_sprawl() -> void:
	if active and lesson_index == 0 and lesson_flash <= 0.0:
		complete_current_lesson()


func notify_kuzushi(abs_kuz: float) -> void:
	if not active or lesson_index != 1 or lesson_flash > 0.0:
		return
	progress = maxf(progress, clampf(abs_kuz / 0.45, 0.0, 1.0))
	if abs_kuz >= 0.45:
		complete_current_lesson()


func notify_throw(power: float) -> void:
	if active and lesson_index == 2 and lesson_flash <= 0.0 and power >= 0.35:
		complete_current_lesson()


func notify_takedown_to_ground() -> void:
	if active and lesson_index == 3 and lesson_flash <= 0.0:
		complete_current_lesson()


func notify_pass_or_frame() -> void:
	if active and lesson_index == 4 and lesson_flash <= 0.0:
		complete_current_lesson()


func notify_submission_tap() -> void:
	if active and lesson_index == 5 and lesson_flash <= 0.0:
		complete_current_lesson()
