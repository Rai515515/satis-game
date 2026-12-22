# Him: a soft ragdoll made of points and sticks. He cannot be hurt.
extends Node3D

const T := preload("res://src/tuning.gd")
const Kit := preload("res://src/mesh_kit.gd")
const M := preload("res://src/models.gd")

enum { PELVIS, CHEST, NECK, HEAD, SH_L, SH_R, EL_L, EL_R, HA_L, HA_R, HIP_L, HIP_R, KN_L, KN_R, FT_L, FT_R }

const REST := [
	Vector3(0, 0.92, 0), Vector3(0, 1.28, 0), Vector3(0, 1.46, 0), Vector3(0, 1.69, 0),
	Vector3(-0.24, 1.38, 0), Vector3(0.24, 1.38, 0), Vector3(-0.37, 1.11, 0), Vector3(0.37, 1.11, 0),
	Vector3(-0.41, 0.84, 0.02), Vector3(0.41, 0.84, 0.02), Vector3(-0.13, 0.89, 0), Vector3(0.13, 0.89, 0),
	Vector3(-0.15, 0.50, 0.01), Vector3(0.15, 0.50, 0.01), Vector3(-0.16, 0.08, 0.02), Vector3(0.16, 0.08, 0.02)]
const RADIUS := [0.16, 0.18, 0.09, 0.2, 0.1, 0.1, 0.07, 0.07, 0.075, 0.075, 0.1, 0.1, 0.08, 0.08, 0.08, 0.08]
const BONES := [
	[PELVIS, CHEST], [CHEST, NECK], [NECK, HEAD], [CHEST, SH_L], [CHEST, SH_R], [NECK, SH_L], [NECK, SH_R],
	[SH_L, SH_R], [SH_L, PELVIS], [SH_R, PELVIS], [PELVIS, HIP_L], [PELVIS, HIP_R], [HIP_L, HIP_R],
	[HIP_L, CHEST], [HIP_R, CHEST], [SH_L, EL_L], [EL_L, HA_L], [SH_R, EL_R], [EL_R, HA_R],
	[HIP_L, KN_L], [KN_L, FT_L], [HIP_R, KN_R], [KN_R, FT_R]]
# keep limbs from folding through the body: [a, b, smallest distance]
const APART := [[SH_L, HA_L, 0.22], [SH_R, HA_R, 0.22], [HIP_L, FT_L, 0.4], [HIP_R, FT_R, 0.4],
	[HEAD, PELVIS, 0.66], [HEAD, SH_L, 0.33], [HEAD, SH_R, 0.33], [FT_L, FT_R, 0.18], [KN_L, KN_R, 0.16],
	[HA_L, CHEST, 0.26], [HA_R, CHEST, 0.26]]
# tap zones: [a, b, from, to, radius, zone, mesh part]
const ZONES := [
	[HEAD, HEAD, 0.0, 0.0, 0.2, "head", "head"],
	[CHEST, NECK, -0.15, 0.5, 0.17, "chest", "torso"],
	[PELVIS, CHEST, 0.3, 0.75, 0.16, "belly", "torso"],
	[PELVIS, PELVIS, 0.0, 0.0, 0.16, "hips", "hips"],
	[SH_L, EL_L, 0.2, 1.0, 0.085, "arm", "upper_arm_l"], [EL_L, HA_L, 0.0, 0.75, 0.075, "arm", "forearm_l"],
	[SH_R, EL_R, 0.2, 1.0, 0.085, "arm", "upper_arm_r"], [EL_R, HA_R, 0.0, 0.75, 0.075, "arm", "forearm_r"],
	[HA_L, HA_L, 0.0, 0.0, 0.085, "hand", "hand_l"], [HA_R, HA_R, 0.0, 0.0, 0.085, "hand", "hand_r"],
	[HIP_L, KN_L, 0.15, 1.0, 0.1, "leg", "thigh_l"], [KN_L, FT_L, 0.0, 0.8, 0.085, "leg", "shin_l"],
	[HIP_R, KN_R, 0.15, 1.0, 0.1, "leg", "thigh_r"], [KN_R, FT_R, 0.0, 0.8, 0.085, "leg", "shin_r"],
	[FT_L, FT_L, 0.0, 0.0, 0.1, "foot", "foot_l"], [FT_R, FT_R, 0.0, 0.0, 0.1, "foot", "foot_r"]]

