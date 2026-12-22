# One round: intro, 30 s of free hitting, the special, the end card.
extends Node

const T := preload("res://src/tuning.gd")
const Hitbook := preload("res://src/hitbook.gd")
const Specials := preload("res://src/specials.gd")
const Props := preload("res://src/props.gd")

const FP_POS := Vector3(0, 1.55, 2.75)
const FP_AT := Vector3(0, 1.0, 0)
const SIDE_POS := Vector3(0.2, 1.5, 3.7)
const SIDE_AT := Vector3(-0.15, 1.12, 0)
const WIDE_POS := Vector3(0.3, 1.85, 4.25)
const WIDE_AT := Vector3(0, 1.2, -0.2)

var app: Node                    # main.gd: world, ui, save
var data: Dictionary
var state := "idle"              # intro, fight, special, end
var clock := 0.0
var time_left := 30.0
var bar := 0.0
var counts := {}
var found: Array = []            # hit ids this round
var found_new := 0
var combos_new: Array = []
var recent: Array = []           # for the 3-different bonus
var history: Array = []          # for hidden combos
var special_used := false
var intro_i := -1
var intro_t := 0.0
var wait_special := 0.0
var end_delay := 0.0
var cam_pos := FP_POS
var cam_at := FP_AT
var cam_goal := FP_POS
var cam_goal_at := FP_AT
var retort_cool := 0.0
var last_retort := -1
var stars_won := 0
var pointer := {}                # the finger currently down

func start(scene: Dictionary) -> void:
	data = scene
	state = "intro"
	clock = 0.0
	time_left = T.FIGHT_TIME
	bar = 0.0
	counts = {}
	found = []
	found_new = 0
	combos_new = []
	recent = []
	history = []
	special_used = false
	intro_i = -1
	intro_t = 0.0
	wait_special = 0.0
	pointer = {}
	app.reset_world(data)
	app.props.setup(data.props, app.guy)
	app.girl.visible = true
	app.girl.point(false)
	app.girl.mood("angry")
	app.girl.show_hands(false)
	app.guy.pose = "smug"
	cam_pos = SIDE_POS
	cam_at = SIDE_AT
	cam_goal = SIDE_POS
	cam_goal_at = SIDE_AT
	app.ui.show_hud(data)
	_next_line()

func stop() -> void:
	state = "idle"
	pointer = {}

# ---------- flow ----------
func _next_line() -> void:
	intro_i += 1
	if intro_i >= data.intro.size():
		begin_fight()
		return
	var line: Dictionary = data.intro[intro_i]
	intro_t = minf(1.9, T.INTRO_MAX / data.intro.size())
	app.ui.say(line.who, line.text, intro_t + 0.1)
	app.sfx.play("pop", -4.0, 1.3 if line.who == "girl" else 0.8)
	app.guy.pose = "phone" if line.who == "girl" else "smug"

func begin_fight() -> void:
	if state != "intro":
		return
	state = "fight"
	app.ui.hush()
	app.ui.fight_mode()
	app.guy.pose = "idle"
	app.girl.visible = false
	app.girl.show_hands(true)
	cam_goal = FP_POS
	cam_goal_at = FP_AT

func press_special() -> void:
	if state != "fight" or bar < 100.0:
		return
	state = "special"
	special_used = true
	pointer = {}
	app.girl.charge(0.0)
	app.girl.follow(app.camera, null)
	app.guy.release(Vector3.ZERO)
	app.guy.reset()
	for p in app.props.items:
		if p.state == "held":
			app.props.drop(p)
	app.girl.visible = true
	app.girl.point(true)
	app.girl.mood("happy")
	app.girl.show_hands(false)
	cam_goal = WIDE_POS
	cam_goal_at = WIDE_AT
	app.ui.hush()
	var names: Array = data.special
	app.ui.special_mode(Specials.LIST[names[0]].name if names.size() == 1 else "EVERYTHING!")
	app.sfx.play("fanfare", 0.0, 1.0)
	app.specials.start(names)
	for n in names:
		_record("special_" + n)
	end_delay = 0.9

