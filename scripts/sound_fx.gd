class_name SoundFx
extends Node

const MIX_RATE: float = 22050.0
const BUFFER_LENGTH: float = 0.22
const NORMAL_VOLUME_DB: float = -5.5

const MAX_VOICES: int = 16
const CROWD_COOLDOWN_SEC: float = 0.55
const CROWD_DECAY_RATE: float = 0.12
const ATMOS_LOOP_SEC: float = 2.0

var muted: bool = false
var crowd_ambient_enabled: bool = true
var crowd_energy: float = 0.0
var master_volume: float = 0.85
var sfx_volume: float = 0.90
var ui_volume: float = 0.75
var _atmos_profile: String = "judo"
var _atmos_active: bool = false
var _atmos_duck: float = 1.0
var _crowd_cooldown: float = 0.0
var _last_crowd_event: String = ""
var _last_referee_cue: String = ""
var _player: AudioStreamPlayer
var _atmos_player: AudioStreamPlayer
var _atmos_streams: Dictionary = {}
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
	_atmos_player = AudioStreamPlayer.new()
	_atmos_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_atmos_player.volume_db = -80.0
	add_child(_atmos_player)
	if DisplayServer.get_name() != "headless":
		_player.play()
		_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback


func _exit_tree() -> void:
	shutdown()


func shutdown() -> void:
	_voices.clear()
	_playback = null
	_atmos_active = false
	crowd_energy = 0.0
	if _player != null and is_instance_valid(_player):
		_player.stop()
		_player.stream = null
	_player = null
	if _atmos_player != null and is_instance_valid(_atmos_player):
		_atmos_player.stop()
		_atmos_player.stream = null
	_atmos_player = null
	_atmos_streams.clear()


func set_muted(val: bool) -> void:
	muted = val
	if _player != null:
		_player.volume_db = -80.0 if muted else NORMAL_VOLUME_DB
	if muted:
		_voices.clear()
		crowd_energy = 0.0
		if _atmos_player != null and is_instance_valid(_atmos_player):
			_atmos_player.stop()
			_atmos_player.volume_db = -80.0
	else:
		_sync_atmos_playback()


func set_volumes(master: float, sfx: float, ui: float) -> void:
	master_volume = clampf(master, 0.0, 1.0)
	sfx_volume = clampf(sfx, 0.0, 1.0)
	ui_volume = clampf(ui, 0.0, 1.0)
	_apply_atmos_volume()


func set_crowd_ambient_enabled(enabled: bool) -> void:
	crowd_ambient_enabled = enabled
	if not crowd_ambient_enabled:
		crowd_energy = 0.0
		_last_crowd_event = ""
		if _atmos_player != null and is_instance_valid(_atmos_player):
			_atmos_player.stop()
			_atmos_player.volume_db = -80.0
	else:
		_sync_atmos_playback()


static func _normalize_atmos_profile(ruleset_mode: String) -> String:
	if ruleset_mode == "wrestling":
		return "wrestling"
	if ruleset_mode == "grappling" or ruleset_mode == "sub_only":
		return "grappling"
	return "judo"


func _get_base_energy(profile: String) -> float:
	match profile:
		"wrestling": return 0.34
		"grappling": return 0.22
		_: return 0.10


func _get_base_atmos_db(profile: String) -> float:
	match profile:
		"wrestling": return -20.5
		"grappling": return -24.5
		_: return -30.0


func set_atmosphere_profile(ruleset_mode: String) -> void:
	var norm: String = _normalize_atmos_profile(ruleset_mode)
	var changed: bool = norm != _atmos_profile
	_atmos_profile = norm
	if changed and _atmos_active:
		crowd_energy = _get_base_energy(_atmos_profile)
		_sync_atmos_playback()
	elif _atmos_player != null and is_instance_valid(_atmos_player) and _atmos_player.stream == null:
		_atmos_player.stream = _get_or_build_atmos_stream(_atmos_profile)


func get_atmosphere_profile() -> String:
	return _atmos_profile


func get_crowd_energy() -> float:
	return crowd_energy


func get_active_voice_count() -> int:
	return _voices.size()


