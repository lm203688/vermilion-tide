extends Control
## Procedural story stage: six Ossory Colour Works settings and inked
## portraits of the four people of Mowbray Spit. Each chapter has its own
## architectural motif, lit by the red tide.

const Data = preload("res://scripts/data.gd")

var left_id := "vesper"
var right_id := "corinne"
var active_speaker := ""
var chapter_index := 0
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func set_cast(left: String, right: String, speaker: String = "") -> void:
	left_id = left
	right_id = right
	active_speaker = speaker
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 2.0 or h < 2.0:
		return
	var ch: Dictionary = Data.chapter(chapter_index)
	var tint: Color = ch["tint"]
	var accent: Color = ch["accent"]
	draw_rect(Rect2(0, 0, w, h), Color(0.028, 0.020, 0.026, 0.99))
	_draw_stage(w, h, tint, accent)
	# Vignette.
	draw_rect(Rect2(0, 0, w, h * 0.13), Color(0.010, 0.006, 0.010, 0.44))
	draw_rect(Rect2(0, h * 0.64, w, h * 0.36), Color(0.014, 0.008, 0.012, 0.40))
	# Portraits.
	var s := clampf(h / 140.0, 0.82, 1.12)
	if left_id == right_id:
		_spot(Vector2(w * 0.30, h * 0.40), s, Color(accent.r, accent.g, accent.b, 0.14))
		_draw_portrait(Vector2(w * 0.30, h * 0.40), s, left_id, true, accent)
	else:
		var lc := Vector2(w * 0.20, h * 0.40)
		var rc := Vector2(w * 0.80, h * 0.40)
		var l_act := active_speaker == left_id
		var r_act := active_speaker == right_id
		if l_act:
			_spot(lc, s, Color(accent.r, accent.g, accent.b, 0.16))
		elif r_act:
			_spot(rc, s, Color(accent.r, accent.g, accent.b, 0.16))
		_draw_portrait(lc, s, left_id, l_act, accent)
		_draw_portrait(rc, s, right_id, r_act, accent)
		if l_act:
			draw_rect(Rect2(w * 0.50, 0, w * 0.50, h * 0.86), Color(0.014, 0.008, 0.014, 0.36))
		elif r_act:
			draw_rect(Rect2(0, 0, w * 0.50, h * 0.86), Color(0.014, 0.008, 0.014, 0.40))
	# Frame lines.
	draw_line(Vector2(0, h - 1.0), Vector2(w, h - 1.0), Color(accent.r, accent.g, accent.b, 0.62), 1.0)
	draw_line(Vector2(0, 0), Vector2(w, 0), Color(accent.r, accent.g, accent.b, 0.44), 1.0)
	draw_line(Vector2(0, 3.0), Vector2(w, 3.0), Color(accent.r, accent.g, accent.b, 0.14), 1.0)
	if high_contrast:
		draw_rect(Rect2(0, 0, w, h), Color(0.94, 0.86, 0.68, 0.80), false, 1.5)


func _draw_stage(w: float, h: float, tint: Color, accent: Color) -> void:
	for i in range(12):
		var t := float(i) / 11.0
		var c := Color(tint.r * 0.16 + 0.022, tint.g * 0.14 + 0.018, tint.b * 0.16 + 0.022).lerp(
			Color(tint.r * 0.46 + 0.040, tint.g * 0.32 + 0.026, tint.b * 0.30 + 0.030), t)
		draw_rect(Rect2(0, h * 0.80 * t / 11.0, w, h * 0.80 / 11.0 + 1.2), c)
	draw_rect(Rect2(0, h * 0.76, w, h * 0.12), Color(0.024, 0.016, 0.020, 0.88))
	draw_line(Vector2(0, h * 0.76), Vector2(w, h * 0.76), Color(accent.r, accent.g, accent.b, 0.32), 1.0)
	match chapter_index:
		0: _stage_gate(w, h, accent)
		1: _stage_shed(w, h, accent)
		2: _stage_lofts(w, h, accent)
		3: _stage_vault(w, h, accent)
		4: _stage_cistern(w, h, accent)
		_: _stage_tide(w, h, accent)
	# Drifting embers / rain / dye motes.
	for i in range(22):
		var px := fmod(float(i * 79 + 23), w)
		var speed := 4.0 + (i % 5) * 2.2
		var py := fmod(float(i * 43 + 7) + (anim_time * speed if not reduce_motion else 0.0), h * 0.78)
		var col := Color(accent.r, accent.g, accent.b, 0.10 + (i % 3) * 0.05)
		if chapter_index == 1 or chapter_index == 5:
			px = fmod(px + (anim_time * 10.0 if not reduce_motion else 0.0), w)
			py = fmod(float(i * 43 + 7) - (anim_time * speed * 2.4 if not reduce_motion else 0.0) + h, h * 0.78)
			col = Color(1.0, 0.42, 0.22, 0.32) if i % 3 == 0 else col
		elif chapter_index == 0:
			var rx := fmod(px + (anim_time * 20.0 if not reduce_motion else 0.0), w)
			var ry := fmod(float(i * 53 + 3) + (anim_time * speed * 4.0 if not reduce_motion else 0.0), h * 0.78)
			draw_line(Vector2(rx, ry), Vector2(rx - 2.6, ry + 8), Color(0.70, 0.72, 0.80, 0.20), 1.0, true)
			continue
		draw_circle(Vector2(px, py), 1.0 + (i % 3) * 0.5, col)


