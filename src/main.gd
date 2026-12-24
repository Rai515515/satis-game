# Builds the 3D world once and moves between screens.
extends Node3D

const Room := preload("res://src/room.gd")
const Guy := preload("res://src/guy.gd")
const Girl := preload("res://src/girl.gd")
const Props := preload("res://src/props.gd")
const Fx := preload("res://src/fx.gd")
const Sfx := preload("res://src/sfx.gd")
const Specials := preload("res://src/more_specials.gd")
const Moves := preload("res://src/more_moves.gd")
const Twists := preload("res://src/more_twists.gd")
const Music := preload("res://src/music.gd")
const Ui := preload("res://src/ui.gd")
const Game := preload("res://src/game.gd")
const Save := preload("res://src/save.gd")
const SceneData := preload("res://src/scene_data.gd")
const Hitbook := preload("res://src/hitbook.gd")
const Share := preload("res://src/share.gd")

var camera: Camera3D
var env: Environment
var sun: DirectionalLight3D
var room: Node3D
var guy: Node3D
var girl: Node3D
var props: Node3D
var fx: Node3D
var sfx: Node
var specials: Node3D
var moves: Node3D
var twists: Node3D
var music: Node
var ui: CanvasLayer
var game: Node
var save := Save.new()
var scenes: Array = []
var combos: Array = []
var current: Dictionary = {}
var web := false
var screen_name := "start"
var _was_down := false
var _fall_speed := 0.0
var _last_pelvis_y := 0.0
var _probe := 0.0

func _ready() -> void:
	web = OS.has_feature("web")
	save.load_save()
	scenes = SceneData.load_all()
	combos = Hitbook.combos()
	_build_world()
	get_viewport().size_changed.connect(_fit)
	_fit()
	show_start()
	var scene_id := _url_param("scene")
	for s in scenes:
		if s.id == scene_id and s.error == "":
			play_scene(s)
			# screenshot helper, only on a developer's own machine
			if _url_param("full") == "1" and str(JavaScriptBridge.eval("location.hostname", true)) in ["localhost", "127.0.0.1"]:
				game.bar = 100.0

func _url_param(key: String) -> String:
	if not web:
		return ""
	var v = JavaScriptBridge.eval("new URLSearchParams(location.search).get('%s') || ''" % key, true)
	return str(v) if v != null else ""

func _build_world() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff0e4")
	env.ambient_light_energy = 0.62
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 28, 0)
	sun.light_color = Color("fff0d8")
	sun.light_energy = 0.72
	sun.shadow_enabled = false
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-15, -60, 0)
	fill.light_color = Color("c8d8ff")
	fill.light_energy = 0.18
	add_child(fill)
	camera = Camera3D.new()
	camera.near = 0.05
	camera.far = 40.0
	add_child(camera)
	camera.current = true
	room = Room.new()
	add_child(room)
	room.build({})
	guy = Guy.new()
	add_child(guy)
	girl = Girl.new()
	add_child(girl)
	girl.position = Vector3(-0.98, 0, 0.4)
	girl.rotation.y = 0.55
	girl.build_hands(camera)
	girl.show_hands(false)
	props = Props.new()
	add_child(props)
	fx = Fx.new()
	add_child(fx)
	fx.reduced_shake = save.data.reduced_shake
	sfx = Sfx.new()
	add_child(sfx)
	sfx.enabled = save.data.sound
	specials = Specials.new()
	add_child(specials)
	specials.setup(guy, room, fx, sfx)
	moves = Moves.new()
	moves.app = self
	add_child(moves)
	twists = Twists.new()
	twists.app = self
	add_child(twists)
	music = Music.new()
	music.app = self
	add_child(music)
	ui = Ui.new()
	ui.app = self
	add_child(ui)
	game = Game.new()
	game.app = self
	add_child(game)
	props.landed.connect(game.prop_landed)

func screen_size() -> Vector2:
	return get_viewport().get_visible_rect().size

# Keep the same view on tall phones, wide phones and desktops.
func _fit() -> void:
	var s := screen_size()
	var window := get_window().size
	get_viewport().scaling_3d_scale = clampf(800.0 / maxf(1.0, minf(window.x, window.y)), 0.65, 1.0)
	if s.x / maxf(1.0, s.y) <= 0.5626:
		camera.keep_aspect = Camera3D.KEEP_WIDTH
		camera.fov = 40.0
	else:
		camera.keep_aspect = Camera3D.KEEP_HEIGHT
		camera.fov = 65.8

