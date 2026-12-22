# The living room. Colours come from the scene's JSON "theme".
extends Node3D

const Kit := preload("res://src/mesh_kit.gd")
const Models := preload("res://src/models.gd")

var wall_panel: Node3D
var hole: Node3D
var chunks: Array = []

func build(theme: Dictionary) -> void:
	var wall := Color(str(theme.get("wall", "ffd59a")))
	var floor_c := Color(str(theme.get("floor", "c98a55")))
	var accent := Color(str(theme.get("accent", "ff7a6b")))
	var sky := Color(str(theme.get("sky", "8fd8ff")))
	var ext := Models.external("room_living")
	if ext != null:
		add_child(ext)
	else:
		_build_own(wall, floor_c, accent, sky)
	# middle of the back wall is separate so the buffalo can break it
	wall_panel = Models.external("wall_break")
	if wall_panel == null:
		wall_panel = Node3D.new()
		var k := Kit.new()
		k.box(Vector3(2.0, 2.2, 0.16), Vector3(0, 1.1, 0), wall)
		k.box(Vector3(2.0, 0.14, 0.05), Vector3(0, 0.07, 0.1), Color("fff3df"))
		# framed picture: a hill, a sun
		k.box(Vector3(0.66, 0.5, 0.04), Vector3(0, 1.82, 0.1), Color("8a5232"))
		k.box(Vector3(0.56, 0.4, 0.03), Vector3(0, 1.82, 0.12), sky)
		k.ball(0.07, Vector3(0.14, 1.9, 0.12), Color("ffd23f"), Vector3(1, 1, 0.3))
		k.dome(0.2, Vector3(-0.08, 1.63, 0.125), Color("55b944"), Vector3(1.3, 0.9, 0.1))
		wall_panel.add_child(k.commit())
	wall_panel.position = Vector3(0, 0, -1.6)
	add_child(wall_panel)
	hole = Node3D.new()
	hole.visible = false
	hole.position = Vector3(0, 0, -1.72)
	add_child(hole)
	var hk := Kit.new()
	hk.box(Vector3(2.0, 2.2, 0.02), Vector3(0, 1.1, 0), Color("2b1c33"))
	for i in 14:
		var a := PI * i / 13.0
		hk.box(Vector3(0.3, 0.3, 0.05), Vector3(cos(a) * 0.98, 0.2 + sin(a) * 1.95, 0.03), wall, Vector3(0, 0, 45 + i * 17))
	hole.add_child(hk.commit())

