extends Control
## Interactive pigment shelf beneath the vat: five glass pigment vials.
## Tapping a vial floods the tide with that colour. Pure procedural _draw().

signal color_picked(color_idx: int)

const Data = preload("res://scripts/data.gd")
const FloodState = preload("res://scripts/flood_state.gd")
const FONT_BOLD = preload("res://assets/fonts/DejaVuSerif-Bold.ttf")

var state: RefCounted = null
var accent := Color(0.96, 0.78, 0.44)
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var hint_color := -1
var hover_idx := -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func clear_hint() -> void:
	hint_color = -1
	queue_redraw()


func slot_rect(idx: int) -> Rect2:
	var w := size.x
	var h := size.y
	var sw := w / float(FloodState.COLORS)
	return Rect2(float(idx) * sw, 0.0, sw, h)


func idx_from_pos(pos: Vector2) -> int:
	if size.x < 10.0:
		return -1
	var idx := int(floor(pos.x / (size.x / float(FloodState.COLORS))))
	if idx < 0 or idx >= FloodState.COLORS:
		return -1
	return idx


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var hi := idx_from_pos((event as InputEventMouseMotion).position)
		if hi != hover_idx:
			hover_idx = hi
			queue_redraw()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var idx := idx_from_pos(mb.position)
			if idx >= 0:
				accept_event()
				color_picked.emit(idx)
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			var idx2 := idx_from_pos(st.position)
			if idx2 >= 0:
				accept_event()
				color_picked.emit(idx2)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		if hover_idx != -1:
			hover_idx = -1
			queue_redraw()


func _draw() -> void:
	if state == null or size.x < 20.0:
		return
	var w := size.x
	var h := size.y
	var sw := w / float(FloodState.COLORS)
	# Shelf plate.
	draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(0.040, 0.032, 0.038, 0.96))
	draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(accent.r, accent.g, accent.b, 0.48), false, 1.0)
	draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color(0.56, 0.42, 0.24, 0.28), false, 0.8)
	var pulse := 0.5 + 0.5 * sin(anim_time * 3.6 if not reduce_motion else 0.0)
	for i in range(FloodState.COLORS):
		var col: Color = FloodState.palette_color(i)
		var present: bool = state.board.has(i)
		var is_current: bool = i == state.current_color
		var is_hint: bool = i == hint_color
		var is_hover: bool = i == hover_idx
		var cx := float(i) * sw + sw * 0.5
		var cy := h * 0.40
		var bulb_r := minf(sw * 0.235, h * 0.225)
		var a := 1.0 if present else 0.30
		if not present:
			col = col.darkened(0.45)
		# Slot hover wash.
		if is_hover and present:
			draw_rect(Rect2(float(i) * sw + 2.0, 4.0, sw - 4.0, h - 8.0), Color(col.r, col.g, col.b, 0.10))
		# Highlight rings.
		if is_current:
			draw_arc(Vector2(cx, cy), bulb_r + 5.0, 0.0, TAU, 28, Color(0.86, 0.84, 0.76, 0.50), 1.2, true)
		elif is_hint:
			var ha := 0.55 + 0.42 * pulse
			draw_arc(Vector2(cx, cy), bulb_r + 7.0 + 1.2 * pulse, 0.0, TAU, 28, Color(1.0, 0.88, 0.52, ha), 2.2, true)
			draw_circle(Vector2(cx, cy), bulb_r + 4.5, Color(col.r, col.g, col.b, 0.13))
		elif high_contrast:
			draw_arc(Vector2(cx, cy), bulb_r + 5.0, 0.0, TAU, 24, Color(0.92, 0.86, 0.72, 0.55 if present else 0.16), 1.2, true)
		# Glass vial: neck, shoulders, bulb.
		var glass := Color(0.86, 0.84, 0.78, 0.20 * a + 0.05)
		draw_rect(Rect2(cx - bulb_r * 0.42, cy - bulb_r - 7.0, bulb_r * 0.84, 10.0), glass)
		draw_rect(Rect2(cx - bulb_r * 0.54, cy - bulb_r - 2.5, bulb_r * 1.08, 4.0), Color(0.78, 0.62, 0.38, 0.80 * a))
		draw_circle(Vector2(cx, cy), bulb_r, glass)
		# Pigment fill.
		draw_circle(Vector2(cx, cy + 0.5), bulb_r * 0.80, Color(col.r, col.g, col.b, a))
		draw_arc(Vector2(cx, cy), bulb_r, -0.4, 3.6, 20, Color(1.0, 0.96, 0.86, 0.45 * a), 1.1, true)
		# Meniscus + glint.
		draw_line(Vector2(cx - bulb_r * 0.54, cy - bulb_r * 0.25), Vector2(cx + bulb_r * 0.54, cy - bulb_r * 0.25), Color(1.0, 0.96, 0.86, 0.30 * a), 1.2, true)
		draw_circle(Vector2(cx - bulb_r * 0.30, cy - bulb_r * 0.34), maxf(1.0, bulb_r * 0.16), Color(1.0, 1.0, 0.94, 0.62 * a))
		# Pigment name.
		var name_txt: String = FloodState.COLOR_NAMES[i]
		var fs := 6
		var tw := FONT_BOLD.get_string_size(name_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var tcol := Color(0.95, 0.90, 0.78, 0.95 if (present and (is_current or is_hint or is_hover)) else 0.66)
		if not present:
			tcol = Color(0.55, 0.52, 0.48, 0.55)
		draw_string(FONT_BOLD, Vector2(cx - tw * 0.5, h - 7.0), name_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tcol)
		# Small current marker.
		if is_current and present:
			draw_circle(Vector2(cx, h - 16.5), 1.6, Color(1.0, 0.92, 0.68, 0.92))
		# Hairline separators.
		if i > 0:
			draw_line(Vector2(float(i) * sw, 10.0), Vector2(float(i) * sw, h - 10.0), Color(accent.r, accent.g, accent.b, 0.16), 0.8)
	if high_contrast:
		draw_rect(Rect2(0.5, 0.5, w - 1.0, h - 1.0), Color(1.0, 0.90, 0.64, 0.85), false, 1.6)