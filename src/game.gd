# One round: intro, 30 s of free hitting with scene moves and a twist, the special, the end card.
extends Node

const T := preload("res://src/tuning.gd")
const Hitbook := preload("res://src/hitbook.gd")
const Specials := preload("res://src/specials.gd")
const Props := preload("res://src/props.gd")

const FP_POS := Vector3(0, 1.62, 3.05)
const FP_AT := Vector3(0, 1.18, 0)
const SIDE_POS := Vector3(-0.25, 1.75, 3.9)
const SIDE_AT := Vector3(-0.35, 1.42, 0)
const WIDE_POS := Vector3(-0.1, 1.95, 4.5)
const WIDE_AT := Vector3(-0.15, 1.45, -0.2)

# how each thing sits on him: part, turn, place, size
const WEAR := {
	"spaghetti": ["head", Vector3(PI, 0, 0.1), Vector3(0, 0.78, 0.02), 2.3],
	"traffic_cone": ["head", Vector3(-0.08, 0, 0.16), Vector3(0.03, 0.98, 0), 1.7],
	"neck_pillow": ["chest", Vector3(-1.45, 0, 0), Vector3(0, 0.25, 0.04), 1.5],
	"shopping_basket": ["head", Vector3(PI, 0, 0.12), Vector3(0, 0.7, 0), 1.9],
	"helmet": ["head", Vector3(-0.05, 0, 0.05), Vector3(0, 0.4, 0.0), 2.45],
	"flower_garland": ["chest", Vector3(-0.25, 0, 0), Vector3(0, 0.08, 0.16), 1.25],
	"turban": ["head", Vector3(-0.08, 0, 0.08), Vector3(0, 0.68, 0.0), 2.4],
	"candy_floss": ["head", Vector3(PI, 0, 0.2), Vector3(0.05, 0.82, 0), 2.0],
	"headset": ["head", Vector3.ZERO, Vector3(0, 0.36, 0.0), 2.35],
	"scarf": ["chest", Vector3(0.0, 0, 0), Vector3(0, 0.13, 0.04), 1.6],
	"judge_wig": ["head", Vector3(-0.08, 0, 0.04), Vector3(0, 0.46, -0.02), 2.45],
}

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
var cool := [0.0, 0.0]           # scene buttons
var furious := 0.0
var event_done := false
var same_id := ""                # for blocking repeated slaps
var same_n := 0
var film: Array = []             # his last seconds, for the rewind
var film_t := 0.0
var last_hit := {}
var close_up := 0.0
var her_cool := 0.0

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
	cool = [0.0, 0.0]
	furious = 0.0
	event_done = false
	same_id = ""
	same_n = 0
	film = []
	last_hit = {}
	close_up = 0.0
	her_cool = 3.0
	last_retort = -1
	app.reset_world(data)
	app.props.setup(data.props, app.guy)
	app.girl.visible = true
	app.girl.play("idle")
	app.girl.mood("angry")
	app.girl.show_hands(false)
	app.guy.pose = "smug"
	app.music.start(int(data.order))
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
	app.sfx.play("talk", 0.0, 1.2 if line.who == "girl" else 0.85)
	app.guy.pose = "phone" if line.who == "girl" else "taunt"
	if line.who == "girl":
		app.girl.play("talk")
		app.girl.mood("furious" if intro_i > 0 else "angry")
	else:
		app.girl.play("eye_twitch")
		app.guy.talking = intro_t - 0.3
	app.guy.look = app.girl.position + Vector3(0, 1.7, 0) if line.who == "girl" else Vector3(0, 1.7, 3.0)

func begin_fight() -> void:
	if state != "intro":
		return
	state = "fight"
	app.ui.hush()
	app.ui.fight_mode()
	app.guy.pose = "idle"
	app.guy.talking = 0.0
	app.girl.visible = false
	app.girl.show_hands(true)
	cam_goal = FP_POS
	cam_goal_at = FP_AT
	app.twists.start(data.twist)

func press_special() -> void:
	if state != "fight" or bar < 100.0:
		return
	state = "special"
	special_used = true
	pointer = {}
	app.girl.charge(0.0)
	app.girl.follow(app.camera, null)
	_quiet()
	for p in app.props.items:
		if p.state == "held":
			app.props.drop(p)
	app.girl.visible = true
	app.girl.play("point")
	app.girl.mood("evil_smile")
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

