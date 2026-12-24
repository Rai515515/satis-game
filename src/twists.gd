# One rule per scene that keeps the round changing. "Winning" a twist fills the Hit Book.
extends Node3D

const M := preload("res://src/models.gd")
const Kit := preload("res://src/mesh_kit.gd")
const T := preload("res://src/tuning.gd")

const LIST := {
	"meditate": "Broke his Ommm",
	"pinata": "Emptied the pinata",
	"last_slice": "Saved the last slice",
	"k_fire": "Batted back a k",
	"makeover": "Full makeover",
	"spoiler": "Stopped a spoiler",
	"sleepy": "Woke him up",
	"pink": "Fully pink",
	"mom_call": "Mom approved",
	"boss": "Beat all 3 stages",
	# chapters 2 and 3: the code is in more_twists.gd
	"sneak": "Caught him sneaking off",
	"flex": "Broke his flex",
	"signs": "Sent him the right way",
	"photo": "Perfect photo",
	"scanner": "Found every beep",
	"shopping": "Finished the list",
	"bowl": "Hit his ball back",
	"beat": "Kept the beat",
	"email": "Stopped his emails",
	"mole": "Whacked the mole",
	"fever": "Gave him a real fever",
	"dark": "Found him in the dark",
	"quiet": "Silent but deadly",
	"steps": "Followed the steps",
	"lives": "Took all 3 lives",
	"fetch": "Played fetch",
	"ice": "Broke the ice",
	"auction": "Sold at top price",
	"quiz": "Marked his answers",
	"trial": "Found him guilty",
}
const HINTS := {
	"meditate": "He hums? Hit him: x2",
	"pinata": "5 hits and he becomes a pinata",
	"last_slice": "Slap his hand off the last slice",
	"k_fire": "Swipe his k's back at him",
	"makeover": "Every hit adds make-up",
	"spoiler": "Hit him before he spoils it",
	"sleepy": "Keep hitting or he dozes off",
	"pink": "Every hit turns him pinker",
	"mom_call": "Mom nods? Hit him: x2",
	"boss": "Boss fight: break his armour",
	"sneak": "He dodges the bill. Don't let him out!",
	"flex": "Slaps bounce off a flex. Throw or punch!",
	"signs": "Swipe him the way the arrow points",
	"photo": "Hit him right on the FLASH",
	"scanner": "Hit the spot that beeps: x2",
	"shopping": "Tick off her list",
	"bowl": "Swipe his ball back at him",
	"beat": "Hit when the ring closes: x2",
	"email": "Tap his emails before they send",
	"mole": "He ducks. Hit him when he pops up",
	"fever": "Heat him to 104 before he cools down",
	"dark": "Lights out? Hit the eyes: x2",
	"quiet": "Librarian looking? Hands off!",
	"steps": "Follow the numbers: 1, 2, 3",
	"lives": "He has 3 lives. Take them all",
	"fetch": "The puppy loves throws: x2",
	"ice": "5 hits freeze him. Then smash!",
	"auction": "The bid climbs. Hit at x3!",
	"quiz": "WRONG answer? Hit. RIGHT? Hands off",
	"trial": "Final boss: never the same hit twice",
}
const SPOILERS := ["THE BUTLER IS HER DAD", "THE DOG DID IT ALL", "IT WAS ALL A DREAM", "THEY BOTH DIE TWICE"]

var app: Node
var id := ""
var t := 0.0
var on := false            # the "now!" moment
var timer := 0.0
var count := 0
var stage := 0
var kay: Node3D            # flying k
var kay_dir := 1.0
var things := {}
var _text := ""
var _typed := 0

func start(which: String) -> void:
	stop()
	id = which
	t = 0.0
	on = false
	timer = 4.0
	count = 0
	stage = 0
	var g: Node3D = app.guy
	match id:
		"sleepy":
			on = true
			g.pose = "sleep"
			g.base_face = "asleep"
			g.set_face("asleep")
		"last_slice":
			timer = 3.0
			things.slice = _thing(M.make("slice"), Vector3(0.84, 1.1, 0.42))
			things.slice.rotation = Vector3(0.3, -0.3, 0)
			var k := Kit.new()
			k.cyl(0.2, 0.2, 0.03, Vector3(0, -0.17, 0), M.WHITE)
			k.cyl(0.03, 0.03, 0.95, Vector3(0, -0.65, 0), Color("8a5232"))
			k.cyl(0.16, 0.18, 0.04, Vector3(0, -1.1, 0), Color("8a5232"))
			things.stand = _thing(k.commit(true), Vector3(0.84, 1.1, 0.4))
		"mom_call":
			timer = 3.5
			things.phone = _thing(M.make("giant_phone"), Vector3(-0.72, 1.62, -0.75), 1.0)
			things.phone.rotation.y = 0.35
			things.mom = _mom()
			things.phone.add_child(things.mom)
		"spoiler":
			timer = 3.5
		"boss":
			var pan := M.make("pan_armour")
			M.toon(pan, 0.005)
			for part in ["head", "chest"]:
				var n := pan.find_child("pan_armour_" + part, true, false) as Node3D
				n.get_parent().remove_child(n)
				n.owner = null
				g.wear("armour_" + part, n, part, Transform3D.IDENTITY)
			pan.free()
	app.ui.twist(HINTS[id])