var pos: Array = []
var prev: Array = []
var lengths: Array = []
var state := "stand"       # stand, down, recover, held
var timer := 0.0
var held := -1
var held_to := Vector3.ZERO
var parts := {}
var squash_v := {}
var faces := {}
var face_name := "smug"
var face_time := 0.0
var pose := "idle"
var flat := 0.0
var flat_time := 0.0
var captured := false
var capture_xf := Transform3D.IDENTITY
var overlay: StandardMaterial3D
var overlay_time := 0.0
var stars: Node3D
var shadow: MeshInstance3D
var sweat: Node3D
var _acc := 0.0
var _clock := 0.0
var _art_shift: Vector3 = Vector3.ZERO

func _ready() -> void:
	for p in REST:
		pos.append(p)
		prev.append(p)
	for b in BONES:
		lengths.append(REST[b[0]].distance_to(REST[b[1]]))
	_build()
	_apply_visuals()
	set_face("smug")

# ---------- building ----------
func _part(part: String, kit: RefCounted, rest_len := 0.0) -> Node3D:
	var n := Node3D.new()
	n.add_child(kit.commit(true))
	n.set_meta("len", rest_len)
	add_child(n)
	parts[part] = n
	squash_v[part] = [0.0, 0.0]
	return n

func _build() -> void:
	var shirt := Color("3fa7d6")
	var pants := Color("4b4f8f")
	var shoe := Color("e8484c")
	var k := Kit.new()
	k.capsule(0.19, 0.62, Vector3(0, -0.02, 0), shirt, Vector3.ZERO, Vector3(1.18, 1, 0.82))
	k.capsule(0.09, 0.46, Vector3(0, 0.15, 0), shirt, Vector3(0, 0, 90))
	k.torus(0.07, 0.1, Vector3(0, 0.27, 0), Color("fff3df"))
	k.box(Vector3(0.1, 0.09, 0.02), Vector3(0.09, 0.07, 0.16), Color("ffcc33"), Vector3(0, 8, 0))
	_part("torso", k)
	k = Kit.new()
	k.ball(0.17, Vector3.ZERO, pants, Vector3(1.15, 0.85, 0.9))
	k.cyl(0.19, 0.19, 0.04, Vector3(0, 0.1, 0), Color("33202a"), Vector3.ZERO, Vector3(1.05, 1, 0.82))
	_part("hips", k)
	k = Kit.new()
	k.cyl(0.075, 0.075, 0.14, Vector3.ZERO, M.SKIN)
	_part("neck", k, 0.18)
	for s in ["l", "r"]:
		var i := 0 if s == "l" else 1
		k = Kit.new()
		var L: float = REST[SH_L + i].distance_to(REST[EL_L + i])
		k.capsule(0.08, L + 0.13, Vector3.ZERO, shirt)
		_part("upper_arm_" + s, k, L)
		k = Kit.new()
		L = REST[EL_L + i].distance_to(REST[HA_L + i])
		k.capsule(0.062, L + 0.1, Vector3.ZERO, M.SKIN)
		_part("forearm_" + s, k, L)
		k = Kit.new()
		k.ball(0.082, Vector3.ZERO, M.SKIN, Vector3(0.9, 1.1, 0.75))
		k.capsule(0.028, 0.1, Vector3(0.06 if s == "l" else -0.06, 0.01, 0.02), M.SKIN, Vector3(0, 0, 35 if s == "l" else -35))
		_part("hand_" + s, k)
		k = Kit.new()
		L = REST[HIP_L + i].distance_to(REST[KN_L + i])
		k.capsule(0.1, L + 0.15, Vector3.ZERO, pants)
		_part("thigh_" + s, k, L)
		k = Kit.new()
		L = REST[KN_L + i].distance_to(REST[FT_L + i])
		k.capsule(0.08, L + 0.12, Vector3.ZERO, pants)
		_part("shin_" + s, k, L)
		k = Kit.new()
		k.capsule(0.08, 0.25, Vector3(0, -0.01, 0.05), shoe, Vector3(90, 0, 0), Vector3(1.05, 1, 0.8))
		k.capsule(0.083, 0.26, Vector3(0, -0.05, 0.05), Color("fff3df"), Vector3(90, 0, 0), Vector3(1.05, 1, 0.35))
		_part("foot_" + s, k)
	_build_head()
	overlay = StandardMaterial3D.new()
	overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var sk := Kit.new()
	sk.cyl(0.34, 0.34, 0.002, Vector3.ZERO, Color(0.2, 0.1, 0.1), Vector3.ZERO, Vector3(1, 1, 0.6))
	shadow = sk.commit(false, true)
	var sm := StandardMaterial3D.new()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.albedo_color = Color(0.25, 0.1, 0.1, 0.28)
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.material_override = sm
	add_child(shadow)
	stars = Node3D.new()
	add_child(stars)
	for i in 4:
		var s := Kit.new()
		for j in 5:
			var a := j * TAU / 5.0
			s.cyl(0.0, 0.022, 0.06, Vector3(sin(a) * 0.035, cos(a) * 0.035, 0), Color("ffd23f"), Vector3(0, 0, -rad_to_deg(a)))
		s.ball(0.026, Vector3.ZERO, Color("ffd23f"))
		var star := s.commit(false, true)
		stars.add_child(star)
		var ang := i * TAU / 4.0
		star.position = Vector3(cos(ang) * 0.26, 0, sin(ang) * 0.26)
	stars.visible = false
	_load_external()