# Stop moves and the twist, put him back on his feet.
func _quiet() -> void:
	app.moves.clear()
	app.twists.stop()
	app.ui.film(false)
	app.guy.release(Vector3.ZERO)
	app.guy.base_face = "smug"
	app.guy.reset()

func finish() -> void:
	state = "end"
	pointer = {}
	app.girl.charge(0.0)
	app.girl.follow(app.camera, null)
	_quiet()
	app.specials.clear()
	app.room.repair_wall()
	app.guy.base_face = "fake_sorry"
	app.guy.set_face("fake_sorry")
	app.guy.look = Vector3(0, 1.7, 4.0)
	app.guy.pose = "shrug"
	app.girl.visible = true
	app.girl.show_hands(false)
	cam_goal = Vector3(-0.35, 1.75, 4.7)
	cam_goal_at = Vector3(-0.38, 0.62, 0)
	stars_won = 0
	for i in 3:
		if bar >= T.STARS_AT[i] and (i < 2 or special_used):
			stars_won = i + 1
	app.girl.play("victory" if stars_won > 0 else "roll_sleeves")
	app.girl.mood("happy" if stars_won > 0 else "disgusted")
	app.music.stop()
	app.save.record_stars(data.id, stars_won)
	var titles: Array = data.end_titles
	app.ui.hush()
	app.ui.show_end({
		"percent": int(round(bar)), "stars": stars_won, "hits": found.size(), "new": found_new,
		"combos": combos_new, "title": titles[mini(stars_won, titles.size() - 1)],
		"scene": data.title})
	app.sfx.play("fanfare" if stars_won > 0 else "failbig")
	if stars_won == 3:
		app.sfx.play("applause")

func process(delta: float, dt: float) -> void:
	clock += delta
	retort_cool -= delta
	her_cool -= delta
	if close_up > 0.0:
		close_up -= delta
		if state == "fight":
			cam_goal = app.guy.center() + Vector3(0.15, 0.3, 1.7) if close_up > 0.0 else FP_POS
			cam_goal_at = app.guy.center() + Vector3(0, 0.3, 0) if close_up > 0.0 else FP_AT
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
			_process_fight(delta, dt)
			if time_left > 0.0:
				time_left = maxf(0.0, time_left - delta)
			elif bar >= 100.0:
				wait_special += delta
				if wait_special > 5.0:
					press_special()
			elif pointer.is_empty():
				finish()
			if state == "fight":
				app.ui.set_status(bar, time_left, bar >= 100.0, cool, furious)
		"special":
			if not app.specials.busy():
				end_delay -= dt if dt > 0.0 else 0.0
				if end_delay <= 0.0:
					finish()

func _process_fight(delta: float, dt: float) -> void:
	for i in 2:
		cool[i] = maxf(0.0, cool[i] - delta)
	furious = maxf(0.0, furious - delta)
	app.twists.step(dt)
	# he looks at her hand, or at whatever she is holding
	if pointer.has("prop") and pointer.mode == "carry" and not pointer.prop.is_empty():
		app.guy.look = pointer.prop.pos
	elif not pointer.is_empty():
		app.guy.look = _at_depth(pointer.pos, 1.6)
	else:
		app.guy.look = app.guy.look.lerp(Vector3(sin(clock * 0.7) * 0.8, 1.7, 3.0), minf(1.0, delta * 3.0))
	film_t -= dt
	if film_t <= 0.0 and dt > 0.0 and not app.guy.frozen:
		film_t = 1.0 / 30.0
		film.append(app.guy.pos.duplicate())
		if film.size() > 75:
			film.pop_front()
	# halfway he says something even worse, and she gets furious
	if not event_done and time_left <= T.FIGHT_TIME - T.EVENT_AT and app.guy.state == "stand" and not app.guy.busy() and not app.moves.running():
		event_done = true
		furious = T.FURIOUS_TIME
		app.guy.do_act("wiggle", 1.6)
		app.guy.set_face("proud", 1.6)
		taunt(data.event, 2.2)
		app.ui.banner("FURIOUS! x2", Color("ff4f4f"), 0.9)
		app.ui.flash(Color("ff4f4f"), 0.4)
		app.sfx.play("thunder", -4.0, 1.2)

