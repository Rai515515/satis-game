# Him. A 16-point body simulation drives the bones of assets/models/guy.glb.
# He cannot be hurt. Limits on the joints keep him looking like a character, not a rag.
extends Node3D

const T := preload("res://src/tuning.gd")
const Kit := preload("res://src/mesh_kit.gd")
const M := preload("res://src/models.gd")

enum { PELVIS, CHEST, NECK, HEAD, SH_L, SH_R, EL_L, EL_R, HA_L, HA_R, HIP_L, HIP_R, KN_L, KN_R, FT_L, FT_R }

# Joints of guy.glb, except HEAD, which is the middle of his (big) head.
const REST := [
	Vector3(0, 0.92, 0), Vector3(0, 1.28, 0), Vector3(0, 1.46, 0), Vector3(0, 2.0, 0),
	Vector3(-0.24, 1.38, 0), Vector3(0.24, 1.38, 0), Vector3(-0.37, 1.11, 0), Vector3(0.37, 1.11, 0),
	Vector3(-0.41, 0.84, 0.02), Vector3(0.41, 0.84, 0.02), Vector3(-0.13, 0.89, 0), Vector3(0.13, 0.89, 0),
	Vector3(-0.15, 0.50, 0.01), Vector3(0.15, 0.50, 0.01), Vector3(-0.16, 0.08, 0.02), Vector3(0.16, 0.08, 0.02)]
const RADIUS := [0.17, 0.19, 0.1, 0.33, 0.1, 0.1, 0.07, 0.07, 0.08, 0.08, 0.1, 0.1, 0.08, 0.08, 0.08, 0.08]
const HEAD_JOINT := 0.426          # where the head bone sits between NECK and HEAD
const BONES := [
	[PELVIS, CHEST], [CHEST, NECK], [NECK, HEAD], [CHEST, SH_L], [CHEST, SH_R], [NECK, SH_L], [NECK, SH_R],
	[SH_L, SH_R], [SH_L, PELVIS], [SH_R, PELVIS], [PELVIS, HIP_L], [PELVIS, HIP_R], [HIP_L, HIP_R],
	[HIP_L, CHEST], [HIP_R, CHEST], [SH_L, EL_L], [EL_L, HA_L], [SH_R, EL_R], [EL_R, HA_R],
	[HIP_L, KN_L], [KN_L, FT_L], [HIP_R, KN_R], [KN_R, FT_R]]
# keep limbs, neck and waist from folding too far: [a, b, smallest distance]
const APART := [[SH_L, HA_L, 0.24], [SH_R, HA_R, 0.24], [HIP_L, FT_L, 0.42], [HIP_R, FT_R, 0.42],
	[HEAD, PELVIS, 0.96], [HEAD, CHEST, 0.67], [HEAD, SH_L, 0.55], [HEAD, SH_R, 0.55], [FT_L, FT_R, 0.18], [KN_L, KN_R, 0.18],
	[NECK, PELVIS, 0.47], [HA_L, CHEST, 0.27], [HA_R, CHEST, 0.27], [SH_L, HIP_L, 0.42], [SH_R, HIP_R, 0.42]]
# tap zones: [a, b, from, to, radius, zone, bone]
const ZONES := [
	[HEAD, HEAD, 0.0, 0.0, 0.36, "head", "head"],
	[CHEST, NECK, -0.15, 0.5, 0.19, "chest", "chest"],
	[PELVIS, CHEST, 0.3, 0.75, 0.18, "belly", "chest"],
	[PELVIS, PELVIS, 0.0, 0.0, 0.17, "hips", "hips"],
	[SH_L, EL_L, 0.2, 1.0, 0.085, "arm", "upper_arm_l"], [EL_L, HA_L, 0.0, 0.75, 0.075, "arm", "forearm_l"],
	[SH_R, EL_R, 0.2, 1.0, 0.085, "arm", "upper_arm_r"], [EL_R, HA_R, 0.0, 0.75, 0.075, "arm", "forearm_r"],
	[HA_L, HA_L, 0.0, 0.0, 0.1, "hand", "hand_l"], [HA_R, HA_R, 0.0, 0.0, 0.1, "hand", "hand_r"],
	[HIP_L, KN_L, 0.15, 1.0, 0.1, "leg", "thigh_l"], [KN_L, FT_L, 0.0, 0.8, 0.085, "leg", "shin_l"],
	[HIP_R, KN_R, 0.15, 1.0, 0.1, "leg", "thigh_r"], [KN_R, FT_R, 0.0, 0.8, 0.085, "leg", "shin_r"],
	[FT_L, FT_L, 0.0, 0.0, 0.11, "foot", "foot_l"], [FT_R, FT_R, 0.0, 0.0, 0.11, "foot", "foot_r"]]
# limbs: [bone, from, to, rotates with]
const LIMBS := [
	["upper_arm_l", SH_L, EL_L, "chest"], ["forearm_l", EL_L, HA_L, "upper_arm_l"], ["upper_arm_r", SH_R, EL_R, "chest"],
	["forearm_r", EL_R, HA_R, "upper_arm_r"], ["thigh_l", HIP_L, KN_L, "hips"], ["shin_l", KN_L, FT_L, "thigh_l"],
	["thigh_r", HIP_R, KN_R, "hips"], ["shin_r", KN_R, FT_R, "thigh_r"]]
