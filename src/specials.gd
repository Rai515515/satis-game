# The big goofy attacks. A scene's JSON names one, or a list to run all at once.
extends Node3D

const M := preload("res://src/models.gd")

const LIST := {
	"buffalo": {"name": "BUFFALO!", "time": 3.6},
	"giant_slipper": {"name": "THE CHAPPAL!", "time": 3.2},
	"fridge": {"name": "FRIDGE DROP!", "time": 3.4},
	"giant_k": {"name": "K.", "time": 3.2},
	"hand_flick": {"name": "SPACE FLICK!", "time": 3.8},
	"tv_swallow": {"name": "SPOILER JAIL!", "time": 3.8},
	"bed_launch": {"name": "WAKE UP!", "time": 3.4},
	"washing_machine": {"name": "SPIN CYCLE!", "time": 3.8},
	"ladle": {"name": "LADLE LAUNCH!", "time": 3.4},
	# chapters 2 and 3: the code is in more_specials.gd
	"chandelier": {"name": "MOOD LIGHTING!", "time": 3.4},
	"treadmill": {"name": "SPEED: 9000!", "time": 3.8},
	"bus": {"name": "WRONG BUS!", "time": 3.4},
	"big_wave": {"name": "SURF'S UP!", "time": 3.8},
	"plane": {"name": "NOW BOARDING!", "time": 3.8},
	"trolley": {"name": "TROLLEY DASH!", "time": 3.6},
	"giant_ball": {"name": "THE YORKER!", "time": 3.6},
	"giant_laddu": {"name": "LADDU ROLL!", "time": 3.6},
	"rubber_stamp": {"name": "REJECTED!", "time": 3.4},
	"cannon": {"name": "HUMAN CANNONBALL!", "time": 4.0},
	"syringe": {"name": "BIG VITAMIN!", "time": 3.6},
	"bear_hug": {"name": "BEAR HUG!", "time": 3.8},
	"bookshelf": {"name": "OVERDUE!", "time": 3.4},
	"wrecking_ball": {"name": "RENOVATION!", "time": 3.6},
	"claw": {"name": "GRAB A PRIZE!", "time": 4.0},
	"big_dog": {"name": "WHO'S A BIG BOY?", "time": 3.8},
	"giant_snowball": {"name": "SNOW ROLL!", "time": 3.6},
	"paint_flood": {"name": "THE PURPLE PERIOD!", "time": 3.6},
	"giant_buzzer": {"name": "TIME'S UP!", "time": 3.4},
	"giant_gavel": {"name": "CASE CLOSED!", "time": 3.6},
}

var guy: Node3D
var room: Node3D
var fx: Node3D
var sfx: Node
var runs: Array = []
var combo := false
var _dt := 0.0

func setup(g: Node3D, r: Node3D, f: Node3D, s: Node) -> void:
	guy = g
	room = r
	fx = f
	sfx = s

func start(types: Array) -> void:
	clear()
	combo = types.size() > 1
	for i in types.size():
		runs.append({"type": types[i], "t": -0.55 * i, "done": false, "flags": {}, "node": null, "extra": null})

func busy() -> bool:
	for r in runs:
		if not r.done:
			return true
	return false

func clear() -> void:
	for r in runs:
		_free(r)
	runs.clear()

func _free(r: Dictionary) -> void:
	for key in ["node", "extra"]:
		if r[key] != null and is_instance_valid(r[key]):
			r[key].queue_free()
		r[key] = null

func _model(r: Dictionary, model_name: String, at: Vector3, scl := 1.0) -> Node3D:
	var n := M.make(model_name)
	M.toon(n, 0.008)
	add_child(n)
	n.position = at
	n.scale = Vector3.ONE * scl
	r.node = n
	return n

func _once(r: Dictionary, key: String, at: float) -> bool:
	if r.t >= at and not r.flags.has(key):
		r.flags[key] = true
		return true
	return false

func _boom(point: Vector3, sound: String, color := Color("ffd23f")) -> void:
	fx.hit(1.0)
	sfx.play(sound, 2.0)
	sfx.play("punch")
	fx.burst(point, color, 16, 3.0, 0.05)

func step(dt: float) -> void:
	_dt = dt
	for r in runs:
		if r.done:
			continue
		r.t += dt
		if r.t < 0.0:
			continue
		call("_" + r.type, r, r.t)
		if r.t >= LIST[r.type].time:
			r.done = true
			if not combo:
				_free(r)
	if not busy() and combo:
		for r in runs:
			_free(r)

