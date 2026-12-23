# Plays the recorded sounds in assets/sounds (public domain; made by tools/build_sounds.py).
# Files are <name>_0.wav, <name>_1.wav ...: versions of the same sound, never the same one twice in a row.
extends Node

const T := preload("res://src/tuning.gd")
const DIR := "res://assets/sounds/"

var enabled := true
var sounds := {}
var _last := {}          # name -> [version, time]
var _players: Array = []
var _next := 0

func _ready() -> void:
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

func _versions(key: String) -> Array:
	if not sounds.has(key):
		var list: Array = []
		while ResourceLoader.exists("%s%s_%d.wav" % [DIR, key, list.size()]):
			list.append(load("%s%s_%d.wav" % [DIR, key, list.size()]))
		if list.is_empty():
			push_error("No sound called " + key)
		sounds[key] = list
	return sounds[key]

# pitch 0 = a slightly different pitch each time
func play(key: String, vol := 0.0, pitch := 0.0) -> void:
	var list := _versions(key)
	if not enabled or list.is_empty():
		return
	var now := Time.get_ticks_msec()
	var last: Array = _last.get(key, [-1, -1000])
	if now - last[1] < 45:
		return
	var i := randi() % list.size()
	if i == last[0]:
		i = (i + 1) % list.size()
	_last[key] = [i, now]
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = list[i]
	p.volume_db = minf(vol, 2.0) + T.SOUND_DB
	p.pitch_scale = clampf(pitch, 0.75, 1.35) if pitch > 0.0 else randf_range(T.PITCH_MIN, T.PITCH_MAX)
	p.play()

func stop_all() -> void:
	for p in _players:
		p.stop()
		p.stream = null
