# The rules for levels 11 to 30.
extends "res://src/twists.gd"

const WAYS := {"left": Vector3(-1, 0, 0), "right": Vector3(1, 0, 0), "up": Vector3(0, 1, 0), "down": Vector3(0, -1, 0)}
const LISTS := [["slap", "throw", "swipe", "punch"], ["throw", "slap", "punch", "throw"], ["swipe", "slap", "throw", "punch"]]
const NAMES := {"slap": "SLAP", "throw": "THROW", "swipe": "SWIPE", "punch": "PUNCH"}
const QUESTIONS := [["Her favourite colour? Beige!", false], ["She likes... food?", true], ["Her birthday? Summer!", false], ["She's always right?", true],
	["Her job? Laptop!", false], ["Our anniversary? Tuesday!", false], ["Her best friend? Whatshername!", false]]
const ZONE_SPOTS := {"head": 3, "chest": 1, "leg": 13, "hand": 9}

var way := ""
var zone := ""
var order: Array = []
var last_kind := ""
var sent: Node3D            # an email on its way
var night: MeshInstance3D   # the dark sheet in front of the camera

func start(which: String) -> void:
	super.start(which)
	var g: Node3D = app.guy
	last_kind = ""
	match which:
		"sneak":
			timer = 2.5
		"flex":
			timer = 2.5
		"signs":
			timer = 0.6
			things.sign = _thing(_arrow(), Vector3(0.72, 2.05, -0.5))
			things.sign.visible = false
		"photo":
			timer = 2.0
			things.cam = _thing(M.make("camera"), Vector3(-0.78, 1.45, -0.4), 1.5)
			things.cam.rotation.y = 0.6
		"scanner":
			timer = 0.8
			things.ring = _spot_ring(Color("ff3b4a"))
		"shopping":
			order = LISTS[randi() % LISTS.size()].duplicate()
			_list_text()
		"bowl":
			timer = 1.8
		"beat":
			things.ring = _spot_ring(Color("ffd23f"))
		"email":
			timer = 1.8
		"mole":
			timer = 1.6
		"fever":
			count = 0
			var k := Kit.new()
			k.capsule(0.07, 1.3, Vector3.ZERO, M.WHITE)
			k.ball(0.12, Vector3(0, -0.6, 0), Color("e5383b"))
			for i in 6:
				k.box(Vector3(0.05, 0.012, 0.01), Vector3(-0.03, -0.35 + i * 0.17, 0.07), M.DARK)
			things.stick = _thing(k.commit(true), Vector3(0.78, 1.75, -0.6))
			var b := Kit.new()
			b.cyl(0.035, 0.035, 1.0, Vector3(0, 0.5, 0), Color("e5383b"))
			things.heat = b.commit(false, true)
			things.stick.add_child(things.heat)
			things.heat.position = Vector3(0, -0.55, 0.055)
			things.heat.scale.y = 0.02
		"dark":
			timer = 3.0
			var k := Kit.new()
			for s in [-1.0, 1.0]:
				k.ball(0.085, g.face_point(0.13 * s, 0.33) + Vector3(0, 0, 0.05), Color.WHITE, Vector3(1, 1, 0.4))
				k.ball(0.04, g.face_point(0.13 * s, 0.33) + Vector3(0.01, 0, 0.09), M.DARK, Vector3(1, 1, 0.4))
			var eyes := k.commit(false, true)
			eyes.visible = false
			eyes.material_override = _over(11)
			eyes.material_override.vertex_color_use_as_albedo = true
			g.wear("eyes", eyes, "head", Transform3D.IDENTITY)
		"quiet":
			timer = 3.5
			things.eye = _thing(_eyes(), Vector3(-0.72, 2.15, -0.6))
			things.eye.scale.y = 0.12
		"steps":
			_new_steps()
		"lives":
			count = 0
			stage = 0
			timer = 0.0
			for i in 3:
				things["heart%d" % i] = _thing(_heart(), Vector3.ZERO)
		"fetch":
			things.pup = _thing(M.make("puppy"), Vector3(0.9, 0, -0.45), 1.05)
			things.pup.rotation.y = -0.4
			timer = 0.0
		"auction":
			stage = 1
		"quiz":
			timer = 1.4
		"trial":
			timer = 1.5
			things.bubble = null
			things.erase("bubble")