func stop() -> void:
	if id == "sleepy" or id == "meditate":
		app.guy.base_face = "smug"
	id = ""
	on = false
	for n in things.values():
		if is_instance_valid(n) and n.get_parent() == self:
			n.queue_free()
	things.clear()
	if is_instance_valid(kay):
		kay.queue_free()
	kay = null

func _thing(n: Node3D, at: Vector3, scl := 1.0) -> Node3D:
	M.toon(n, 0.005)
	add_child(n)
	n.position = at
	n.scale = Vector3.ONE * scl
	return n

func _mom() -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(0, 0.08, 0.05)
	var k := Kit.new()
	var skin := Color("c98a62")
	k.box(Vector3(0.38, 0.56, 0.01), Vector3(0, 0.03, -0.01), Color("ffe3a3"))
	k.ball(0.12, Vector3(0, 0.12, 0), Color("3a2a30"), Vector3(1.05, 1.05, 0.3))
	k.ball(0.06, Vector3(0, 0.25, -0.005), Color("3a2a30"), Vector3(1, 1, 0.3))
	k.ball(0.1, Vector3(0, 0.09, 0.02), skin, Vector3(0.95, 1.05, 0.35))
	k.ball(0.15, Vector3(0, -0.14, 0), Color("d8184f"), Vector3(1.05, 0.75, 0.25))
	k.ball(0.011, Vector3(0, 0.145, 0.056), Color("d8184f"))
	for s in [-1.0, 1.0]:
		k.ball(0.022, Vector3(0.038 * s, 0.1, 0.046), M.WHITE, Vector3(1, 1, 0.5))
		k.ball(0.012, Vector3(0.034 * s, 0.098, 0.056), M.DARK, Vector3(1, 1, 0.5))
		k.box(Vector3(0.045, 0.01, 0.01), Vector3(0.038 * s, 0.13, 0.05), M.DARK, Vector3(0, 0, 14 * s))
	k.ball(0.03, Vector3(0, 0.04, 0.045), M.DARK, Vector3(1.2, 0.45, 0.4))
	root.add_child(k.commit())
	return root

func _win(word: String, points := 6.0) -> void:
	app.game.twist_win(id, word, points)

func strip_armour() -> void:
	app.guy.unwear("armour_head")
	app.guy.unwear("armour_chest")
	if id == "boss" and stage == 0:
		_stage(1)

func _stage(n: int) -> void:
	stage = n
	count = 0
	timer = 1.5
	if n == 1:
		app.ui.banner("STAGE 2: HE DODGES", Color("ffb020"), 1.0)
		app.ui.twist("He dodges! Hit right after he misses a step")
		app.guy.pose = "boxer"
		var p: Dictionary = app.props.drop_in("pan_armour", Vector3(0.5, 1.4, 0.7), Vector3(0.5, 1.5, 0.5))
		if not p.is_empty():
			p.erase("once")
	elif n == 2:
		app.ui.banner("STAGE 3: EVERYTHING!", Color("ff4f79"), 1.0)
		app.ui.twist("It rains things. x2 points")
		app.guy.pose = "scared"
		app.guy.base_face = "scared"
	app.sfx.play("fanfare", -2.0, 0.8 + n * 0.15)

# ---------- hooks from game.gd ----------
func mult(kind: String, hit: Dictionary) -> float:
	match id:
		"meditate", "mom_call":
			return 2.0 if on else 1.0
		"last_slice":
			return 2.0 if on and hit.get("zone", "") in ["hand", "arm"] else 1.0
		"boss":
			if stage == 0:
				return 0.7
			return 2.0 if stage == 2 else 1.0
	return 1.0