func finish() -> void:
	state = "end"
	pointer = {}
	app.girl.charge(0.0)
	app.girl.follow(app.camera, null)
	app.guy.release(Vector3.ZERO)
	app.specials.clear()
	app.room.repair_wall()
	app.guy.reset()
	app.guy.set_face("fake_sorry")
	app.guy.pose = "shrug"
	app.girl.visible = true
	app.girl.point(false)
	app.girl.mood("happy")
	app.girl.show_hands(false)
	cam_goal = Vector3(0.15, 1.55, 4.3)
	cam_goal_at = Vector3(-0.1, 0.62, 0)
	stars_won = 0
	for i in 3:
		if bar >= T.STARS_AT[i] and (i < 2 or special_used):
			stars_won = i + 1
	app.save.record_stars(data.id, stars_won)
	var titles: Array = data.end_titles
	app.ui.hush()
	app.ui.show_end({
		"percent": int(round(bar)), "stars": stars_won, "hits": found.size(), "new": found_new,
		"combos": combos_new, "title": titles[mini(stars_won, titles.size() - 1)],
		"scene": data.title})
	app.sfx.play("fanfare" if stars_won > 0 else "moo", -3.0, 1.0)

func process(delta: float, dt: float) -> void:
	clock += delta
	retort_cool -= delta
	cam_pos = cam_pos.lerp(cam_goal, minf(1.0, delta * 6.0))
	cam_at = cam_at.lerp(cam_goal_at, minf(1.0, delta * 6.0))
	match state:
		"intro":
			intro_t -= delta
			if intro_t <= 0.0 or clock >= T.INTRO_MAX:
				if clock >= T.INTRO_MAX:
					begin_fight()
				else:
					_next_line()
		"fight":
			_process_pointer()
			if time_left > 0.0:
				time_left = maxf(0.0, time_left - delta)
			elif bar >= 100.0:
				wait_special += delta
				if wait_special > 5.0:
					press_special()
			elif pointer.is_empty():
				finish()
			app.ui.set_status(bar, time_left, bar >= 100.0)
		"special":
			if not app.specials.busy():
				end_delay -= dt if dt > 0.0 else 0.0
				if end_delay <= 0.0:
					finish()

# ---------- fingers ----------
func _ray(p: Vector2) -> Array:
	return [app.camera.project_ray_origin(p), app.camera.project_ray_normal(p)]

# A point under the finger at a given distance in front of the camera.
func _at_depth(p: Vector2, depth: float) -> Vector3:
	var r := _ray(p)
	var fwd: Vector3 = -app.camera.global_transform.basis.z
	return r[0] + r[1] * (depth / maxf(0.2, r[1].dot(fwd)))

func _k() -> float:
	return 720.0 / maxf(1.0, minf(app.screen_size().x, app.screen_size().y * 0.5625))

func pointer_down(p: Vector2) -> void:
	if state == "intro":
		app.sfx.play("pop", -8.0)
		if clock > 0.25:
			begin_fight()
		return
	if state != "fight":
		return
	var r := _ray(p)
	var hit: Dictionary = app.guy.pick(r[0], r[1])
	var prop: Dictionary = app.props.pick(r[0], r[1])
	if not hit.is_empty() and not prop.is_empty():
		if r[0].distance_to(prop.pos) < r[0].distance_to(hit.point):
			hit = {}
		else:
			prop = {}
	pointer = {"start": p, "pos": p, "t": clock, "hit": hit, "prop": prop, "mode": "press", "trail": [[clock, p]], "done": false}