func press_move(i: int) -> void:
	if state != "fight" or cool[i] > 0.0 or app.moves.running() or not app.guy.pins.is_empty():
		return
	if pointer.has("prop") and pointer.mode == "carry":
		app.props.drop(pointer.prop)
	if app.guy.held >= 0:
		app.guy.release(Vector3.ZERO)
	app.girl.charge(0.0)
	app.girl.follow(app.camera, null)
	pointer = {}
	cool[i] = T.MOVE_COOLDOWN
	app.ui.hush()
	app.moves.start(data.moves[i])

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
		app.sfx.play("tap")
		if clock > 0.25:
			begin_fight()
		return
	if state != "fight":
		return
	if app.twists.bat(p):
		pointer = {}
		return
	var r := _ray(p)
	if app.moves.drawing:
		pointer = {"start": p, "pos": p, "t": clock, "hit": {}, "prop": {}, "mode": "ink", "trail": [[clock, p]], "done": false}
		app.moves.ink(r[0], r[1])
		return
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
	if pointer.mode == "ink":
		var ir := _ray(p)
		if app.moves.drawing:
			app.moves.ink(ir[0], ir[1])
		return
	if app.twists.bat(p):
		app.guy.release(Vector3.ZERO)
		app.girl.charge(0.0)
		pointer = {}
		return
	pointer.trail.append([clock, p])
	while pointer.trail.size() > 2 and clock - pointer.trail[0][0] > 0.12:
		pointer.trail.pop_front()
	var far: float = (p - pointer.start).length() * _k()
	var held: float = clock - pointer.t
	if pointer.mode == "press":
		if not pointer.prop.is_empty() and far > 14.0:
			pointer.mode = "carry"
			app.sfx.play("whoosh", -10.0, 1.6)
		elif not pointer.hit.is_empty() and held >= T.GRAB_HOLD and far > 18.0 and not app.guy.busy():
			pointer.mode = "grab"
			pointer.depth = -app.camera.to_local(pointer.hit.point).z
			app.girl.charge(0.0)
			app.guy.grab(pointer.hit.point)
			app.sfx.play("stretch")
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
	if pointer.is_empty():
		return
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
			app.sfx.play("pop", 0.0, 1.2)
			app.ui.pop(pointer.pos, "", Color("fff6a8"), 45.0)
	elif pointer.mode == "carry":
		var at := _at_depth(pointer.pos, 1.85)
		app.props.hold(pointer.prop, at)
		app.girl.follow(app.camera, at)
	elif pointer.mode == "grab":
		var at := _at_depth(pointer.pos, pointer.depth)
		app.guy.held_to = at
		app.girl.follow(app.camera, at)

# ---------- hits ----------
# Remember how hard he was hit, for the replay button.
func _knock(point: Vector3, vel: Vector3) -> void:
	last_hit = {"point": point, "vel": vel}
	app.guy.knock(point, vel)

func _slap(hit: Dictionary) -> void:
	if app.twists.avoids("slap", hit):
		app.girl.act("slap", app.camera, hit.point)
		return
	var id: String = "slap_" + hit.zone
	same_n = same_n + 1 if id == same_id else 1
	same_id = id
	app.girl.act("slap", app.camera, hit.point)
	if same_n >= T.BLOCK_AFTER and app.guy.state == "stand" and not app.guy.busy():
		# boring: he saw that one coming
		same_n = 0
		app.guy.do_act("block", 0.7)
		app.guy.set_face("proud", 0.9)
		app.sfx.play("wood", -2.0, 1.3)
		app.ui.pop(app.camera.unproject_position(hit.point), "BLOCKED!", Color("cbd6e6"), 70.0)
		taunt("Same slap? Try harder!")
		return
	var side := signf(hit.point.x - app.guy.center().x + 0.001)
	app.guy.wobble(hit.point, Vector3(-side * 2.2, 0.3, -2.4))
	var react: String = {"head": "flinch", "chest": "flinch", "belly": "clutch_belly", "hips": "clutch_belly", "arm": "flinch",
		"hand": "scared", "leg": "hop", "foot": "hop"}[hit.zone]
	app.guy.do_act(react, 0.9 if react in ["hop", "clutch_belly"] else 0.45)
	app.guy.set_face("pain_funny" if hit.zone in ["head", "belly", "foot", "leg"] else "shocked", 0.7)
	_land(hit, id, "slap", 0.35, "slap", ["SLAP!", "THWAP!", "SMACK!", "PAAT!"][randi() % 4])