func _stage_gate(w: float, h: float, accent: Color) -> void:
	# Oyster-gate stone arch with iron bars and two storm lanterns.
	var aw := w * 0.30
	var cx := w * 0.50
	var top := h * 0.05
	var bot := h * 0.78
	draw_rect(Rect2(cx - aw * 1.55, top + h * 0.12, aw * 0.50, bot - top), Color(0.058, 0.052, 0.058, 0.98))
	draw_rect(Rect2(cx + aw * 1.05, top + h * 0.12, aw * 0.50, bot - top), Color(0.058, 0.052, 0.058, 0.98))
	var arch := PackedVector2Array([
		Vector2(cx - aw, bot), Vector2(cx - aw, top + h * 0.20), Vector2(cx - aw * 0.55, top + h * 0.07),
		Vector2(cx, top + h * 0.02), Vector2(cx + aw * 0.55, top + h * 0.07), Vector2(cx + aw, top + h * 0.20),
		Vector2(cx + aw, bot),
	])
	draw_colored_polygon(arch, Color(0.030, 0.022, 0.030, 0.94))
	var edge := arch.duplicate()
	edge.append(arch[0])
	draw_polyline(edge, Color(accent.r, accent.g, accent.b, 0.42), 1.6, true)
	for k in range(5):
		var bx := cx - aw * 0.80 + aw * 0.40 * k
		draw_line(Vector2(bx, top + h * 0.09), Vector2(bx, bot), Color(0.12, 0.10, 0.11, 0.96), 2.6, true)
		draw_circle(Vector2(bx, bot - 3.0), 2.2, Color(0.12, 0.10, 0.11, 0.96))
	draw_line(Vector2(cx - aw, top + h * 0.28), Vector2(cx + aw, top + h * 0.28), Color(0.12, 0.10, 0.11, 0.96), 3.0)
	# Iron arch lettering plaque.
	draw_rect(Rect2(cx - aw * 0.62, top + h * 0.10, aw * 1.24, h * 0.048), Color(0.12, 0.10, 0.09, 0.95))
	draw_rect(Rect2(cx - aw * 0.62, top + h * 0.10, aw * 1.24, h * 0.048), Color(accent.r, accent.g, accent.b, 0.55), false, 1.0)
	draw_line(Vector2(cx - aw * 0.40, top + h * 0.124), Vector2(cx + aw * 0.40, top + h * 0.124), Color(accent.r, accent.g, accent.b, 0.35), 1.4)
	# Storm lanterns.
	for side in [-1.0, 1.0]:
		var lx: float = cx + float(side) * aw * 1.34
		var ly := top + h * 0.30
		var pulse := 0.72 + 0.28 * sin(anim_time * 3.1 + side if not reduce_motion else 0.0)
		draw_circle(Vector2(lx, ly), 38.0, Color(1.0, 0.58, 0.30, 0.07 * pulse))
		draw_rect(Rect2(lx - 5.0, ly - 9.0, 10.0, 18.0), Color(1.0, 0.74, 0.40, 0.88 * pulse))
		draw_rect(Rect2(lx - 6.5, ly - 11.0, 13.0, 2.6), Color(0.14, 0.11, 0.10, 1.0))
		draw_rect(Rect2(lx - 6.5, ly + 7.0, 13.0, 2.6), Color(0.14, 0.11, 0.10, 1.0))
		draw_line(Vector2(lx, ly - 14.0), Vector2(lx, ly - 9.0), Color(0.14, 0.11, 0.10, 1.0), 1.4)
	# Wet cobbles with red reflection.
	for k in range(4):
		draw_line(Vector2(w * 0.12, h * (0.69 + k * 0.018)), Vector2(w * 0.88, h * (0.69 + k * 0.018)), Color(0.10, 0.075, 0.075, 0.35), 1.0)
	draw_circle(Vector2(w * 0.50, h * 0.745), 34.0, Color(0.88, 0.22, 0.18, 0.10))


