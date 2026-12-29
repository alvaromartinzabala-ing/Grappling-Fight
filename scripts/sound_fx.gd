class_name SoundFx
extends Node

const MIX_RATE: float = 22050.0
const BUFFER_LENGTH: float = 0.22
const NORMAL_VOLUME_DB: float = -5.5

const MAX_VOICES: int = 16

var muted: bool = false
var master_volume: float = 0.85
var sfx_volume: float = 0.90
var ui_volume: float = 0.75
var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _voices: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_player = AudioStreamPlayer.new()
	_player.process_mode = Node.PROCESS_MODE_ALWAYS
	var stream := AudioStreamGenerator.new()
	stream.mix_rate = MIX_RATE
	stream.buffer_length = BUFFER_LENGTH
	_player.stream = stream
	_player.volume_db = -80.0 if muted else NORMAL_VOLUME_DB
	add_child(_player)
	if DisplayServer.get_name() != "headless":
		_player.play()
		_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback


func _exit_tree() -> void:
	shutdown()


func shutdown() -> void:
	_voices.clear()
	_playback = null
	if _player != null and is_instance_valid(_player):
		_player.stop()
		_player.stream = null
	_player = null


func set_muted(val: bool) -> void:
	muted = val
	if _player != null:
		_player.volume_db = -80.0 if muted else NORMAL_VOLUME_DB
	if muted:
		_voices.clear()


func set_volumes(master: float, sfx: float, ui: float) -> void:
	master_volume = clampf(master, 0.0, 1.0)
	sfx_volume = clampf(sfx, 0.0, 1.0)
	ui_volume = clampf(ui, 0.0, 1.0)


func toggle_mute() -> bool:
	set_muted(not muted)
	return muted


func _process(_delta: float) -> void:
	if _player != null and is_instance_valid(_player):
		var target_pitch: float = lerpf(0.62, 1.0, clampf((Engine.time_scale - 0.35) / 0.65, 0.0, 1.0))
		_player.pitch_scale = lerpf(_player.pitch_scale, target_pitch, 0.28)
	if _playback == null:
		return
	var frames_available: int = _playback.get_frames_available()
	if frames_available <= 0:
		return
	var dt: float = 1.0 / MIX_RATE
	for _i in range(frames_available):
		if muted:
			_playback.push_frame(Vector2.ZERO)
			continue
		var sample: float = 0.0
		var idx: int = _voices.size() - 1
		while idx >= 0:
			var v: Dictionary = _voices[idx]
			var delay: float = float(v.get("delay", 0.0))
			if delay > 0.0:
				v["delay"] = delay - dt
				idx -= 1
				continue
			var t: float = float(v["t"])
			var dur: float = float(v["dur"])
			if t >= dur:
				_voices.remove_at(idx)
				idx -= 1
				continue
			var env: float = 1.0 - (t / dur)
			var bus_str: String = str(v.get("bus", "sfx"))
			var bus_gain: float = master_volume * (ui_volume if bus_str == "ui" else sfx_volume)
			var gain: float = float(v["gain"]) * bus_gain
			var kind: String = str(v["kind"])
			if kind == "thud":
				var f0: float = float(v["f0"])
				var f1: float = float(v["f1"])
				var freq: float = lerpf(f0, f1, minf(1.0, t / maxf(dur * 0.65, 0.001)))
				var phase: float = float(v["phase"]) + freq * dt * TAU
				v["phase"] = phase
				var noise: float = _rng.randf_range(-1.0, 1.0) * 0.34 * pow(env, 3.0)
				sample += (sin(phase) * pow(env, 1.7) + noise) * gain
			elif kind == "cloth":
				var lp: float = float(v["lp"])
				var raw: float = _rng.randf_range(-1.0, 1.0)
				lp = lerpf(lp, raw, float(v["cutoff"]))
				v["lp"] = lp
				var atk: float = minf(1.0, t / float(v["atk"]))
				sample += lp * atk * pow(env, 1.75) * gain
			elif kind == "hyoshigi":
				var p1: float = float(v["p1"]) + 2140.0 * dt * TAU
				var p2: float = float(v["p2"]) + 3120.0 * dt * TAU
				v["p1"] = p1
				v["p2"] = p2
				var snap: float = _rng.randf_range(-1.0, 1.0) * pow(maxf(0.0, 1.0 - t / 0.012), 2.5) * 0.45
				var body_wood: float = (sin(p1) * 0.62 + sin(p2) * 0.38) * pow(env, 3.2)
				sample += (body_wood + snap) * gain
			else:
				var tone_freq: float = float(v["freq"])
				var phase_t: float = float(v["phase"]) + tone_freq * dt * TAU
				v["phase"] = phase_t
				var atk_t: float = minf(1.0, t / 0.008)
				sample += (sin(phase_t) * 0.78 + sin(phase_t * 2.0) * 0.22) * atk_t * pow(env, 1.45) * gain
			v["t"] = t + dt
			idx -= 1
		sample = clampf(sample, -0.92, 0.92)
		_playback.push_frame(Vector2(sample, sample))


