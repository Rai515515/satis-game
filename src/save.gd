# Saved on the phone (browser storage on web).
extends RefCounted

const PATH := "user://save.json"

var path := PATH
var data := {"sound": true, "music": true, "reduced_shake": false, "stars": {}, "hits": {}, "combos": {}}

func load_save() -> void:
	if not FileAccess.file_exists(path):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return
	for key in data:
		if json.data.has(key) and typeof(json.data[key]) == typeof(data[key]):
			data[key] = json.data[key]

func write() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))
		f.close()

func record_stars(id: String, stars: int) -> void:
	data.stars[id] = maxi(stars, int(data.stars.get(id, 0)))
	write()