func stop() -> void:
	var g: Node3D = app.guy
	if id == "dark":
		_light(true)
		g.unwear("eyes")
	if id in ["sneak", "mole"]:
		g.walk = Vector3.ZERO
		if g.captured and not app.moves.running():
			g.captured = false
			g.capture_xf = Transform3D.IDENTITY
	if id == "ice":
		g.frozen = false
	if is_instance_valid(sent):
		sent.queue_free()
	sent = null
	super.stop()

# ---------- small models ----------
func _arrow() -> Node3D:
	var root := Node3D.new()
	var k := Kit.new()
	k.cyl(0.3, 0.3, 0.04, Vector3.ZERO, Color("2f9e6a"), Vector3(90, 0, 0))
	k.torus(0.27, 0.32, Vector3.ZERO, M.WHITE, Vector3(90, 0, 0))
	k.box(Vector3(0.26, 0.09, 0.04), Vector3(-0.04, 0, 0.03), M.WHITE)
	k.cyl(0.0, 0.13, 0.15, Vector3(0.13, 0, 0.03), M.WHITE, Vector3(0, 0, -90), Vector3(1, 1, 0.2))
	root.add_child(k.commit(true))
	return root

func _heart() -> Node3D:
	var k := Kit.new()
	var c := Color("ff3b5c")
	for s in [-1.0, 1.0]:
		k.ball(0.07, Vector3(0.05 * s, 0.03, 0), c, Vector3(1, 1, 0.6))
	k.box(Vector3(0.11, 0.11, 0.07), Vector3(0, -0.012, 0), c, Vector3(0, 0, 45))
	return k.commit(true)

func _eyes() -> Node3D:
	var k := Kit.new()
	for s in [-1.0, 1.0]:
		k.ball(0.13, Vector3(0.15 * s, 0, 0), M.WHITE, Vector3(1, 1, 0.4))
		k.ball(0.06, Vector3(0.15 * s + 0.03, -0.02, 0.05), M.DARK, Vector3(1, 1, 0.4))
		k.torus(0.13, 0.155, Vector3(0.15 * s, 0, 0.02), Color("8d2f3f"), Vector3(90, 0, 0))
	k.box(Vector3(0.05, 0.02, 0.02), Vector3(0, 0, 0.03), Color("8d2f3f"))
	return k.commit(true)

func _spot_ring(color: Color) -> Node3D:
	var t2 := TorusMesh.new()
	t2.inner_radius = 0.2
	t2.outer_radius = 0.25
	t2.rings = 26
	t2.ring_segments = 6
	var n := M.glass(t2, Color(color, 0.9))
	n.material_override.no_depth_test = true
	add_child(n)
	n.rotation.x = PI / 2
	n.visible = false
	return n

func _tag(text: String, at: Vector3) -> Node3D:
	var root := Node3D.new()
	var k := Kit.new()
	k.cyl(0.11, 0.11, 0.02, Vector3.ZERO, Color("ffd23f"), Vector3(90, 0, 0))
	root.add_child(k.commit(true))
	var l := Label3D.new()
	l.text = text
	l.font_size = 72
	l.pixel_size = 0.002
	l.outline_size = 0
	l.modulate = M.DARK
	l.position.z = 0.015
	root.add_child(l)
	add_child(root)
	root.position = at
	return root

# ---------- small jobs ----------
func _list_text() -> void:
	if order.is_empty():
		app.ui.twist("List done!")
		return
	app.ui.twist("List: " + " > ".join(order.map(func(o): return NAMES[o])))

func _new_steps() -> void:
	for i in 3:
		if things.has("tag%d" % i):
			things["tag%d" % i].queue_free()
			things.erase("tag%d" % i)
	order = ["head", "chest", "leg", "hand"]
	order.shuffle()
	order = order.slice(0, 3)
	stage = 0
	for i in 3:
		things["tag%d" % i] = _tag(str(i + 1), Vector3.ZERO)

func _send_email() -> void:
	sent = M.make("envelope")
	M.toon(sent, 0.005)
	add_child(sent)
	sent.scale = Vector3.ONE * 1.25
	sent.position = app.guy.center() + Vector3([0.45, -0.45][count % 2], 0.0, 0.4)
	count += 1
	app.sfx.play("whoosh", -4.0, 1.3)
	app.game.taunt(["Sending to ALL!", "CC: your boss.", "Subject: my feelings", "Oops. Also grandma."][count % 4], 1.2)
	app.ui.twist("TAP THE EMAIL!")