func pointer_move(p: Vector2) -> void:
	if pointer.is_empty() or state != "fight":
		return
	pointer.pos = p
	pointer.trail.append([clock, p])
	while pointer.trail.size() > 2 and clock - pointer.trail[0][0] > 0.12:
		pointer.trail.pop_front()
	var far: float = (p - pointer.start).length() * _k()
	var held: float = clock - pointer.t
	if pointer.mode == "press":
		if not pointer.prop.is_empty() and far > 14.0:
			pointer.mode = "carry"
			app.sfx.play("whoosh", -10.0, 1.6)
		elif not pointer.hit.is_empty() and held >= T.GRAB_HOLD and far > 18.0:
			pointer.mode = "grab"
			pointer.depth = -app.camera.to_local(pointer.hit.point).z
			app.girl.charge(0.0)
			app.guy.grab(pointer.hit.point)
			app.sfx.play("grunt")
		elif pointer.prop.is_empty() and far > T.SWIPE_PIXELS:
			pointer.mode = "swipe"
			app.girl.charge(0.0)
			app.sfx.play("whoosh", -6.0)
	if pointer.mode == "swipe" and not pointer.done:
		# check along the path so fast swipes are not missed
		var from: Vector2 = pointer.trail[maxi(0, pointer.trail.size() - 2)][1]
		var hit: Dictionary = pointer.hit
		for i in 6:
			if not hit.is_empty():
				break
			var r := _ray(from.lerp(p, i / 5.0))
			hit = app.guy.pick(r[0], r[1])
		if not hit.is_empty() and far > T.SWIPE_PIXELS:
			pointer.done = true
			_swipe(hit, (p - pointer.start).normalized())

func pointer_up(p: Vector2) -> void:
	if pointer.is_empty():
		return
	pointer_move(p)
	var d := pointer
	pointer = {}
	app.girl.charge(0.0)
	app.girl.follow(app.camera, null)
	if state != "fight":
		return
	var vel := Vector2.ZERO      # finger speed, pixels per second at 720 wide
	var first: Array = d.trail[0]
	if clock - first[0] > 0.008:
		vel = (p - first[1]) / (clock - first[0]) * _k()
	match d.mode:
		"carry":
			_throw(d.prop, p, vel)
		"grab":
			_fling(d, vel)
		"press":
			if not d.prop.is_empty():
				if d.prop.state == "rest":
					d.prop.state = "loose"
					d.prop.timer = 1.6
					d.prop.vel = Vector3(0, 1.8, 0)
					app.sfx.play("pop")
					app.ui.hint("Drag it and flick up to throw")
			elif not d.hit.is_empty():
				if clock - d.t >= T.CHARGE_HOLD:
					_punch(d.hit, clampf((clock - d.t) / 1.0, 0.6, 1.0))
				else:
					_slap(d.hit)
			else:
				app.sfx.play("whoosh", -10.0, 1.3)

func _process_pointer() -> void:
	if pointer.is_empty():
		return
	var held: float = clock - pointer.t
	if pointer.mode == "press" and not pointer.hit.is_empty():
		if held > T.GRAB_HOLD:
			app.girl.charge(clampf((held - T.GRAB_HOLD) / (T.CHARGE_HOLD - T.GRAB_HOLD), 0.05, 1.0))
		if held >= T.CHARGE_HOLD and not pointer.has("ready"):
			pointer.ready = true
			app.sfx.play("ding", -6.0, 1.2)
			app.ui.pop(pointer.pos, "", Color("fff6a8"), 45.0)
	elif pointer.mode == "carry":
		var at := _at_depth(pointer.pos, 1.7)
		app.props.hold(pointer.prop, at)
		app.girl.follow(app.camera, at)
	elif pointer.mode == "grab":
		var at := _at_depth(pointer.pos, pointer.depth)
		app.guy.held_to = at
		app.girl.follow(app.camera, at)

# ---------- hits ----------
func _slap(hit: Dictionary) -> void:
	var side := signf(hit.point.x - app.guy.center().x + 0.001)
	app.guy.wobble(hit.point, Vector3(-side * 1.4, 0.4, -2.2))
	app.girl.act("slap", app.camera, hit.point)
	app.guy.set_face("shocked" if hit.zone != "foot" else "smug", 0.7)
	_land(hit, "slap_" + hit.zone, "slap", 0.35, "slap", "SLAP!")