func _push_voice(voice: Dictionary) -> void:
	if muted or _playback == null:
		return
	while _voices.size() >= MAX_VOICES:
		_voices.remove_at(0)
	_voices.append(voice)


func _spawn_hyoshigi(delay_sec: float, gain: float) -> void:
	_push_voice({
		"kind": "hyoshigi",
		"delay": delay_sec,
		"t": 0.0,
		"dur": 0.088,
		"p1": 0.0,
		"p2": 0.0,
		"gain": gain,
	})


func play_tatami_slam(intensity: float) -> void:
	var n: float = clampf(intensity, 0.15, 1.0)
	_push_voice({
		"kind": "thud",
		"t": 0.0,
		"dur": lerpf(0.18, 0.44, n),
		"f0": lerpf(96.0, 130.0, n),
		"f1": lerpf(42.0, 27.0, n),
		"phase": 0.0,
		"gain": lerpf(0.28, 0.86, n),
	})


func play_head_slam(intensity: float) -> void:
	var n: float = clampf(intensity, 0.25, 1.0)
	_push_voice({
		"kind": "thud",
		"t": 0.0,
		"dur": lerpf(0.36, 0.54, n),
		"f0": lerpf(84.0, 102.0, n),
		"f1": lerpf(28.0, 20.0, n),
		"phase": 0.0,
		"gain": lerpf(0.56, 0.96, n),
	})
	_push_voice({
		"kind": "cloth",
		"t": 0.0,
		"dur": 0.068,
		"lp": 0.0,
		"cutoff": 0.22,
		"atk": 0.004,
		"gain": lerpf(0.36, 0.58, n),
	})


func play_ukemi_slap() -> void:
	_push_voice({
		"kind": "cloth",
		"t": 0.0,
		"dur": 0.075,
		"lp": 0.0,
		"cutoff": 0.64,
		"atk": 0.002,
		"gain": 0.72,
	})
	_push_voice({
		"kind": "thud",
		"t": 0.0,
		"dur": 0.088,
		"f0": 212.0,
		"f1": 86.0,
		"phase": 0.0,
		"gain": 0.44,
	})


func play_footstep(intensity: float) -> void:
	var n: float = clampf(intensity, 0.2, 1.0)
	_push_voice({
		"kind": "thud",
		"t": 0.0,
		"dur": 0.068,
		"f0": lerpf(72.0, 86.0, n),
		"f1": 44.0,
		"phase": 0.0,
		"gain": lerpf(0.08, 0.18, n),
	})


func play_grip() -> void:
	_push_voice({
		"kind": "cloth",
		"t": 0.0,
		"dur": 0.095,
		"lp": 0.0,
		"cutoff": 0.30,
		"atk": 0.012,
		"gain": 0.46,
	})


func play_grip_dominant(is_gi: bool = true) -> void:
	if is_gi:
		_push_voice({
			"kind": "cloth",
			"t": 0.0,
			"dur": 0.11,
			"lp": 0.0,
			"cutoff": 0.44,
			"atk": 0.006,
			"gain": 0.68,
		})
		_push_voice({
			"kind": "thud",
			"t": 0.0,
			"dur": 0.072,
			"f0": 140.0,
			"f1": 72.0,
			"phase": 0.0,
			"gain": 0.22,
		})
	else:
		_push_voice({
			"kind": "cloth",
			"t": 0.0,
			"dur": 0.068,
			"lp": 0.0,
			"cutoff": 0.68,
			"atk": 0.003,
			"gain": 0.64,
		})
		_push_voice({
			"kind": "thud",
			"t": 0.0,
			"dur": 0.065,
			"f0": 210.0,
			"f1": 95.0,
			"phase": 0.0,
			"gain": 0.36,
		})


func play_grip_break(is_gi: bool = true) -> void:
	_push_voice({
		"kind": "cloth",
		"t": 0.0,
		"dur": 0.082 if is_gi else 0.062,
		"lp": 0.0,
		"cutoff": 0.52 if is_gi else 0.72,
		"atk": 0.004,
		"gain": 0.62 if is_gi else 0.58,
	})
	_spawn_hyoshigi(0.0, 0.18 if is_gi else 0.12)


func play_feint_step() -> void:
	_push_voice({
		"kind": "thud",
		"t": 0.0,
		"dur": 0.062,
		"f0": 132.0,
		"f1": 68.0,
		"phase": 0.0,
		"gain": 0.28,
	})
	_push_voice({
		"kind": "cloth",
		"t": 0.0,
		"dur": 0.068,
		"lp": 0.0,
		"cutoff": 0.56,
		"atk": 0.004,
		"gain": 0.34,
	})


func play_chain_whoosh() -> void:
	_push_voice({
		"kind": "cloth",
		"t": 0.0,
		"dur": 0.145,
		"lp": 0.0,
		"cutoff": 0.42,
		"atk": 0.018,
		"gain": 0.58,
	})
	_push_voice({
		"kind": "tone",
		"t": 0.0,
		"dur": 0.11,
		"freq": 310.0,
		"phase": 0.0,
		"gain": 0.14,
	})