func _buffalo(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "buffalo", Vector3(0, 0, -5.0))
		sfx.play("stampede", 2.0, 1.0)
	var n: Node3D = r.node
	if t < 1.1:
		n.position.z = -3.2 + sin(t * 30.0) * 0.02
	elif t < 1.75:
		n.position.z = lerpf(-3.2, -1.35, (t - 1.1) / 0.65)
		n.position.y = absf(sin(t * 22.0)) * 0.1
		n.rotation.x = 0.08
	else:
		var k := t - 1.75
		n.position += Vector3(minf(k, 1.0) * 3.2, 0, 0.25) * _dt
		n.rotation.y = lerp_angle(0.0, 1.4, clampf(k * 2.0, 0.0, 1.0))
		n.position.y = absf(sin(t * 18.0)) * 0.08
	if _once(r, "wall", 1.2):
		room.break_wall()
		_boom(Vector3(0, 1.1, -1.4), "crash", Color("c9a06a"))
	if _once(r, "hit", 1.7):
		guy.knock(Vector3(0, 1.0, -0.2), Vector3(0.5, 4.5, 2.2))
		guy.set_face("shocked", 1.0)
		_boom(Vector3(0, 1.1, 0.1), "thwack")

func _giant_slipper(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "giant_slipper", Vector3(0, 4.5, 0.1), 1.9)
		sfx.play("bigwhoosh")
		guy.set_face("shocked", 1.4)
	var n: Node3D = r.node
	if t < 1.0:
		n.position.y = lerpf(4.5, 2.6, t)
		n.rotation.x = -0.5 * t
	elif t < 1.25:
		var k := (t - 1.0) / 0.25
		n.position.y = lerpf(2.6, 0.92, k * k)
		n.rotation.x = lerpf(-0.5, 0.0, k)
	elif t > 2.0:
		n.position.y += 6.0 * _dt
	if _once(r, "hit", 1.25):
		guy.flatten(1.0)
		_boom(Vector3(0, 0.4, 0.4), "slap", Color("fff3df"))

func _fridge(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "fridge", Vector3(0, 5.0, -0.1))
		sfx.play("bigwhoosh")
		guy.set_face("shocked", 1.3)
	var n: Node3D = r.node
	if t < 1.2:
		var k := maxf(0.0, t - 0.5) / 0.7
		n.position.y = lerpf(5.0, 1.55, k * k)
		n.rotation.z = sin(t * 7.0) * 0.1
	elif t < 2.4:
		n.rotation.z = 0.0
		n.position.y = 1.55 + absf(sin((t - 1.2) * 10.0)) * 0.15 * maxf(0.0, 1.7 - t)
	else:
		n.position.y += 6.5 * _dt
	if _once(r, "hit", 1.18):
		guy.flatten(1.3)
		_boom(Vector3(0, 0.5, 0.4), "crash", Color("bfe8ff"))
	if _once(r, "food", 1.6):
		for c in [Color("e8484c"), Color("55b944"), Color("ffcc33")]:
			fx.burst(Vector3(0, 0.9, 0.5), c, 6, 2.2, 0.06)
		sfx.play("pop")

func _giant_k(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "giant_k", Vector3(0.05, 5.4, 0.0))
		sfx.play("ding")
		guy.set_face("shocked", 1.4)
	var n: Node3D = r.node
	if t < 1.3:
		var k := maxf(0.0, t - 0.6) / 0.7
		n.position.y = lerpf(4.2, 1.4, k * k) if t > 0.6 else lerpf(5.4, 4.2, t / 0.6)
	elif t < 2.4:
		n.position.y = 1.4 + absf(sin((t - 1.3) * 9.0)) * 0.3 * maxf(0.0, 1.9 - t)
		n.rotation.z = sin((t - 1.3) * 4.0) * 0.06
	else:
		n.position.y += 6.0 * _dt
	if _once(r, "hit", 1.3):
		guy.flatten(1.1)
		_boom(Vector3(0, 0.6, 0.4), "punch", Color("34c759"))