func _build_head() -> void:
	var k := Kit.new()
	k.ball(0.2, Vector3.ZERO, M.SKIN, Vector3(1.0, 1.05, 0.95))
	for s in [-1.0, 1.0]:
		k.ball(0.05, Vector3(0.2 * s, -0.01, 0), M.SKIN, Vector3(0.6, 1, 0.8))
	k.ball(0.028, Vector3(0, -0.025, 0.195), M.SKIN.darkened(0.08))
	k.dome(0.212, Vector3(0, 0.05, -0.015), M.HAIR, Vector3(1.02, 1.2, 1.02), Vector3(-14, 0, 0))
	k.ball(0.16, Vector3(0, 0.03, -0.075), M.HAIR, Vector3(1.2, 1.1, 0.9))
	for i in 5:
		k.ball(0.055, Vector3(-0.11 + i * 0.055, 0.17 + 0.012 * (i % 2), 0.12), M.HAIR, Vector3(1, 1.1, 0.8), Vector3(0, 0, 20))
	k.ball(0.06, Vector3(0.04, 0.26, 0.02), M.HAIR, Vector3(1.6, 0.9, 1), Vector3(0, 0, -25))
	var head := _part("head", k)
	for name in ["smug", "shocked", "squashed", "dizzy", "fake_sorry"]:
		var f := Kit.new()
		_face_shapes(f, name)
		var mesh := f.commit()
		head.add_child(mesh)
		faces[name] = mesh

