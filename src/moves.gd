# The scene-only moves (two buttons per scene). Each is a short act on a clock.
extends Node3D

const M := preload("res://src/models.gd")
const Kit := preload("res://src/mesh_kit.gd")

const LIST := {
	"mat_roll": {"name": "ROLL HIM UP", "time": 2.3, "color": "b79cff"},
	"bowl_ring": {"name": "RING HIS HEAD", "time": 1.9, "color": "ffd23f"},
	"cake_face": {"name": "CAKE FACE", "time": 1.2, "color": "ff9ecb"},
	"balloon_lift": {"name": "FLOAT HIM", "time": 3.0, "color": "9fd0ff"},
	"dough_head": {"name": "DOUGH HEAD", "time": 2.4, "color": "f3e3c3"},
	"toast_fire": {"name": "TOAST ATTACK", "time": 2.0, "color": "ffb35c"},
	"bubble_trap": {"name": "BUBBLE HIM", "time": 2.8, "color": "9fe8b0"},
	"block_wall": {"name": "BLOCK HIM", "time": 2.0, "color": "ff8a7a"},
	"face_draw": {"name": "DRAW ON HIM", "time": 5.0, "color": "ff7aa8"},
	"dryer_blast": {"name": "BLOW DRY", "time": 2.4, "color": "9fd0ff"},
	"pause_air": {"name": "PAUSE HIM", "time": 3.4, "color": "ffd23f"},
	"rewind_hit": {"name": "REPLAY IT", "time": 2.2, "color": "9fd0ff"},
	"blanket_yank": {"name": "YANK BLANKET", "time": 2.3, "color": "ffb35c"},
	"mega_blast": {"name": "SCREAM AT HIM", "time": 1.9, "color": "ff8a7a"},
	"peg_clip": {"name": "PEG HIM", "time": 1.0, "color": "ffd23f"},
	"line_swing": {"name": "HANG HIM UP", "time": 3.4, "color": "9fd0ff"},
	"roti_slaps": {"name": "ROTI SLAPS", "time": 1.7, "color": "f0cf94"},
	"cooker_seat": {"name": "COOKER SEAT", "time": 3.0, "color": "c9d3e3"},
	"armour_rip": {"name": "RIP ARMOUR", "time": 1.5, "color": "c9d3e3"},
	"lightning_punch": {"name": "THUNDER PUNCH", "time": 1.9, "color": "ffd23f"},
	# chapters 2 and 3: the code is in more_moves.gd
	"noodle_slurp": {"name": "SLURP HIM UP", "time": 2.6, "color": "f6d063"},
	"soup_dunk": {"name": "SOUP DUNK", "time": 2.6, "color": "ffb35c"},
	"rope_spin": {"name": "JUMP! JUMP!", "time": 2.9, "color": "ff9ecb"},
	"barbell_drop": {"name": "SPOT HIM", "time": 2.6, "color": "c9d3e3"},
	"cone_stack": {"name": "CONE HEAD", "time": 1.9, "color": "ffb35c"},
	"tyre_stack": {"name": "TYRE HIM OUT", "time": 2.6, "color": "c9d3e3"},
	"sand_bury": {"name": "BURY HIM", "time": 2.9, "color": "f0d08c"},
	"coconut_rain": {"name": "COCONUT RAIN", "time": 2.2, "color": "9fe8b0"},
	"stamp_him": {"name": "STAMP HIM", "time": 1.9, "color": "ff8a7a"},
	"pack_him": {"name": "PACK HIM", "time": 3.0, "color": "ffd23f"},
	"egg_barrage": {"name": "EGG HIM", "time": 1.9, "color": "f3e3c3"},
	"scan_him": {"name": "SCAN HIM", "time": 2.3, "color": "ff8a7a"},
	"hit_six": {"name": "HIT A SIX", "time": 3.2, "color": "9fe8b0"},
	"bowl_him": {"name": "BOWL HIM", "time": 1.9, "color": "ff8a7a"},
	"garland_spin": {"name": "GARLAND HIM", "time": 2.5, "color": "ffb35c"},
	"dhol_beat": {"name": "DHOL HIM", "time": 2.3, "color": "ff9ecb"},
	"paper_storm": {"name": "PAPER STORM", "time": 2.5, "color": "f2f5f8"},
	"sticky_notes": {"name": "STICKY HIM", "time": 1.9, "color": "ffe45e"},
	"ring_the_bell": {"name": "RING THE BELL", "time": 2.8, "color": "ffd23f"},
	"floss_wrap": {"name": "FLOSS HIM", "time": 2.6, "color": "ffb9dc"},
	"mummy_wrap": {"name": "MUMMIFY HIM", "time": 2.8, "color": "f2f5f8"},
	"reflex_test": {"name": "REFLEX TEST", "time": 2.4, "color": "9fe8b0"},
	"zip_up": {"name": "ZIP HIM UP", "time": 3.0, "color": "9fe8b0"},
	"bug_zap": {"name": "GET THE BUG", "time": 2.4, "color": "ffdf3d"},
	"book_sandwich": {"name": "BOOK SANDWICH", "time": 2.3, "color": "9fe8b0"},
	"shush": {"name": "SHHHHH!", "time": 2.5, "color": "ffb35c"},
	"paint_him": {"name": "PAINT HIM", "time": 1.9, "color": "ff9ecb"},
	"screw_in": {"name": "BOLT HIM DOWN", "time": 2.8, "color": "c9d3e3"},
	"combo_ko": {"name": "COMBO K.O.", "time": 2.3, "color": "ff8a7a"},
	"lag_him": {"name": "LAG HIM", "time": 2.6, "color": "9fd0ff"},
	"puppy_pile": {"name": "PUPPY PILE", "time": 2.9, "color": "ffd9a0"},
	"fetch_him": {"name": "FETCH!", "time": 2.4, "color": "d3ee3a"},
	"snowman_him": {"name": "SNOWMAN HIM", "time": 2.9, "color": "dff0ff"},
	"avalanche": {"name": "AVALANCHE", "time": 2.9, "color": "9fd0ff"},
	"frame_him": {"name": "FRAME HIM", "time": 2.9, "color": "ffd23f"},
	"action_paint": {"name": "ACTION PAINT", "time": 2.0, "color": "d0b8ff"},
	"trapdoor": {"name": "TRAPDOOR!", "time": 2.8, "color": "ff8a7a"},
	"gunge_him": {"name": "GUNGE HIM", "time": 2.6, "color": "9fe86a"},
	"gavel_bash": {"name": "ORDER! ORDER!", "time": 2.3, "color": "e6b98a"},
	"evidence_drop": {"name": "SHOW EVIDENCE", "time": 2.9, "color": "9fd0ff"},
}