const UPPER := [CHEST, NECK, HEAD, SH_L, SH_R, EL_L, EL_R, HA_L, HA_R]
const FACES := ["smug", "shocked", "squashed", "dizzy", "fake_sorry", "pain_funny", "scared", "proud", "asleep"]

var pos: Array = []
var prev: Array = []
var goal: Array = []
var lengths: Array = []
var state := "stand"       # stand, down, recover, held
var timer := 0.0
var held := -1
var held_to := Vector3.ZERO
var pins := {}             # point -> place it is nailed to (clothes line, pinata rope)
var frozen := false        # paused by the remote
var squash_v := {}
var face_name := "smug"
var face_time := 0.0
var base_face := "smug"    # what he goes back to
var pose := "idle"         # lasting pose
var act := ""              # short reaction on top of it
var act_time := 0.0
var act_len := 1.0
var flat := 0.0
var flat_time := 0.0
var shake := 0.0           # rings like a bell
var captured := false
var capture_xf := Transform3D.IDENTITY
var look := Vector3(0, 1.6, 3.0)
var walk := Vector3.ZERO    # where his feet want to be, next to his usual spot
var talking := 0.0
var skeleton: Skeleton3D
var mesh: MeshInstance3D
var worn := {}             # name -> node stuck to him
var overlay: StandardMaterial3D
var overlay_time := 0.0
var stain := Color(0, 0, 0, 0)     # colour that stays
var stars: Node3D
var shadow: MeshInstance3D
var _bone := {}
var _rest := {}
var _shape := {}
var _attach := {}
var _weights := {}
var _rot := {}
var _face_pts := PackedVector3Array()
var _hair := 0.0
var _acc := 0.0
var _clock := 0.0
var _blink := 2.0
var _from := Vector3.ZERO

func _ready() -> void:
	for p in REST:
		pos.append(p)
		prev.append(p)
		goal.append(p)
	for b in BONES:
		lengths.append(REST[b[0]].distance_to(REST[b[1]]))
	_build()
	_goals()
	_apply_visuals(0.0)

# ---------- building ----------
func _build() -> void:
	var model := M.make("guy")
	add_child(model)
	skeleton = model.find_child("Skeleton3D", true, false)
	mesh = model.find_child("guy", true, false)
	M.toon(mesh, 0.0065)
	for i in skeleton.get_bone_count():
		var n := skeleton.get_bone_name(i)
		_bone[n] = i
		_rest[n] = skeleton.get_bone_global_rest(i)
		squash_v[n] = [0.0, 0.0]
	for i in mesh.mesh.get_blend_shape_count():
		_shape[str(mesh.mesh.get_blend_shape_name(i))] = i
	for f in FACES:
		_weights[f] = 0.0
	for b in ["head", "chest", "hand_l", "hand_r", "hips"]:
		var a := BoneAttachment3D.new()
		a.bone_name = b
		skeleton.add_child(a)
		_attach[b] = a
	# front of the head, to stick things on it
	var verts: PackedVector3Array = mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for v in verts:
		if v.y > 1.72 and v.z > 0.08:
			_face_pts.append(v - Vector3(0, 1.69, 0))
	overlay = StandardMaterial3D.new()
	overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	overlay.albedo_color = Color(1, 1, 1, 0)
	shadow = M.blob_shadow(0.62)
	add_child(shadow)
	stars = Node3D.new()
	add_child(stars)
	for i in 5:
		var star := M.star(0.075)
		stars.add_child(star)
		var ang := i * TAU / 5.0
		star.position = Vector3(cos(ang) * 0.42, 0, sin(ang) * 0.42)
	stars.visible = false

# ---------- things stuck to him ----------
func wear(key: String, node: Node3D, bone: String, xf: Transform3D) -> void:
	unwear(key)
	_attach[bone].add_child(node)
	node.transform = xf
	worn[key] = node

func unwear(key: String) -> void:
	if worn.has(key):
		if is_instance_valid(worn[key]):
			worn[key].queue_free()
		worn.erase(key)

func clear_worn() -> void:
	for k in worn.keys():
		unwear(k)

# A point on the front of his face; x, y are from the head joint.
func face_point(x: float, y: float) -> Vector3:
	var best := 0.0
	for v in _face_pts:
		if absf(v.x - x) < 0.035 and absf(v.y - y) < 0.035 and v.z > best:
			best = v.z
	return Vector3(x, y, best if best > 0.0 else 0.3)

# Where a finger ray meets his face, in head space. x > 90 means it missed.
func face_ray(origin: Vector3, dir: Vector3) -> Vector3:
	var inv: Transform3D = _attach["head"].global_transform.affine_inverse()
	var o: Vector3 = inv * origin
	var d: Vector3 = inv.basis * dir
	if d.z > -0.05:
		return Vector3(99, 0, 0)
	var z := 0.36
	var p := Vector3.ZERO
	for i in 2:
		p = o + d * ((z - o.z) / d.z)
		z = face_point(p.x, p.y).z
	if absf(p.x) > 0.34 or p.y < 0.02 or p.y > 0.6:
		return Vector3(99, 0, 0)
	return Vector3(p.x, p.y, z)

