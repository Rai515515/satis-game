# All sounds are made here in code. No audio files.
extends Node

const T := preload("res://src/tuning.gd")
const RATE := 22050

var enabled := true
var sounds := {}
var _players: Array = []
var _next := 0

func _ready() -> void:
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	# name: [length, start Hz, end Hz, noise 0..1, decay, noise softness, wobble Hz]
	var table := {
		"slap": [0.16, 900, 200, 0.85, 22.0, 0.25, 0.0],
		"thwack": [0.22, 320, 90, 0.55, 16.0, 0.4, 0.0],
		"punch": [0.35, 160, 40, 0.35, 10.0, 0.7, 0.0],
		"pillow": [0.3, 140, 70, 0.8, 9.0, 0.92, 0.0],
		"bong": [0.9, 420, 405, 0.05, 4.0, 0.0, 7.0],
		"crack": [0.35, 1300, 300, 0.9, 12.0, 0.05, 0.0],
		"splat": [0.3, 200, 60, 0.75, 11.0, 0.8, 30.0],
		"wood": [0.3, 240, 110, 0.45, 14.0, 0.5, 45.0],
		"paper": [0.22, 600, 500, 0.95, 12.0, 0.1, 40.0],
		"splash": [0.6, 500, 200, 0.92, 6.0, 0.5, 18.0],
		"boing": [0.5, 140, 420, 0.0, 6.0, 0.0, 22.0],
		"whoosh": [0.3, 200, 900, 0.95, 6.0, 0.75, 0.0],
		"grunt": [0.22, 230, 130, 0.08, 7.0, 0.0, 30.0],
		"moo": [1.1, 150, 95, 0.1, 1.8, 0.0, 6.0],
		"crash": [0.9, 120, 30, 0.8, 5.0, 0.55, 0.0],
		"pop": [0.09, 500, 1100, 0.05, 25.0, 0.0, 0.0],
		"ding": [0.5, 1050, 1050, 0.0, 7.0, 0.0, 0.0],
		"rise": [0.9, 200, 1400, 0.1, 0.8, 0.5, 14.0],
		"twinkle": [0.6, 1600, 2600, 0.0, 4.0, 0.0, 16.0],
		"alarm": [0.8, 1500, 1500, 0.1, 2.0, 0.0, 28.0],
		"whistle": [0.9, 1900, 2300, 0.45, 1.6, 0.2, 9.0],
		"spin": [1.4, 110, 180, 0.6, 0.6, 0.9, 9.0],
	}
	for key in table:
		sounds[key] = _make(table[key])
	sounds["fanfare"] = _notes([523, 659, 784, 1047], 0.13, 0.45)
	sounds["combo"] = _notes([784, 988, 1175], 0.07, 0.25)

func _wav(data: PackedByteArray) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w

func _make(s: Array) -> AudioStreamWAV:
	var n := int(float(s[0]) * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(s))
	var phase := 0.0
	var low := 0.0
	for i in n:
		var t := float(i) / RATE
		var f := lerpf(s[1], s[2], float(i) / n)
		if s[6] > 0.0:
			f *= 1.0 + 0.12 * sin(TAU * s[6] * t)
		phase += TAU * f / RATE
		low = lerpf(rng.randf_range(-1.0, 1.0), low, s[5])
		var tone := sin(phase) + 0.3 * sin(phase * 2.01) + 0.15 * sin(phase * 3.4)
		var v: float = tone * (1.0 - s[3]) * 0.7 + low * s[3] * (1.0 + s[5] * 2.0)
		var env: float = exp(-t * s[4]) * minf(1.0, t * 400.0) * minf(1.0, (n - i) / 200.0)
		data.encode_s16(i * 2, int(clampf(v * env * 0.8, -1.0, 1.0) * 32000))
	return _wav(data)

func _notes(freqs: Array, step: float, tail: float) -> AudioStreamWAV:
	var n := int((step * freqs.size() + tail) * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / RATE
		var v := 0.0
		for j in freqs.size():
			var lt: float = t - step * j
			if lt > 0.0:
				v += sin(TAU * freqs[j] * lt) * exp(-lt * 6.0) * 0.3
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 30000))
	return _wav(data)

func play(key: String, vol := 0.0, pitch := 0.0) -> void:
	if not enabled or not sounds.has(key):
		return
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = sounds[key]
	p.volume_db = vol
	p.pitch_scale = pitch if pitch > 0.0 else randf_range(T.PITCH_MIN, T.PITCH_MAX)
	p.play()

func stop_all() -> void:
	for p in _players:
		p.stop()
		p.stream = null