func _hand_flick(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "giant_hand", Vector3(3.6, 1.45, 0.1), 1.1)
		guy.set_face("shocked", 1.5)
		sfx.play("rise", -4.0, 1.0)
	var n: Node3D = r.node
	if t < 0.8:
		n.position.x = lerpf(3.6, 1.15, t / 0.8)
	elif t < 1.1:
		n.rotation.z = -0.15 * (t - 0.8) / 0.3
	elif t < 1.25:
		n.position.x = lerpf(1.15, 0.7, (t - 1.1) / 0.15)
		n.rotation.z = 0.2
	else:
		n.position.x += 3.0 * _dt
	if _once(r, "hit", 1.22):
		_boom(Vector3(0.2, 1.2, 0.3), "slap")
		sfx.play("boing")
		if combo:
			guy.knock(Vector3(0.2, 1.2, 0), Vector3(-4, 4, 0))
	if not combo:
		if t > 1.22 and t < 2.3:
			var k := (t - 1.22) / 1.08
			guy.capture(Vector3(lerpf(0, -0.7, k), lerpf(1.05, 3.4, k), lerpf(0, -1.0, k)), lerpf(1.0, 0.06, k), Vector3(0, 0, k * 14.0))
		if _once(r, "star", 2.3):
			guy.capture(Vector3(0, -20, 0), 0.05)
			fx.burst(Vector3(-0.7, 2.4, -0.6), Color("fff6a8"), 12, 0.8, 0.04, 0.5, 0.5)
			sfx.play("twinkle", 0.0, 1.0)
		if _once(r, "back", 2.9):
			guy.let_go(Vector3(0, 2.9, 0), Vector3(0, -2.0, 0))
			sfx.play("whoosh")
		if _once(r, "land", 3.35):
			_boom(Vector3(0, 0.2, 0.2), "punch", Color("fff3df"))

func _tv_swallow(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "tv", Vector3(0, -1.4, -0.95), 0.95)
		sfx.play("wood")
	var n: Node3D = r.node
	if t < 0.7:
		n.position.y = lerpf(-1.4, 1.16, t / 0.7)
	elif t > 3.3:
		n.position.y -= 5.0 * _dt
	if t > 0.9 and t < 2.9:
		n.scale = Vector3.ONE * (0.95 + sin(t * 25.0) * 0.025)
		if fmod(t, 0.12) < 0.03:
			fx.burst(Vector3(0, 0.95, -0.6), Color("7de3ff"), 2, 1.2, 0.03, 1.0, 0.4)
	if combo:
		if _once(r, "hit", 1.3):
			guy.knock(Vector3(0, 1.1, 0.2), Vector3(0, 3, -4))
			_boom(Vector3(0, 1.0, -0.4), "pop", Color("7de3ff"))
		return
	if _once(r, "shock", 0.8):
		guy.set_face("shocked", 1.0)
	if t > 0.9 and t < 1.7:
		var k := (t - 0.9) / 0.8
		guy.capture(Vector3(0, lerpf(1.2, 1.05, k), lerpf(0.0, -0.5, k * k)), lerpf(1.0, 0.3, k), Vector3(0, k * 6.28 * 2.0, 0))
	if _once(r, "gulp", 1.7):
		guy.set_face("dizzy", 1.0)
		sfx.play("bubble", 2.0, 0.8)
		_boom(Vector3(0, 1.0, -0.6), "boing", Color("7de3ff"))
	if t > 1.7 and t < 2.7:
		guy.capture(Vector3(sin(t * 6.0) * 0.4, 1.1 + sin(t * 9.0) * 0.12, -0.42), 0.34, Vector3(0, 0, sin(t * 5.0)))
	if _once(r, "burp", 2.75):
		sfx.play("burp", 2.0)
		guy.let_go(Vector3(0, 1.2, -0.3), Vector3(0, 2.5, 3.0))

func _bed_launch(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "bed_base", Vector3(0, -1.0, -0.35), 1.1)
		sfx.play("wood")
	var n: Node3D = r.node
	var flap := n.find_child("bed_flap", true, false) as Node3D
	var fold := 0.0
	if t < 0.5:
		n.position.y = lerpf(-1.0, 0.57, t / 0.5)
	elif t > 2.6:
		n.position.y -= 2.8 * _dt
	if not combo:
		if t < 1.45:
			# flops onto the mattress, feet toward us
			var k := smoothstep(0.15, 0.6, t)
			guy.capture(Vector3(0, lerpf(1.2, 0.82, k) + absf(sin(maxf(0.0, t - 0.6) * 12.0)) * 0.08 * maxf(0.0, 1.0 - t), lerpf(0.0, -0.25, k)), lerpf(1.0, 0.85, k), Vector3(-1.25 * k, 0, 0))
			guy.set_face("asleep" if t < 0.9 else "shocked", 0.4)
	if t > 0.9 and t < 1.4:
		fold = 0.12 * sin((t - 0.9) * 40.0)
	elif t >= 1.4 and t < 1.6:
		fold = (t - 1.4) / 0.2 * 1.7
	elif t >= 1.6:
		fold = 1.7 * maxf(0.0, 1.0 - (t - 1.6) * 1.6)
	flap.rotation.x = -fold
	if _once(r, "creak", 0.9):
		sfx.play("wood", 0.0, 0.7)
	if _once(r, "hit", 1.45):
		if not combo:
			guy.let_go(Vector3(0, 1.2, 0), Vector3(0.3, 7.5, 0.4))
		else:
			guy.knock(Vector3(0, 0.5, 0), Vector3(0.3, 7.5, 0.3))
		guy.set_face("shocked", 1.2)
		sfx.play("boing", 3.0, 0.8)
		_boom(Vector3(0, 0.8, 0.3), "wood", Color("fff3df"))

