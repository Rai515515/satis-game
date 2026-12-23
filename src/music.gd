# A small looping tune per scene, played live from three short code-made notes.
extends Node

const RATE := 22050
# speed (beats per minute), root note, scale, tune (steps of the scale, -1 = rest), bass
const TUNES := [
	[92, 220.0, [0, 2, 4, 7, 9], [0, -1, 2, -1, 4, 3, 2, -1, 1, -1, 3, -1, 2, 1, 0, -1], [0, 0, 3, 2]],
	[132, 261.6, [0, 2, 4, 5, 7, 9, 11], [0, 2, 4, 2, 5, 4, 2, -1, 1, 3, 5, 3, 4, 2, 0, -1], [0, 3, 4, 0]],
	[112, 196.0, [0, 3, 5, 6, 7, 10], [0, -1, 1, 2, -1, 3, -1, 1, 0, -1, 4, 3, -1, 2, 1, -1], [0, 0, 2, 4]],
	[138, 293.7, [0, 2, 4, 7, 9], [4, -1, 4, 2, -1, 2, 0, -1, 3, -1, 3, 1, -1, 1, 4, -1], [0, 2, 3, 1]],
	[120, 246.9, [0, 2, 4, 6, 7, 9, 11], [0, 4, 6, 4, 2, -1, 4, -1, 1, 5, 4, 2, 3, -1, 1, -1], [0, 1, 4, 0]],
	[104, 174.6, [0, 2, 3, 5, 7, 8, 11], [0, -1, 2, 4, -1, 5, 4, -1, 6, -1, 5, 4, 2, -1, 0, -1], [0, 3, 4, 4]],
	[100, 261.6, [0, 2, 4, 5, 7, 9, 11], [4, -1, 2, -1, 0, -1, 2, 4, 5, -1, 4, -1, 2, 1, 0, -1], [0, 5, 3, 4]],
	[126, 220.0, [0, 2, 4, 7, 9], [0, 1, 2, -1, 2, 3, 4, -1, 4, 3, 2, 1, 2, -1, 0, -1], [0, 2, 3, 2]],
	[118, 233.1, [0, 1, 4, 5, 7, 8, 11], [0, 1, 2, -1, 3, 2, 1, -1, 4, 3, 2, 3, 1, -1, 0, -1], [0, 0, 1, 0]],
	[148, 164.8, [0, 2, 3, 5, 7, 8, 10], [0, 0, 4, 0, 3, 0, 2, 1, 0, 0, 5, 4, 3, 2, 1, 6], [0, 5, 3, 4]],
]

var app: Node
var tune: Array = []
var playing := false
var _t := 0.0
var _i := 0
var _notes := {}
var _players: Array = []
var _next := 0

func _ready() -> void:
	_notes = {"lead": _note(0.32, 9.0, 0.35), "bass": _note(0.4, 6.0, 0.1), "hat": _hat()}
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

func _note(length: float, decay: float, bright: float) -> AudioStreamWAV:
	var n := int(length * RATE)
	var d := PackedByteArray()
	d.resize(n * 2)
	for i in n:
		var t := float(i) / RATE
		var w := TAU * 220.0 * t
		var v := (sin(w) + bright * sin(w * 2.0) + bright * 0.5 * sin(w * 3.0)) * exp(-t * decay) * minf(1.0, t * 300.0) * minf(1.0, (n - i) / 300.0)
		d.encode_s16(i * 2, int(clampf(v * 0.6, -1.0, 1.0) * 28000))
	return _wav(d)

func _hat() -> AudioStreamWAV:
	var n := int(0.05 * RATE)
	var d := PackedByteArray()
	d.resize(n * 2)
	var last := 0.0
	for i in n:
		var r := randf_range(-1.0, 1.0)
		d.encode_s16(i * 2, int((r - last) * 0.4 * exp(-i / 200.0) * 20000))
		last = r
	return _wav(d)

func _wav(d: PackedByteArray) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = d
	return w

func start(order: int) -> void:
	tune = TUNES[(order - 1) % TUNES.size()]
	playing = true
	_t = 0.0
	_i = 0

func stop() -> void:
	playing = false
	for p in _players:
		p.stop()

func _play(kind: String, hz: float, vol: float) -> void:
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _notes[kind]
	p.pitch_scale = hz / 220.0 if kind != "hat" else 1.0
	p.volume_db = vol
	p.play()

func step(delta: float, hurry: bool) -> void:
	if not playing or not app.sfx.enabled:
		return
	_t -= delta * (1.25 if hurry else 1.0)
	if _t > 0.0:
		return
	_t += 30.0 / float(tune[0])
	_t = maxf(_t, 0.0)
	var scale: Array = tune[2]
	var at := _i % 16
	var step_n: int = tune[3][at]
	var bar := int(_i / 8.0) % 4
	if step_n >= 0:
		var up := step_n + (2 if int(_i / 16.0) % 4 == 3 else 0)
		_play("lead", tune[1] * pow(2.0, (scale[up % scale.size()] + 12 * int(up / float(scale.size()))) / 12.0) * 1.5, -17.0)
	if at % 4 == 0 or at % 8 == 3:
		var b: int = tune[4][bar]
		_play("bass", tune[1] * pow(2.0, scale[b % scale.size()] / 12.0) * 0.5, -13.0)
	if at % 2 == 1:
		_play("hat", 220.0, -21.0)
	_i += 1
