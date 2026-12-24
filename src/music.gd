# A quiet marimba tune per scene, played live from recorded notes in assets/sounds (m_*).
extends Node

const T := preload("res://src/tuning.gd")
# speed (beats per minute), key (semitones from C), minor?, chords (steps of the scale), tune pattern (chord notes, -1 = rest)
const TUNES := [
	[84, 0, false, [0, 3, 4, 0], [0, -1, 2, -1, 1, -1, -1, -1]],
	[116, 5, false, [0, 4, 5, 3], [0, 1, 2, -1, 3, 2, 1, -1]],
	[96, -3, true, [0, 5, 3, 4], [0, -1, -1, 1, -1, 2, -1, 1]],
	[112, 2, false, [0, 5, 3, 4], [2, -1, 2, 1, -1, 0, -1, -1]],
	[104, 7, false, [0, 3, 5, 4], [0, 2, 1, 2, 3, -1, 2, -1]],
	[90, -5, true, [0, 3, 4, 0], [0, -1, 1, -1, 2, -1, 1, -1]],
	[88, 4, false, [0, 5, 1, 4], [2, -1, 1, -1, 0, -1, -1, 1]],
	[108, -1, false, [0, 4, 3, 4], [0, 1, 2, 1, 3, -1, 1, -1]],
	[100, 2, true, [0, 5, 6, 4], [0, 2, 1, -1, 2, 1, 0, -1]],
	[126, -3, true, [0, 0, 5, 6], [0, 0, 2, 0, 1, 0, 2, 3]],
	[92, 5, false, [0, 5, 3, 4], [0, -1, 1, 2, -1, 2, 1, -1]],
	[120, -3, true, [0, 6, 5, 6], [0, 0, -1, 0, 1, -1, 2, -1]],
	[106, 7, false, [0, 3, 0, 4], [0, 1, 2, -1, 1, 2, 3, -1]],
	[98, 0, false, [0, 3, 4, 3], [2, -1, 3, 2, -1, 1, 0, -1]],
	[102, -4, false, [0, 1, 4, 0], [0, -1, 2, -1, 3, -1, 2, -1]],
	[114, 2, false, [0, 4, 5, 4], [0, 2, 0, 2, 1, -1, 1, -1]],
	[122, 5, false, [0, 3, 4, 4], [3, 2, 1, -1, 3, 2, 1, 0]],
	[118, 1, true, [0, 6, 0, 4], [0, 1, 0, 2, 0, 1, 3, 2]],
	[94, -2, false, [0, 5, 1, 4], [0, 0, -1, 1, -1, 0, -1, 2]],
	[128, 0, false, [0, 4, 0, 4], [0, 2, 1, 2, 3, 2, 1, 2]],
	[86, -5, true, [0, 3, 6, 4], [2, -1, -1, 1, 0, -1, -1, -1]],
	[82, -7, true, [0, 5, 3, 4], [0, -1, -1, 2, -1, -1, 1, -1]],
	[78, 3, false, [0, 3, 1, 4], [0, -1, -1, -1, 2, -1, 1, -1]],
	[110, 4, false, [0, 0, 3, 4], [0, 1, 0, 1, 2, -1, -1, 3]],
	[130, -2, true, [0, 5, 6, 0], [0, 2, 3, 2, 0, 2, 3, 2]],
	[112, 7, false, [0, 5, 3, 4], [3, -1, 2, 1, 2, -1, 0, -1]],
	[90, 9, false, [0, 2, 3, 4], [3, -1, 2, -1, 3, -1, 1, -1]],
	[84, 2, true, [0, 3, 5, 4], [0, -1, 2, 3, -1, 2, -1, -1]],
	[116, -1, false, [0, 1, 4, 0], [0, 1, 2, 3, -1, 3, -1, 2]],
	[124, -5, true, [0, 5, 6, 4], [0, 0, 1, 0, 2, 0, 3, 2]],
]
const MAJOR := [0, 2, 4, 5, 7, 9, 11]
const MINOR := [0, 2, 3, 5, 7, 8, 10]

var app: Node
var tune: Array = []
var playing := false
var _t := 0.0
var _i := 0
var _players: Array = []
var _next := 0

func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

func start(order: int) -> void:
	tune = TUNES[(order - 1) % TUNES.size()]
	playing = true
	_t = 0.0
	_i = 0

func hush() -> void:
	for p in _players:
		p.stop()
		p.stream = null

func stop() -> void:
	playing = false
	hush()

func _play(kind: String, semitones: float, vol: float) -> void:
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = app.sfx._versions(kind)[0]
	p.pitch_scale = pow(2.0, semitones / 12.0)
	p.volume_db = vol + T.MUSIC_DB
	p.play()

func _note(degree: int) -> int:
	var scale: Array = MINOR if tune[2] else MAJOR
	return tune[1] + scale[posmod(degree, 7)] + 12 * int(floor(degree / 7.0))

func step(delta: float, hurry: bool) -> void:
	if not playing or not app.save.data.sound or not app.save.data.music:
		return
	_t -= delta * (1.2 if hurry else 1.0)
	if _t > 0.0:
		return
	_t = maxf(_t + 30.0 / float(tune[0]), 0.0)
	var at := _i % 8
	var bar := int(_i / 8.0)
	var chord: int = tune[3][bar % 4]
	var n: int = tune[4][at]
	# every fourth line rests, so it never nags
	if n >= 0 and bar % 16 < 12:
		_play("m_lead", _note(chord + [0, 2, 4, 7][n]), 0.0 if at % 4 == 0 else -4.0)
	if at == 0 or at == 5:
		_play("m_lead", _note(chord) - (12 if _note(chord) < 6 else 24), 0.0)
	if at == 4:
		_play("m_tick", 0, 0.0)
	elif at % 2 == 0:
		_play("m_knock", 5, -7.0)
	_i += 1