func _stage_shed(w: float, h: float, accent: Color) -> void:
	# Charred ribcage around three still-glowing madder vats.
	draw_rect(Rect2(0, 0, w, h * 0.78), Color(0.070, 0.030, 0.028, 0.38))
	for k in range(5):
		var rx := w * (0.10 + k * 0.20)
		var pts := PackedVector2Array([
			Vector2(rx - w * 0.03, h * 0.78), Vector2(rx - w * 0.012, h * 0.33),
			Vector2(rx, h * 0.06 + (k % 2) * h * 0.03), Vector2(rx + w * 0.02, h * 0.33),
			Vector2(rx + w * 0.05, h * 0.78),
		])
		draw_polyline(pts, Color(0.10, 0.06, 0.05, 0.94), 4.2, true)
		draw_polyline(pts, Color(0.34, 0.14, 0.10, 0.42), 1.3, true)
	draw_line(Vector2(0, h * 0.14), Vector2(w, h * 0.24), Color(0.10, 0.06, 0.05, 0.95), 5.0)
	# Broken roof slats with red sky gaps.
	for k in range(7):
		var sx := w * (0.06 + k * 0.14)
		draw_line(Vector2(sx, h * 0.10 + (k % 2) * h * 0.02), Vector2(sx + w * 0.09, h * 0.22), Color(0.96, 0.26, 0.18, 0.16), 2.2, true)
	for k in range(3):
		var vx := w * (0.24 + k * 0.26)
		var vy := h * 0.60
		draw_circle(Vector2(vx, vy), 30.0, Color(0.12, 0.072, 0.064, 0.96))
		draw_circle(Vector2(vx, vy), 23.0, Color(0.82, 0.20, 0.16, 0.72))
		draw_circle(Vector2(vx - 4.0, vy - 5.0), 12.0, Color(1.0, 0.46, 0.24, 0.35))
		draw_arc(Vector2(vx, vy), 29.0, 0.0, TAU, 24, Color(accent.r, accent.g, accent.b, 0.55), 1.8, true)
		draw_rect(Rect2(vx - 35.0, vy + 26.0, 70.0, 6.0), Color(0.11, 0.07, 0.06, 0.95))
	# Ash heaps at the floor.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.12, h * 0.78), Vector2(w * 0.32, h * 0.70), Vector2(w * 0.54, h * 0.78),
	]), Color(0.085, 0.07, 0.065, 0.88))


func _stage_lofts(w: float, h: float, accent: Color) -> void:
	# Long lines of hanging cloth with the register showing through in red.
	for k in range(3):
		var ly := h * (0.14 + k * 0.11)
		draw_line(Vector2(w * 0.06, ly), Vector2(w * 0.94, ly + h * 0.015), Color(0.64, 0.50, 0.30, 0.46), 1.4, true)
	var cloths := 9
	for i in range(cloths):
		var cx := w * (0.10 + i * 0.098)
		var cy := h * (0.16 + (i % 3) * 0.105)
		var cw := w * 0.070
		var chh := h * (0.17 + (i % 2) * 0.035)
		var sway := sin(anim_time * 0.7 + i * 0.8) * 2.0 if not reduce_motion else 0.0
		var cloth := PackedVector2Array([
			Vector2(cx, cy), Vector2(cx + cw, cy + 2.0),
			Vector2(cx + cw + sway, cy + chh), Vector2(cx + sway * 0.6, cy + chh - 3.0),
		])
		var tint_c := Color(0.32, 0.28, 0.25, 0.86) if i % 3 != 1 else Color(0.36, 0.16, 0.15, 0.88)
		draw_colored_polygon(cloth, tint_c)
		# Lines of the register glowing through the weave.
		for j in range(4):
			var yy := cy + chh * (0.24 + j * 0.17)
			draw_line(Vector2(cx + cw * 0.16, yy), Vector2(cx + cw * (0.62 + 0.16 * ((i + j) % 2)) + sway * 0.5, yy + 1.0), Color(0.96, 0.38, 0.26, 0.38), 1.3, true)
		draw_circle(Vector2(cx + cw * 0.5, cy + 2.0), 1.8, Color(0.74, 0.58, 0.34, 0.8))
	# A red-lit ladder to the upper gallery.
	draw_line(Vector2(w * 0.74, h * 0.08), Vector2(w * 0.66, h * 0.78), Color(0.20, 0.14, 0.10, 0.85), 2.2, true)
	draw_line(Vector2(w * 0.80, h * 0.08), Vector2(w * 0.72, h * 0.78), Color(0.20, 0.14, 0.10, 0.85), 2.2, true)
	for k in range(6):
		var t := 0.12 + k * 0.15
		draw_line(Vector2(w * (0.74 - 0.08 * t), h * (0.08 + 0.70 * t)), Vector2(w * (0.80 - 0.08 * t), h * (0.08 + 0.70 * t)), Color(0.20, 0.14, 0.10, 0.85), 1.6)
	# Big window with the red moon.
	draw_circle(Vector2(w * 0.86, h * 0.24), 24.0, Color(0.94, 0.28, 0.20, 0.28))
	draw_circle(Vector2(w * 0.86, h * 0.24), 14.0, Color(0.98, 0.40, 0.28, 0.50))


