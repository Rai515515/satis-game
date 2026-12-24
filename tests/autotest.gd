# Plays every scene start to end with fake fingers. Run by tests/run.sh.
extends SceneTree

const SceneData := preload("res://src/scene_data.gd")
const Save := preload("res://src/save.gd")

var app: Node
var failures: Array = []

func _initialize() -> void:
	_run()

func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)
		print("FAIL: " + what)

func frames(n: int) -> void:
	for i in n:
		await process_frame

func drag(from: Vector2, to: Vector2, hold := 0, steps := 5) -> void:
	app.game.pointer_down(from)
	await frames(hold)
	for i in steps:
		app.game.pointer_move(from.lerp(to, (i + 1.0) / steps))
		await frames(1)
	app.game.pointer_up(to)

func on_screen(world: Vector3) -> Vector2:
	return app.camera.unproject_position(world)

func stand() -> void:
	app.guy.reset()
	app.fx.clear()
	app.game.close_up = 0.0
	app.game.cam_pos = app.game.FP_POS
	app.game.cam_at = app.game.FP_AT
	app.game.cam_goal = app.game.FP_POS
	app.game.cam_goal_at = app.game.FP_AT
	await frames(3)

func _run() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.json"))
	app = load("res://main.tscn").instantiate()
	root.add_child(app)
	await frames(3)
	check(app.scenes.size() == 30, "expected 30 scenes, got %d" % app.scenes.size())
	app.show_menu()
	for tab in 3:
		app.ui.screen.find_child("Tab%d" % tab, true, false).pressed.emit()
		await frames(3)
		check(app.ui.chapter == tab, "chapter tab %d does nothing" % tab)
	var only := OS.get_environment("ONLY")       # e.g. ONLY=scene11 to try one level
	for scene in app.scenes:
		check(scene.error == "", "scene broken: " + str(scene.error))
		if scene.error == "" and (only == "" or scene.id in only.split(",")):
			await play(scene)
	if only != "":
		print("%d problems" % failures.size())
		quit(1 if failures.size() else 0)
		return
	test_sounds()
	await test_every_hit()
	await test_broken()
	await test_save()
	app.ui.show_book()
	await frames(3)
	app.sfx.stop_all()
	app.music.stop()
	await frames(5)
	OS.delay_msec(300)     # let the sound thread let go
	await frames(5)
	app.queue_free()
	await frames(5)
	if failures.is_empty():
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("%d TESTS FAILED" % failures.size())
		quit(1)

func throw_prop(p: Dictionary) -> void:
	await stand()
	if p.state != "rest":
		app.props._home(p)
	var at := on_screen(p.pos)
	await drag(at, at + Vector2((app.screen_size().x * 0.5 - at.x) * 0.4, -430), 3, 5)
	await frames(45)

