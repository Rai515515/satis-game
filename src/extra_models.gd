# Models made from simple shapes for chapters 2 and 3.
# If assets/models/<name>.glb exists, that file is used instead (see models.gd).
extends RefCounted

const Kit := preload("res://src/mesh_kit.gd")
const INK := Color("33202a")
const WHT := Color("fffaf0")
const GOLD := Color("ffc93c")
const RED := Color("e5383b")
const STEEL := Color("aeb8c6")
const GREY := Color("6a7080")
const WOOD := Color("b5763f")
const SKIN := Color("d99b6c")

const NAMES := ["menu_card", "soup_bowl", "spaghetti", "candle_stand", "dumbbell", "kettlebell", "protein_shaker", "skipping_rope",
	"road_map", "traffic_cone", "spare_tyre", "car_horn", "camera", "beach_ball", "sand_bucket", "coconut",
	"suitcase", "neck_pillow", "passport", "metal_tray", "onion_sack", "milk_carton", "egg_tray", "shopping_basket",
	"cricket_bat", "cricket_ball", "stumps", "helmet", "flower_garland", "laddu", "dhol", "turban",
	"laptop", "stapler", "coffee_mug", "paper_stack", "candy_floss", "teddy", "ring_toss", "toy_hammer",
	"thermometer", "stethoscope", "pill_bottle", "hot_water_bag", "torch", "marshmallow", "sleeping_bag", "mosquito_racket",
	"thick_book", "globe", "desk_lamp", "hush_sign", "toolbox", "spanner", "paint_roller", "instruction_sheet",
	"controller", "headset", "energy_can", "gaming_mouse", "frisbee", "dog_bowl", "squeaky_bone", "tennis_ball",
	"snowball", "shovel", "scarf", "snowman_head", "paint_tube", "paintbrush", "gold_frame", "marble_bust",
	"buzzer", "big_cheque", "trophy", "cue_cards", "gavel", "law_book", "evidence_bag", "judge_wig",
	"chandelier", "bus", "big_wave", "plane", "rubber_stamp", "cannon", "syringe", "bear", "wrecking_ball", "claw", "puppy",
	"trolley", "treadmill", "bookshelf", "vacuum", "egg", "envelope", "barbell", "bell_tower", "onion"]

static var _mat: StandardMaterial3D

static func has(n: String) -> bool:
	return n in NAMES

static func build(n: String) -> Node3D:
	var k := Kit.new()
	_shape(n, k)
	var m := k.commit()
	if _mat == null:
		_mat = Kit.material().duplicate()
	m.mesh.surface_set_material(0, _mat)
	m.name = n
	var root := Node3D.new()
	root.name = n
	root.add_child(m)
	return root

static func _lines(k, n: int, w: float, top: float, gap: float, z: float, c: Color, x := 0.0) -> void:
	for i in n:
		k.box(Vector3(w * (0.7 if i % 3 == 2 else 1.0), 0.012, 0.006), Vector3(x, top - i * gap, z), c)

static func _dog(k, c: Color, ear: Color) -> void:
	k.ball(0.2, Vector3(0, 0.3, -0.05), c, Vector3(0.95, 1.1, 1.15))
	k.ball(0.2, Vector3(0, 0.62, 0.1), c, Vector3(1.1, 1, 1))
	k.ball(0.1, Vector3(0, 0.56, 0.27), WHT, Vector3(1.15, 0.85, 0.9))
	k.ball(0.04, Vector3(0, 0.61, 0.36), INK, Vector3(1.3, 0.9, 0.8))
	k.ball(0.045, Vector3(0, 0.48, 0.33), Color("ff7f94"), Vector3(1, 1.5, 0.4))
	for s in [-1.0, 1.0]:
		k.ball(0.032, Vector3(0.085 * s, 0.68, 0.27), INK)
		k.ball(0.011, Vector3(0.085 * s + 0.01, 0.695, 0.297), WHT)
		k.ball(0.09, Vector3(0.21 * s, 0.63, 0.06), ear, Vector3(0.5, 1.5, 0.9), Vector3(0, 0, 14 * s))
		k.capsule(0.06, 0.26, Vector3(0.1 * s, 0.13, 0.12), c)
		k.ball(0.07, Vector3(0.1 * s, 0.045, 0.16), WHT, Vector3(1, 0.7, 1.3))
		k.ball(0.09, Vector3(0.14 * s, 0.09, -0.12), c, Vector3(1, 1, 1.4))
	k.capsule(0.035, 0.24, Vector3(0, 0.42, -0.3), c, Vector3(-40, 0, 0))
	k.torus(0.14, 0.185, Vector3(0, 0.46, 0.06), RED, Vector3(14, 0, 0))
	k.ball(0.03, Vector3(0, 0.41, 0.22), GOLD)