# True when he gets out of the way. Buttons, throws and flings always work.
func avoids(kind: String, hit: Dictionary) -> bool:
	if id != "boss" or stage != 1 or not kind in ["slap", "swipe", "punch"] or app.guy.state != "stand":
		return false
	count += 1
	if count % 2 == 1:
		var side: String = "dodge_l" if hit.point.x > app.guy.center().x else "dodge_r"
		app.guy.do_act(side, 0.55)
		app.guy.set_face("proud", 0.8)
		app.sfx.play("whoosh", 0.0, 1.4)
		app.ui.pop(app.camera.unproject_position(hit.point), "MISS!", Color("cbd6e6"), 55.0)
		if app.game.retort_cool < 1.5:
			app.game.taunt(["Too slow!", "Missed me!", "Is that all?", "I do cardio!"][randi() % 4])
		return true
	return false

func on_hit(kind: String, hit: Dictionary, strength: float) -> void:
	var g: Node3D = app.guy
	match id:
		"meditate":
			if on:
				_calm(false)
				app.sfx.play("glass")
				_win("INNER PEACE: GONE")
		"pinata":
			count += 1
			if on:
				app.fx.confetti(hit.get("point", g.center()), 14)
				app.sfx.play("twinkle", -4.0)
				if count >= 4:
					_win("CANDY RAIN!", 10.0)
					app.fx.confetti(g.center(), 40)
					_untie()
			elif count >= 5 and not g.busy() and not app.moves.running() and timer < 90.0:
				_tie()
			elif timer < 90.0:
				app.ui.twist("Pinata in %d..." % maxi(1, 5 - count))
		"last_slice":
			if on and hit.get("zone", "") in ["hand", "arm"]:
				on = false
				timer = randf_range(3.5, 5.0)
				g.pose = "idle"
				g.set_face("pain_funny", 1.0)
				_win("HANDS OFF!")
			elif on:
				on = false
				timer = 3.5
				g.pose = "idle"
		"makeover":
			_makeup(count)
			count += 1
			if count == 8:
				_win("GORGEOUS!", 8.0)
				g.base_face = "fake_sorry"
		"spoiler":
			if on:
				on = false
				timer = randf_range(4.0, 5.5)
				app.ui.hush()
				app.ui.say("guy", _text.substr(0, _typed) + "-OW!", 1.2)
				_win("NO SPOILERS!")
		"sleepy":
			timer = 3.2
			if on:
				on = false
				g.pose = "idle"
				g.base_face = "smug"
				_win("WAKEY WAKEY!")
		"pink":
			count += 1
			var k := minf(1.0, count / 9.0)
			g.set_stain(Color(1.0, 0.25, 0.6, 0.55 * k))
			app.ui.twist("Pink: %d%%" % int(k * 100))
			if count == 9:
				_win("100% PINK!", 10.0)
		"mom_call":
			if on:
				app.ui.pop(app.camera.unproject_position(things.phone.global_position), "GOOD!", Color("ff7aa8"), 60.0)
				count += 1
				if count == 2:
					_win("MOM IS PROUD (of you)")
		"boss":
			count += 1 if stage != 1 else 0
			if stage == 0:
				app.sfx.play("clang")
				if count >= 4:
					app.fx.burst(g.center(), Color("8b8f99"), 14, 3.0, 0.06)
					strip_armour()
			elif stage == 1 and app.game.bar >= 62.0:
				_stage(2)
			elif stage == 2 and count == 5:
				_win("BOSS DEFEATED!", 12.0)
				app.ui.twist("Finish him: SPECIAL!")

func _calm(yes: bool) -> void:
	on = yes
	timer = 3.4 if yes else randf_range(4.0, 5.5)
	app.guy.pose = "lotus" if yes else "idle"
	app.guy.base_face = "asleep" if yes else "smug"
	app.guy.set_face(app.guy.base_face)

func _tie() -> void:
	var g: Node3D = app.guy
	on = true
	count = 0
	timer = 7.0
	g.reset()
	app.ui.banner("PINATA TIME!", Color("ff7aa8"), 0.9)
	app.ui.twist("Smash the sweets out! 4 hits")
	app.sfx.play("fanfare", -2.0, 1.2)
	var k := Kit.new()
	k.cyl(0.02, 0.02, 1.6, Vector3(0, 0.8, 0), Color("ffd23f"))
	things.rope = _thing(k.commit(true), Vector3(0, 1.6, 0))

func _untie() -> void:
	on = false
	timer = 99.0
	app.guy.unpin(Vector3(0.5, 0.5, 0))
	if things.has("rope"):
		things.rope.queue_free()
		things.erase("rope")
	app.ui.twist("All out of sweets. Keep going!")