func _throw_ball() -> void:
	kay = M.make("cricket_ball")
	M.toon(kay, 0.005)
	add_child(kay)
	kay.position = app.guy.center() + Vector3(0.3, 0.3, 0.3)
	kay_dir = 1.0
	count += 1
	app.guy.do_act("throw", 0.4)
	app.sfx.play("whoosh", 0.0, 1.1)
	app.game.taunt(["Unplayable!", "Easy one for you.", "You hold it upside down!"][count % 3], 1.0)

# Tap anything flying at us or away from us.
func bat(p: Vector2) -> bool:
	if is_instance_valid(sent):
		if app.camera.unproject_position(sent.global_position).distance_to(p) < 95.0:
			app.fx.burst(sent.position, M.WHITE, 12, 2.2, 0.06)
			app.sfx.play("paper", 2.0)
			app.sfx.play("slap")
			app.girl.act("slap", app.camera, sent.global_position)
			sent.queue_free()
			sent = null
			timer = randf_range(1.8, 2.8)
			app.ui.twist(HINTS[id])
			_win("UNSENT!", 7.0)
			return true
		return false
	return super.bat(p)

# ---------- hooks ----------
func mult(kind: String, hit: Dictionary) -> float:
	match id:
		"sneak", "beat", "dark", "mole":
			return 2.0 if on else 1.0
		"flex":
			return 2.0 if on and not kind in ["slap", "swipe"] else 1.0
		"photo":
			return 3.0 if on else 1.0
		"scanner":
			return 2.0 if on and hit.get("zone", "") == zone else 1.0
		"fetch":
			return 2.0 if kind == "throw" else 1.0
		"auction":
			return float(stage)
		"quiet", "quiz":
			return 0.0 if on and stage == 1 else 1.0
		"trial":
			return [1.0, 1.5, 2.0][stage]
	return super.mult(kind, hit)

func _shrug_off(word: String, hit: Dictionary, sound: String) -> bool:
	app.sfx.play(sound, 0.0, 1.2)
	app.guy.set_face("proud", 0.8)
	app.ui.pop(app.camera.unproject_position(hit.point), word, Color("cbd6e6"), 65.0)
	return true

func avoids(kind: String, hit: Dictionary) -> bool:
	var g: Node3D = app.guy
	match id:
		"flex":
			if on and kind in ["slap", "swipe"] and g.state == "stand":
				g.squash("chest", -0.3)
				return _shrug_off("BOING!", hit, "boing")
			return false
		"lives":
			if timer > 0.0 and g.state == "stand":
				return _shrug_off("SHIELD!", hit, "glass")
			return false
		"trial":
			if stage == 0 and kind == last_kind and g.state == "stand":
				g.do_act("block", 0.7)
				app.ui.say("guy", "OBJECTION! Repetitive!", 1.0)
				return _shrug_off("OBJECTION!", hit, "wood")
			return false
	return super.avoids(kind, hit)