static func _shape(n: String, k) -> void:
	match n:
		# 11 restaurant
		"menu_card":
			k.box(Vector3(0.17, 0.42, 0.02), Vector3(-0.085, 0, 0.02), Color("7d1f33"), Vector3(0, 22, 0))
			k.box(Vector3(0.17, 0.42, 0.02), Vector3(0.085, 0, 0.02), Color("7d1f33"), Vector3(0, -22, 0))
			k.box(Vector3(0.14, 0.37, 0.01), Vector3(-0.08, 0, 0.037), WHT, Vector3(0, 22, 0))
			k.box(Vector3(0.14, 0.37, 0.01), Vector3(0.08, 0, 0.037), WHT, Vector3(0, -22, 0))
			_lines(k, 6, 0.09, 0.12, 0.045, 0.045, Color("b98b6a"), -0.08)
			_lines(k, 6, 0.09, 0.12, 0.045, 0.045, Color("b98b6a"), 0.08)
		"soup_bowl":
			k.dome(0.2, Vector3.ZERO, WHT, Vector3(1, 0.75, 1), Vector3(180, 0, 0))
			k.torus(0.175, 0.21, Vector3.ZERO, Color("4f8fd0"))
			k.cyl(0.18, 0.18, 0.01, Vector3(0, -0.012, 0), Color("ff8a3d"))
			k.cyl(0.09, 0.08, 0.03, Vector3(0, -0.15, 0), Color("4f8fd0"))
			for p in [Vector3(0.07, 0, 0.05), Vector3(-0.08, 0, 0.02), Vector3(0.01, 0, -0.09)]:
				k.ball(0.028, p, Color("6fbf4a"), Vector3(1, 0.5, 1))
			k.capsule(0.012, 0.26, Vector3(0.15, 0.07, 0), STEEL, Vector3(0, 0, -50))
		"spaghetti":
			k.cyl(0.21, 0.15, 0.035, Vector3(0, -0.07, 0), WHT)
			for i in 9:
				k.torus(0.05 + (i % 3) * 0.022, 0.078 + (i % 3) * 0.022, Vector3(sin(i * 2.1) * 0.05, -0.03 + i * 0.013, cos(i * 1.7) * 0.05), Color("f6d063"), Vector3(sin(i) * 25, 0, cos(i * 1.3) * 25))
			k.ball(0.07, Vector3(0, 0.09, 0), Color("d1381f"), Vector3(1.3, 0.55, 1.3))
			k.ball(0.045, Vector3(0.03, 0.125, 0.02), Color("8a4a2c"))
			k.ball(0.045, Vector3(-0.045, 0.12, 0), Color("8a4a2c"))
			k.ball(0.022, Vector3(0, 0.155, 0), Color("4fae4a"), Vector3(1.6, 0.4, 1))
		"candle_stand":
			k.cyl(0.05, 0.13, 0.04, Vector3(0, -0.2, 0), GOLD)
			k.cyl(0.02, 0.03, 0.22, Vector3(0, -0.08, 0), GOLD)
			k.capsule(0.018, 0.32, Vector3(0, 0.03, 0), GOLD, Vector3(0, 0, 90))
			for x in [-0.14, 0.0, 0.14]:
				k.cyl(0.04, 0.03, 0.03, Vector3(x, 0.05, 0), GOLD)
				k.cyl(0.022, 0.022, 0.12, Vector3(x, 0.12, 0), WHT)
				k.ball(0.022, Vector3(x, 0.21, 0), Color("ffae2b"), Vector3(0.9, 1.7, 0.9))
		# 12 gym
		"dumbbell":
			k.cyl(0.028, 0.028, 0.3, Vector3.ZERO, STEEL, Vector3(0, 0, 90))
			for s in [-1.0, 1.0]:
				k.cyl(0.125, 0.125, 0.07, Vector3(0.13 * s, 0, 0), INK, Vector3(0, 0, 90))
				k.cyl(0.1, 0.1, 0.06, Vector3(0.19 * s, 0, 0), RED, Vector3(0, 0, 90))
				k.cyl(0.04, 0.04, 0.02, Vector3(0.23 * s, 0, 0), STEEL, Vector3(0, 0, 90))
		"barbell":
			k.cyl(0.022, 0.022, 1.7, Vector3.ZERO, STEEL, Vector3(0, 0, 90))
			for s in [-1.0, 1.0]:
				k.cyl(0.24, 0.24, 0.08, Vector3(0.62 * s, 0, 0), INK, Vector3(0, 0, 90))
				k.cyl(0.19, 0.19, 0.07, Vector3(0.71 * s, 0, 0), RED, Vector3(0, 0, 90))
				k.cyl(0.13, 0.13, 0.06, Vector3(0.78 * s, 0, 0), GOLD, Vector3(0, 0, 90))
		"kettlebell":
			k.ball(0.15, Vector3(0, -0.04, 0), Color("22b5a5"), Vector3(1, 0.95, 1))
			k.torus(0.055, 0.1, Vector3(0, 0.13, 0), GREY, Vector3(90, 0, 0), Vector3(1.05, 1, 1))
			k.cyl(0.09, 0.09, 0.02, Vector3(0, -0.175, 0), GREY)
			k.cyl(0.07, 0.07, 0.01, Vector3(0, -0.03, 0.148), WHT, Vector3(90, 0, 0))
		"protein_shaker":
			k.cyl(0.1, 0.08, 0.26, Vector3(0, -0.04, 0), Color("c9d6e2"))
			k.cyl(0.092, 0.082, 0.17, Vector3(0, -0.07, 0.003), Color("b98a5e"))
			k.cyl(0.105, 0.105, 0.07, Vector3(0, 0.12, 0), RED)
			k.cyl(0.035, 0.035, 0.05, Vector3(0.04, 0.17, 0), INK)
			k.box(Vector3(0.1, 0.09, 0.02), Vector3(0, -0.03, 0.09), GOLD)
		"skipping_rope":
			for i in 3:
				k.torus(0.1 + i * 0.012, 0.125 + i * 0.012, Vector3(0, i * 0.018 - 0.02, 0), Color("ff5fa0"), Vector3(80 + i * 6, i * 14, 0))
			for s in [-1.0, 1.0]:
				k.capsule(0.026, 0.15, Vector3(0.07 * s, -0.17, 0.02), Color("3f8cff"), Vector3(0, 0, 14 * s))
		# 13 road trip
		"road_map":
			for i in 4:
				k.box(Vector3(0.115, 0.3, 0.008), Vector3(-0.165 + i * 0.11, 0, 0), Color("bfe0a5") if i % 2 else Color("e7f0c2"), Vector3(0, 24 if i % 2 else -24, 0))
			k.box(Vector3(0.4, 0.022, 0.012), Vector3(0, 0.03, 0.022), Color("ff8a3d"), Vector3(0, 0, 14))
			k.box(Vector3(0.022, 0.26, 0.012), Vector3(0.06, 0, 0.022), Color("4f9fe0"), Vector3(0, 0, 12))
			k.ball(0.028, Vector3(-0.1, 0.02, 0.035), RED)
		"traffic_cone":
			k.box(Vector3(0.28, 0.03, 0.28), Vector3(0, -0.18, 0), Color("ff7a1a"))
			k.cyl(0.025, 0.11, 0.36, Vector3(0, 0, 0), Color("ff7a1a"))
			k.cyl(0.055, 0.078, 0.09, Vector3(0, 0.02, 0), WHT)
		"spare_tyre":
			k.torus(0.1, 0.22, Vector3.ZERO, Color("2c2a33"), Vector3(90, 0, 0))
			k.cyl(0.115, 0.115, 0.07, Vector3.ZERO, STEEL, Vector3(90, 0, 0))
			for i in 5:
				var a := i * TAU / 5.0
				k.ball(0.022, Vector3(cos(a) * 0.07, sin(a) * 0.07, 0.04), GREY)
			k.ball(0.03, Vector3(0, 0, 0.04), INK)
		"car_horn":
			k.ball(0.085, Vector3(-0.17, 0, 0), INK)
			k.cyl(0.018, 0.022, 0.2, Vector3(-0.03, 0, 0), GOLD, Vector3(0, 0, 90))
			k.cyl(0.028, 0.12, 0.16, Vector3(0.13, 0, 0), GOLD, Vector3(0, 0, 90))
			k.torus(0.1, 0.13, Vector3(0.21, 0, 0), GOLD, Vector3(0, 0, 90))
			k.torus(0.03, 0.045, Vector3(-0.03, 0.045, 0), GOLD, Vector3(90, 0, 0))
		# 14 beach
		"camera":
			k.box(Vector3(0.32, 0.2, 0.12), Vector3.ZERO, Color("3b3f4c"))
			k.box(Vector3(0.325, 0.06, 0.125), Vector3(0, 0.05, 0), Color("ff5a5a"))
			k.box(Vector3(0.1, 0.05, 0.09), Vector3(0, 0.12, 0), Color("3b3f4c"))
			k.cyl(0.085, 0.085, 0.1, Vector3(0, -0.01, 0.1), INK, Vector3(90, 0, 0))
			k.cyl(0.062, 0.062, 0.01, Vector3(0, -0.01, 0.155), Color("79c7ff"), Vector3(90, 0, 0))
			k.ball(0.016, Vector3(-0.02, 0.015, 0.16), WHT)
			k.cyl(0.02, 0.02, 0.03, Vector3(0.11, 0.115, 0), GOLD)
		"beach_ball":
			k.wedges(0.2, [RED, WHT, Color("3f8cff"), WHT, GOLD, WHT])
			k.ball(0.035, Vector3(0, 0.19, 0), RED, Vector3(1, 0.5, 1))
		"sand_bucket":
			k.cyl(0.16, 0.115, 0.24, Vector3(0, -0.02, 0), Color("3fa9ff"))
			k.torus(0.145, 0.175, Vector3(0, 0.1, 0), Color("2b7fd0"))
			k.dome(0.145, Vector3(0, 0.09, 0), Color("f0d08c"), Vector3(1, 0.5, 1))
			k.torus(0.14, 0.16, Vector3(0, 0.1, 0), WHT, Vector3(60, 0, 0))
			k.capsule(0.018, 0.2, Vector3(0.05, 0.2, 0), RED, Vector3(0, 0, -20))
			for i in 5:
				var a := i * TAU / 5.0
				k.cyl(0.0, 0.022, 0.05, Vector3(sin(a) * 0.035, -0.02 + cos(a) * 0.035, 0.145), GOLD, Vector3(0, 0, -rad_to_deg(a)))
		"coconut":
			k.ball(0.16, Vector3.ZERO, Color("7a4a2a"), Vector3(1, 1.08, 1))
			for i in 7:
				var a := i * TAU / 7.0
				k.capsule(0.008, 0.16, Vector3(cos(a) * 0.15, 0.03, sin(a) * 0.15), Color("a87246"), Vector3(sin(a) * 25, 0, -cos(a) * 25))
			for p in [Vector3(-0.045, 0.07, 0.137), Vector3(0.045, 0.07, 0.137), Vector3(0, 0.0, 0.158)]:
				k.ball(0.022, p, INK)
		# 15 airport
		"suitcase":
			k.box(Vector3(0.3, 0.38, 0.15), Vector3(0, -0.02, 0), Color("ffb020"))
			for x in [-0.09, 0.0, 0.09]:
				k.box(Vector3(0.018, 0.36, 0.165), Vector3(x, -0.02, 0), Color("e08f10"))
			for x in [-0.15, 0.15]:
				k.box(Vector3(0.025, 0.4, 0.17), Vector3(x, -0.02, 0), Color("8a4a1c"))
			k.box(Vector3(0.13, 0.02, 0.03), Vector3(0, 0.25, 0), INK)
			for x in [-0.055, 0.055]:
				k.box(Vector3(0.016, 0.1, 0.02), Vector3(x, 0.205, 0), STEEL)
			for x in [-0.11, 0.11]:
				k.ball(0.03, Vector3(x, -0.23, 0), INK)
			k.box(Vector3(0.09, 0.07, 0.01), Vector3(0.05, 0.05, 0.084), Color("4fc3b0"), Vector3(0, 0, 12))
		"neck_pillow":
			for i in 11:
				var a := deg_to_rad(-60 + i * 30)
				k.ball(0.085, Vector3(cos(a) * 0.14, sin(a) * 0.14, 0), Color("7b6cf0") if i % 2 else Color("8d7ff5"))
			k.ball(0.02, Vector3(0.07, -0.18, 0.06), GOLD)
		"passport":
			k.box(Vector3(0.24, 0.33, 0.03), Vector3.ZERO, Color("1f3f77"))
			k.box(Vector3(0.225, 0.315, 0.02), Vector3(0.012, 0, 0), WHT)
			k.torus(0.04, 0.055, Vector3(0, 0.03, 0.018), GOLD, Vector3(90, 0, 0))
			k.box(Vector3(0.012, 0.09, 0.006), Vector3(0, 0.03, 0.018), GOLD)
			k.box(Vector3(0.09, 0.012, 0.006), Vector3(0, 0.03, 0.018), GOLD)
			k.box(Vector3(0.14, 0.018, 0.006), Vector3(0, -0.08, 0.017), GOLD)
			k.box(Vector3(0.1, 0.014, 0.006), Vector3(0, 0.12, 0.017), GOLD)
		"metal_tray":
			k.box(Vector3(0.42, 0.02, 0.3), Vector3(0, -0.03, 0), STEEL)
			for s in [-1.0, 1.0]:
				k.box(Vector3(0.42, 0.06, 0.02), Vector3(0, 0, 0.15 * s), Color("8e99a8"))
				k.box(Vector3(0.02, 0.06, 0.3), Vector3(0.21 * s, 0, 0), Color("8e99a8"))
			k.box(Vector3(0.1, 0.03, 0.06), Vector3(-0.1, 0, 0.04), INK)
			k.torus(0.03, 0.045, Vector3(0.08, -0.01, -0.03), GOLD)
			k.capsule(0.012, 0.16, Vector3(0.06, -0.01, 0.07), Color("8a4a1c"), Vector3(0, 30, 90))
		# 16 supermarket
		"onion_sack":
			k.ball(0.18, Vector3(0, -0.05, 0), Color("d2465f"), Vector3(1, 0.95, 0.9))
			for i in 9:
				var a := i * 2.4
				k.ball(0.062, Vector3(cos(a) * 0.115, -0.11 + i * 0.022, sin(a) * 0.115), Color("b04a78") if i % 2 else Color("c9648c"))
			k.cyl(0.03, 0.075, 0.09, Vector3(0, 0.14, 0), Color("d2465f"))
			k.torus(0.025, 0.045, Vector3(0, 0.13, 0), GOLD)
			k.cyl(0.07, 0.03, 0.06, Vector3(0, 0.2, 0), Color("d2465f"))
		"onion":
			k.ball(0.5, Vector3.ZERO, Color("b8487c"), Vector3(1, 0.9, 1))
			for i in 8:
				var a := i * TAU / 8.0
				k.ball(0.47, Vector3(cos(a) * 0.045, 0, sin(a) * 0.045), Color("d06f9d") if i % 2 else Color("a63c6c"), Vector3(0.5, 0.93, 0.5) * 1.06, Vector3(0, -rad_to_deg(a), 0))
			k.cyl(0.02, 0.13, 0.22, Vector3(0, 0.5, 0), Color("e2b27c"))
			k.cyl(0.08, 0.02, 0.06, Vector3(0, -0.47, 0), Color("f3dfc0"))
		"milk_carton":
			k.box(Vector3(0.17, 0.25, 0.17), Vector3(0, -0.05, 0), WHT)
			k.box(Vector3(0.175, 0.08, 0.175), Vector3(0, -0.11, 0), Color("3f8cff"))
			k.cyl(0.035, 0.12, 0.1, Vector3(0, 0.12, 0), WHT, Vector3(0, 0, 0), Vector3(1, 1, 1))
			k.box(Vector3(0.17, 0.05, 0.02), Vector3(0, 0.185, 0), Color("3f8cff"))
			k.ball(0.035, Vector3(-0.03, 0.03, 0.08), INK, Vector3(1.2, 0.8, 0.3))
			k.ball(0.025, Vector3(0.045, -0.02, 0.08), INK, Vector3(1, 1.2, 0.3))
		"egg_tray":
			k.box(Vector3(0.36, 0.05, 0.25), Vector3(0, -0.05, 0), Color("a59a90"))
			for x in 3:
				for z in 2:
					k.ball(0.052, Vector3(-0.115 + x * 0.115, 0.0, -0.057 + z * 0.115), Color("ffe9cf") if (x + z) % 2 else Color("e8b98c"), Vector3(1, 1.25, 1))
		"egg":
			k.ball(0.08, Vector3.ZERO, Color("ffe9cf"), Vector3(1, 1.25, 1))
		"shopping_basket":
			k.box(Vector3(0.34, 0.02, 0.22), Vector3(0, -0.12, 0), RED)
			for s in [-1.0, 1.0]:
				for i in 3:
					k.box(Vector3(0.38, 0.03, 0.015), Vector3(0, -0.08 + i * 0.06, 0.12 * s), RED)
					k.box(Vector3(0.015, 0.03, 0.24), Vector3(0.18 * s, -0.08 + i * 0.06, 0), RED)
				k.box(Vector3(0.02, 0.18, 0.02), Vector3(0.18 * s, -0.03, 0.115), Color("b02528"))
				k.box(Vector3(0.02, 0.18, 0.02), Vector3(0.18 * s, -0.03, -0.115), Color("b02528"))
			k.torus(0.15, 0.172, Vector3(0, 0.05, 0), INK, Vector3(90, 0, 0), Vector3(1.05, 1, 1))
		"trolley":
			k.box(Vector3(0.9, 0.03, 0.6), Vector3(0, 0.55, 0), STEEL)
			for i in 5:
				for s in [-1.0, 1.0]:
					k.box(Vector3(1.0, 0.025, 0.02), Vector3(0, 0.6 + i * 0.1, 0.32 * s), STEEL)
					k.box(Vector3(0.02, 0.025, 0.64), Vector3(0.5 * s, 0.6 + i * 0.1, 0), STEEL)
			for x in [-0.5, 0.5]:
				for z in [-0.32, 0.32]:
					k.box(Vector3(0.03, 0.5, 0.03), Vector3(x, 0.8, z), GREY)
					k.cyl(0.015, 0.015, 0.5, Vector3(x * 0.8, 0.32, z * 0.8), GREY)
					k.cyl(0.08, 0.08, 0.05, Vector3(x * 0.8, 0.08, z * 0.8), INK, Vector3(90, 0, 0))
			k.capsule(0.035, 0.75, Vector3(-0.66, 1.08, 0), RED, Vector3(90, 0, 0))
			for z in [-0.3, 0.3]:
				k.box(Vector3(0.2, 0.03, 0.03), Vector3(-0.58, 1.04, z), GREY, Vector3(0, 0, -25))
			for p in [[Vector3(-0.2, 0.75, 0.1), Color("55b944")], [Vector3(0.15, 0.72, -0.1), GOLD], [Vector3(0.25, 0.8, 0.15), RED]]:
				k.box(Vector3(0.25, 0.35, 0.2), p[0], p[1], Vector3(0, 20, 8))
		# 17 cricket
		"cricket_bat":
			k.box(Vector3(0.125, 0.42, 0.04), Vector3(0, -0.09, 0), Color("e8c48c"))
			k.box(Vector3(0.06, 0.38, 0.03), Vector3(0, -0.09, -0.028), Color("d4aa6c"))
			k.cyl(0.02, 0.022, 0.24, Vector3(0, 0.22, 0), RED)
			k.box(Vector3(0.1, 0.12, 0.005), Vector3(0, 0.02, 0.022), Color("3f8cff"))
			k.box(Vector3(0.126, 0.05, 0.042), Vector3(0, -0.28, 0), Color("d4aa6c"))
		"cricket_ball":
			k.ball(0.12, Vector3.ZERO, Color("b3202c"))
			for x in [-0.012, 0.0, 0.012]:
				k.torus(0.116, 0.124, Vector3(x, 0, 0), WHT, Vector3(0, 0, 90))
		"stumps":
			for x in [-0.09, 0.0, 0.09]:
				k.cyl(0.018, 0.018, 0.44, Vector3(x, 0, 0), Color("f0d39a"))
				k.cyl(0.02, 0.02, 0.05, Vector3(x, 0.09, 0), Color("3f8cff"))
				k.cyl(0.018, 0.0, 0.06, Vector3(x, -0.245, 0), Color("f0d39a"))
			for x in [-0.045, 0.045]:
				k.capsule(0.013, 0.095, Vector3(x, 0.235, 0), RED, Vector3(0, 0, 90))
		"helmet":
			k.dome(0.17, Vector3.ZERO, Color("2459b8"), Vector3(1, 1.05, 1.1))
			k.box(Vector3(0.28, 0.02, 0.12), Vector3(0, 0.02, 0.2), Color("1b468f"), Vector3(8, 0, 0))
			for i in 3:
				k.torus(0.135, 0.15, Vector3(0, -0.04 - i * 0.05, 0.05), STEEL)
			for s in [-1.0, 1.0]:
				k.ball(0.06, Vector3(0.15 * s, -0.05, 0), Color("1b468f"), Vector3(0.5, 1.2, 1.1))
			k.ball(0.03, Vector3(0, 0.11, 0.145), GOLD)
		# 18 wedding
		"flower_garland":
			for i in 18:
				var a := i * TAU / 18.0
				k.ball(0.052, Vector3(cos(a) * 0.17, sin(a) * 0.21, 0), Color("ff9a1f") if i % 3 else Color("ffd23f"))
			k.ball(0.075, Vector3(0, -0.24, 0.01), RED)
			k.ball(0.045, Vector3(0, -0.31, 0.01), Color("55b944"))
		"laddu":
			k.ball(0.13, Vector3.ZERO, Color("f7a71c"))
			for i in 34:
				var y := 1.0 - 2.0 * (i + 0.5) / 34.0
				var r := sqrt(1.0 - y * y)
				var a := i * 2.4
				k.ball(0.028, Vector3(cos(a) * r, y, sin(a) * r) * 0.118, Color("ffc247") if i % 3 else Color("e58a10"))
			k.ball(0.022, Vector3(0, 0.13, 0.02), Color("8fbf5a"), Vector3(1.6, 0.6, 1))
		"dhol":
			k.cyl(0.13, 0.13, 0.36, Vector3.ZERO, Color("b8322f"), Vector3(0, 0, 90))
			k.ball(0.16, Vector3.ZERO, Color("d0433a"), Vector3(1.0, 1, 1))
			for s in [-1.0, 1.0]:
				k.cyl(0.135, 0.135, 0.02, Vector3(0.185 * s, 0, 0), WHT, Vector3(0, 0, 90))
				k.cyl(0.06, 0.06, 0.024, Vector3(0.186 * s, 0, 0), INK, Vector3(0, 0, 90))
				k.torus(0.12, 0.15, Vector3(0.17 * s, 0, 0), GOLD, Vector3(0, 0, 90))
			for i in 8:
				var a := i * TAU / 8.0
				k.capsule(0.008, 0.34, Vector3(0, cos(a) * 0.155, sin(a) * 0.155), GOLD, Vector3(0, 0, 90 + (8 if i % 2 else -8)))
		"turban":
			for i in 4:
				k.torus(0.06 + i * 0.01, 0.17 - i * 0.012, Vector3(0, -0.06 + i * 0.05, 0), Color("ff4f79") if i % 2 else Color("ff7a9c"), Vector3(12 if i % 2 else -12, 0, 6))
			k.ball(0.11, Vector3(0, 0.06, 0), Color("ff4f79"))
			k.ball(0.035, Vector3(0, 0.05, 0.15), Color("22b5a5"))
			k.torus(0.034, 0.05, Vector3(0, 0.05, 0.15), GOLD, Vector3(90, 0, 0))
			k.cyl(0.07, 0.01, 0.16, Vector3(0, 0.18, 0.1), GOLD, Vector3(-10, 0, 0), Vector3(1, 1, 0.25))
		# 19 office
		"laptop":
			k.box(Vector3(0.38, 0.02, 0.25), Vector3(0, -0.11, 0.05), STEEL)
			k.box(Vector3(0.33, 0.006, 0.12), Vector3(0, -0.098, 0.02), INK)
			k.box(Vector3(0.38, 0.25, 0.02), Vector3(0, 0.02, -0.09), STEEL, Vector3(-14, 0, 0))
			k.box(Vector3(0.34, 0.21, 0.012), Vector3(0, 0.02, -0.079), Color("4a7dff"), Vector3(-14, 0, 0))
			k.box(Vector3(0.18, 0.09, 0.008), Vector3(0, 0.025, -0.07), WHT, Vector3(-14, 0, 0))
			k.box(Vector3(0.12, 0.014, 0.008), Vector3(0, 0.03, -0.064), RED, Vector3(-14, 0, 0))
		"stapler":
			k.box(Vector3(0.34, 0.03, 0.08), Vector3(0, -0.07, 0), INK)
			k.box(Vector3(0.32, 0.055, 0.075), Vector3(-0.005, 0.02, 0), RED, Vector3(0, 0, 9))
			k.capsule(0.035, 0.3, Vector3(-0.005, 0.045, 0), RED, Vector3(0, 0, 99))
			k.cyl(0.04, 0.04, 0.08, Vector3(-0.15, -0.03, 0), GREY, Vector3(90, 0, 0))
		"coffee_mug":
			k.cyl(0.115, 0.1, 0.22, Vector3(-0.02, 0, 0), Color("4fc3b0"))
			k.cyl(0.1, 0.1, 0.01, Vector3(-0.02, 0.108, 0), Color("6a3b20"))
			k.torus(0.045, 0.075, Vector3(0.12, 0, 0), Color("4fc3b0"), Vector3(90, 0, 0))
			k.ball(0.03, Vector3(-0.045, 0.02, 0.105), WHT, Vector3(1, 1, 0.4))
			k.ball(0.03, Vector3(0.0, 0.02, 0.105), WHT, Vector3(1, 1, 0.4))
			k.box(Vector3(0.04, 0.04, 0.01), Vector3(-0.0225, -0.0, 0.106), WHT, Vector3(0, 0, 45))
		"paper_stack":
			for i in 7:
				k.box(Vector3(0.28, 0.022, 0.36), Vector3(sin(i * 2.0) * 0.012, -0.08 + i * 0.024, cos(i * 3.0) * 0.012), WHT if i % 2 else Color("e8e2d6"), Vector3(0, sin(i * 1.7) * 7, 0))
			k.box(Vector3(0.13, 0.05, 0.03), Vector3(0, 0.09, -0.15), INK)
			_lines(k, 1, 0.2, 0.078, 0.1, 0.05, Color("9aa3b0"))
		"rubber_stamp":
			k.box(Vector3(1.7, 0.18, 1.1), Vector3(0, 0.09, 0), RED)
			k.box(Vector3(1.75, 0.22, 1.15), Vector3(0, 0.28, 0), Color("6b3a20"))
			k.cyl(0.16, 0.3, 0.9, Vector3(0, 0.8, 0), WOOD)
			k.ball(0.32, Vector3(0, 1.35, 0), WOOD, Vector3(1, 0.85, 1))
		"envelope":
			k.box(Vector3(0.34, 0.23, 0.02), Vector3.ZERO, WHT)
			k.box(Vector3(0.2, 0.018, 0.026), Vector3(-0.08, 0.05, 0), Color("c9bfae"), Vector3(0, 0, -34))
			k.box(Vector3(0.2, 0.018, 0.026), Vector3(0.08, 0.05, 0), Color("c9bfae"), Vector3(0, 0, 34))
			k.ball(0.05, Vector3(0.16, 0.11, 0.01), RED)
			k.box(Vector3(0.014, 0.05, 0.02), Vector3(0.16, 0.11, 0.05), WHT)
		# 20 fair
		"candy_floss":
			k.cyl(0.05, 0.006, 0.24, Vector3(0, -0.15, 0), Color("f2d9a6"))
			for i in 12:
				var a := i * 2.4
				k.ball(0.075, Vector3(cos(a) * 0.075, 0.02 + i * 0.017, sin(a) * 0.075), Color("ff9ecb") if i % 2 else Color("ffb9dc"))
			k.ball(0.11, Vector3(0, 0.12, 0), Color("ffb9dc"))
		"teddy":
			var c := Color("b97a45")
			k.ball(0.13, Vector3(0, -0.08, 0), c, Vector3(1, 1.1, 0.95))
			k.ball(0.08, Vector3(0, -0.08, 0.07), Color("e8bf8d"), Vector3(1, 1.2, 0.7))
			k.ball(0.12, Vector3(0, 0.12, 0), c)
			k.ball(0.05, Vector3(0, 0.09, 0.1), Color("e8bf8d"))
			k.ball(0.018, Vector3(0, 0.11, 0.145), INK)
			for s in [-1.0, 1.0]:
				k.ball(0.045, Vector3(0.09 * s, 0.21, 0), c)
				k.ball(0.016, Vector3(0.045 * s, 0.15, 0.108), INK)
				k.capsule(0.04, 0.16, Vector3(0.14 * s, -0.03, 0.03), c, Vector3(0, 0, 50 * s))
				k.capsule(0.05, 0.16, Vector3(0.08 * s, -0.2, 0.06), c, Vector3(60, 0, 0))
			k.box(Vector3(0.09, 0.035, 0.02), Vector3(0, 0.02, 0.115), RED)
		"ring_toss":
			k.box(Vector3(0.24, 0.04, 0.24), Vector3(0, -0.13, 0), WOOD)
			k.cyl(0.02, 0.025, 0.28, Vector3(0, 0, 0), WHT)
			for i in 3:
				k.torus(0.07, 0.105, Vector3(sin(i * 2) * 0.02, -0.09 + i * 0.05, 0), [RED, Color("3f8cff"), GOLD][i], Vector3(sin(i) * 14, 0, 8))
		"toy_hammer":
			k.capsule(0.02, 0.34, Vector3(0, -0.08, 0), GOLD)
			k.cyl(0.09, 0.09, 0.2, Vector3(0, 0.12, 0), RED, Vector3(0, 0, 90))
			for s in [-1.0, 1.0]:
				k.cyl(0.105, 0.105, 0.035, Vector3(0.11 * s, 0.12, 0), GOLD, Vector3(0, 0, 90))
				k.cyl(0.08, 0.08, 0.02, Vector3(0.135 * s, 0.12, 0), WHT, Vector3(0, 0, 90))
		"cannon":
			k.cyl(0.36, 0.46, 1.5, Vector3(0, 0.95, 0.1), Color("3b3450"), Vector3(-32, 0, 0))
			k.torus(0.3, 0.44, Vector3(0, 1.58, -0.3), GOLD, Vector3(-32, 0, 0))
			k.torus(0.4, 0.5, Vector3(0, 0.75, 0.22), GOLD, Vector3(-32, 0, 0))
			k.cyl(0.3, 0.3, 0.02, Vector3(0, 1.6, -0.31), INK, Vector3(-32, 0, 0))
			for s in [-1.0, 1.0]:
				k.cyl(0.42, 0.42, 0.12, Vector3(0.56 * s, 0.42, 0.15), RED, Vector3(0, 0, 90))
				k.cyl(0.12, 0.12, 0.16, Vector3(0.56 * s, 0.42, 0.15), GOLD, Vector3(0, 0, 90))
				k.ball(0.1, Vector3(0.3 * s, 1.25, 0.12), GOLD)
		"bell_tower":
			k.box(Vector3(0.24, 2.2, 0.08), Vector3(0, 1.1, 0), Color("fff0d0"))
			k.box(Vector3(0.3, 2.24, 0.05), Vector3(0, 1.1, -0.02), RED)
			k.box(Vector3(0.18, 0.5, 0.02), Vector3(0, 1.87, 0.04), Color("55c85a"))
			k.box(Vector3(0.18, 0.6, 0.02), Vector3(0, 1.3, 0.04), GOLD)
			k.box(Vector3(0.18, 0.8, 0.02), Vector3(0, 0.58, 0.04), Color("ff8a7a"))
			k.dome(0.17, Vector3(0, 2.25, 0), GOLD)
			k.ball(0.03, Vector3(0, 2.43, 0), RED)
		# 21 clinic
		"thermometer":
			k.capsule(0.04, 0.44, Vector3.ZERO, WHT, Vector3(0, 0, 12))
			k.ball(0.06, Vector3(0.045, -0.2, 0), RED)
			k.capsule(0.014, 0.3, Vector3(0.012, -0.05, 0.034), RED, Vector3(0, 0, 12))
			for i in 5:
				k.box(Vector3(0.03, 0.006, 0.01), Vector3(-0.01 - i * 0.008, i * 0.04, 0.036), INK, Vector3(0, 0, 12))
		"stethoscope":
			k.torus(0.12, 0.145, Vector3(0, 0.05, 0), Color("3a63c9"), Vector3(90, 0, 0), Vector3(1, 1, 1.3))
			k.cyl(0.012, 0.012, 0.16, Vector3(0, -0.18, 0), Color("3a63c9"))
			k.cyl(0.06, 0.06, 0.035, Vector3(0, -0.27, 0), STEEL, Vector3(90, 0, 0))
			k.cyl(0.045, 0.045, 0.04, Vector3(0, -0.27, 0), WHT, Vector3(90, 0, 0))
			for s in [-1.0, 1.0]:
				k.capsule(0.01, 0.13, Vector3(0.09 * s, 0.24, 0), STEEL, Vector3(0, 0, 25 * s))
				k.ball(0.022, Vector3(0.065 * s, 0.3, 0), INK)
		"pill_bottle":
			k.cyl(0.095, 0.095, 0.22, Vector3(0, -0.04, 0), Color("ff9a3d"))
			k.cyl(0.105, 0.105, 0.07, Vector3(0, 0.1, 0), WHT)
			k.cyl(0.098, 0.098, 0.11, Vector3(0, -0.05, 0), WHT)
			k.box(Vector3(0.022, 0.07, 0.01), Vector3(0, -0.05, 0.1), RED)
			k.box(Vector3(0.07, 0.022, 0.01), Vector3(0, -0.05, 0.1), RED)
		"hot_water_bag":
			k.ball(0.17, Vector3(0, -0.05, 0), Color("e0475f"), Vector3(1, 1.2, 0.45))
			k.cyl(0.04, 0.055, 0.09, Vector3(0, 0.18, 0), Color("e0475f"))
			k.cyl(0.05, 0.05, 0.04, Vector3(0, 0.24, 0), INK)
			for i in 4:
				k.capsule(0.01, 0.2, Vector3(-0.09 + i * 0.06, -0.05, 0.075 - absf(i - 1.5) * 0.008), Color("ff7a8c"))
		"syringe":
			k.cyl(0.24, 0.24, 1.2, Vector3.ZERO, Color("dff1ff"), Vector3(0, 0, 90))
			k.cyl(0.19, 0.19, 0.7, Vector3(-0.2, 0, 0.06), Color("7fe0b0"), Vector3(0, 0, 90))
			k.cyl(0.32, 0.32, 0.06, Vector3(0.62, 0, 0), WHT, Vector3(0, 0, 90))
			k.cyl(0.07, 0.07, 0.6, Vector3(0.9, 0, 0), STEEL, Vector3(0, 0, 90))
			k.cyl(0.24, 0.24, 0.06, Vector3(1.2, 0, 0), RED, Vector3(0, 0, 90))
			k.cyl(0.1, 0.2, 0.12, Vector3(-0.66, 0, 0), WHT, Vector3(0, 0, 90))
			k.ball(0.17, Vector3(-0.86, 0, 0), Color("ffb9dc"))       # soft plunger tip, not a needle
			for i in 5:
				k.box(Vector3(0.02, 0.12, 0.01), Vector3(-0.4 + i * 0.2, 0.05, 0.24), INK)
		# 22 camp
		"torch":
			k.cyl(0.045, 0.045, 0.26, Vector3(0, -0.06, 0), GOLD)
			k.cyl(0.085, 0.05, 0.1, Vector3(0, 0.12, 0), GOLD)
			k.cyl(0.075, 0.075, 0.02, Vector3(0, 0.172, 0), Color("fff9c9"))
			k.box(Vector3(0.03, 0.05, 0.02), Vector3(0, -0.01, 0.045), RED)
			k.cyl(0.048, 0.048, 0.03, Vector3(0, -0.18, 0), INK)
		"marshmallow":
			k.capsule(0.01, 0.5, Vector3(0, -0.06, 0), WOOD, Vector3(0, 0, 20))
			for i in 3:
				k.cyl(0.062, 0.062, 0.08, Vector3(-0.005 - i * 0.03, -0.05 + i * 0.088, 0), WHT if i < 2 else Color("e8c08a"), Vector3(0, 0, 20))
		"sleeping_bag":
			k.capsule(0.12, 0.44, Vector3.ZERO, Color("2f9e6a"), Vector3(0, 0, 90))
			for x in [-0.12, 0.0, 0.12]:
				k.torus(0.108, 0.13, Vector3(x, 0, 0), Color("ff8a3d"), Vector3(0, 0, 90))
			k.torus(0.03, 0.06, Vector3(0.2, 0, 0), Color("bfe6cf"), Vector3(0, 0, 90))
			k.torus(0.075, 0.09, Vector3(0.21, 0, 0), Color("bfe6cf"), Vector3(0, 0, 90))
		"mosquito_racket":
			k.torus(0.11, 0.14, Vector3(0, 0.12, 0), Color("ffdf3d"), Vector3(90, 0, 0), Vector3(1, 1, 1.15))
			for i in 5:
				k.box(Vector3(0.006, 0.24, 0.006), Vector3(-0.08 + i * 0.04, 0.12, 0), STEEL)
				k.box(Vector3(0.22, 0.006, 0.006), Vector3(0, 0.03 + i * 0.045, 0), STEEL)
			k.capsule(0.03, 0.24, Vector3(0, -0.13, 0), INK)
			k.ball(0.018, Vector3(0, -0.06, 0.03), RED)
		"bear":
			var c := Color("7a4a2a")
			var c2 := Color("d7a873")
			k.ball(0.62, Vector3(0, 0.95, 0), c, Vector3(1, 1.15, 0.9))
			k.ball(0.42, Vector3(0, 0.9, 0.28), c2, Vector3(1, 1.15, 0.7))
			k.ball(0.45, Vector3(0, 1.95, 0.1), c)
			k.ball(0.2, Vector3(0, 1.83, 0.48), c2, Vector3(1.1, 0.85, 1))
			k.ball(0.075, Vector3(0, 1.92, 0.66), INK, Vector3(1.3, 0.9, 0.8))
			k.torus(0.05, 0.075, Vector3(0, 1.76, 0.63), INK, Vector3(70, 0, 0), Vector3(1.2, 1, 0.5))
			for s in [-1.0, 1.0]:
				k.ball(0.15, Vector3(0.33 * s, 2.3, 0.05), c)
				k.ball(0.08, Vector3(0.33 * s, 2.3, 0.15), c2)
				k.ball(0.055, Vector3(0.17 * s, 2.03, 0.49), INK)
				k.ball(0.02, Vector3(0.17 * s + 0.02, 2.055, 0.535), WHT)
				k.capsule(0.19, 0.95, Vector3(0.62 * s, 1.25, 0.42), c, Vector3(68, -18 * s, 0))
				k.capsule(0.22, 0.6, Vector3(0.34 * s, 0.28, 0.05), c)
				k.ball(0.23, Vector3(0.34 * s, 0.13, 0.18), c, Vector3(1, 0.6, 1.4))
		# 23 library
		"thick_book":
			k.box(Vector3(0.26, 0.34, 0.12), Vector3.ZERO, Color("2f7d5b"))
			k.box(Vector3(0.25, 0.315, 0.09), Vector3(0.012, 0, 0), WHT)
			k.box(Vector3(0.03, 0.345, 0.125), Vector3(-0.12, 0, 0), Color("235f45"))
			k.box(Vector3(0.15, 0.03, 0.01), Vector3(0.01, 0.07, 0.062), GOLD)
			k.box(Vector3(0.1, 0.02, 0.01), Vector3(0.01, 0.02, 0.062), GOLD)
			for y in [-0.12, 0.12]:
				k.box(Vector3(0.035, 0.02, 0.13), Vector3(-0.12, y, 0), GOLD)
		"globe":
			k.ball(0.15, Vector3(0, 0.05, 0), Color("4a9fe8"))
			for p in [Vector3(0.06, 0.12, 0.1), Vector3(-0.09, 0.05, 0.08), Vector3(0.05, 0.0, 0.12), Vector3(-0.02, 0.14, -0.1), Vector3(0.12, 0.04, -0.05)]:
				k.ball(0.055, p, Color("6cc35a"), Vector3(1.1, 0.8, 0.8))
			k.torus(0.165, 0.185, Vector3(0, 0.05, 0), GOLD, Vector3(90, 0, 20))
			k.cyl(0.02, 0.02, 0.07, Vector3(0, -0.15, 0), GOLD)
			k.cyl(0.06, 0.11, 0.035, Vector3(0, -0.19, 0), WOOD)
		"desk_lamp":
			k.cyl(0.1, 0.12, 0.035, Vector3(0, -0.2, 0), Color("ffd23f"))
			k.capsule(0.014, 0.24, Vector3(0.04, -0.09, 0), GREY, Vector3(0, 0, -20))
			k.capsule(0.014, 0.22, Vector3(0.02, 0.09, 0), GREY, Vector3(0, 0, 34))
			k.cyl(0.03, 0.1, 0.13, Vector3(-0.07, 0.16, 0), Color("ffd23f"), Vector3(0, 0, -40))
			k.ball(0.045, Vector3(-0.11, 0.115, 0), Color("fff9c9"))
		"hush_sign":
			k.cyl(0.02, 0.02, 0.26, Vector3(0, -0.14, 0), WOOD)
			k.cyl(0.16, 0.16, 0.03, Vector3(0, 0.1, 0), RED, Vector3(90, 0, 0))
			k.cyl(0.135, 0.135, 0.034, Vector3(0, 0.1, 0), WHT, Vector3(90, 0, 0))
			k.ball(0.075, Vector3(0, 0.09, 0.02), Color("ff8fa0"), Vector3(1, 0.5, 0.3))
			k.capsule(0.02, 0.16, Vector3(0, 0.1, 0.035), SKIN)
		"bookshelf":
			k.box(Vector3(1.5, 2.7, 0.5), Vector3(0, 1.35, -0.06), Color("7a4a2a"))
			var cols := [RED, Color("3f8cff"), GOLD, Color("55b944"), Color("8d6bff"), Color("ff8a3d")]
			for r in 4:
				k.box(Vector3(1.4, 0.56, 0.42), Vector3(0, 0.45 + r * 0.63, 0.0), Color("4a2b18"))
				for i in 10:
					k.box(Vector3(0.11, 0.4 + (i * 7 + r * 3) % 4 * 0.035, 0.38), Vector3(-0.6 + i * 0.133, 0.4 + r * 0.63, 0.06), cols[(i + r * 2) % 6])
		# 24 flat-pack
		"toolbox":
			k.box(Vector3(0.38, 0.17, 0.19), Vector3(0, -0.05, 0), RED)
			k.box(Vector3(0.39, 0.05, 0.2), Vector3(0, 0.055, 0), Color("b02528"))
			k.torus(0.07, 0.095, Vector3(0, 0.08, 0), INK, Vector3(90, 0, 0))
			for x in [-0.1, 0.1]:
				k.box(Vector3(0.05, 0.06, 0.02), Vector3(x, 0.02, 0.1), GOLD)
		"spanner":
			k.box(Vector3(0.05, 0.3, 0.03), Vector3(0, -0.03, 0), STEEL)
			k.torus(0.03, 0.065, Vector3(0, -0.2, 0), STEEL, Vector3(90, 0, 0))
			for s in [-1.0, 1.0]:
				k.box(Vector3(0.04, 0.11, 0.035), Vector3(0.045 * s, 0.19, 0), STEEL, Vector3(0, 0, -12 * s))
			k.box(Vector3(0.12, 0.05, 0.035), Vector3(0, 0.12, 0), STEEL)
		"paint_roller":
			k.capsule(0.03, 0.2, Vector3(0, -0.15, 0), Color("3f8cff"))
			k.cyl(0.01, 0.01, 0.16, Vector3(0, 0.02, 0), STEEL)
			k.capsule(0.01, 0.2, Vector3(0.08, 0.1, 0), STEEL, Vector3(0, 0, 90))
			k.cyl(0.01, 0.01, 0.08, Vector3(0.17, 0.13, 0), STEEL)
			k.cyl(0.065, 0.065, 0.3, Vector3(0.0, 0.18, 0), Color("ff9ecb"), Vector3(0, 0, 90))
		"instruction_sheet":
			k.box(Vector3(0.28, 0.38, 0.012), Vector3.ZERO, WHT)
			k.box(Vector3(0.09, 0.09, 0.012), Vector3(-0.06, 0.1, 0.006), Color("8fc4ff"))
			k.box(Vector3(0.09, 0.09, 0.012), Vector3(0.06, 0.1, 0.006), Color("ffc58f"))
			k.box(Vector3(0.03, 0.012, 0.014), Vector3(0, 0.1, 0.008), INK)
			for i in 4:
				k.box(Vector3(0.2, 0.012, 0.012), Vector3(0, 0.0 - i * 0.04, 0.006), Color("9aa3b0"))
			k.box(Vector3(0.05, 0.05, 0.014), Vector3(0.08, -0.15, 0.006), RED, Vector3(0, 0, 45))
		"wrecking_ball":
			k.ball(0.62, Vector3.ZERO, Color("4a4f5e"))
			k.ball(0.16, Vector3(-0.22, 0.26, 0.46), Color("8a90a2"), Vector3(1.2, 0.8, 0.4))
			for i in 9:
				k.torus(0.045, 0.085, Vector3(0, 0.72 + i * 0.2, 0), STEEL, Vector3(90, 90 * (i % 2), 0), Vector3(0.8, 1, 1.4))
		"vacuum":
			k.ball(0.34, Vector3(0, 0.3, 0), Color("ff5a5a"), Vector3(0.9, 0.85, 1.25))
			k.cyl(0.2, 0.2, 0.5, Vector3(0, 0.36, -0.15), Color("c9d3e3"), Vector3(90, 0, 0))
			for s in [-1.0, 1.0]:
				k.cyl(0.16, 0.16, 0.08, Vector3(0.32 * s, 0.17, -0.2), INK, Vector3(0, 0, 90))
				k.ball(0.055, Vector3(0.12 * s, 0.5, 0.26), WHT)
				k.ball(0.028, Vector3(0.12 * s, 0.5, 0.31), INK)
			k.cyl(0.24, 0.1, 0.4, Vector3(0, 0.36, 0.62), Color("3b3450"), Vector3(90, 0, 0))
			k.cyl(0.2, 0.2, 0.01, Vector3(0, 0.36, 0.825), INK, Vector3(90, 0, 0))
		# 25 gaming
		"controller":
			k.box(Vector3(0.26, 0.12, 0.05), Vector3(0, 0.03, 0), Color("6a4fe0"))
			for s in [-1.0, 1.0]:
				k.capsule(0.055, 0.2, Vector3(0.13 * s, -0.02, 0), Color("6a4fe0"), Vector3(0, 0, 22 * s))
				k.cyl(0.028, 0.028, 0.04, Vector3(0.05 * s, 0.0, 0.035), INK, Vector3(90, 0, 0))
			for p in [[Vector3(0.12, 0.08, 0.03), GOLD], [Vector3(0.12, 0.03, 0.03), Color("55b944")], [Vector3(0.095, 0.055, 0.03), Color("3f8cff")], [Vector3(0.145, 0.055, 0.03), RED]]:
				k.ball(0.015, p[0], p[1])
			k.box(Vector3(0.06, 0.018, 0.02), Vector3(-0.12, 0.055, 0.025), WHT)
			k.box(Vector3(0.018, 0.06, 0.02), Vector3(-0.12, 0.055, 0.025), WHT)
		"headset":
			k.torus(0.14, 0.175, Vector3(0, 0.03, 0), INK, Vector3(90, 0, 0))
			for s in [-1.0, 1.0]:
				k.cyl(0.08, 0.08, 0.06, Vector3(0.16 * s, -0.04, 0), Color("22d3a5"), Vector3(0, 0, 90))
				k.cyl(0.06, 0.06, 0.05, Vector3(0.12 * s, -0.04, 0), INK, Vector3(0, 0, 90))
			k.capsule(0.01, 0.2, Vector3(0.1, -0.13, 0.08), INK, Vector3(50, 0, 60))
			k.ball(0.024, Vector3(0.02, -0.17, 0.14), RED)
		"energy_can":
			k.cyl(0.075, 0.075, 0.28, Vector3.ZERO, Color("1fd655"))
			k.cyl(0.06, 0.075, 0.03, Vector3(0, 0.155, 0), STEEL)
			k.cyl(0.077, 0.077, 0.05, Vector3(0, -0.09, 0), INK)
			k.box(Vector3(0.035, 0.1, 0.01), Vector3(0.012, 0.05, 0.075), GOLD, Vector3(0, 0, -24))
			k.box(Vector3(0.035, 0.1, 0.01), Vector3(-0.012, 0.0, 0.076), GOLD, Vector3(0, 0, -24))
			k.box(Vector3(0.07, 0.022, 0.01), Vector3(0, 0.025, 0.077), GOLD)
		"gaming_mouse":
			k.ball(0.13, Vector3.ZERO, Color("3b3450"), Vector3(0.8, 0.55, 1.25))
			k.box(Vector3(0.008, 0.03, 0.13), Vector3(0, 0.062, 0.08), INK, Vector3(24, 0, 0))
			k.cyl(0.026, 0.026, 0.02, Vector3(0, 0.068, 0.07), Color("22d3a5"), Vector3(0, 0, 90))
			k.torus(0.1, 0.112, Vector3(0, -0.02, 0), Color("22d3a5"), Vector3.ZERO, Vector3(0.95, 1, 1.45))
			k.capsule(0.01, 0.16, Vector3(0, 0.0, 0.22), INK, Vector3(90, 0, 0))
		"claw":
			k.cyl(0.04, 0.04, 3.0, Vector3(0, 1.8, 0), STEEL)
			k.ball(0.26, Vector3(0, 0.3, 0), Color("ff4fa0"))
			for i in 3:
				var a := i * TAU / 3.0 + 0.5
				k.capsule(0.055, 0.6, Vector3(cos(a) * 0.4, 0.1, sin(a) * 0.4), GOLD, Vector3(0, -rad_to_deg(a), 62))
				k.capsule(0.05, 0.6, Vector3(cos(a) * 0.56, -0.32, sin(a) * 0.56), GOLD, Vector3(0, -rad_to_deg(a), -18))
				k.ball(0.08, Vector3(cos(a) * 0.47, -0.6, sin(a) * 0.47), RED)
		# 26 dog park
		"frisbee":
			k.cyl(0.17, 0.2, 0.045, Vector3.ZERO, Color("ff8a1f"))
			k.torus(0.165, 0.205, Vector3(0, -0.012, 0), Color("e06a08"))
			k.cyl(0.1, 0.1, 0.05, Vector3(0, 0.002, 0), GOLD)
		"dog_bowl":
			k.cyl(0.14, 0.19, 0.11, Vector3(0, -0.02, 0), Color("3f8cff"))
			k.torus(0.11, 0.15, Vector3(0, 0.035, 0), Color("3f8cff"))
			for i in 9:
				k.ball(0.036, Vector3(cos(i * 2.4) * 0.07, 0.045 + (i % 3) * 0.012, sin(i * 2.4) * 0.07), Color("9a5a2c"))
			k.capsule(0.014, 0.08, Vector3(0, -0.02, 0.168), WHT, Vector3(0, 0, 90))
		"squeaky_bone":
			k.capsule(0.042, 0.28, Vector3.ZERO, Color("ffd9e6"), Vector3(0, 0, 90))
			for s in [-1.0, 1.0]:
				for y in [-0.045, 0.045]:
					k.ball(0.06, Vector3(0.15 * s, y, 0), Color("ffd9e6"))
			k.ball(0.026, Vector3(0, 0, 0.034), RED)
		"tennis_ball":
			k.ball(0.115, Vector3.ZERO, Color("d3ee3a"))
			k.torus(0.108, 0.12, Vector3(0.045, 0, 0), WHT, Vector3(0, 0, 70), Vector3(0.93, 1, 0.93))
			k.torus(0.108, 0.12, Vector3(-0.045, 0, 0), WHT, Vector3(0, 0, 110), Vector3(0.93, 1, 0.93))
		"puppy":
			_dog(k, Color("e8b06a"), Color("9a5a2c"))
		# 27 snow
		"snowball":
			k.ball(0.14, Vector3.ZERO, Color("dce8f5"))
			for i in 7:
				k.ball(0.045, Vector3(cos(i * 2.4), sin(i * 1.9) * 0.8, sin(i * 2.4)).normalized() * 0.115, Color("c6d8ea"))
		"shovel":
			k.capsule(0.018, 0.36, Vector3(0, 0.06, 0), WOOD)
			k.capsule(0.018, 0.13, Vector3(0, 0.25, 0), RED, Vector3(0, 0, 90))
			k.box(Vector3(0.2, 0.18, 0.02), Vector3(0, -0.18, 0), Color("3f8cff"), Vector3(-8, 0, 0))
			k.box(Vector3(0.2, 0.025, 0.03), Vector3(0, -0.27, 0.01), STEEL)
		"scarf":
			k.torus(0.08, 0.16, Vector3(0, 0.06, 0), RED, Vector3(14, 0, 0))
			for i in 5:
				k.box(Vector3(0.1, 0.055, 0.045), Vector3(0.06, -0.03 - i * 0.055, 0.12), RED if i % 2 else WHT, Vector3(0, 0, 5))
			for i in 4:
				k.capsule(0.008, 0.06, Vector3(0.025 + i * 0.025, -0.3, 0.12), WHT)
		"snowman_head":
			k.ball(0.17, Vector3(0, -0.04, 0), Color("e2ecf7"))
			k.cyl(0.0, 0.03, 0.16, Vector3(0, -0.04, 0.23), Color("ff8a1f"), Vector3(90, 0, 0))
			for s in [-1.0, 1.0]:
				k.ball(0.022, Vector3(0.06 * s, 0.02, 0.15), INK)
			for i in 5:
				k.ball(0.012, Vector3(-0.07 + i * 0.035, -0.11 - (0.02 if i in [1, 2, 3] else 0.0), 0.15), INK)
			k.cyl(0.17, 0.17, 0.02, Vector3(0, 0.1, 0), INK)
			k.cyl(0.105, 0.11, 0.14, Vector3(0, 0.17, 0), INK)
			k.cyl(0.113, 0.113, 0.035, Vector3(0, 0.125, 0), RED)
		# 28 gallery
		"paint_tube":
			k.cyl(0.07, 0.085, 0.24, Vector3(0, 0, 0), WHT, Vector3.ZERO, Vector3(1, 1, 0.75))
			k.cyl(0.083, 0.09, 0.09, Vector3(0, -0.06, 0), Color("8d3bff"), Vector3.ZERO, Vector3(1, 1, 0.78))
			k.box(Vector3(0.2, 0.03, 0.03), Vector3(0, -0.135, 0), STEEL)
			k.cyl(0.03, 0.03, 0.05, Vector3(0, 0.145, 0), INK)
			k.ball(0.035, Vector3(0, 0.19, 0), Color("8d3bff"), Vector3(1, 1.3, 1))
		"paintbrush":
			k.capsule(0.022, 0.32, Vector3(0, -0.1, 0), Color("ff8a3d"))
			k.cyl(0.03, 0.026, 0.08, Vector3(0, 0.09, 0), STEEL)
			k.ball(0.045, Vector3(0, 0.16, 0), Color("f2dcb0"), Vector3(0.9, 1.4, 0.7))
			k.ball(0.036, Vector3(0, 0.21, 0), Color("3f8cff"), Vector3(0.85, 1.4, 0.7))
		"gold_frame":
			k.box(Vector3(0.36, 0.28, 0.015), Vector3.ZERO, Color("9fd8ff"))
			k.box(Vector3(0.36, 0.1, 0.018), Vector3(0, -0.09, 0), Color("6cc35a"))
			k.ball(0.04, Vector3(0.1, 0.07, 0.008), GOLD, Vector3(1, 1, 0.2))
			for s in [-1.0, 1.0]:
				k.box(Vector3(0.46, 0.05, 0.045), Vector3(0, 0.16 * s, 0), GOLD)
				k.box(Vector3(0.05, 0.36, 0.045), Vector3(0.205 * s, 0, 0), GOLD)
				for y in [-0.16, 0.16]:
					k.ball(0.036, Vector3(0.205 * s, y, 0.015), Color("e09a10"))
		"marble_bust":
			var c := Color("e9ebf0")
			k.cyl(0.08, 0.1, 0.07, Vector3(0, -0.2, 0), GREY)
			k.ball(0.14, Vector3(0, -0.1, 0), c, Vector3(1.15, 0.75, 0.7))
			k.cyl(0.05, 0.06, 0.1, Vector3(0, 0.0, 0), c)
			k.ball(0.1, Vector3(0, 0.11, 0), c, Vector3(0.9, 1.15, 1))
			k.ball(0.022, Vector3(0, 0.1, 0.1), c, Vector3(0.8, 1.5, 1.2))
			for i in 9:
				var a := i * TAU / 9.0
				k.ball(0.035, Vector3(cos(a) * 0.08, 0.19, sin(a) * 0.08), Color("d5d8e0"))
			for s in [-1.0, 1.0]:
				k.ball(0.014, Vector3(0.036 * s, 0.125, 0.09), Color("b9bdc9"))
		# 29 quiz
		"buzzer":
			k.cyl(0.17, 0.19, 0.09, Vector3(0, -0.06, 0), STEEL)
			k.dome(0.14, Vector3(0, -0.02, 0), RED, Vector3(1, 0.85, 1))
			k.torus(0.135, 0.165, Vector3(0, -0.012, 0), GOLD)
			k.ball(0.03, Vector3(-0.05, 0.075, 0.05), Color("ff9a9a"), Vector3(1.3, 0.6, 1))
		"big_cheque":
			k.box(Vector3(0.52, 0.24, 0.015), Vector3.ZERO, Color("bfeccb"))
			k.box(Vector3(0.49, 0.21, 0.017), Vector3.ZERO, Color("e6fbe9"))
			_lines(k, 2, 0.26, 0.02, 0.05, 0.012, Color("6aa57a"), -0.08)
			k.box(Vector3(0.13, 0.06, 0.012), Vector3(0.16, 0.0, 0.007), WHT)
			k.box(Vector3(0.2, 0.03, 0.01), Vector3(-0.12, 0.075, 0.008), Color("2f8f4a"))
			for i in 3:
				k.torus(0.008, 0.018, Vector3(0.12 + i * 0.038, 0.0, 0.015), Color("2f8f4a"), Vector3(90, 0, 0))
			k.capsule(0.006, 0.13, Vector3(0.14, -0.075, 0.012), Color("3a63c9"), Vector3(0, 0, 80))
		"trophy":
			k.cyl(0.13, 0.05, 0.18, Vector3(0, 0.08, 0), GOLD)
			k.torus(0.11, 0.14, Vector3(0, 0.17, 0), Color("ffe07a"))
			k.cyl(0.02, 0.03, 0.09, Vector3(0, -0.05, 0), GOLD)
			k.box(Vector3(0.17, 0.08, 0.17), Vector3(0, -0.13, 0), Color("6b3a20"))
			k.box(Vector3(0.09, 0.035, 0.01), Vector3(0, -0.13, 0.087), GOLD)
			for s in [-1.0, 1.0]:
				k.torus(0.04, 0.06, Vector3(0.14 * s, 0.09, 0), GOLD, Vector3(90, 0, 0))
			for i in 5:
				var a := i * TAU / 5.0
				k.cyl(0.0, 0.02, 0.045, Vector3(sin(a) * 0.03, 0.09 + cos(a) * 0.03, 0.1), WHT, Vector3(0, 0, -rad_to_deg(a)))
		"cue_cards":
			for i in 4:
				k.box(Vector3(0.2, 0.3, 0.012), Vector3(-0.06 + i * 0.04, 0, i * 0.014), [Color("ff9ecb"), Color("9fd0ff"), Color("9fe8b0"), WHT][i], Vector3(0, 0, 18 - i * 12))
			k.torus(0.03, 0.05, Vector3(0.06, 0.05, 0.05), Color("8d6bff"), Vector3(90, 0, 0))
			k.box(Vector3(0.02, 0.05, 0.012), Vector3(0.072, -0.01, 0.05), Color("8d6bff"))
			k.ball(0.014, Vector3(0.078, -0.06, 0.052), Color("8d6bff"))
		# 30 court
		"gavel":
			k.capsule(0.022, 0.36, Vector3(0, -0.1, 0), WOOD)
			k.cyl(0.085, 0.085, 0.2, Vector3(0, 0.12, 0), Color("8a4a22"), Vector3(0, 0, 90))
			for s in [-1.0, 1.0]:
				k.cyl(0.095, 0.095, 0.035, Vector3(0.105 * s, 0.12, 0), Color("6b3516"), Vector3(0, 0, 90))
				k.torus(0.075, 0.095, Vector3(0.07 * s, 0.12, 0), GOLD, Vector3(0, 0, 90))
		"law_book":
			k.box(Vector3(0.28, 0.36, 0.1), Vector3.ZERO, Color("8c1f2f"))
			k.box(Vector3(0.27, 0.335, 0.075), Vector3(0.012, 0, 0), WHT)
			k.box(Vector3(0.02, 0.12, 0.01), Vector3(0, 0.03, 0.054), GOLD)
			k.box(Vector3(0.15, 0.014, 0.01), Vector3(0, 0.09, 0.054), GOLD)
			for s in [-1.0, 1.0]:
				k.ball(0.03, Vector3(0.07 * s, 0.045, 0.054), GOLD, Vector3(1, 0.6, 0.3))
			k.box(Vector3(0.09, 0.014, 0.01), Vector3(0, -0.035, 0.054), GOLD)
		"evidence_bag":
			k.box(Vector3(0.27, 0.32, 0.05), Vector3(0, -0.02, 0), Color("cfe6f2"))
			k.box(Vector3(0.28, 0.05, 0.06), Vector3(0, 0.14, 0), RED)
			k.box(Vector3(0.2, 0.05, 0.01), Vector3(0, 0.06, 0.028), WHT)
			k.torus(0.03, 0.05, Vector3(-0.03, -0.07, 0.028), GOLD, Vector3(90, 0, 0))
			k.capsule(0.012, 0.12, Vector3(0.05, -0.08, 0.028), Color("8a4a2c"), Vector3(0, 0, 40))
		"judge_wig":
			k.dome(0.16, Vector3(0, 0.03, 0), Color("ece6dc"), Vector3(1, 1, 1.05))
			for s in [-1.0, 1.0]:
				for i in 5:
					k.cyl(0.05, 0.05, 0.075, Vector3(0.135 * s, 0.06 - i * 0.07, 0.04), Color("fffaf0") if i % 2 else Color("d9d1c4"), Vector3(90, 0, 0))
			for i in 5:
				k.cyl(0.035, 0.035, 0.1, Vector3(0, 0.19 - absf(i - 2) * 0.02, -0.12 + i * 0.06), Color("fffaf0"), Vector3(0, 0, 90))
		# big attacks
		"chandelier":
			k.cyl(0.03, 0.03, 2.4, Vector3(0, 1.7, 0), GOLD)
			k.ball(0.2, Vector3(0, 0.45, 0), GOLD)
			k.torus(0.62, 0.72, Vector3.ZERO, GOLD)
			k.torus(0.3, 0.37, Vector3(0, 0.28, 0), GOLD)
			for i in 10:
				var a := i * TAU / 10.0
				var p := Vector3(cos(a) * 0.67, 0, sin(a) * 0.67)
				k.cyl(0.035, 0.035, 0.16, p + Vector3(0, 0.12, 0), WHT)
				k.ball(0.045, p + Vector3(0, 0.25, 0), Color("ffb638"), Vector3(0.8, 1.6, 0.8))
				k.ball(0.055, p + Vector3(0, -0.12, 0), Color("bfe8ff"), Vector3(0.8, 1.5, 0.8))
				k.cyl(0.012, 0.012, 0.42, Vector3(cos(a) * 0.5, 0.15, sin(a) * 0.5), GOLD, Vector3(sin(a) * 50, 0, -cos(a) * -50))
		"bus":
			k.box(Vector3(3.4, 1.7, 1.3), Vector3(0, 1.25, 0), RED)
			k.box(Vector3(3.44, 0.22, 1.34), Vector3(0, 0.78, 0), GOLD)
			k.box(Vector3(3.2, 0.12, 1.2), Vector3(0, 2.14, 0), Color("ff7a7a"))
			for i in 4:
				k.box(Vector3(0.62, 0.55, 1.33), Vector3(-0.85 + i * 0.75, 1.5, 0), Color("bfe8ff"))
			k.box(Vector3(0.05, 0.75, 1.12), Vector3(-1.7, 1.5, 0), Color("bfe8ff"))
			k.box(Vector3(0.06, 0.18, 0.9), Vector3(-1.71, 2.0, 0), INK)
			for z in [-0.42, 0.42]:
				k.ball(0.13, Vector3(-1.7, 0.72, z), Color("fff6a8"), Vector3(0.5, 1, 1))
				for x in [-1.05, 1.05]:
					k.cyl(0.34, 0.34, 0.22, Vector3(x, 0.34, z * 1.35), INK, Vector3(90, 0, 0))
					k.cyl(0.15, 0.15, 0.24, Vector3(x, 0.34, z * 1.35), STEEL, Vector3(90, 0, 0))
			k.box(Vector3(0.12, 0.14, 1.3), Vector3(-1.74, 0.5, 0), STEEL)
		"big_wave":
			for i in 9:
				var x := -1.6 + i * 0.4
				k.ball(0.5, Vector3(x, 0.7, 0), Color("2f9be0"), Vector3(0.75, 1.9, 0.9))
				k.ball(0.32, Vector3(x, 1.55, 0.28), Color("5cc0f5"), Vector3(0.9, 0.8, 1.2))
				k.ball(0.2, Vector3(x + 0.1, 1.72, 0.5), WHT, Vector3(1.2, 0.8, 1))
				k.ball(0.15, Vector3(x - 0.1, 1.48, 0.66), WHT)
				k.ball(0.22, Vector3(x, 0.12, 0.45), WHT, Vector3(1.3, 0.6, 1))
		"plane":
			k.capsule(0.42, 3.0, Vector3.ZERO, WHT, Vector3(0, 0, 90))
			k.box(Vector3(2.6, 0.1, 0.86), Vector3(0, -0.12, 0), Color("3f8cff"))
			k.box(Vector3(0.7, 0.07, 3.0), Vector3(0.1, -0.1, 0), STEEL, Vector3(0, 0, 0))
			k.box(Vector3(0.45, 0.8, 0.08), Vector3(1.35, 0.55, 0), Color("3f8cff"), Vector3(0, 0, -20))
			k.box(Vector3(0.4, 0.06, 1.2), Vector3(1.3, 0.12, 0), STEEL)
			for i in 6:
				k.ball(0.07, Vector3(-0.8 + i * 0.32, 0.12, 0.4), Color("7fc8ff"), Vector3(1, 1, 0.5))
			k.ball(0.3, Vector3(-1.32, 0.16, 0), Color("4a90d9"), Vector3(0.7, 0.6, 1))
			for z in [-0.75, 0.75]:
				k.cyl(0.17, 0.17, 0.5, Vector3(-0.05, -0.28, z), RED, Vector3(0, 0, 90))
		"treadmill":
			k.box(Vector3(0.95, 0.16, 2.0), Vector3(0, 0.08, 0), GREY)
			k.box(Vector3(0.7, 0.02, 1.95), Vector3(0, 0.17, 0), INK)
			for i in 7:
				k.box(Vector3(0.7, 0.006, 0.05), Vector3(0, 0.183, -0.85 + i * 0.28), Color("565a68"))
			for s in [-1.0, 1.0]:
				k.box(Vector3(0.1, 0.05, 2.0), Vector3(0.43 * s, 0.18, 0), Color("ff8a3d"))
				k.capsule(0.03, 1.1, Vector3(0.46 * s, 0.7, -0.85), STEEL)
			k.box(Vector3(1.0, 0.36, 0.08), Vector3(0, 1.3, -0.85), INK, Vector3(-20, 0, 0))
			k.box(Vector3(0.6, 0.22, 0.02), Vector3(0, 1.3, -0.8), Color("7dff9a"), Vector3(-20, 0, 0))
