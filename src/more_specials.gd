# The big finishers for levels 11 to 30.
extends "res://src/specials.gd"

const Kit := preload("res://src/mesh_kit.gd")
const WHITE := Color("fffaf0")

func _body(at: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> void:
	var b := Basis.from_euler(rot) * Basis.from_scale(scl)
	guy.captured = true
	guy.capture_xf = Transform3D(b, at - b * Vector3(0, 1.2, 0))

func _extra(r: Dictionary, n: Node3D, at: Vector3) -> Node3D:
	add_child(n)
	n.position = at
	r.extra = n
	return n

# Something huge falls on him. low = where it rests.
func _fall(r: Dictionary, t: float, model: String, scl: float, low: float, sound: String, color: Color) -> Node3D:
	if _once(r, "in", 0.0):
		_model(r, model, Vector3(0, 5.6, 0), scl)
		sfx.play("bigwhoosh")
		guy.set_face("shocked", 1.4)
	var n: Node3D = r.node
	if t < 1.2:
		var k := maxf(0.0, t - 0.55) / 0.65
		n.position.y = lerpf(5.6, low, k * k)
	elif t < 2.4:
		n.position.y = low + absf(sin((t - 1.2) * 10.0)) * 0.22 * maxf(0.0, 1.7 - t)
	else:
		n.position.y += 6.0 * _dt
	if _once(r, "hit", 1.18):
		guy.flatten(1.2)
		_boom(Vector3(0, 0.5, 0.4), sound, color)
	return n

# Something huge drives through from the left.
func _ram(r: Dictionary, t: float, model: String, scl: float, y: float, turn: float, sound: String, color: Color) -> Node3D:
	if _once(r, "in", 0.0):
		_model(r, model, Vector3(-5.2, y, -0.55 if model == "bus" else -0.08), scl).rotation.y = turn
		guy.set_face("fake_sorry", 0.9)
	var n: Node3D = r.node
	if t < 0.9:
		n.position.x = -4.6 + sin(t * 40.0) * 0.02
	else:
		n.position.x = -4.6 + (t - 0.9) * 8.5
		n.position.y = y + absf(sin(t * 20.0)) * 0.05
	if _once(r, "look", 0.7):
		guy.set_face("scared", 0.8)
	if _once(r, "hit", 1.27):
		guy.knock(Vector3(-0.2, 1.0, 0), Vector3(3.2, 6.5, 0.6))
		guy.set_face("shocked", 1.4)
		_boom(Vector3(0, 1.1, 0.2), sound, color)
	return n

# A giant ball smashes through the wall and rolls over him.
func _roll(r: Dictionary, t: float, model: String, scl: float, size: float, sound: String, color: Color) -> Node3D:
	if _once(r, "in", 0.0):
		_model(r, model, Vector3(0, size, -5.0), scl)
		sfx.play("stampede", 0.0, 0.85)
		guy.set_face("smug", 0.8)
	var n: Node3D = r.node
	if _once(r, "wall", 1.0):
		room.break_wall()
		_boom(Vector3(0, 1.1, -1.4), "crash", color)
		guy.set_face("scared", 0.6)
	if t > 0.8:
		n.position.z = -3.4 + (t - 0.8) * 5.2
		n.rotation.x += 5.2 / size * _dt
		n.visible = n.position.z < 2.2
	if _once(r, "hit", 1.42):
		guy.flatten(1.3)
		_boom(Vector3(0, 0.6, 0.3), sound, color)
	return n

func _chandelier(r: Dictionary, t: float) -> void:
	var n := _fall(r, t, "chandelier", 1.25, 0.55, "glass", Color("ffe9a8"))
	n.rotation.y = t * 1.6
	if _once(r, "tinkle", 1.3):
		sfx.play("clang", 0.0, 1.2)
		for i in 3:
			fx.burst(Vector3((i - 1) * 0.5, 0.7, 0.4), Color("bfe8ff"), 7, 2.6, 0.05)

func _treadmill(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "treadmill", Vector3(0, -1.6, 0.0), 1.0)
		sfx.play("wood", 0.0, 0.8)
	var n: Node3D = r.node
	n.position.y = lerpf(-1.6, 0.0, smoothstep(0.0, 0.4, t)) - maxf(0.0, t - 3.1) * 4.0
	if not combo and t > 0.4 and t < 2.0:
		var k := (t - 0.4) / 1.6
		var fast := 12.0 + k * 26.0
		_body(Vector3(0, 1.36 + absf(sin(t * fast)) * 0.08, 0.15 - k * 0.1), Vector3(-0.16 * k, 0, sin(t * fast) * 0.12))
		guy.set_face("proud" if k < 0.3 else ("fake_sorry" if k < 0.55 else "scared"), 0.3)
		if fmod(t, maxf(0.09, 0.26 - k * 0.18)) < _dt:
			sfx.play("tap", 0.0, 0.8 + k * 0.5)
			fx.burst(Vector3(0, 0.25, 0.4), WHITE, 1, 1.4, 0.05)
	if _once(r, "rise", 1.0):
		sfx.play("rise", 0.0, 1.0)
	if _once(r, "hit", 2.0):
		if not combo:
			guy.let_go(Vector3(0, 1.3, -0.1), Vector3(0.2, 3.2, -7.5))
		else:
			guy.knock(Vector3(0, 0.6, 0), Vector3(0, 4, -6))
		guy.set_face("shocked", 1.2)
		room.break_wall()
		_boom(Vector3(0, 1.2, -1.2), "crash", Color("cfe4f5"))

func _bus(r: Dictionary, t: float) -> void:
	_ram(r, t, "bus", 0.95, 0.0, PI, "crash", Color("ffc93c"))
	if _once(r, "horn", 0.5):
		sfx.play("horn", 2.0, 0.8)
	if _once(r, "horn2", 1.7):
		sfx.play("horn", -4.0, 1.0)

func _big_wave(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "big_wave", Vector3(0, -2.4, -2.6), 1.35)
		sfx.play("rise", -2.0, 0.75)
		guy.set_face("smug", 1.0)
	var n: Node3D = r.node
	if t < 1.1:
		n.position.y = lerpf(-2.4, 0.2, smoothstep(0.0, 1.1, t))
		n.position.z = -1.5
	elif t < 1.7:
		n.position.z = lerpf(-1.5, -0.3, (t - 1.1) / 0.6)
		n.rotation.x = 0.28 * (t - 1.1) / 0.6
	else:
		n.position.y -= 1.9 * _dt
	n.position.x = sin(t * 3.0) * 0.12
	if _once(r, "look", 0.9):
		guy.set_face("scared", 0.8)
	if _once(r, "hit", 1.45):
		_boom(Vector3(0, 1.2, 0.5), "splash", Color("7fd4ff"))
		fx.burst(Vector3(0, 1.6, 0.6), WHITE, 26, 3.4, 0.07)
		guy.tint(Color(0.3, 0.7, 1.0, 0.45), 4.0)
		if combo:
			guy.knock(Vector3(0, 1, 0), Vector3(1, 5, 2))
	if not combo:
		if t > 1.45 and t < 2.5:
			var k := (t - 1.45) / 1.05
			_body(Vector3(sin(k * 9.0) * 0.5, 1.5 + sin(k * 7.0) * 0.4, 0.35), Vector3(k * 9.0, 0, k * 13.0))
			if fmod(t, 0.1) < _dt:
				fx.burst(Vector3(randf_range(-0.8, 0.8), 1.0, 0.7), Color("bfe8ff"), 3, 2.0, 0.05)
		if _once(r, "out", 2.5):
			guy.let_go(Vector3(0.2, 1.4, 0.2), Vector3(-1.0, 1.0, 0.0))
			guy.set_face("dizzy", 1.6)
			sfx.play("splat")

func _plane(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "plane", Vector3(4.6, 1.5, 0.05), 0.85)
		sfx.play("bigwhoosh", 2.0, 0.8)
	var n: Node3D = r.node
	if t < 0.8:
		n.position.x = 4.2 + sin(t * 40.0) * 0.02
	else:
		n.position.x = 4.2 - (t - 0.8) * 6.4
		n.position.y = 1.5 + maxf(0.0, t - 1.45) * 1.5
		n.rotation.z = -0.25 * smoothstep(1.4, 1.9, t)
	if _once(r, "look", 0.6):
		guy.set_face("scared", 0.8)
	if _once(r, "hit", 1.28):
		_boom(Vector3(0, 1.4, 0.3), "thwack", Color("cfe4f5"))
		if combo:
			guy.knock(Vector3(0, 1, 0), Vector3(-4, 5, 0))
	if not combo:
		if t > 1.28 and t < 2.4:
			# stuck on the nose, off to Goa
			_body(n.position + Vector3(-1.45, -0.05, 0.05), Vector3(0, -PI / 2, -0.25), Vector3.ONE * 0.8)
			guy.set_face("shocked", 0.5)
		if _once(r, "ding", 2.45):
			sfx.play("ding", 0.0, 0.9)
			_body(Vector3(0, 8, 0))
		if _once(r, "drop", 2.75):
			guy.let_go(Vector3(0, 2.9, 0), Vector3(0, -4.5, 0.1))
			sfx.play("whoosh")
		if _once(r, "land", 3.15):
			_boom(Vector3(0, 0.2, 0.2), "thud", Color("cfe4f5"))

func _trolley(r: Dictionary, t: float) -> void:
	var n := _ram(r, t, "trolley", 1.15, 0.0, 0.0, "clang", Color("aeb8c6"))
	if _once(r, "squeak", 0.3):
		sfx.play("stretch", -2.0, 1.3)
	if not combo and t > 1.28 and t < 2.05:
		# he lands inside and goes for a ride
		n.position.x = 0.1 + sin((t - 1.28) * 9.0) * 0.5
		n.rotation.y = (t - 1.28) * 12.0
		_body(n.position + Vector3(0, 1.45, 0), Vector3(0, (t - 1.28) * 12.0, 0), Vector3.ONE * 0.85)
		guy.set_face("scared", 0.4)
	elif not combo and t >= 2.05:
		n.position.x = 0.1 + (t - 2.05) * 7.0
	if not combo and _once(r, "out", 2.05):
		guy.let_go(Vector3(0, 1.6, 0), Vector3(-1.5, 5.0, 0.8))
		_boom(Vector3(0, 1.2, 0.3), "crash", Color("ffc93c"))
		for c in [Color("e8484c"), Color("55b944"), Color("ffcc33"), Color("d06f9d")]:
			fx.burst(Vector3(0, 1.2, 0.4), c, 6, 3.0, 0.08)

func _giant_ball(r: Dictionary, t: float) -> void:
	_roll(r, t, "cricket_ball", 7.4, 0.88, "thwack", Color("b3202c"))
	if _once(r, "cheer", 2.0):
		sfx.play("applause")

func _giant_laddu(r: Dictionary, t: float) -> void:
	_roll(r, t, "laddu", 6.4, 0.84, "splat", Color("f7a71c"))
	if _once(r, "yum", 1.5):
		fx.burst(Vector3(0, 0.8, 0.5), Color("ffc247"), 26, 3.0, 0.09)
		guy.tint(Color(1.0, 0.65, 0.1, 0.4), 4.0)

func _giant_snowball(r: Dictionary, t: float) -> void:
	_roll(r, t, "snowball", 6.2, 0.86, "poof", Color("f4faff"))
	if _once(r, "cold", 1.5):
		fx.burst(Vector3(0, 0.8, 0.5), Color("f4faff"), 34, 3.4, 0.1)
		guy.tint(Color(0.5, 0.8, 1.0, 0.5), 4.0)

func _rubber_stamp(r: Dictionary, t: float) -> void:
	_fall(r, t, "rubber_stamp", 1.15, 0.28, "wood", Color("e5383b"))
	if _once(r, "ink", 1.25):
		guy.tint(Color(0.9, 0.15, 0.2, 0.45), 4.0)
		var l := Label3D.new()
		l.text = "REJECTED"
		l.font_size = 130
		l.pixel_size = 0.0024
		l.outline_size = 34
		l.modulate = Color("ff4f5e")
		l.rotation.z = 0.16
		_extra(r, l, Vector3(0, 2.3, 0.9))
	if r.extra != null:
		r.extra.visible = t < 3.0

func _cannon(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "cannon", Vector3(0, -2.2, 0.0), 1.15)
		sfx.play("wood", 0.0, 0.7)
	var n: Node3D = r.node
	var kick := maxf(0.0, 1.0 - absf(t - 1.95) * 8.0)
	n.position.y = lerpf(-2.2, 0.0, smoothstep(0.0, 0.45, t)) - maxf(0.0, t - 3.1) * 4.0
	n.scale = Vector3(1.15 + kick * 0.25, 1.15 - kick * 0.2, 1.15)
	var mouth := Vector3(0, 1.95, -0.35)
	if combo:
		if _once(r, "hit", 1.95):
			guy.knock(Vector3(0, 0.5, 0), Vector3(0.5, 8, 0))
			_boom(mouth, "burst", Color("ffd23f"))
		return
	if t > 0.4 and t < 0.95:
		var k := (t - 0.4) / 0.55
		_body(Vector3(0, 1.2, 0.2).lerp(mouth, k) + Vector3(0, sin(k * PI) * 0.9, 0), Vector3(k * TAU, 0, 0), Vector3.ONE * lerpf(1.0, 0.55, k))
	elif t >= 0.95 and t < 1.95:
		_body(mouth + Vector3(0, 0.02 + sin(t * 30.0) * 0.01, 0.05), Vector3(-0.3, 0, 0), Vector3.ONE * 0.55)
		guy.set_face("fake_sorry" if t < 1.4 else "scared", 0.3)
		if fmod(t, 0.09) < _dt:
			fx.burst(Vector3(0.45, 0.75, 0.5), Color("ffb638"), 2, 1.2, 0.04)
			sfx.play("steam", -14.0, 1.3)
	elif t >= 1.95 and t < 2.7:
		var k := (t - 1.95) / 0.75
		_body(mouth + Vector3(-0.5 * k, k * 3.6, -k * 5.0), Vector3(-k * 16.0, 0, 0), Vector3.ONE * lerpf(0.6, 0.1, k))
	elif t >= 2.7 and t < 3.0:
		_body(Vector3(0, 9, 0))
	if _once(r, "load", 0.95):
		sfx.play("pop", 0.0, 0.8)
	if _once(r, "hit", 1.95):
		_boom(mouth, "burst", Color("ffd23f"))
		sfx.play("crash", 0.0, 0.8)
		fx.burst(mouth, Color("e8e4f4"), 20, 3.0, 0.14, -0.5, 1.0)
		guy.set_face("shocked", 2.0)
	if _once(r, "star", 2.7):
		fx.burst(Vector3(-0.4, 2.7, -0.8), Color("fff6a8"), 14, 0.9, 0.05, 0.5, 0.6)
		sfx.play("twinkle")
	if _once(r, "back", 3.0):
		guy.let_go(Vector3(0.5, 2.9, 0.2), Vector3(-0.4, -4.5, 0.2))
		sfx.play("applause", -4.0)

func _syringe(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "syringe", Vector3(3.6, 0.95, 0.15), 1.05)
		sfx.play("rise", -4.0, 0.9)
		guy.set_face("scared", 1.6)
		guy.do_act("scared", 1.4)
	var n: Node3D = r.node
	if t < 0.8:
		n.position.x = lerpf(3.6, 1.85, smoothstep(0.0, 0.8, t))
	elif t < 1.35:
		n.position.x = 1.85 + 0.2 * (t - 0.8) / 0.55
	elif t < 1.45:
		n.position.x = lerpf(2.05, 1.15, (t - 1.35) / 0.1)
	elif t > 2.2:
		n.position.x += 3.5 * _dt
	if _once(r, "hit", 1.42):
		_boom(Vector3(0.3, 1.0, 0.3), "squirt", Color("7fe0b0"))
		sfx.play("boing", 2.0, 0.9)
		if combo:
			guy.knock(Vector3(0.3, 1.0, 0), Vector3(-4, 5, 0))
	if combo:
		return
	# he blows up like a balloon and whizzes round the room
	if t > 1.42 and t < 2.1:
		var k := (t - 1.42) / 0.68
		_body(Vector3(0, 1.2 + k * 0.4, 0), Vector3(0, 0, sin(t * 20.0) * 0.1), Vector3(1.0 + k * 0.7, 1.0 + k * 0.12, 1.0 + k * 0.7))
		guy.set_face("shocked", 0.4)
		guy.tint(Color(0.4, 0.9, 0.6, 0.4 * k), 0.3)
	elif t >= 2.1 and t < 3.0:
		var k := (t - 2.1) / 0.9
		_body(Vector3(sin(k * 15.0) * 0.6, 1.6 + cos(k * 11.0) * 0.6, sin(k * 8.0) * 0.3), Vector3(k * 11.0, 0, k * 17.0), Vector3(1.7, 1.12, 1.7).lerp(Vector3.ONE, k))
		if fmod(t, 0.12) < _dt:
			sfx.play("steam", -2.0, 1.2)
	if _once(r, "inflate", 1.5):
		sfx.play("inflate", 2.0)
	if _once(r, "zoom", 2.1):
		sfx.play("balloon", 2.0)
		sfx.play("spin", 0.0, 1.2)
	if _once(r, "end", 3.0):
		guy.let_go(Vector3(0, 1.3, 0), Vector3(0, 0.5, 0))

func _bear_hug(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "bear", Vector3(0, 0, -3.4), 1.05)
		sfx.play("stampede", -4.0, 0.7)
	var n: Node3D = r.node
	if _once(r, "wall", 0.75):
		room.break_wall()
		_boom(Vector3(0, 1.2, -1.4), "crash", Color("a9794a"))
		guy.set_face("smug", 0.4)
	if t < 1.4:
		n.position.z = lerpf(-3.4, -0.75, smoothstep(0.5, 1.4, t))
		n.position.y = absf(sin(t * 13.0)) * 0.06
	if _once(r, "tap", 1.25):
		guy.set_face("scared", 0.9)
	if _once(r, "grab", 1.5):
		_boom(Vector3(0, 1.3, 0.4), "pillow", Color("a9794a"))
		sfx.play("stretch", 0.0, 0.9)
		if combo:
			guy.knock(Vector3(0, 1, 0), Vector3(0, 5, 2))
	if not combo and t > 1.5 and t < 2.75:
		var sq := absf(sin((t - 1.5) * 7.5))
		n.rotation.z = sin((t - 1.5) * 7.5) * 0.12
		n.position.y = sq * 0.08
		_body(Vector3(sin((t - 1.5) * 7.5) * 0.12, 1.45 + sq * 0.08, -0.12), Vector3(0, 0, sin((t - 1.5) * 7.5) * 0.16), Vector3(0.8 - sq * 0.2, 1.05 + sq * 0.2, 0.8))
		guy.set_face("squashed", 0.3)
	for i in 3:
		if _once(r, "sq%d" % i, 1.7 + i * 0.4):
			sfx.play("bounce", 0.0, 1.2 + i * 0.05)
			fx.burst(Vector3(0, 2.1, 0.4), Color("ff7aa8"), 5, 1.2, 0.07, -0.8, 1.0)
	if _once(r, "hit", 2.75):
		if not combo:
			guy.let_go(Vector3(0, 1.4, 0.1), Vector3(0.2, 3.5, 2.5))
		guy.set_face("dizzy", 1.6)
		_boom(Vector3(0, 1.2, 0.3), "pop", Color("ff7aa8"))
	if t > 2.75:
		n.position.z -= 2.4 * _dt

func _bookshelf(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "bookshelf", Vector3(0, -3.0, -1.15), 1.0)
		sfx.play("wood", 0.0, 0.6)
	var n: Node3D = r.node
	if t < 0.6:
		n.position.y = lerpf(-3.0, 0.0, smoothstep(0.0, 0.6, t))
	elif t < 1.25:
		n.rotation.x = sin((t - 0.6) * 12.0) * 0.05 + (t - 0.6) * 0.08
	elif t < 1.55:
		var k := (t - 1.25) / 0.3
		n.rotation.x = lerpf(0.05, 1.42, k * k)
	elif t > 2.5:
		n.rotation.x = maxf(0.0, n.rotation.x - 3.0 * _dt)
		n.position.y -= 3.5 * _dt
	if _once(r, "creak", 0.75):
		sfx.play("wood", 0.0, 0.8)
		guy.set_face("fake_sorry", 0.8)
	if _once(r, "books", 1.0):
		sfx.play("thud")
		for c in [Color("e5383b"), Color("3f8cff"), Color("ffc93c"), Color("55b944")]:
			fx.burst(Vector3(0, 2.4, -0.7), c, 6, 2.2, 0.1)
	if _once(r, "hit", 1.5):
		guy.flatten(1.2)
		_boom(Vector3(0, 0.5, 0.5), "crash", Color("b5763f"))

func _wrecking_ball(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		var hub := Node3D.new()
		var m := M.make("wrecking_ball")
		M.toon(m, 0.008)
		m.position.y = -4.3
		hub.add_child(m)
		add_child(hub)
		hub.position = Vector3(0, 5.5, -0.1)
		r.node = hub
		sfx.play("clang", 0.0, 0.8)
		guy.set_face("smug", 0.9)
	var n: Node3D = r.node
	if t < 1.0:
		n.rotation.z = -1.15
	else:
		n.rotation.z = -1.15 * cos((t - 1.0) * 3.4)
	if t > 3.0:
		n.position.y += 7.0 * _dt
	if _once(r, "whoosh", 1.05):
		sfx.play("bigwhoosh", 2.0)
		guy.set_face("scared", 0.6)
	if _once(r, "hit", 1.44):
		guy.knock(Vector3(-0.3, 1.2, 0), Vector3(5.0, 5.0, -2.5))
		guy.set_face("shocked", 1.4)
		_boom(Vector3(0, 1.2, 0.3), "crash", Color("aeb8c6"))
	if _once(r, "wall", 1.7):
		room.break_wall()
		_boom(Vector3(0.6, 1.2, -1.2), "wood", Color("f4ead8"))

func _claw(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "claw", Vector3(0, 5.0, 0), 1.0)
		sfx.play("spin", -4.0, 1.2)
	var n: Node3D = r.node
	if t < 0.8:
		n.position = Vector3(sin(t * 8.0) * 0.5 * (0.8 - t), lerpf(5.0, 3.4, t / 0.8), 0)
	elif t < 1.2:
		n.position.y = lerpf(3.4, 2.55, (t - 0.8) / 0.4)
	elif t < 2.0:
		n.position.y = lerpf(2.55, 3.3, (t - 1.2) / 0.8)
	elif t < 2.7:
		n.position.x = sin((t - 2.0) * 9.0) * 0.35
	else:
		n.position.y += 4.0 * _dt
	if _once(r, "look", 0.7):
		guy.set_face("scared", 1.0)
	if _once(r, "grab", 1.2):
		_boom(Vector3(0, 2.2, 0.3), "clang", Color("ffd23f"))
		if combo:
			guy.knock(Vector3(0, 2, 0), Vector3(0, 6, 0))
	if not combo and t > 1.2 and t < 2.7:
		var y := n.position.y - 1.35
		_body(Vector3(n.position.x, y, 0), Vector3(0, 0, -sin((t - 1.2) * 9.0) * 0.18))
		guy.set_face("shocked", 0.4)
	if _once(r, "slip", 2.7):
		if not combo:
			guy.let_go(Vector3(0, 2.0, 0), Vector3(0.2, 0.5, 0.4))
		sfx.play("fail", 0.0)
	if _once(r, "hit", 3.05):
		_boom(Vector3(0, 0.3, 0.3), "thud", Color("ffd23f"))
		sfx.play("win", -2.0)
		fx.confetti(Vector3(0, 1.4, 0.3), 20)

func _big_dog(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		_model(r, "puppy", Vector3(0, 6.0, -0.1), 3.1)
		sfx.play("bounce", 0.0, 0.8)
		guy.set_face("smug", 0.8)
	var n: Node3D = r.node
	if t < 1.2:
		var k := maxf(0.0, t - 0.5) / 0.7
		n.position.y = lerpf(5.6, 0.1, k * k)
	elif t < 2.9:
		n.position.y = 0.1 + absf(sin((t - 1.2) * 9.0)) * 0.1 * maxf(0.0, 1.8 - t)
		n.rotation.z = sin(t * 9.0) * 0.06
		n.scale = Vector3(3.1, 3.1 * (1.0 - 0.15 * maxf(0.0, 1.6 - t)), 3.1)
	else:
		n.position.y += 6.0 * _dt
	if _once(r, "hit", 1.18):
		guy.flatten(1.9)
		_boom(Vector3(0, 0.5, 0.7), "thud", Color("ead7ac"))
	for i in 3:
		if _once(r, "lick%d" % i, 1.7 + i * 0.35):
			sfx.play("squirt", 0.0, 0.8 + i * 0.1)
			fx.burst(Vector3(0, 0.6, 1.0), Color("bfe8ff"), 8, 2.0, 0.05)

func _paint_flood(r: Dictionary, t: float) -> void:
	var blue := Color("8d3bff")
	if _once(r, "in", 0.0):
		var hub := Node3D.new()
		var m := M.make("paint_tube")
		M.toon(m, 0.008)
		m.scale = Vector3.ONE * 5.2
		m.rotation.z = PI
		hub.add_child(m)
		add_child(hub)
		hub.position = Vector3(0, 5.2, 0)
		r.node = hub
		guy.set_face("smug", 0.8)
		sfx.play("bigwhoosh", 0.0, 0.9)
	var n: Node3D = r.node
	n.position.y = lerpf(5.2, 3.55, smoothstep(0.0, 0.6, t)) + maxf(0.0, t - 2.3) * 4.0
	var squeeze := smoothstep(0.7, 1.0, t) * (1.0 - smoothstep(2.0, 2.3, t))
	n.scale = Vector3(1.0 - 0.4 * squeeze, 1.0 + 0.12 * squeeze, 1.0 - 0.4 * squeeze)
	if _once(r, "pour", 0.95):
		sfx.play("squirt", 3.0, 0.75)
		var c := CylinderMesh.new()
		c.top_radius = 0.16
		c.bottom_radius = 0.42
		c.height = 1.6
		_extra(r, M.glass(c, Color(blue, 0.95)), Vector3(0, 2.3, 0))
		guy.set_face("shocked", 0.8)
	if r.extra != null:
		r.extra.visible = t < 2.1
		r.extra.scale = Vector3(1.0 + sin(t * 24.0) * 0.1, 1.0, 1.0)
	if t > 1.0 and t < 2.1:
		guy.set_stain(Color(blue, 0.75 * (t - 1.0) / 1.1))
		if fmod(t, 0.06) < _dt:
			fx.burst(Vector3(randf_range(-0.4, 0.4), 1.9, 0.3), blue, 3, 2.4, 0.08)
	if _once(r, "hit", 1.3):
		guy.flatten(0.8)
		_boom(Vector3(0, 0.9, 0.4), "splat", blue)
	if _once(r, "slip", 2.2):
		guy.knock(Vector3(0, 0.3, 0), Vector3(1.6, 3.6, 1.0))
		sfx.play("splat", 2.0, 0.8)

func _giant_buzzer(r: Dictionary, t: float) -> void:
	_fall(r, t, "buzzer", 5.6, 0.72, "horn", Color("e5383b"))
	if _once(r, "again", 1.75):
		sfx.play("horn", 0.0, 0.76)
		fx.trauma = 0.6

func _giant_gavel(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		var hub := Node3D.new()
		var m := M.make("gavel")
		M.toon(m, 0.008)
		m.scale = Vector3.ONE * 5.6
		m.position.y = 1.75
		m.rotation.y = PI / 2
		hub.add_child(m)
		add_child(hub)
		hub.position = Vector3(2.35, 1.0, -0.1)
		hub.rotation.z = -0.9
		r.node = hub
		sfx.play("rise", 0.0, 0.8)
		guy.set_face("scared", 1.4)
		guy.do_act("scared", 1.2)
	var n: Node3D = r.node
	if t < 1.0:
		n.rotation.z = -0.5 - 0.35 * smoothstep(0.0, 0.9, t)
	elif t < 1.18:
		n.rotation.z = lerpf(-0.85, 1.35, pow((t - 1.0) / 0.18, 2.0))
	elif t < 2.2:
		n.rotation.z = 1.35 - absf(sin((t - 1.18) * 10.0)) * 0.1 * maxf(0.0, 1.8 - t)
	else:
		n.position.x += 5.0 * _dt
	if _once(r, "hit", 1.16):
		guy.flatten(1.3)
		_boom(Vector3(0, 0.5, 0.4), "wood", Color("ffd23f"))
		sfx.play("crash", 0.0, 0.9)