func on_hit(kind: String, hit: Dictionary, strength: float) -> void:
	var g: Node3D = app.guy
	match id:
		"sneak":
			if on:
				on = false
				timer = randf_range(3.0, 4.2)
				g.pose = "idle"
				g.walk = Vector3.ZERO
				_win("COME BACK HERE!")
		"flex":
			if on and not kind in ["slap", "swipe"]:
				on = false
				timer = randf_range(3.0, 4.0)
				g.pose = "idle"
				app.sfx.play("balloon")
				_win("DEFLATED!")
		"photo":
			if on:
				on = false
				timer = 2.6
				_win("PICTURE PERFECT!", 8.0)
		"scanner":
			if on and hit.get("zone", "") == zone:
				on = false
				timer = 1.0
				count += 1
				app.sfx.play("ding", 2.0, 1.0 + count * 0.12)
				if count % 3 == 0:
					_win("CONTRABAND: EGO!", 9.0)
		"shopping":
			if not order.is_empty() and kind == order[0]:
				order.pop_front()
				app.sfx.play("ding", 0.0, 1.35 - order.size() * 0.12)
				app.ui.pop(app.camera.unproject_position(g.head_top()), "TICK!", Color("9fe8b0"), 50.0)
				if order.is_empty():
					_win("LIST COMPLETE!", 12.0)
					order = LISTS[randi() % LISTS.size()].duplicate()
				_list_text()
		"beat":
			if on:
				count += 1
				app.sfx.play("combo", -4.0, 0.9 + count * 0.08)
				if count % 4 == 0:
					_win("WHAT A RHYTHM!", 10.0)
				else:
					app.ui.twist("On the beat: %d / 4" % (count % 4))
			elif kind != "move":
				app.ui.twist(HINTS[id])
		"signs":
			if not on or not kind in ["swipe", "fling"]:
				return
			var push: Vector3 = app.game.last_hit.get("vel", Vector3.ZERO)
			var right: float = push.x * WAYS[way].x + (push.y - 1.0) * WAYS[way].y
			if right > 1.2:
				on = false
				timer = 1.6
				count += 1
				things.sign.visible = false
				app.sfx.play("win")
				if count % 2 == 0:
					_win("DESTINATION REACHED!", 9.0)
				else:
					app.ui.banner("THAT WAY!", Color("2f9e6a"), 0.6)
					app.game._add(5.0)
			else:
				app.ui.pop(app.camera.unproject_position(hit.point), "U-TURN!", Color("cbd6e6"), 55.0)
		"mole":
			if on:
				count += 1
				if count % 3 == 0:
					_win("WHACKED!", 8.0)
				timer = minf(timer, 0.9)
		"fever":
			count = 0
			t = 0.0
			stage += 1 + int(strength > 0.6)
			if stage >= 11:
				stage = 0
				_win("104! NOW IT'S REAL!", 11.0)
				g.tint(Color(1.0, 0.15, 0.05, 0.5), 2.5)
				app.sfx.play("steam", 2.0)
		"dark":
			if on:
				on = false
				timer = randf_range(3.5, 4.5)
				_light(true)
				_win("FOUND YOU!", 7.0)
		"quiet":
			if on and stage == 1:
				app.game.lose(6.0, "SHHH! SHE SAW THAT")
				stage = 0
				on = false
				timer = 3.6
				things.eye.scale.y = 0.12
			else:
				count += 1
				if count == 6:
					_win("NOBODY SAW A THING", 9.0)
		"steps":
			if hit.get("zone", "") == order[stage] or order[stage] == "chest" and hit.get("zone", "") == "belly":
				things["tag%d" % stage].queue_free()
				things.erase("tag%d" % stage)
				stage += 1
				app.sfx.play("ding", 0.0, 0.9 + stage * 0.15)
				if stage == 3:
					_win("FULLY ASSEMBLED!", 10.0)
					_new_steps()
		"lives":
			if stage < 0:
				return
			count += 1 + int(strength > 0.6)
			if count >= 4 and timer <= 0.0:
				count = 0
				if things.has("heart%d" % stage):
					app.fx.burst(things["heart%d" % stage].position, Color("ff3b5c"), 14, 2.4, 0.05)
					things["heart%d" % stage].queue_free()
					things.erase("heart%d" % stage)
				stage += 1
				app.sfx.play("fail")
				if stage >= 3:
					_win("GAME OVER!", 13.0)
					stage = -99
					app.ui.twist("No lives left. Keep going!")
				else:
					timer = 1.6
					app.ui.banner("LIFE LOST", Color("ff4f79"), 0.6)
					app.ui.twist("Respawning... shield up!")
		"fetch":
			if kind == "throw":
				timer = 1.1
				count += 1
				app.ui.pop(app.camera.unproject_position(things.pup.position + Vector3(0, 0.9, 0)), "WOOF!", Color("ffd9a0"), 55.0)
				if count % 3 == 0:
					_win("WHO'S A GOOD GIRL?", 9.0)
		"ice":
			if on:
				if strength >= 0.6:
					on = false
					count = 0
					g.frozen = false
					if things.has("cube"):
						things.cube.queue_free()
						things.erase("cube")
					app.sfx.play("glass", 3.0, 0.8)
					app.sfx.play("crunch", 0.0)
					app.fx.burst(Vector3(0, 1.1, 0.3), Color("bfe8ff"), 34, 3.4, 0.09)
					g.knock(g.center(), Vector3(0.4, 3.0, -3.0))
					g.tint(Color(0.5, 0.8, 1.0, 0.45), 2.0)
					_win("ICE BROKEN!", 11.0)
					app.ui.twist(HINTS[id])
				else:
					app.sfx.play("glass", -4.0, 1.3)
					app.ui.twist("Too soft! Punch, swipe or throw!")
				return
			count += 1
			var k := minf(1.0, count / 5.0)
			g.tint(Color(0.5, 0.8, 1.0, 0.5 * k), 2.0)
			app.ui.twist("Freezing: %d%%" % int(k * 100))
			if count >= 5 and not g.busy() and not app.moves.running() and kind != "move":
				_freeze()
		"auction":
			if stage == 3:
				app.ui.banner("SOLD!", Color("ffc93c"), 0.6)
				app.sfx.play("wood", 3.0)
				t = 0.0
				count += 1
				_win("TOP PRICE!", 6.0)
			elif stage == 2:
				t = 0.0
		"quiz":
			if not on:
				return
			on = false
			if stage == 0:
				timer = 1.6
				count += 1
				app.sfx.play("horn", -2.0, 0.9)
				if count % 2 == 0:
					_win("SHE KNEW YOU'D FAIL!", 9.0)
				else:
					app.ui.banner("WRONG!", Color("e5383b"), 0.6)
					app.game._add(5.0)
			else:
				timer = 2.2
				app.game.lose(6.0, "THAT ONE WAS RIGHT!")
		"trial":
			if stage == 0:
				last_kind = kind
				count += 1
				app.ui.twist("Case: %d / 5. Mix your hits!" % mini(count, 5))
				if count >= 5:
					_court(1)
			elif stage == 1:
				count += 1
				if app.game.bar >= 62.0:
					_court(2)
			elif stage == 2:
				count += 1
				if count == 5:
					_win("GUILTY!", 14.0)
					app.sfx.play("applause")
					app.ui.twist("Sentence him: SPECIAL!")
		_:
			super.on_hit(kind, hit, strength)