func _face_shapes(k: RefCounted, name: String) -> void:
	var Z := 0.182
	var dark := M.DARK
	for s in [-1.0, 1.0]:
		var e := Vector3(0.072 * s, 0.035, Z)
		match name:
			"smug":
				k.ball(0.042, e, M.WHITE, Vector3(1, 0.75, 0.4))
				k.ball(0.02, e + Vector3(0.012, -0.006, 0.018), dark, Vector3(1, 1, 0.5))
				k.box(Vector3(0.085, 0.022, 0.02), e + Vector3(0, 0.022, 0.018), M.SKIN.darkened(0.1))
				k.box(Vector3(0.082, 0.018, 0.02), e + Vector3(0, 0.07 + (0.025 if s > 0 else 0.0), 0.0), dark, Vector3(0, 0, 12 * s if s > 0 else -4))
			"shocked":
				k.ball(0.055, e, M.WHITE, Vector3(1, 1.15, 0.45))
				k.ball(0.015, e + Vector3(0, 0, 0.027), dark)
				k.box(Vector3(0.075, 0.018, 0.02), e + Vector3(0, 0.095, -0.01), dark, Vector3(0, 0, 8 * s))
			"squashed":
				k.box(Vector3(0.065, 0.018, 0.02), e + Vector3(0, 0.017, 0.008), dark, Vector3(0, 0, 25 * s))
				k.box(Vector3(0.065, 0.018, 0.02), e + Vector3(0, -0.017, 0.008), dark, Vector3(0, 0, -25 * s))
			"dizzy":
				k.ball(0.048, e, M.WHITE, Vector3(1, 1, 0.4))
				for a in [45.0, -45.0]:
					k.box(Vector3(0.07, 0.015, 0.015), e + Vector3(0, 0, 0.022), dark, Vector3(0, 0, a))
			"fake_sorry":
				k.ball(0.054, e, M.WHITE, Vector3(1, 1.1, 0.45))
				k.ball(0.034, e + Vector3(0, -0.008, 0.018), dark, Vector3(1, 1, 0.5))
				k.ball(0.011, e + Vector3(-0.012, 0.008, 0.036), M.WHITE)
				k.ball(0.007, e + Vector3(0.012, -0.018, 0.036), M.WHITE)
				k.box(Vector3(0.08, 0.017, 0.02), e + Vector3(0, 0.085, -0.008), dark, Vector3(0, 0, -20 * s))
	match name:
		"smug":
			k.box(Vector3(0.08, 0.016, 0.02), Vector3(-0.005, -0.09, Z), dark, Vector3(0, 0, 6))
			k.box(Vector3(0.035, 0.016, 0.02), Vector3(0.048, -0.075, Z - 0.004), dark, Vector3(0, 0, 40))
		"shocked":
			k.ball(0.045, Vector3(0, -0.1, Z - 0.012), dark, Vector3(1, 1.3, 0.5))
			k.ball(0.025, Vector3(0, -0.125, Z + 0.004), M.RED, Vector3(1, 0.7, 0.4))
		"squashed":
			for i in 4:
				k.box(Vector3(0.036, 0.015, 0.02), Vector3(-0.042 + i * 0.028, -0.092, Z), dark, Vector3(0, 0, 30 if i % 2 == 0 else -30))
		"dizzy":
			k.ball(0.04, Vector3(0, -0.09, Z - 0.012), dark, Vector3(1.4, 0.7, 0.5))
			k.ball(0.022, Vector3(0.03, -0.115, Z), M.PINK, Vector3(0.9, 1.4, 0.5))
		"fake_sorry":
			k.torus(0.022, 0.038, Vector3(0, -0.098, Z - 0.008), dark, Vector3(90, 0, 0), Vector3(1.2, 1, 0.5))
			k.box(Vector3(0.1, 0.035, 0.02), Vector3(0, -0.075, Z + 0.003), M.SKIN)

# Swap built-in parts for the artist's, if guy.glb exists.
func _load_external() -> void:
	var ext := M.external("guy")
	if ext == null:
		return
	var matched := 0
	for part in parts:
		var src := ext.find_child(part, true, false) as Node3D
		if src == null:
			continue
		matched += 1
		for c in parts[part].get_children():
			c.visible = false
		src.get_parent().remove_child(src)
		src.owner = null
		src.transform = Transform3D.IDENTITY
		parts[part].add_child(src)
		if part == "head":
			faces.clear()
			for name in ["smug", "shocked", "squashed", "dizzy", "fake_sorry"]:
				var f := src.find_child("face_" + name, true, false) as Node3D
				if f != null:
					faces[name] = f
	if matched == 0:
		# a single-piece model: stand it on the chest so it follows him
		for part in parts:
			for c in parts[part].get_children():
				c.visible = false
		faces.clear()
		ext.position = Vector3(0, -1.28, 0)
		parts["torso"].add_child(ext)
		ext.visible = true
	else:
		ext.free()

# ---------- actions ----------
func set_face(name: String, time := 0.0) -> void:
	face_name = name
	face_time = time
	for f in faces:
		faces[f].visible = f == name

func squash(part: String, amount: float) -> void:
	if squash_v.has(part):
		squash_v[part][0] = amount

func impulse(point: Vector3, vel: Vector3, reach := 0.35) -> void:
	for i in pos.size():
		var w := clampf(1.0 - pos[i].distance_to(point) / reach, 0.0, 1.0)
		if w > 0.0:
			prev[i] -= vel * w / 120.0

func push_all(vel: Vector3) -> void:
	for i in pos.size():
		prev[i] -= vel / 120.0

# Strong hit: go floppy, fly, then get up.
func knock(point: Vector3, vel: Vector3) -> void:
	if captured:
		return
	state = "down"
	timer = T.DOWN_TIME
	push_all(vel * 0.55)
	impulse(point, vel * 0.9, 0.55)

