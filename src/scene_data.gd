# Reads data/scenes/*.json. A broken file gives a message, never a crash.
extends RefCounted

const DIR := "res://data/scenes"
const Table := preload("res://src/prop_table.gd")
const Moves := preload("res://src/moves.gd")
const Twists := preload("res://src/twists.gd")
const M := preload("res://src/models.gd")
const Specials := preload("res://src/specials.gd")

static func load_all(dir := DIR) -> Array:
	var out: Array = []
	var d := DirAccess.open(dir)
	if d == null:
		return [{"error": "Scene folder is missing: " + dir, "file": dir, "title": "No scenes", "order": 0}]
	var files := Array(d.get_files())
	files.sort()
	for f in files:
		if f.ends_with(".json"):
			out.append(load_one(dir + "/" + f))
	out.sort_custom(func(a, b): return a.order < b.order)
	return out

static func load_one(path: String) -> Dictionary:
	var file := path.get_file()
	var bad := {"error": "", "file": file, "title": file.get_basename(), "order": 999, "id": file.get_basename()}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		bad.error = "%s is broken at line %d: %s" % [file, json.get_error_line() + 1, json.get_error_message()]
		return bad
	var s = json.data
	var problem := check(s)
	if problem != "":
		bad.error = "%s: %s" % [file, problem]
		return bad
	s["file"] = file
	s["error"] = ""
	return s

# Returns "" when the scene is fine.
static func check(s) -> String:
	if not s is Dictionary:
		return "the file must be one { ... } block"
	for key in ["id", "title", "goof", "room", "twist", "event"]:
		if not s.get(key) is String:
			return "needs text for \"%s\"" % key
	for key in ["order"]:
		if not s.get(key) is float:
			return "needs a number for \"%s\"" % key
	for key in ["intro", "retorts", "props", "moves", "special", "end_titles", "her_lines"]:
		if not s.get(key) is Array or s[key].is_empty():
			return "needs a non-empty list \"%s\"" % key
	for line in s.intro:
		if not line is Dictionary or not line.get("who") is String or not line.get("text") is String:
			return "each intro line needs \"who\" and \"text\""
	for p in s.props:
		if not Table.KINDS.has(p):
			return "unknown prop \"%s\"" % str(p)
	for sp in s.special:
		if not Specials.LIST.has(sp):
			return "unknown special \"%s\"" % str(sp)
	for m in s.moves:
		if not Moves.LIST.has(m):
			return "unknown move \"%s\"" % str(m)
	if not Twists.LIST.has(s.twist):
		return "unknown twist \"%s\"" % s.twist
	for model in [s.room, s.get("wall", s.room)]:
		if not M.exists(model):
			return "no model called \"%s\"" % model
	if not s.get("prop_lines") is Dictionary:
		return "needs a \"prop_lines\" block"
	for key in ["retorts", "end_titles", "her_lines"]:
		for v in s[key]:
			if not v is String:
				return "\"%s\" must hold only text" % key
	if s.has("theme") and not s.theme is Dictionary:
		return "\"theme\" must be a { ... } block"
	return ""