var app: Node
var runs: Array = []
var drawing := false          # the finger is a lipstick now
var _dots: MultiMeshInstance3D
var _dot_count := 0
var _dt := 0.0

func start(type: String) -> void:
	runs.append({"type": type, "t": 0.0, "flags": {}, "nodes": {}})

func running(type := "") -> bool:
	for r in runs:
		if type == "" or r.type == type:
			return true
	return false

func clear() -> void:
	for r in runs:
		_end(r)
	runs.clear()
	drawing = false
	_dots = null
	_dot_count = 0

func _end(r: Dictionary) -> void:
	for n in r.nodes.values():
		if is_instance_valid(n):
			n.queue_free()
	r.nodes.clear()
	if r.type == "face_draw":
		drawing = false

func step(dt: float) -> void:
	_dt = dt
	for i in range(runs.size() - 1, -1, -1):
		var r: Dictionary = runs[i]
		r.t += dt
		call("_" + r.type, r, r.t)
		if r.t >= LIST[r.type].time:
			_end(r)
			runs.remove_at(i)

# ---------- helpers ----------
func _once(r: Dictionary, key: String, at: float) -> bool:
	if r.t >= at and not r.flags.has(key):
		r.flags[key] = true
		return true
	return false

func _add(r: Dictionary, key: String, node: Node3D, at := Vector3.ZERO, scl := 1.0) -> Node3D:
	add_child(node)
	node.position = at
	node.scale = Vector3.ONE * scl
	r.nodes[key] = node
	return node

func _prop(r: Dictionary, key: String, model: String, at: Vector3, scl := 1.0) -> Node3D:
	var m := M.make(model)
	M.toon(m, 0.005)
	return _add(r, key, m, at, scl)

func _drop(r: Dictionary, key: String) -> void:
	if r.nodes.has(key):
		r.nodes[key].queue_free()
		r.nodes.erase(key)

func _land(r: Dictionary, strength: float, word: String, at := Vector3.INF) -> void:
	app.game.move_landed(r.type, strength, word, app.guy.center() if at == Vector3.INF else at)

func _head() -> Vector3:
	return app.guy.pos[app.guy.HEAD]

# A growing see-through ring, for loud things.
func _ring(r: Dictionary, key: String, at: Vector3, color: Color, size: float) -> void:
	if not r.nodes.has(key):
		var t := TorusMesh.new()
		t.inner_radius = 0.42
		t.outer_radius = 0.5
		t.rings = 24
		t.ring_segments = 6
		var n := _add(r, key, M.glass(t, color), at)
		n.rotation.x = PI / 2
	r.nodes[key].scale = Vector3.ONE * maxf(0.05, size)
	r.nodes[key].material_override.albedo_color = Color(color, clampf(1.2 - size * 0.4, 0.0, 0.85))

func _tube(color: Color, stripe: Color, radius: float, height: float) -> Node3D:
	var k := Kit.new()
	k.cyl(radius, radius, height, Vector3.ZERO, color)
	for i in 4:
		k.torus(radius - 0.02, radius + 0.018, Vector3(0, height * (-0.42 + i * 0.28), 0), stripe)
	return k.commit(true)

