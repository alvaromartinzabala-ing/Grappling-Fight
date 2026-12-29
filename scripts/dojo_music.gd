class_name DojoMusic
extends Node

const MIX_RATE: float = 22050.0
const BUFFER_LENGTH: float = 0.28
const BASE_VOLUME_DB: float = -7.0

# Japanese In-sen pentatonic frequencies (D3 .. A4)
const SCALE_MENU: Array[float] = [146.83, 155.56, 196.00, 220.00, 261.63, 293.66, 311.13, 392.00]
const SCALE_GROUND: Array[float] = [110.00, 146.83, 155.56, 196.00, 220.00, 261.63]
const SCALE_TENSION: Array[float] = [146.83, 155.56, 220.00, 261.63, 293.66, 311.13, 392.00, 440.00]

const PATTERN_MENU: Array[int] = [0, -1, 2, -1, 3, -1, 5, -1, 3, -1, 1, -1, 2, -1, 0, -1]
const PATTERN_STANDING: Array[int] = [0, -1, 3, -1, 2, -1, 5, -1, 4, -1, 3, -1, 2, 1, 0, -1]
const PATTERN_GROUND: Array[int] = [0, -1, 2, 1, 0, -1, 3, -1, 2, -1, 4, 2, 1, -1, 0, -1]
const PATTERN_VS: Array[int] = [0, -1, 0, 3, 2, 4, 3, 5, 4, 6, 5, 7, 6, 7, 7, 7]
const PATTERN_TENSION: Array[int] = [0, 3, 2, 5, 4, 6, 5, 3, 1, 4, 3, 6, 5, 7, 4, 2]

var muted: bool = false
var master_volume: float = 0.85
var music_volume: float = 0.55
var intensity_mode: String = "menu"
var _current_intensity: float = 0.20

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _sample_clock: float = 0.0
var _step_idx: int = 0
var _step_timer: float = 0.0

var _drone_phase: float = 0.0
var _pluck_phase: float = 0.0
var _pluck_freq: float = 146.83
var _pluck_env: float = 0.0
var _drum_phase: float = 0.0
var _drum_env: float = 0.0
var _drum_pitch: float = 78.0
var _smoothed_gain: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	if DisplayServer.get_name() == "headless":
		return
	_player = AudioStreamPlayer.new()
	_player.name = "DojoMusicPlayer"
	_player.process_mode = Node.PROCESS_MODE_ALWAYS
	var stream := AudioStreamGenerator.new()
	stream.mix_rate = MIX_RATE
	stream.buffer_length = BUFFER_LENGTH
	_player.stream = stream
	_player.volume_db = -80.0 if muted else BASE_VOLUME_DB
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback


func _exit_tree() -> void:
	shutdown()


func shutdown() -> void:
	_playback = null
	_current_intensity = 0.0
	if _player != null and is_instance_valid(_player):
		_player.stop()
		_player.stream = null
	_player = null


func set_muted(val: bool) -> void:
	muted = val
	if _player != null and is_instance_valid(_player):
		_player.volume_db = -80.0 if muted else BASE_VOLUME_DB


func set_volumes(master: float, music: float) -> void:
	master_volume = clampf(master, 0.0, 1.0)
	music_volume = clampf(music, 0.0, 1.0)


static func _get_target_intensity(mode: String) -> float:
	match mode:
		"tension": return 1.0
		"ground": return 0.72
		"vs_buildup": return 0.68
		"standing": return 0.48
		_: return 0.20


func get_current_mode() -> String:
	return intensity_mode


func get_intensity() -> float:
	return _current_intensity


func set_intensity_mode(mode: String) -> void:
	if mode == intensity_mode:
		return
	if mode in ["menu", "vs_buildup", "standing", "ground", "tension"]:
		intensity_mode = mode
		_current_intensity = _get_target_intensity(mode)
		if mode == "vs_buildup":
			_step_idx = 0
			_step_timer = 0.0


func _get_step_duration() -> float:
	match intensity_mode:
		"vs_buildup":
			return 0.15
		"tension":
			return 0.165
		"ground":
			return 0.25
		"standing":
			return 0.34
		_:
			return 0.48