func get_last_referee_cue() -> String:
	return _last_referee_cue


func is_atmosphere_playing() -> bool:
	return _atmos_active and not muted and crowd_ambient_enabled and master_volume > 0.001


func set_atmosphere_active(active: bool) -> void:
	_atmos_active = active
	if not _atmos_active:
		crowd_energy = 0.0
		_crowd_cooldown = 0.0
		if _atmos_player != null and is_instance_valid(_atmos_player):
			_atmos_player.stop()
			_atmos_player.volume_db = -80.0
	else:
		crowd_energy = maxf(crowd_energy, _get_base_energy(_atmos_profile))
		_sync_atmos_playback()


func set_atmosphere_duck(duck_ratio: float) -> void:
	_atmos_duck = clampf(duck_ratio, 0.0, 1.0)
	_apply_atmos_volume()


func update_atmosphere(dt: float) -> void:
	_crowd_cooldown = maxf(0.0, _crowd_cooldown - dt)
	if not is_atmosphere_playing():
		crowd_energy = 0.0
		if _atmos_player != null and is_instance_valid(_atmos_player):
			if _atmos_player.playing:
				_atmos_player.stop()
			_atmos_player.volume_db = -80.0
		return
	var base_e: float = _get_base_energy(_atmos_profile)
	crowd_energy = move_toward(crowd_energy, base_e, CROWD_DECAY_RATE * dt)
	_apply_atmos_volume()


func _sync_atmos_playback() -> void:
	if _atmos_player == null or not is_instance_valid(_atmos_player):
		return
	if not is_atmosphere_playing():
		_atmos_player.stop()
		_atmos_player.volume_db = -80.0
		return
	var target_stream: AudioStreamWAV = _get_or_build_atmos_stream(_atmos_profile)
	if _atmos_player.stream != target_stream:
		_atmos_player.stream = target_stream
	_apply_atmos_volume()
	if DisplayServer.get_name() != "headless" and not _atmos_player.playing:
		_atmos_player.play()


func _apply_atmos_volume() -> void:
	if _atmos_player == null or not is_instance_valid(_atmos_player):
		return
	if not is_atmosphere_playing():
		_atmos_player.volume_db = -80.0
		return
	var scale_v: float = clampf(master_volume * (0.45 + sfx_volume * 0.55) * _atmos_duck, 0.0, 1.0)
	if scale_v <= 0.001:
		_atmos_player.volume_db = -80.0
		return
	var base_db: float = _get_base_atmos_db(_atmos_profile)
	var energy_boost_db: float = crowd_energy * 8.5
	var vol_db: float = base_db + energy_boost_db + linear_to_db(scale_v)
	_atmos_player.volume_db = clampf(vol_db, -60.0, -8.0)
	var target_pitch: float = lerpf(0.78, 1.0, clampf((Engine.time_scale - 0.35) / 0.65, 0.0, 1.0))
	_atmos_player.pitch_scale = lerpf(_atmos_player.pitch_scale, target_pitch, 0.25)


