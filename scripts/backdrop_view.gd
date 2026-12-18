extends Control
## Full-screen Candlemas flood-night backdrop: a blood moon over Mowbray Spit,
## the Ossory Colour Works silhouetted with its great chimney and lit vats,
## and a vermilion tide crawling across the wet yard.

const Data = preload("res://scripts/data.gd")

var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var tint := Color(0.085, 0.095, 0.115)
var glow := Color(0.86, 0.76, 0.56)
var accent := Color(0.90, 0.36, 0.32)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(24):
		var a := float(i) / 24.0 * TAU
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 2.0 or h < 2.0:
		return
	var horizon := h * 0.575

	# Deep ink sky washed with the chapter tint and a low red glow.
	for i in range(36):
		var t := float(i) / 35.0
		var low := Color(tint.r * 0.55 + 0.035, tint.g * 0.42 + 0.022, tint.b * 0.44 + 0.032)
		var high := Color(0.010, 0.010, 0.018)
		var c := high.lerp(low, pow(t, 1.35))
		draw_rect(Rect2(0.0, h * t, w, h / 36.0 + 1.5), c)

	# Stars behind cloud.
	for i in range(62):
		var sx := fmod(float(i * 197 + 41), w + 18.0) - 9.0
		var sy := fmod(float(i * 73 + 17), h * 0.46)
		var depth := (i % 6) / 5.0
		var tw := 0.42 + 0.38 * sin(anim_time * (0.45 + depth) + i * 1.7) if not reduce_motion else 0.55
		draw_circle(Vector2(sx, sy), 0.6 + depth * 1.1, Color(0.88, 0.86, 0.94, (0.18 + 0.45 * depth) * tw))

	# The Candlemas blood moon: huge, low, banded by cloud and haloed in red.
	var moon_pos := Vector2(w * 0.31, h * 0.245)
	var pulse := 0.90 + 0.10 * sin(anim_time * 1.25 if not reduce_motion else 0.0)
	for r in [118.0, 88.0, 62.0, 42.0]:
		draw_circle(moon_pos, r * pulse, Color(0.92, 0.20, 0.14, 0.028))
	draw_circle(moon_pos, 36.0 * pulse, Color(0.84, 0.16, 0.13, 0.24))
	draw_circle(moon_pos, 29.0 * pulse, Color(0.93, 0.30, 0.22, 0.95))
	draw_circle(moon_pos + Vector2(-3.0, -2.0), 25.0 * pulse, Color(1.0, 0.46, 0.30, 0.92))
	draw_circle(moon_pos + Vector2(9.0, 7.0), 26.0 * pulse, Color(0.72, 0.13, 0.13, 0.22))
	# Crater scuffs.
	draw_circle(moon_pos + Vector2(-9.0, -8.0), 5.0, Color(0.72, 0.18, 0.15, 0.28))
	draw_circle(moon_pos + Vector2(8.0, 3.0), 3.4, Color(0.68, 0.16, 0.14, 0.26))
	draw_circle(moon_pos + Vector2(-4.0, 10.0), 2.6, Color(0.72, 0.18, 0.15, 0.22))

	# Drifting cloud bars across the moon.
	for i in range(9):
		var cy := h * (0.10 + i * 0.048)
		var dir := 1.0 if i % 2 == 0 else -1.0
		var cx := fmod(float(i) * 143.0 + anim_time * dir * (2.0 + i * 0.32), w + 280.0) - 140.0 if not reduce_motion else w * (0.08 + 0.095 * i)
		var alpha := 0.15 + 0.03 * ((i * 3) % 4)
		_ellipse(Vector2(cx, cy), w * 0.30, h * 0.020, Color(0.055, 0.045, 0.065, alpha))
		_ellipse(Vector2(cx + w * 0.14, cy + h * 0.008), w * 0.20, h * 0.014, Color(0.09, 0.06, 0.08, alpha * 0.85))
		_ellipse(Vector2(cx - w * 0.17, cy - h * 0.005), w * 0.17, h * 0.012, Color(0.035, 0.03, 0.05, alpha * 0.9))
	# A thin black cloud cutting the moon's lower rim.
	_ellipse(Vector2(moon_pos.x + w * 0.03, moon_pos.y + 22.0), w * 0.24, 4.4, Color(0.045, 0.04, 0.058, 0.62))
	_ellipse(Vector2(moon_pos.x - w * 0.08, moon_pos.y - 15.0), w * 0.17, 2.8, Color(0.05, 0.04, 0.06, 0.42))

	# Far shore.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0.0, horizon - h * 0.010), Vector2(w * 0.12, horizon - h * 0.028),
		Vector2(w * 0.26, horizon - h * 0.016), Vector2(w * 0.40, horizon - h * 0.034),
		Vector2(w * 0.58, horizon - h * 0.018), Vector2(w * 0.76, horizon - h * 0.036),
		Vector2(w, horizon - h * 0.022), Vector2(w, horizon + h * 0.04), Vector2(0.0, horizon + h * 0.04),
	]), Color(0.026, 0.022, 0.032, 0.96))

	# Estuary water with the moon's broken red road.
	draw_rect(Rect2(0.0, horizon, w, h - horizon), Color(0.030, 0.020, 0.028, 1.0))
	for i in range(9):
		var ty := horizon + (h - horizon) * float(i) / 9.0
		var tc := Color(0.032 + i * 0.006, 0.020 + i * 0.004, 0.028 + i * 0.006, 0.98)
		draw_rect(Rect2(0.0, ty, w, (h - horizon) / 9.0 + 1.0), tc)
	for i in range(16):
		var ry := horizon + 5.0 + i * (h * 0.018)
		var shimmer := 0.5 + 0.5 * sin(anim_time * 1.8 + i * 1.15) if not reduce_motion else 0.5
		var rw := w * (0.030 + 0.008 * i) * (0.72 + 0.40 * shimmer)
		var rx := moon_pos.x + sin(anim_time * 1.15 + i * 0.8) * 9.0 if not reduce_motion else moon_pos.x
		draw_line(Vector2(rx - rw, ry), Vector2(rx + rw, ry), Color(0.95, 0.28, 0.20, (0.30 - i * 0.013) * (0.65 + 0.35 * shimmer)), 2.2, true)
		draw_line(Vector2(rx - rw * 0.55 + 7.0, ry + 1.5), Vector2(rx + rw * 0.55 + 7.0, ry + 1.5), Color(1.0, 0.56, 0.36, (0.18 - i * 0.008) * shimmer), 1.2, true)
	for i in range(8):
		var wy := horizon + h * (0.020 + i * 0.050)
		var phase := anim_time * (0.75 + i * 0.10) if not reduce_motion else 0.0
		var pts2 := PackedVector2Array()
		for k in range(13):
			var px := w * float(k) / 12.0
			var py := wy + sin(float(k) * 1.15 + phase + i * 0.85) * (1.4 + i * 0.42)
			pts2.append(Vector2(px, py))
		draw_polyline(pts2, Color(0.55, 0.26, 0.26, 0.15 + 0.012 * i), 1.2, true)

	# Ossory Colour Works on the right bank.
	_draw_works(w, h, horizon)

	# Sluice arch and tidal steps at left lower water.
	_draw_sluice(w, h, horizon, moon_pos)

	# Wet yard foreground with red puddles.
	draw_rect(Rect2(0.0, h * 0.86, w, h * 0.14), Color(0.028, 0.020, 0.025, 0.97))
	for i in range(5):
		var pxw := w * (0.10 + 0.18 * i)
		var pyw := h * (0.90 + 0.015 * (i % 2))
		_ellipse(Vector2(pxw, pyw), w * 0.10, 2.6, Color(0.80, 0.20, 0.16, 0.16))
		_ellipse(Vector2(pxw - 3.0, pyw - 0.8), w * 0.055, 1.2, Color(1.0, 0.50, 0.32, 0.16))

	# Slanted rain, two depths.
	var rain_n := 70
	for i in range(rain_n):
		var speed := 120.0 + (i % 5) * 32.0
		var rx2 := fmod(float(i * 89 + 23) + anim_time * 26.0, w + 40.0) - 20.0
		var ry2 := fmod(float(i * 61 + 11) + anim_time * speed, h + 30.0) - 15.0
		var ln := 7.0 + (i % 4) * 3.0
		var alpha2 := 0.10 + 0.08 * ((i * 7) % 5) / 4.0
		draw_line(Vector2(rx2, ry2), Vector2(rx2 - ln * 0.34, ry2 + ln), Color(0.78, 0.76, 0.82, alpha2), 1.0, true)

	# Distant sheet lightning every ~11 s.
	var flash := 0.0
	if not reduce_motion:
		var lf := fmod(anim_time, 11.0)
		if lf > 4.0 and lf < 4.13:
			flash = 0.13 * (1.0 - absf(lf - 4.065) / 0.065)
	if flash > 0.001:
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.90, 0.72, 0.78, flash))

	# Bottom vignette.
	for i in range(4):
		draw_rect(Rect2(0.0, h - 8.0 - i * 7.0, w, 8.0 + i * 7.0), Color(0.006, 0.004, 0.008, 0.10 - i * 0.02))
	if high_contrast:
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.80, 0.74, 0.72, 0.18), false, 2.0)