func _swipe(hit: Dictionary, dir: Vector2) -> void:
	var name := ""
	if absf(dir.x) > absf(dir.y):
		name = "right" if dir.x > 0 else "left"
	else:
		name = "down" if dir.y > 0 else "up"
	app.guy.knock(hit.point, Vector3(dir.x * 4.2, -dir.y * 4.0 + 1.3, -1.2))
	app.girl.act("swipe", app.camera, hit.point, dir)
	app.guy.set_face("squashed" if name == "down" else "shocked", 1.0)
	_land(hit, "swipe_" + name, "swipe", 0.75, "thwack", "WHAM!")

func _punch(hit: Dictionary, level: float) -> void:
	var zone := "body"
	if hit.zone == "head":
		zone = "head"
	elif hit.zone in ["leg", "foot"]:
		zone = "legs"
	app.guy.knock(hit.point, Vector3((hit.point.x - app.guy.center().x) * 3.0, 3.2 * level, -5.0 * level))
	app.girl.act("punch", app.camera, hit.point)
	app.guy.set_face("squashed", 1.0)
	_land(hit, "punch_" + zone, "punch", 0.75 + 0.25 * level, "punch", "KAPOW!")

func _fling(d: Dictionary, vel: Vector2) -> void:
	var depth: float = d.depth
	var basis: Basis = app.camera.global_transform.basis
	# screen speed to world speed at that distance
	var scale: float = depth * 0.728 / 720.0
	var world: Vector3 = basis.x * vel.x * scale - basis.y * vel.y * scale
	world *= 1.5
	if vel.y < -600.0:
		world.z -= 0.8
	app.guy.release(world)
	if vel.length() < 380.0:
		return
	var name := ""
	if absf(vel.x) > absf(vel.y):
		name = "right" if vel.x > 0 else "left"
	else:
		name = "down" if vel.y > 0 else "up"
	app.guy.set_face("shocked", 1.0)
	app.sfx.play("whoosh", 2.0, 0.8)
	var strength := clampf(vel.length() / 2200.0, 0.4, 1.0)
	_land({"zone": d.hit.zone, "part": d.hit.part, "point": app.guy.center()}, "fling_" + name, "fling", strength, "boing", "YEET!")

func _throw(prop: Dictionary, p: Vector2, vel: Vector2) -> void:
	var from: Vector3 = prop.pos
	var v := Vector3.ZERO
	if vel.y < -350.0 and absf(vel.x) < -vel.y * 1.3:
		# aim help: an upward flick goes to him, leaning the way you flicked
		var aim: Vector3 = app.guy.center() + Vector3(clampf(vel.x / -vel.y, -0.9, 0.9) * 0.55, clampf((-vel.y - 1400.0) / 4000.0, -0.3, 0.4), 0)
		var flight := 0.34
		v = (aim - from) / flight
		v.y += 0.5 * T.GRAVITY * flight
	elif vel.length() > 350.0:
		var basis: Basis = app.camera.global_transform.basis
		v = (basis.x * vel.x - basis.y * vel.y) * 0.0022 - basis.z * 1.5
	else:
		app.props.drop(prop)
		return
	app.props.throw(prop, v.limit_length(11.0))
	app.girl.act("throw", app.camera, from + v * 0.04)
	app.sfx.play("whoosh", -4.0, 1.1)