func _stage_vault(w: float, h: float, accent: Color) -> void:
	# Round colour vault: ring of vats, shelves of amber jars, the iron press.
	var ctr := Vector2(w * 0.50, h * 0.40)
	for k in range(8):
		var a := float(k) / 8.0 * TAU + 0.3
		var vx := ctr.x + cos(a) * w * 0.36
		var vy := ctr.y + sin(a) * h * 0.24 + h * 0.20
		var rr := 16.0 + (k % 3) * 2.0
		draw_circle(Vector2(vx, vy), rr + 5.0, Color(0.075, 0.062, 0.075, 0.95))
		var vc := [Color(0.86, 0.24, 0.20), Color(0.88, 0.64, 0.26), Color(0.18, 0.62, 0.56), Color(0.30, 0.38, 0.72)][k % 4] as Color
		draw_circle(Vector2(vx, vy), rr, Color(vc.r, vc.g, vc.b, 0.72))
		draw_circle(Vector2(vx - 4.0, vy - 5.0), rr * 0.34, Color(1.0, 0.88, 0.72, 0.28))
		draw_arc(Vector2(vx, vy), rr + 1.5, 0.0, TAU, 20, Color(0.72, 0.56, 0.30, 0.62), 1.4, true)
	# Tall shelves of colour jars behind.
	for side in [-1.0, 1.0]:
		var sx: float = ctr.x + float(side) * w * 0.38
		draw_rect(Rect2(sx - w * 0.085, h * 0.12, w * 0.17, h * 0.40), Color(0.05, 0.042, 0.055, 0.88))
		for row in range(3):
			var sy := h * (0.18 + row * 0.11)
			draw_line(Vector2(sx - w * 0.08, sy + 14.0), Vector2(sx + w * 0.08, sy + 14.0), Color(0.50, 0.38, 0.22, 0.55), 1.6)
			for col in range(3):
				var jx: float = sx - w * 0.052 + float(col) * w * 0.052
				var jc := [Color(0.90, 0.34, 0.24), Color(0.92, 0.68, 0.28), Color(0.22, 0.66, 0.58), Color(0.34, 0.42, 0.78), Color(0.82, 0.76, 0.62)][(row * 3 + col) % 5] as Color
				draw_rect(Rect2(jx - 4.0, sy - 2.0, 8.0, 15.0), Color(jc.r, jc.g, jc.b, 0.75))
				draw_rect(Rect2(jx - 4.0, sy - 5.0, 8.0, 3.0), Color(0.14, 0.11, 0.11, 0.95))
	# The great iron press in the centre.
	draw_rect(Rect2(ctr.x - 22.0, ctr.y - 30.0, 44.0, 58.0), Color(0.075, 0.065, 0.075, 0.98))
	draw_rect(Rect2(ctr.x - 28.0, ctr.y - 34.0, 56.0, 9.0), Color(0.15, 0.12, 0.12, 1.0))
	draw_rect(Rect2(ctr.x - 17.0, ctr.y - 15.0, 34.0, 7.0), Color(accent.r, accent.g, accent.b, 0.76))
	draw_circle(Vector2(ctr.x + 38.0, ctr.y - 8.0), 14.0, Color(0.14, 0.11, 0.11, 1.0))
	draw_arc(Vector2(ctr.x + 38.0, ctr.y - 8.0), 13.0, 0.0, TAU, 20, Color(accent.r, accent.g, accent.b, 0.55), 2.0, true)
	for k in range(5):
		var a2 := float(k) / 5.0 * TAU
		draw_line(Vector2(ctr.x + 38.0, ctr.y - 8.0), Vector2(ctr.x + 38.0 + cos(a2) * 12.0, ctr.y - 8.0 + sin(a2) * 12.0), Color(0.38, 0.30, 0.22, 0.85), 1.6)
	draw_line(Vector2(ctr.x + 38.0, ctr.y - 8.0), Vector2(ctr.x + 62.0, ctr.y - 22.0), Color(0.52, 0.40, 0.24, 0.88), 3.0, true)
	draw_circle(Vector2(ctr.x + 62.0, ctr.y - 22.0), 4.0, Color(0.72, 0.56, 0.30, 0.95))