func _swipe(hit: Dictionary, dir: Vector2) -> void:
	if app.twists.avoids("swipe", hit):
		app.girl.act("swipe", app.camera, hit.point, dir)
		return
	var name := ""
	if absf(dir.x) > absf(dir.y):
		name = "right" if dir.x > 0 else "left"
	else:
		name = "down" if dir.y > 0 else "up"
	same_n = 0
	_knock(hit.point, Vector3(dir.x * 4.6, -dir.y * 4.2 + 1.4, -1.3))
	app.girl.act("swipe", app.camera, hit.point, dir)
	app.guy.set_face("squashed" if name == "down" else "shocked", 1.0)
	_land(hit, "swipe_" + name, "swipe", 0.75, "thwack", ["WHAM!", "THWACK!", "BAM!"][randi() % 3])

func _punch(hit: Dictionary, level: float) -> void:
	if app.twists.avoids("punch", hit):
		app.girl.act("punch", app.camera, hit.point)
		return
	var zone := "body"
	if hit.zone == "head":
		zone = "head"
	elif hit.zone in ["leg", "foot"]:
		zone = "legs"
	same_n = 0
	_knock(hit.point, Vector3((hit.point.x - app.guy.center().x) * 3.0, 3.2 * level, -5.0 * level))
	app.girl.act("punch", app.camera, hit.point)
	app.guy.set_face("squashed", 1.0)
	_land(hit, "punch_" + zone, "punch", 0.75 + 0.25 * level, "punch", ["KAPOW!", "BOOM!", "POW!"][randi() % 3])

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
	last_hit = {"point": app.guy.center(), "vel": world}
	app.guy.set_face("scared", 1.0)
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
	var color: Color = spec.color
	app.sfx.play(spec.sound, 0.0 if on_him else -8.0)
	if spec.effect in ["shatter", "melon"] or (spec.effect == "cream" and on_him):
		app.fx.burst(at, color, 16, 2.4, 0.05)
		app.props.shatter(prop)
	else:
		app.fx.burst(at, color, 9 if on_him else 4, 1.7, 0.04)
	if not on_him:
		return
	if state != "fight":
		return
	var hit: Dictionary = info.hit
	var power: float = spec.power
	var push: Vector3 = info.vel.limit_length(6.0) * clampf(spec.mass * 0.6, 0.25, 1.1)
	if not app.guy.busy():
		if power >= T.STRONG_HIT:
			_knock(hit.point, push + Vector3(0, 1.5, 0))
		else:
			app.guy.wobble(hit.point, push)
			app.guy.do_act("stagger" if power > 0.42 else "flinch", 0.6)
	app.guy.set_face("squashed" if power >= T.STRONG_HIT else "pain_funny", 1.0)
	_prop_effect(prop, hit, color)
	var line: String = data.prop_lines.get(kind, "")
	if line != "" and retort_cool < 1.2:
		taunt(line, 1.7)
	same_n = 0
	_land(hit, "throw_" + kind, "throw", power, "", spec.word)

