# Her: the full girl (intros and specials) and her two first-person hands.
extends Node3D

const Kit := preload("res://src/mesh_kit.gd")
const M := preload("res://src/models.gd")

const DRESS := Color("ff6fa5")
const G_HAIR := Color("2e1a2e")
const G_SKIN := Color("e8a57c")

var body: Node3D
var head: Node3D
var point_arm: Node3D
var faces := {}
var hands_root: Node3D
var hands: Array = []      # [left, right]
var _anim: Array = [{}, {}]
var _charge := 0.0
var _follow = null          # Vector3 while grabbing
var _clock := 0.0

func _ready() -> void:
	body = M.external("girl")
	if body == null:
		body = _build_body()
	add_child(body)

func _build_body() -> Node3D:
	var root := Node3D.new()
	var k := Kit.new()
	for s in [-1.0, 1.0]:
		k.capsule(0.065, 0.62, Vector3(0.09 * s, 0.34, 0), G_SKIN)
		k.capsule(0.07, 0.2, Vector3(0.09 * s, 0.05, 0.04), Color("ffcc33"), Vector3(90, 0, 0), Vector3(1, 1, 0.75))
	k.cyl(0.15, 0.3, 0.52, Vector3(0, 0.8, 0), DRESS)
	k.capsule(0.15, 0.48, Vector3(0, 1.14, 0), DRESS, Vector3.ZERO, Vector3(1.1, 1, 0.8))
	k.cyl(0.162, 0.162, 0.05, Vector3(0, 1.02, 0), Color("fff3df"), Vector3.ZERO, Vector3(1.05, 1, 0.82))
	k.cyl(0.055, 0.055, 0.12, Vector3(0, 1.4, 0), G_SKIN)
	k.capsule(0.052, 0.6, Vector3(-0.22, 1.08, 0), G_SKIN, Vector3(0, 0, -14))
	k.ball(0.06, Vector3(-0.29, 0.8, 0), G_SKIN)
	k.ball(0.08, Vector3(-0.17, 1.28, 0), DRESS)
	k.ball(0.08, Vector3(0.17, 1.28, 0), DRESS)
	root.add_child(k.commit(true))
	head = Node3D.new()
	head.position = Vector3(0, 1.62, 0)
	root.add_child(head)
	k = Kit.new()
	k.ball(0.19, Vector3.ZERO, G_SKIN, Vector3(0.97, 1.02, 0.95))
	k.dome(0.205, Vector3(0, 0.02, -0.015), G_HAIR, Vector3(1.03, 1.75, 1.03), Vector3(-20, 0, 0))
	k.ball(0.19, Vector3(0, -0.02, -0.08), G_HAIR, Vector3(1.15, 1.2, 0.8))
	k.ball(0.11, Vector3(0, 0.24, -0.06), G_HAIR)
	k.torus(0.06, 0.085, Vector3(0, 0.19, -0.05), Color("ffcc33"))
	for s in [-1.0, 1.0]:
		k.capsule(0.05, 0.34, Vector3(0.175 * s, -0.08, 0.02), G_HAIR, Vector3(0, 0, 6 * s))
		k.ball(0.024, Vector3(0.19 * s, -0.08, 0.08), Color("ffcc33"))
		k.ball(0.03, Vector3(0.11 * s, -0.05, 0.155), Color("ff8f8f"), Vector3(1, 0.6, 0.35))
	k.ball(0.022, Vector3(0, -0.02, 0.182), G_SKIN.darkened(0.08))
	head.add_child(k.commit(true))
	for mood in ["angry", "happy"]:
		var f := Kit.new()
		for s in [-1.0, 1.0]:
			var e := Vector3(0.068 * s, 0.035, 0.172)
			if mood == "angry":
				f.ball(0.042, e, M.WHITE, Vector3(1, 1, 0.45))
				f.ball(0.024, e + Vector3(0, -0.004, 0.018), M.DARK, Vector3(1, 1, 0.5))
				f.box(Vector3(0.082, 0.018, 0.02), e + Vector3(0, 0.055, 0.008), M.DARK, Vector3(0, 0, 22 * s))
				f.box(Vector3(0.05, 0.012, 0.015), e + Vector3(0.03 * s, 0.028, 0.018), M.DARK, Vector3(0, 0, 25 * s))
			else:
				f.box(Vector3(0.05, 0.016, 0.02), e + Vector3(-0.018, 0, 0.012), M.DARK, Vector3(0, 0, 30))
				f.box(Vector3(0.05, 0.016, 0.02), e + Vector3(0.018, 0, 0.012), M.DARK, Vector3(0, 0, -30))
		if mood == "angry":
			f.box(Vector3(0.07, 0.016, 0.02), Vector3(0, -0.085, 0.172), M.DARK)
		else:
			f.ball(0.045, Vector3(0, -0.082, 0.158), M.DARK, Vector3(1.25, 0.8, 0.45))
			f.ball(0.026, Vector3(0, -0.097, 0.172), M.RED, Vector3(1.2, 0.6, 0.4))
		var mesh := f.commit()
		head.add_child(mesh)
		faces[mood] = mesh
	point_arm = Node3D.new()
	point_arm.position = Vector3(0.2, 1.27, 0)
	root.add_child(point_arm)
	k = Kit.new()
	k.capsule(0.052, 0.58, Vector3(0, -0.28, 0), G_SKIN)
	k.ball(0.062, Vector3(0, -0.57, 0), G_SKIN)
	k.capsule(0.02, 0.11, Vector3(0, -0.65, 0), G_SKIN)
	point_arm.add_child(k.commit(true))
	mood("angry")
	return root