func _get_or_build_atmos_stream(profile: String) -> AudioStreamWAV:
	if _atmos_streams.has(profile):
		return _atmos_streams[profile] as AudioStreamWAV
	var rate: int = int(MIX_RATE)
	var count: int = int(MIX_RATE * ATMOS_LOOP_SEC)
	var xfade: int = int(MIX_RATE * 0.25)
	var raw := PackedFloat32Array()
	raw.resize(count + xfade)
	var rng_l := RandomNumberGenerator.new()
	rng_l.seed = 411 if profile == "judo" else (733 if profile == "grappling" else 977)
	var lp1: float = 0.0
	var lp2: float = 0.0
	var hp_prev: float = 0.0
	var cut1: float = 0.032 if profile == "judo" else (0.11 if profile == "grappling" else 0.19)
	var cut2: float = 0.018 if profile == "judo" else (0.045 if profile == "grappling" else 0.075)
	var amp: float = 0.22 if profile == "judo" else (0.34 if profile == "grappling" else 0.44)
	var hum_f: float = 92.0 if profile == "judo" else (128.0 if profile == "grappling" else 156.0)
	for i in range(count + xfade):
		var t_s: float = float(i) / MIX_RATE
		var n: float = rng_l.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, n, cut1)
		lp2 = lerpf(lp2, lp1, cut2)
		var shaped: float = lp2
		if profile != "judo":
			var band: float = lp1 - hp_prev
			hp_prev = lerpf(hp_prev, lp1, 0.012)
			shaped = band * 0.72 + lp2 * 0.55
		var swell: float = 0.85 + 0.15 * sin(TAU * t_s / ATMOS_LOOP_SEC)
		if profile == "wrestling":
			swell = 0.78 + 0.14 * sin(TAU * t_s / ATMOS_LOOP_SEC) + 0.08 * sin(TAU * 2.0 * t_s / ATMOS_LOOP_SEC)
		var hum: float = sin(TAU * hum_f * t_s) * (0.06 if profile == "judo" else 0.025)
		raw[i] = clampf((shaped * amp * swell + hum), -0.88, 0.88)

	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	for i in range(count):
		var v: float = raw[i]
		if i < xfade:
			var w: float = float(i) / float(xfade)
			v = lerpf(raw[count + i], raw[i], w)
		var s16: int = clampi(int(round(v * 32767.0)), -32768, 32767)
		pcm.encode_s16(i * 2, s16)

	var wav := AudioStreamWAV.new()
	wav.mix_rate = rate
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = count
	wav.data = pcm
	_atmos_streams[profile] = wav
	return wav


func trigger_crowd_reaction(event_type: String, intensity: float = 0.6) -> bool:
	if muted or not crowd_ambient_enabled or not _atmos_active:
		return false
	if _crowd_cooldown > 0.0:
		return false
	_crowd_cooldown = CROWD_COOLDOWN_SEC
	_last_crowd_event = event_type
	var n: float = clampf(intensity, 0.15, 1.0)
	crowd_energy = clampf(crowd_energy + n * 0.42, 0.0, 1.0)
	_apply_atmos_volume()
	if _atmos_profile == "judo":
		if event_type == "ippon" or event_type == "cheer":
			for d_c: float in [0.0, 0.11, 0.24]:
				_push_voice({
					"kind": "cloth",
					"delay": d_c,
					"t": 0.0,
					"dur": 0.085,
					"lp": 0.0,
					"cutoff": 0.72,
					"atk": 0.006,
					"gain": 0.18 * n,
				})
		else:
			_push_voice({
				"kind": "cloth",
				"t": 0.0,
				"dur": 0.18,
				"lp": 0.0,
				"cutoff": 0.42,
				"atk": 0.032,
				"gain": 0.18 * n,
			})
	elif _atmos_profile == "grappling":
		if event_type == "gasp" or event_type == "sub_escape_clutch" or event_type == "active_defense":
			_push_voice({
				"kind": "cloth",
				"t": 0.0,
				"dur": 0.26,
				"lp": 0.0,
				"cutoff": 0.36,
				"atk": 0.035,
				"gain": 0.24 * n,
			})
		else:
			_push_voice({
				"kind": "cloth",
				"t": 0.0,
				"dur": 0.48,
				"lp": 0.0,
				"cutoff": 0.44,
				"atk": 0.06,
				"gain": 0.28 * n,
			})
	else:
		var roar_dur: float = 0.68 if (event_type == "tech_fall" or event_type == "pin") else 0.46
		_push_voice({
			"kind": "cloth",
			"t": 0.0,
			"dur": roar_dur,
			"lp": 0.0,
			"cutoff": 0.48,
			"atk": 0.055,
			"gain": 0.32 * n,
		})
		_push_voice({
			"kind": "thud",
			"t": 0.0,
			"dur": 0.32,
			"f0": 115.0,
			"f1": 62.0,
			"phase": 0.0,
			"gain": 0.16 * n,
		})
	return true


