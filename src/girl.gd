# Her: the full girl (intros, specials, end card) and her two first-person hands.
extends Node3D

const M := preload("res://src/models.gd")
const HAND := 0.56          # size of the first-person hands
const MOODS := ["angry", "furious", "happy", "evil_smile", "disgusted"]

var body: Node3D
var mesh: MeshInstance3D
var player: AnimationPlayer
var shadow: MeshInstance3D
var hands_root: Node3D
var hands: Array = []      # [left, right]
var glow: MeshInstance3D   # furious fist
var _mood := "angry"
var _weights := {}
var _anim: Array = [{}, {}]
var _charge := 0.0
var _follow = null          # Vector3 while grabbing
var _clock := 0.0

func _ready() -> void:
	body = M.make("girl")
	add_child(body)
	mesh = body.find_child("girl", true, false)
	M.toon(mesh, 0.0065)
	player = body.find_child("AnimationPlayer", true, false)
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for n in ["idle", "talk", "point", "victory"]:
		player.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	for m in MOODS:
		_weights[m] = 0.0
	shadow = M.blob_shadow(0.55)
	shadow.position.y = 0.02
	add_child(shadow)
	play("idle")

func play(n: String) -> void:
	if player.current_animation != n:
		player.play(n, 0.15)

func mood(n: String) -> void:
	_mood = n

func build_hands(camera: Camera3D) -> void:
	hands_root = Node3D.new()
	camera.add_child(hands_root)
	var model := M.make("girl_hands")
	M.toon(model, 0.004)
	for i in 2:
		var n := Node3D.new()
		hands_root.add_child(n)
		var src := model.find_child("hand_l" if i == 0 else "hand_r", true, false) as Node3D
		src.get_parent().remove_child(src)
		src.owner = null
		src.transform = Transform3D(Basis.from_scale(Vector3.ONE * HAND), Vector3.ZERO)
		n.add_child(src)
		hands.append(n)
	model.free()

func _rest(i: int) -> Transform3D:
	var s := -1.0 if i == 0 else 1.0
	var bob := sin(_clock * 2.2 + i) * 0.006
	return Transform3D(Basis.from_euler(Vector3(0.45, 0.3 * s, -0.25 * s)), Vector3(0.2 * s, -0.315 + bob, -0.66)) * Transform3D(Basis.from_scale(Vector3.ONE * 0.72))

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
	if visible:
		player.advance(dt)
		for m in MOODS:
			_weights[m] = move_toward(_weights[m], 1.0 if m == _mood else 0.0, dt * 8.0)
			mesh.set("blend_shapes/" + m, _weights[m])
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