func _draw_works(w: float, h: float, horizon: float) -> void:
	var base_y := horizon + h * 0.012
	var left_x := w * 0.50
	# Quay wall.
	draw_rect(Rect2(left_x - w * 0.03, base_y - 4.0, w * 0.56, h * 0.035), Color(0.050, 0.042, 0.050, 1.0))
	# Main shed body.
	var shed := Rect2(left_x + w * 0.05, h * 0.435, w * 0.36, base_y - h * 0.435)
	draw_rect(shed, Color(0.068, 0.056, 0.062, 1.0))
	draw_rect(Rect2(shed.position.x, shed.position.y, shed.size.x * 0.20, shed.size.y), Color(0.105, 0.086, 0.090, 0.72))
	# Sawtooth roof.
	var teeth := 4
	for k in range(teeth):
		var tx := shed.position.x + shed.size.x * float(k) / float(teeth)
		var tw := shed.size.x / float(teeth)
		draw_colored_polygon(PackedVector2Array([
			Vector2(tx, shed.position.y + 2.0), Vector2(tx + tw * 0.72, shed.position.y - h * 0.038),
			Vector2(tx + tw, shed.position.y - h * 0.038), Vector2(tx + tw, shed.position.y + 2.0),
		]), Color(0.095, 0.075, 0.080, 1.0))
		# North-light glazing catching the red moon.
		draw_line(Vector2(tx + tw * 0.72, shed.position.y - h * 0.036), Vector2(tx + tw * 0.72, shed.position.y - 1.0), Color(0.86, 0.28, 0.22, 0.38), 1.4, true)
		draw_line(Vector2(tx + tw * 0.86, shed.position.y - h * 0.036), Vector2(tx + tw * 0.86, shed.position.y - 1.0), Color(0.86, 0.28, 0.22, 0.24), 1.0, true)
	# Tall chimney with a red-lit crown and drifting smoke.
	var chx := shed.position.x + shed.size.x * 0.56
	var ch_top := h * 0.155
	var ch_bot := shed.position.y - h * 0.025
	draw_colored_polygon(PackedVector2Array([
		Vector2(chx - w * 0.017, ch_bot), Vector2(chx - w * 0.011, ch_top),
		Vector2(chx + w * 0.011, ch_top), Vector2(chx + w * 0.017, ch_bot),
	]), Color(0.092, 0.068, 0.072, 1.0))
	draw_colored_polygon(PackedVector2Array([
		Vector2(chx, ch_bot), Vector2(chx, ch_top), Vector2(chx + w * 0.011, ch_top), Vector2(chx + w * 0.017, ch_bot),
	]), Color(0.045, 0.034, 0.040, 0.72))
	draw_rect(Rect2(chx - w * 0.014, ch_top - 1.0, w * 0.028, 4.0), Color(0.15, 0.11, 0.11, 1.0))
	draw_rect(Rect2(chx - w * 0.012, ch_top + 2.0, w * 0.024, 2.0), Color(0.95, 0.26, 0.20, 0.78))
	# Iron bands on the stack.
	for k in range(4):
		var by := ch_top + (ch_bot - ch_top) * (0.18 + k * 0.20)
		var half := w * (0.012 + 0.0015 * k)
		draw_line(Vector2(chx - half, by), Vector2(chx + half, by), Color(0.24, 0.16, 0.15, 0.8), 1.4, true)
	# Smoke plume, five billowing puffs drifting left to right.
	for i in range(7):
		var t := fmod(float(i) / 7.0 + (anim_time * 0.045 if not reduce_motion else 0.0), 1.0)
		var px := chx + t * w * 0.34 + sin(t * 6.0 + i) * 5.0
		var py := ch_top - 4.0 - t * h * 0.11
		var rr := (8.0 + t * 30.0) * (1.0 - t * 0.35)
		_ellipse(Vector2(px, py), rr * 1.25, rr * 0.72, Color(0.12, 0.09, 0.11, 0.28 * (1.0 - t * 0.55)))
		_ellipse(Vector2(px - rr * 0.28, py + rr * 0.12), rr * 0.72, rr * 0.48, Color(0.20, 0.13, 0.14, 0.15 * (1.0 - t * 0.5)))
	# Warm/red windows along the shed.
	for k in range(5):
		var wx := shed.position.x + shed.size.x * (0.08 + k * 0.185)
		var wy := shed.position.y + h * 0.052
		var lit := k in [0, 2, 4]
		var wcol := Color(0.98, 0.34, 0.24, 0.86 if lit else 0.10)
		if k == 1:
			wcol = Color(0.95, 0.72, 0.36, 0.75)
		draw_rect(Rect2(wx - 2.0, wy - 2.0, w * 0.038 + 4.0, h * 0.030 + 4.0), Color(0.95, 0.30, 0.22, 0.10 if lit else 0.03))
		draw_rect(Rect2(wx, wy, w * 0.038, h * 0.030), wcol)
		draw_rect(Rect2(wx, wy, w * 0.038, h * 0.030), Color(0.03, 0.025, 0.03, 0.85), false, 1.0)
		draw_line(Vector2(wx + w * 0.019, wy), Vector2(wx + w * 0.019, wy + h * 0.030), Color(0.03, 0.025, 0.03, 0.85), 1.1)
		draw_line(Vector2(wx, wy + h * 0.015), Vector2(wx + w * 0.038, wy + h * 0.015), Color(0.03, 0.025, 0.03, 0.85), 1.1)
	# A glowing round vat / dye drum at yard level.
	var vc := Vector2(shed.position.x + shed.size.x * 0.18, base_y - h * 0.048)
	draw_circle(vc, w * 0.055, Color(0.06, 0.045, 0.05, 1.0))
	draw_circle(vc, w * 0.043, Color(0.88, 0.24, 0.20, 0.76))
	draw_circle(vc, w * 0.030, Color(1.0, 0.48, 0.30, 0.62))
	draw_arc(vc, w * 0.052, 0.0, TAU, 26, Color(0.64, 0.48, 0.26, 0.8), 1.8, true)
	# Gantry crane above the quay.
	draw_line(Vector2(left_x + w * 0.02, base_y - 4.0), Vector2(left_x + w * 0.02, h * 0.365), Color(0.10, 0.08, 0.085, 1.0), 3.2, true)
	draw_line(Vector2(left_x + w * 0.02, h * 0.365), Vector2(left_x + w * 0.26, h * 0.365), Color(0.10, 0.08, 0.085, 1.0), 3.0, true)
	draw_line(Vector2(left_x + w * 0.06, h * 0.44), Vector2(left_x + w * 0.15, h * 0.365), Color(0.09, 0.07, 0.08, 0.88), 1.4, true)
	draw_line(Vector2(left_x + w * 0.24, h * 0.365), Vector2(left_x + w * 0.24, h * 0.47), Color(0.10, 0.08, 0.085, 0.9), 1.2, true)
	# The rope and hanging hook.
	draw_line(Vector2(left_x + w * 0.235, h * 0.37), Vector2(left_x + w * 0.235, h * 0.505), Color(0.72, 0.66, 0.58, 0.42), 1.0, true)
	draw_arc(Vector2(left_x + w * 0.235, h * 0.515), 4.0, 0.1, 3.2, 10, Color(0.72, 0.66, 0.58, 0.62), 1.4, true)
	# Low outbuilding at far right.
	var out_x := shed.position.x + shed.size.x + w * 0.01
	draw_rect(Rect2(out_x, h * 0.50, w * 0.17, base_y - h * 0.50 + 4.0), Color(0.052, 0.042, 0.048, 1.0))
	draw_colored_polygon(PackedVector2Array([
		Vector2(out_x - 2.0, h * 0.50), Vector2(out_x + w * 0.085, h * 0.468), Vector2(out_x + w * 0.17 + 2.0, h * 0.50),
	]), Color(0.095, 0.075, 0.08, 1.0))
	draw_rect(Rect2(out_x + w * 0.035, h * 0.525, w * 0.028, h * 0.026), Color(0.98, 0.62, 0.34, 0.72))
	draw_rect(Rect2(out_x + w * 0.035, h * 0.525, w * 0.028, h * 0.026), Color(0.04, 0.03, 0.035, 0.85), false, 1.0)
	# The red tide seeping along the foot of the wall.
	_ellipse(Vector2(shed.position.x + shed.size.x * 0.5, base_y + 3.0), w * 0.23, 4.0, Color(0.90, 0.22, 0.18, 0.28))
	_ellipse(Vector2(shed.position.x + shed.size.x * 0.42, base_y + 4.5), w * 0.13, 2.2, Color(1.0, 0.48, 0.30, 0.34))