func add_lump() -> void:
	var n := 0
	while worn.has("lump%d" % n):
		n += 1
	if n >= 4:
		return
	var k := Kit.new()
	k.ball(0.075, Vector3.ZERO, Color("ef8f86"), Vector3(1, 1.25, 1))
	k.ball(0.025, Vector3(0.02, 0.06, 0.04), Color("ffd0c8"))
	var spots := [Vector3(0.17, 0.56, 0.24), Vector3(-0.2, 0.52, 0.22), Vector3(0.02, 0.6, 0.27), Vector3(-0.31, 0.38, 0.14)]
	var s: Vector3 = spots[n]
	wear("lump%d" % n, k.commit(true), "head", Transform3D(Basis(Vector3(0, 0, 1), -s.x * 2.0), s))

func ruin_hair(amount := 0.34) -> void:
	_hair = minf(1.0, _hair + amount)

# ---------- actions ----------
func set_face(n: String, time := 0.0) -> void:
	face_name = n
	face_time = time

func do_act(n: String, time := 0.6) -> void:
	act = n
	act_time = time
	act_len = time

func squash(part: String, amount: float) -> void:
	if squash_v.has(part):
		squash_v[part][0] = amount

func impulse(point: Vector3, vel: Vector3, reach := 0.4) -> void:
	for i in pos.size():
		var w := clampf(1.0 - pos[i].distance_to(point) / reach, 0.0, 1.0)
		if w > 0.0:
			prev[i] -= vel * w / 120.0

func push_all(vel: Vector3) -> void:
	for i in pos.size():
		prev[i] -= vel / 120.0

# Strong hit: fly, then a comic get-up.
func knock(point: Vector3, vel: Vector3) -> void:
	if captured:
		return
	state = "down"
	timer = T.DOWN_TIME
	act = ""
	push_all(vel * 0.6)
	impulse(point, vel * 0.8, 0.6)

# Light hit: a sharp recoil. He stays up.
func wobble(point: Vector3, vel: Vector3) -> void:
	impulse(point, vel * 1.5, 0.5)

func grab(point: Vector3) -> void:
	var best := 0
	for i in pos.size():
		if pos[i].distance_to(point) < pos[best].distance_to(point):
			best = i
	held = best
	held_to = point
	state = "held"
	set_face("scared")

func release(vel: Vector3) -> void:
	if held < 0:
		return
	held = -1
	state = "down"
	timer = T.DOWN_TIME
	for i in pos.size():
		prev[i] = pos[i] - vel.limit_length(7.0) / 120.0

func flatten(time: float) -> void:
	flat_time = time
	set_face("squashed", time + 0.3)

func tint(color: Color, time: float) -> void:
	overlay.albedo_color = color
	overlay_time = time
	mesh.material_overlay = overlay

func set_stain(color: Color) -> void:
	stain = color
	if overlay_time <= 0.0:
		overlay.albedo_color = color
		mesh.material_overlay = overlay if color.a > 0.0 else null

# Move the whole body as one (TV, washing machine, sky).
func capture(at: Vector3, scale_to: float, spin := Vector3.ZERO) -> void:
	captured = true
	var pivot := Vector3(0, 1.2, 0)
	var b := Basis.from_euler(spin) * Basis.from_scale(Vector3.ONE * scale_to)
	capture_xf = Transform3D(b, at - b * pivot)

# Arms flat against his sides, for being wrapped up.
func tuck() -> void:
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		pos[SH_L + i] = Vector3(0.2 * s, 1.36, 0.0)
		pos[EL_L + i] = Vector3(0.23 * s, 1.09, 0.02)
		pos[HA_L + i] = Vector3(0.17 * s, 0.84, 0.1)

func let_go(at: Vector3, vel: Vector3) -> void:
	captured = false
	capture_xf = Transform3D.IDENTITY
	var shift := at - Vector3(0, 1.2, 0)
	for i in pos.size():
		pos[i] = REST[i] + shift
		prev[i] = pos[i] - vel / 120.0
	state = "down"
	timer = T.DOWN_TIME

func pin(points: Dictionary) -> void:
	pins = points
	if not points.is_empty():
		state = "held"

func unpin(vel := Vector3.ZERO) -> void:
	if pins.is_empty():
		return
	pins = {}
	state = "down"
	timer = T.DOWN_TIME
	push_all(vel)

# Back on his feet. Silly damage stays until clean_up().
func reset() -> void:
	captured = false
	capture_xf = Transform3D.IDENTITY
	state = "stand"
	held = -1
	pins = {}
	frozen = false
	flat = 0.0
	flat_time = 0.0
	shake = 0.0
	overlay_time = 0.0
	overlay.albedo_color = stain
	pose = "idle"
	walk = Vector3.ZERO
	act = ""
	talking = 0.0
	for i in pos.size():
		pos[i] = REST[i]
		prev[i] = REST[i]
	set_face(base_face)

