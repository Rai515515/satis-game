# Every kind of hit, and the hidden combos (data/combos.json).
extends RefCounted

const Table := preload("res://src/prop_table.gd")
const ZONES := ["head", "chest", "belly", "hips", "arm", "hand", "leg", "foot"]
const DIRS := ["left", "right", "up", "down"]

static func all_hits() -> Array:
	var out: Array = []
	for z in ZONES:
		out.append("slap_" + z)
	for d in DIRS:
		out.append("swipe_" + d)
	for z in ["head", "body", "legs"]:
		out.append("punch_" + z)
	for d in DIRS:
		out.append("fling_" + d)
	for p in Table.KINDS:
		out.append("throw_" + p)
	for m in preload("res://src/moves.gd").LIST:
		out.append("move_" + m)
	for t in preload("res://src/twists.gd").LIST:
		out.append("twist_" + t)
	for s in preload("res://src/specials.gd").LIST:
		out.append("special_" + s)
	return out

static func nice(id: String) -> String:
	var parts := id.split("_", true, 1)
	var what: String = parts[1] if parts.size() > 1 else ""
	match parts[0]:
		"slap":
			return "Slap: " + what
		"swipe":
			return "Big swipe " + what
		"punch":
			return "Charged punch: " + what
		"fling":
			return "Fling " + what
		"throw":
			return Table.label(what)
		"move":
			return preload("res://src/moves.gd").LIST[what].name.capitalize()
		"twist":
			return preload("res://src/twists.gd").LIST[what]
		"special":
			return preload("res://src/specials.gd").LIST[what].name.capitalize().replace("!", "")
	return id

static func combos() -> Array:
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string("res://data/combos.json")) != OK or not json.data is Array:
		push_warning("data/combos.json is broken")
		return []
	return json.data.filter(func(c): return c is Dictionary and c.has("name") and c.has("steps") and c.has("hint"))

# A combo step matches a hit id exactly, or by prefix when it ends with "*".
static func matches(step: String, hit: String) -> bool:
	if step.ends_with("*"):
		return hit.begins_with(step.trim_suffix("*"))
	return step == hit

# Did the newest hits complete this combo? history = [[id, time], ...]
static func completed(combo: Dictionary, history: Array, window: float) -> bool:
	var steps: Array = combo.steps
	if history.size() < steps.size():
		return false
	var start := history.size() - steps.size()
	for i in steps.size():
		if not matches(steps[i], history[start + i][0]):
			return false
		if i > 0 and history[start + i][1] - history[start + i - 1][1] > window:
			return false
	return true