# What each thing does to him, beyond the bump.
func _prop_effect(prop: Dictionary, hit: Dictionary, color: Color) -> void:
	var g: Node3D = app.guy
	var head: Vector3 = g.pos[g.HEAD]
	match str(prop.spec.effect):
		"ring":
			g.shake = 0.8
			g.set_face("dizzy", 1.3)
		"splash":
			app.fx.burst(prop.pos, color, 22, 2.8, 0.04)
			g.tint(Color(color, 0.42), 4.0)
		"cloud":
			app.fx.burst(head + Vector3(0, 0, 0.3), color, 20, 1.2, 0.08, -0.4, 1.0)
			g.tint(Color(color, 0.4), 2.5)
			g.set_face("dizzy", 1.2)
		"sneeze":
			app.fx.burst(head + Vector3(0, 0, 0.3), color, 18, 1.4, 0.07, -0.2, 1.0)
			app.fx.burst(head + Vector3(0, 0, 0.3), Color("e0302f"), 8, 1.4, 0.06, -0.2, 1.0)
			g.squash("head", -0.4)
			g.ruin_hair(0.5)
		"confetti":
			app.fx.confetti(head + Vector3(0, 0.2, 0.2), 26)
		"pop":
			app.sfx.play("balloon", 2.0)
			app.props.shatter(prop)
			g.set_face("scared", 1.0)
			g.do_act("scared", 0.7)
		"hot":
			g.tint(Color(1.0, 0.12, 0.05, 0.5), 2.2)
			g.do_act("flail", 1.6)
			g.set_face("shocked", 1.6)
			app.fx.burst(head + Vector3(0, 0.1, 0.35), Color("ff8a3d"), 14, 1.8, 0.06, -1.5, 0.6)
			app.sfx.play("steam", 2.0)
		"scare":
			g.set_face("scared", 1.2)
			g.ruin_hair(0.5)
			g.shake = 0.4
		"stink":
			g.tint(Color(0.45, 0.8, 0.2, 0.4), 3.0)
			g.set_face("dizzy", 1.6)
			g.do_act("stagger", 1.6)
			app.fx.burst(head + Vector3(0, -0.1, 0.35), Color("a6d84a"), 10, 0.8, 0.06, -0.8, 1.1)
		"cream":
			app.moves.cream(g, false)
		"stick":
			_stick(prop.kind)
			app.props.shatter(prop)
		"wear":
			_wear(prop.kind)
			app.props.shatter(prop)

func _model(kind: String, scl: float) -> Node3D:
	var root := Node3D.new()
	var m := preload("res://src/models.gd").make(kind)
	preload("res://src/models.gd").toon(m, 0.005)
	m.scale = Vector3.ONE * scl
	root.add_child(m)
	return root

func _stick(kind: String) -> void:
	var g: Node3D = app.guy
	match kind:
		"clothes_peg":
			app.moves.add_peg(g)
		"face_mask":
			var k := preload("res://src/mesh_kit.gd").new()
			for i in 16:
				var a := i * TAU / 16.0
				k.ball(0.075, g.face_point(cos(a) * 0.2, 0.28 + sin(a) * 0.2), Color("8ed178"), Vector3(1.1, 1.1, 0.35))
			for s in [-1.0, 1.0]:
				k.cyl(0.075, 0.075, 0.03, g.face_point(0.13 * s, 0.33) + Vector3(0, 0, 0.05), Color("4c9a3c"), Vector3(90, 0, 0))
				k.cyl(0.055, 0.055, 0.034, g.face_point(0.13 * s, 0.33) + Vector3(0, 0, 0.05), Color("c9efa8"), Vector3(90, 0, 0))
			g.wear("mask", k.commit(), "head", Transform3D.IDENTITY)
		_:
			var at: Vector3 = g.face_point(0.16, 0.42)
			g.wear(kind, _model(kind, 1.1), "head", Transform3D(Basis.from_euler(Vector3(PI / 2 - 0.3, 0.3, 0.3)), at + Vector3(0, 0, 0.02)))

func _wear(kind: String) -> void:
	var g: Node3D = app.guy
	var xf := Transform3D(Basis.from_euler(Vector3(-0.1, 0, 0.22)), Vector3(0.05, 0.93, 0.0))
	var scl := 1.5
	match kind:
		"popcorn":
			xf = Transform3D(Basis.from_euler(Vector3(PI, 0, 0.12)), Vector3(0, 0.82, 0.0))
			scl = 2.3
		"laundry_basket":
			xf = Transform3D(Basis.from_euler(Vector3(PI, 0, 0.1)), Vector3(0, 0.68, 0.0))
			scl = 1.9
		"glasses_3d":
			xf = Transform3D(Basis.from_euler(Vector3(0, 0, 0.12)), Vector3(0, 0.34, 0.24))
			scl = 3.1
	if WEAR.has(kind):
		var w: Array = WEAR[kind]      # part, turn, place, size
		g.wear("hat" if w[0] == "head" else "neck", _model(kind, w[3]), w[0], Transform3D(Basis.from_euler(w[1]), w[2]))
		return
	g.wear("hat", _model(kind, scl), "head", xf)