func play(scene: Dictionary) -> void:
	var id: String = scene.id
	app.play_scene(scene)
	await frames(10)
	check(app.game.state == "intro", id + ": no intro")
	var waited := 0
	while app.game.state == "intro" and waited < 420:
		waited += 1
		await process_frame
	check(app.game.state == "fight" and waited <= 250, id + ": intro too long or stuck")
	await frames(40)
	var g: Node = app.game
	var guy: Node = app.guy
	# plain hits first, without the scene's twist
	app.twists.stop()
	g.event_done = true
	await stand()
	var head := on_screen(guy.pos[guy.HEAD])
	await drag(head, head, 2, 1)
	check("slap_head" in g.found, id + ": head tap did not register " + str(g.found))
	await stand()
	var belly := on_screen(guy.pos[guy.PELVIS].lerp(guy.pos[guy.CHEST], 0.5))
	await drag(belly + Vector2(-220, 0), belly + Vector2(220, 0), 0, 5)
	check("swipe_right" in g.found, id + ": swipe did not register " + str(g.found))
	await stand()
	var chest := on_screen(guy.pos[guy.CHEST])
	await drag(chest, chest, 40, 1)
	check("punch_body" in g.found, id + ": charged punch did not register " + str(g.found))
	await stand()
	chest = on_screen(guy.pos[guy.CHEST])
	await drag(chest, chest + Vector2(0, -420), 18, 6)
	check("fling_up" in g.found, id + ": fling did not register " + str(g.found))
	await frames(150)
	check(guy.state == "stand", id + ": not back up in time")
	for p in app.props.items.duplicate():
		g.time_left = 30.0
		await throw_prop(p)
		check(("throw_" + p.kind) in g.found, id + ": throwing %s missed" % p.kind)
		check(app.props.loose_count() <= 12, id + ": too many loose objects")
	# both scene buttons
	for i in 2:
		g.time_left = 30.0
		g.cool = [0.0, 0.0]
		await stand()
		app.ui.move_btns[i].pressed.emit()
		check(app.moves.running(), id + ": button %d did nothing" % i)
		if scene.moves[i] == "face_draw":
			var h: Vector2 = on_screen(guy.pos[guy.HEAD] + Vector3(-0.15, 0, 0.3))
			await frames(20)
			await drag(h, h + Vector2(130, 30), 2, 20)
			check(app.moves._dot_count > 20, id + ": could not draw on him")
		waited = 0
		while app.moves.running() and waited < 500:
			waited += 1
			g.time_left = 30.0
			await process_frame
		check(("move_" + scene.moves[i]) in g.found, id + ": move %s never landed" % scene.moves[i])
		await frames(150)
		check(guy.state == "stand" and not guy.captured and not guy.frozen, id + ": stuck after " + scene.moves[i])
	await win_twist(scene)
	if scene.twist == "boss":
		for p in app.props.items.duplicate():
			if p.kind == "pan_armour":
				app.twists.stop()
				await throw_prop(p)
		check("throw_pan_armour" in g.found, id + ": cannot throw his armour")
	# he says something worse halfway
	app.twists.stop()
	await stand()
	g.event_done = false
	g.time_left = 14.0
	await frames(5)
	check(g.furious > 0.0, id + ": she never gets furious")
	g.bar = 100.0
	await frames(3)
	check(app.ui.special_btn != null and app.ui.special_btn.visible, id + ": no SPECIAL button")
	app.ui.special_btn.pressed.emit()
	await frames(5)
	check(g.state == "special", id + ": special did not start")
	waited = 0
	while g.state == "special" and waited < 1500:
		waited += 1
		await process_frame
	check(g.state == "end", id + ": no end card")
	check(g.stars_won == 3, id + ": expected 3 stars, got %d" % g.stars_won)
	await frames(30)
	print("ok  %s  hits=%d  special=%.1fs" % [id, g.found.size(), waited / 60.0])

# Play the scene's own rule with taps until it is won.
func win_twist(scene: Dictionary) -> void:
	var g: Node = app.game
	var guy: Node = app.guy
	await stand()
	app.twists.start(scene.twist)
	if int(scene.order) > 10:
		await win_new_twist(scene)
		return
	var id: String = "twist_" + scene.twist
	var spots := [guy.HEAD, guy.CHEST, guy.KN_L, guy.HA_R, guy.FT_R]
	var n := 0
	for i in 2400:
		g.time_left = 30.0
		g.bar = clampf(g.bar, 0.0, 65.0)
		if id in g.found:
			break
		await process_frame
		if i % 14 != 0:
			continue
		if app.twists.kay != null and is_instance_valid(app.twists.kay):
			var k := on_screen(app.twists.kay.global_position)
			await drag(k, k + Vector2(0, -60), 0, 2)
			continue
		if scene.twist in ["meditate", "last_slice", "spoiler", "mom_call", "k_fire"] and not app.twists.on:
			continue
		var spot: int = guy.HA_R if scene.twist == "last_slice" else spots[n % 5]
		n += 1
		var p := on_screen(guy.pos[spot])
		await drag(p, p, 1, 1)
	check(id in g.found, scene.id + ": could not win " + id)

func tap(world: Vector3) -> void:
	var p := on_screen(world)
	await drag(p, p, 1, 1)

func hit_with(kind: String, dir := Vector2(1, 0)) -> void:
	var guy: Node = app.guy
	var p := on_screen(guy.pos[guy.CHEST])
	match kind:
		"slap":
			await drag(p, p, 1, 1)
		"swipe":
			await drag(p - dir * 210, p + dir * 210, 0, 5)
		"punch":
			await drag(p, p, 40, 1)
		"throw":
			await throw_prop(app.props.items[randi() % 6])