func _trigger_step() -> void:
	var idx: int = _step_idx % 16
	var note_i: int = -1
	var scale: Array[float] = SCALE_MENU
	match intensity_mode:
		"vs_buildup":
			note_i = PATTERN_VS[idx]
			scale = SCALE_TENSION
			if idx % 2 == 0 or idx >= 12:
				_drum_env = lerpf(0.38, 0.90, float(idx) / 15.0)
				_drum_pitch = lerpf(70.0, 126.0, float(idx) / 15.0)
				_drum_phase = 0.0
		"tension":
			note_i = PATTERN_TENSION[idx]
			scale = SCALE_TENSION
			if idx % 2 == 0 or idx == 15:
				_drum_env = 0.85 if (idx % 4 == 0) else 0.52
				_drum_pitch = 96.0 if (idx % 4 == 0) else 118.0
				_drum_phase = 0.0
		"ground":
			note_i = PATTERN_GROUND[idx]
			scale = SCALE_GROUND
			if idx % 4 == 0 or idx == 10:
				_drum_env = 0.72 if (idx % 8 == 0) else 0.46
				_drum_pitch = 82.0 if (idx % 8 == 0) else 104.0
				_drum_phase = 0.0
		"standing":
			note_i = PATTERN_STANDING[idx]
			scale = SCALE_MENU
			if idx == 0 or idx == 8:
				_drum_env = 0.42
				_drum_pitch = 72.0
				_drum_phase = 0.0
		_:
			note_i = PATTERN_MENU[idx]
			scale = SCALE_MENU
			if idx == 0:
				_drum_env = 0.24
				_drum_pitch = 64.0
				_drum_phase = 0.0

	if note_i >= 0 and note_i < scale.size():
		_pluck_freq = scale[note_i]
		_pluck_env = 0.62 if intensity_mode == "tension" else (0.48 if intensity_mode == "ground" else 0.36)
		_pluck_phase = 0.0
	_step_idx = (_step_idx + 1) % 64


func _process(_delta: float) -> void:
	if _playback == null:
		return
	var avail: int = _playback.get_frames_available()
	if avail <= 0:
		return
	var dt: float = 1.0 / MIX_RATE
	var paused_duck: float = 0.32 if (get_tree() != null and get_tree().paused) else 1.0
	var target_gain: float = 0.0 if muted else (master_volume * music_volume * paused_duck)
	var step_dur: float = _get_step_duration()
	var drone_freq: float = 82.41 if (intensity_mode == "tension" or intensity_mode == "vs_buildup") else 73.42
	var drone_amp: float = lerpf(0.13, 0.24, _current_intensity)

	for _i in range(avail):
		_smoothed_gain = lerpf(_smoothed_gain, target_gain, 0.0025)
		if _smoothed_gain < 0.0005:
			_playback.push_frame(Vector2.ZERO)
			continue
		_step_timer += dt
		if _step_timer >= step_dur:
			_step_timer -= step_dur
			_trigger_step()
		_sample_clock += dt

		_drone_phase += drone_freq * dt * TAU
		var drone: float = (sin(_drone_phase) * 0.72 + sin(_drone_phase * 2.0) * 0.18) * drone_amp
		drone *= 0.85 + 0.15 * sin(_sample_clock * 0.9)

		var pluck: float = 0.0
		if _pluck_env > 0.001:
			_pluck_phase += _pluck_freq * dt * TAU
			var h1: float = sin(_pluck_phase)
			var h2: float = sin(_pluck_phase * 2.0) * 0.38 * _pluck_env
			var h3: float = sin(_pluck_phase * 3.0) * 0.14 * _pluck_env
			pluck = (h1 + h2 + h3) * _pluck_env * 0.50
			var decay: float = 2.6 if intensity_mode == "menu" else (4.2 if intensity_mode == "tension" else 3.4)
			_pluck_env *= exp(-decay * dt)

		var drum: float = 0.0
		if _drum_env > 0.001:
			var df: float = lerpf(_drum_pitch, 42.0, 1.0 - _drum_env)
			_drum_phase += df * dt * TAU
			var skin: float = _rng.randf_range(-1.0, 1.0) * 0.18 * _drum_env * _drum_env
			drum = (sin(_drum_phase) * 0.86 + skin) * _drum_env * 0.42
			_drum_env *= exp(-7.2 * dt)

		var s: float = clampf((drone + pluck + drum) * _smoothed_gain, -0.78, 0.78)
		_playback.push_frame(Vector2(s, s))
