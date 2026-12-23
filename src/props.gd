# The throwable things. Simple home-made physics, never more than MAX_LOOSE bodies.
extends Node3D

const T := preload("res://src/tuning.gd")
const M := preload("res://src/models.gd")

signal landed(prop)

const Table := preload("res://src/prop_table.gd")

# six places on the floor, clear of his feet and her hands
const SLOTS := [
	Vector3(-0.58, 0, 0.62), Vector3(0.58, 0, 0.62), Vector3(-0.8, 0, 0.0),
	Vector3(0.8, 0, 0.0), Vector3(-0.23, 0, 0.8), Vector3(0.23, 0, 0.8)]
static var _specs := {}

var items: Array = []
var target: Node3D            # the guy

func setup(names: Array, guy: Node3D) -> void:
	clear()
	target = guy
	for i in mini(names.size(), SLOTS.size()):
		var kind: String = names[i]
		var home: Vector3 = SLOTS[i]
		_spawn(kind, home, home)

# Tiny things are made bigger and huge things smaller, so all are easy to grab.
static func spec_of(kind: String) -> Dictionary:
	if _specs.has(kind):
		return _specs[kind]
	var node := M.make(kind)
	var b := M.bounds(node)
	node.free()
	var longest := maxf(b.size.x, maxf(b.size.y, b.size.z))
	var scale := clampf(longest, 0.34, 0.6) / longest
	if kind == "pan_armour":
		scale = 0.4
	var size := b.size * scale
	var row: Array = Table.KINDS.get(kind, ["", "", 0.0, 0.4, "", "ffffff", ""])
	_specs[kind] = {"r": clampf((size.x + size.y + size.z) / 5.0, 0.13, 0.22), "h": size.y * 0.5, "scale": scale,
		"middle": b.get_center(), "label": row[0], "word": row[1], "power": row[2], "mass": row[3], "sound": row[4],
		"color": Color(row[5]), "effect": row[6], "bounce": 0.6 if row[6] == "bounce" else 0.22}
	return _specs[kind]

func _spawn(kind: String, at: Vector3, home: Vector3) -> Dictionary:
	var spec := spec_of(kind)
	var node := Node3D.new()
	var model := M.make(kind)
	node.add_child(model)
	model.scale = Vector3.ONE * spec.scale
	model.position = -spec.middle * spec.scale
	M.toon(model, 0.005)
	add_child(node)
	var shadow := M.blob_shadow(spec.r * 1.35)
	add_child(shadow)
	home.y = spec.h
	if at.y < spec.h:
		at.y = spec.h
	var p := {"kind": kind, "node": node, "shadow": shadow, "pos": at, "vel": Vector3.ZERO, "spin": Vector3.ZERO, "home": home,
		"state": "rest", "timer": 0.0, "spec": spec}
	node.position = at
	node.rotation.y = randf_range(-0.5, 0.5)
	items.append(p)
	return p

# One more thing on the floor or falling from the sky.
func drop_in(kind: String, at: Vector3, vel := Vector3.ZERO) -> Dictionary:
	if items.size() >= T.MAX_LOOSE:
		return {}
	var p := _spawn(kind, at, Vector3(clampf(at.x, -0.8, 0.8), 0, 0.9))
	p.state = "thrown"
	p.vel = vel
	p.spin = Vector3(4, 3, 5)
	return p

func clear() -> void:
	for p in items:
		p.node.queue_free()
		p.shadow.queue_free()
	items.clear()

func loose_count() -> int:
	return items.size()

# Nearest prop under the ray, or empty.
func pick(origin: Vector3, dir: Vector3) -> Dictionary:
	var best := {}
	var best_d := 1e9
	for p in items:
		if p.state == "gone" or p.kind == "watermelon_split":
			continue
		var c := Geometry3D.get_closest_point_to_segment(p.pos, origin, origin + dir * 12.0)
		var d := c.distance_to(p.pos)
		if d < p.spec.r + 0.05 and d < best_d:
			best_d = d
			best = p
	return best