func clean_up() -> void:
	clear_worn()
	_hair = 0.0
	base_face = "smug"
	set_stain(Color(0, 0, 0, 0))
	reset()

func head_top() -> Vector3:
	return capture_xf * (pos[HEAD] + Vector3(0, 0.48, 0))

func center() -> Vector3:
	return capture_xf * pos[CHEST]

func busy() -> bool:
	return captured or not pins.is_empty() or frozen

# ---------- picking ----------
func _zone_points(z: Array) -> Array:
	var a: Vector3 = pos[z[0]]
	var b: Vector3 = pos[z[1]]
	if z[0] == z[1]:
		return [a, a + Vector3(0, 0.001, 0)]
	return [a.lerp(b, z[2]), a.lerp(b, z[3])]

# Which body part is under this ray? Empty dictionary if none.
func pick(origin: Vector3, dir: Vector3) -> Dictionary:
	if captured:
		return {}
	var best := {}
	var best_score := 1e9
	var sy := 1.0 - 0.75 * flat
	for z in ZONES:
		var p := _zone_points(z)
		var a: Vector3 = p[0] * Vector3(1, sy, 1)
		var b: Vector3 = p[1] * Vector3(1, sy, 1)
		var c := Geometry3D.get_closest_points_between_segments(origin, origin + dir * 20.0, a, b)
		var off: float = c[0].distance_to(c[1])
		if off > z[4] + 0.04:
			continue
		# the part you are most "on" wins; nearer parts win ties
		var score: float = off / z[4] + (origin.distance_to(c[0]) - z[4]) * 1.5
		if score < best_score:
			best_score = score
			best = {"zone": z[5], "part": z[6], "point": c[1].lerp(c[0], 0.6)}
	return best

# Does a ball of this size touch him?
func touches(point: Vector3, r: float) -> Dictionary:
	if captured:
		return {}
	for z in ZONES:
		var p := _zone_points(z)
		var c := Geometry3D.get_closest_point_to_segment(point, p[0], p[1])
		if c.distance_to(point) < z[4] + r:
			return {"zone": z[5], "part": z[6], "point": c}
	return {}

# ---------- poses ----------
func _arms(el: Vector3, ha: Vector3) -> void:      # same on both sides
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		goal[EL_L + i] = Vector3(el.x * s, el.y, el.z)
		goal[HA_L + i] = Vector3(ha.x * s, ha.y, ha.z)

# Move the whole upper body: slide it, lean it back/forward, tip it sideways.
func _lean(slide: Vector3, back: float, side: float, drop := 0.0) -> void:
	var b := Basis(Vector3(1, 0, 0), -back) * Basis(Vector3(0, 0, 1), -side)
	var hub: Vector3 = goal[PELVIS]
	for i in UPPER:
		goal[i] = hub + b * (goal[i] - hub) + slide + Vector3(0, -drop, 0)
	for i in [PELVIS, HIP_L, HIP_R]:
		goal[i] += slide * 0.7 + Vector3(0, -drop, 0)
	for i in [KN_L, KN_R]:
		goal[i] += slide * 0.35 + Vector3(0, -drop * 0.5, drop * 0.7)

func _goals() -> void:
	for i in REST.size():
		goal[i] = REST[i]
	var t := _clock
	var breathe := sin(t * 2.6) * 0.012
	for i in UPPER:
		goal[i] += Vector3(sin(t * 1.3) * 0.016, breathe, 0)
	goal[HEAD] += Vector3(sin(t * 1.3 + 0.6) * 0.015, 0, 0)
	_pose(pose, t, 0.5)
	if act != "":
		var k := 1.0 - act_time / act_len
		_pose(act, t, k)
	if walk != Vector3.ZERO:
		for i in goal.size():
			goal[i] += walk