# Lasting make-up; each one a different disaster.
func _makeup(n: int) -> void:
	var g: Node3D = app.guy
	var k := Kit.new()
	var red := Color("e0184f")
	match n % 8:
		0:
			for s in [-1.0, 1.0]:
				k.ball(0.07, g.face_point(0.2 * s, 0.22), Color("ff6f9c"), Vector3(1, 1, 0.25))
		1:
			for i in 9:
				var a := i * TAU / 9.0
				k.ball(0.028, g.face_point(cos(a) * 0.1 + 0.02, 0.125 + sin(a) * 0.045) + Vector3(0, 0, 0.006), red)
		2:
			for i in 5:
				k.ball(0.03, g.face_point(-0.21 + i * 0.035, 0.44 + sin(i) * 0.012), Color("39b8ff"), Vector3(1, 1, 0.4))
		3:
			for i in 5:
				k.ball(0.03, g.face_point(0.08 + i * 0.035, 0.44 + sin(i) * 0.012), Color("7fd858"), Vector3(1, 1, 0.4))
		4:
			for x in [-0.2, 0.0, 0.2]:
				k.cyl(0.075, 0.075, 0.2, Vector3(x, 0.72 - absf(x) * 0.3, 0.12), Color("ff8fc0"), Vector3(0, 0, 90))
				k.torus(0.055, 0.082, Vector3(x + 0.09, 0.72 - absf(x) * 0.3, 0.12), Color("ffd23f"), Vector3(0, 0, 90))
		5:
			k.ball(0.022, g.face_point(0.13, 0.17) + Vector3(0, 0, 0.004), M.DARK, Vector3(1, 1, 0.6))
			for s in [-1.0, 1.0]:
				for i in 3:
					k.box(Vector3(0.014, 0.07, 0.014), g.face_point((0.09 + i * 0.045) * s, 0.45) + Vector3(0, 0.02, 0.02), M.DARK, Vector3(0, 0, (-10 - i * 14) * s))
		6:
			for s in [-1.0, 1.0]:
				k.ball(0.04, Vector3(0.39 * s, 0.17, 0.0), Color("ffd23f"))
				k.ball(0.055, Vector3(0.39 * s, 0.08, 0.0), Color("b04fd8"))
		7:
			k.ball(0.09, Vector3(-0.09, 0.84, 0.08), Color("ff4f79"), Vector3(1.2, 0.9, 0.5), Vector3(0, 0, 20))
			k.ball(0.09, Vector3(0.09, 0.84, 0.08), Color("ff4f79"), Vector3(1.2, 0.9, 0.5), Vector3(0, 0, -20))
			k.ball(0.045, Vector3(0, 0.83, 0.11), Color("ffd23f"))
	g.wear("makeup%d" % (n % 8), k.commit(), "head", Transform3D.IDENTITY)
	app.fx.burst(g.pos[g.HEAD], Color("ffd6e6"), 6, 1.2, 0.04, 0.5)

# ---------- the k's ----------
func _throw_k() -> void:
	kay = M.make("letter_k")
	add_child(kay)
	kay.position = app.guy.center() + Vector3(0.3, 0.3, 0.3)
	kay_dir = 1.0
	count += 1
	app.guy.do_act("throw", 0.4)
	app.sfx.play("bubble", 0.0, 1.3)
	app.game.taunt("k")

# Finger over the flying k? Send it back.
func bat(p: Vector2) -> bool:
	if not is_instance_valid(kay) or kay_dir < 0.0:
		return false
	var at: Vector2 = app.camera.unproject_position(kay.global_position)
	var size := 150.0 / maxf(0.6, -app.camera.to_local(kay.global_position).z) * 1.6
	if at.distance_to(p) > size:
		return false
	kay_dir = -1.0
	app.girl.act("swipe", app.camera, kay.global_position, Vector2(0, -1))
	app.sfx.play("thwack", 2.0, 1.3)
	app.fx.trauma = 0.4
	return true

