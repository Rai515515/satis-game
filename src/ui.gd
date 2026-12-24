# All 2D screens.
extends CanvasLayer

const W := preload("res://src/widgets.gd")
const Hitbook := preload("res://src/hitbook.gd")

var app: Node
var root: Control
var screen: Control
var bar: Control
var timer_label: Label
var special_btn: Button
var bubbles := {}
var fx_layer: Control
var hint_label: Label
var hint_time := 0.0
var toast_label: Label
var move_btns: Array = []
var twist_label: Label
var flash_rect: ColorRect
var film_rect: Control

func _ready() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

func _fresh() -> Control:
	if screen != null:
		screen.queue_free()
	screen = Control.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(screen)
	bar = null
	timer_label = null
	special_btn = null
	bubbles = {}
	fx_layer = null
	hint_label = null
	toast_label = null
	move_btns = []
	twist_label = null
	flash_rect = null
	film_rect = null
	return screen

# A full-width column, centred, with margins.
func _column(parent: Control, top: float, bottom: float, gap := 16) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 0
	v.offset_right = 0
	v.offset_top = top
	v.offset_bottom = -bottom
	v.add_theme_constant_override("separation", gap)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(v)
	return v

func _centered(parent: Control, c: Control, width: float) -> void:
	c.custom_minimum_size.x = width
	c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(c)

func _shade(parent: Control, alpha: float) -> void:
	var r := ColorRect.new()
	r.color = Color(1.0, 0.82, 0.62, alpha)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(r)

# ---------- title ----------
func show_start() -> void:
	var s := _fresh()
	var tap := Button.new()
	tap.set_anchors_preset(Control.PRESET_FULL_RECT)
	tap.flat = true
	tap.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed"]:
		tap.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	tap.pressed.connect(app.show_menu)
	s.add_child(tap)
	var v := _column(s, 120, 90)
	v.add_child(W.label("SATISFACTION", 92, Color("ff4f79"), 24, W.INK))
	v.add_child(W.label("He says dumb things. You respond.", 32, W.INK, 10))
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(gap)
	var go := W.label("TAP TO START", 54, W.INK, 18)
	v.add_child(go)
	var tw := go.create_tween().set_loops()
	tw.tween_property(go, "modulate:a", 0.35, 0.6)
	tw.tween_property(go, "modulate:a", 1.0, 0.6)

# ---------- scene select ----------
const CHAPTERS := [["AT HOME", "ffb35c"], ["OUT AND ABOUT", "7fd0ff"], ["NO MERCY", "ff8ab5"]]
var chapter := -1

func show_menu(scenes: Array) -> void:
	if chapter < 0:          # open where she left off
		chapter = 0
		for sc in scenes:
			if int(app.save.data.stars.get(sc.id, 0)) > 0:
				chapter = clampi(int(sc.order - 1) / 10, 0, 2)
	var s := _fresh()
	_shade(s, 0.55)
	var v := _column(s, 40, 36, 20)
	v.add_child(W.label("PICK A CRIME", 62, Color("ff4f79"), 18, W.INK))
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 12)
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(tabs)
	for c in 3:
		var got := 0
		for sc in scenes:
			if clampi(int(sc.order - 1) / 10, 0, 2) == c:
				got += int(app.save.data.stars.get(sc.id, 0))
		var tab := W.button("%s\n%d / 30" % [CHAPTERS[c][0], got], Color(CHAPTERS[c][1]) if c == chapter else Color("e9dccb"), 23)
		tab.name = "Tab%d" % c
		tab.custom_minimum_size = Vector2(212, 92)
		tab.pressed.connect(func():
			chapter = c
			app.sfx.play("paper")
			show_menu(scenes))
		tabs.add_child(tab)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var holder := CenterContainer.new()
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(holder)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 16)
	holder.add_child(grid)
	var colors := [Color("ffd23f"), Color("ff9ecb"), Color("9fe8b0"), Color("9fd0ff"), Color("d0b8ff")]
	var i := 0
	for scene in scenes:
		if clampi(int(scene.order - 1) / 10, 0, 2) != chapter:
			continue
		var broken: bool = scene.error != ""
		var b := W.button("", Color("ffb0a0") if broken else colors[i % colors.size()])
		b.custom_minimum_size = Vector2(320, 132)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		var inner := VBoxContainer.new()
		inner.set_anchors_preset(Control.PRESET_FULL_RECT)
		inner.alignment = BoxContainer.ALIGNMENT_CENTER
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(inner)
		var name := W.label(("Broken: " if broken else "%d. " % int(scene.order)) + str(scene.title), 34 if str(scene.title).length() < 14 else 28)
		name.add_theme_constant_override("line_spacing", -4)
		name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name.custom_minimum_size.x = 290
		inner.add_child(name)
		if not broken:
			var stars := W.Stars.new(int(app.save.data.stars.get(scene.id, 0)), 20.0)
			stars.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			inner.add_child(stars)
		b.pressed.connect(app.play_scene.bind(scene))
		grid.add_child(b)
		i += 1
	var book := W.button("HIT BOOK", Color("ff8a3d"), 38)
	book.pressed.connect(show_book)
	_centered(v, book, 660)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	var snd := W.button("", W.CREAM, 26)
	snd.name = "SoundButton"
	snd.custom_minimum_size.x = 206
	var mus := W.button("", W.CREAM, 26)
	mus.name = "MusicButton"
	mus.custom_minimum_size.x = 206
	var shake := W.button("", W.CREAM, 26)
	shake.name = "ShakeButton"
	shake.custom_minimum_size.x = 206
	var refresh := func():
		snd.text = "Sound: " + ("ON" if app.save.data.sound else "OFF")
		mus.text = "Music: " + ("ON" if app.save.data.music else "OFF")
		shake.text = "Shake: " + ("LOW" if app.save.data.reduced_shake else "ON")
	refresh.call()
	snd.pressed.connect(func():
		app.toggle("sound")
		refresh.call())
	mus.pressed.connect(func():
		app.toggle("music")
		refresh.call())
	shake.pressed.connect(func():
		app.toggle("reduced_shake")
		refresh.call())
	row.add_child(snd)
	row.add_child(mus)
	row.add_child(shake)