func _pose(n: String, t: float, k: float) -> void:
	match n:
		"smug":        # hands on hips, weight to one side
			_arms(Vector3(0.49, 1.14, -0.05), Vector3(0.24, 0.98, 0.08))
			_lean(Vector3(0.03, 0, 0), 0.05, 0.04)
		"shrug":
			_arms(Vector3(0.4, 1.13, 0.02), Vector3(0.6, 1.3, 0.14))
			goal[HEAD] += Vector3(0.08, -0.02, 0)
		"phone":
			goal[EL_R] = Vector3(0.36, 1.12, 0.12)
			goal[HA_R] = Vector3(0.2, 1.28, 0.33)
			goal[HEAD] += Vector3(0.05, -0.04, 0.1)
		"flinch":      # snaps away, arms half up
			var a := sin(minf(k * 1.6, 1.0) * PI)
			_arms(Vector3(0.4, 1.16, 0.13), Vector3(0.3, 1.36 , 0.3))
			_lean(Vector3(0, 0, -0.1 * a), 0.32 * a, 0.0, 0.05 * a)
		"block":       # forearms crossed in front of the face
			_arms(Vector3(0.3, 1.24, 0.24), Vector3(0.09, 1.47, 0.36))
			_lean(Vector3.ZERO, 0.08, 0.0, 0.06)
		"dodge_l", "dodge_r":
			var s := -1.0 if n == "dodge_l" else 1.0
			var a := sin(k * PI)
			_lean(Vector3(0.24 * s * a, 0, 0), 0.05, 0.5 * s * a, 0.12 * a)
			goal[HA_L] += Vector3(-0.15, 0.2, 0.1) * a
			goal[HA_R] += Vector3(0.15, 0.2, 0.1) * a
		"clutch_head":
			_arms(Vector3(0.44, 1.27, 0.2), Vector3(0.34, 1.52, 0.33))
			_lean(Vector3(sin(t * 16.0) * 0.03, 0, 0), -0.1, 0.0, 0.06)
		"clutch_belly":
			_arms(Vector3(0.38, 1.16, 0.1), Vector3(0.1, 1.06, 0.26))
			_lean(Vector3(0, 0, -0.04), -0.38, 0.0, 0.1)
		"hop":         # holds one foot and hops on the other
			var up := absf(sin(t * 11.0)) * 0.13
			for i in goal.size():
				goal[i].y += up
			goal[KN_R] = Vector3(0.24, 0.86 + up, 0.34)
			goal[FT_R] = Vector3(0.1, 0.6 + up, 0.52)
			_arms(Vector3(0.36, 1.12, 0.14), Vector3(0.12, 0.9 + up, 0.34))
			_lean(Vector3(-0.06, 0, 0), -0.2, sin(t * 11.0) * 0.12)
		"stagger":
			var s := sin(t * 9.0)
			_lean(Vector3(s * 0.12, 0, -0.04), 0.12, s * 0.28, 0.04)
			_arms(Vector3(0.52, 1.24, 0.0), Vector3(0.72, 1.3 + s * 0.1, 0.05))
			goal[FT_L].y += maxf(0.0, s) * 0.14
			goal[FT_R].y += maxf(0.0, -s) * 0.14
		"taunt":       # chest out, thumb to himself, chin up
			_lean(Vector3(0, 0.02, 0.04), 0.16, 0.0)
			goal[EL_R] = Vector3(0.5, 1.2, 0.0)
			goal[HA_R] = Vector3(0.24, 1.32 + sin(t * 14.0) * 0.03, 0.26)
			goal[EL_L] = Vector3(-0.49, 1.14, -0.05)
			goal[HA_L] = Vector3(-0.24, 0.98, 0.08)
		"wiggle":      # little victory dance
			var s := sin(t * 10.0)
			_lean(Vector3(s * 0.08, absf(s) * 0.04, 0), 0.0, s * 0.2)
			_arms(Vector3(0.46, 1.28, 0.1), Vector3(0.4, 1.54, 0.2))
			goal[HA_L].y += s * 0.12
			goal[HA_R].y -= s * 0.12
		"scared":
			_arms(Vector3(0.38, 1.2, 0.16), Vector3(0.16, 1.4, 0.32))
			_lean(Vector3(sin(t * 40.0) * 0.012, 0, -0.08), 0.18, 0.0, 0.08)
		"sleep":       # asleep on his feet
			_lean(Vector3(sin(t * 1.1) * 0.04, 0, 0), -0.2, sin(t * 1.1) * 0.07, 0.05)
			goal[HEAD] += Vector3(0.14, -0.05, 0.16)
			_arms(Vector3(0.34, 1.09, 0.08), Vector3(0.33, 0.83, 0.2))
		"lotus":       # floating cross-legged
			var up := 0.18 + sin(t * 2.0) * 0.05
			for i in goal.size():
				goal[i].y += up - 0.3
			for i in 2:
				var s := -1.0 if i == 0 else 1.0
				goal[KN_L + i] = Vector3(0.42 * s, 0.5 + up, 0.2)
				goal[FT_L + i] = Vector3(-0.12 * s, 0.46 + up, 0.36)
			_arms(Vector3(0.43, 0.84 + up, 0.06), Vector3(0.5, 0.63 + up, 0.24))
		"sit":
			for i in goal.size():
				goal[i].y -= 0.08
			for i in 2:
				var s := -1.0 if i == 0 else 1.0
				goal[KN_L + i] = Vector3(0.19 * s, 0.82, 0.38)
				goal[FT_L + i] = Vector3(0.2 * s, 0.42, 0.46)
		"reach":       # sneaking a hand toward the pizza
			goal[EL_R] = Vector3(0.5, 1.22, 0.14)
			goal[HA_R] = Vector3(0.7, 1.06, 0.3)
			_lean(Vector3(0.08, 0, 0.02), -0.12, 0.14, 0.04)
		"chew":
			goal[EL_R] = Vector3(0.44, 1.2, 0.16)
			goal[HA_R] = Vector3(0.22, 1.44, 0.34)
			goal[HEAD].y += sin(t * 18.0) * 0.015
		"flail":       # panic run on the spot
			var s := sin(t * 18.0)
			_arms(Vector3(0.5, 1.28, 0.1), Vector3(0.6, 1.53, 0.18))
			goal[HA_L] += Vector3(s * 0.1, s * 0.12, 0)
			goal[HA_R] += Vector3(s * 0.1, -s * 0.12, 0)
			goal[KN_L] += Vector3(0, maxf(0.0, s) * 0.2, maxf(0.0, s) * 0.2)
			goal[FT_L].y += maxf(0.0, s) * 0.3
			goal[KN_R] += Vector3(0, maxf(0.0, -s) * 0.2, maxf(0.0, -s) * 0.2)
			goal[FT_R].y += maxf(0.0, -s) * 0.3
		"blown":       # leaning into a storm
			_lean(Vector3(0, 0, -0.35), 0.5, 0.0, 0.05)
			_arms(Vector3(0.36, 1.35, 0.1), Vector3(0.4, 1.5, -0.12))
		"flex":        # both arms up, very proud
			_arms(Vector3(0.52, 1.36, 0.02), Vector3(0.44, 1.66 + absf(sin(t * 6.0)) * 0.03, 0.06))
			_lean(Vector3(0, 0.02, 0.03), 0.12, sin(t * 3.0) * 0.06)
		"tiptoe":      # cartoon sneaking
			var s := sin(t * 11.0)
			_lean(Vector3(0.05, 0, 0), -0.18, 0.12, 0.05)
			_arms(Vector3(0.34, 1.16, 0.18), Vector3(0.2, 1.3, 0.34))
			goal[KN_L] += Vector3(0, maxf(0.0, s) * 0.16, maxf(0.0, s) * 0.16)
			goal[FT_L].y += maxf(0.0, s) * 0.24
			goal[KN_R] += Vector3(0, maxf(0.0, -s) * 0.16, maxf(0.0, -s) * 0.16)
			goal[FT_R].y += maxf(0.0, -s) * 0.24
		"point":       # one arm straight out: "it's that way"
			goal[EL_R] = Vector3(0.52, 1.36, 0.08)
			goal[HA_R] = Vector3(0.8, 1.4, 0.12)
			_lean(Vector3(0.02, 0, 0), 0.05, 0.06)
		"throw":
			var a := sin(k * PI)
			goal[EL_R] = Vector3(0.42, 1.48, -0.1 + 0.3 * k)
			goal[HA_R] = Vector3(0.42, 1.72, -0.15 + 0.6 * k)
			_lean(Vector3.ZERO, 0.15 - 0.4 * k, 0.1 * a)
		"boxer":
			_arms(Vector3(0.34, 1.16, 0.16), Vector3(0.17, 1.4, 0.34))
			_lean(Vector3(sin(t * 5.0) * 0.1, absf(sin(t * 10.0)) * 0.03, 0), 0.0, sin(t * 5.0) * 0.14, 0.06)