# Levels 11 to 30: play each rule the way a person would.
func win_new_twist(scene: Dictionary) -> void:
	var g: Node = app.game
	var guy: Node = app.guy
	var tw: Node = app.twists
	var id: String = "twist_" + scene.twist
	var spots := [guy.HEAD, guy.CHEST, guy.KN_L, guy.HA_R, guy.FT_R]
	var kinds := ["slap", "throw", "swipe", "punch"]
	var n := 0
	var i := 0
	while i < 2600 and not id in g.found:
		i += 1
		g.time_left = 30.0
		g.bar = clampf(g.bar, 0.0, 65.0)
		await process_frame
		n += 1
		match scene.twist:
			"sneak", "photo", "dark", "mole", "beat":
				if tw.on and guy.state == "stand":
					await tap(guy.pos[spots[n % 5]])
					await frames(20)
			"flex":
				if tw.on:
					await hit_with("punch")
			"signs":
				if tw.on:
					var w: Vector3 = tw.WAYS[tw.way]
					await stand()
					await hit_with("swipe", Vector2(w.x, -w.y))
			"scanner":
				if tw.on and guy.state == "stand":
					await tap(guy.pos[tw.ZONE_SPOTS[tw.zone]])
					await frames(6)
			"steps":
				if guy.state == "stand" and n % 10 == 0:
					await tap(guy.pos[tw.ZONE_SPOTS[tw.order[tw.stage]]])
			"shopping":
				await stand()
				await hit_with(tw.order[0])
			"bowl":
				if tw.kay != null and is_instance_valid(tw.kay):
					var k := on_screen(tw.kay.global_position)
					await drag(k, k + Vector2(0, -60), 0, 2)
			"email":
				if is_instance_valid(tw.sent):
					await tap(tw.sent.global_position)
			"quiet", "quiz":
				var ok: bool = tw.stage == 0 and (scene.twist == "quiet" or tw.on)
				if ok and guy.state == "stand" and n % 10 == 0:
					await tap(guy.pos[spots[int(n / 10.0) % 5]])
			"fetch":
				await throw_prop(app.props.items[n % 6])
			"auction":
				if tw.stage == 3:
					await tap(guy.pos[guy.HEAD])
			"ice":
				if tw.on:
					await hit_with("swipe")
				elif n % 14 == 0:
					await tap(guy.pos[spots[int(n / 14.0) % 5]])
			"lives", "fever":
				if n % 12 == 0:
					await stand()
					await tap(guy.pos[spots[int(n / 12.0) % 5]])
			"trial":
				await stand()
				await hit_with(kinds[n % 4])
	check(id in g.found, scene.id + ": could not win " + id)