# A scene button's big moment.
func move_landed(type: String, strength: float, word: String, at: Vector3) -> void:
	if state != "fight":
		return
	same_n = 0
	_land({"zone": "chest", "part": "head", "point": at}, "move_" + type, "move", strength, "", word)

func twist_win(id: String, word: String, points: float) -> void:
	_record("twist_" + id)
	app.ui.banner(word, Color("22b5a5"), 0.8)
	app.sfx.play("win")
	_add(points)

# He got away with it.
func lose(points: float, word: String) -> void:
	if bar < 100.0:
		bar = maxf(0.0, bar - points)
	app.ui.banner(word, Color("9fb0c4"), 0.7)
	app.sfx.play("fail", -3.0)

func drain(points: float) -> void:
	if bar < 100.0:
		bar = maxf(0.0, bar - points)

func taunt(text: String, seconds := 1.5) -> void:
	retort_cool = seconds + 0.8
	app.guy.talking = seconds * 0.6
	app.ui.say("guy", text, seconds)

# Effects and score shared by every kind of hit.
func _land(hit: Dictionary, id: String, kind: String, strength: float, sound: String, word: String) -> void:
	var strong := strength >= T.STRONG_HIT
	app.fx.hit(strength)
	app.guy.squash(hit.part, T.SQUASH_STRONG if strong else T.SQUASH_LIGHT)
	if sound != "":
		app.sfx.play(sound)
	if strong:
		app.guy.ruin_hair(0.12)
		if hit.zone == "head" and kind != "move":
			app.guy.add_lump()
	var screen: Vector2 = app.camera.unproject_position(hit.point)
	app.ui.pop(screen, word, Color("ff8a3d") if strong else Color("ffd23f"), 60.0 + 45.0 * strength)
	app.fx.burst(hit.point + Vector3(0, 0, 0.15), Color("fff6a8"), 4 + int(strength * 6), 1.8, 0.022)
	if her_cool <= 0.0 and randf() < 0.4 and state == "fight":
		her_cool = 6.0
		app.ui.say("girl", data.her_lines[randi() % data.her_lines.size()], 1.5)
	var was := bar
	_score(id, kind, hit)
	app.twists.on_hit(kind, hit, strength)
	if strong and was < 100.0 and bar >= 100.0 and state == "fight":
		# the one that finishes the bar gets the movie treatment
		close_up = 1.1
		app.fx.slow = 0.9

func _record(id: String) -> void:
	if not id in found:
		found.append(id)
	if not app.save.data.hits.has(id):
		found_new += 1
	app.save.data.hits[id] = int(app.save.data.hits.get(id, 0)) + 1

func _score(id: String, kind: String, hit := {}) -> void:
	var n: int = counts.get(id, 0)
	counts[id] = n + 1
	var points: float = T.POINTS.get(kind, T.MOVE_POINTS) * T.REPEAT_SCALE[mini(n, T.REPEAT_SCALE.size() - 1)]
	points *= app.twists.mult(kind, hit) * (2.0 if furious > 0.0 else 1.0) * (2.0 if app.guy.frozen else 1.0)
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
				app.sfx.play("twinkle")
				app.sfx.play("win")
	_add(points)

func _add(points: float) -> void:
	var was := bar
	bar = minf(100.0, bar + points)
	if was < 100.0 and bar >= 100.0:
		app.sfx.play("ready")

# He is back on his feet: say something silly.
func got_up() -> void:
	if state != "fight" or retort_cool > 0.0 or app.moves.running() or app.twists.on:
		return
	retort_cool = 2.5
	var list: Array = data.retorts
	var i := randi() % list.size()
	if i == last_retort:
		i = (i + 1) % list.size()
	last_retort = i
	app.guy.do_act(["taunt", "shrug", "wiggle"][randi() % 3], 1.2)
	app.guy.set_face("proud", 1.2)
	taunt(list[i], 1.7)
