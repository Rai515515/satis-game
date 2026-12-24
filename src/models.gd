# Loads assets/models/<name>.glb and gives it the game's look.
extends RefCounted

const Kit := preload("res://src/mesh_kit.gd")
const Extra := preload("res://src/extra_models.gd")
const DIR := "res://assets/models/"

const DARK := Color("33202a")
const WHITE := Color("fffaf0")

static var _lines := {}
static var _shadow_mat: StandardMaterial3D

static func exists(model_name: String) -> bool:
	return ResourceLoader.exists(DIR + model_name + ".glb") or Extra.has(model_name)

static func make(model_name: String) -> Node3D:
	if ResourceLoader.exists(DIR + model_name + ".glb"):
		var res = load(DIR + model_name + ".glb")
		if res is PackedScene:
			return res.instantiate()
	if Extra.has(model_name):
		return Extra.build(model_name)
	var root := Node3D.new()
	root.name = model_name
	var k := Kit.new()
	match model_name:
		"watermelon_split":
			k.dome(0.17, Vector3.ZERO, Color("2f8f3a"), Vector3.ONE, Vector3(180, 0, 0))
			k.cyl(0.16, 0.16, 0.012, Vector3(0, 0.004, 0), Color("ff5566"))
			for a in 6:
				k.ball(0.014, Vector3(cos(a) * 0.08, 0.014, sin(a) * 0.08), DARK, Vector3(1, 0.5, 1.6))
		"toast":
			k.box(Vector3(0.2, 0.2, 0.05), Vector3.ZERO, Color("a8642c"))
			k.box(Vector3(0.16, 0.16, 0.056), Vector3.ZERO, Color("f0c27a"))
			k.capsule(0.05, 0.22, Vector3(0, 0.1, 0), Color("a8642c"), Vector3(0, 0, 90), Vector3(0.55, 1, 0.5))
		"letter_k":
			k.ball(0.17, Vector3.ZERO, Color("34c759"), Vector3(1.15, 0.9, 0.35))
			k.box(Vector3(0.035, 0.17, 0.03), Vector3(-0.045, 0, 0.06), WHITE)
			k.box(Vector3(0.03, 0.1, 0.03), Vector3(0.012, 0.035, 0.06), WHITE, Vector3(0, 0, -45))
			k.box(Vector3(0.03, 0.1, 0.03), Vector3(0.012, -0.035, 0.06), WHITE, Vector3(0, 0, 45))
		"slice":
			k.cyl(0.0, 0.16, 0.24, Vector3.ZERO, Color("ffc94d"), Vector3(180, 0, 0), Vector3(1, 1, 0.18))
			k.capsule(0.035, 0.3, Vector3(0, 0.12, 0), Color("c98242"), Vector3(0, 0, 90))
			for p in [Vector3(-0.05, 0.05, 0.025), Vector3(0.05, 0.03, 0.025), Vector3(0, -0.04, 0.02)]:
				k.ball(0.028, p, Color("e0452f"), Vector3(1, 1, 0.4))
		_:
			k.box(Vector3(0.25, 0.25, 0.25), Vector3.ZERO, Color("ff7aa8"))
			push_warning("No model called " + model_name)
	root.add_child(k.commit(true))
	return root

static func meshes(root: Node) -> Array:
	var out := root.find_children("*", "MeshInstance3D", true, false)
	if root is MeshInstance3D:
		out.append(root)
	return out

# Thin dark outline and a soft light edge.
static func toon(root: Node, width := 0.0) -> void:
	for m in meshes(root):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if m.mesh == null or m.mesh.get_surface_count() == 0:
			continue
		var mat = m.mesh.surface_get_material(0)
		if not mat is StandardMaterial3D:
			continue
		mat.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
		mat.metallic_specular = 0.2
		mat.rim_enabled = true
		mat.rim = 0.35
		mat.rim_tint = 0.6
		if width > 0.0:
			var key := snappedf(width, 0.0005)
			if not _lines.has(key):
				var line := StandardMaterial3D.new()
				line.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				line.albedo_color = Color(0.2, 0.1, 0.12)
				line.cull_mode = BaseMaterial3D.CULL_FRONT
				line.grow = true
				line.grow_amount = key
				_lines[key] = line
			mat.next_pass = _lines[key]

# Rooms already have their light painted in.
static func painted(root: Node) -> void:
	for m in meshes(root):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat = m.mesh.surface_get_material(0)
		if mat is StandardMaterial3D:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

# Size of a model, from all its pieces.
static func bounds(root: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for m in meshes(root):
		var xf := Transform3D.IDENTITY
		var n: Node = m
		while n != root and n is Node3D:
			xf = n.transform * xf
			n = n.get_parent()
		var b: AABB = xf * m.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out

# Soft round shadow on the floor.
static func blob_shadow(radius: float) -> MeshInstance3D:
	if _shadow_mat == null:
		var g := Gradient.new()
		g.set_color(0, Color(0.12, 0.05, 0.1, 0.5))
		g.set_color(1, Color(0.12, 0.05, 0.1, 0.0))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(0.5, 0.0)
		t.width = 64
		t.height = 64
		_shadow_mat = StandardMaterial3D.new()
		_shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_shadow_mat.albedo_texture = t
	var q := PlaneMesh.new()
	q.size = Vector2(radius * 2.0, radius * 1.5)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = _shadow_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

static func star(size: float) -> MeshInstance3D:
	var s := Kit.new()
	for j in 5:
		var a := j * TAU / 5.0
		s.cyl(0.0, size * 0.36, size, Vector3(sin(a) * size * 0.55, cos(a) * size * 0.55, 0), Color("ffd23f"), Vector3(0, 0, -rad_to_deg(a)))
	s.ball(size * 0.42, Vector3.ZERO, Color("ffd23f"))
	return s.commit(false, true)

# See-through coloured shape for bubbles, glass and sound rings.
static func glass(mesh: Mesh, color: Color) -> MeshInstance3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = color
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