func mood(name: String) -> void:
	for f in faces:
		faces[f].visible = f == name

# Arm up and pointing (specials), or resting.
func point(on: bool) -> void:
	if point_arm != null:
		point_arm.rotation = Vector3(-1.7, 0, 0.25) if on else Vector3(0, 0, 0.24)

func build_hands(camera: Camera3D) -> void:
	hands_root = Node3D.new()
	camera.add_child(hands_root)
	var ext := M.external("girl_hands")
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var n := Node3D.new()
		hands_root.add_child(n)
		var src: Node3D = null
		if ext != null:
			src = ext.find_child("hand_l" if i == 0 else "hand_r", true, false) as Node3D
		if src != null:
			src.get_parent().remove_child(src)
			src.owner = null
			src.transform = Transform3D.IDENTITY
			n.add_child(src)
		else:
			var k := Kit.new()
			k.ball(0.052, Vector3(0, 0, 0), G_SKIN, Vector3(1, 0.62, 1.15))
			for f in 4:
				var x := (f - 1.5) * 0.025
				k.capsule(0.0135, 0.085 - absf(f - 1.5) * 0.008, Vector3(x, 0.004, -0.085), G_SKIN, Vector3(90, 0, 0))
				k.ball(0.0085, Vector3(x, 0.016, -0.115 + absf(f - 1.5) * 0.006), DRESS, Vector3(1, 0.5, 1.3))
			k.capsule(0.017, 0.085, Vector3(-0.055 * s, -0.004, -0.028), G_SKIN, Vector3(90, 32 * s, 0))
			k.capsule(0.038, 0.14, Vector3(0, -0.004, 0.105), G_SKIN, Vector3(90, 0, 0))
			k.torus(0.034, 0.048, Vector3(0, -0.004, 0.11), Color("ffcc33"), Vector3(90, 0, 0))
			k.capsule(0.052, 0.3, Vector3(0, -0.012, 0.29), DRESS, Vector3(84, 0, 0))
			n.add_child(k.commit(true))
		hands.append(n)
	if ext != null:
		ext.free()

func _rest(i: int) -> Transform3D:
	var s := -1.0 if i == 0 else 1.0
	var bob := sin(_clock * 2.2 + i) * 0.006
	return Transform3D(Basis.from_euler(Vector3(0.45, 0.3 * s, -0.25 * s)), Vector3(0.175 * s, -0.35 + bob, -0.62)) * Transform3D(Basis.from_scale(Vector3.ONE * 0.72))

# style: slap, punch, swipe, throw
func act(style: String, camera: Camera3D, target: Vector3, dir := Vector2.ZERO) -> void:
	if hands.is_empty():
		return
	var local := camera.to_local(target)
	var i := 0 if local.x < 0.0 else 1
	if style == "swipe" and dir.x != 0.0:
		i = 0 if dir.x > 0.0 else 1
	_anim[i] = {"t": 0.0, "style": style, "to": local, "dir": dir}
	_follow = null

func charge(level: float) -> void:
	_charge = level

func follow(camera: Camera3D, world) -> void:
	_follow = null if world == null else camera.to_local(world)

func step(dt: float) -> void:
	_clock += dt
	if head != null:
		head.rotation.z = sin(_clock * 1.7) * 0.04
	for i in hands.size():
		var xf := _rest(i)
		var a: Dictionary = _anim[i]
		if not a.is_empty():
			a.t += dt
			var t: float = a.t
			var k := clampf(t / 0.07, 0.0, 1.0) if t < 0.12 else clampf(1.0 - (t - 0.12) / 0.2, 0.0, 1.0)
			var s := -1.0 if i == 0 else 1.0
			var to: Vector3 = a.to + Vector3(0.13 * s, -0.07, 0)     # beside the spot, not over his face
			var b := Basis.from_euler(Vector3(1.25, 0, 0.5 * s))
			if a.style == "punch":
				b = Basis.from_euler(Vector3(0.1, 0, 1.4 * s))
			elif a.style == "swipe":
				b = Basis.from_euler(Vector3(0.9, a.dir.x * 0.9, -a.dir.x * 1.2))
				to += Vector3(a.dir.x, -a.dir.y, 0) * (t - 0.07) * 4.0
			var depth := maxf(0.5, -to.z)
			var big := depth / 0.62 * 0.34
			var goal := Transform3D(b * Basis.from_scale(Vector3.ONE * lerpf(0.72, big, k)), to + b * Vector3(0, 0, 0.05 * big))
			xf.origin = xf.origin.lerp(goal.origin, k)
			xf.basis = xf.basis.orthonormalized().slerp(b.orthonormalized(), k) * Basis.from_scale(Vector3.ONE * lerpf(0.72, big, k))
			if t > 0.32:
				_anim[i] = {}
		elif _follow != null and i == (0 if _follow.x < 0.0 else 1):
			var depth := maxf(0.5, -_follow.z)
			xf = Transform3D(Basis.from_euler(Vector3(0.9, 0, 0)) * Basis.from_scale(Vector3.ONE * depth / 0.62 * 0.34), _follow + Vector3(0, -0.12, 0.05))
		elif _charge > 0.0 and i == 1:
			xf.origin += Vector3(0.02, 0.09, 0.02) * _charge + Vector3(randf() - 0.5, randf() - 0.5, 0) * 0.014 * _charge
			xf.basis = xf.basis * Basis.from_scale(Vector3.ONE * (1.0 + 0.4 * _charge))
		hands[i].transform = xf

func show_hands(on: bool) -> void:
	if hands_root != null:
		hands_root.visible = on
