# Builds chunky cartoon models out of simple shapes, merged into one mesh each.
extends RefCounted

static var _mat: StandardMaterial3D
static var _mat_outline: StandardMaterial3D
static var _mat_flat: StandardMaterial3D

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()
var _i := PackedInt32Array()

static func material(outline := false) -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.vertex_color_use_as_albedo = true
		_mat.vertex_color_is_srgb = true
		_mat.roughness = 1.0
		_mat.metallic_specular = 0.15
		_mat.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
		var line := StandardMaterial3D.new()
		line.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		line.albedo_color = Color(0.22, 0.12, 0.14)
		line.cull_mode = BaseMaterial3D.CULL_FRONT
		line.grow = true
		line.grow_amount = 0.012
		_mat_outline = _mat.duplicate()
		_mat_outline.next_pass = line
		_mat_flat = StandardMaterial3D.new()
		_mat_flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat_flat.vertex_color_use_as_albedo = true
		_mat_flat.vertex_color_is_srgb = true
	return _mat_outline if outline else _mat

func add(prim: PrimitiveMesh, xf: Transform3D, color: Color) -> void:
	var a := prim.get_mesh_arrays()
	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var base := _v.size()
	var nb := xf.basis.inverse().transposed()
	for k in verts.size():
		_v.append(xf * verts[k])
		_n.append((nb * norms[k]).normalized())
		_c.append(color)
	for k in idx:
		_i.append(base + k)

static func _xf(pos: Vector3, rot: Vector3, scl := Vector3.ONE) -> Transform3D:
	var b := Basis.from_euler(rot * (PI / 180.0))
	return Transform3D(b * Basis.from_scale(scl), pos)

func box(size: Vector3, pos: Vector3, color: Color, rot := Vector3.ZERO) -> RefCounted:
	var m := BoxMesh.new()
	m.size = size
	add(m, _xf(pos, rot), color)
	return self

func ball(r: float, pos: Vector3, color: Color, scl := Vector3.ONE, rot := Vector3.ZERO) -> RefCounted:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 16
	m.rings = 8
	add(m, _xf(pos, rot, scl), color)
	return self

# A ball with coloured wedges, like a beach ball.
func wedges(r: float, colors: Array) -> RefCounted:
	var n := colors.size() * 3
	for i in n:
		for j in 10:
			var quad := []
			for c in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
				var a: float = c[0] * TAU / n
				var b: float = c[1] * PI / 10.0
				quad.append(Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a)))
			var base := _v.size()
			for q in quad:
				_v.append(q * r)
				_n.append(q)
				_c.append(colors[int(i / 3.0)])
			_i.append_array([base, base + 2, base + 1, base, base + 3, base + 2])
	return self

func dome(r: float, pos: Vector3, color: Color, scl := Vector3.ONE, rot := Vector3.ZERO) -> RefCounted:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r
	m.is_hemisphere = true
	m.radial_segments = 16
	m.rings = 6
	add(m, _xf(pos, rot, scl), color)
	return self

func cyl(top: float, bottom: float, h: float, pos: Vector3, color: Color, rot := Vector3.ZERO, scl := Vector3.ONE) -> RefCounted:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = h
	m.radial_segments = 14
	m.rings = 1
	add(m, _xf(pos, rot, scl), color)
	return self

func capsule(r: float, h: float, pos: Vector3, color: Color, rot := Vector3.ZERO, scl := Vector3.ONE) -> RefCounted:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = max(h, r * 2.0)
	m.radial_segments = 14
	m.rings = 4
	add(m, _xf(pos, rot, scl), color)
	return self

func torus(inner: float, outer: float, pos: Vector3, color: Color, rot := Vector3.ZERO, scl := Vector3.ONE) -> RefCounted:
	var m := TorusMesh.new()
	m.inner_radius = inner
	m.outer_radius = outer
	m.rings = 18
	m.ring_segments = 8
	add(m, _xf(pos, rot, scl), color)
	return self

func commit(outline := false, unshaded := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if _v.is_empty():
		return mi
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _v
	a[Mesh.ARRAY_NORMAL] = _n
	a[Mesh.ARRAY_COLOR] = _c
	a[Mesh.ARRAY_INDEX] = _i
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var m := material(outline)
	am.surface_set_material(0, _mat_flat if unshaded else m)
	mi.mesh = am
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
