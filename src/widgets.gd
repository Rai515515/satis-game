# Small 2D drawing pieces: buttons, stars, the bar, hit pop-ups, speech bubbles.
extends RefCounted

const INK := Color("33202a")
const CREAM := Color("fff6e6")

static func box(color: Color, radius := 26, border := 6, edge := INK) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.set_border_width_all(border)
	s.border_color = edge
	s.set_content_margin_all(16)
	s.shadow_color = Color(0.2, 0.1, 0.1, 0.25)
	s.shadow_offset = Vector2(0, 7)
	s.shadow_size = 1
	return s

static func label(text: String, size: int, color := INK, outline := 0, outline_color := CREAM) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if outline > 0:
		l.add_theme_constant_override("outline_size", outline)
		l.add_theme_color_override("font_outline_color", outline_color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func button(text: String, color: Color, size := 34, text_color := INK) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", size)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, text_color)
	b.add_theme_stylebox_override("normal", box(color))
	b.add_theme_stylebox_override("hover", box(color.lightened(0.1)))
	b.add_theme_stylebox_override("pressed", box(color.darkened(0.12)))
	b.add_theme_constant_override("outline_size", 0)
	b.custom_minimum_size = Vector2(0, 86)
	return b

static func star_points(center: Vector2, outer: float, inner: float, points := 5, turn := -PI / 2) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in points * 2:
		var a := turn + i * PI / points
		p.append(center + Vector2(cos(a), sin(a)) * (outer if i % 2 == 0 else inner))
	return p

static func draw_star(c: CanvasItem, center: Vector2, r: float, color: Color) -> void:
	var p := star_points(center, r, r * 0.46)
	c.draw_colored_polygon(p, color)
	p.append(p[0])
	c.draw_polyline(p, INK, maxf(3.0, r * 0.1), true)

class Stars extends Control:
	var count := 0
	var radius := 24.0
	func _init(n: int, r: float) -> void:
		count = n
		radius = r
		custom_minimum_size = Vector2(r * 7.2, r * 2.3)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		for i in 3:
			var at := Vector2(size.x / 2 + (i - 1) * radius * 2.3, size.y / 2 - (radius * 0.2 if i == 1 else 0.0))
			draw_star(self, at, radius, Color("ffcc33") if i < count else Color("cbbfae"))
	static func draw_star(c: CanvasItem, at: Vector2, r: float, color: Color) -> void:
		var p := PackedVector2Array()
		for i in 10:
			var a := -PI / 2 + i * PI / 5
			p.append(at + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.46))
		c.draw_colored_polygon(p, color)
		p.append(p[0])
		c.draw_polyline(p, Color("33202a"), maxf(3.0, r * 0.1), true)

class Bar extends Control:
	var value := 0.0
	var shown := 0.0
	var t := 0.0
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(delta: float) -> void:
		t += delta
		shown = lerpf(shown, value, minf(1.0, delta * 12.0))
		queue_redraw()
	func _draw() -> void:
		var back := StyleBoxFlat.new()
		back.bg_color = Color("fff6e6")
		back.set_corner_radius_all(int(size.y / 2))
		back.set_border_width_all(5)
		back.border_color = Color("33202a")
		draw_style_box(back, Rect2(Vector2.ZERO, size))
		var w := (size.x - 14) * clampf(shown / 100.0, 0.0, 1.0)
		if w > 2:
			var fill := StyleBoxFlat.new()
			fill.bg_color = Color("ff5a7a").lerp(Color("ffb020"), 0.5 + 0.5 * sin(t * 9.0)) if value >= 100.0 else Color("ff5a7a")
			fill.set_corner_radius_all(int((size.y - 14) / 2))
			draw_style_box(fill, Rect2(Vector2(7, 7), Vector2(maxf(w, size.y - 14), size.y - 14)))

class Pop extends Control:
	var word := ""
	var color := Color("ffd23f")
	var radius := 70.0
	var life := 0.45
	var t := 0.0
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(delta: float) -> void:
		t += delta
		if t > life:
			queue_free()
		queue_redraw()
	func _draw() -> void:
		var k := minf(1.0, t / 0.07)
		var fade := clampf((life - t) / 0.15, 0.0, 1.0)
		var r := radius * (0.4 + 0.6 * k) * (1.0 + 0.15 * t)
		var p := PackedVector2Array()
		for i in 18:
			var a := i * PI / 9.0 + t
			p.append(Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.55))
		draw_colored_polygon(p, Color(color, fade))
		p.append(p[0])
		draw_polyline(p, Color(0.2, 0.12, 0.16, fade), 6.0, true)
		if word != "":
			var f := ThemeDB.fallback_font
			var fs := int(radius * 0.55)
			var w := f.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var at := Vector2(-w / 2, fs * 0.35)
			draw_string_outline(f, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 12, Color(0.2, 0.12, 0.16, fade))
			draw_string(f, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 0.98, 0.9, fade))

