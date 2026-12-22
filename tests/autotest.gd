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
	await frames(3)

func _run() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.json"))
	app = load("res://main.tscn").instantiate()
	root.add_child(app)
	await frames(3)
	check(app.scenes.size() == 10, "expected 10 scenes, got %d" % app.scenes.size())
	app.show_menu()
	await frames(3)
	for scene in app.scenes:
		check(scene.error == "", "scene broken: " + str(scene.error))
		if scene.error == "":
			await play(scene)
	await test_broken()
	await test_save()
	app.ui.show_book()
	await frames(3)
	app.sfx.stop_all()
	app.queue_free()
	await frames(5)
	if failures.is_empty():
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("%d TESTS FAILED" % failures.size())
		quit(1)

func play(scene: Dictionary) -> void:
	var id: String = scene.id
	app.play_scene(scene)
	await frames(10)
	check(app.game.state == "intro", id + ": no intro")
	var waited := 0
	while app.game.state == "intro" and waited < 420:
		waited += 1
		await process_frame
	check(app.game.state == "fight" and waited <= 370, id + ": intro too long or stuck")
	await frames(40)
	var g: Node = app.game
	# tap, swipe, charged punch, grab-fling on him
	await stand()
	var head := on_screen(app.guy.pos[app.guy.HEAD])
	await drag(head, head, 2, 1)
	check("slap_head" in g.found, id + ": head tap did not register " + str(g.found))
	await stand()
	var belly := on_screen(app.guy.pos[app.guy.PELVIS].lerp(app.guy.pos[app.guy.CHEST], 0.5))
	await drag(belly + Vector2(-220, 0), belly + Vector2(220, 0), 0, 5)
	check("swipe_right" in g.found, id + ": swipe did not register " + str(g.found))
	await stand()
	var chest := on_screen(app.guy.pos[app.guy.CHEST])
	await drag(chest, chest, 40, 1)
	check("punch_body" in g.found, id + ": charged punch did not register " + str(g.found))
	await stand()
	chest = on_screen(app.guy.pos[app.guy.CHEST])
	await drag(chest, chest + Vector2(0, -420), 18, 6)
	check("fling_up" in g.found, id + ": fling did not register " + str(g.found))
	await frames(150)
	check(app.guy.state == "stand", id + ": not back up in time")
	# throw every prop
	for p in app.props.items.duplicate():
		if g.state != "fight" or p.kind == "watermelon_split":
			continue
		await stand()
		if p.state != "rest":
			app.props._home(p)
		var at := on_screen(p.pos)
		await drag(at, at + Vector2((360 - at.x) * 0.4, -430), 3, 5)
		await frames(45)
		check(("throw_" + p.kind) in g.found, id + ": throwing %s missed" % p.kind)
		check(app.props.loose_count() <= 12, id + ": too many loose objects")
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

func test_broken() -> void:
	var path := "user://broken.json"
	for text in ["{ \"id\": \"x\", ", "[1,2]", "{\"id\":\"x\",\"title\":\"t\",\"goof\":\"g\",\"order\":1,\"intro\":[{\"who\":\"guy\",\"text\":\"hi\"}],\"retorts\":[\"a\"],\"props\":[\"anvil\"],\"special\":[\"buffalo\"],\"end_titles\":[\"a\"]}"]:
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
