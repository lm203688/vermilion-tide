extends Control
## The 7x7 pigment vat. Displays the flooded tide, the five pigments, a living
## golden boundary around the flood and ripples when new cells are swallowed.
## Pure procedural _draw(); colour choice is handled by TrayView below it.

signal cell_clicked(flat: int)

const Data = preload("res://scripts/data.gd")
const FloodState = preload("res://scripts/flood_state.gd")

const GRID := 7

var state: RefCounted = null
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var accent := Color(0.96, 0.78, 0.44)
var tint := Color(0.10, 0.10, 0.12)
var hover_cell := -1
var hint_anchor := -1
var hint_color := -1
var deny_time := 0.0
var pop_anims: Array = []
var particles: Array = []
var _prev_flooded: Array = []
var _board_level := -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = false


func set_chapter(ci: int) -> void:
	var ch: Dictionary = Data.chapter(ci)
	accent = ch["accent"]
	tint = ch["tint"]
	queue_redraw()


func _process(delta: float) -> void:
	if not reduce_motion:
		anim_time += delta
	deny_time = maxf(0.0, deny_time - delta)
	for i in range(pop_anims.size() - 1, -1, -1):
		pop_anims[i]["age"] = float(pop_anims[i]["age"]) + delta
		if float(pop_anims[i]["age"]) > 0.52:
			pop_anims.remove_at(i)
	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		p["life"] = float(p["life"]) - delta
		if float(p["life"]) <= 0.0:
			particles.remove_at(i)
			continue
		var vel: Vector2 = p["vel"]
		vel.y += float(p.get("grav", 36.0)) * delta
		vel *= 0.985
		p["vel"] = vel
		p["pos"] = p["pos"] + vel * delta
		p["rot"] = float(p["rot"]) + float(p["spin"]) * delta
	if not reduce_motion or not particles.is_empty() or not pop_anims.is_empty():
		queue_redraw()


func _sync_level() -> void:
	if state == null:
		return
	var lv: int = state.current_level_number()
	if lv != _board_level:
		_board_level = lv
		_prev_flooded = state.flooded.duplicate()
		pop_anims.clear()
		particles.clear()
		hint_color = -1
		hint_anchor = -1


func play_deny() -> void:
	deny_time = 0.26
	queue_redraw()


func clear_hint() -> void:
	hint_color = -1
	hint_anchor = -1
	queue_redraw()


func play_hint(color_idx: int) -> void:
	hint_color = color_idx
	hint_anchor = 0
	queue_redraw()


func play_result(res: Dictionary) -> void:
	if state == null:
		return
	var newly: Array = []
	for i in state.flooded:
		if not _prev_flooded.has(int(i)):
			newly.append(int(i))
	_prev_flooded = state.flooded.duplicate()
	hint_color = -1
	hint_anchor = -1
	var col_idx := int(res.get("color", state.current_color))
	var pcol := FloodState.palette_color(col_idx)
	for k in range(mini(newly.size(), 16)):
		var flat := int(newly[k])
		pop_anims.append({"flat": flat, "age": 0.0, "color": pcol})
		if not reduce_motion:
			_spark(_cell_center(flat), 3, pcol, 58.0, 0.45)
	queue_redraw()


func _spark(pos: Vector2, count: int, color: Color, speed: float, life: float) -> void:
	if reduce_motion:
		return
	for _i in range(count):
		var a := randf() * TAU
		var v := speed * (0.3 + randf())
		particles.append({
			"pos": pos + Vector2(cos(a), sin(a)) * randf() * 4.0,
			"vel": Vector2(cos(a), sin(a)) * v + Vector2(0.0, -14.0),
			"life": life * (0.55 + randf() * 0.65),
			"max": life,
			"color": color.lerp(Color(1.0, 0.95, 0.82), 0.35 + randf() * 0.4),
			"size": 1.1 + randf() * 2.0,
			"rot": randf() * TAU,
			"spin": (randf() - 0.5) * 6.0,
			"grav": 30.0,
		})