func _washing_machine(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "washing_machine", Vector3(0, -1.2, -0.85), 1.0)
		sfx.play("wood", 0.0, 0.6)
	var n: Node3D = r.node
	var door := n.find_child("washing_machine_door", true, false) as Node3D
	if t < 0.5:
		n.position.y = lerpf(-1.2, 1.05, t / 0.5)
	elif t > 3.3:
		n.position.y -= 5.0 * _dt
	var open := smoothstep(0.35, 0.65, t) - smoothstep(1.3, 1.45, t) + (1.0 if t > 2.8 else 0.0)
	door.rotation.y = -2.0 * clampf(open, 0.0, 1.0)
	if t > 1.45 and t < 2.8:
		n.position.x = sin(t * 55.0) * 0.035
		if fmod(t, 0.1) < 0.025:
			fx.burst(Vector3(randf_range(-0.4, 0.4), 1.0, 0.1), Color("e8fbff"), 2, 0.9, 0.06, -1.0, 0.7)
	if _once(r, "spin", 1.4):
		sfx.play("spin", 2.0, 1.0)
	if combo:
		if _once(r, "hit", 1.4):
			guy.knock(Vector3(0, 1.0, 0.2), Vector3(-2, 3, 1))
			guy.tint(Color(1.0, 0.3, 0.6, 0.45), 4.0)
			_boom(Vector3(0, 0.9, 0.1), "splash", Color("7fd4ff"))
		return
	var drum := Vector3(0, 0.95, -0.22)
	if t > 0.7 and t < 1.4:
		var k := (t - 0.7) / 0.7
		guy.set_face("shocked", 0.5)
		guy.capture(Vector3(0, 1.2, 0.3).lerp(drum, k), lerpf(1.0, 0.38, k), Vector3(0, 0, k * 6.28))
	if t >= 1.4 and t < 2.8:
		guy.capture(drum, 0.38, Vector3(0, 0, (t - 1.4) * 16.0))
		guy.set_face("dizzy", 0.6)
	if _once(r, "out", 2.82):
		guy.let_go(Vector3(0, 1.3, 0.1), Vector3(0, 2.8, 1.6))
		guy.tint(Color(1.0, 0.3, 0.6, 0.45), 5.0)
		_boom(Vector3(0, 0.9, 0.2), "splash", Color("ff9ecb"))

func _ladle(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		var hub := Node3D.new()
		var m := M.make("ladle")
		M.toon(m, 0.008)
		m.position.x = -0.55      # turn it near the handle
		hub.add_child(m)
		add_child(hub)
		hub.position = Vector3(4.0, 0.6, 0.1)
		r.node = hub
		sfx.play("pot")
	var n: Node3D = r.node
	if t < 0.8:
		var k := smoothstep(0.0, 0.8, t)
		n.position = Vector3(lerpf(4.0, 1.6, k), 0.62, 0.1)
	elif t < 1.5:
		n.rotation.z = 0.12 * (t - 0.8) / 0.7
	elif t < 1.65:
		n.rotation.z = lerpf(0.12, -1.0, (t - 1.5) / 0.15)
	elif t > 2.3:
		n.position += Vector3(4.0, -1.5, 0) * _dt
	if not combo and t > 0.75 and t < 1.52:
		guy.set_face("scared", 0.4)
		guy.capture(Vector3(0.05, 0.95 - n.rotation.z * 1.6, 0.05), 0.72, Vector3(0, 0, sin(t * 14.0) * 0.08))
	if _once(r, "scoop", 0.75):
		sfx.play("splash")
		fx.burst(Vector3(0, 0.6, 0.4), Color("f29b38"), 14, 2.0, 0.05)
	if _once(r, "hit", 1.52):
		if not combo:
			guy.let_go(Vector3(0, 1.3, 0), Vector3(-1.5, 7.0, 0.5))
		else:
			guy.knock(Vector3(0.3, 0.3, 0), Vector3(-2.0, 7.0, 0.5))
		sfx.play("boing", 2.0, 0.7)
		_boom(Vector3(0, 1.0, 0.3), "pot", Color("f29b38"))