func hold(p: Dictionary, at: Vector3) -> void:
	p.state = "held"
	p.vel = Vector3.ZERO
	p.pos = at

func throw(p: Dictionary, vel: Vector3) -> void:
	p.state = "thrown"
	p.vel = vel
	p.spin = Vector3(randf_range(-9, 9), randf_range(-6, 6), randf_range(-9, 9))
	p.timer = 0.0

func drop(p: Dictionary) -> void:
	p.state = "loose"
	p.vel = Vector3.ZERO
	p.timer = 0.0

# Break it apart; it comes back to its place later.
func shatter(p: Dictionary) -> void:
	p.state = "gone"
	p.timer = 3.2
	p.node.visible = false
	if p.kind == "watermelon":
		for s in [-1.0, 1.0]:
			if items.size() >= T.MAX_LOOSE:
				break
			var half := _spawn("watermelon_split", p.pos, p.pos)
			half.state = "thrown"
			half.vel = Vector3(s * 1.2, 1.6, 0.8)
			half.spin = Vector3(3, 2, 6 * s)

func step(dt: float) -> void:
	for i in range(items.size() - 1, -1, -1):
		var p: Dictionary = items[i]
		var n: Node3D = p.node
		if p.state == "gone":
			p.timer -= dt
			if p.timer <= 0.0:
				if p.has("once"):
					n.queue_free()
					p.shadow.queue_free()
					items.remove_at(i)
					continue
				_home(p)
		elif p.state == "held":
			n.position = p.pos
			n.rotate_y(dt * 2.0)
		elif p.state == "thrown" or p.state == "loose":
			p.timer += dt
			p.vel.y -= T.GRAVITY * dt
			p.pos += p.vel * dt
			n.rotation += p.spin * dt
			if p.state == "thrown" and p.spec.power > 0.0 and target != null:
				var hit: Dictionary = target.touches(p.pos, p.spec.r * 0.6)
				if not hit.is_empty():
					p.state = "loose"
					landed.emit({"prop": p, "hit": hit, "vel": p.vel})
					p.vel = Vector3(-p.vel.x * 0.2, 1.4, absf(p.vel.z) * 0.25 + 0.5)
			if p.pos.y < p.spec.h:
				p.pos.y = p.spec.h
				if p.state == "thrown" and p.spec.power > 0.0 and p.vel.length() > 3.0:
					landed.emit({"prop": p, "hit": {}, "vel": p.vel})
					p.state = "loose" if p.state != "gone" else "gone"
				p.vel.y = absf(p.vel.y) * p.spec.bounce
				p.vel.x *= 0.7
				p.vel.z *= 0.7
				p.spin *= 0.6
				if p.vel.length() < 0.35:
					p.vel = Vector3.ZERO
					p.spin = Vector3.ZERO
					n.rotation = Vector3(0, n.rotation.y, 0)
			if absf(p.pos.x) > 1.1:
				p.pos.x = signf(p.pos.x) * 1.1
				p.vel.x *= -0.5
			if p.pos.z < -1.35 or p.pos.z > 1.5:
				p.pos.z = clampf(p.pos.z, -1.35, 1.5)
				p.vel.z *= -0.5
			n.position = p.pos
			if p.timer > 2.6 and p.state != "gone":
				if p.kind == "watermelon_split" or p.has("once"):
					n.queue_free()
					p.shadow.queue_free()
					items.remove_at(i)
					continue
				_home(p)
		p.shadow.visible = p.state != "gone"
		p.shadow.position = Vector3(p.pos.x, 0.016, p.pos.z)
		p.shadow.scale = Vector3.ONE * clampf(1.1 - (p.pos.y - p.spec.h) * 0.4, 0.3, 1.0)

func _home(p: Dictionary) -> void:
	p.state = "rest"
	p.vel = Vector3.ZERO
	p.spin = Vector3.ZERO
	p.pos = p.home
	p.node.visible = true
	p.node.position = p.home
	p.node.rotation = Vector3(0, randf_range(-0.6, 0.6), 0)
