# The place: a painted room, plus a middle wall piece that breaks.
extends Node3D

const Kit := preload("res://src/mesh_kit.gd")
const M := preload("res://src/models.gd")

var wall_panel: Node3D
var hole: Node3D
var chunks: Array = []
var debris := Color("ffd59a")

func build(data: Dictionary) -> void:
	var theme: Dictionary = data.get("theme", {})
	debris = Color(str(theme.get("bits", theme.get("wall", "ffd59a"))))
	var room := M.make(str(data.get("room", "room_yoga")))
	M.painted(room)
	add_child(room)
	wall_panel = room.find_child("wall_break", true, false)      # chapters 2 and 3 have it inside the room file
	if wall_panel != null:
		wall_panel.get_parent().remove_child(wall_panel)
		wall_panel.owner = null
	else:
		wall_panel = M.make(str(data.get("wall", "wall_break_01")))
		M.painted(wall_panel)
	wall_panel.position = Vector3(0, 0, -1.6)
	add_child(wall_panel)
	hole = Node3D.new()
	hole.visible = false
	hole.position = Vector3(0, 0, -1.72)
	add_child(hole)
	var k := Kit.new()
	k.box(Vector3(2.0, 2.2, 0.02), Vector3(0, 1.1, 0), Color("2b1c33"))
	for i in 14:
		var a := PI * i / 13.0
		k.box(Vector3(0.3, 0.3, 0.05), Vector3(cos(a) * 0.98, 0.2 + sin(a) * 1.95, 0.03), debris, Vector3(0, 0, 45 + i * 17))
	hole.add_child(k.commit(false, true))

func break_wall() -> void:
	if hole.visible:
		return
	hole.visible = true
	wall_panel.visible = false
	for i in 16:
		var k := Kit.new()
		k.box(Vector3(0.28, 0.24, 0.14), Vector3.ZERO, debris.darkened((i % 4) * 0.08))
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