# ---------- clock ----------
func step(dt: float) -> void:
	if id == "":
		return
	t += dt
	timer -= dt
	var g: Node3D = app.guy
	var free: bool = g.state == "stand" and not g.busy() and not app.moves.running()
	match id:
		"meditate":
			if not on and timer <= 0.0 and free:
				_calm(true)
				app.game.taunt("Ommmmm...")
				app.sfx.play("gong", -8.0)
				app.ui.twist("NOW! x2 while he hums")
			elif on and timer <= 0.0:
				_calm(false)
				app.game.lose(4.0, "TOO CALM")
			if not on:
				app.ui.twist(HINTS[id])
		"pinata":
			if on:
				var s := sin(t * 3.0) * 0.12
				var at: Vector3 = g.REST[g.CHEST] + Vector3(s, 0.42, 0)
				if not g.captured:
					g.pin({g.CHEST: at})
				if things.has("rope"):
					things.rope.position = at + Vector3(0, 0.1, -0.16)
				if timer <= 0.0:
					_untie()
		"last_slice":
			var slice: Node3D = things.slice
			slice.rotation.y = sin(t * 2.0) * 0.4
			if not on and timer <= 0.0 and free and slice.visible:
				on = true
				timer = 1.9
				g.pose = "reach"
				g.set_face("fake_sorry", 1.9)
				app.ui.twist("SLAP HIS HAND!")
				app.sfx.play("ding", -4.0, 1.5)
			elif on and (timer <= 0.0 or g.state != "stand"):
				on = false
				if g.state == "stand":
					g.do_act("chew", 1.4)
					app.game.lose(6.0, "HE ATE SOME!")
					app.sfx.play("crunch")
					app.game.taunt("Mmm. Mine now.")
				g.pose = "idle"
				timer = 5.0
			if not on:
				app.ui.twist(HINTS[id])
		"k_fire":
			if is_instance_valid(kay):
				kay.rotation.z = sin(t * 9.0) * 0.3
				if kay_dir > 0.0:
					kay.position += (app.camera.global_position + Vector3(0, -0.28, -0.4) - kay.position).normalized() * dt * 1.9
					if kay.position.z > app.camera.global_position.z - 0.75:
						app.game.lose(4.0, "k")
						app.fx.trauma = 0.5
						app.sfx.play("splat", -4.0)
						_kill_k()
				else:
					var to: Vector3 = g.pos[g.HEAD]
					kay.position = kay.position.move_toward(to, dt * 9.0)
					if kay.position.distance_to(to) < 0.4:
						g.knock(to, Vector3(0.4, 1.4, -3.4))
						app.fx.burst(to, Color("34c759"), 14, 2.6, 0.05)
						_kill_k()
						_win("RETURN TO SENDER!", 9.0)
			elif timer <= 0.0 and free:
				_throw_k()
		"spoiler":
			if not on and timer <= 0.0 and free:
				on = true
				_text = SPOILERS[count % SPOILERS.size()]
				count += 1
				_typed = 0
				timer = 2.6
				g.set_face("proud", 2.6)
				app.ui.twist("SHUT HIM UP!")
			if on:
				var n := int(clampf(1.0 - timer / 2.6, 0.0, 1.0) * _text.length())
				if n != _typed:
					_typed = n
					g.talking = 0.3
					app.ui.say("guy", _text.substr(0, n) + "...", 0.6)
					if n % 3 == 0:
						app.sfx.play("talk")
				if timer <= 0.0:
					on = false
					timer = 5.0
					app.ui.say("guy", _text + "!", 1.4)
					app.game.lose(8.0, "SPOILED!")
			else:
				app.ui.twist(HINTS[id])
		"sleepy":
			if not on and timer <= 0.0 and free:
				on = true
				g.pose = "sleep"
				g.base_face = "asleep"
				g.set_face("asleep")
				app.game.taunt("Zzz... five more...")
				app.ui.twist("He's asleep again!")
			if on:
				app.game.drain(dt * 1.5)
				if fmod(t, 0.8) < dt:
					app.ui.zed(g.head_top())
			else:
				app.ui.twist(HINTS[id])
		"mom_call":
			var mom: Node3D = things.mom
			if timer <= 0.0:
				on = not on
				timer = 3.4 if on else 4.0
				if on:
					app.sfx.play("ding", 0.0, 1.2)
					app.ui.twist("MOM NODS! x2 NOW")
					app.ui.mom_says(["Hit him, beta!", "He gets it from his father.", "Harder! From me too.", "I raised him better."][randi() % 4])
				else:
					app.ui.twist(HINTS[id])
			mom.position.y = 0.08 + (absf(sin(t * 7.0)) * -0.035 if on else 0.0)
			mom.rotation.z = 0.0 if on else sin(t * 3.0) * 0.12
			things.phone.scale = Vector3.ONE * (1.08 + sin(t * 9.0) * 0.03 if on else 1.0)
		"boss":
			if stage == 2 and timer <= 0.0:
				timer = 1.5
				var all := ["slipper", "pillow", "roti", "keyboard", "toaster", "popcorn", "party_hat", "belan", "alarm_clock", "cushion"]
				var x := randf_range(-0.25, 0.25)
				var p: Dictionary = app.props.drop_in(all[randi() % all.size()], Vector3(x, 3.4, 0.05), Vector3(0, -2.0, 0))
				if not p.is_empty():
					p.once = true

func _kill_k() -> void:
	if is_instance_valid(kay):
		kay.queue_free()
	kay = null
	timer = randf_range(2.5, 4.0)