func _border() -> float:
	return 6.0


func inner_rect() -> Rect2:
	var pad := 13.0
	return Rect2(pad, pad, maxf(10.0, size.x - pad * 2.0), maxf(10.0, size.y - pad * 2.0))


func cell_size() -> float:
	var ir := inner_rect()
	var gap := 4.0
	return (minf(ir.size.x, ir.size.y) - gap * float(GRID - 1)) / float(GRID)


func cell_rect(flat: int) -> Rect2:
	var ir := inner_rect()
	var cs := cell_size()
	var gap := 4.0
	var r := flat / GRID
	var c := flat % GRID
	return Rect2(ir.position.x + float(c) * (cs + gap), ir.position.y + float(r) * (cs + gap), cs, cs)


func _cell_center(flat: int) -> Vector2:
	return cell_rect(flat).get_center()


func _fill_round_rect(rect: Rect2, col: Color, radius: float) -> void:
	var rad := minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	if rad <= 0.4:
		draw_rect(rect, col)
		return
	draw_rect(Rect2(rect.position.x + rad, rect.position.y, rect.size.x - rad * 2.0, rect.size.y), col)
	draw_rect(Rect2(rect.position.x, rect.position.y + rad, rect.size.x, rect.size.y - rad * 2.0), col)
	draw_circle(Vector2(rect.position.x + rad, rect.position.y + rad), rad, col)
	draw_circle(Vector2(rect.end.x - rad, rect.position.y + rad), rad, col)
	draw_circle(Vector2(rect.position.x + rad, rect.end.y - rad), rad, col)
	draw_circle(Vector2(rect.end.x - rad, rect.end.y - rad), rad, col)


