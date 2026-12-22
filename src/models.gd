# Loads assets/models/<name>.glb if the artist added it, else builds our own.
extends RefCounted

const Kit := preload("res://src/mesh_kit.gd")
const DIR := "res://assets/models/"

const SKIN := Color("f2b48a")
const HAIR := Color("4a2b22")
const DARK := Color("33202a")
const WHITE := Color("fffaf0")
const RED := Color("e8484c")
const YELLOW := Color("ffcc33")
const BLUE := Color("3f8cff")
const TEAL := Color("22b5a5")
const GREEN := Color("55b944")
const WOOD := Color("b9743f")
const PINK := Color("ff7aa8")
const GREY := Color("aab4c4")

# Returns the artist's model, or null when the file is missing.
static func external(model_name: String) -> Node3D:
	var path := DIR + model_name + ".glb"
	if not ResourceLoader.exists(path):
		return null
	var res = load(path)
	if res is PackedScene:
		return res.instantiate()
	push_warning("Could not load " + path)
	return null

static func make(model_name: String) -> Node3D:
	var ext := external(model_name)
	if ext != null:
		return ext
	var root := Node3D.new()
	root.name = model_name
	var k := Kit.new()
	var outline := true
	match model_name:
		"slipper":
			k.capsule(0.075, 0.30, Vector3(0, 0, 0), BLUE, Vector3(90, 0, 0), Vector3(1.15, 1, 0.45))
			k.torus(0.05, 0.075, Vector3(0, 0.035, -0.03), YELLOW, Vector3(90, 0, 0), Vector3(1.2, 1, 1))
		"pillow":
			k.ball(0.2, Vector3.ZERO, Color("b79cff"), Vector3(1.25, 0.55, 1.0))
			for x in [-0.22, 0.22]:
				for z in [-0.16, 0.16]:
					k.ball(0.05, Vector3(x, 0, z), PINK)
			k.ball(0.04, Vector3(0, 0.11, 0), WHITE)
		"frying_pan":
			k.cyl(0.17, 0.14, 0.06, Vector3.ZERO, Color("3d3f4c"))
			k.cyl(0.145, 0.145, 0.012, Vector3(0, 0.03, 0), Color("6a6f80"))
			k.box(Vector3(0.05, 0.035, 0.24), Vector3(0, 0.01, 0.27), WOOD)
		"flower_pot":
			k.cyl(0.13, 0.09, 0.19, Vector3(0, 0, 0), Color("d8693f"))
			k.cyl(0.145, 0.145, 0.04, Vector3(0, 0.09, 0), Color("e97f50"))
			k.cyl(0.11, 0.11, 0.02, Vector3(0, 0.11, 0), Color("5b3a2a"))
			for d in [Vector3(-0.06, 0.2, 0), Vector3(0.06, 0.23, 0.02), Vector3(0, 0.28, -0.02)]:
				k.cyl(0.01, 0.01, d.y - 0.1, Vector3(d.x, (d.y + 0.1) / 2, d.z), GREEN)
				for a in 5:
					var ang := a * TAU / 5.0
					k.ball(0.028, d + Vector3(cos(ang) * 0.033, sin(ang) * 0.033, 0), PINK)
				k.ball(0.022, d + Vector3(0, 0, 0.015), YELLOW)
		"watermelon":
			k.ball(0.17, Vector3.ZERO, Color("5cbf4a"), Vector3(1.2, 1, 1))
			for a in 5:
				k.ball(0.172, Vector3.ZERO, Color("237a32"), Vector3(1.21, 1.012, 0.14), Vector3(a * 36.0, 0, 0))
			k.cyl(0.012, 0.02, 0.05, Vector3(0.215, 0, 0), WOOD, Vector3(0, 0, 90))
		"watermelon_split":
			k.dome(0.17, Vector3.ZERO, Color("2f8f3a"), Vector3(1, 1, 1), Vector3(180, 0, 0))
			k.cyl(0.16, 0.16, 0.012, Vector3(0, 0.004, 0), Color("ff5566"))
			for a in 6:
				k.ball(0.014, Vector3(cos(a) * 0.08, 0.014, sin(a) * 0.08), DARK, Vector3(1, 0.5, 1.6))
		"chair":
			k.box(Vector3(0.34, 0.05, 0.34), Vector3(0, 0, 0), RED)
			for x in [-0.14, 0.14]:
				for z in [-0.14, 0.14]:
					k.box(Vector3(0.045, 0.24, 0.045), Vector3(x, -0.14, z), WOOD)
				k.box(Vector3(0.045, 0.32, 0.045), Vector3(x, 0.17, -0.145), WOOD)
			k.box(Vector3(0.34, 0.12, 0.04), Vector3(0, 0.27, -0.145), RED)
		"newspaper":
			k.cyl(0.055, 0.055, 0.36, Vector3.ZERO, Color("efe9da"), Vector3(0, 0, 90))
			for x in [-0.11, -0.03, 0.05, 0.12]:
				k.torus(0.05, 0.06, Vector3(x, 0, 0), Color("8b8f99"), Vector3(0, 0, 90), Vector3(1, 0.5, 1))
			k.torus(0.05, 0.066, Vector3(0.0, 0, 0), RED, Vector3(0, 0, 90))
		"water_bucket":
			k.cyl(0.15, 0.11, 0.22, Vector3.ZERO, TEAL)
			k.torus(0.135, 0.165, Vector3(0, 0.11, 0), GREY)
			k.cyl(0.135, 0.135, 0.01, Vector3(0, 0.105, 0), Color("7fd4ff"))
			k.torus(0.135, 0.150, Vector3(0, 0.13, 0), GREY, Vector3(90, 0, 0), Vector3(1, 1, 0.8))
		"buffalo":
			var body := Color("6b4a5c")
			k.capsule(0.42, 1.3, Vector3(0, 0.85, -0.15), body, Vector3(90, 0, 0), Vector3(1.1, 1, 1))
			k.ball(0.45, Vector3(0, 1.05, 0.2), body)
			k.ball(0.3, Vector3(0, 0.95, 0.68), body, Vector3(1, 1.05, 1))
			k.ball(0.18, Vector3(0, 0.83, 0.92), Color("d69aa0"), Vector3(1.2, 0.85, 0.8))
			for s in [-1.0, 1.0]:
				k.ball(0.04, Vector3(0.09 * s, 0.85, 1.07), DARK)
				k.ball(0.07, Vector3(0.14 * s, 1.08, 0.92), WHITE)
				k.ball(0.035, Vector3(0.13 * s, 1.07, 0.985), DARK)
				k.box(Vector3(0.18, 0.04, 0.05), Vector3(0.14 * s, 1.18, 0.95), DARK, Vector3(0, 0, 22 * s))
				k.cyl(0.02, 0.09, 0.4, Vector3(0.36 * s, 1.27, 0.62), Color("fff1c9"), Vector3(0, 0, -55 * s))
				k.ball(0.09, Vector3(0.33 * s, 1.08, 0.55), body, Vector3(1.5, 0.6, 1))
				for z in [-0.6, 0.3]:
					k.cyl(0.11, 0.09, 0.55, Vector3(0.28 * s, 0.3, z), body)
					k.cyl(0.11, 0.12, 0.09, Vector3(0.28 * s, 0.045, z), DARK)
			k.ball(0.14, Vector3(0, 1.3, 0.62), DARK, Vector3(1.4, 0.6, 1))
		"giant_slipper":
			k.capsule(0.55, 2.0, Vector3.ZERO, PINK, Vector3(90, 0, 0), Vector3(1.25, 1, 0.32))
			k.capsule(0.55, 2.0, Vector3(0, -0.14, 0), Color("8a4b66"), Vector3(90, 0, 0), Vector3(1.28, 1.02, 0.18))
			k.torus(0.4, 0.62, Vector3(0, 0.14, -0.3), YELLOW, Vector3(90, 0, 0), Vector3(1.2, 1, 0.7))
			k.ball(0.16, Vector3(0, 0.62, -0.3), WHITE)
		"giant_hand":
			# flicking hand, wrist toward +x
			k.ball(0.42, Vector3(0.25, 0, 0), SKIN, Vector3(1.2, 1, 0.8))
			k.capsule(0.3, 1.3, Vector3(1.1, 0, 0), SKIN, Vector3(0, 0, 90))
			k.cyl(0.36, 0.36, 0.5, Vector3(1.75, 0, 0), RED, Vector3(0, 0, 90))
			k.capsule(0.13, 0.75, Vector3(-0.35, 0.12, 0.05), SKIN, Vector3(0, 0, 70))
			k.capsule(0.13, 0.55, Vector3(-0.15, -0.22, 0.12), SKIN, Vector3(0, 0, 100))
			for i in 3:
				k.capsule(0.12, 0.65, Vector3(0.0 + i * 0.12, 0.38 + i * 0.04, -0.05 - i * 0.06), SKIN, Vector3(0, 0, 40 - i * 12))
			k.ball(0.08, Vector3(-0.68, 0.24, 0.05), Color("ff8fb0"))
		"fridge":
			k.box(Vector3(0.95, 1.8, 0.8), Vector3(0, 0.9, 0), Color("bfe8ff"))
			k.box(Vector3(0.9, 0.55, 0.06), Vector3(0, 1.48, 0.42), Color("d9f3ff"))
			k.box(Vector3(0.9, 1.1, 0.06), Vector3(0, 0.6, 0.42), Color("d9f3ff"))
			for y in [1.38, 0.85]:
				k.box(Vector3(0.06, 0.3, 0.08), Vector3(-0.32, y, 0.48), GREY)
			k.box(Vector3(0.2, 0.16, 0.02), Vector3(0.15, 0.85, 0.46), YELLOW, Vector3(0, 0, 9))
			k.ball(0.06, Vector3(0.2, 1.5, 0.45), RED)
		"giant_k":
			var c := Color("34c759")
			k.box(Vector3(0.36, 1.9, 0.4), Vector3(-0.42, 0.95, 0), c)
			k.box(Vector3(0.34, 1.25, 0.4), Vector3(0.12, 1.37, 0), c, Vector3(0, 0, -45))
			k.box(Vector3(0.34, 1.25, 0.4), Vector3(0.12, 0.53, 0), c, Vector3(0, 0, 45))
		"tv":
			k.box(Vector3(1.9, 1.35, 0.4), Vector3(0, 0.95, 0), Color("3b3450"))
			k.box(Vector3(1.6, 1.1, 0.05), Vector3(0, 0.95, 0.2), Color("7de3ff"))
			for s in [-1.0, 1.0]:
				k.box(Vector3(0.14, 0.3, 0.3), Vector3(0.65 * s, 0.14, 0), DARK)
				k.cyl(0.02, 0.02, 0.6, Vector3(0.2 * s, 1.9, 0), GREY, Vector3(0, 0, -35 * s))
				k.ball(0.06, Vector3(0.38 * s, 2.14, 0), RED)
		"bed_base":
			k.box(Vector3(1.5, 0.14, 0.95), Vector3(0.75, 0, 0), WOOD)
			k.box(Vector3(1.45, 0.14, 0.9), Vector3(0.75, 0.13, 0), WHITE)
			k.box(Vector3(1.0, 0.05, 0.94), Vector3(0.55, 0.21, 0), BLUE)
			k.box(Vector3(0.12, 0.55, 0.98), Vector3(1.52, 0.14, 0), WOOD)
		"washing_machine":
			k.box(Vector3(1.7, 1.9, 1.0), Vector3(0, 0.95, -0.1), WHITE)
			k.box(Vector3(1.6, 0.32, 0.05), Vector3(0, 1.66, 0.42), GREY)
			for x in [-0.55, -0.3]:
				k.cyl(0.09, 0.09, 0.08, Vector3(x, 1.66, 0.47), RED, Vector3(90, 0, 0))
			k.box(Vector3(0.45, 0.14, 0.04), Vector3(0.45, 1.66, 0.46), TEAL)
			k.torus(0.52, 0.68, Vector3(0, 0.82, 0.42), GREY, Vector3(90, 0, 0))
			k.cyl(0.53, 0.53, 0.04, Vector3(0, 0.82, 0.41), Color("5ab8e8"), Vector3(90, 0, 0))
		"ladle":
			k.dome(0.6, Vector3(0, 0, 0), Color("c9d3e3"), Vector3(1, 0.8, 1), Vector3(180, 0, 0))
			k.torus(0.54, 0.64, Vector3(0, 0, 0), Color("e8eef8"))
			k.capsule(0.09, 1.9, Vector3(1.4, 0.35, 0), Color("c9d3e3"), Vector3(0, 0, -68))
			k.capsule(0.13, 0.5, Vector3(2.2, 0.68, 0), RED, Vector3(0, 0, -68))
		_:
			k.box(Vector3(0.25, 0.25, 0.25), Vector3.ZERO, PINK)
			push_warning("No model called " + model_name)
	root.add_child(k.commit(outline))
	return root