func _court(n: int) -> void:
	stage = n
	count = 0
	timer = 1.4
	app.sfx.play("wood", 2.0, 0.8)
	app.sfx.play("fanfare", -2.0, 0.8 + n * 0.15)
	if n == 1:
		app.ui.banner("ACT 2: THE EVIDENCE", Color("ffb020"), 1.0)
		app.ui.twist("Old crimes rain on him. x1.5")
		app.guy.base_face = "fake_sorry"
	else:
		app.ui.banner("ACT 3: THE VERDICT", Color("ff4f79"), 1.0)
		app.ui.twist("5 hits make it official. x2")
		app.guy.pose = "scared"
		app.guy.base_face = "scared"

func _freeze() -> void:
	var g: Node3D = app.guy
	on = true
	timer = 6.0
	g.reset()
	g.set_face("shocked", 9.0)
	for i in 3:
		g._goals()
	g.frozen = true
	var b := BoxMesh.new()
	b.size = Vector3(1.05, 2.5, 0.8)
	things.cube = M.glass(b, Color(0.65, 0.9, 1.0, 0.45))
	add_child(things.cube)
	things.cube.position = Vector3(0, 1.25, 0)
	app.sfx.play("glass", 2.0, 0.9)
	app.ui.banner("FROZEN! x2", Color("9fdcff"), 0.8)
	app.ui.twist("SMASH THE ICE!")