func _draw() -> void:
	if state == null or size.x < 20.0:
		return
	_sync_level()
	var w := size.x
	var h := size.y
	var shake := 0.0
	if deny_time > 0.0 and not reduce_motion:
		shake = sin(deny_time * 62.0) * 2.6 * (deny_time / 0.26)
	# Vat tray.
	_fill_round_rect(Rect2(1.0 + shake, 1.0, w - 2.0, h - 2.0), Color(0.040, 0.032, 0.038, 0.97), 10.0)
	_fill_round_rect(Rect2(4.0 + shake, 4.0, w - 8.0, h - 8.0), Color(0.062, 0.048, 0.052, 0.98), 8.0)
	draw_rect(Rect2(1.5 + shake, 1.5, w - 3.0, h - 3.0), Color(accent.r, accent.g, accent.b, 0.60), false, 1.4)
	draw_rect(Rect2(6.0 + shake, 6.0, w - 12.0, h - 12.0), Color(0.66, 0.50, 0.28, 0.35), false, 0.9)
	for corner in [Vector2(10.0, 10.0), Vector2(w - 10.0, 10.0), Vector2(10.0, h - 10.0), Vector2(w - 10.0, h - 10.0)]:
		draw_circle(corner + Vector2(shake, 0.0), 2.0, Color(0.76, 0.58, 0.32, 0.85))

	var flooded_flags: Array = []
	flooded_flags.resize(49)
	flooded_flags.fill(false)
	if state.board.size() == 49:
		for i in state.flooded:
			flooded_flags[int(i)] = true
	var pulse := 0.5 + 0.5 * sin(anim_time * 3.1 if not reduce_motion else 0.0)
	for flat in range(49):
		if flat >= state.board.size():
			break
		var col: Color = FloodState.palette_color(int(state.board[flat]))
		var cr := cell_rect(flat)
		cr.position.x += shake
		var is_flood := bool(flooded_flags[flat])
		# Pigment tile body.
		var body := col
		if is_flood:
			body = col.lightened(0.10)
		else:
			body = col.darkened(0.12)
		_fill_round_rect(cr, body, 5.0)
		# Top sheen.
		_fill_round_rect(Rect2(cr.position.x + 2.0, cr.position.y + 1.6, cr.size.x - 4.0, cr.size.y * 0.34), Color(1.0, 1.0, 1.0, 0.10 if not is_flood else 0.16), 3.0)
		# Pigment swirl hint.
		var ctr := cr.get_center()
		draw_arc(ctr + Vector2(0.0, 1.0), cr.size.x * 0.24, 0.4, 2.9, 10, Color(0.10, 0.07, 0.08, 0.17), 1.1, true)
		if is_flood:
			# Bright inner stud for the unified tide.
			draw_circle(ctr + Vector2(-cr.size.x * 0.22, -cr.size.y * 0.22), maxf(1.2, cr.size.x * 0.055), Color(1.0, 0.95, 0.82, 0.55))
		# Frame.
		if high_contrast:
			draw_rect(cr.grow(-0.8), Color(1.0, 0.97, 0.88, 0.45 if is_flood else 0.16), false, 1.4)
		elif is_flood:
			draw_rect(cr.grow(-0.8), Color(1.0, 0.92, 0.72, 0.30), false, 1.0)
		# Golden flood boundary along edges facing open cells.
		if is_flood:
			var lw := 2.2 + (0.6 * pulse if not reduce_motion else 0.2)
			var bcol := Color(1.0, 0.86, 0.54, 0.90)
			var r := flat / GRID
			var c := flat % GRID
			if r == 0 or not bool(flooded_flags[flat - GRID]):
				draw_line(cr.position + Vector2(1.5, 0.5), Vector2(cr.end.x - 1.5, cr.position.y + 0.5), bcol, lw, true)
			if r == GRID - 1 or not bool(flooded_flags[flat + GRID]):
				draw_line(Vector2(cr.position.x + 1.5, cr.end.y - 0.5), Vector2(cr.end.x - 1.5, cr.end.y - 0.5), bcol, lw, true)
			if c == 0 or not bool(flooded_flags[flat - 1]):
				draw_line(cr.position + Vector2(0.5, 1.5), Vector2(cr.position.x + 0.5, cr.end.y - 1.5), bcol, lw, true)
			if c == GRID - 1 or not bool(flooded_flags[flat + 1]):
				draw_line(Vector2(cr.end.x - 0.5, cr.position.y + 1.5), Vector2(cr.end.x - 0.5, cr.end.y - 1.5), bcol, lw, true)
		# Pop ring on newly swallowed cells.
		for pa in pop_anims:
			if int(pa["flat"]) == flat:
				var t := clampf(float(pa["age"]) / 0.52, 0.0, 1.0)
				var rad := cr.size.x * (0.45 + 0.45 * t)
				draw_arc(ctr, rad, 0.0, TAU, 20, Color(1.0, 0.94, 0.78, (1.0 - t) * 0.85), 2.0, true)

	# Hint halo around the tide.
	if hint_color >= 0 and hint_color < FloodState.COLORS:
		var hc: Color = FloodState.palette_color(hint_color)
		var hr := Rect2(8.0, 8.0, w - 16.0, h - 16.0)
		_fill_round_rect(hr, Color(hc.r, hc.g, hc.b, 0.07 + 0.05 * pulse), 8.0)
		draw_rect(hr, Color(1.0, 0.88, 0.58, 0.68 + 0.24 * pulse), false, 2.0)
		draw_rect(Rect2(11.0, 11.0, w - 22.0, h - 22.0), Color(hc.r, hc.g, hc.b, 0.75), false, 1.2)

	# Floating pigment sparks.
	for p in particles:
		var alpha := clampf(float(p["life"]) / maxf(0.01, float(p["max"])), 0.0, 1.0)
		var pc: Color = p["color"]
		var pos: Vector2 = p["pos"]
		var ps := float(p["size"]) * (0.6 + 0.4 * alpha)
		draw_circle(pos, ps, Color(pc.r, pc.g, pc.b, alpha))
		draw_circle(pos, maxf(0.5, ps * 0.45), Color(1.0, 0.97, 0.9, alpha * 0.7))