func _draw_sluice(w: float, h: float, horizon: float, moon_pos: Vector2) -> void:
	var sx := w * 0.10
	var sy := horizon + h * 0.010
	var sw := w * 0.24
	var sh := h * 0.088
	# Stone arch.
	draw_rect(Rect2(sx, sy - sh, sw, sh + h * 0.02), Color(0.060, 0.048, 0.052, 0.98))
	var arch_c := Vector2(sx + sw * 0.5, sy - sh * 0.30)
	draw_circle(arch_c, sw * 0.27, Color(0.018, 0.014, 0.020, 1.0))
	draw_rect(Rect2(arch_c.x - sw * 0.27, arch_c.y, sw * 0.54, h * 0.028), Color(0.018, 0.014, 0.020, 1.0))
	# Sluice wheel and gate bars.
	draw_rect(Rect2(arch_c.x - sw * 0.13, arch_c.y, sw * 0.26, h * 0.022), Color(0.12, 0.09, 0.09, 1.0))
	for k in range(3):
		var bx := arch_c.x - sw * 0.11 + sw * 0.11 * k
		draw_line(Vector2(bx, arch_c.y - h * 0.004), Vector2(bx, arch_c.y + h * 0.028), Color(0.30, 0.24, 0.22, 0.75), 1.6, true)
	# Red water pouring from the arch into the estuary.
	for k in range(3):
		var flow := w * (0.12 + 0.035 * k)
		var fy := sy + h * 0.012 + k * 3.0
		draw_line(Vector2(arch_c.x - flow * 0.5, fy), Vector2(arch_c.x + flow * 0.5, fy), Color(0.94, 0.26, 0.20, 0.48 - k * 0.11), 2.4, true)
	# Warning lamp on the arch.
	var lamp := Vector2(sx + sw * 0.92, sy - sh * 0.80)
	var lp := 0.72 + 0.28 * sin(anim_time * 3.0 if not reduce_motion else 0.0)
	draw_circle(lamp, 12.0, Color(1.0, 0.34, 0.20, 0.10 * lp))
	draw_circle(lamp, 3.2, Color(1.0, 0.62, 0.36, 0.95 * lp))
	draw_rect(Rect2(sx - 2.0, sy - sh - 2.0, sw + 4.0, 4.0), Color(0.16, 0.12, 0.12, 0.9))
	# Moon path meets the arch mouth.
	draw_line(Vector2(moon_pos.x, horizon + 4.0), Vector2(arch_c.x, sy + 2.0), Color(0.92, 0.28, 0.20, 0.12), 2.0, true)