# Called by props when something lands on him (or breaks on the floor).
func prop_landed(info: Dictionary) -> void:
	var prop: Dictionary = info.prop
	var kind: String = prop.kind
	var spec: Dictionary = prop.spec
	var at: Vector3 = prop.pos
	var on_him: bool = not info.hit.is_empty()
	app.sfx.play(spec.sound, 0.0 if on_him else -6.0)
	match kind:
		"flower_pot":
			app.fx.burst(at, Color("d8693f"), 9, 2.2, 0.06)
			app.fx.burst(at, Color("5b3a2a"), 9, 1.8, 0.04)
			app.props.shatter(prop)
		"watermelon":
			app.fx.burst(at, Color("ff5566"), 18, 2.5, 0.045)
			app.props.shatter(prop)
		"pillow":
			app.fx.burst(at, Color("fffaf0"), 14, 1.3, 0.035, 1.2, 1.2)
		"newspaper":
			app.fx.burst(at, Color("efe9da"), 10, 1.4, 0.07, 1.5, 1.1)
		"water_bucket":
			app.fx.burst(at, Color("7fd4ff"), 26, 2.8, 0.04)
			if on_him:
				app.guy.tint(Color(0.2, 0.55, 1.0, 0.4), 4.0)
	if not on_him or state != "fight":
		return
	var hit: Dictionary = info.hit
	var power: float = spec.power
	var v: Vector3 = info.vel
	var push := v.limit_length(6.0) * clampf(spec.mass * 0.55, 0.2, 1.1)
	if power >= T.STRONG_HIT:
		app.guy.knock(hit.point, push + Vector3(0, 1.5, 0))
	else:
		app.guy.wobble(hit.point, push)
	var words := {"slipper": "THWAP!", "pillow": "POOF!", "frying_pan": "BONG!", "flower_pot": "CRACK!",
		"watermelon": "SPLAT!", "chair": "CRASH!", "newspaper": "FWAP!", "water_bucket": "SPLOOSH!"}
	app.guy.set_face("squashed" if power >= T.STRONG_HIT else "shocked", 1.0)
	_land(hit, "throw_" + kind, "throw", power, "", words[kind])

# Effects and score shared by every kind of hit.
func _land(hit: Dictionary, id: String, kind: String, strength: float, sound: String, word: String) -> void:
	app.fx.hit(strength)
	app.guy.squash(hit.part, T.SQUASH_STRONG if strength >= T.STRONG_HIT else T.SQUASH_LIGHT)
	if sound != "":
		app.sfx.play(sound)
	if strength >= T.STRONG_HIT:
		app.sfx.play("grunt", -4.0)
	var screen: Vector2 = app.camera.unproject_position(hit.point)
	app.ui.pop(screen, word, Color("ff8a3d") if strength >= T.STRONG_HIT else Color("ffd23f"), 60.0 + 45.0 * strength)
	app.fx.burst(hit.point + Vector3(0, 0, 0.15), Color("fff6a8"), 4 + int(strength * 6), 1.8, 0.022)
	_score(id, kind)

func _record(id: String) -> void:
	if not id in found:
		found.append(id)
	if not app.save.data.hits.has(id):
		found_new += 1
	app.save.data.hits[id] = int(app.save.data.hits.get(id, 0)) + 1

func _score(id: String, kind: String) -> void:
	var n: int = counts.get(id, 0)
	counts[id] = n + 1
	var points: float = T.POINTS[kind] * T.REPEAT_SCALE[mini(n, T.REPEAT_SCALE.size() - 1)]
	_record(id)
	# three different hits close together
	recent = recent.filter(func(h): return clock - h[1] <= T.COMBO_WINDOW and h[0] != id)
	recent.append([id, clock])
	if recent.size() >= 3:
		points += T.COMBO_BONUS
		recent = []
		app.sfx.play("combo", -2.0, 1.0)
		app.ui.banner("COMBO!", Color("ff5a7a"))
	history.append([id, clock])
	for c in app.combos:
		if Hitbook.completed(c, history, T.COMBO_WINDOW) and not c.id in combos_new:
			if not app.save.data.combos.has(c.id):
				app.save.data.combos[c.id] = true
				combos_new.append(c.id)
				app.ui.banner("SECRET: " + c.name, Color("8f6bff"))
				app.sfx.play("fanfare", -4.0, 1.2)
	var was := bar
	bar = minf(100.0, bar + points)
	if was < 100.0 and bar >= 100.0:
		app.sfx.play("ding", 2.0, 1.0)

# He is back on his feet: say something silly.
func got_up() -> void:
	if state != "fight" or retort_cool > 0.0:
		return
	retort_cool = 2.5
	var list: Array = data.retorts
	var i := randi() % list.size()
	if i == last_retort:
		i = (i + 1) % list.size()
	last_retort = i
	app.ui.say("guy", list[i], 1.8)
