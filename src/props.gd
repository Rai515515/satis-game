# The throwable things. Simple home-made physics, never more than MAX_LOOSE bodies.
extends Node3D

const T := preload("res://src/tuning.gd")
const M := preload("res://src/models.gd")

signal landed(prop)

# radius, resting height, weight, bounce, hit strength, sound, knocks him down, label
const KINDS := {
	"slipper": {"r": 0.15, "h": 0.04, "mass": 0.4, "bounce": 0.35, "power": 0.45, "sound": "slap", "label": "Slipper"},
	"pillow": {"r": 0.2, "h": 0.1, "mass": 0.5, "bounce": 0.12, "power": 0.35, "sound": "pillow", "label": "Pillow"},
	"frying_pan": {"r": 0.17, "h": 0.035, "mass": 1.6, "bounce": 0.25, "power": 0.9, "sound": "bong", "label": "Frying pan"},
	"flower_pot": {"r": 0.15, "h": 0.1, "mass": 1.1, "bounce": 0.1, "power": 0.75, "sound": "crack", "label": "Flower pot"},
	"watermelon": {"r": 0.19, "h": 0.17, "mass": 1.4, "bounce": 0.1, "power": 0.8, "sound": "splat", "label": "Watermelon"},
	"chair": {"r": 0.21, "h": 0.26, "mass": 2.2, "bounce": 0.2, "power": 1.0, "sound": "wood", "label": "Chair"},
	"newspaper": {"r": 0.14, "h": 0.06, "mass": 0.25, "bounce": 0.4, "power": 0.3, "sound": "paper", "label": "Newspaper"},
	"water_bucket": {"r": 0.17, "h": 0.11, "mass": 1.3, "bounce": 0.15, "power": 0.7, "sound": "splash", "label": "Water bucket"},
}
const SLOTS := [
	Vector3(-0.53, 0, 0.66), Vector3(-0.19, 0, 0.74), Vector3(0.19, 0, 0.74), Vector3(0.53, 0, 0.66),
	Vector3(-0.71, 0, 0.18), Vector3(0.71, 0, 0.18), Vector3(-0.44, 0, 0.27), Vector3(0.44, 0, 0.27)]

var items: Array = []
var target: Node3D            # the guy

func setup(names: Array, guy: Node3D) -> void:
	clear()
	target = guy
	for i in mini(names.size(), SLOTS.size()):
		var kind: String = names[i]
		var home: Vector3 = SLOTS[i]
		home.y = KINDS[kind].h
		_spawn(kind, home, home)

func _spawn(kind: String, at: Vector3, home: Vector3) -> Dictionary:
	var node := M.make(kind)
	add_child(node)
	var spec: Dictionary = KINDS.get(kind, {"r": 0.12, "h": 0.03, "mass": 0.3, "bounce": 0.3, "power": 0.0, "sound": "", "label": ""})
	var p := {"kind": kind, "node": node, "pos": at, "vel": Vector3.ZERO, "spin": Vector3.ZERO, "home": home,
		"state": "rest", "timer": 0.0, "spec": spec}
	node.position = at
	node.rotation.y = randf_range(-0.6, 0.6)
	items.append(p)
	return p

func clear() -> void:
	for p in items:
		p.node.queue_free()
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
			half.spec.h = 0.04

func step(dt: float) -> void:
	for i in range(items.size() - 1, -1, -1):
		var p: Dictionary = items[i]
		var n: Node3D = p.node
		if p.state == "gone":
			p.timer -= dt
			if p.timer <= 0.0:
				_home(p)
		elif p.state == "held":
			n.position = p.pos
			n.rotate_y(dt * 2.0)
		elif p.state == "thrown" or p.state == "loose":
			p.timer += dt
			p.vel.y -= T.GRAVITY * dt
			p.pos += p.vel * dt
			n.rotation += p.spin * dt
			if p.state == "thrown" and p.kind != "watermelon_split" and target != null:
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
			if p.pos.z < -1.35 or p.pos.z > 1.1:
				p.pos.z = clampf(p.pos.z, -1.35, 1.1)
				p.vel.z *= -0.5
			n.position = p.pos
			if p.timer > 2.6 and p.state != "gone":
				if p.kind == "watermelon_split":
					n.queue_free()
					items.remove_at(i)
				else:
					_home(p)

func _home(p: Dictionary) -> void:
	p.state = "rest"
	p.vel = Vector3.ZERO
	p.spin = Vector3.ZERO
	p.pos = p.home
	p.node.visible = true
	p.node.position = p.home
	p.node.rotation = Vector3(0, randf_range(-0.6, 0.6), 0)