func _stage_cistern(w: float, h: float, accent: Color) -> void:
	# Brick cistern under the works: three arches, black water, one hanging lamp.
	for k in range(3):
		var ac := w * (0.20 + k * 0.30)
		var aw := w * 0.12
		var shape := PackedVector2Array([
			Vector2(ac - aw, h * 0.58), Vector2(ac - aw, h * 0.34),
			Vector2(ac - aw * 0.55, h * 0.20), Vector2(ac, h * 0.14),
			Vector2(ac + aw * 0.55, h * 0.20), Vector2(ac + aw, h * 0.34),
			Vector2(ac + aw, h * 0.58),
		])
		draw_colored_polygon(shape, Color(0.026, 0.032, 0.036, 0.94))
		var edge := shape.duplicate()
		edge.append(shape[0])
		draw_polyline(edge, Color(accent.r, accent.g, accent.b, 0.28), 1.5, true)
		# Brick courses.
		for j in range(3):
			var by := h * (0.30 + j * 0.08)
			draw_line(Vector2(ac - aw, by), Vector2(ac + aw, by), Color(0.10, 0.10, 0.11, 0.55), 1.1)
	# Black cistern water with a red ring.
	draw_rect(Rect2(0, h * 0.58, w, h * 0.20), Color(0.016, 0.024, 0.028, 0.98))
	for k in range(4):
		var ry := h * (0.61 + k * 0.04)
		var wob := sin(anim_time * 1.2 + k) * 5.0 if not reduce_motion else 0.0
		draw_line(Vector2(w * 0.14 + wob, ry), Vector2(w * 0.86 + wob, ry), Color(0.86, 0.24, 0.20, 0.24 - k * 0.04), 1.6, true)
	# Central hanging lamp and cone.
	var lamp := Vector2(w * 0.50, h * 0.20)
	draw_line(Vector2(lamp.x, 0.0), Vector2(lamp.x, lamp.y - 6.0), Color(0.32, 0.26, 0.20, 0.9), 1.8)
	var lp := 0.8 + 0.2 * sin(anim_time * 2.4 if not reduce_motion else 0.0)
	draw_colored_polygon(PackedVector2Array([
		lamp + Vector2(-8.0, 4.0), lamp + Vector2(8.0, 4.0),
		Vector2(w * 0.74, h * 0.58), Vector2(w * 0.26, h * 0.58),
	]), Color(1.0, 0.70, 0.42, 0.055 * lp))
	draw_circle(lamp, 44.0, Color(1.0, 0.62, 0.36, 0.08 * lp))
	draw_rect(Rect2(lamp.x - 5.0, lamp.y - 5.0, 10.0, 14.0), Color(1.0, 0.82, 0.50, 0.95 * lp))
	draw_rect(Rect2(lamp.x - 7.0, lamp.y - 7.0, 14.0, 3.0), Color(0.14, 0.12, 0.11, 1.0))
	# Seven tide rings on the wall behind.
	for k in range(7):
		draw_arc(Vector2(w * 0.12, h * 0.40), 30.0 + k * 8.0, -0.55, 0.55, 10, Color(0.86, 0.24, 0.20, 0.10 + k * 0.025), 1.3, true)
	# The dry ledge and a dangling rope.
	draw_rect(Rect2(w * 0.06, h * 0.56, w * 0.22, h * 0.025), Color(0.08, 0.07, 0.07, 0.95))
	draw_line(Vector2(w * 0.86, h * 0.10), Vector2(w * 0.83, h * 0.56), Color(0.42, 0.34, 0.24, 0.72), 1.8, true)


func _stage_tide(w: float, h: float, accent: Color) -> void:
	# Top gallery at Candlemas high water: huge red vat, press lever and sluice wheel.
	# Great vat behind the figures.
	var vc := Vector2(w * 0.50, h * 0.38)
	draw_circle(vc, w * 0.25, Color(0.085, 0.052, 0.056, 0.96))
	draw_circle(vc, w * 0.215, Color(0.80, 0.18, 0.16, 0.68))
	draw_circle(vc, w * 0.165, Color(1.0, 0.36, 0.24, 0.40))
	for k in range(3):
		var rr := w * (0.06 + k * 0.046)
		var a0 := anim_time * (0.4 + k * 0.15) if not reduce_motion else k * 0.7
		draw_arc(vc, rr, a0, a0 + 4.3, 22, Color(1.0, 0.72, 0.48, 0.24), 2.0 + k * 0.4, true)
	draw_arc(vc, w * 0.235, 0.0, TAU, 40, Color(0.72, 0.54, 0.28, 0.85), 3.0, true)
	draw_arc(vc, w * 0.255, 0.0, TAU, 40, Color(0.30, 0.20, 0.14, 0.85), 1.6, true)
	# Radial ribs of the press wheel.
	for k in range(8):
		var a := float(k) / 8.0 * TAU
		draw_line(vc + Vector2(cos(a), sin(a)) * w * 0.08, vc + Vector2(cos(a), sin(a)) * w * 0.235, Color(0.18, 0.12, 0.11, 0.42), 2.2, true)
	# Gallery rail and rising water below.
	draw_line(Vector2(0, h * 0.63), Vector2(w, h * 0.63), Color(0.70, 0.52, 0.28, 0.68), 2.0, true)
	for k in range(7):
		draw_line(Vector2(w * (0.04 + k * 0.155), h * 0.63), Vector2(w * (0.04 + k * 0.155), h * 0.78), Color(0.52, 0.38, 0.22, 0.62), 1.6)
	draw_rect(Rect2(0, h * 0.72, w, h * 0.10), Color(0.70, 0.14, 0.13, 0.40))
	for k in range(3):
		var wy := h * (0.735 + k * 0.022)
		draw_line(Vector2(0, wy), Vector2(w, wy), Color(1.0, 0.42, 0.26, 0.28 - k * 0.05), 1.8, true)
	# Red shaft from high window.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.06, 0), Vector2(w * 0.26, 0), Vector2(w * 0.58, h * 0.70), Vector2(w * 0.20, h * 0.70),
	]), Color(1.0, 0.28, 0.20, 0.055))