func play_signature_throw(tech_id: String) -> void:
	if tech_id == "suplex":
		_push_voice({
			"kind": "thud",
			"t": 0.0,
			"dur": 0.28,
			"f0": 118.0,
			"f1": 34.0,
			"phase": 0.0,
			"gain": 0.72,
		})
		_push_voice({
			"kind": "cloth",
			"t": 0.0,
			"dur": 0.16,
			"lp": 0.0,
			"cutoff": 0.36,
			"atk": 0.012,
			"gain": 0.54,
		})
	else:
		_push_voice({
			"kind": "cloth",
			"t": 0.0,
			"dur": 0.13,
			"lp": 0.0,
			"cutoff": 0.54,
			"atk": 0.008,
			"gain": 0.52,
		})
		_push_voice({
			"kind": "thud",
			"t": 0.0,
			"dur": 0.11,
			"f0": 162.0,
			"f1": 74.0,
			"phase": 0.0,
			"gain": 0.34,
		})


func play_guard_sweep() -> void:
	_push_voice({
		"kind": "cloth",
		"t": 0.0,
		"dur": 0.16,
		"lp": 0.0,
		"cutoff": 0.44,
		"atk": 0.012,
		"gain": 0.56,
	})
	_push_voice({
		"kind": "thud",
		"t": 0.0,
		"dur": 0.18,
		"f0": 136.0,
		"f1": 48.0,
		"phase": 0.0,
		"gain": 0.52,
	})


func play_sub_active_defense() -> void:
	_push_voice({
		"kind": "cloth",
		"t": 0.0,
		"dur": 0.095,
		"lp": 0.0,
		"cutoff": 0.62,
		"atk": 0.005,
		"gain": 0.48,
	})
	_push_voice({
		"kind": "tone",
		"t": 0.0,
		"dur": 0.12,
		"freq": 540.0,
		"phase": 0.0,
		"gain": 0.18,
	})


func play_entry() -> void:
	_push_voice({
		"kind": "cloth",
		"t": 0.0,
		"dur": 0.15,
		"lp": 0.0,
		"cutoff": 0.24,
		"atk": 0.025,
		"gain": 0.42,
	})


func play_block() -> void:
	_push_voice({
		"kind": "thud",
		"t": 0.0,
		"dur": 0.14,
		"f0": 92.0,
		"f1": 40.0,
		"phase": 0.0,
		"gain": 0.52,
	})
	_push_voice({
		"kind": "cloth",
		"t": 0.0,
		"dur": 0.08,
		"lp": 0.0,
		"cutoff": 0.34,
		"atk": 0.008,
		"gain": 0.32,
	})


func play_tap() -> void:
	for d_sec: float in [0.0, 0.11]:
		_push_voice({
			"kind": "thud",
			"delay": d_sec,
			"t": 0.0,
			"dur": 0.075,
			"f0": 175.0,
			"f1": 62.0,
			"phase": 0.0,
			"gain": 0.55,
		})
		_push_voice({
			"kind": "cloth",
			"delay": d_sec,
			"t": 0.0,
			"dur": 0.045,
			"lp": 0.0,
			"cutoff": 0.58,
			"atk": 0.004,
			"gain": 0.42,
		})


func play_signal(signal_name: String) -> void:
	if signal_name == "ippon":
		_spawn_hyoshigi(0.0, 0.44)
		_spawn_hyoshigi(0.14, 0.52)
		_push_voice({
			"kind": "thud",
			"t": 0.0,
			"dur": 0.48,
			"f0": 112.0,
			"f1": 34.0,
			"phase": 0.0,
			"gain": 0.60,
		})
	elif signal_name == "waza_ari":
		_spawn_hyoshigi(0.0, 0.38)
		_push_voice({
			"kind": "tone",
			"t": 0.0,
			"dur": 0.26,
			"freq": 523.25,
			"phase": 0.0,
			"gain": 0.26,
		})
	else:
		_spawn_hyoshigi(0.0, 0.36)
		_push_voice({
			"kind": "thud",
			"t": 0.0,
			"dur": 0.14,
			"f0": 140.0,
			"f1": 85.0,
			"phase": 0.0,
			"gain": 0.18,
		})


func play_ui_hover() -> void:
	_push_voice({
		"bus": "ui",
		"kind": "tone",
		"t": 0.0,
		"dur": 0.042,
		"freq": 620.0,
		"phase": 0.0,
		"gain": 0.09,
	})


func play_ui_confirm() -> void:
	_push_voice({
		"bus": "ui",
		"kind": "hyoshigi",
		"delay": 0.0,
		"t": 0.0,
		"dur": 0.068,
		"p1": 0.0,
		"p2": 0.0,
		"gain": 0.24,
	})


func play_ui_back() -> void:
	_push_voice({
		"bus": "ui",
		"kind": "thud",
		"t": 0.0,
		"dur": 0.075,
		"f0": 240.0,
		"f1": 140.0,
		"phase": 0.0,
		"gain": 0.18,
	})
