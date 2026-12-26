class_name SoundFx
extends Node

const MIX_RATE: float = 22050.0
const BUFFER_LENGTH: float = 0.2

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _voices: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_player = AudioStreamPlayer.new()
	var stream := AudioStreamGenerator.new()
	stream.mix_rate = MIX_RATE
	stream.buffer_length = BUFFER_LENGTH
	_player.stream = stream
	_player.volume_db = -6.0
	add_child(_player)
	if DisplayServer.get_name() != "headless":
		_player.play()
		_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback


func _process(_delta: float) -> void:
	if _playback == null:
		return
	var frames_available: int = _playback.get_frames_available()
	if frames_available <= 0:
		return
	var dt: float = 1.0 / MIX_RATE
	for _i in range(frames_available):
		var sample: float = 0.0
		var idx: int = _voices.size() - 1
		while idx >= 0:
			var v: Dictionary = _voices[idx]
			var t: float = v["t"]
			var dur: float = v["dur"]
			if t >= dur:
				_voices.remove_at(idx)
				idx -= 1
				continue
			var env: float = 1.0 - (t / dur)
			var gain: float = v["gain"]
			var kind: String = v["kind"]
			if kind == "thud":
				var f0: float = v["f0"]
				var f1: float = v["f1"]
				var freq: float = lerpf(f0, f1, minf(1.0, t / maxf(dur * 0.65, 0.001)))
				var phase: float = v["phase"]
				phase += freq * dt * TAU
				v["phase"] = phase
				var noise: float = _rng.randf_range(-1.0, 1.0) * 0.35 * pow(env, 3.0)
				sample += (sin(phase) * pow(env, 1.7) + noise) * gain
			elif kind == "cloth":
				var lp: float = v["lp"]
				var raw: float = _rng.randf_range(-1.0, 1.0)
				lp = lerpf(lp, raw, 0.28)
				v["lp"] = lp
				var atk: float = minf(1.0, t / 0.012)
				sample += lp * atk * pow(env, 1.8) * gain
			else:
				var tone_freq: float = v["freq"]
				var phase_t: float = v["phase"]
				phase_t += tone_freq * dt * TAU
				v["phase"] = phase_t
				var atk_t: float = minf(1.0, t / 0.008)
				sample += (sin(phase_t) * 0.78 + sin(phase_t * 2.0) * 0.22) * atk_t * pow(env, 1.45) * gain
			v["t"] = t + dt
			idx -= 1
		sample = clampf(sample, -0.92, 0.92)
		_playback.push_frame(Vector2(sample, sample))


func play_tatami_slam(intensity: float) -> void:
	var n: float = clampf(intensity, 0.15, 1.0)
	_voices.append({
		"kind": "thud",
		"t": 0.0,
		"dur": lerpf(0.18, 0.42, n),
		"f0": lerpf(95.0, 128.0, n),
		"f1": lerpf(42.0, 29.0, n),
		"phase": 0.0,
		"gain": lerpf(0.28, 0.82, n),
	})


func play_grip() -> void:
	_voices.append({
		"kind": "cloth",
		"t": 0.0,
		"dur": 0.095,
		"lp": 0.0,
		"gain": 0.48,
	})


func play_signal(signal_name: String) -> void:
	if signal_name == "ippon":
		_voices.append({
			"kind": "thud",
			"t": 0.0,
			"dur": 0.45,
			"f0": 110.0,
			"f1": 38.0,
			"phase": 0.0,
			"gain": 0.55,
		})
		_voices.append({
			"kind": "tone",
			"t": 0.0,
			"dur": 0.52,
			"freq": 523.25,
			"phase": 0.0,
			"gain": 0.36,
		})
		_voices.append({
			"kind": "tone",
			"t": 0.0,
			"dur": 0.60,
			"freq": 783.99,
			"phase": 0.0,
			"gain": 0.28,
		})
	elif signal_name == "waza_ari":
		_voices.append({
			"kind": "tone",
			"t": 0.0,
			"dur": 0.28,
			"freq": 493.88,
			"phase": 0.0,
			"gain": 0.32,
		})
		_voices.append({
			"kind": "tone",
			"t": 0.0,
			"dur": 0.36,
			"freq": 659.25,
			"phase": 0.0,
			"gain": 0.24,
		})
	else:
		_voices.append({
			"kind": "tone",
			"t": 0.0,
			"dur": 0.20,
			"freq": 587.33,
			"phase": 0.0,
			"gain": 0.28,
		})
