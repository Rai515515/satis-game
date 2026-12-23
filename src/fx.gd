# Freeze frames, slow motion, camera shake and flying bits.
extends Node3D

const T := preload("res://src/tuning.gd")
const Kit := preload("res://src/mesh_kit.gd")

var reduced_shake := false
var freeze := 0.0
var slow := 0.0
var trauma := 0.0
var _bits: Array = []
var _meshes := {}
var _t := 0.0

func hit(strength: float) -> void:
	freeze = maxf(freeze, lerpf(T.FREEZE_MIN, T.FREEZE_MAX, strength))
	var strong := strength >= T.STRONG_HIT
	trauma = minf(1.0, trauma + (T.SHAKE_STRONG if strong else T.SHAKE_LIGHT))
	if strong:
		slow = T.SLOWMO_TIME

# Returns how much game time passes for this much real time.
func advance(delta: float) -> float:
	_t += delta
	trauma = maxf(0.0, trauma - delta * T.SHAKE_DECAY)
	if freeze > 0.0:
		freeze -= delta
		return 0.0
	if slow > 0.0:
		slow -= delta
		return delta * T.SLOWMO_SCALE
	return delta

func shake_offset() -> Vector3:
	var amount := trauma * trauma * T.SHAKE_MAX_OFFSET
	if reduced_shake:
		amount *= T.REDUCED_SHAKE
	return Vector3(sin(_t * 71.0), sin(_t * 89.0 + 1.7), 0.0) * amount

func _mesh(color: Color) -> Mesh:
	var key := color.to_html()
	if not _meshes.has(key):
		var k := Kit.new()
		k.box(Vector3.ONE, Vector3.ZERO, color)
		var mi := k.commit(false, true)
		_meshes[key] = mi.mesh
		mi.free()
	return _meshes[key]

func burst(pos: Vector3, color: Color, count: int, speed := 2.0, size := 0.035, gravity := 7.0, life := 0.8) -> void:
	for i in count:
		if _bits.size() > 90:
			return
		var mi := MeshInstance3D.new()
		mi.mesh = _mesh(color)
		mi.scale = Vector3.ONE * size * randf_range(0.6, 1.5)
		mi.position = pos
		add_child(mi)
		var dir := Vector3(randf_range(-1, 1), randf_range(-0.3, 1.2), randf_range(-0.6, 1)).normalized()
		_bits.append({"n": mi, "v": dir * speed * randf_range(0.5, 1.3), "g": gravity, "life": life * randf_range(0.7, 1.2)})

func confetti(at: Vector3, count: int) -> void:
	var colors := ["ff4f79", "ffd23f", "3f9cff", "55b944", "b79cff"]
	for i in 5:
		burst(at, Color(colors[i]), int(count / 5.0), 2.6, 0.045, 2.5, 1.5)

func step(dt: float) -> void:
	for i in range(_bits.size() - 1, -1, -1):
		var b: Dictionary = _bits[i]
		var n: Node3D = b.n
		b.life -= dt
		b.v.y -= b.g * dt
		n.position += b.v * dt
		n.rotate_x(dt * 7.0)
		if n.position.y < 0.02:
			n.position.y = 0.02
			b.v *= 0.5
		if b.life <= 0.0:
			n.queue_free()
			_bits.remove_at(i)

func clear() -> void:
	for b in _bits:
		b.n.queue_free()
	_bits.clear()
	freeze = 0.0
	slow = 0.0
	trauma = 0.0