func reset_world(data: Dictionary) -> void:
	specials.clear()
	moves.clear()
	twists.stop()
	fx.clear()
	guy.clean_up()
	room.queue_free()
	room = Room.new()
	add_child(room)
	move_child(room, 0)
	room.build(data)
	specials.room = room
	env.background_color = Color(str(data.get("theme", {}).get("wall", "ffd59a")))

func _idle_world() -> void:
	game.stop()
	specials.clear()
	moves.clear()
	twists.stop()
	music.stop()
	fx.clear()
	props.clear()
	room.repair_wall()
	guy.clean_up()
	guy.look = Vector3(0, 1.7, 3.5)
	guy.pose = "smug"
	girl.visible = true
	girl.mood("angry")
	girl.play("idle")
	girl.show_hands(false)
	env.background_color = Color("ffd59a")
	game.cam_pos = game.SIDE_POS
	game.cam_at = game.SIDE_AT
	game.cam_goal = game.SIDE_POS
	game.cam_goal_at = game.SIDE_AT

func show_start() -> void:
	screen_name = "start"
	_idle_world()
	ui.show_start()

func show_menu() -> void:
	screen_name = "menu"
	sfx.play("tap")
	_idle_world()
	ui.show_menu(scenes)

func play_scene(scene: Dictionary) -> void:
	sfx.play("tap")
	if scene.error != "":
		screen_name = "error"
		ui.show_error(scene.error)
		return
	screen_name = "play"
	current = scene
	ui.chapter = clampi(int(scene.order - 1) / 10, 0, 2)
	game.start(scene)

func replay() -> void:
	play_scene(current)

func next_scene() -> void:
	var good := scenes.filter(func(s): return s.error == "")
	var i := good.find(current)
	if i >= 0 and i + 1 < good.size():
		play_scene(good[i + 1])
	else:
		show_menu()

func toggle(key: String) -> void:
	save.data[key] = not save.data[key]
	save.write()
	sfx.enabled = save.data.sound
	if not (save.data.sound and save.data.music):
		music.hush()
	fx.reduced_shake = save.data.reduced_shake
	sfx.play("tap")

func share_card(r: Dictionary) -> void:
	var image: Image = null
	if DisplayServer.get_name() != "headless":
		image = get_viewport().get_texture().get_image()
	var text := "I got %d%% satisfaction and %d stars in Satisfaction!" % [r.percent, r.stars]
	ui.toast(Share.share(image, text))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			game.pointer_down(event.position)
		else:
			game.pointer_up(event.position)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		game.pointer_move(event.position)

func _notification(what: int) -> void:
	# a finger lifted outside the window must not stay "down"
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and game != null and not game.pointer.is_empty():
		game.pointer_up(game.pointer.pos)

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	var dt: float = fx.advance(delta)
	game.process(delta, dt)
	if dt > 0.0:
		moves.step(dt)
		guy.step(dt)
		props.step(dt)
		specials.step(dt)
		fx.step(dt)
		room.step(dt)
		_watch_guy(dt)
	girl.step(dt if dt > 0.0 else 0.0)
	camera.position = game.cam_pos
	camera.look_at(game.cam_at)
	camera.position += camera.global_transform.basis * fx.shake_offset()
	ui.step(delta)
	music.step(delta, game.furious > 0.0 or game.state == "special")
	if web:
		_publish(delta)

# Thud when he lands, a silly line when he is back up.
func _watch_guy(dt: float) -> void:
	var y: float = guy.pos[0].y
	var speed := (_last_pelvis_y - y) / dt
	if _fall_speed > 2.2 and speed < 0.5 and y < 0.5 and not guy.captured:
		sfx.play("punch", -4.0, 0.8)
		fx.trauma = minf(1.0, fx.trauma + 0.3)
		fx.burst(Vector3(guy.pos[0].x, 0.05, guy.pos[0].z), Color("f5e1c0"), 6, 1.0, 0.04, 2.0, 0.5)
	_fall_speed = speed
	_last_pelvis_y = y
	var down: bool = guy.state != "stand"
	if _was_down and not down:
		game.got_up()
	_was_down = down

# Lets the browser tests see what is happening.
func _publish(delta: float) -> void:
	_probe -= delta
	if _probe > 0.0:
		return
	_probe = 0.25
	var info := {"screen": screen_name, "state": game.state, "bar": game.bar, "scene": current.get("id", ""),
		"fps": Engine.get_frames_per_second(), "sound": save.data.sound, "stars": save.data.stars,
		"draws": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)}
	JavaScriptBridge.eval("window.__satis = %s;" % JSON.stringify(info), true)