# ---------- simulation ----------
func step(dt: float) -> void:
	_clock += dt
	if act_time > 0.0 and state == "stand":
		act_time -= dt
		if act_time <= 0.0:
			act = ""
	_goals()
	if state == "recover":
		_get_up_goals()
	_acc = minf(_acc + dt, 0.05)
	while _acc >= 1.0 / 120.0:
		_acc -= 1.0 / 120.0
		_sub(1.0 / 120.0)
	if face_time > 0.0:
		face_time -= dt
		if face_time <= 0.0:
			set_face(base_face if state == "stand" else "dizzy")
	if flat_time > 0.0:
		flat_time -= dt
		flat = move_toward(flat, 1.0, dt * 14.0)
	else:
		flat = move_toward(flat, 0.0, dt * 3.5)
	shake = maxf(0.0, shake - dt)
	talking = maxf(0.0, talking - dt)
	if overlay_time > 0.0:
		overlay_time -= dt
		if overlay_time <= 0.0:
			set_stain(stain)
	for k in squash_v:
		var s: Array = squash_v[k]     # [amount, velocity]
		if s[0] != 0.0 or s[1] != 0.0:
			s[1] += (-s[0] * 420.0 - s[1] * 17.0) * dt
			s[0] = clampf(s[0] + s[1] * dt, -0.5, 0.5)
			if absf(s[0]) < 0.002 and absf(s[1]) < 0.02:
				s[0] = 0.0
				s[1] = 0.0
	_apply_visuals(dt)

# From wherever he lies: crouch there, then stand up at his spot.
func _get_up_goals() -> void:
	var k := clampf(timer / T.RECOVER_TIME, 0.0, 1.0)
	var low := 1.0 - smoothstep(0.35, 0.95, k)
	var away := _from * (1.0 - smoothstep(0.3, 1.0, k))
	_lean(Vector3.ZERO, -0.55 * low, sin(k * 9.0) * 0.12 * low, 0.42 * low)
	if low > 0.4:
		_arms(Vector3(0.36, 0.62, 0.3), Vector3(0.3, 0.36, 0.42))
	for i in goal.size():
		goal[i] += away

