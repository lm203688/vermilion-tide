extends Control
## Title crest: a round dye vat with five pigments swirling into one vermilion
## tide, bound by a brass press-wheel rim.

const FloodState = preload("res://scripts/flood_state.gd")

var anim_time := 0.0
var reduce_motion := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(116, 116)


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var R := minf(size.x, size.y) * 0.40
	var pulse := 1.0 + (sin(anim_time * 1.6) * 0.035 if not reduce_motion else 0.0)
	# Halo and outer ticks.
	for rr in [R * 1.38, R * 1.20, R * 1.08]:
		draw_circle(c, rr * pulse, Color(0.96, 0.30, 0.24, 0.035))
	for k in range(24):
		var a := float(k) * TAU / 24.0 + (anim_time * 0.05 if not reduce_motion else 0.0)
		var d := Vector2(cos(a), sin(a))
		var r1 := R * 1.06
		var r2 := R * (1.14 if k % 3 == 0 else 1.10)
		draw_line(c + d * r1, c + d * r2, Color(0.96, 0.76, 0.46, 0.55 if k % 3 == 0 else 0.30), 1.3 if k % 3 == 0 else 0.9, true)
	# Outer iron/brass vat ring.
	draw_circle(c, R * 1.04, Color(0.075, 0.050, 0.048, 0.98))
	draw_circle(c, R * 0.97, Color(0.34, 0.25, 0.15, 1.0))
	draw_circle(c, R * 0.90, Color(0.78, 0.58, 0.28, 1.0))
	draw_circle(c, R * 0.84, Color(0.075, 0.045, 0.045, 1.0))
	draw_arc(c, R * 0.97, 0.0, TAU, 54, Color(1.0, 0.86, 0.56, 0.88), 1.7, true)
	draw_arc(c, R * 0.84, 0.0, TAU, 48, Color(0.06, 0.035, 0.035, 0.92), 2.0, true)
	for k in range(10):
		var a2 := float(k) * TAU / 10.0 + PI * 0.1
		var sp := c + Vector2(cos(a2), sin(a2)) * R * 0.935
		draw_circle(sp, R * 0.048, Color(0.16, 0.10, 0.06, 1.0))
		draw_circle(sp, R * 0.030, Color(1.0, 0.84, 0.52, 0.95))
	# Inner vat: five pigment wedges swirling beneath a unified red tide.
	draw_circle(c, R * 0.80, Color(0.055, 0.030, 0.036, 1.0))
	var rot := anim_time * 0.22 if not reduce_motion else 0.35
	for i in range(FloodState.COLORS):
		var col: Color = FloodState.palette_color(i)
		var a0 := rot + float(i) * TAU / float(FloodState.COLORS)
		var wedge := PackedVector2Array([c])
		for j in range(9):
			var aa := a0 + float(j) / 8.0 * (TAU / 5.0) * 0.94
			wedge.append(c + Vector2(cos(aa), sin(aa)) * R * 0.72)
		draw_colored_polygon(wedge, Color(col.r, col.g, col.b, 0.86))
	# Red tide wash over the wedges.
	draw_circle(c, R * 0.70, Color(0.86, 0.18, 0.15, 0.46))
	draw_circle(c + Vector2(-R * 0.10, -R * 0.12), R * 0.50, Color(1.0, 0.34, 0.22, 0.28))
	# Three golden tide rings.
	for k in range(3):
		var rr2 := R * (0.58 - k * 0.13)
		var a3 := anim_time * (0.7 - k * 0.16) if not reduce_motion else k * 0.8
		draw_arc(c, rr2, a3, a3 + 4.5, 28, Color(1.0, 0.86, 0.58, 0.65 - k * 0.12), 2.2 - k * 0.4, true)
		draw_arc(c, rr2, a3 + PI, a3 + PI + 2.4, 18, Color(1.0, 0.96, 0.84, 0.38 - k * 0.08), 1.6 - k * 0.3, true)
	# Vermilion drop at the hub.
	for rr3 in [R * 0.32, R * 0.23, R * 0.15]:
		draw_circle(c, rr3 * pulse, Color(0.96, 0.24, 0.18, 0.11))
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(0, -R * 0.24), c + Vector2(R * 0.16, R * 0.04),
		c + Vector2(R * 0.10, R * 0.17), c + Vector2(0, R * 0.22),
		c + Vector2(-R * 0.10, R * 0.17), c + Vector2(-R * 0.16, R * 0.04),
	]), Color(0.92, 0.20, 0.16, 1.0))
	draw_circle(c + Vector2(0, R * 0.05), R * 0.135 * pulse, Color(1.0, 0.34, 0.22, 1.0))
	draw_circle(c + Vector2(-R * 0.05, R * 0.01), R * 0.045, Color(1.0, 0.92, 0.80, 0.86))
	draw_arc(c + Vector2(0, R * 0.04), R * 0.17 * pulse, 0.0, TAU, 24, Color(1.0, 0.86, 0.56, 0.82), 1.5, true)
	# Falling pigment spark.
	if not reduce_motion:
		var oa := anim_time * 0.45
		var op := c + Vector2(cos(oa), sin(oa) * 0.55) * R * 1.23
		draw_circle(op, R * 0.10, Color(1.0, 0.34, 0.24, 0.16))
		draw_circle(op, R * 0.042, Color(1.0, 0.88, 0.66, 0.95))
	# Bottom pedestal line.
	draw_line(c + Vector2(-R * 0.54, R * 1.30), c + Vector2(R * 0.54, R * 1.30), Color(0.80, 0.60, 0.34, 0.55), 1.4)
	draw_circle(c + Vector2(0, R * 1.30), 2.2, Color(1.0, 0.84, 0.54, 0.90))