# Light hit: stays standing and wobbles.
func wobble(point: Vector3, vel: Vector3) -> void:
	impulse(point, vel, 0.45)

func grab(point: Vector3) -> void:
	var best := 0
	for i in pos.size():
		if pos[i].distance_to(point) < pos[best].distance_to(point):
			best = i
	held = best
	held_to = point
	state = "held"
	set_face("shocked")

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
	for p in parts.values():
		for m in p.find_children("*", "MeshInstance3D", true, false):
			m.material_overlay = overlay

# Move the whole body as one (TV, washing machine, sky).
func capture(at: Vector3, scale_to: float, spin := Vector3.ZERO) -> void:
	captured = true
	var pivot := Vector3(0, 1.05, 0)
	var b := Basis.from_euler(spin) * Basis.from_scale(Vector3.ONE * scale_to)
	capture_xf = Transform3D(b, at - b * pivot)

func let_go(at: Vector3, vel: Vector3) -> void:
	captured = false
	capture_xf = Transform3D.IDENTITY
	var shift := at - Vector3(0, 1.05, 0)
	for i in pos.size():
		pos[i] = REST[i] + shift
		prev[i] = pos[i] - vel / 120.0
	state = "down"
	timer = T.DOWN_TIME

func reset() -> void:
	captured = false
	capture_xf = Transform3D.IDENTITY
	state = "stand"
	held = -1
	flat = 0.0
	flat_time = 0.0
	overlay_time = 0.001
	pose = "idle"
	for i in pos.size():
		pos[i] = REST[i]
		prev[i] = REST[i]
	set_face("smug")

func head_top() -> Vector3:
	return capture_xf * (pos[HEAD] + Vector3(0, 0.3, 0))

func center() -> Vector3:
	return capture_xf * pos[CHEST]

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
		if off > z[4] + 0.045:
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

# ---------- simulation ----------
func _target(i: int) -> Vector3:
	var p: Vector3 = REST[i]
	var breathe := sin(_clock * 2.6) * 0.012
	if i in [CHEST, NECK, HEAD, SH_L, SH_R]:
		p.y += breathe
		p.x += sin(_clock * 1.3) * 0.018
	var s := -1.0 if i in [EL_L, HA_L] else 1.0
	match pose:
		"smug":    # hands on hips
			if i == EL_L or i == EL_R:
				p = Vector3(0.48 * s, 1.15, -0.03)
			elif i == HA_L or i == HA_R:
				p = Vector3(0.22 * s, 0.98, 0.07)
		"shrug":
			if i == EL_L or i == EL_R:
				p = Vector3(0.38 * s, 1.12, 0.05)
			elif i == HA_L or i == HA_R:
				p = Vector3(0.52 * s, 1.3, 0.18)
		"phone":
			if i == EL_R:
				p = Vector3(0.3, 1.1, 0.14)
			elif i == HA_R:
				p = Vector3(0.11, 1.33, 0.3)
	return p

func step(dt: float) -> void:
	_clock += dt
	_acc = minf(_acc + dt, 0.08)
	while _acc >= 1.0 / 120.0:
		_acc -= 1.0 / 120.0
		_sub(1.0 / 120.0)
	if face_time > 0.0:
		face_time -= dt
		if face_time <= 0.0:
			set_face("dizzy" if state != "stand" else "smug")
	if flat_time > 0.0:
		flat_time -= dt
		flat = move_toward(flat, 1.0, dt * 14.0)
	else:
		flat = move_toward(flat, 0.0, dt * 3.5)
	if overlay_time > 0.0:
		overlay_time -= dt
		if overlay_time <= 0.0:
			overlay.albedo_color.a = 0.0
	for k in squash_v:
		var s: Array = squash_v[k]     # [amount, velocity]
		s[1] += (-s[0] * 320.0 - s[1] * 14.0) * dt
		s[0] = clampf(s[0] + s[1] * dt, -0.6, 0.6)
	_apply_visuals()