func _sub(h: float) -> void:
	if captured or frozen:
		return
	var control := 1.0
	match state:
		"down":
			control = 0.0
			timer -= h
			if timer <= 0.0:
				state = "recover"
				timer = 0.0
				_from = Vector3(clampf(pos[PELVIS].x, -0.8, 0.8), 0, clampf(pos[PELVIS].z, -0.9, 0.6))
				set_face("dizzy", 1.4)
				_get_up_goals()
		"recover":
			timer += h
			control = clampf(timer / (T.RECOVER_TIME * 0.45), 0.0, 1.0)
			if timer >= T.RECOVER_TIME:
				state = "stand"
		"held":
			control = 0.0
	# muscle tone: even when flying he keeps a rough body shape
	var tone := []
	if control < 1.0:
		var frame := _frame(pos[PELVIS], pos[NECK], pos[SH_R] - pos[SH_L])
		var mean := Vector3.ZERO
		for i in pos.size():
			var want: Vector3 = pos[PELVIS] + frame * (REST[i] - REST[PELVIS])
			var pull: Vector3 = (want - pos[i]) * T.BODY_TONE * (1.0 - control)
			tone.append(pull)
			mean += pull
		mean /= pos.size()
		for i in pos.size():
			tone[i] -= mean
	for i in pos.size():
		var p: Vector3 = pos[i]
		var v: Vector3 = (p - prev[i]) * 0.996
		var a := Vector3(0, -T.GRAVITY * (1.0 - control), 0)
		if control < 1.0:
			a += tone[i]
		if control > 0.0:
			var stiff := T.STAND_SPRING
			if i == FT_L or i == FT_R:
				stiff *= 1.6
			a += ((goal[i] - p) * stiff - v / h * T.STAND_DAMP) * control
		prev[i] = p
		pos[i] = p + v + a * h * h
	for it in 4:
		if held >= 0:
			pos[held] = pos[held].lerp(held_to, 0.5)
		for i in pins:
			pos[i] = pins[i]
		for c in BONES.size():
			var i: int = BONES[c][0]
			var j: int = BONES[c][1]
			var d: Vector3 = pos[j] - pos[i]
			var len := d.length()
			if len < 0.0001:
				continue
			var fix: Vector3 = d * ((len - lengths[c]) / len * 0.5)
			pos[i] += fix
			pos[j] -= fix
		for c in APART:
			var d: Vector3 = pos[c[1]] - pos[c[0]]
			var len := d.length()
			if len < c[2] and len > 0.0001:
				var fix: Vector3 = d * ((len - c[2]) / len * 0.25)
				pos[c[0]] += fix
				pos[c[1]] -= fix
	_hinges()
	for i in pos.size():
		var p: Vector3 = pos[i]
		var r: float = RADIUS[i]
		if p.y < r:
			p.y = r
			prev[i] = prev[i].lerp(p, 0.12)
		if p.x < -1.15 + r or p.x > 1.15 - r:
			p.x = clampf(p.x, -1.15 + r, 1.15 - r)
			prev[i].x = p.x + (prev[i].x - p.x) * -0.4
		if p.z < -1.35 or p.z > 0.9:
			p.z = clampf(p.z, -1.35, 0.9)
			prev[i].z = p.z
		p.y = minf(p.y, 3.0)
		pos[i] = p

# Knees only bend forward, elbows only backward.
func _hinges() -> void:
	var front := _frame(pos[PELVIS], pos[CHEST], pos[HIP_R] - pos[HIP_L]).z
	for i in 2:
		_hinge(HIP_L + i, KN_L + i, FT_L + i, front)
		_hinge(SH_L + i, EL_L + i, HA_L + i, -front)

func _hinge(a: int, m: int, b: int, way: Vector3) -> void:
	var line: Vector3 = pos[b] - pos[a]
	var l2 := line.length_squared()
	if l2 < 0.0001:
		return
	var off: Vector3 = pos[m] - pos[a] - line * ((pos[m] - pos[a]).dot(line) / l2)
	var wrong := -off.dot(way)
	if wrong > 0.0:
		pos[m] += way * wrong * 0.9
		prev[m] += way * wrong * 0.9

func _frame(from: Vector3, to: Vector3, side: Vector3) -> Basis:
	var y := (to - from).normalized()
	if y.length() < 0.5:
		y = Vector3.UP
	var x := (side - y * side.dot(y)).normalized()
	if x.length() < 0.5:
		x = y.cross(Vector3(0, 0, 1)).normalized()
		if x.length() < 0.5:
			x = Vector3.RIGHT
	return Basis(x, y, x.cross(y))

# ---------- drawing ----------
func _put(b: String, at: Vector3, rot: Basis, stretch := 1.0) -> void:
	_rot[b] = rot
	var basis: Basis = rot
	var s: float = squash_v[b][0] * stretch
	if s != 0.0:
		basis = rot * Basis.from_scale(Vector3(1.0 + s * 0.7, 1.0 - s, 1.0 + s * 0.5))
	skeleton.set_bone_global_pose(_bone[b], Transform3D(basis * _rest[b].basis, at))