# ---------- hit book ----------
func show_book() -> void:
	app.sfx.play("paper")
	var s := _fresh()
	_shade(s, 0.92)
	var v := _column(s, 36, 36, 18)
	var hits: Dictionary = app.save.data.hits
	var all := Hitbook.all_hits()
	var got := all.filter(func(id): return hits.has(id)).size()
	v.add_child(W.label("HIT BOOK", 62, Color("ff4f79"), 18, W.INK))
	var secrets: int = app.combos.filter(func(c): return app.save.data.combos.has(c.id)).size()
	v.add_child(W.label("Hits %d / %d     Secrets %d / %d" % [got, all.size(), secrets, app.combos.size()], 32))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 14)
	list.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(list)
	list.add_child(W.label("SECRET COMBOS", 38, Color("8f6bff")))
	for c in app.combos:
		var known: bool = app.save.data.combos.has(c.id)
		var text: String = c.name if known else "???"
		var sub: String = " + ".join(c.steps.map(func(st): return "any " + st.trim_suffix("_*") if st.ends_with("*") else Hitbook.nice(st))) if known else "Hint: " + c.hint
		list.add_child(_book_row(text, sub, known))
	list.add_child(W.label("HITS", 38, Color("8f6bff")))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	center.add_child(grid)
	list.add_child(center)
	for id in all:
		var known: bool = hits.has(id)
		var l := W.label(Hitbook.nice(id) if known else "???", 26)
		var p := PanelContainer.new()
		p.mouse_filter = Control.MOUSE_FILTER_PASS
		p.add_theme_stylebox_override("panel", W.box(Color("fff6e6") if known else Color("d9ccba"), 18, 4))
		p.custom_minimum_size = Vector2(316, 70)
		p.add_child(l)
		grid.add_child(p)
	var back := W.button("BACK", Color("ffd23f"), 38)
	back.pressed.connect(app.show_menu)
	_centered(v, back, 660)

func _book_row(title: String, sub: String, known: bool) -> Control:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.add_theme_stylebox_override("panel", W.box(Color("ffe9a8") if known else Color("fff6e6"), 20, 4))
	p.custom_minimum_size.x = 650
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(v)
	v.add_child(W.label(title, 32))
	var l := W.label(sub, 24)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 610
	v.add_child(l)
	return p

# ---------- broken scene ----------
func show_error(message: String) -> void:
	var s := _fresh()
	_shade(s, 0.9)
	var v := _column(s, 300, 200, 40)
	v.add_child(W.label("This scene is broken", 48, Color("e8484c"), 12, W.CREAM))
	var l := W.label(message, 32)
	l.name = "ErrorText"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_centered(v, l, 620)
	var back := W.button("BACK", Color("ffd23f"), 38)
	back.pressed.connect(app.show_menu)
	_centered(v, back, 400)

# ---------- in a round ----------
func show_hud(data: Dictionary) -> void:
	var s := _fresh()
	fx_layer = Control.new()
	fx_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_child(fx_layer)
	var goof := W.label(data.goof, 30, W.INK, 12)
	goof.name = "Goof"
	goof.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goof.set_anchors_preset(Control.PRESET_TOP_WIDE)
	goof.offset_top = 24
	goof.offset_left = 110
	goof.offset_right = -110
	s.add_child(goof)
	var back := W.button("X", W.CREAM, 30)
	back.custom_minimum_size = Vector2(76, 76)
	back.position = Vector2(16, 20)
	back.pressed.connect(app.show_menu)
	s.add_child(back)
	for who in ["girl", "guy"]:
		var b := W.Bubble.new()
		s.add_child(b)
		bubbles[who] = b
	var skip := W.label("tap to skip", 26, W.INK, 8)
	skip.name = "Skip"
	skip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	skip.offset_top = -90
	skip.offset_bottom = -40
	s.add_child(skip)

