# Buttons for levels 11 to 30. Same rules as moves.gd: each is a short act on a clock.
extends "res://src/moves.gd"

const WHITE := Color("fffaf0")

# ---------- helpers ----------
# Move, turn and squash his whole body. at = his middle.
func _body(at: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> void:
	var g: Node3D = app.guy
	var b := Basis.from_euler(rot) * Basis.from_scale(scl)
	g.captured = true
	g.capture_xf = Transform3D(b, at - b * Vector3(0, 1.2, 0))

func _start(face := "scared", seconds := 1.5) -> void:
	app.guy.reset()
	app.guy.set_face(face, seconds)

func _kit(r: Dictionary, key: String, k: RefCounted, at := Vector3.ZERO, scl := 1.0) -> Node3D:
	return _add(r, key, k.commit(true), at, scl)

# From a to b in an arc; k runs 0..1
func _arc(a: Vector3, b: Vector3, k: float, height := 0.35) -> Vector3:
	return a.lerp(b, k) + Vector3(0, sin(clampf(k, 0.0, 1.0) * PI) * height, 0)

func _thump(at: Vector3, color: Color, sound: String, shake := 0.4) -> void:
	app.sfx.play(sound)
	app.fx.trauma = minf(1.0, app.fx.trauma + shake)
	app.fx.burst(at, color, 8, 2.0, 0.04)

func _word(at: Vector3, word: String, size := 55.0) -> void:
	app.ui.pop(app.camera.unproject_position(at), word, Color("ffd23f"), size)

# A light bump during a longer act. Counts for nothing but the laugh.
func _bump(at: Vector3, push: Vector3, face := "pain_funny") -> void:
	app.guy.impulse(at, push, 0.5)
	app.guy.set_face(face, 0.45)
	app.guy.squash("head", 0.22)

# ---------- 11 restaurant ----------
func _noodle_slurp(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start()
		var k := Kit.new()
		k.cyl(0.05, 0.05, 5.0, Vector3(0, 2.9, 0), Color("f6d063"))
		for i in 7:
			k.torus(0.3, 0.37, Vector3(sin(i * 2.0) * 0.03, -0.42 + i * 0.13, 0), Color("f6d063") if i % 2 else Color("ffe08a"), Vector3(sin(i) * 9, 0, cos(i * 2) * 9))
		_kit(r, "noodle", k, Vector3(0, 4.0, 0))
		app.sfx.play("whoosh")
	var n: Node3D = r.nodes.noodle
	if t < 0.35:
		n.position.y = lerpf(4.0, 1.1, t / 0.35)
		return
	if t < 1.75:
		var k := (t - 0.35) / 1.4
		var y := 1.2 + absf(sin(k * PI * 3.0)) * 0.12 + k * k * k * 3.4
		g.tuck()
		_body(Vector3(sin(t * 9.0) * 0.06, y, 0), Vector3(0, sin(t * 7.0) * 0.8, sin(t * 9.0) * 0.08))
		n.position = Vector3(sin(t * 9.0) * 0.06, y - 0.1, 0)
		n.rotation.y = sin(t * 7.0) * 0.8
	else:
		n.position.y += 4.0 * _dt
	if _once(r, "wrap", 0.35):
		app.sfx.play("stretch")
	if _once(r, "slurp", 0.8):
		app.sfx.play("rise", 0.0, 1.2)
		app.ui.say("girl", "Slurrrrp!", 1.0)
	if _once(r, "gone", 1.75):
		app.sfx.play("burp", 2.0)
		_body(Vector3(0, 6, 0))
	if _once(r, "spit", 2.05):
		g.let_go(Vector3(0.1, 2.9, 0), Vector3(0.3, -3.0, 0.4))
		g.set_face("dizzy", 1.6)
		app.fx.burst(Vector3(0, 2.6, 0.2), Color("d1381f"), 14, 2.2, 0.05)
		_land(r, 0.9, "PTOOEY!", Vector3(0, 2.0, 0.2))

func _soup_dunk(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked")
		_prop(r, "bowl", "soup_bowl", Vector3(0, -0.8, 0.1), 3.0)
		app.sfx.play("pot")
	var bowl: Node3D = r.nodes.bowl
	bowl.position.y = lerpf(-0.8, 0.45, smoothstep(0.0, 0.3, t)) - (maxf(0.0, t - 2.2) * 4.0)
	if t < 0.45:
		_body(Vector3(0, 1.2 + t * 2.0, 0), Vector3(0, 0, t / 0.45 * PI))
		return
	if t < 2.05:
		var dip := maxf(0.0, sin((t - 0.45) * TAU / 0.53 - 0.4))
		_body(Vector3(0, 2.1 - dip * 0.75, 0.05), Vector3(0, 0, PI + sin(t * 12.0) * 0.08))
	for i in 3:
		if _once(r, "dip%d" % i, 0.62 + i * 0.53):
			_thump(Vector3(0, 0.8, 0.35), Color("ff8a3d"), "splash", 0.35)
			g.tint(Color(1.0, 0.45, 0.1, 0.4), 4.0)
			g.set_face("squashed", 0.5)
			if i < 2:
				_word(Vector3(0.3, 1.1, 0.4), "DUNK!")
	if _once(r, "out", 2.05):
		g.let_go(Vector3(0, 1.7, 0.05), Vector3(1.6, 2.4, 0.4))
		_land(r, 0.9, "WAITER! A GUY IN MY SOUP!", Vector3(0, 1.2, 0.3))

# ---------- 12 gym ----------
func _rope_spin(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("scared", 2.4)
		var k := Kit.new()
		for i in 12:          # a loop from hand to hand
			var a := i * PI / 12.0
			var b := (i + 1) * PI / 12.0
			var p := Vector3(cos(a) * 0.72, -sin(a) * 1.4, 0)
			var q := Vector3(cos(b) * 0.72, -sin(b) * 1.4, 0)
			k.capsule(0.03, p.distance_to(q) + 0.05, (p + q) / 2, Color("ff5fa0"), Vector3(0, 0, rad_to_deg(atan2(q.y - p.y, q.x - p.x)) + 90.0))
		for x in [-0.72, 0.72]:
			k.capsule(0.05, 0.24, Vector3(x, 0, 0), Color("3f8cff"), Vector3(0, 0, 90))
		_kit(r, "rope", k, Vector3(0, 1.25, 0))
	var turn := t * TAU / 0.5
	var rope: Node3D = r.nodes.rope
	rope.rotation.x = turn
	rope.visible = t < 2.1
	if t < 2.0:
		var hop := absf(sin(t * PI / 0.5))
		_body(Vector3(0, 1.2 + hop * 0.32, 0), Vector3(0, 0, sin(t * 13.0) * 0.05), Vector3(1.0 + (1.0 - hop) * 0.1, 0.9 + hop * 0.14, 1.0))
	for i in 4:
		if _once(r, "hop%d" % i, i * 0.5 + 0.05):
			app.sfx.play("whoosh", -2.0, 0.9 + i * 0.12)
			_word(Vector3(0.45, 1.2, 0.3), "%d!" % (i + 1), 45.0)
	if _once(r, "trip", 2.0):
		_drop(r, "rope")
		r.nodes.rope = _add(r, "none", Node3D.new())
		app.sfx.play("snap")
		g.let_go(Vector3(0, 1.3, 0), Vector3(0, 1.5, 0.4))
		g.impulse(Vector3(0, 0.2, 0), Vector3(0, 3.5, 5.0), 0.7)
		_land(r, 0.85, "NO PAIN, NO GAIN!", Vector3(0, 0.6, 0.3))

func _barbell_drop(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("proud", 0.9)
		_prop(r, "bar", "barbell", Vector3(0, 4.2, 0.1), 0.95)
		app.sfx.play("bigwhoosh")
	var bar: Node3D = r.nodes.bar
	if t < 0.3:
		bar.position.y = lerpf(4.2, 2.35, t / 0.3)
		g.do_act("flail", 0.3)
		return
	if t < 1.5:
		var tired := (t - 0.3) / 1.2
		bar.position = Vector3(sin(t * 38.0) * 0.02 * (1.0 + tired * 2.0), 2.35 - tired * 0.2, 0.1)
		bar.rotation.z = sin(t * 9.0) * 0.07 * (0.4 + tired)
		g.do_act("flail", 0.3)
		g.shake = tired * 0.4
		g.set_face("proud" if tired < 0.3 else ("fake_sorry" if tired < 0.6 else "scared"), 0.2)
	elif t < 2.2:
		bar.position.y = lerpf(2.15, 0.55, minf(1.0, (t - 1.5) / 0.14))
		bar.rotation.z = 0.0
	else:
		bar.position.y += 7.0 * _dt
	if _once(r, "grab", 0.3):
		_thump(Vector3(0, 2.2, 0.2), Color("aeb8c6"), "clang", 0.25)
	if _once(r, "drop", 1.62):
		g.flatten(0.6)
		_thump(Vector3(0, 0.5, 0.4), Color("aeb8c6"), "crash")
		_land(r, 0.95, "ONE REP!", Vector3(0, 0.7, 0.3))

# ---------- 13 road trip ----------
func _cone_stack(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 1.0)
	for i in 3:
		var at := 0.1 + i * 0.28
		var key := "cone%d" % i
		var stay := Vector3(sin(i * 2.0) * 0.03, 0.34 + i * 0.2, 0)
		if t >= at and not r.flags.has(key):
			r.flags[key] = true
			_prop(r, key, "traffic_cone", _head() + Vector3(0, 2.0, 0), 1.9)
		if r.nodes.has(key):
			var k := minf(1.0, (t - at) / 0.16)
			r.nodes[key].position = _head() + stay + Vector3(0, (1.0 - k) * 1.6, 0)
			r.nodes[key].rotation.z = sin(t * 14.0) * 0.05 * (i + 1)
			if k >= 1.0 and _once(r, "clop%d" % i, 0.0):
				app.sfx.play("plastic", 0.0, 0.9 + i * 0.15)
				_bump(_head(), Vector3(0, -2.5, 0), "squashed")
	if _once(r, "hand", 1.1):
		app.girl.act("punch", app.camera, _head() + Vector3(0, 0.9, 0.1))
	if _once(r, "hit", 1.25):
		for i in 3:
			_drop(r, "cone%d" % i)
			app.fx.burst(_head() + Vector3(0, 0.5, 0.1), Color("ff7a1a") if i != 1 else WHITE, 8, 3.0, 0.07)
		g.flatten(0.35)
		app.sfx.play("horn", 2.0)
		_land(r, 0.85, "ROAD CLOSED!", _head())

func _tyre_stack(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 1.6)
		g.tuck()
	for i in 4:
		var at := i * 0.2
		var key := "tyre%d" % i
		if t >= at and not r.flags.has(key):
			r.flags[key] = true
			var k := Kit.new()
			k.torus(0.3, 0.58, Vector3.ZERO, Color("2f2c38"), Vector3.ZERO, Vector3(1, 1.05, 1))
			k.torus(0.47, 0.52, Vector3(0, 0.12, 0), WHITE)
			_kit(r, key, k, Vector3(0, 4, 0))
		if r.nodes.has(key):
			var k := minf(1.0, (t - at) / 0.18)
			r.nodes[key].position = Vector3(sin(i * 3.0) * 0.04, 0.16 + i * 0.29 + (1.0 - k) * 3.0, 0)
			if t > 1.0:
				r.nodes[key].position.x += sin(t * 50.0) * 0.03 * (t - 1.0)
			if k >= 1.0 and _once(r, "sit%d" % i, 0.0):
				app.sfx.play("bounce", 0.0, 0.8 + i * 0.1)
				app.fx.trauma = minf(1.0, app.fx.trauma + 0.25)
	if t < 1.7:
		_body(Vector3(0, 1.2 - smoothstep(1.0, 1.7, t) * 0.4, 0), Vector3.ZERO, Vector3(0.8, 1.0, 0.8))
	if _once(r, "creak", 1.05):
		app.sfx.play("stretch", 0.0, 0.8)
		g.set_face("scared", 0.7)
	if _once(r, "pop", 1.7):
		g.let_go(Vector3(0, 1.5, 0), Vector3(0.4, 7.0, 0.3))
		g.set_face("shocked", 1.0)
		app.sfx.play("pop", 3.0, 0.75)
		app.sfx.play("boing", 2.0, 0.8)
		_land(r, 0.95, "PUNCTURE!", Vector3(0, 1.4, 0.4))
	if t > 1.7:
		for i in 4:
			r.nodes["tyre%d" % i].position += Vector3(cos(i * 2.2) * 2.6, 0.4 - (t - 1.7) * 4.0, 1.2) * _dt

# ---------- 14 beach ----------
func _sand_bury(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 1.0)
		var k := Kit.new()
		k.dome(0.95, Vector3.ZERO, Color("f0d08c"), Vector3(1, 0.72, 0.85))
		for i in 6:
			k.ball(0.17, Vector3(cos(i * 1.05) * 0.8, 0.06, sin(i * 1.05) * 0.68), Color("e6c278"), Vector3(1.2, 0.7, 1))
		_kit(r, "heap", k, Vector3(0, -0.7, 0.05))
		app.sfx.play("poof")
	var up := smoothstep(0.05, 0.7, t)
	r.nodes.heap.position.y = lerpf(-0.7, 0.0, up)
	if t < 2.2:
		_body(Vector3(sin(t * 30.0) * 0.012, lerpf(1.2, 0.36, up), 0))
		if t < 0.7 and fmod(t, 0.08) < _dt:
			app.fx.burst(Vector3(randf_range(-0.6, 0.6), 0.4, 0.4), Color("f0d08c"), 2, 1.8, 0.05)
	if _once(r, "bucket", 0.95):
		_prop(r, "bucket", "sand_bucket", Vector3(0, 3, 0), 2.6).rotation.z = PI
	if r.nodes.has("bucket"):
		var top := 0.36 + 0.8 + 0.5
		r.nodes.bucket.position = Vector3(0, lerpf(3.0, top + 0.1, minf(1.0, (t - 0.95) / 0.2)) - 0.0, 0)
	for i in 3:
		if _once(r, "pat%d" % i, 1.2 + i * 0.24):
			app.girl.act("slap", app.camera, Vector3(0, 1.9, 0.2))
			app.sfx.play("thud", 0.0, 1.0 + i * 0.1)
			app.fx.trauma = 0.35
			g.set_face("squashed", 0.3)
	if _once(r, "lift", 2.0):
		_drop(r, "bucket")
		app.sfx.play("pop")
	if _once(r, "out", 2.2):
		g.let_go(Vector3(0, 1.0, 0), Vector3(0.8, 6.0, 0.4))
		g.tint(Color(0.94, 0.8, 0.5, 0.45), 3.0)
		app.fx.burst(Vector3(0, 0.6, 0.3), Color("f0d08c"), 24, 3.2, 0.07)
		app.sfx.play("burst")
		_land(r, 0.9, "SANDCASTLE!", Vector3(0, 0.9, 0.4))
	if t > 2.2:
		r.nodes.heap.scale.y = maxf(0.05, 1.0 - (t - 2.2) * 2.0)

func _coconut_rain(r: Dictionary, t: float) -> void:
	_rain(r, t, "coconut", 5, 0.27, 1.5, "wood", "BONK!", "PALM TREE JUSTICE!")

# n things fall on his head one after another; the last one knocks him over
func _rain(r: Dictionary, t: float, model: String, n: int, gap: float, scl: float, sound: String, word: String, last: String) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 0.4)
	for i in n:
		var at := 0.15 + i * gap
		var key := "d%d" % i
		if t >= at and not r.flags.has(key):
			r.flags[key] = true
			_prop(r, key, model, Vector3(0, 4, 0), scl)
			app.sfx.play("whoosh", -6.0, 1.2)
		if not r.nodes.has(key):
			continue
		var k := (t - at) / 0.22
		var side := (-1.0 if i % 2 else 1.0)
		var top := _head() + Vector3(side * 0.08, 0.45, 0)
		if k < 1.0:
			r.nodes[key].position = Vector3(side * 0.1, 4.2, 0).lerp(top, k * k)
			r.nodes[key].rotation += Vector3(6, 2, 4) * _dt
		else:
			if _once(r, "hit%d" % i, 0.0):
				app.sfx.play(sound, 0.0, 0.9 + i * 0.09)
				app.fx.trauma = minf(1.0, app.fx.trauma + 0.3)
				if i < n - 1:
					_bump(_head(), Vector3(-side * 1.4, -1.5, 0), "squashed" if i % 2 else "pain_funny")
					_word(_head() + Vector3(side * 0.35, 0.3, 0), word)
				else:
					g.knock(_head(), Vector3(-side * 1.6, 1.2, -2.2))
					g.add_lump()
					_land(r, 0.9, last, _head())
			var f := k - 1.0
			r.nodes[key].position = top + Vector3(side * f * 0.45, f * 0.5 - f * f * 0.42, f * 0.2)
			if r.nodes[key].position.y < 0.0:
				_drop(r, key)

# ---------- 15 airport ----------
func _stamp_him(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("fake_sorry", 0.4)
		_prop(r, "stamp", "rubber_stamp", _head() + Vector3(0.6, 0.3, 1.5), 0.26).rotation.x = -PI / 2
	var s: Node3D = r.nodes.stamp
	var spots := [["chest", Vector3(0, 0.02, 0.21)], ["hips", Vector3(0, -0.02, 0.19)], ["head", Vector3.ZERO]]
	for i in 3:
		var at := 0.35 + i * 0.4
		var aim: Vector3 = [g.pos[g.CHEST], g.pos[g.PELVIS], _head()][i] + Vector3(0, 0, 0.4 if i == 2 else 0.28)
		if t > at - 0.2 and t < at + 0.2:
			var k := absf(t - at) / 0.2
			s.position = aim + Vector3(0, 0, 0.05 + k * 0.9)
		if _once(r, "hit%d" % i, at):
			_thump(aim, RED, "wood", 0.35)
			var k := Kit.new()
			k.torus(0.1, 0.13, Vector3.ZERO, RED, Vector3(90, 0, 0), Vector3(1, 0.4, 1))
			for d in [-1.0, 1.0]:
				k.box(Vector3(0.2, 0.03, 0.015), Vector3.ZERO, RED, Vector3(0, 0, 45 * d))
			var where: Vector3 = spots[i][1] if i < 2 else g.face_point(0, 0.47) + Vector3(0, 0, 0.01)
			g.wear("stamp%d" % i, k.commit(), spots[i][0], Transform3D(Basis.from_euler(Vector3(-0.35 if i == 2 else 0.0, 0, 0.3)), where))
			if i < 2:
				_bump(aim, Vector3(0, 0.3, -3.2))
				_word(aim, "DENIED!")
			else:
				g.knock(aim, Vector3(0.3, 1.0, -4.5))
				_land(r, 0.85, "NO ENTRY!", aim)
	if t > 1.35:
		s.position += Vector3(2.0, 1.0, 2.0) * _dt

const RED := Color("e5383b")

func _pack_him(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 1.0)
		_prop(r, "case", "suitcase", Vector3(0, -0.8, 0.15), 2.7)
		app.sfx.play("wood", 0.0, 0.8)
	var c: Node3D = r.nodes.case
	var y := 0.66
	if t < 0.25:
		c.position.y = lerpf(-0.8, y, t / 0.25)
	elif t < 0.9:
		var k := (t - 0.25) / 0.65
		_body(Vector3(0, 1.2 + sin(k * PI) * 1.3, lerpf(0.0, 0.1, k)), Vector3(k * TAU, 0, k * 2.0), Vector3.ONE * lerpf(1.0, 0.2, k))
	elif t < 2.2:
		_body(Vector3(0, 0.7, 0.1), Vector3.ZERO, Vector3.ONE * 0.05)
		var shake := sin(t * 42.0) * 0.05 * (1.0 if fmod(t, 0.45) < 0.28 else 0.2)
		c.position = Vector3(shake, y + absf(shake) * 0.8, 0.15)
		c.rotation.z = shake * 2.5
	elif t < 2.32:
		c.scale = Vector3.ONE * 2.7 * (1.0 + (t - 2.2) * 2.0)
	if _once(r, "shut", 0.9):
		_thump(Vector3(0, 0.8, 0.4), Color("ffb020"), "thud", 0.4)
		app.sfx.play("snap")
		_word(Vector3(0, 1.4, 0.3), "ZZZIP!")
	if _once(r, "help", 1.3):
		app.ui.say("guy", "I can't feel my elbows!", 0.9)
	if _once(r, "open", 2.32):
		_drop(r, "case")
		r.nodes.case = _add(r, "none", Node3D.new())
		g.let_go(Vector3(0, 1.0, 0.1), Vector3(-0.6, 6.5, 0.4))
		app.sfx.play("burst", 2.0)
		app.fx.burst(Vector3(0, 0.8, 0.3), Color("ffb020"), 14, 3.2, 0.09)
		app.fx.confetti(Vector3(0, 0.9, 0.3), 20)
		_land(r, 0.95, "EXCESS BAGGAGE!", Vector3(0, 1.0, 0.3))

# ---------- 16 supermarket ----------
func _egg_barrage(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("scared", 1.4)
	for i in 6:
		var at := 0.1 + i * 0.2
		var key := "egg%d" % i
		if t >= at and not r.flags.has(key):
			r.flags[key] = true
			_prop(r, key, "egg", Vector3.ZERO, 1.2)
			app.girl.act("throw", app.camera, Vector3(0.2, 1.3, 1.6))
			app.sfx.play("whoosh", -6.0, 1.4)
		if not r.nodes.has(key):
			continue
		var k := (t - at) / 0.2
		var local: Vector3 = [g.face_point(-0.14, 0.42), Vector3(0.06, 0.05, 0.21), g.face_point(0.16, 0.2), Vector3(-0.08, -0.12, 0.2), g.face_point(0.0, 0.52), g.face_point(-0.02, 0.27)][i]
		var bone := "chest" if i in [1, 3] else "head"
		var aim: Vector3 = g._attach[bone].global_transform * local
		r.nodes[key].position = _arc(Vector3(0.35 - i * 0.12, 1.0, 2.2), aim, minf(k, 1.0), 0.25)
		r.nodes[key].rotation.x = k * 5.0
		if k >= 1.0:
			_drop(r, key)
			app.sfx.play("splat", 0.0, 1.1 + i * 0.04)
			var y := Kit.new()
			y.ball(0.1, Vector3.ZERO, WHITE, Vector3(1.2, 1.0, 0.18))
			y.ball(0.05, Vector3(0.07, -0.06, 0), WHITE, Vector3(1, 1.3, 0.3))
			y.ball(0.045, Vector3(0, 0, 0.02), Color("ffb81f"), Vector3(1, 1, 0.6))
			g.wear("yolk%d" % i, y.commit(), bone, Transform3D(Basis.IDENTITY, local + Vector3(0, 0, 0.012)))
			app.fx.burst(aim, WHITE, 5, 1.8, 0.03)
			if i < 5:
				_bump(aim, Vector3(0, 0.2, -2.4), "squashed" if i % 2 else "pain_funny")
			else:
				g.knock(aim, Vector3(0.2, 1.2, -4.0))
				_land(r, 0.85, "SUNNY SIDE UP!", aim)

func _scan_him(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("fake_sorry", 1.4)
		g.do_act("scared", 1.4)
		var b := BoxMesh.new()
		b.size = Vector3(1.3, 0.035, 0.9)
		_add(r, "beam", M.glass(b, Color(1.0, 0.15, 0.2, 0.6)), Vector3(0, 2.4, 0.2))
	r.nodes.beam.position.y = 1.25 + cos(t * PI / 0.45) * 1.15
	r.nodes.beam.visible = t < 1.4
	for i in 3:
		if _once(r, "beep%d" % i, 0.2 + i * 0.45):
			app.sfx.play("ding", 0.0, 1.25 if i < 2 else 0.8)
			_word(_head() + Vector3(0.35, 0.1, 0.2), ["BRAIN: 0", "CHARM: 2%", "PRICE?"][i], 62.0)
			g.shake = 0.25
	if _once(r, "tag", 1.4):
		var k := Kit.new()
		k.box(Vector3(0.4, 0.24, 0.02), Vector3.ZERO, Color("ffe45e"))
		k.box(Vector3(0.42, 0.26, 0.012), Vector3.ZERO, RED)
		var tag := k.commit()
		var l := Label3D.new()
		l.text = "90% OFF"
		l.font_size = 64
		l.pixel_size = 0.0013
		l.modulate = RED
		l.outline_size = 0
		l.position.z = 0.014
		tag.add_child(l)
		g.wear("tag", tag, "head", Transform3D(Basis.from_euler(Vector3(-0.25, 0, 0.12)), g.face_point(0, 0.47) + Vector3(0, 0, 0.03)))
		app.girl.act("slap", app.camera, _head())
		app.sfx.play("slap", 3.0)
		g.knock(_head(), Vector3(1.4, 0.8, -3.4))
		_land(r, 0.85, "CLEARANCE SALE!", _head())

# ---------- 17 cricket ----------
func _hit_six(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("scared", 1.0)
		var hub := Node3D.new()
		var bat := M.make("cricket_bat")
		M.toon(bat, 0.004)
		bat.scale = Vector3.ONE * 4.2
		bat.position.y = -1.0
		hub.add_child(bat)
		_add(r, "bat", hub, Vector3(1.05, 1.9, 0.75))
		app.sfx.play("rise", -4.0, 0.9)
	var bat: Node3D = r.nodes.bat
	if t < 0.55:
		bat.rotation = Vector3(0, -0.4, 0.9 + sin(t * 30.0) * 0.03 + t * 0.5)
	elif t < 0.72:
		bat.rotation.z = lerpf(1.2, -1.5, (t - 0.55) / 0.17)
	else:
		bat.position += Vector3(1.5, 1.0, 1.5) * _dt
	if _once(r, "crack", 0.64):
		app.sfx.play("wood", 4.0, 0.85)
		app.sfx.play("thwack", 3.0)
		app.fx.burst(Vector3(0, 1.0, 0.3), Color("fff6a8"), 16, 3.0, 0.05)
		app.fx.trauma = 0.9
		g.set_face("shocked", 2.0)
	if t > 0.64 and t < 2.25:
		var k := (t - 0.64) / 1.61
		_body(Vector3(-0.9 * k, 1.2 + sin(k * PI * 0.62) * 3.4, -k * 7.0), Vector3(-k * 14.0, 0, k * 5.0), Vector3.ONE * lerpf(1.0, 0.5, k))
	if _once(r, "crowd", 1.2):
		app.sfx.play("applause")
		app.ui.banner("SIX!", Color("ffd23f"), 0.7)
	if _once(r, "back", 2.25):
		g.let_go(Vector3(0.1, 2.9, 0), Vector3(0, -3.0, 0.2))
		app.sfx.play("whoosh")
		_land(r, 1.0, "OUT OF THE PARK!", Vector3(0, 2.1, 0.2))

func _bowl_him(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("proud", 0.7)
		g.do_act("boxer", 0.7)
		for i in 3:
			var k := Kit.new()
			k.cyl(0.035, 0.035, 1.1, Vector3.ZERO, Color("f0d39a"))
			k.cyl(0.037, 0.037, 0.12, Vector3(0, 0.3, 0), Color("3f8cff"))
			_kit(r, "st%d" % i, k, Vector3((i - 1) * 0.2, 0.55, -0.45))
		_prop(r, "ball", "cricket_ball", Vector3(0.4, 1.9, 2.4), 1.0)
		app.girl.act("throw", app.camera, Vector3(0.3, 1.6, 1.8))
		app.sfx.play("whoosh")
	if t < 0.68:
		var b: Node3D = r.nodes.ball
		if t < 0.4:
			b.position = Vector3(0.4, 1.9, 2.4).lerp(Vector3(0.05, 0.12, 0.9), (t / 0.4))
		else:
			b.position = Vector3(0.05, 0.12, 0.9).lerp(Vector3(0, 0.25, 0.0), (t - 0.4) / 0.3)
		b.rotation.x -= 20.0 * _dt
	if _once(r, "pitch", 0.4):
		app.sfx.play("bounce")
	if _once(r, "hit", 0.68):
		_drop(r, "ball")
		app.sfx.play("wood", 2.0)
		app.sfx.play("clang", -6.0, 1.3)
		g.knock(Vector3(0, 0.2, 0), Vector3(0.3, 3.0, 0.5))
		g.impulse(Vector3(0, 0.1, 0), Vector3(0, 5.0, 6.0), 0.6)
		app.ui.say("girl", "HOWZAAAT!", 1.1)
		_land(r, 0.9, "CLEAN BOWLED!", Vector3(0, 0.5, 0.3))
	if t > 0.68:
		for i in 3:
			var n: Node3D = r.nodes["st%d" % i]
			n.position += Vector3((i - 1) * 2.2, 3.4 - (t - 0.68) * 9.0, -0.8 + i * 0.5) * _dt
			n.rotation += Vector3(9, 0, 7 - i * 5) * _dt

# ---------- 18 wedding ----------
func _garland_spin(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 1.2)
	for i in 4:
		var at := i * 0.22
		var key := "gar%d" % i
		if t >= at and not r.flags.has(key):
			r.flags[key] = true
			var k := Kit.new()
			for j in 16:
				var a := j * TAU / 16.0
				k.ball(0.075, Vector3(cos(a) * 0.4, sin(a * 2.0) * 0.02, sin(a) * 0.33), [Color("ff9a1f"), Color("ff4f79"), Color("ffd23f"), WHITE][i] if j % 3 else Color("ffe08a"))
			_kit(r, key, k, Vector3(0, 3.5, 0))
			app.sfx.play("whoosh", -4.0, 1.0 + i * 0.1)
		if r.nodes.has(key):
			var k := minf(1.0, (t - at) / 0.22)
			r.nodes[key].position = Vector3(0, lerpf(3.4, 0.62 + i * 0.25, k), 0)
			if k >= 1.0 and _once(r, "puff%d" % i, 0.0):
				app.sfx.play("poof")
	if t > 1.0 and t < 1.9:
		var k := (t - 1.0) / 0.9
		var spin := k * k * 30.0
		g.tuck()
		_body(Vector3(0, 1.2, 0), Vector3(0, spin, sin(spin * 0.5) * 0.08))
		for i in 4:
			r.nodes["gar%d" % i].rotation.y = spin
			r.nodes["gar%d" % i].scale = Vector3.ONE * (1.0 + k * 0.4)
		if fmod(t, 0.2) < _dt:
			app.sfx.play("whoosh", -4.0, 0.9 + k * 0.4)
	if _once(r, "out", 1.9):
		for i in 4:
			_drop(r, "gar%d" % i)
			app.fx.burst(Vector3(0, 0.7 + i * 0.25, 0.2), [Color("ff9a1f"), Color("ff4f79"), Color("ffd23f"), WHITE][i], 9, 2.8, 0.06, 2.5, 1.2)
		g.let_go(Vector3(0, 1.25, 0), Vector3(-2.2, 2.0, 0.5))
		g.set_face("dizzy", 1.6)
		app.sfx.play("fanfare", -2.0, 1.2)
		_land(r, 0.9, "JUST MARRIED (NOT)!")

func _dhol_beat(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("scared", 0.6)
	const BEATS := [0.2, 0.42, 0.64, 0.75, 0.97, 1.19, 1.3, 1.41]
	_body(Vector3(0, 1.0 + absf(sin(t * 14.0)) * 0.07, 0.15), Vector3(0, 0, PI / 2 * smoothstep(0.0, 0.18, t)), Vector3(1.0, 0.86, 1.0)) if t < 1.62 else null
	for i in BEATS.size():
		if _once(r, "b%d" % i, BEATS[i]):
			var side := -1.0 if i % 2 else 1.0
			app.girl.act("slap", app.camera, Vector3(side * 0.6, 1.0, 0.4))
			app.sfx.play("pot" if i % 2 else "thud", 1.0, 0.8 if side > 0 else 1.15)
			app.fx.trauma = minf(1.0, app.fx.trauma + 0.22)
			g.set_face("squashed" if i % 2 else "pain_funny", 0.3)
			app.fx.burst(Vector3(side * 0.6, 1.0, 0.4), Color("ffd23f"), 3, 1.6, 0.03)
			_word(Vector3(side * 0.55, 1.3, 0.3), "DHIN" if i % 2 else "DHA", 45.0)
	if _once(r, "out", 1.62):
		g.let_go(Vector3(0, 1.1, 0.1), Vector3(0.3, 4.5, -1.0))
		app.sfx.play("gong", 0.0)
		app.fx.confetti(Vector3(0, 1.4, 0.3), 24)
		_land(r, 0.95, "BALLE BALLE!")

# ---------- 19 office ----------
func _paper_storm(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("scared", 1.8)
		for i in 16:
			var k := Kit.new()
			k.box(Vector3(0.24, 0.32, 0.008), Vector3.ZERO, [WHITE, Color("fff3a8"), Color("dbe9ff")][i % 3])
			for j in 4:
				k.box(Vector3(0.16, 0.012, 0.012), Vector3(0, 0.08 - j * 0.045, 0), Color("9aa3b0"))
			_kit(r, "p%d" % i, k)
		app.sfx.play("bigwhoosh")
	var close := 1.0 - smoothstep(1.1, 1.7, t) * 0.62
	for i in 16:
		if r.nodes.has("p%d" % i):
			var a := i * 0.9 + t * (7.0 + i % 3)
			var n: Node3D = r.nodes["p%d" % i]
			n.position = Vector3(cos(a) * 0.95 * close, 0.35 + fmod(i * 0.31 + t * 0.5, 1.9), sin(a) * 0.8 * close)
			n.rotation = Vector3(a, a * 0.7, i)
			n.scale = Vector3.ONE * minf(1.0, t * 3.0)
	if t < 1.75:
		_body(Vector3(sin(t * 8.0) * 0.12, 1.25 + sin(t * 5.0) * 0.08, 0), Vector3(0, t * t * 5.0, sin(t * 8.0) * 0.15))
		if fmod(t, 0.22) < _dt:
			app.sfx.play("paper", 0.0, 0.9 + t * 0.2)
	if _once(r, "out", 1.75):
		for i in 16:
			_drop(r, "p%d" % i)
		g.let_go(Vector3(0, 1.3, 0), Vector3(1.8, 2.6, 0.4))
		g.set_face("dizzy", 1.6)
		app.fx.burst(Vector3(0, 1.3, 0.2), WHITE, 26, 3.2, 0.09, 2.0, 1.3)
		_land(r, 0.9, "OUT OF OFFICE!")

func _sticky_notes(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 0.4)
	const TEXTS := ["NO", "WHY", "NOPE", "UGH", "OOPS", "SHH", "BYE"]
	for i in 7:
		if _once(r, "n%d" % i, 0.12 + i * 0.17):
			var head := i in [0, 2, 4, 6]
			var spot: Vector3
			if head:
				spot = g.face_point([-0.19, 0, 0.19, 0, 0.0, 0, 0.0][i], [0.2, 0, 0.2, 0, 0.47, 0, 0.12][i]) + Vector3(0, 0, 0.02 + (0.04 if i == 6 else 0.0))
			else:
				spot = [Vector3.ZERO, Vector3(-0.1, 0.02, 0.22), Vector3.ZERO, Vector3(0.11, -0.06, 0.22), Vector3.ZERO, Vector3(0, 0.0, 0.21)][i]
			var k := Kit.new()
			k.box(Vector3(0.19, 0.19, 0.012), Vector3.ZERO, [Color("ffe45e"), Color("ff9ecb"), Color("9fe8b0")][i % 3])
			var n := k.commit()
			var l := Label3D.new()
			l.text = TEXTS[i]
			l.font_size = 52
			l.pixel_size = 0.0012
			l.modulate = Color("33202a")
			l.outline_size = 0
			l.position.z = 0.01
			n.add_child(l)
			var bone := "head" if head else ("hips" if i == 5 else "chest")
			g.wear("note%d" % i, n, bone, Transform3D(Basis.from_euler(Vector3(0, spot.x * 1.4, sin(i * 2.3) * 0.2)), spot))
			var at: Vector3 = g._attach[bone].global_transform * spot
			app.girl.act("slap", app.camera, at)
			app.sfx.play("slap", -2.0, 1.1 + i * 0.05)
			app.sfx.play("paper", -4.0)
			if i < 6:
				_bump(at, Vector3(signf(spot.x) * -1.2, 0, -2.2), "pain_funny")
			else:
				g.knock(at, Vector3(0, 0.8, -4.2))
				_land(r, 0.85, "NOTED!", at)

# ---------- 20 fair ----------
func _ring_the_bell(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("scared", 2.0)
		_prop(r, "tower", "bell_tower", Vector3(0, -2.4, -0.6), 0.98)
		var hub := Node3D.new()
		var h := M.make("toy_hammer")
		M.toon(h, 0.004)
		h.scale = Vector3.ONE * 3.4
		h.position.y = 0.75
		hub.add_child(h)
		_add(r, "ham", hub, Vector3(1.0, 0.2, 0.8))
		app.sfx.play("wood", 0.0, 0.7)
	r.nodes.tower.position.y = lerpf(-2.4, 0.0, smoothstep(0.0, 0.3, t))
	var h: Node3D = r.nodes.ham
	if t < 0.6:
		h.rotation.z = -0.5 * smoothstep(0.1, 0.55, t)
	elif t < 0.74:
		h.rotation.z = lerpf(-0.5, 1.5, (t - 0.6) / 0.14)
	elif t > 1.2:
		h.position += Vector3(3, 0, 1) * _dt
	if _once(r, "bang", 0.74):
		app.sfx.play("bounce", 4.0, 0.8)
		app.fx.trauma = 0.7
		app.fx.burst(Vector3(0.1, 0.15, 0.6), Color("ffd23f"), 12, 2.6, 0.05)
	if t > 0.74 and t < 1.3:
		var k := (t - 0.74) / 0.56
		_body(Vector3(0, 1.2 + (1.0 - (1.0 - k) * (1.0 - k)) * 0.5, -0.2), Vector3(0, k * 6.0, 0), Vector3(1.0 - 0.15 * (1.0 - k), 1.0 + 0.25 * (1.0 - k), 1.0))
	elif t >= 1.3 and t < 1.75:
		_body(Vector3(0, 1.7, -0.2), Vector3(0, 0, sin(t * 50.0) * 0.1), Vector3(1.12, 0.86, 1.0))
	if _once(r, "ding", 1.3):
		app.sfx.play("gong", 3.0, 1.3)
		app.sfx.play("ding", 3.0)
		g.set_face("dizzy", 1.6)
		app.fx.confetti(Vector3(0, 2.6, 0.2), 30)
		_land(r, 0.95, "DING DING DING!", Vector3(0, 2.4, 0.2))
	if _once(r, "fall", 1.75):
		g.let_go(Vector3(0, 1.7, -0.2), Vector3(0.9, 0.6, 0.2))
	if t > 2.2:
		r.nodes.tower.position.y -= 5.0 * _dt

func _floss_wrap(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 2.2)
		g.tuck()
		for i in 14:
			var k := Kit.new()
			k.ball(0.33, Vector3.ZERO, Color("ff9ecb") if i % 2 else Color("ffc4e2"))
			_kit(r, "f%d" % i, k, Vector3.ZERO, 0.01)
		app.sfx.play("spin", -2.0, 1.2)
	var spin := t * 9.0
	if t < 1.75:
		_body(Vector3(0, 1.2 + sin(t * 6.0) * 0.05, 0), Vector3(0, spin, 0))
	for i in 14:
		if r.nodes.has("f%d" % i):
			var n: Node3D = r.nodes["f%d" % i]
			var a := i * 2.4 + spin
			n.position = Vector3(cos(a) * 0.3, 0.45 + i * 0.085, sin(a) * 0.3 * 0.9)
			n.scale = Vector3.ONE * clampf((t - i * 0.07) * 3.0, 0.01, 1.0)
	for i in 3:
		if _once(r, "bite%d" % i, 1.2 + i * 0.18):
			app.sfx.play("crunch", -2.0, 1.2)
			_word(Vector3(0.3 - i * 0.3, 1.3 + i * 0.2, 0.5), "NOM!", 50.0)
			for j in 4:
				_drop(r, "f%d" % (i * 4 + j))
			app.fx.burst(Vector3(0.2, 1.2, 0.4), Color("ffb9dc"), 6, 1.4, 0.07, 1.5, 0.9)
	if _once(r, "out", 1.75):
		for i in 14:
			_drop(r, "f%d" % i)
		g.let_go(Vector3(0, 1.25, 0), Vector3(-0.4, 1.4, -2.6))
		g.set_face("dizzy", 1.5)
		g.tint(Color(1.0, 0.6, 0.85, 0.4), 3.0)
		app.sfx.play("pop", 2.0)
		app.fx.burst(Vector3(0, 1.2, 0.3), Color("ffb9dc"), 24, 2.4, 0.09, 1.0, 1.2)
		_land(r, 0.85, "TOO SWEET!")

# ---------- 21 clinic ----------
func _mummy_wrap(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 0.8)
		g.tuck()
		for i in 11:
			var k := Kit.new()
			var head := i > 6
			var rad := 0.36 if head else 0.29
			k.torus(rad - 0.05, rad + 0.05, Vector3.ZERO, WHITE if i % 2 else Color("efe6d6"), Vector3(sin(i * 1.7) * 9, 0, cos(i * 2.1) * 9), Vector3(1, 1.7, 1))
			_kit(r, "w%d" % i, k, Vector3(0, 0.2 + i * 0.2, 0), 0.01)
	if t < 1.1:
		_body(Vector3(0, 1.2, 0), Vector3(0, t * 12.0, 0))
		for i in 11:
			if t > i * 0.09:
				r.nodes["w%d" % i].scale = Vector3.ONE
				if _once(r, "s%d" % i, i * 0.09):
					app.sfx.play("whoosh", -8.0, 0.9 + i * 0.05)
	elif t < 1.9:
		# stiff as a board, tipping over
		var wob := sin((t - 1.1) * 14.0) * 0.07
		_tip(r, wob, 0.0)
	elif t < 2.22:
		_tip(r, 0.0, minf(1.0, (t - 1.9) / 0.32) * (t - 1.9) / 0.32 * 1.45)
	if _once(r, "moan", 1.15):
		app.ui.say("guy", "Mmmph! MMMPH!", 0.9)
	if _once(r, "push", 1.75):
		app.girl.act("slap", app.camera, _head())
		app.sfx.play("slap", -4.0)
	if _once(r, "timber", 2.22):
		for i in 11:
			_drop(r, "w%d" % i)
		app.fx.burst(Vector3(0, 0.4, 0.6), WHITE, 20, 2.6, 0.07, 3.0, 1.0)
		g.let_go(Vector3(0, 0.75, 0.1), Vector3(0, 2.2, -0.6))
		app.sfx.play("thud", 3.0)
		_land(r, 0.9, "TIMBER!", Vector3(0, 0.5, 0.6))

# mummy and his bandages lean together around his feet
func _tip(r: Dictionary, side: float, back: float) -> void:
	var b := Basis.from_euler(Vector3(-back, 0, side))
	_body(b * Vector3(0, 1.2, 0), Vector3(-back, 0, side))
	for i in 11:
		if r.nodes.has("w%d" % i):
			r.nodes["w%d" % i].transform = Transform3D(b, b * Vector3(0, 0.2 + i * 0.2, 0))

func _reflex_test(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("fake_sorry", 0.4)
		_prop(r, "ham", "toy_hammer", Vector3(0.5, 0.7, 1.2), 1.5).rotation = Vector3(0, PI / 2, 0)
	var h: Node3D = r.nodes.ham
	var knee: Vector3 = g.REST[g.KN_R] + Vector3(0.05, -0.05, 0.25)
	for i in 3:
		var at := 0.3 + i * 0.4
		if t > at - 0.18 and t < at + 0.18:
			var k := absf(t - at) / 0.18
			h.position = knee + Vector3(0.1, k * 0.25, 0.1 + k * 0.5)
			h.rotation.x = 0.3 - k * 0.9
		if _once(r, "tap%d" % i, at):
			app.sfx.play("wood", 0.0, 1.0 + i * 0.15)
			g.do_act("hop", 0.32)
			g.set_face("shocked", 0.4)
			_word(knee, ["TAP", "TAP TAP", "TAP!"][i], 45.0)
			app.fx.burst(knee, Color("fff6a8"), 4, 1.6, 0.03)
	if _once(r, "boing", 1.24):
		app.sfx.play("boing", 3.0, 0.9)
	if t > 1.24 and t < 1.85:
		var k := (t - 1.24) / 0.61
		_body(Vector3(0, 1.2 + sin(k * PI) * 0.95, -0.15), Vector3(-k * TAU * 2.0, 0, 0))
	if _once(r, "out", 1.85):
		g.let_go(Vector3(0, 1.25, -0.1), Vector3(0, 0.8, 1.0))
		g.set_face("dizzy", 1.5)
		_land(r, 0.9, "REFLEXES: FINE!")
	if t > 1.3:
		h.position += Vector3(2, 1, 2) * _dt

# ---------- 22 camp ----------
func _zip_up(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 0.8)
		g.tuck()
		var k := Kit.new()
		k.capsule(0.36, 1.5, Vector3.ZERO, Color("2f9e6a"))
		for i in 5:
			k.torus(0.33, 0.385, Vector3(0, -0.52 + i * 0.26, 0), Color("ff8a3d"))
		k.box(Vector3(0.05, 1.2, 0.03), Vector3(0, 0, 0.36), Color("ffd23f"))
		_kit(r, "bag", k, Vector3(0, -1.0, 0))
		app.sfx.play("stretch")
	var bag: Node3D = r.nodes.bag
	if t < 0.4:
		bag.position.y = lerpf(-1.0, 0.75, t / 0.4)
	elif t < 1.7:
		var hop := absf(sin((t - 0.4) * PI / 0.43))
		var x := sin((t - 0.4) * 2.4) * 0.35
		g.tuck()
		_body(Vector3(x, 1.2 + hop * 0.28, 0), Vector3(0, 0, -cos((t - 0.4) * 2.4) * 0.15), Vector3(1, 0.9 + hop * 0.14, 1))
		bag.position = Vector3(x, 0.72 + hop * 0.28, 0)
		bag.rotation.z = -cos((t - 0.4) * 2.4) * 0.15
		bag.scale = Vector3(1, 0.9 + hop * 0.14, 1)
	elif t < 2.5:
		var k := (t - 1.7) / 0.8
		var at := Vector3(lerpf(0.35, -0.55, k), 0.42, 0.1)
		_body(at + Vector3(0, 0, 0), Vector3(k * TAU * 2.0, 0, PI / 2))
		bag.transform = Transform3D(Basis.from_euler(Vector3(k * TAU * 2.0, 0, PI / 2)), at + Vector3(0.45, 0, 0))
	if _once(r, "zip", 0.35):
		app.sfx.play("snap", 0.0, 1.2)
		_word(Vector3(0.3, 1.3, 0.4), "ZZZIP!")
		g.set_face("scared", 1.4)
	for i in 3:
		if _once(r, "h%d" % i, 0.83 + i * 0.43):
			app.sfx.play("bounce", -3.0, 0.9 + i * 0.1)
	if _once(r, "roll", 1.7):
		app.girl.act("swipe", app.camera, Vector3(0, 0.9, 0.4), Vector2(-1, 0))
		app.sfx.play("thud")
		app.sfx.play("spin", -2.0)
	if _once(r, "out", 2.5):
		_drop(r, "bag")
		r.nodes.bag = _add(r, "none", Node3D.new())
		g.let_go(Vector3(-0.5, 0.8, 0.1), Vector3(0.6, 2.6, 0))
		g.set_face("dizzy", 1.5)
		app.fx.burst(Vector3(-0.5, 0.5, 0.3), Color("2f9e6a"), 14, 2.4, 0.07)
		_land(r, 0.9, "HUMAN BURRITO!", Vector3(-0.4, 0.7, 0.3))

func _bug_zap(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("scared", 1.6)
		var k := Kit.new()
		k.ball(0.035, Vector3.ZERO, Color("33202a"), Vector3(1, 1, 1.6))
		k.ball(0.022, Vector3(0, 0, 0.055), Color("e5383b"))
		for s in [-1.0, 1.0]:
			k.ball(0.045, Vector3(0.05 * s, 0.035, 0), Color("dff1ff"), Vector3(1.4, 0.2, 0.8), Vector3(0, 0, 25 * s))
		_kit(r, "bug", k, Vector3(0.7, 1.8, 0.6), 1.5)
		_prop(r, "bat", "mosquito_racket", Vector3(1, 1.2, 1.4), 1.7)
	var spots := [_head() + Vector3(0.3, 0.0, 0.2), g.center() + Vector3(-0.1, -0.05, 0.3), _head() + Vector3(0, -0.06, 0.42)]
	var bat: Node3D = r.nodes.bat
	for i in 3:
		var at := 0.42 + i * 0.5
		if t > at - 0.42 and t <= at and r.nodes.has("bug"):
			var k := 1.0 - (at - t) / 0.42
			r.nodes.bug.position = r.nodes.bug.position.lerp(spots[i] + Vector3(sin(t * 40.0), cos(t * 33.0), 0) * 0.12 * (1.0 - k), minf(1.0, _dt * 12.0))
		if t > at - 0.16 and t < at + 0.16:
			var k := absf(t - at) / 0.16
			bat.position = spots[i] + Vector3(k * 0.5, -0.2, 0.08 + k * 0.6)
			bat.rotation = Vector3(-0.2, 0, -0.3 + k * 0.7)
		if _once(r, "zap%d" % i, at):
			app.sfx.play("snap", 3.0, 0.8 + i * 0.12)
			app.ui.flash(Color("fff6a8"), 0.35)
			app.fx.burst(spots[i], Color("fff27a"), 10, 2.6, 0.03, 0.0, 0.4)
			g.ruin_hair(0.35)
			g.shake = 0.6
			if i < 2:
				_bump(spots[i], Vector3(-1.5 if i == 0 else 0.5, 0.3, -2.5), "shocked")
				_word(spots[i], "MISSED!", 50.0)
			else:
				_drop(r, "bug")
				g.tint(Color(1.0, 0.95, 0.4, 0.55), 0.5)
				g.set_face("shocked", 0.8)
				g.knock(spots[i], Vector3(0.4, 1.6, -4.2))
				_land(r, 0.9, "BZZZT! GOT IT!", spots[i])
	if t > 1.6:
		bat.position += Vector3(2, 0.5, 2) * _dt

# ---------- 23 library ----------
func _book_sandwich(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 1.0)
		for s in [-1.0, 1.0]:
			var b := _prop(r, "b%d" % int(s), "thick_book" if s < 0 else "law_book", Vector3(2.4 * s, 1.15, 0), 5.0)
			b.rotation.y = PI / 2 * s
		app.sfx.play("bigwhoosh")
	var x := 2.4
	if t < 0.5:
		x = lerpf(2.4, 0.95, t / 0.5)
	elif t < 0.62:
		x = lerpf(0.95, 0.42, (t - 0.5) / 0.12)
	elif t < 1.15:
		x = 0.42
	else:
		x = 0.42 + (t - 1.15) * 3.6
	for s in [-1, 1]:
		r.nodes["b%d" % s].position.x = x * s
	if t > 0.58 and t < 1.2:
		_body(Vector3(0, 1.25, 0), Vector3.ZERO, Vector3(0.18, 1.12, 1.15))
	elif t >= 1.2 and t < 1.75:
		# paper thin, floating down
		var k := (t - 1.2) / 0.55
		_body(Vector3(sin(k * 9.0) * 0.25, 1.35 - k * 0.3, 0), Vector3(0, PI / 2 + sin(k * 7.0) * 0.5, sin(k * 9.0) * 0.3), Vector3(0.18, 1.1, 1.1))
	if _once(r, "clap", 0.6):
		_thump(Vector3(0, 1.3, 0.5), Color("e8d9b8"), "thud", 0.7)
		app.sfx.play("crunch", -4.0, 0.8)
		g.set_face("squashed", 1.4)
		_land(r, 0.9, "PAGE 1!", Vector3(0, 1.5, 0.5))
	if _once(r, "pop", 1.75):
		app.sfx.play("pop", 2.0)
		app.sfx.play("boing", 0.0, 1.2)
		g.let_go(Vector3(0, 1.15, 0), Vector3(0.2, 1.8, 0.2))

func _shush(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("proud", 0.4)
		_prop(r, "sign", "hush_sign", Vector3(-0.3, 0.7, 1.75), 1.35)
		app.ui.say("girl", str(app.game.data.get("shout", "SHHHHHHHHH!")), 1.4)
	r.nodes.sign.position = Vector3(-0.3 + sin(t * 60.0) * 0.008, lerpf(0.3, 0.95, smoothstep(0.0, 0.2, t)), 1.75)
	for i in 4:
		var at := 0.25 + i * 0.2
		if _once(r, "s%d" % i, at):
			app.sfx.play("steam", 0.0, 1.3 - i * 0.06)
			app.fx.trauma = 0.35
		if t > at and t < at + 0.35:
			_ring(r, "ring%d" % i, Vector3(-0.2, 1.4, 1.4).lerp(_head(), (t - at) / 0.35), Color("dff0ff"), 0.25 + (t - at) * 4.0)
		elif t > at + 0.35:
			_drop(r, "ring%d" % i)
	if t > 0.4 and t < 1.85:
		var k := smoothstep(0.4, 1.1, t)
		var s := lerpf(1.0, 0.28, k)
		g.set_face("scared", 0.4)
		_body(Vector3(0, 1.2 * s + absf(sin(t * 16.0)) * 0.1 * k, 0.1 * k), Vector3(0, sin(t * 6.0) * 0.6 * k, 0), Vector3.ONE * s)
	if _once(r, "squeak", 1.2):
		app.ui.say("guy", "(sorry)", 0.7)
		app.sfx.play("talk", 0.0, 1.35)
	if _once(r, "poke", 1.7):
		app.girl.act("slap", app.camera, Vector3(0, 0.5, 0.3))
	if _once(r, "pop", 1.85):
		app.sfx.play("boing", 3.0, 0.8)
		app.fx.burst(Vector3(0, 0.6, 0.3), Color("dff0ff"), 14, 2.6, 0.05)
		g.let_go(Vector3(0, 1.1, 0), Vector3(0.2, 5.4, 0.2))
		g.set_face("shocked", 1.0)
		_land(r, 0.85, "INSIDE VOICE!", Vector3(0, 0.9, 0.3))

# ---------- 24 flat-pack ----------
func _paint_him(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	var colors := [Color("ff5fa0"), Color("3fa9ff"), Color("55c85a"), Color("ffc93c")]
	if _once(r, "in", 0.0):
		_start("shocked", 1.4)
		g.do_act("scared", 1.3)
		r.flags.c = colors[randi() % 4]
		_prop(r, "roller", "paint_roller", Vector3(0, 2.4, 0.6), 2.2)
	var k := clampf((t - 0.15) / 1.0, 0.0, 1.0)
	var n: Node3D = r.nodes.roller
	n.position = Vector3(sin(k * 26.0) * 0.16, lerpf(2.1, 0.25, k), 0.5)
	n.rotation.z = sin(k * 26.0) * 0.2
	if t > 1.25:
		n.position += Vector3(2, 0, 2) * (t - 1.25)
	if k > 0.0 and k < 1.0:
		g.set_stain(Color(r.flags.c, 0.6 * k))
		if fmod(t, 0.14) < _dt:
			app.sfx.play("squirt", -4.0, 0.9 + k * 0.3)
			app.fx.burst(n.position, r.flags.c, 4, 1.6, 0.04)
	if _once(r, "hit", 1.25):
		app.girl.act("punch", app.camera, g.center())
		app.sfx.play("splat", 3.0)
		app.fx.burst(g.center() + Vector3(0, 0, 0.2), r.flags.c, 18, 2.8, 0.06)
		g.knock(g.center(), Vector3(0.2, 1.4, -4.2))
		_land(r, 0.85, "TWO COATS!")

func _screw_in(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 0.5)
		g.tuck()
		_prop(r, "sp", "spanner", Vector3(0.25, 3.2, 0), 2.4).rotation = Vector3(PI / 2, 0, PI / 2)
		var k := Kit.new()
		k.torus(0.32, 0.46, Vector3.ZERO, Color("6a7080"))
		_kit(r, "ring", k, Vector3(0, 0.03, 0), 0.01)
	var sp: Node3D = r.nodes.sp
	r.nodes.ring.scale = Vector3.ONE * clampf(t * 4.0, 0.01, 1.0)
	if t < 0.3:
		sp.position.y = lerpf(3.2, 2.45, t / 0.3)
	elif t < 1.5:
		var k := (t - 0.3) / 1.2
		var spin := k * TAU * 4.0
		_body(Vector3(0, 1.2 - k * 1.25, 0), Vector3(0, spin, 0))
		sp.position = Vector3(cos(spin) * 0.3, 2.45 - k * 1.25, -sin(spin) * 0.3)
		sp.rotation = Vector3(PI / 2, 0, PI / 2 + spin)
		g.set_face("dizzy", 0.4)
		if fmod(t, 0.15) < _dt:
			app.sfx.play("wood", -4.0, 0.9 + k * 0.3)
			app.fx.burst(Vector3(0, 0.1, 0.4), Color("e0bd95"), 4, 1.6, 0.04)
	elif t < 2.1:
		_body(Vector3(0, -0.05 + sin(t * 30.0) * 0.006, 0))
		sp.position += Vector3(2.5, 1.0, 1.0) * _dt
		g.set_face("fake_sorry", 0.3)
	if _once(r, "bonk", 1.8):
		app.girl.act("slap", app.camera, Vector3(0, 1.0, 0.2))
		app.sfx.play("slap")
		g.set_face("squashed", 0.4)
	if _once(r, "up", 2.1):
		g.let_go(Vector3(0, 1.0, 0), Vector3(0.3, 7.0, 0.3))
		app.sfx.play("boing", 3.0, 0.8)
		app.fx.burst(Vector3(0, 0.2, 0.4), Color("e0bd95"), 14, 3.0, 0.06)
		_land(r, 0.95, "LEFTOVER PART!", Vector3(0, 0.9, 0.3))

# ---------- 25 gaming ----------
func _combo_ko(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("scared", 0.3)
		app.ui.banner("FIGHT!", Color("ffd23f"), 0.3)
	for i in 8:
		if _once(r, "h%d" % i, 0.2 + i * 0.13):
			var s := -1.0 if i % 2 else 1.0
			var at: Vector3 = [_head(), g.center(), _head(), g.pos[g.PELVIS]][i % 4] + Vector3(0.12 * s, 0, 0.25)
			app.girl.act("punch" if i % 2 else "slap", app.camera, at)
			app.sfx.play("punch" if i % 2 else "slap", -1.0, 0.9 + i * 0.05)
			g.impulse(at, Vector3(-s * 2.6, 0.2, -1.4), 0.5)
			g.set_face("squashed" if i % 2 else "pain_funny", 0.2)
			app.fx.trauma = minf(1.0, app.fx.trauma + 0.18)
			app.fx.burst(at, Color("fff6a8"), 3, 2.0, 0.03)
			_word(at + Vector3(0.3 * s, 0.1, 0), "x%d" % (i + 1), 40.0 + i * 4.0)
	if _once(r, "wind", 1.3):
		app.sfx.play("rise", 0.0, 1.2)
	if t > 1.25 and t < 1.6:
		app.girl.charge((t - 1.25) / 0.35)
		g.do_act("stagger", 0.3)
		g.set_face("dizzy", 0.3)
	if _once(r, "ko", 1.6):
		app.girl.charge(0.0)
		app.girl.act("punch", app.camera, _head() + Vector3(0, -0.2, 0.2))
		g.knock(_head(), Vector3(0.3, 7.5, -1.8))
		g.set_face("shocked", 1.0)
		app.ui.banner("K.O.!", Color("ff4f79"), 0.8)
		app.sfx.play("gong", 2.0)
		_land(r, 1.0, "9 HIT COMBO!", _head())

func _lag_him(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("proud", 2.0)
		var k := Kit.new()
		for i in 8:
			var a := i * TAU / 8.0
			k.ball(0.045, Vector3(cos(a), sin(a), 0) * 0.2, WHITE.darkened(i * 0.09))
		_add(r, "load", k.commit(false, true), Vector3(0.52, 2.3, 0.2))
		app.sfx.play("rewind", -4.0, 0.8)
	r.nodes.load.rotation.z = -floorf(t * 10.0) * TAU / 8.0
	r.nodes.load.visible = t < 1.75
	if t < 1.75:
		# he only updates a few times a second
		var f := int(t * 5.0)
		_body(Vector3([0.0, 0.35, -0.3, 0.1, -0.4, 0.3, 0.0, -0.2, 0.15][f % 9], 1.2 + (0.25 if f % 4 == 3 else 0.0), 0), Vector3(0, 0, (f % 3 - 1) * 0.25))
	for i in 5:
		if _once(r, "h%d" % i, 0.35 + i * 0.25):
			app.girl.act("slap" if i % 2 else "punch", app.camera, _head())
			app.sfx.play("whoosh", -4.0)
			_word(_head() + Vector3(0.35 - i * 0.15, 0.2, 0.3), "...", 40.0)
	if _once(r, "ping", 1.2):
		app.ui.say("guy", "Ha! Missed me! Mi-mi-mi-", 0.8)
	if _once(r, "sync", 1.75):
		g.let_go(Vector3(0, 1.2, 0), Vector3.ZERO)
		g.set_face("shocked", 1.0)
		app.sfx.play("ding")
	for i in 3:
		if _once(r, "late%d" % i, 1.78 + i * 0.06):
			app.sfx.play(["slap", "punch", "thwack"][i], 3.0)
			app.fx.trauma = 1.0
			g.push_all(Vector3([1.5, -1.0, 0.2][i], [1.0, 1.0, 3.5][i], -2.0))
			app.fx.burst(g.center(), Color("fff6a8"), 6, 3.0, 0.04)
	if _once(r, "land", 1.92):
		_land(r, 1.0, "999 PING!")

# ---------- 26 dog park ----------
func _puppy_pile(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 1.0)
	const SPOTS := [Vector3(-0.32, 0.0, 0.42), Vector3(0.34, 0.0, 0.4), Vector3(0.0, 0.32, 0.3), Vector3(-0.3, 0.62, 0.1), Vector3(0.3, 0.6, 0.1), Vector3(0.0, 0.95, 0.1)]
	for i in 6:
		var at := i * 0.17
		var key := "p%d" % i
		if t >= at and not r.flags.has(key):
			r.flags[key] = true
			_prop(r, key, "puppy", Vector3(0, 4, 0), 0.85)
			app.sfx.play("whoosh", -6.0, 1.3)
		if r.nodes.has(key):
			var k := minf(1.0, (t - at) / 0.26)
			var n: Node3D = r.nodes[key]
			n.position = _arc(Vector3(SPOTS[i].x * 5.0, 2.6, 1.0), SPOTS[i], k, 0.4) + Vector3(0, absf(sin(t * 15.0 + i)) * 0.05, 0)
			n.rotation = Vector3(0, sin(t * 12.0 + i) * 0.25 - SPOTS[i].x, sin(t * 17.0 + i) * 0.08)
			if k >= 1.0 and _once(r, "sit%d" % i, 0.0):
				app.sfx.play("bounce", -2.0, 1.1 + i * 0.04)
				app.fx.trauma = minf(1.0, app.fx.trauma + 0.2)
				_word(n.position + Vector3(0, 0.5, 0.2), ["WOOF", "ARF", "LICK", "YIP", "SNIFF", "BOOF"][i], 42.0)
	if t < 2.2:
		var down := smoothstep(0.2, 1.0, t)
		_body(Vector3(sin(t * 22.0) * 0.02, lerpf(1.2, 0.75, down), -0.1), Vector3(-0.2 * down, 0, 0), Vector3(1.0 + 0.1 * down, 1.0 - 0.3 * down, 1.0))
		if t > 0.8:
			g.set_face("pain_funny" if fmod(t, 0.5) < 0.25 else "squashed", 0.3)
	if _once(r, "ha", 1.2):
		app.ui.say("guy", "It tickles! IT TICKLES!", 1.0)
	if _once(r, "out", 2.2):
		g.let_go(Vector3(0, 1.0, 0), Vector3(0.3, 5.5, -0.5))
		g.tint(Color(0.6, 0.85, 1.0, 0.35), 3.0)
		app.sfx.play("pop", 2.0)
		app.fx.burst(Vector3(0, 0.8, 0.4), Color("bfe8ff"), 16, 2.4, 0.04)
		_land(r, 0.9, "GOOD DOGS!", Vector3(0, 1.0, 0.3))
	if t > 2.2:
		for i in 6:
			r.nodes["p%d" % i].position += Vector3(signf(SPOTS[i].x + 0.01) * 3.0, 0, 1.0) * _dt

func _fetch_him(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("proud", 0.5)
		_prop(r, "ball", "tennis_ball", Vector3(0.4, 1.4, 2.4), 1.1)
		_prop(r, "dog", "puppy", Vector3(-2.6, 0, 0.9), 1.5)
		app.girl.act("throw", app.camera, Vector3(0.3, 1.5, 1.8))
		app.sfx.play("whoosh")
	var b: Node3D = r.nodes.ball
	var d: Node3D = r.nodes.dog
	if t < 0.3:
		b.position = Vector3(0.4, 1.4, 2.4).lerp(_head() + Vector3(0, 0, 0.4), t / 0.3)
	elif t < 0.8:
		b.position = _arc(_head() + Vector3(0, 0, 0.4), Vector3(0.15, 0.12, -0.2), (t - 0.3) / 0.5, 0.7)
	if _once(r, "bonk", 0.3):
		app.sfx.play("bounce", 2.0)
		_bump(_head(), Vector3(0, 0, -3.0), "squashed")
		_word(_head(), "BOP!")
		app.ui.say("girl", "FETCH!", 0.8)
	if t > 0.5:
		var k := (t - 0.5) / 0.6
		d.position = Vector3(lerpf(-2.6, 0.1, k) if k < 1.0 else 0.1 + (t - 1.1) * 3.4, absf(sin(t * 18.0)) * 0.16, 0.4 - minf(k, 1.0) * 0.3)
		d.rotation = Vector3(sin(t * 18.0) * 0.15, PI / 2, 0)
		if fmod(t, 0.17) < _dt:
			app.sfx.play("tap", -2.0, 0.9)
	if _once(r, "ram", 1.02):
		app.sfx.play("thwack", 2.0)
		app.sfx.play("boing")
		g.knock(Vector3(0, 0.4, 0), Vector3(3.4, 5.0, 0.4))
		g.set_face("shocked", 1.2)
		app.fx.burst(Vector3(0, 0.5, 0.4), Color("ead7ac"), 14, 2.6, 0.05)
		_drop(r, "ball")
		r.nodes.ball = _add(r, "none", Node3D.new())
		_land(r, 0.95, "GOOD GIRL!", Vector3(0, 0.8, 0.3))

# ---------- 27 snow ----------
func _snowman_him(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("shocked", 0.8)
		g.tuck()
		var white := Color("dce8f5")
		for i in 2:
			var k := Kit.new()
			k.ball([0.62, 0.47][i], Vector3.ZERO, white, Vector3(1, 0.88, 1))
			if i == 1:
				for y in [-0.12, 0.08, 0.26]:
					k.ball(0.035, Vector3(0, y, 0.47 - absf(y) * 0.22), Color("33202a"))
				for s in [-1.0, 1.0]:
					k.capsule(0.025, 0.6, Vector3(0.6 * s, 0.12, 0), Color("6b4630"), Vector3(0, 0, -55 * s))
			_kit(r, "s%d" % i, k, Vector3(0, -2, 0))
		app.sfx.play("whoosh")
	for i in 2:
		var at := 0.1 + i * 0.3
		if t > at and r.nodes.has("s%d" % i):
			var k := minf(1.0, (t - at) / 0.22)
			r.nodes["s%d" % i].position = Vector3(lerpf(2.0 * (1 if i else -1), 0, k), [0.42, 1.12][i], 0)
			if k >= 1.0 and _once(r, "p%d" % i, 0.0):
				_thump(Vector3(0, 0.6 + i * 0.6, 0.5), WHITE, "poof", 0.3)
	if t > 0.1 and t < 2.0:
		_body(Vector3(0, 1.2, 0), Vector3(0, 0, sin(t * 5.0) * 0.05 if t > 0.8 else 0.0))
	if _once(r, "nose", 0.75):
		app.girl.act("slap", app.camera, _head())
		app.sfx.play("pop")
		var k := Kit.new()
		k.cyl(0.0, 0.075, 0.42, Vector3(0, 0, 0.2), Color("ff8a1f"), Vector3(90, 0, 0))
		g.wear("carrot", k.commit(true), "head", Transform3D(Basis.IDENTITY, g.face_point(0, 0.27)))
	if _once(r, "hat", 1.0):
		app.sfx.play("plastic")
		var k := Kit.new()
		k.cyl(0.36, 0.36, 0.03, Vector3.ZERO, Color("33202a"))
		k.cyl(0.23, 0.24, 0.3, Vector3(0, 0.16, 0), Color("33202a"))
		k.cyl(0.245, 0.245, 0.07, Vector3(0, 0.06, 0), Color("e5383b"))
		g.wear("hat", k.commit(true), "head", Transform3D(Basis.from_euler(Vector3(-0.1, 0, -0.14)), Vector3(-0.04, 0.68, 0.0)))
		app.ui.say("guy", "C-c-c-cute. Let me out.", 0.9)
	if _once(r, "wind", 1.85):
		app.girl.act("swipe", app.camera, Vector3(0, 1.2, 0.5), Vector2(1, 0))
		app.sfx.play("whoosh", 2.0)
	if _once(r, "out", 2.0):
		_drop(r, "s0")
		_drop(r, "s1")
		g.let_go(Vector3(0, 1.2, 0), Vector3(2.4, 2.8, -0.6))
		g.tint(Color(0.6, 0.85, 1.0, 0.45), 3.0)
		app.sfx.play("burst", 2.0)
		app.fx.burst(Vector3(0, 0.9, 0.3), WHITE, 32, 3.4, 0.1)
		_land(r, 0.95, "FROSTY RECEPTION!")

func _avalanche(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("proud", 0.7)
		for i in 9:
			var k := Kit.new()
			k.ball(0.42, Vector3.ZERO, Color("dce8f5") if i % 2 else Color("cbdcee"), Vector3(1.1, 0.75, 1))
			_kit(r, "b%d" % i, k, Vector3(0, 5, 0))
		app.sfx.play("rise", 0.0, 0.75)
		app.ui.say("girl", str(app.game.data.get("shout", "ACHOO!")), 0.8)
	if t < 0.55:
		app.fx.trauma = maxf(app.fx.trauma, 0.35)
	const HEAP := [Vector3(-0.55, 0.2, 0.2), Vector3(0.55, 0.2, 0.2), Vector3(0, 0.22, 0.5), Vector3(-0.3, 0.5, 0.2), Vector3(0.32, 0.5, 0.2), Vector3(0, 0.6, 0.36), Vector3(-0.25, 0.85, 0.05), Vector3(0.26, 0.85, 0.05), Vector3(0, 1.05, 0.1)]
	for i in 9:
		var at := 0.5 + i * 0.06
		if t > at and t < 2.25:
			var k := minf(1.0, (t - at) / 0.22)
			r.nodes["b%d" % i].position = Vector3(HEAP[i].x * 1.5, 4.6, 0).lerp(HEAP[i], k * k)
			if k >= 1.0 and _once(r, "t%d" % i, 0.0):
				app.sfx.play("poof", -2.0, 0.8 + i * 0.04)
				app.fx.trauma = minf(1.0, app.fx.trauma + 0.2)
	if t > 0.65 and t < 2.25:
		var k := smoothstep(0.65, 1.0, t)
		_body(Vector3(sin(t * 60.0) * 0.012 * k, lerpf(1.2, 0.25, k), -0.05))
		g.set_face("scared", 0.3)
		g.tint(Color(0.5, 0.8, 1.0, 0.5), 0.4)
	if _once(r, "say", 1.25):
		app.ui.say("guy", "It's r-r-refreshing.", 0.9)
	if _once(r, "out", 2.25):
		g.let_go(Vector3(0, 1.0, 0), Vector3(-0.5, 5.6, 0.3))
		g.tint(Color(0.5, 0.8, 1.0, 0.5), 2.5)
		app.sfx.play("burst", 2.0)
		app.fx.burst(Vector3(0, 0.7, 0.3), WHITE, 30, 3.2, 0.1)
		_land(r, 0.95, "SNOW PROBLEM!", Vector3(0, 0.9, 0.4))
		for i in 9:
			_drop(r, "b%d" % i)

# ---------- 28 gallery ----------
func _frame_him(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("proud", 0.5)
		var k := Kit.new()
		var gold := Color("ffc93c")
		for s in [-1.0, 1.0]:
			k.box(Vector3(1.5, 0.14, 0.12), Vector3(0, 1.22 * s, 0), gold)
			k.box(Vector3(0.14, 2.56, 0.12), Vector3(0.7 * s, 0, 0), gold)
			for y in [-1.22, 1.22]:
				k.ball(0.12, Vector3(0.7 * s, y, 0.03), Color("e09a10"))
		k.box(Vector3(1.32, 2.36, 0.02), Vector3(0, 0, -0.06), Color("9fd8ff"))
		k.box(Vector3(1.32, 0.7, 0.022), Vector3(0, -0.83, -0.058), Color("7cc96a"))
		_kit(r, "frame", k, Vector3(0, 4.4, 0.0))
		app.sfx.play("whoosh")
	var f: Node3D = r.nodes.frame
	var mid := Vector3(0, 1.45, 0)
	if t < 0.35:
		f.position = Vector3(0, 4.4, 0).lerp(mid, (t / 0.35) * (t / 0.35))
	elif t < 2.1:
		var k := smoothstep(0.7, 1.1, t)
		var at := mid.lerp(Vector3(0, 1.75, -1.1), k)
		var swing := sin((t - 0.35) * 9.0) * 0.16 * maxf(0.0, 1.3 - (t - 0.35) * 0.7)
		f.position = at
		f.rotation.z = swing
		_body(at + Basis(Vector3(0, 0, 1), swing) * Vector3(0, -0.18, 0.06), Vector3(0, 0, swing), Vector3(0.82, 0.82, 0.12))
	if _once(r, "slam", 0.35):
		_thump(Vector3(0, 1.4, 0.4), Color("ffc93c"), "crash", 0.5)
		g.set_face("shocked", 2.0)
		_word(_head(), "FRAMED!", 60.0)
	if _once(r, "say", 1.1):
		app.ui.say("girl", "Hmm. Still ugly.", 1.0)
	if _once(r, "fall", 2.1):
		g.let_go(Vector3(0, 1.5, -0.7), Vector3(0.2, 0.6, 2.6))
		app.sfx.play("glass", 2.0)
		_drop(r, "frame")
		r.nodes.frame = _add(r, "none", Node3D.new())
		app.fx.burst(Vector3(0, 1.6, -0.6), Color("ffc93c"), 18, 2.6, 0.07)
		_land(r, 0.9, "MODERN ART!", Vector3(0, 1.4, 0.0))

func _action_paint(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	var cols := [Color("ff4f79"), Color("3f8cff"), Color("ffd23f"), Color("8d3bff"), Color("22b5a5"), Color("ff8a3d"), Color("55c85a")]
	if _once(r, "in", 0.0):
		_start("scared", 1.4)
	for i in 7:
		var at := 0.1 + i * 0.17
		var key := "g%d" % i
		var head := i % 2 == 0
		var local: Vector3 = [g.face_point(-0.18, 0.4), Vector3(0.1, 0.0, 0.21), g.face_point(0.2, 0.28), Vector3(-0.1, -0.1, 0.2), g.face_point(-0.02, 0.12), Vector3(0.02, 0.1, 0.21), g.face_point(0.04, 0.46)][i]
		var aim: Vector3 = g._attach["head" if head else "chest"].global_transform * local
		if t >= at and not r.flags.has(key):
			r.flags[key] = true
			var k := Kit.new()
			k.ball(0.08, Vector3.ZERO, cols[i], Vector3(1, 1, 1.7))
			_kit(r, key, k)
			app.girl.act("swipe" if i % 3 == 0 else "throw", app.camera, Vector3(0.2, 1.3, 1.6), Vector2(1 if i % 2 else -1, 0))
		if r.nodes.has(key):
			var k := (t - at) / 0.17
			r.nodes[key].position = _arc(Vector3([-0.7, 0.7][i % 2], 0.9, 2.1), aim, minf(1.0, k), 0.3)
			if k >= 1.0:
				_drop(r, key)
				app.sfx.play("splat", 0.0, 0.9 + i * 0.06)
				var y := Kit.new()
				y.ball(0.1, Vector3.ZERO, cols[i], Vector3(1.1, 1, 0.2))
				for j in 4:
					var a := j * 1.7 + i
					y.ball(0.035, Vector3(cos(a), sin(a), 0) * 0.13, cols[i], Vector3(1, 1, 0.4))
				g.wear("paint%d" % i, y.commit(), "head" if head else "chest", Transform3D(Basis.IDENTITY, local + Vector3(0, 0, 0.012 + i * 0.002)))
				app.fx.burst(aim, cols[i], 7, 2.2, 0.04)
				if i < 6:
					_bump(aim, Vector3([1.8, -1.8][i % 2], 0.1, -2.0), "squashed" if i % 2 else "pain_funny")
				else:
					g.knock(aim, Vector3(0.2, 1.2, -4.2))
					_land(r, 0.9, "MASTERPIECE!", aim)

# ---------- 29 quiz ----------
func _trapdoor(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("proud", 0.5)
		_prop(r, "buzz", "buzzer", Vector3(0.35, 0.85, 1.75), 1.5)
		var k := Kit.new()
		k.box(Vector3(1.0, 0.012, 1.0), Vector3(0, 0.012, 0), Color("1a0f2e"))
		k.box(Vector3(1.1, 0.01, 1.1), Vector3(0, 0.008, 0), Color("ffc93c"))
		_kit(r, "hole", k, Vector3.ZERO, 0.01)
	var b: Node3D = r.nodes.buzz
	if _once(r, "press", 0.3):
		app.girl.act("slap", app.camera, b.position)
		app.sfx.play("horn", 2.0, 0.75)
		app.ui.flash(RED, 0.5)
		app.ui.banner("WRONG!", RED, 0.6)
		b.scale.y = 1.0
	if t > 0.45:
		r.nodes.hole.scale = Vector3.ONE * clampf((t - 0.45) * 8.0, 0.01, 1.0) if t < 2.4 else Vector3.ONE * maxf(0.01, 1.0 - (t - 2.4) * 6.0)
	if t > 0.5 and t < 0.95:
		# cartoon pause, then gravity remembers him
		g.set_face("fake_sorry" if t < 0.8 else "scared", 0.3)
		_body(Vector3(0, 1.2, 0), Vector3(0, 0, sin(t * 30.0) * 0.04))
	elif t >= 0.95 and t < 1.35:
		_body(Vector3(0, 1.2 - pow((t - 0.95) / 0.4, 2.0) * 3.2, 0), Vector3.ZERO, Vector3(0.85, 1.15, 0.85))
	elif t >= 1.35 and t < 1.95:
		_body(Vector3(0, -4, 0))
	if _once(r, "drop", 0.95):
		app.sfx.play("spin", 0.0, 0.8)
	if _once(r, "down", 1.55):
		app.sfx.play("crash", -8.0, 0.8)
		app.fx.trauma = 0.4
		app.fx.burst(Vector3(0, 0.1, 0), Color("d8d0e8"), 10, 1.6, 0.07, -1.0, 0.8)
	if _once(r, "sky", 1.95):
		r.nodes.hole.scale = Vector3.ONE * 0.01
		g.let_go(Vector3(0.05, 2.9, 0), Vector3(0, -5.0, 0.1))
		g.set_face("shocked", 1.0)
		app.sfx.play("whoosh", 2.0)
		_land(r, 0.95, "WRONG ANSWER!", Vector3(0, 2.0, 0.2))
	if t > 0.6:
		b.position += Vector3(1.5, -1.0, 1.5) * _dt

func _gunge_him(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	var slime := Color("8fe03a")
	if _once(r, "in", 0.0):
		_start("proud", 0.6)
		var k := Kit.new()
		k.cyl(0.55, 0.42, 0.5, Vector3.ZERO, Color("8d6bff"))
		k.torus(0.5, 0.58, Vector3(0, 0.25, 0), Color("ffd23f"))
		_kit(r, "tank", k, Vector3(0, 3.6, 0))
		var c := CylinderMesh.new()
		c.top_radius = 0.2
		c.bottom_radius = 0.34
		c.height = 1.0
		c.radial_segments = 14
		_add(r, "flow", M.glass(c, Color(slime, 0.92)), Vector3(0, 3.0, 0.05), 1.0)
		app.sfx.play("pot", -2.0)
	var tank: Node3D = r.nodes.tank
	tank.position.y = lerpf(3.6, 2.95, smoothstep(0.0, 0.3, t)) + maxf(0.0, t - 1.9) * 4.0
	tank.rotation.z = smoothstep(0.35, 0.5, t) * 0.5 - smoothstep(1.7, 1.9, t) * 0.5
	var flow: Node3D = r.nodes.flow
	var h := clampf((t - 0.45) / 0.2, 0.0, 1.0)
	flow.visible = h > 0.0 and t < 1.75
	flow.scale = Vector3(1.0 + sin(t * 25.0) * 0.08, maxf(0.05, h * 0.75), 1.0)
	flow.position.y = 2.85 - h * 0.35
	if _once(r, "pour", 0.55):
		app.sfx.play("splash", 2.0, 0.8)
		app.sfx.play("bubble", 0.0, 0.8)
		g.do_act("clutch_head", 1.2)
		g.set_face("squashed", 1.2)
		app.ui.say("guy", "Is it... mint?", 0.9)
	if t > 0.55 and t < 1.7:
		var k := (t - 0.55) / 1.15
		g.set_stain(Color(slime, 0.72 * k))
		if fmod(t, 0.07) < _dt:
			app.fx.burst(_head() + Vector3(randf_range(-0.3, 0.3), 0.3, 0.2), slime, 2, 1.8, 0.06)
		if fmod(t, 0.3) < _dt:
			app.sfx.play("squirt", -4.0, 0.8)
		if _once(r, "blobs", 0.9):
			var b := Kit.new()
			for i in 12:
				var a := i * TAU / 12.0
				b.ball(0.11 + 0.03 * (i % 3), Vector3(cos(a) * 0.3, 0.55 - 0.07 * (i % 4), sin(a) * 0.27), slime, Vector3(1, 1.3 + 0.4 * (i % 2), 1))
			b.dome(0.34, Vector3(0, 0.6, 0), slime, Vector3(1, 0.6, 1))
			g.wear("slime", b.commit(true), "head", Transform3D.IDENTITY)
	if _once(r, "slip", 1.75):
		app.sfx.play("splat", 3.0, 0.8)
		app.sfx.play("whoosh")
		g.knock(Vector3(0, 0.2, 0), Vector3(0, 3.0, 0))
		g.impulse(Vector3(0, 0.1, 0), Vector3(0, 4.0, 6.0), 0.6)
		_land(r, 0.9, "GUNGED!", Vector3(0, 0.9, 0.3))

# ---------- 30 court ----------
func _gavel_bash(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_start("scared", 0.5)
		var hub := Node3D.new()
		var m := M.make("gavel")
		M.toon(m, 0.004)
		m.scale = Vector3.ONE * 3.6
		m.position.y = 0.6
		m.rotation.y = PI / 2
		hub.add_child(m)
		_add(r, "gav", hub, Vector3(0.95, 1.7, 0.5))
	var n: Node3D = r.nodes.gav
	var tall := [1.0, 0.72, 0.48, 0.28]
	for i in 3:
		var at := 0.4 + i * 0.4
		if t > at - 0.25 and t <= at:
			n.rotation.z = lerpf(-0.6, 1.35, pow(1.0 - (at - t) / 0.25, 2.0))
			n.position.y = 1.75 - i * 0.42
		elif t > at and t < at + 0.15:
			n.rotation.z = lerpf(1.35, -0.6, (t - at) / 0.15)
		if t > at and t < at + 0.4:
			var h: float = tall[i + 1] + sin((t - at) * 30.0) * 0.05 * maxf(0.0, 1.0 - (t - at) * 4.0)
			_body(Vector3(0, 1.2 * h, 0), Vector3.ZERO, Vector3(1.0 + (1.0 - h) * 0.35, h, 1.0 + (1.0 - h) * 0.2))
			g.set_face("squashed", 0.3)
		if _once(r, "h%d" % i, at):
			_thump(Vector3(0, 2.2 - i * 0.55, 0.3), Color("ffd23f"), "wood", 0.5)
			if i < 2:
				_word(Vector3(0.3, 2.0 - i * 0.5, 0.3), "ORDER!", 60.0)
			else:
				_land(r, 0.95, "COURT ADJOURNED!", Vector3(0, 0.8, 0.3))
	if t >= 1.6 and t < 1.72:
		_body(Vector3(0, 1.2 * 0.24, 0), Vector3.ZERO, Vector3(1.35, 0.24, 1.2))
	if _once(r, "spring", 1.72):
		app.sfx.play("boing", 3.0, 0.8)
		g.let_go(Vector3(0, 1.1, 0), Vector3(-0.3, 5.0, 0.2))
	if t > 1.5:
		n.position += Vector3(3, 1.5, 1) * _dt

func _evidence_drop(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	const SHOW := [["pizza_box", 1.1, "THE SLICE!"], ["giant_phone", 1.0, "THE \"K\"!"], ["onion_sack", 1.6, "THE ONIONS!"], ["passport", 1.8, "THE PASSPORT!"], ["camera", 1.7, "THE PHOTOS!"], ["dye_bucket", 1.6, "THE PINK DRESS!"]]
	if _once(r, "in", 0.0):
		_start("fake_sorry", 0.6)
		app.ui.say("girl", "Exhibits A to Z!", 1.0)
	for i in SHOW.size():
		var at := 0.35 + i * 0.32
		var key := "e%d" % i
		if t >= at and not r.flags.has(key):
			r.flags[key] = true
			_prop(r, key, SHOW[i][0], Vector3(0, 4, 0), SHOW[i][1])
		if not r.nodes.has(key):
			continue
		var k := (t - at) / 0.22
		var side := -1.0 if i % 2 else 1.0
		if k < 1.0:
			r.nodes[key].position = Vector3(side * 0.3, 4.0, 0.2).lerp(_head() + Vector3(side * 0.05, 0.4, 0), k * k)
			r.nodes[key].rotation += Vector3(3, 5, 4) * _dt
		else:
			if _once(r, "hit%d" % i, 0.0):
				app.sfx.play(["paper", "ring", "thud", "slap", "snap", "splash"][i], 0.0)
				app.sfx.play("punch", -4.0)
				_word(_head() + Vector3(side * 0.3, 0.2, 0.2), SHOW[i][2], 62.0)
				if i < 5:
					_bump(_head(), Vector3(-side * 2.0, -1.0, 0), "squashed" if i % 2 else "pain_funny")
					app.fx.trauma = minf(1.0, app.fx.trauma + 0.3)
				else:
					g.set_stain(Color(1.0, 0.25, 0.6, 0.5))
					g.knock(_head(), Vector3(0.4, 1.5, -3.8))
					app.fx.burst(_head(), Color("ff5fa0"), 18, 2.6, 0.05)
					_land(r, 1.0, "GUILTY x 30!", _head())
			var f := (k - 1.0) * 0.22
			r.nodes[key].position += Vector3(side * 1.8, 1.0 - f * 8.0, 0.8) * _dt
			r.nodes[key].rotation += Vector3(5, 0, 5 * side) * _dt