# ---------- 1 yoga ----------
func _mat_roll(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		g.reset()
		g.set_face("scared", 1.6)
		_add(r, "tube", _tube(Color("8d6bff"), Color("b79cff"), 0.37, 1.1), Vector3(0, 0.78, 0))
		app.sfx.play("whoosh")
	var spin := 0.0
	if t < 0.35:
		r.nodes.tube.scale = Vector3(2.2 - t * 3.4, 1, 2.2 - t * 3.4)
		return
	if t < 1.6:
		var k := (t - 0.35) / 1.25
		spin = k * k * 26.0
		g.tuck()
		g.capture(Vector3(sin(spin * 0.4) * 0.12, 1.2, 0), 1.0, Vector3(0, spin, 0))
		r.nodes.tube.rotation = Vector3(0, spin, 0)
		r.nodes.tube.position.x = sin(spin * 0.4) * 0.12
		r.nodes.tube.scale = Vector3.ONE
		if fmod(t, 0.25) < _dt:
			app.sfx.play("whoosh", -6.0, 1.0 + k)
	if _once(r, "out", 1.6):
		_drop(r, "tube")
		g.let_go(Vector3(0, 1.25, 0), Vector3(2.4, 2.2, 0.6))
		g.set_face("dizzy", 1.6)
		app.fx.burst(Vector3(0, 1.0, 0.2), Color("b79cff"), 10, 2.0, 0.05)
		_land(r, 0.9, "NAMASTE!")

func _bowl_ring(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		var b := _prop(r, "bowl", "singing_bowl", _head() + Vector3(0, 1.0, 0), 2.6)
		b.rotation.x = PI
		app.sfx.play("whoosh", -4.0, 0.8)
	var bowl: Node3D = r.nodes.bowl
	bowl.position = _head() + Vector3(0, 0.26 + maxf(0.0, 0.3 - t) * 2.4, 0.02)
	if _once(r, "sit", 0.3):
		app.sfx.play("wood")
		g.set_face("shocked", 0.6)
	for i in 3:
		var at := 0.55 + i * 0.38
		if _once(r, "dong%d" % i, at):
			app.girl.act("slap", app.camera, _head() + Vector3(0.36 if i % 2 == 0 else -0.36, 0.2, 0.2))
			app.sfx.play("gong", 2.0, 0.8 + i * 0.12)
			g.shake = 0.7
			g.set_face("dizzy", 1.4)
			_land(r, 0.4 if i < 2 else 0.8, "DONG!", _head())
		if t > at and t < at + 0.35:
			_ring(r, "ring%d" % i, _head() + Vector3(0, 0.2, 0.1), Color("ffd23f"), (t - at) * 5.0)
		elif t > at + 0.35:
			_drop(r, "ring%d" % i)
	bowl.rotation.z = sin(t * 60.0) * 0.1 * g.shake

# ---------- 2 party ----------
func _cake_face(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_prop(r, "cake", "cake", Vector3(0.3, 1.2, 2.0), 1.15)
		app.sfx.play("whoosh", 0.0, 0.8)
		g.set_face("shocked", 0.5)
	if r.nodes.has("cake"):
		var k := clampf(t / 0.32, 0.0, 1.0)
		r.nodes.cake.position = Vector3(0.3, 1.2, 2.0).lerp(_head() + Vector3(0, 0, 0.45), k) + Vector3(0, sin(k * PI) * 0.35, 0)
		r.nodes.cake.rotation.x = k * 1.5
	if _once(r, "hit", 0.32):
		_drop(r, "cake")
		app.sfx.play("splat", 3.0, 0.8)
		cream(g, true)
		app.fx.burst(_head() + Vector3(0, 0, 0.4), Color("fff0f4"), 20, 2.6, 0.05)
		app.fx.burst(_head() + Vector3(0, 0, 0.4), Color("ff7aa8"), 10, 2.2, 0.05)
		g.wobble(_head(), Vector3(0, 0.5, -3.5))
		g.do_act("flinch", 0.6)
		_land(r, 0.7, "HAPPY BIRTHDAY!", _head())

# Cream that stays on his face.
func cream(g: Node3D, cherry: bool) -> void:
	var k := Kit.new()
	var c := Color("fff4f6")
	for s in [Vector3(-0.2, 0.42, 0.06), Vector3(0.18, 0.44, 0.07), Vector3(-0.22, 0.16, 0.08), Vector3(0.2, 0.14, 0.075),
			Vector3(0.0, 0.5, 0.075), Vector3(0.02, 0.08, 0.06), Vector3(-0.1, 0.1, 0.05), Vector3(0.27, 0.3, 0.05)]:
		var p: Vector3 = g.face_point(s.x, s.y)
		k.ball(s.z, p, c, Vector3(1.2, 1, 0.55))
	k.ball(0.045, g.face_point(0, 0.5) + Vector3(0, 0.02, 0.05), Color("ff9ecb") if not cherry else Color("e0302f"))
	g.wear("cream", k.commit(true), "head", Transform3D.IDENTITY)

func _balloon_lift(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		g.reset()
		g.set_face("shocked", 2.2)
		for i in 5:
			var b := _prop(r, "b%d" % i, "balloon", Vector3((i - 2) * 0.3, 0.2, 0.1), 0.95)
			b.set_meta("x", (i - 2) * 0.26)
		app.sfx.play("inflate", 0.0)
	var up := clampf(t / 2.1, 0.0, 1.0)
	up = up * up * 0.4
	if t < 2.2:
		g.pin({g.SH_L: g.REST[g.SH_L] + Vector3(sin(t * 3.0) * 0.08, up, 0), g.SH_R: g.REST[g.SH_R] + Vector3(sin(t * 3.0) * 0.08, up + sin(t * 4.0) * 0.03, 0)})
	for i in 5:
		if r.nodes.has("b%d" % i):
			var b: Node3D = r.nodes["b%d" % i]
			var x: float = b.get_meta("x")
			var hand: Vector3 = g.pos[g.SH_L if x < 0.0 else g.SH_R]
			b.position = b.position.lerp(hand + Vector3(x * 1.7, 0.75 + absf(x) * -0.4, -0.12), minf(1.0, _dt * 8.0))
			b.rotation.z = sin(t * 3.0 + i) * 0.12
			if _once(r, "pop%d" % i, 1.5 + i * 0.17):
				app.sfx.play("balloon", 3.0, 0.7 + i * 0.1)
				app.fx.burst(b.position + Vector3(0, 0.3, 0), Color("ff4f79"), 7, 2.2, 0.04)
				_drop(r, "b%d" % i)
	if _once(r, "fall", 2.2):
		g.unpin(Vector3(0.6, -1.5, 0))
		_land(r, 0.8, "PARTY'S OVER!")

# ---------- 3 kitchen ----------
func _dough_head(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_prop(r, "dough", "dough", _head() + Vector3(0, 1.2, 0), 3.4)
		app.sfx.play("whoosh", -4.0, 0.7)
	var d: Node3D = r.nodes.dough
	var pull := 0.0
	if t < 0.3:
		d.position = _head() + Vector3(0, 0.12 + (0.3 - t) * 4.0, 0.06)
	else:
		if t < 1.5:
			pull = smoothstep(0.5, 1.5, t)
			app.girl.follow(app.camera, _head() + Vector3(0.25, 0.5 + pull * 0.4, 0.2))
		d.position = _head() + Vector3(0, 0.06 + pull * 0.34, 0.08)
		d.scale = Vector3(4.0 - pull * 0.9, 4.6 + pull * 4.6, 4.3 - pull * 0.9)
	if _once(r, "plop", 0.3):
		app.sfx.play("splat", 0.0, 0.7)
		g.do_act("flail", 1.2)
	if _once(r, "stretch", 0.5):
		app.sfx.play("stretch", 0.0, 0.8)
	if _once(r, "snap", 1.5):
		app.girl.follow(app.camera, null)
		app.sfx.play("boing", 4.0, 0.7)
		g.squash("head", 0.5)
		g.shake = 0.5
		g.knock(_head(), Vector3(0.8, 0.5, -2.5))
		app.fx.burst(_head(), Color("f3e3c3"), 14, 2.2, 0.06)
		_land(r, 0.85, "SNAP!", _head())
		_drop(r, "dough")
		r.nodes.dough = _add(r, "crumb", Node3D.new())

func _toast_fire(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		_prop(r, "toaster", "toaster", Vector3(0.0, 0.75, 1.35), 1.4)
		app.sfx.play("wood")
	var m: Node3D = r.nodes.toaster
	m.rotation.x = -0.5
	m.position.y = 0.75 + sin(t * 40.0) * 0.008
	for i in 4:
		var at := 0.35 + i * 0.33
		var key := "toast%d" % i
		if _once(r, key, at):
			_add(r, key, M.make("toast"), m.position)
			app.sfx.play("ding", 0.0, 1.0 + i * 0.1)
			m.position.y -= 0.06
		if r.nodes.has(key):
			var k := (t - at) / 0.24
			var aim: Vector3 = [g.center(), _head(), g.center() + Vector3(0, -0.25, 0), _head()][i]
			r.nodes[key].position = m.position.lerp(aim, minf(k, 1.0)) + Vector3(0, sin(minf(k, 1.0) * PI) * 0.4, 0)
			r.nodes[key].rotation = Vector3(k * 6.0, 0, k * 3.0)
			if k >= 1.0:
				_drop(r, key)
				app.sfx.play("crunch", -2.0, 1.2)
				app.fx.burst(aim + Vector3(0, 0, 0.3), Color("a8642c"), 7, 2.0, 0.04)
				if i < 3:
					g.wobble(aim, Vector3((i - 1) * 1.5, 0.3, -2.5))
					g.set_face("pain_funny", 0.5)
					_land(r, 0.4, "TOASTED!", aim)
				else:
					g.knock(aim, Vector3(-0.6, 1.8, -3.0))
					_land(r, 0.85, "BREAKFAST!", aim)

# ---------- 4 chat ----------
func _bubble_trap(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		g.reset()
		g.set_face("shocked", 0.8)
		var s := SphereMesh.new()
		s.radius = 1.0
		s.height = 2.0
		s.radial_segments = 28
		s.rings = 14
		_add(r, "ball", M.glass(s, Color(0.45, 0.95, 0.6, 0.35)), Vector3(0, 1.2, 0), 0.1)
		var k2 := Kit.new()
		k2.ball(0.13, Vector3(-0.45, 0.62, 0.55), Color.WHITE, Vector3(1.3, 0.8, 0.5), Vector3(0, 0, 35))
		k2.ball(0.05, Vector3(-0.66, 0.38, 0.56), Color.WHITE)
		r.nodes.ball.add_child(k2.commit(false, true))
		app.sfx.play("inflate", 0.0, 1.2)
	var ball: Node3D = r.nodes.get("ball")
	if t < 2.0:
		var k := minf(1.0, t / 0.3)
		var at := Vector3(sin(t * 3.4) * 0.45, 1.25 + sin(t * 4.0) * 0.18, 0)
		at = Vector3(0, 1.2, 0).lerp(at, k)
		ball.position = at
		ball.scale = Vector3(1, 1 + sin(t * 12.0) * 0.03, 1) * k * 0.86
		g.capture(at, lerpf(1.0, 0.62, k), Vector3(sin(t * 2.0) * 0.5, 0, t * 3.4 * k))
		if t > 0.7:
			g.set_face("scared", 0.4)
	if _once(r, "pop", 2.0):
		_drop(r, "ball")
		app.sfx.play("balloon", 5.0, 0.8)
		app.fx.burst(Vector3(0, 1.3, 0.2), Color("9fe8b0"), 18, 3.0, 0.04)
		g.let_go(g.capture_xf * Vector3(0, 1.2, 0), Vector3(0.4, 1.5, 0.5))
		_land(r, 0.85, "LEFT ON READ!")

func _block_wall(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		g.reset()
		g.pose = "idle"
		g.do_act("flail", 0.9)
		g.set_face("proud", 0.8)
		var b := BoxMesh.new()
		b.size = Vector3(1.5, 2.4, 0.05)
		_add(r, "glass", M.glass(b, Color(1.0, 0.4, 0.35, 0.28)), Vector3(0, 3.8, 0.55))
		var l := Label3D.new()
		l.text = "BLOCKED"
		l.font_size = 120
		l.pixel_size = 0.0028
		l.outline_size = 30
		l.modulate = Color("ff4f4f")
		l.position = Vector3(0, 0.2, 0.05)
		r.nodes.glass.add_child(l)
	var wall: Node3D = r.nodes.glass
	if t < 0.3:
		wall.position.y = lerpf(3.8, 1.2, (t / 0.3) * (t / 0.3))
	else:
		wall.position.y = 1.2
	if _once(r, "slam", 0.3):
		app.sfx.play("glass", 0.0)
		app.fx.trauma = 0.5
	if t > 0.3 and t < 0.75:
		var k := (t - 0.3) / 0.45
		g.capture(Vector3(0, 1.2, lerpf(-0.9, 0.28, k * k)), 1.0, Vector3(0.12, 0, sin(t * 30.0) * 0.06))
	if t >= 0.75 and t < 1.35:
		g.set_face("squashed", 0.8)
		g.capture(Vector3(0, 1.2 - (t - 0.75) * 0.35, 0.34), 1.0, Vector3(0, 0, sin(t * 6.0) * 0.05))
		g.transform = g.capture_xf * Transform3D(Basis.from_scale(Vector3(1.18, 1.0, 0.3)), Vector3.ZERO)
	if _once(r, "hit", 0.75):
		_land(r, 0.9, "BLOCKED!", _head() + Vector3(0, 0, 0.5))
		app.sfx.play("splat")
	if _once(r, "fall", 1.35):
		g.let_go(Vector3(0, 0.98, 0.1), Vector3(0, 0.3, -2.4))
	if t > 1.5:
		wall.position.y = 1.2 + (t - 1.5) * 7.0

# ---------- 5 salon ----------
func _face_draw(r: Dictionary, t: float) -> void:
	if _once(r, "in", 0.0):
		drawing = true
		app.guy.reset()
		app.guy.do_act("scared", 5.0)
		app.guy.set_face("scared", 5.0)
		app.ui.hint("Draw on his face with your finger!")
		_prop(r, "stick", "lipstick", Vector3(0.3, 1.4, 1.7), 2.0)
	var s: Node3D = r.nodes.stick
	var at: Vector3 = _head() + Vector3(0.45, -0.1, 0.55)
	if app.game.pointer.has("ink"):
		at = app.game.pointer.ink + Vector3(0.09, -0.15, 0.12)
	s.position = s.position.lerp(at, minf(1.0, _dt * 25.0))
	s.rotation.z = 0.5
	app.guy.state = "stand" if app.guy.state == "stand" else app.guy.state

# Called while the finger moves in drawing mode.
func ink(origin: Vector3, dir: Vector3) -> void:
	var g: Node3D = app.guy
	var p: Vector3 = g.face_ray(origin, dir)
	if p.x > 90.0:
		return
	if _dots == null or not is_instance_valid(_dots):
		var ball := SphereMesh.new()
		ball.radius = 0.02
		ball.height = 0.024
		ball.radial_segments = 8
		ball.rings = 4
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("d8184f")
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ball.material = mat
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = ball
		mm.instance_count = 420
		mm.visible_instance_count = 0
		_dots = MultiMeshInstance3D.new()
		_dots.multimesh = mm
		_dots.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.wear("lipstick", _dots, "head", Transform3D.IDENTITY)
		_dot_count = 0
	var last: Vector3 = app.game.pointer.get("ink_local", p)
	var n := clampi(int(last.distance_to(p) / 0.012), 1, 24)
	for i in n:
		var q := last.lerp(p, (i + 1.0) / n)
		q.z = maxf(q.z, g.face_point(q.x, q.y).z) + 0.004
		_dots.multimesh.set_instance_transform(_dot_count % 420, Transform3D(Basis.IDENTITY, q))
		_dot_count += 1
	_dots.multimesh.visible_instance_count = mini(420, _dot_count)
	app.game.pointer.ink_local = p
	app.game.pointer.ink = g._attach["head"].global_transform * p
	if _dot_count % 40 < n:
		app.sfx.play("scribble")
	for r in runs:
		if r.type == "face_draw" and _dot_count > 14 and _once(r, "art", 0.0):
			_land(r, 0.45, "MASTERPIECE!", _head())

func _dryer_blast(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		var d := _prop(r, "dryer", "hair_dryer", Vector3(1.4, 0.9, 1.7), 1.7)
		d.rotation.y = PI / 2
		app.sfx.play("bigwhoosh")
	var d: Node3D = r.nodes.dryer
	d.position = d.position.lerp(Vector3(0.28, 1.05 + sin(t * 50.0) * 0.008, 1.55), minf(1.0, _dt * 10.0))
	if t > 0.4 and t < 1.7:
		if g.state == "stand":
			g.do_act("blown", 0.2)
		g.set_face("squashed" if t > 0.9 else "shocked", 0.3)
		g.shake = 0.35
		if fmod(t, 0.07) < _dt:
			app.fx.burst(Vector3(randf_range(-0.15, 0.25), 1.35 + randf_range(-0.2, 0.3), 1.1), Color("e8fbff"), 1, 0.5, 0.05, 0.0, 0.5)
		if fmod(t, 0.3) < _dt:
			app.sfx.play("whoosh", 0.0, 0.7 + t * 0.3)
	if _once(r, "hit", 1.7):
		g.ruin_hair(1.0)
		g.knock(_head(), Vector3(0.4, 1.4, -5.0))
		_land(r, 0.85, "VOLUME!", _head())

# ---------- 6 cinema ----------
func _pause_air(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		g.reset()
		g.knock(Vector3(0, 0.3, 0), Vector3(0.3, 4.6, 0))
		g.set_face("shocked", 3.0)
		app.sfx.play("boing", 0.0, 0.8)
		_prop(r, "remote", "remote", Vector3(0.45, 0.95, 1.9), 2.4)
		r.nodes.remote.rotation = Vector3(0.9, 0.2, 0)
	if _once(r, "pause", 0.42):
		g.frozen = true
		app.sfx.play("rewind", 0.0)
		app.ui.banner("II  HIT HIM NOW x2", Color("9fd0ff"), 1.6)
		app.ui.film(true)
		_land(r, 0.4, "PAUSE!", _head())
	if _once(r, "go", 2.7):
		g.frozen = false
		app.ui.film(false)
		g.state = "down"
		g.timer = 0.8
		app.sfx.play("whoosh", 0.0, 0.8)

func _rewind_hit(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	var film: Array = app.game.film
	if _once(r, "in", 0.0):
		g.frozen = true
		app.ui.film(true)
		app.ui.banner("<<  REWIND", Color("9fd0ff"), 0.7)
		app.sfx.play("rewind")
		r.flags.from = film.size() - 1
	if t < 0.9 and film.size() > 2:
		var i := int(lerpf(r.flags.from, maxf(0.0, r.flags.from - 45.0), t / 0.9))
		i = clampi(i, 0, film.size() - 1)
		for j in g.pos.size():
			g.pos[j] = film[i][j]
			g.prev[j] = film[i][j]
		g._apply_visuals(_dt)
	if _once(r, "play", 0.9):
		app.ui.film(false)
		g.frozen = false
		g.reset()
		g.set_face("scared", 0.4)
		app.girl.act("punch", app.camera, _head())
	if _once(r, "hit", 1.0):
		var last: Dictionary = app.game.last_hit
		g.knock(last.get("point", _head()), last.get("vel", Vector3(1, 2, -4)) * 1.15)
		g.set_face("squashed", 1.0)
		app.sfx.play("thwack", 3.0)
		_land(r, 1.0, "ENCORE!")

# ---------- 7 bedroom ----------
func _blanket_yank(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		g.reset()
		g.set_face("asleep", 0.5)
		_add(r, "tube", _tube(Color("ff8a3d"), Color("ffd23f"), 0.38, 1.2), Vector3(0, 0.75, 0))
		app.sfx.play("pillow")
	if t < 0.45:
		r.nodes.tube.rotation.y = -t * 2.0
		return
	if _once(r, "yank", 0.45):
		g.set_face("shocked", 0.8)
		app.sfx.play("whoosh", 4.0, 0.9)
		app.girl.act("swipe", app.camera, Vector3(0.3, 1.0, 0.4), Vector2(1, 0))
	if t < 1.5:
		var k := (t - 0.45) / 1.05
		var spin := (1.0 - (1.0 - k) * (1.0 - k)) * 30.0
		g.capture(Vector3(-k * 0.45, 1.2, 0), 1.0, Vector3(0, spin, sin(spin) * 0.12))
		if r.nodes.has("tube"):
			r.nodes.tube.position += Vector3(5.0, 1.2, 1.0) * _dt
			r.nodes.tube.rotation += Vector3(3, 9, 4) * _dt
	if _once(r, "out", 1.5):
		g.let_go(Vector3(-0.45, 1.2, 0), Vector3(-1.4, 1.2, 0.2))
		g.set_face("dizzy", 1.5)
		_land(r, 0.85, "RISE AND SPIN!")

func _mega_blast(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		var m := _prop(r, "mega", "megaphone", Vector3(-0.25, 0.95, 1.75), 2.0)
		m.rotation.y = PI / 2
		app.ui.say("girl", str(app.game.data.get("shout", "WAKE UP!!!")), 1.6)
	r.nodes.mega.position.x = -0.25 + sin(t * 70.0) * 0.01
	for i in 3:
		var at := 0.35 + i * 0.22
		if _once(r, "moo%d" % i, at):
			app.sfx.play("horn", 2.0, 0.9 + i * 0.12)
			app.fx.trauma = 0.6
			g.set_face("squashed", 0.4)
			g.ruin_hair(0.4)
			g.shake = 0.4
		if t > at and t < at + 0.4:
			var k := (t - at) / 0.4
			_ring(r, "ring%d" % i, Vector3(-0.2, 1.1, 1.4).lerp(_head(), k), Color("ff6b4a"), 0.3 + k * 1.5)
		elif t >= at + 0.4:
			_drop(r, "ring%d" % i)
	if _once(r, "hit", 0.95):
		g.knock(_head(), Vector3(0.3, 2.4, -5.5))
		_land(r, 0.95, "GOOD MORNING!", _head())

# ---------- 8 laundry ----------
func _peg_clip(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		app.girl.act("slap", app.camera, _head())
	if _once(r, "snap", 0.12):
		add_peg(g)
		app.sfx.play("snap", 2.0)
		g.set_face("pain_funny", 1.2)
		g.do_act("clutch_head", 0.7)
		_land(r, 0.45, "SNAP!", _head())

# Nose first, then ears, then hair and shirt.
func add_peg(g: Node3D) -> void:
	var spots := [
		["head", g.face_point(0, 0.27) + Vector3(0, -0.06, 0.1), Vector3(0.9, 0, 0)],
		["head", Vector3(-0.4, 0.27, 0.0), Vector3(0, 0, 1.4)], ["head", Vector3(0.4, 0.27, 0.0), Vector3(0, 0, -1.4)],
		["head", Vector3(0.12, 0.74, 0.16), Vector3(PI - 0.3, 0, 0.3)], ["chest", Vector3(-0.1, 0.0, 0.24), Vector3(0.8, 0, 0.3)]]
	for i in spots.size():
		if not g.worn.has("peg%d" % i):
			var m := M.make("clothes_peg")
			M.toon(m, 0.004)
			var s: Array = spots[i]
			g.wear("peg%d" % i, m, s[0], Transform3D(Basis.from_euler(s[2]) * Basis.from_scale(Vector3.ONE * 2.8), s[1]))
			return

func _line_swing(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		g.reset()
		g.set_face("scared", 3.0)
		var k := Kit.new()
		k.cyl(0.018, 0.018, 4.6, Vector3.ZERO, Color("fffaf0"), Vector3(0, 0, 90))
		_add(r, "rope", k.commit(true), Vector3(0, 3.2, -0.05))
		for i in 2:
			var p := _prop(r, "peg%d" % i, "clothes_peg", Vector3.ZERO, 2.6)
			p.rotation.x = PI
		app.sfx.play("stretch", 0.0, 0.8)
	var up := smoothstep(0.0, 0.4, t) * 0.16
	var swing := sin((t - 0.4) * 5.0) * 0.42 * clampf((t - 0.3) * 1.2, 0.0, 1.0)
	if t < 2.6:
		var l: Vector3 = g.REST[g.SH_L] + Vector3(swing, up + 0.12, 0)
		var rr: Vector3 = g.REST[g.SH_R] + Vector3(swing, up + 0.12, 0)
		g.pin({g.SH_L: l, g.SH_R: rr})
		r.nodes.rope.position.y = l.y + 0.1
		r.nodes.peg0.position = l + Vector3(-0.05, 0.12, 0.05)
		r.nodes.peg1.position = rr + Vector3(0.05, 0.12, 0.05)
		if t > 0.5 and fmod(t - 0.4, 0.628) < _dt:
			app.sfx.play("whoosh", -3.0, 0.8)
	if _once(r, "drop", 2.6):
		app.sfx.play("snap", 3.0, 0.7)
		g.unpin(Vector3(2.4, 1.6, 0.4))
		_drop(r, "peg0")
		_drop(r, "peg1")
		_land(r, 0.85, "HUNG OUT TO DRY!")

# ---------- 9 indian kitchen ----------
func _roti_slaps(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		g.reset()
		_prop(r, "roti", "roti", Vector3(0.8, 1.6, 0.6), 1.9)
		r.nodes.roti.rotation.x = PI / 2
	var beat := t / 0.2
	var i := int(beat)
	var s := 1.0 if i % 2 == 0 else -1.0
	if i < 7:
		var k := beat - i
		var x := lerpf(0.85, 0.36, minf(1.0, k * 2.0)) * s
		r.nodes.roti.position = _head() + Vector3(x, 0.0, 0.28)
		r.nodes.roti.rotation = Vector3(PI / 2, 0, 1.0 * s)
		if k > 0.4 and _once(r, "s%d" % i, 0.0):
			app.sfx.play("slap", 0.0, 0.9 + i * 0.08)
			g.impulse(_head(), Vector3(-3.4 * s, 0.2, -0.4), 0.5)
			g.set_face("squashed" if i % 2 == 0 else "pain_funny", 0.3)
			g.squash("head", 0.2)
			app.fx.trauma = minf(1.0, app.fx.trauma + 0.2)
			app.fx.burst(_head() + Vector3(0.3 * s, 0, 0.3), Color("fff3df"), 3, 1.5, 0.03)
			if i < 6:
				app.ui.pop(app.camera.unproject_position(_head() + Vector3(0.3 * s, 0, 0.2)), "FLAP!", Color("ffd23f"), 55.0)
	if _once(r, "last", 1.4):
		_drop(r, "roti")
		g.knock(_head(), Vector3(-2.0, 2.6, -2.0))
		_land(r, 0.9, "FRESH OFF THE TAWA!", _head())
		r.nodes.roti = _add(r, "x", Node3D.new())

func _cooker_seat(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		g.reset()
		_prop(r, "pot", "pressure_cooker", Vector3(0, -0.5, 0), 1.7)
		app.sfx.play("wood", 0.0, 0.7)
	var pot: Node3D = r.nodes.pot
	pot.position.y = lerpf(-0.5, 0.29, minf(1.0, t / 0.25))
	if t < 2.05:
		if g.state == "stand":
			g.do_act("sit", 0.2)
		var heat := clampf((t - 0.3) / 1.7, 0.0, 1.0)
		pot.position.x = sin(t * 70.0) * 0.025 * heat
		pot.rotation.z = sin(t * 55.0) * 0.04 * heat
		g.shake = heat * 0.5
		g.set_face("fake_sorry" if heat < 0.3 else ("scared" if heat < 0.7 else "shocked"), 0.3)
		g.tint(Color(1.0, 0.15, 0.1, 0.35 * heat), 0.2)
		if fmod(t, 0.09) < _dt * (0.4 + heat):
			app.fx.burst(Vector3(randf_range(-0.35, 0.35), 0.62, 0.3), Color("f4f8ff"), 1, 0.7, 0.07, -1.5, 0.6)
	if _once(r, "seeti", 1.5):
		app.sfx.play("steam", 2.0, 1.2)
	if _once(r, "hit", 2.05):
		g.knock(Vector3(0, 0.7, 0), Vector3(0.4, 8.5, 0.2))
		g.set_face("shocked", 1.4)
		app.sfx.play("burst", 2.0, 0.8)
		app.fx.burst(Vector3(0, 0.7, 0.2), Color("f4f8ff"), 18, 3.0, 0.08, -0.5, 0.8)
		_land(r, 1.0, "THREE WHISTLES!", Vector3(0, 0.8, 0.3))
	if t > 2.3:
		pot.position.y -= 3.0 * _dt

# ---------- 10 finale ----------
func _armour_rip(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		r.flags.had = g.worn.has("armour_head") or g.worn.has("armour_chest")
		app.girl.act("swipe", app.camera, g.center() + Vector3(0, 0.1, 0.2), Vector2(1, 0))
		_prop(r, "pan", "pan_armour", Vector3(0.7, 0.4, 0.9), 0.8)
		app.sfx.play("whoosh", 2.0, 0.7)
		if r.flags.had:
			app.twists.strip_armour()
			app.sfx.play("clang", 0.0)
			g.set_face("shocked", 0.6)
	var n: Node3D = r.nodes.pan
	if t < 0.55:
		n.position = g.center() + Vector3(0.5 + t, -1.1 + t * 0.6, 0.8)
		n.rotation = Vector3(t * 4.0, 0, t * 5.0)
	elif t < 0.75:
		var k := (t - 0.55) / 0.2
		n.position = (g.center() + Vector3(1.05, -0.8, 0.8)).lerp(_head() + Vector3(0, -1.2, 0.2), k)
	else:
		n.position += Vector3(-2.5, -1.0, 2.0) * _dt
		n.rotation += Vector3(5, 0, 6) * _dt
	if _once(r, "hit", 0.75):
		app.sfx.play("pot", 2.0)
		g.knock(_head(), Vector3(-2.4, 2.4, -2.6))
		g.shake = 0.6
		_land(r, 0.95, "RIPPED OFF!" if r.flags.had else "USED ARMOUR!", _head())

func _lightning_punch(r: Dictionary, t: float) -> void:
	var g: Node3D = app.guy
	if _once(r, "in", 0.0):
		g.do_act("scared", 0.9)
		g.set_face("scared", 0.9)
		app.sfx.play("rise", 0.0, 0.7)
	if t < 0.8:
		app.girl.charge(t / 0.8)
		if fmod(t, 0.2) < _dt:
			app.ui.flash(Color("fff6a8"), 0.25)
	if _once(r, "strike", 0.8):
		app.girl.charge(0.0)
		app.girl.act("punch", app.camera, g.center())
		app.ui.flash(Color.WHITE, 0.9)
		app.sfx.play("thunder", 2.0, 1.0)
		var k := Kit.new()
		var at := Vector3(0.25, 3.6, 0)
		for i in 6:
			var to := Vector3(0.2 if i % 2 else -0.15, 3.6 - (i + 1) * 0.42, 0)
			k.box(Vector3(0.09 - i * 0.008, at.distance_to(to) + 0.05, 0.03), (at + to) / 2, Color("fff6a8"), Vector3(0, 0, rad_to_deg(atan2(at.x - to.x, to.y - at.y)) + 180.0))
			at = to
		_add(r, "bolt", k.commit(false, true), Vector3(0, 0, 0.3))
		g.ruin_hair(1.0)
		g.shake = 1.0
		g.knock(g.center(), Vector3(0.4, 4.2, -5.5))
		g.set_face("shocked", 1.0)
		g.tint(Color(1.0, 0.95, 0.4, 0.6), 0.5)
		_land(r, 1.0, "KRAKADOOM!")
	if r.nodes.has("bolt"):
		r.nodes.bolt.visible = fmod(t, 0.08) < 0.05
		if t > 1.1:
			_drop(r, "bolt")