func fight_mode() -> void:
	screen.get_node("Skip").queue_free()
	screen.get_node("Goof").hide()
	bar = W.Bar.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 108
	bar.offset_right = -130
	bar.offset_top = 34
	bar.offset_bottom = 82
	screen.add_child(bar)
	timer_label = W.label("30", 52, W.INK, 14)
	timer_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	timer_label.offset_left = -124
	timer_label.offset_top = 24
	timer_label.offset_right = -14
	timer_label.offset_bottom = 94
	screen.add_child(timer_label)
	special_btn = W.button("SPECIAL!", Color("ff4f79"), 54, Color.WHITE)
	special_btn.set_anchors_preset(Control.PRESET_CENTER_TOP)
	special_btn.offset_left = -190
	special_btn.offset_right = 190
	special_btn.offset_top = 132
	special_btn.offset_bottom = 236
	special_btn.pivot_offset = Vector2(190, 52)
	special_btn.visible = false
	special_btn.pressed.connect(app.game.press_special)
	screen.add_child(special_btn)
	var tw := special_btn.create_tween().set_loops()
	tw.tween_property(special_btn, "scale", Vector2(1.08, 1.08), 0.3)
	tw.tween_property(special_btn, "scale", Vector2.ONE, 0.3)
	twist_label = W.label("", 31, W.CREAM, 14, W.INK)
	twist_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	twist_label.offset_top = 88
	twist_label.offset_left = 20
	twist_label.offset_right = -20
	screen.add_child(twist_label)
	for i in 2:
		var spec: Dictionary = app.moves.LIST[app.game.data.moves[i]]
		var b := W.MoveButton.new(spec.name, Color(spec.color))
		b.set_anchors_preset(Control.PRESET_BOTTOM_LEFT if i == 0 else Control.PRESET_BOTTOM_RIGHT)
		b.offset_left = 16 if i == 0 else -346
		b.offset_right = 346 if i == 0 else -16
		b.offset_top = -118
		b.offset_bottom = -22
		b.pressed.connect(app.game.press_move.bind(i))
		screen.add_child(b)
		move_btns.append(b)
	hint_label = W.label("Tap, swipe, hold, grab. Flick things at him.", 28, W.INK, 10)
	hint_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	hint_label.offset_top = 134
	hint_label.offset_left = 20
	hint_label.offset_right = -20
	screen.add_child(hint_label)
	hint_time = 4.0
	hint_label.visible = app.save.data.hits.size() < 8

func set_status(value: float, time_left: float, full: bool, cool := [0.0, 0.0], furious := 0.0) -> void:
	if bar == null:
		return
	bar.value = value
	timer_label.text = str(int(ceil(time_left)))
	timer_label.add_theme_color_override("font_color", Color("e0302f") if furious > 0.0 or time_left < 6.0 else W.INK)
	special_btn.visible = full
	for i in move_btns.size():
		move_btns[i].cool = cool[i] / 8.0
	if full:
		hint_label.visible = false

func special_mode(name: String) -> void:
	if bar == null:
		return
	for n in [bar, timer_label, special_btn, hint_label, twist_label] + move_btns:
		n.visible = false
	banner(name, Color("ff4f79"), 2.0)

func say(who: String, text: String, seconds: float) -> void:
	if not bubbles.has(who):
		return
	var other := "guy" if who == "girl" else "girl"
	bubbles[other].visible = false
	bubbles[who].say(text, seconds)

# The scene's rule, always visible under the bar.
func twist(text: String) -> void:
	if twist_label != null and twist_label.text != text:
		twist_label.text = text

func flash(color: Color, alpha: float) -> void:
	if screen == null:
		return
	if flash_rect == null:
		flash_rect = ColorRect.new()
		flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		screen.add_child(flash_rect)
	if app.save.data.reduced_shake:
		alpha *= 0.3
	flash_rect.color = Color(color, alpha)

# Blue old-video look while time is stopped.
func film(on: bool) -> void:
	if screen == null:
		return
	if film_rect == null and on:
		film_rect = W.Film.new()
		film_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		screen.add_child(film_rect)
		screen.move_child(film_rect, 0)
	if film_rect != null:
		film_rect.visible = on