func _sub(h: float) -> void:
	if captured:
		return
	var control := 1.0
	match state:
		"down":
			control = 0.0
			timer -= h
			if timer <= 0.0:
				state = "recover"
				timer = 0.0
				set_face("dizzy", 1.6)
		"recover":
			timer += h
			control = clampf(timer / T.RECOVER_TIME, 0.0, 1.0)
			if timer >= T.RECOVER_TIME:
				state = "stand"
		"held":
			control = 0.0
	for i in pos.size():
		var p: Vector3 = pos[i]
		var v: Vector3 = (p - prev[i]) * 0.996
		var vel: Vector3 = v / h
		var a := Vector3(0, -T.GRAVITY * (1.0 - control), 0)
		if control > 0.0:
			var stiff := T.STAND_SPRING
			if i == FT_L or i == FT_R:
				stiff *= 2.0
			elif i == HEAD or i == HA_L or i == HA_R:
				stiff *= 0.65
			var rise := control * control if state == "recover" else 1.0
			a += (_target(i) - p) * stiff * rise - vel * T.STAND_DAMP * control
		prev[i] = p
		pos[i] = p + v + a * h * h
	for it in 5:
		if held >= 0:
			pos[held] = pos[held].lerp(held_to, 0.5)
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
	for i in pos.size():
		var p: Vector3 = pos[i]
		var r: float = RADIUS[i]
		if p.y < r:
			p.y = r
			prev[i] = prev[i].lerp(p, 0.12)
		if p.x < -1.15 + r or p.x > 1.15 - r:
			p.x = clampf(p.x, -1.15 + r, 1.15 - r)
			prev[i].x = p.x + (prev[i].x - p.x) * -0.4
		if p.z < -1.4 or p.z > 0.9:
			p.z = clampf(p.z, -1.4, 0.9)
			prev[i].z = p.z
		p.y = minf(p.y, 2.55)
		pos[i] = p

func _align(a: Vector3, b: Vector3, side: Vector3) -> Basis:
	var y := (b - a).normalized()
	if y.length() < 0.5:
		y = Vector3.UP
	var x := (side - y * side.dot(y)).normalized()
	if x.length() < 0.5:
		x = Vector3.FORWARD.cross(y).normalized()
	return Basis(x, y, x.cross(y))

func _place(part: String, origin: Vector3, basis: Basis, stretch := 1.0) -> void:
	var s: float = squash_v[part][0]
	parts[part].transform = Transform3D(basis * Basis.from_scale(Vector3(1.0 + s * 0.6, (1.0 - s) * stretch, 1.0 + s * 0.6)), origin)

func _apply_visuals() -> void:
	var side: Vector3 = (pos[SH_R] - pos[SH_L]).normalized()
	var spine := _align(pos[PELVIS], pos[NECK], side)
	_place("torso", pos[PELVIS].lerp(pos[NECK], 0.56), spine)
	_place("hips", pos[PELVIS], _align(pos[PELVIS], pos[CHEST], (pos[HIP_R] - pos[HIP_L]).normalized()))
	_place("neck", pos[NECK].lerp(pos[HEAD], 0.2), _align(pos[NECK], pos[HEAD], side))
	_place("head", pos[HEAD], _align(pos[NECK], pos[HEAD], side))
	for s in ["l", "r"]:
		var i := 0 if s == "l" else 1
		for seg in [["upper_arm_", SH_L, EL_L], ["forearm_", EL_L, HA_L], ["thigh_", HIP_L, KN_L], ["shin_", KN_L, FT_L]]:
			var a: Vector3 = pos[seg[1] + i]
			var b: Vector3 = pos[seg[2] + i]
			var part: String = seg[0] + s
			_place(part, (a + b) * 0.5, _align(b, a, side), a.distance_to(b) / parts[part].get_meta("len"))
		_place("hand_" + s, pos[HA_L + i], _align(pos[HA_L + i], pos[EL_L + i], side))
		var up := _align(pos[FT_L + i], pos[KN_L + i], side)
		_place("foot_" + s, pos[FT_L + i], up)
	transform = capture_xf
	if not captured and flat > 0.0:
		transform = Transform3D(Basis.from_scale(Vector3(1.0 + flat * 0.55, 1.0 - 0.75 * flat, 1.0 + flat * 0.3)), Vector3.ZERO)
	stars.visible = face_name == "dizzy" and not captured
	stars.position = pos[HEAD] + Vector3(0, 0.3, 0)
	stars.rotation.y = _clock * 5.0
	shadow.visible = not captured
	var p: Vector3 = pos[PELVIS]
	shadow.position = Vector3(p.x, 0.025, p.z)
	shadow.scale = Vector3.ONE * clampf(1.3 - p.y * 0.35, 0.5, 1.2)