# Drawn on top of everything, in this order.
func _over(priority: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = true
	m.render_priority = priority
	return m

func _light(yes: bool) -> void:
	if not is_instance_valid(night):
		var q := QuadMesh.new()
		q.size = Vector2(4, 4)
		night = MeshInstance3D.new()
		night.mesh = q
		night.material_override = _over(10)
		night.material_override.albedo_color = Color(0.03, 0.04, 0.13, 0.88)
		app.camera.add_child(night)
		night.position.z = -0.4
	night.visible = not yes
	if app.guy.worn.has("eyes"):
		app.guy.worn.eyes.visible = not yes
	if yes:
		app.guy.walk = Vector3.ZERO

# ---------- clock ----------
func step(dt: float) -> void:
	super.step(dt)
	if id == "":
		return
	var g: Node3D = app.guy
	var free: bool = g.state == "stand" and not g.busy() and not app.moves.running()
	match id:
		"sneak":
			if not on and timer <= 0.0 and free:
				on = true
				timer = 2.6
				g.pose = "tiptoe"
				g.base_face = "smug"
				g.set_face("fake_sorry", 2.0)
				app.game.taunt("Just... getting some air.", 1.4)
				app.ui.twist("HE'S ESCAPING! x2")
			if on:
				if app.moves.running() or g.state != "stand":
					return
				g.walk.x = minf(0.85, g.walk.x + dt * 0.36)
				if fmod(t, 0.29) < dt:
					app.sfx.play("tap", -4.0, 1.2)
				if timer <= 0.0:
					on = false
					timer = 3.5
					g.pose = "idle"
					g.walk = Vector3.ZERO
					app.game.lose(7.0, "HE DODGED THE BILL!")
			else:
				app.ui.twist(HINTS[id])
		"flex":
			if not on and timer <= 0.0 and free:
				on = true
				timer = 4.0
				g.pose = "flex"
				g.set_face("proud", 3.6)
				app.sfx.play("stretch", 0.0, 0.9)
				app.game.taunt(["Welcome to the gun show.", "Feel that. Go on.", "I don't even train arms."][randi() % 3], 1.5)
				app.ui.twist("THROW or PUNCH: x2")
			elif on and timer <= 0.0:
				on = false
				timer = 3.5
				g.pose = "idle"
			if not on:
				app.ui.twist(HINTS[id])
		"signs":
			var s: Node3D = things.sign
			if not on and timer <= 0.0 and free:
				on = true
				way = ["left", "right", "up"][randi() % 3]
				s.visible = true
				s.rotation.z = {"left": PI, "right": 0.0, "up": PI / 2}[way]
				app.sfx.play("ding", -4.0)
				app.ui.twist("Swipe him %s!" % way.to_upper())
				g.do_act("point", 1.2)
			s.scale = Vector3.ONE * (1.0 + sin(t * 8.0) * 0.08)
		"photo":
			var c: Node3D = things.cam
			if timer <= 0.0:
				if on:
					on = false
					timer = 2.4
					app.ui.twist(HINTS[id])
				else:
					on = true
					timer = 0.75
					app.ui.flash(Color.WHITE, 0.75)
					app.sfx.play("snap", 2.0, 1.2)
					app.ui.twist("NOW! x3")
			elif not on:
				var n := int(ceil(timer / 0.65))
				if n <= 3 and n != stage and n > 0:
					stage = n
					app.sfx.play("tap", 0.0, 1.0 + (3 - n) * 0.12)
					app.ui.pop(app.camera.unproject_position(c.position), str(n), Color("ffd23f"), 55.0)
					if n == 2 and g.state == "stand" and not g.busy():
						g.do_act("flex", 1.0)
			c.scale = Vector3.ONE * (1.9 if on else 1.5)
		"scanner":
			var r: Node3D = things.ring
			if not on and timer <= 0.0 and free:
				on = true
				timer = 3.2
				var was := zone
				while zone == was:
					zone = ZONE_SPOTS.keys()[randi() % 4]
				app.ui.twist("BEEP! It's his %s: x2" % zone.to_upper())
			elif on and timer <= 0.0:
				on = false
				timer = 0.6
			r.visible = on and not g.captured
			if on:
				var at: Vector3 = g.pos[ZONE_SPOTS[zone]]
				r.position = at + Vector3(0, 0, 0.3)
				r.scale = Vector3.ONE * ((1.5 if zone == "head" else 0.9) + sin(t * 12.0) * 0.12)
				if fmod(t, 0.5) < dt:
					app.sfx.play("ding", -10.0, 1.35)
		"bowl":
			if is_instance_valid(kay):
				kay.rotation += Vector3(14, 5, 0) * dt
				if kay_dir > 0.0:
					var to: Vector3 = app.camera.global_position + Vector3(0, -0.3, -0.4)
					kay.position += (to - kay.position).normalized() * dt * 2.5
					if kay.position.z > app.camera.global_position.z - 0.8:
						app.game.lose(5.0, "BOWLED YOU!")
						app.fx.trauma = 0.5
						app.sfx.play("wood", -2.0)
						_kill_k()
				else:
					var to: Vector3 = g.capture_xf * g.pos[g.HEAD]
					kay.position = kay.position.move_toward(to, dt * 10.0)
					if kay.position.distance_to(to) < 0.4:
						g.knock(to, Vector3(0.3, 2.0, -4.0))
						app.fx.burst(to, Color("b3202c"), 14, 2.6, 0.05)
						_kill_k()
						_win("STRAIGHT DRIVE!", 9.0)
			elif timer <= 0.0 and free:
				_throw_ball()
		"beat":
			var beat := fmod(t, 1.1) / 1.1            # 1 = the ring closes
			on = beat > 0.76 or beat < 0.13
			var r: Node3D = things.ring
			r.visible = not g.captured
			r.position = g.center() + Vector3(0, 0.05, 0.35)
			r.scale = Vector3.ONE * (1.0 if beat < 0.13 else 1.0 + (1.0 - beat) * 3.4)      # stays closed for a moment
			r.material_override.albedo_color = Color("7dff9a", 0.95) if on else Color("ffd23f", 0.55)
			if fmod(t, 1.1) < dt:
				app.sfx.play("pot", -10.0, 0.8)
			elif absf(fmod(t, 1.1) - 0.55) < dt * 0.5:
				app.sfx.play("tap", -10.0, 1.2)
		"email":
			if is_instance_valid(sent):
				sent.position += Vector3(sin(t * 5.0) * 0.12, 0.62, 0) * dt
				sent.rotation.z = sin(t * 7.0) * 0.18
				if sent.position.y > 2.75:
					sent.queue_free()
					sent = null
					timer = randf_range(2.0, 3.0)
					app.game.lose(6.0, "SENT TO EVERYONE!")
					app.sfx.play("whoosh", 0.0, 1.3)
					app.ui.twist(HINTS[id])
			elif timer <= 0.0 and free:
				_send_email()
		"mole":
			if app.moves.running():
				on = false
				timer = maxf(timer, 0.5)
				return
			if on:
				if timer <= 0.0 and g.state == "stand":
					on = false
					timer = 0.65
					stage = randi() % 3
					app.sfx.play("whoosh", -4.0, 1.3)
			elif timer > 0.0:
				if g.state == "stand" or g.captured:
					var d := clampf((0.65 - timer) / 0.14, 0.0, 1.0)
					g.capture(Vector3(g.walk.x, lerpf(1.2, -1.4, d), 0), 1.0)
			else:
				var x: float = [-0.45, 0.0, 0.45][stage]
				g.captured = false
				g.capture_xf = Transform3D.IDENTITY
				g.walk = Vector3(x, 0, 0)
				for i in g.pos.size():
					g.pos[i] = g.REST[i] + Vector3(x, -0.5, 0)
					g.prev[i] = g.pos[i] - Vector3(0, 3.0 / 120.0, 0)
				on = true
				timer = 1.7
				g.set_face("proud", 1.4)
				app.sfx.play("pop", 0.0, 1.0 + stage * 0.12)
				app.fx.burst(Vector3(x, 0.1, 0.3), Color("b98a6a"), 6, 1.6, 0.05)
			app.ui.twist("UP! WHACK HIM: x2" if on else HINTS[id])
		"fever":
			if t > 1.1 and stage > 0:
				t = 0.6
				stage -= 1
			var h: Node3D = things.heat
			h.scale.y = lerpf(h.scale.y, 0.03 + stage / 11.0 * 1.05, minf(1.0, dt * 8.0))
			app.ui.twist("Fever: %.1f. Keep hitting!" % (98.6 + stage * 0.5))
		"dark":
			if not on and timer <= 0.0 and free:
				on = true
				timer = 3.0
				_light(false)
				app.sfx.play("snap", 0.0, 0.8)
				g.walk.x = [-0.42, 0.42, -0.25, 0.3][randi() % 4]
				app.game.taunt("You can't see me!", 1.4)
				app.ui.twist("HIT THE EYES! x2")
			elif on:
				if fmod(t, 1.0) < dt:
					g.walk.x = -g.walk.x
				if timer <= 0.0:
					on = false
					timer = 3.5
					_light(true)
					app.game.lose(5.0, "HE ATE THE SNACKS!")
			else:
				app.ui.twist(HINTS[id])
		"quiet":
			var e: Node3D = things.eye
			if timer <= 0.0:
				if stage == 1:
					stage = 0
					on = false
					timer = randf_range(3.2, 4.4)
				elif stage == 0:
					stage = 2            # a warning first
					timer = 0.8
					app.sfx.play("ding", 0.0, 0.85)
					app.ui.twist("Careful... she's looking up")
				else:
					stage = 1
					on = true
					timer = 2.0
					app.ui.twist("HANDS OFF! Look innocent")
			if stage == 0:
				app.ui.twist("She's reading. HIT HIM!")
			e.scale.y = lerpf(e.scale.y, [0.12, 1.0, 0.5][stage], minf(1.0, dt * 14.0))
			e.position.x = -0.72 + (sin(t * 40.0) * 0.012 if stage == 2 else 0.0)
		"steps":
			for i in 3:
				if things.has("tag%d" % i):
					var n: Node3D = things["tag%d" % i]
					n.visible = not g.captured
					n.position = g.pos[ZONE_SPOTS[order[i]]] + Vector3(0, 0.05 if order[i] != "head" else 0.2, 0.42 if order[i] == "head" else 0.3)
					n.scale = Vector3.ONE * ((1.25 + sin(t * 10.0) * 0.12) if i == stage else 0.8)
		"lives":
			for i in 3:
				if things.has("heart%d" % i):
					things["heart%d" % i].position = g.head_top() + Vector3((i - 1) * 0.22, 0.22 + sin(t * 4.0 + i) * 0.02, 0)
			if timer > 0.0 and g.state == "stand":
				g.tint(Color(0.4, 0.9, 1.0, 0.3 + 0.25 * sin(t * 22.0)), 0.15)
			elif stage >= 0 and stage < 3:
				app.ui.twist("Lives: %d.  %s" % [3 - stage, "Hit harder!" if count > 1 else "Take them all"])
		"fetch":
			var p: Node3D = things.pup
			if timer > 0.0:        # runs for it
				var k := 1.0 - timer / 1.1
				p.position = Vector3(0.9 - sin(k * PI) * 1.7, absf(sin(t * 18.0)) * 0.14, -0.45 + sin(k * PI) * 0.25)
				p.rotation.y = (-PI / 2) if k < 0.5 else PI / 2
			else:
				p.position = Vector3(0.9, absf(sin(t * 5.0)) * 0.05, -0.45)
				p.rotation.y = -0.4 + sin(t * 2.0) * 0.15
			p.rotation.z = sin(t * 16.0) * 0.05
		"ice":
			if on and timer <= 0.0:
				on = false
				count = 2
				g.frozen = false
				if things.has("cube"):
					things.cube.queue_free()
					things.erase("cube")
				g.reset()
				app.game.lose(4.0, "HE MELTED!")
				app.ui.twist(HINTS[id])
			elif on and things.has("cube"):
				things.cube.position.x = sin(t * 30.0) * 0.008
		"auction":
			var was := stage
			stage = 1 if t < 1.3 else (2 if t < 2.4 else 3)
			if t > 3.9:
				t = 0.0
				stage = 1
				app.sfx.play("fail", -8.0)
				app.game.taunt("No takers? Shame.", 1.0)
			if stage != was:
				if stage > 1:
					app.sfx.play("wood", -2.0, 0.9 + stage * 0.12)
				app.ui.twist(["", "Going once...  x1", "Going twice...  x2", "HIT NOW!  x3"][stage])
		"quiz":
			if not on and timer <= 0.0 and free:
				var q: Array = QUESTIONS[(count * 3 + randi() % 3) % QUESTIONS.size()]
				on = true
				stage = 1 if q[1] else 0
				timer = 2.6
				app.game.taunt(q[0], 2.4)
				g.do_act("taunt", 1.4)
				app.sfx.play("ding", 0.0, 1.1)
				app.ui.twist(HINTS[id])
			elif on and timer <= 0.0:
				on = false
				timer = 1.4
				if stage == 1:
					app.ui.banner("CORRECT. ANNOYING.", Color("9fe8b0"), 0.7)
					app.game._add(6.0)
				else:
					app.game.lose(4.0, "TIME'S UP")
				stage = 0
		"trial":
			if stage == 1 and timer <= 0.0:
				timer = 1.3
				var all := ["pizza_box", "giant_phone", "onion_sack", "passport", "camera", "stumps", "teddy", "spaghetti", "snowball", "big_cheque", "traffic_cone", "paper_stack"]
				var p: Dictionary = app.props.drop_in(all[randi() % all.size()], Vector3(randf_range(-0.25, 0.25), 3.4, 0.05), Vector3(0, -2.0, 0))
				if not p.is_empty():
					p.once = true