func zed(world: Vector3) -> void:
	if fx_layer == null:
		return
	var l := W.label("Z", 60, Color("dfe9ff"), 14, W.INK)
	l.position = app.camera.unproject_position(world) + Vector2(30, -40)
	fx_layer.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position", l.position + Vector2(70, -110), 1.0)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 1.0)
	tw.tween_callback(l.queue_free)

func mom_says(text: String) -> void:
	if fx_layer == null:
		return
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", W.box(Color("ffe3f0"), 24, 5))
	var l := W.label("Mom: " + text, 27)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 230
	p.add_child(l)
	p.position = Vector2(14, 150)
	fx_layer.add_child(p)
	var tw := p.create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.3)
	tw.tween_callback(p.queue_free)

func hush() -> void:
	for b in bubbles.values():
		b.visible = false

func hint(text: String) -> void:
	if hint_label != null:
		hint_label.text = text
		hint_label.visible = true
		hint_time = 2.5

func pop(at: Vector2, word: String, color: Color, radius: float) -> void:
	if fx_layer == null or fx_layer.get_child_count() > 8:
		return
	var p := W.Pop.new()
	p.position = at
	p.word = word
	p.color = color
	p.radius = radius
	fx_layer.add_child(p)

func banner(text: String, color: Color, seconds := 1.1) -> void:
	if screen == null:
		return
	var l := W.label(text, 66 if text.length() < 16 else 42, color, 22, W.INK)
	l.set_anchors_preset(Control.PRESET_TOP_WIDE)
	l.offset_top = 150
	l.offset_bottom = 250
	l.pivot_offset = Vector2(root.size.x / 2, 50)
	l.scale = Vector2(0.3, 0.3)
	screen.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(seconds)
	tw.tween_property(l, "modulate:a", 0.0, 0.25)
	tw.tween_callback(l.queue_free)

func toast(text: String) -> void:
	if toast_label != null:
		toast_label.text = text

func show_end(r: Dictionary) -> void:
	for n in screen.get_children():
		n.queue_free()
	bar = null
	timer_label = null
	special_btn = null
	hint_label = null
	fx_layer = null
	bubbles = {}
	move_btns = []
	twist_label = null
	flash_rect = null
	film_rect = null
	var s := screen
	var head := _column(s, 40, 0, 6)
	head.add_child(W.label(r.title, 56 if r.title.length() < 19 else 44, Color("ff4f79"), 18, W.INK))
	head.add_child(W.label(r.scene, 30, W.INK, 10))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", W.box(Color(1, 0.96, 0.9, 0.96), 34, 6))
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 40
	panel.offset_right = -40
	panel.offset_top = -590
	panel.offset_bottom = -30
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	s.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	var stars := W.Stars.new(r.stars, 44.0)
	stars.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(stars)
	v.add_child(W.label("%d%% satisfied" % r.percent, 50))
	var line := "%d different hits" % r.hits
	if r.new > 0:
		line += "  (%d new!)" % r.new
	v.add_child(W.label(line, 30))
	if not r.combos.is_empty():
		v.add_child(W.label("Secret combos found: %d" % r.combos.size(), 28, Color("8f6bff")))
	toast_label = W.label("", 24)
	v.add_child(toast_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	v.add_child(row)
	var replay := W.button("Replay", Color("9fd0ff"))
	replay.pressed.connect(app.replay)
	var next := W.button("Next", Color("9fe8b0"))
	next.pressed.connect(app.next_scene)
	for b in [replay, next]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	var share := W.button("Share", Color("ffd23f"))
	share.pressed.connect(app.share_card.bind(r))
	v.add_child(share)
	var menu := W.button("Menu", W.CREAM, 28)
	menu.custom_minimum_size.y = 62
	menu.pressed.connect(app.show_menu)
	v.add_child(menu)

# Keeps bubbles above heads.
func step(delta: float) -> void:
	if flash_rect != null:
		flash_rect.color.a = maxf(0.0, flash_rect.color.a - delta * 3.0)
	if hint_label != null and hint_label.visible:
		hint_time -= delta
		if hint_time <= 0.0:
			hint_label.visible = false
	for who in bubbles:
		var b: Control = bubbles[who]
		if b.visible:
			b.time -= delta
			if b.time <= 0.0:
				b.visible = false
				continue
			var head: Vector3 = app.guy.head_top() if who == "guy" else app.girl.global_position + Vector3(0, 2.45, 0)
			var at: Vector2 = app.camera.unproject_position(head)
			if app.camera.is_position_behind(head) or not app.girl.visible and who == "girl":
				at = Vector2(root.size.x * 0.3, root.size.y * 0.86)
			var chin: bool = who == "guy" and app.game.state == "fight"
			if chin:
				at = app.camera.unproject_position(app.guy.capture_xf * (app.guy.pos[app.guy.NECK] + Vector3(0, 0.08, 0.2)))
			b.place(at, root.size, chin)