class Bubble extends PanelContainer:
	var text_label: Label
	var time := 0.0
	var tail := Vector2.ZERO
	var fresh := 0
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var s := StyleBoxFlat.new()
		s.bg_color = Color("ffffff")
		s.set_corner_radius_all(30)
		s.set_border_width_all(5)
		s.border_color = Color("33202a")
		s.set_content_margin_all(20)
		add_theme_stylebox_override("panel", s)
		text_label = Label.new()
		text_label.add_theme_font_size_override("font_size", 34)
		text_label.add_theme_color_override("font_color", Color("33202a"))
		text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_child(text_label)
		visible = false
	func say(text: String, seconds: float) -> void:
		text_label.text = text
		var f := ThemeDB.fallback_font
		var w := clampf(f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x + 8.0, 90.0, 400.0)
		text_label.custom_minimum_size = Vector2(w, 0)
		text_label.size = Vector2(w, 0)
		time = seconds
		visible = true
		modulate.a = 0.0      # the first frame still has the old size
		fresh = 2
	# Sit above a point on screen, staying inside the screen.
	var below := false      # hangs under the point, so his face and hat stay visible
	func place(anchor: Vector2, screen: Vector2, under := false) -> void:
		below = under
		fresh -= 1
		if fresh <= 0:
			modulate.a = 1.0
		size = get_combined_minimum_size()
		var at := Vector2(anchor.x - size.x / 2, anchor.y + 30 if under else anchor.y - size.y - 30)
		at.x = clampf(at.x, 14, maxf(14, screen.x - size.x - 14))
		at.y = clampf(at.y, 185, screen.y - size.y - 200)
		position = at
		tail = anchor - at
		queue_redraw()
	func _draw() -> void:
		var x := clampf(tail.x, 40, size.x - 40)
		var p := PackedVector2Array([Vector2(x - 18, size.y - 5), Vector2(x, size.y + 24), Vector2(x + 18, size.y - 5)])
		if below:
			p = PackedVector2Array([Vector2(x - 18, 5), Vector2(x, -24), Vector2(x + 18, 5)])
		draw_colored_polygon(p, Color.WHITE)
		draw_polyline(p, Color("33202a"), 5.0, true)

# Round-cornered button with a colour that fills back up while it recharges.
class MoveButton extends Button:
	var tint := Color.WHITE
	var cool := 0.0:
		set(v):
			if v != cool:
				cool = v
				queue_redraw()
	var words := ""
	func _init(t: String, c: Color) -> void:
		words = t
		tint = c
		focus_mode = Control.FOCUS_NONE
		for st in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
	func _draw() -> void:
		var ready := cool <= 0.0
		var down := 5.0 if is_pressed() and ready else 0.0
		var r := Rect2(Vector2(0, down), size - Vector2(0, 8))
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(28)
		s.bg_color = Color("8d8190")
		s.shadow_color = Color(0.2, 0.1, 0.1, 0.35)
		s.shadow_offset = Vector2(0, 7 - down)
		s.shadow_size = 1
		draw_style_box(s, r)
		var fill := StyleBoxFlat.new()
		fill.set_corner_radius_all(28)
		fill.bg_color = tint if ready else tint.darkened(0.35)
		var w := r.size.x * (1.0 - clampf(cool, 0.0, 1.0))
		if w > 50.0:
			draw_style_box(fill, Rect2(r.position, Vector2(w, r.size.y)))
		var edge := StyleBoxFlat.new()
		edge.draw_center = false
		edge.set_corner_radius_all(28)
		edge.set_border_width_all(6)
		edge.border_color = Color("33202a")
		draw_style_box(edge, r)
		var f := ThemeDB.fallback_font
		var fs := 36
		var tw := f.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if tw > size.x - 36:
			fs = int(fs * (size.x - 36) / tw)
			tw = f.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(f, Vector2((size.x - tw) / 2, r.position.y + r.size.y / 2 + fs * 0.35), words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("33202a") if ready else Color(1, 1, 1, 0.75))

class Film extends Control:
	var t := 0.0
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.35, 0.6, 1.0, 0.18))
		for i in 6:
			var y := fmod(t * 260.0 + i * size.y / 6.0, size.y)
			draw_rect(Rect2(0, y, size.x, 6 + i * 3), Color(1, 1, 1, 0.13))