# Every Hit Book entry and secret combo must be possible with fingers.
func test_every_hit() -> void:
	app.play_scene(app.scenes[0])
	await frames(30)
	app.game.pointer_down(Vector2(360, 900))
	await frames(10)
	app.twists.stop()
	var g: Node = app.game
	var guy: Node = app.guy
	g.event_done = true
	var at := {"head": [guy.HEAD, guy.HEAD, 0.0], "chest": [guy.CHEST, guy.NECK, 0.15], "belly": [guy.PELVIS, guy.CHEST, 0.55],
		"hips": [guy.PELVIS, guy.PELVIS, 0.0], "arm": [guy.SH_R, guy.EL_R, 0.7], "hand": [guy.HA_R, guy.HA_R, 0.0],
		"leg": [guy.HIP_R, guy.KN_R, 0.8], "foot": [guy.FT_R, guy.FT_R, 0.0]}
	for zone in at:
		g.time_left = 30.0
		await stand()
		var p: Vector2 = on_screen(guy.pos[at[zone][0]].lerp(guy.pos[at[zone][1]], at[zone][2]))
		await drag(p, p, 2, 1)
		check(("slap_" + zone) in g.found, "cannot slap " + zone + " " + str(g.found))
	for part in [["head", guy.HEAD], ["legs", guy.KN_R]]:
		await stand()
		var p: Vector2 = on_screen(guy.pos[part[1]])
		await drag(p, p, 40, 1)
		check(("punch_" + part[0]) in g.found, "cannot punch " + part[0])
	var dirs := {"left": Vector2(-1, 0), "right": Vector2(1, 0), "up": Vector2(0, -1), "down": Vector2(0, 1)}
	for d in dirs:
		g.time_left = 30.0
		await stand()
		var p := on_screen(guy.pos[guy.CHEST])
		await drag(p - dirs[d] * 210, p + dirs[d] * 210, 0, 5)
		check(("swipe_" + d) in g.found, "cannot swipe " + d)
		await stand()
		p = on_screen(guy.pos[guy.CHEST])
		await drag(p, p + dirs[d] * 320, 18, 6)
		check(("fling_" + d) in g.found, "cannot fling " + d)
	# the same slap again and again gets blocked
	var blocked := false
	for i in 3:
		await stand()
		var p := on_screen(guy.pos[guy.HEAD])
		await drag(p, p, 2, 1)
		blocked = guy.act == "block"
	check(blocked, "he never blocks a boring slap")
	# limbs must not fold the wrong way or stretch while he is thrown about
	for i in 40:
		guy.knock(guy.center(), Vector3(randf_range(-6, 6), randf_range(1, 6), randf_range(-5, 2)))
		await frames(8)
		for c in guy.BONES.size():
			var len: float = guy.pos[guy.BONES[c][0]].distance_to(guy.pos[guy.BONES[c][1]])
			check(len < guy.lengths[c] * 1.45 + 0.05, "a limb stretched to %.2f of its length" % (len / guy.lengths[c]))
	var hitbook := load("res://src/hitbook.gd")
	var all: Array = hitbook.all_hits()
	check(all.size() == 278, "expected 278 hits, got %d" % all.size())
	check(app.combos.size() == 47, "expected 47 secret combos")
	for c in app.combos:
		var history: Array = []
		for step in c.steps:
			var match_id := all.filter(func(id): return hitbook.matches(step, id))
			check(not match_id.is_empty(), c.name + " uses an unknown hit " + step)
			if not match_id.is_empty():
				history.append([match_id[0], history.size() * 1.0])
		check(hitbook.completed(c, history, 4.0), c.name + " cannot be completed")
	for id in all:
		check(app.save.data.hits.has(id), "never produced in tests: " + id)
	print("ok  %d hit types, %d combos" % [all.size(), app.combos.size()])

# Every sound named anywhere in the code must have a file.
func test_sounds() -> void:
	var find := RegEx.create_from_string("(?:sfx\\.play|_play|_boom)\\([^\\n]*?\"([a-z_]+)\"")
	var names := {}
	for f in DirAccess.get_files_at("res://src"):
		if f.ends_with(".gd"):
			for m in find.search_all(FileAccess.get_file_as_string("res://src/" + f)):
				names[m.get_string(1)] = true
	var table := preload("res://src/prop_table.gd")
	for k in table.KINDS:
		names[table.KINDS[k][4]] = true
	for n in names:
		check(ResourceLoader.exists("res://assets/sounds/%s_0.wav" % n), "no sound file for \"%s\"" % n)
	print("ok  %d sounds" % names.size())

func test_broken() -> void:
	var path := "user://broken.json"
	for text in ["{ \"id\": \"x\", ", "[1,2]", "{\"id\":\"x\",\"title\":\"t\",\"goof\":\"g\",\"order\":1,\"intro\":[{\"who\":\"guy\",\"text\":\"hi\"}],\"retorts\":[\"a\"],\"room\":\"room_yoga\",\"wall\":\"wall_break_01\",\"twist\":\"pink\",\"event\":\"e\",\"moves\":[\"mat_roll\"],\"her_lines\":[\"a\"],\"prop_lines\":{},\"props\":[\"anvil\"],\"special\":[\"buffalo\"],\"end_titles\":[\"a\"]}"]:
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string(text)
		f.close()
		var s := SceneData.load_one(path)
		check(s.error != "", "broken scene accepted: " + text)
		app.play_scene(s)
		await frames(3)
		check(app.screen_name == "error", "no error screen for broken scene")
		print("ok  broken scene -> " + s.error)

func test_save() -> void:
	app.toggle("reduced_shake")
	var again := Save.new()
	again.load_save()
	check(again.data.reduced_shake == true, "settings not saved")
	check(int(again.data.stars.get("scene01", 0)) == 3, "stars not saved")
	check(again.data.hits.has("slap_head"), "hit book not saved")
	app.toggle("reduced_shake")
	print("ok  save survives reload")