func play_kiai_accent() -> void:
	if muted:
		return
	_push_voice({
		"kind": "cloth",
		"t": 0.0,
		"dur": 0.095,
		"lp": 0.0,
		"cutoff": 0.60,
		"atk": 0.008,
		"gain": 0.16,
	})
	_push_voice({
		"kind": "tone",
		"t": 0.0,
		"dur": 0.075,
		"freq": 285.0,
		"phase": 0.0,
		"gain": 0.12,
	})


func play_referee_cue(cue_type: String, ruleset_mode: String) -> void:
	_last_referee_cue = "%s:%s" % [ruleset_mode, cue_type]
	if muted:
		return
	if ruleset_mode == "wrestling":
		if cue_type == "finish":
			_push_voice({"kind": "tone", "t": 0.0, "dur": 0.44, "freq": 2780.0, "phase": 0.0, "gain": 0.24})
			_push_voice({"kind": "tone", "t": 0.0, "dur": 0.44, "freq": 2960.0, "phase": 0.0, "gain": 0.14})
		elif cue_type == "golden_score":
			_push_voice({"kind": "tone", "t": 0.0, "dur": 0.14, "freq": 2650.0, "phase": 0.0, "gain": 0.22})
			_push_voice({"kind": "tone", "delay": 0.16, "t": 0.0, "dur": 0.24, "freq": 2980.0, "phase": 0.0, "gain": 0.24})
		else:
			_push_voice({"kind": "tone", "t": 0.0, "dur": 0.11, "freq": 2760.0, "phase": 0.0, "gain": 0.20})
			_push_voice({"kind": "tone", "delay": 0.13, "t": 0.0, "dur": 0.11, "freq": 2940.0, "phase": 0.0, "gain": 0.16})
	elif ruleset_mode == "judo":
		if cue_type == "finish":
			_spawn_hyoshigi(0.0, 0.46)
			_spawn_hyoshigi(0.15, 0.54)
			_push_voice({"kind": "thud", "t": 0.0, "dur": 0.44, "f0": 112.0, "f1": 34.0, "phase": 0.0, "gain": 0.46})
		elif cue_type == "golden_score":
			_spawn_hyoshigi(0.0, 0.40)
			_spawn_hyoshigi(0.13, 0.46)
		else:
			_spawn_hyoshigi(0.0, 0.38)
	else:
		if cue_type == "finish":
			_push_voice({"kind": "tone", "t": 0.0, "dur": 0.52, "freq": 880.0, "phase": 0.0, "gain": 0.26})
			_push_voice({"kind": "tone", "t": 0.0, "dur": 0.44, "freq": 1320.0, "phase": 0.0, "gain": 0.16})
		elif cue_type == "golden_score":
			_push_voice({"kind": "tone", "t": 0.0, "dur": 0.18, "freq": 880.0, "phase": 0.0, "gain": 0.22})
			_push_voice({"kind": "tone", "delay": 0.20, "t": 0.0, "dur": 0.28, "freq": 1100.0, "phase": 0.0, "gain": 0.24})
		elif cue_type == "mate":
			_push_voice({"kind": "tone", "t": 0.0, "dur": 0.16, "freq": 780.0, "phase": 0.0, "gain": 0.20})
		else:
			_push_voice({"kind": "tone", "t": 0.0, "dur": 0.28, "freq": 880.0, "phase": 0.0, "gain": 0.24})
			_push_voice({"kind": "tone", "t": 0.0, "dur": 0.20, "freq": 1320.0, "phase": 0.0, "gain": 0.14})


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


func play_ui_move() -> void:
	_push_voice({
		"bus": "ui",
		"kind": "tone",
		"t": 0.0,
		"dur": 0.028,
		"freq": 780.0,
		"phase": 0.0,
		"gain": 0.11,
	})


func play_intro_impact() -> void:
	_push_voice({
		"bus": "ui",
		"kind": "thud",
		"t": 0.0,
		"dur": 0.34,
		"f0": 128.0,
		"f1": 38.0,
		"phase": 0.0,
		"gain": 0.42,
	})
	_push_voice({
		"bus": "ui",
		"kind": "tone",
		"delay": 0.03,
		"t": 0.0,
		"dur": 0.22,
		"freq": 520.0,
		"phase": 0.0,
		"gain": 0.10,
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