func _apply_visuals(dt: float) -> void:
	var jit := Vector3.ZERO
	if shake > 0.0:
		jit = Vector3(sin(_clock * 95.0), 0, 0) * 0.035 * minf(1.0, shake)
	var hip_side: Vector3 = pos[HIP_R] - pos[HIP_L]
	var sh_side: Vector3 = pos[SH_R] - pos[SH_L]
	var hips := _frame(pos[PELVIS], pos[CHEST], hip_side)
	var chest := _frame(pos[PELVIS].lerp(pos[CHEST], 0.4), pos[NECK], sh_side)
	_put("hips", pos[PELVIS] - jit * 0.4, hips)
	_put("chest", pos[CHEST] + jit * 0.5, chest, 0.6)
	var neck := _frame(pos[CHEST], pos[HEAD], sh_side)
	_put("neck", pos[NECK] + jit * 0.8, neck)
	var head := _frame(pos[NECK], pos[HEAD], sh_side)
	if state == "stand":
		# eyes on whatever she is about to do
		var d: Vector3 = head.inverse() * (look - pos[HEAD])
		if pose != "sleep" and pose != "lotus":
			head = head * Basis(Vector3.UP, clampf(atan2(d.x, maxf(0.3, d.z)), -0.5, 0.5)) * Basis(Vector3.RIGHT, clampf(-atan2(d.y, maxf(0.3, d.z)) * 0.5, -0.22, 0.22))
	_put("head", pos[NECK].lerp(pos[HEAD], HEAD_JOINT) + jit, head)
	for l in LIMBS:
		var parent: Basis = _rot[l[3]]
		var rest_dir: Vector3 = (REST[l[2]] - REST[l[1]]).normalized()
		var dir: Vector3 = parent.inverse() * (pos[l[2]] - pos[l[1]]).normalized()
		var turn := parent
		if dir.length() > 0.5 and rest_dir.dot(dir) > -0.999:
			turn = parent * Basis(Quaternion(rest_dir, dir.normalized()))
		_put(l[0], pos[l[1]], turn.orthonormalized())
	for s in ["l", "r"]:
		var i := 0 if s == "l" else 1
		_put("hand_" + s, pos[HA_L + i], _rot["forearm_" + s])
		# feet stay flat on the ground when he stands on them
		var foot: Basis = _rot["shin_" + s]
		var ground := clampf(1.0 - (pos[FT_L + i].y - 0.1) * 5.0, 0.0, 1.0) * clampf(foot.y.y * 2.0 - 0.6, 0.0, 1.0)
		if ground > 0.0:
			var flat_foot := _frame(Vector3.ZERO, Vector3.UP, Vector3(foot.x.x, 0, foot.x.z))
			foot = Basis(foot.get_rotation_quaternion().slerp(flat_foot.get_rotation_quaternion(), ground))
		_put("foot_" + s, pos[FT_L + i], foot)
	var hair := _hair + absf(sin(_clock * 40.0)) * minf(1.0, shake) * 0.5
	skeleton.set_bone_pose_rotation(_bone["hair_front"], skeleton.get_bone_rest(_bone["hair_front"]).basis.get_rotation_quaternion() * Quaternion.from_euler(Vector3(-0.5, 0.4, 0.8) * hair))
	skeleton.set_bone_pose_rotation(_bone["hair_top"], skeleton.get_bone_rest(_bone["hair_top"]).basis.get_rotation_quaternion() * Quaternion.from_euler(Vector3(0.5, -0.3, -1.0) * hair))
	_faces(dt)
	transform = capture_xf
	if not captured and flat > 0.0:
		transform = Transform3D(Basis.from_scale(Vector3(1.0 + flat * 0.5, 1.0 - 0.75 * flat, 1.0 + flat * 0.3)), Vector3.ZERO)
	stars.visible = face_name == "dizzy" and not captured
	stars.position = pos[HEAD] + Vector3(0, 0.42, 0)
	stars.rotation.y = _clock * 5.0
	shadow.visible = not captured
	var low := 9.0
	for i in [PELVIS, FT_L, FT_R, HEAD]:
		low = minf(low, pos[i].y)
	var mid: Vector3 = pos[PELVIS].lerp(pos[HEAD], 0.25)
	shadow.position = Vector3(mid.x, 0.02, mid.z)
	shadow.scale = Vector3.ONE * clampf(1.15 - low * 0.35, 0.45, 1.15)

func _faces(dt: float) -> void:
	var speed := 1.0 if dt <= 0.0 else minf(1.0, dt * 22.0)
	for f in FACES:
		var w: float = _weights[f]
		var want := 1.0 if f == face_name else 0.0
		if w != want:
			w = lerpf(w, want, speed)
			if absf(w - want) < 0.01:
				w = want
			_weights[f] = w
			mesh.set_blend_shape_value(_shape[f], w)
	_blink -= dt
	if _blink < -0.12:
		_blink = randf_range(1.5, 4.0)
	var awake := face_name in ["smug", "proud", "fake_sorry", "scared"]
	mesh.set_blend_shape_value(_shape["blink"], 1.0 if _blink < 0.0 and awake else 0.0)
	mesh.set_blend_shape_value(_shape["mouth_open"], (0.35 + 0.35 * sin(_clock * 26.0)) if talking > 0.0 and awake else 0.0)
	mesh.set_blend_shape_value(_shape["cheeks_puffed"], 1.0 if act == "chew" else 0.0)