func _spot(c: Vector2, s: float, col: Color) -> void:
	for k in [44.0, 34.0, 24.0]:
		draw_circle(c + Vector2(0, s * 4.0), k * s, Color(col.r, col.g, col.b, 0.20 * col.a + 0.04))


func _draw_portrait(c: Vector2, s: float, cid: String, active: bool, accent: Color) -> void:
	if not Data.CHARACTERS.has(cid):
		return
	var p: Dictionary = Data.CHARACTERS[cid]
	var dim := 1.0
	if not active and active_speaker != "":
		dim = 0.72
	var coat: Color = (p["coat"] as Color).lightened(0.04 * (1.0 if active else 0.0)) * dim
	var skin: Color = (p["skin"] as Color) * dim
	var hair: Color = (p["hair"] as Color) * dim
	var hat: Color = (p["hat"] as Color) * dim
	var rim: Color = accent if active else accent.darkened(0.35)

	# Coat shoulders.
	var sh := PackedVector2Array([
		c + Vector2(-31, 38) * s, c + Vector2(-28, 21) * s, c + Vector2(-15, 13) * s,
		c + Vector2(0, 11) * s, c + Vector2(15, 13) * s, c + Vector2(28, 21) * s,
		c + Vector2(31, 38) * s,
	])
	draw_colored_polygon(sh, coat)
	# Collars vary by character.
	if cid == "lucian":
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(-13, 13) * s, c + Vector2(-4, 25) * s, c + Vector2(0, 15) * s,
			c + Vector2(4, 25) * s, c + Vector2(13, 13) * s, c + Vector2(6, 11) * s, c + Vector2(-6, 11) * s,
		]), hat.lightened(0.30))
		draw_line(c + Vector2(0, 16) * s, c + Vector2(0, 36) * s, Color(0.72, 0.64, 0.46, 0.75), 1.2 * s)
		draw_circle(c + Vector2(2, 27) * s, 1.8 * s, Color(0.92, 0.80, 0.48, 0.9))
	elif cid == "corinne":
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(-18, 15) * s, c + Vector2(-10, 30) * s, c + Vector2(0, 18) * s,
			c + Vector2(10, 30) * s, c + Vector2(18, 15) * s, c + Vector2(0, 13) * s,
		]), coat.lightened(0.26))
		draw_line(c + Vector2(-18, 24) * s, c + Vector2(18, 24) * s, Color(0.74, 0.62, 0.44, 0.55), 1.2 * s)
		draw_circle(c + Vector2(0, 16) * s, 2.6 * s, Color(0.86, 0.78, 0.64, 0.95))
	elif cid == "ambrose":
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(-16, 13) * s, c + Vector2(-5, 27) * s, c + Vector2(0, 15) * s,
			c + Vector2(5, 27) * s, c + Vector2(16, 13) * s, c + Vector2(0, 12) * s,
		]), coat.lightened(0.20))
		# Apron bib with old dye stains.
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(-12, 24) * s, c + Vector2(12, 24) * s, c + Vector2(14, 38) * s, c + Vector2(-14, 38) * s,
		]), Color(0.56, 0.48, 0.36, 0.56))
		draw_circle(c + Vector2(-7, 32) * s, 2.0 * s, Color(0.80, 0.22, 0.18, 0.55))
		draw_circle(c + Vector2(5, 34) * s, 1.6 * s, Color(0.80, 0.22, 0.18, 0.38))
	else:
		# Vesper: paint-marked work scarf.
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(-17, 14) * s, c + Vector2(-7, 25) * s, c + Vector2(0, 16) * s,
			c + Vector2(7, 25) * s, c + Vector2(17, 14) * s, c + Vector2(0, 12) * s,
		]), Color(0.86, 0.78, 0.66, 0.88))
		draw_circle(c + Vector2(7, 21) * s, 1.8 * s, Color(0.80, 0.20, 0.18, 0.78))
		draw_circle(c + Vector2(-8, 19) * s, 1.4 * s, Color(0.20, 0.58, 0.52, 0.72))
	# Neck.
	draw_rect(Rect2(c.x - 5.5 * s, c.y + 5.0 * s, 11.0 * s, 11.0 * s), skin.darkened(0.10))
	# Face oval.
	var face := PackedVector2Array()
	for i in range(20):
		var a := float(i) / 20.0 * TAU
		face.append(c + Vector2(cos(a) * 15.5 * s, (sin(a) * 18.5 - 3.0) * s))
	draw_colored_polygon(face, skin)
	# Ears.
	draw_circle(c + Vector2(-15.5, -1.0) * s, 3.4 * s, skin.darkened(0.08))
	draw_circle(c + Vector2(15.5, -1.0) * s, 3.4 * s, skin.darkened(0.08))

	match cid:
		"vesper":
			# Auburn hair swept back in a low knot, a red pigment streak at the brow.
			draw_circle(c + Vector2(0, -15.5) * s, 14.8 * s, hair)
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(-15, -8) * s, c + Vector2(-17, -18) * s, c + Vector2(-7, -24) * s,
				c + Vector2(7, -25) * s, c + Vector2(17, -17) * s, c + Vector2(15, -6) * s,
				c + Vector2(10, -14) * s, c + Vector2(0, -17) * s, c + Vector2(-10, -14) * s,
			]), hair)
			draw_circle(c + Vector2(15, -19) * s, 6.0 * s, hair.darkened(0.08))
			draw_line(c + Vector2(-13, -17) * s, c + Vector2(-7, -22) * s, Color(1.0, 0.64, 0.40, 0.42), 1.4 * s, true)
			# Red pigment brush-mark on the cheek.
			draw_line(c + Vector2(-11, 2) * s, c + Vector2(-8, 6) * s, Color(0.86, 0.22, 0.18, 0.72), 2.0 * s, true)
		"ambrose":
			# White hair at the temples, full white beard, brass spectacles.
			draw_circle(c + Vector2(0, -15.0) * s, 15.0 * s, hair)
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(-16, -8) * s, c + Vector2(-17, -20) * s, c + Vector2(-8, -26) * s,
				c + Vector2(8, -26) * s, c + Vector2(17, -20) * s, c + Vector2(16, -8) * s,
				c + Vector2(11, -14) * s, c + Vector2(0, -16) * s, c + Vector2(-11, -13) * s,
			]), hair)
			# Beard.
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(-14, 4) * s, c + Vector2(-11, 17) * s, c + Vector2(-3, 25) * s,
				c + Vector2(3, 25) * s, c + Vector2(11, 17) * s, c + Vector2(14, 4) * s,
				c + Vector2(8, 9) * s, c + Vector2(0, 11) * s, c + Vector2(-8, 9) * s,
			]), hair.lightened(0.08))
			# Spectacles.
			draw_arc(c + Vector2(-6.5, -4.0) * s, 4.4 * s, 0, TAU, 16, Color(0.86, 0.68, 0.36, 0.95), 1.5 * s, true)
			draw_arc(c + Vector2(6.5, -4.0) * s, 4.4 * s, 0, TAU, 16, Color(0.86, 0.68, 0.36, 0.95), 1.5 * s, true)
			draw_line(c + Vector2(-2.2, -4.0) * s, c + Vector2(2.2, -4.0) * s, Color(0.86, 0.68, 0.36, 0.95), 1.2 * s)
		"corinne":
			# Dark hair under a forewoman's kerchief, closed jaw, small silver pin.
			draw_circle(c + Vector2(0, -14.5) * s, 15.2 * s, hair)
			draw_circle(c + Vector2(0, -23) * s, 8.0 * s, hair.darkened(0.08))
			# Kerchief.
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(-19, -12) * s, c + Vector2(-17, -24) * s, c + Vector2(0, -29) * s,
				c + Vector2(17, -24) * s, c + Vector2(19, -12) * s, c + Vector2(8, -17) * s,
				c + Vector2(0, -16) * s, c + Vector2(-8, -17) * s,
			]), hat)
			draw_line(c + Vector2(-18, -13) * s, c + Vector2(18, -13) * s, Color(0.84, 0.74, 0.56, 0.50), 1.4 * s, true)
			draw_line(c + Vector2(-10, -24) * s, c + Vector2(-3, -19) * s, hat.lightened(0.24), 1.2 * s, true)
			draw_line(c + Vector2(10, -24) * s, c + Vector2(3, -19) * s, hat.lightened(0.24), 1.2 * s, true)
			# A fine scar line on the brow.
			draw_line(c + Vector2(9, -9) * s, c + Vector2(12, -11) * s, Color(0.50, 0.28, 0.22, 0.55), 1.1 * s, true)
		"lucian":
			# Slick black hair, neat moustache, Trust collar and watch chain.
			draw_circle(c + Vector2(0, -15.5) * s, 14.8 * s, hair)
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(-16, -8) * s, c + Vector2(-17, -19) * s, c + Vector2(-8, -25) * s,
				c + Vector2(8, -26) * s, c + Vector2(18, -18) * s, c + Vector2(16, -6) * s,
				c + Vector2(11, -15) * s, c + Vector2(0, -18) * s, c + Vector2(-11, -14) * s,
			]), hair)
			# Side part glint.
			draw_line(c + Vector2(-12, -20) * s, c + Vector2(-2, -24) * s, Color(0.56, 0.54, 0.60, 0.45), 1.4 * s, true)
	# Eyes and brows.
	for side in [-1.0, 1.0]:
		var ex: float = c.x + side * 6.4 * s
		var ey: float = c.y - 3.6 * s
		draw_circle(Vector2(ex, ey), 3.0 * s, Color(0.97, 0.94, 0.88, 0.92))
		var iris := Color(0.38, 0.20, 0.14, 0.98) if cid == "vesper" else Color(0.16, 0.12, 0.10, 0.98)
		draw_circle(Vector2(ex, ey + 0.3 * s), 1.7 * s, iris)
		draw_circle(Vector2(ex - 0.6 * s, ey - 0.4 * s), 0.6 * s, Color(1, 1, 1, 0.95))
		var brow_y := -8.2
		var brow_tilt := -0.6
		if cid == "lucian":
			brow_y = -8.6
			brow_tilt = -0.2
		elif cid == "corinne":
			brow_y = -8.0
			brow_tilt = -1.2
		elif cid == "ambrose":
			brow_tilt = -0.4
		draw_line(Vector2(c.x + side * 10.0 * s, c.y + (brow_y + side * brow_tilt) * s),
			Vector2(c.x + side * 3.0 * s, c.y + (brow_y - 0.4) * s), hair.darkened(0.30), 1.4 * s, true)
	# Nose and mouth.
	draw_line(c + Vector2(0, -2.5) * s, c + Vector2(-1.6, 3.2) * s, skin.darkened(0.24), 1.2 * s, true)
	draw_line(c + Vector2(-1.6, 3.2) * s, c + Vector2(1.2, 3.4) * s, skin.darkened(0.20), 1.0 * s, true)
	if cid == "lucian":
		# Thin trimmed moustache.
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(-7, 6.0) * s, c + Vector2(0, 5.0) * s, c + Vector2(7, 6.0) * s,
			c + Vector2(4, 8.2) * s, c + Vector2(0, 7.4) * s, c + Vector2(-4, 8.2) * s,
		]), hair.darkened(0.12))
		draw_line(c + Vector2(-4.0, 9.4) * s, c + Vector2(4.0, 9.2) * s, skin.darkened(0.34), 1.2 * s, true)
	elif cid == "ambrose":
		# Mouth partly hidden under beard; a calm line.
		draw_line(c + Vector2(-4.0, 9.0) * s, c + Vector2(4.0, 8.8) * s, Color(0.50, 0.30, 0.26, 0.75), 1.3 * s, true)
	elif cid == "corinne":
		draw_line(c + Vector2(-5.2, 8.2) * s, c + Vector2(5.2, 8.0) * s, Color(0.52, 0.24, 0.22, 0.90), 1.6 * s, true)
	else:
		draw_line(c + Vector2(-5.0, 8.0) * s, c + Vector2(4.6, 7.8) * s, Color(0.56, 0.24, 0.22, 0.90), 1.5 * s, true)

	# Rim light on the active speaker.
	if active:
		draw_arc(c + Vector2(0, -3) * s, 22.0 * s, PI * 1.08, PI * 1.48, 12, Color(rim.r, rim.g, rim.b, 0.72), 2.0 * s, true)
		draw_line(c + Vector2(-18, 41) * s, c + Vector2(18, 41) * s, Color(rim.r, rim.g, rim.b, 0.65), 1.6, true)
	elif active_speaker != "":
		draw_rect(Rect2(c.x - 34 * s, c.y - 34 * s, 68 * s, 78 * s), Color(0.014, 0.008, 0.012, 0.22))
	if high_contrast:
		draw_arc(c, 26.0 * s, 0.0, TAU, 24, Color(1.0, 0.90, 0.72, 0.88), 1.4, true)