func _build_own(wall: Color, floor_c: Color, accent: Color, sky: Color) -> void:
	var k := Kit.new()
	for i in 12:
		var shade := floor_c.darkened(0.08) if i % 2 == 0 else floor_c
		k.box(Vector3(0.5, 0.1, 6.0), Vector3(-2.75 + i * 0.5, -0.05, 0.8), shade)
	# back wall, two sides of the breakable middle
	for s in [-1.0, 1.0]:
		k.box(Vector3(2.0, 2.2, 0.16), Vector3(2.0 * s, 1.1, -1.6), wall)
		k.box(Vector3(2.0, 0.14, 0.05), Vector3(2.0 * s, 0.07, -1.5), Color("fff3df"))
		k.box(Vector3(0.16, 4.4, 6.0), Vector3(2.45 * s, 2.2, 1.2), wall.darkened(0.12))
	k.box(Vector3(6.0, 2.4, 0.16), Vector3(0, 3.4, -1.6), wall)
	k.box(Vector3(6.0, 0.08, 0.04), Vector3(0, 2.22, -1.5), accent)
	# rug
	k.cyl(1.05, 1.05, 0.012, Vector3(0, 0.006, 0.15), accent, Vector3.ZERO, Vector3(1.0, 1, 0.75))
	k.cyl(0.82, 0.82, 0.012, Vector3(0, 0.012, 0.15), Color("ffe3a3"), Vector3.ZERO, Vector3(1.0, 1, 0.75))
	k.cyl(0.55, 0.55, 0.012, Vector3(0, 0.018, 0.15), accent.lightened(0.25), Vector3.ZERO, Vector3(1.0, 1, 0.75))
	# window
	var wx := -1.18
	k.box(Vector3(0.82, 0.98, 0.04), Vector3(wx, 1.62, -1.5), Color("fff3df"))
	k.box(Vector3(0.70, 0.86, 0.03), Vector3(wx, 1.62, -1.48), sky)
	k.box(Vector3(0.04, 0.86, 0.03), Vector3(wx, 1.62, -1.46), Color("fff3df"))
	k.box(Vector3(0.70, 0.04, 0.03), Vector3(wx, 1.62, -1.46), Color("fff3df"))
	k.ball(0.09, Vector3(wx - 0.15, 1.82, -1.47), Color("fff6a8"), Vector3(1, 1, 0.2))
	k.box(Vector3(0.2, 1.1, 0.07), Vector3(wx - 0.47, 1.6, -1.45), accent)
	k.box(Vector3(0.2, 1.1, 0.07), Vector3(wx + 0.47, 1.6, -1.45), accent)
	k.cyl(0.03, 0.03, 1.3, Vector3(wx, 2.16, -1.43), Color("8a5232"), Vector3(0, 0, 90))
	# sofa
	var sofa := Color("4fb3a9")
	k.box(Vector3(0.95, 0.3, 0.55), Vector3(1.25, 0.25, -1.18), sofa)
	k.box(Vector3(0.95, 0.55, 0.16), Vector3(1.25, 0.6, -1.42), sofa.darkened(0.1))
	for s in [-1.0, 1.0]:
		k.capsule(0.11, 0.6, Vector3(1.25 + 0.5 * s, 0.45, -1.18), sofa.darkened(0.18), Vector3(90, 0, 0))
	k.ball(0.16, Vector3(1.05, 0.52, -1.22), Color("ffcc33"), Vector3(1.1, 0.9, 0.5), Vector3(0, 0, 12))
	# lamp
	k.cyl(0.02, 0.02, 1.4, Vector3(-1.75, 0.7, -1.2), Color("8a5232"))
	k.cyl(0.16, 0.27, 0.3, Vector3(-1.75, 1.45, -1.2), Color("fff0b0"))
	k.cyl(0.16, 0.19, 0.04, Vector3(-1.75, 0.02, -1.2), Color("8a5232"))
	# plant
	k.cyl(0.16, 0.12, 0.3, Vector3(-1.2, 0.15, -1.2), Color("e97f50"))
	for i in 7:
		var a := i * TAU / 7.0
		k.ball(0.13, Vector3(-1.2 + cos(a) * 0.13, 0.48 + (i % 3) * 0.1, -1.2 + sin(a) * 0.1), Color("3f9e4a").lightened((i % 3) * 0.08), Vector3(0.6, 1.4, 0.6), Vector3(sin(a) * 30, 0, -cos(a) * 30))
	# shelf with books
	k.box(Vector3(0.8, 0.06, 0.2), Vector3(1.2, 1.75, -1.45), Color("8a5232"))
	var cols := [Color("e8484c"), Color("3f8cff"), Color("ffcc33"), Color("55b944"), Color("b79cff")]
	for i in 7:
		var h := 0.22 + (i % 3) * 0.04
		k.box(Vector3(0.07, h, 0.15), Vector3(0.9 + i * 0.085, 1.78 + h / 2, -1.45), cols[i % 5])
	add_child(k.commit())

func break_wall() -> void:
	if hole.visible:
		return
	hole.visible = true
	wall_panel.visible = false
	var col := Color("ffd59a")
	for i in 18:
		var k := Kit.new()
		k.box(Vector3(0.28, 0.24, 0.14), Vector3.ZERO, col.darkened((i % 4) * 0.06))
		var c := k.commit(true)
		add_child(c)
		c.position = Vector3(randf_range(-0.9, 0.9), randf_range(0.2, 2.0), -1.55)
		chunks.append({"node": c, "vel": Vector3(randf_range(-1.6, 1.6), randf_range(0.5, 3.5), randf_range(1.0, 4.0)), "spin": Vector3(randf(), randf(), randf()) * 8.0})

func repair_wall() -> void:
	hole.visible = false
	wall_panel.visible = true
	for c in chunks:
		c.node.queue_free()
	chunks.clear()

func step(dt: float) -> void:
	for c in chunks:
		var n: Node3D = c.node
		c.vel.y -= 9.8 * dt
		n.position += c.vel * dt
		if n.position.y < 0.1:
			n.position.y = 0.1
			c.vel *= 0.4
			c.vel.y = absf(c.vel.y)
			c.spin *= 0.5
		n.rotation += c.spin * dt
