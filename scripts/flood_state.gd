extends RefCounted
## Pure, deterministic 7x7 pigment-flood rules for Hidden Ones: The Vermilion Tide.
## The top-left cell and its connected same-colour neighbours form the flooded
## tide. Choosing one of five pigments recolours that whole tide and swallows
## every orthogonal neighbour of the chosen colour, recursively. Unify all 49
## cells to restore the vat. Hints are exact BFS shortest paths from any state.

const Data = preload("res://scripts/data.gd")
const LevelData = preload("res://scripts/level_data.gd")

const SAVE_VERSION := 1
const GRID := 7
const CELLS := 49
const COLORS := 5
const PALETTE := [
	Color(0.87, 0.20, 0.23),  # 0 Vermilion
	Color(0.95, 0.66, 0.22),  # 1 Saffron
	Color(0.15, 0.62, 0.55),  # 2 Verdigris
	Color(0.25, 0.34, 0.70),  # 3 Indigo
	Color(0.88, 0.82, 0.66),  # 4 Bone
]
const COLOR_NAMES := ["VERMILION", "SAFFRON", "VERDIGRIS", "INDIGO", "BONE"]

var chapter_index := 0
var level_index := 0
var chapter_complete := false
var level_complete := false
var clean_align := false
var board: Array = []             # 49 ints, pigment index per cell
var initial_board: Array = []
var solution_colors: Array = []   # proof shortest colour sequence
var par := 0
var flooded: Array = []           # flat cell indices currently in the tide
var flooded_count := 0
var current_color := 0
var moves := 0
var turns := 0                    # alias of moves for HUD compatibility
var total_moves := 0
var total_turns := 0
var clean_count := 0
var score := 0
var total_score := 0
var combo := 0
var hints_used := 0
var choices: Array = []
var ending := ""
var stuck := false
var last_result := ""
var last_color := -1
var last_added := 0
var last_clean := false
var history: Array = []

var _level: Dictionary = {}


func _init() -> void:
	start_new_game()


static func _to_int(raw: Variant, fallback: int) -> int:
	if raw is int or raw is float:
		return int(raw)
	if raw is String:
		var s: String = raw
		if s.is_valid_int():
			return s.to_int()
	return fallback


static func palette_color(idx: int) -> Color:
	return PALETTE[clampi(idx, 0, COLORS - 1)]


static func color_name(idx: int) -> String:
	return COLOR_NAMES[clampi(idx, 0, COLORS - 1)]


func _flood_of(arr: Array) -> Array:
	if arr.size() < CELLS:
		return []
	var col := int(arr[0])
	var seen: Array = []
	var flags: Array = []
	flags.resize(CELLS)
	flags.fill(false)
	var stack: Array = [0]
	flags[0] = true
	while not stack.is_empty():
		var i := int(stack.pop_back())
		seen.append(i)
		var r := i / GRID
		var c := i % GRID
		if r > 0:
			var j := i - GRID
			if not bool(flags[j]) and int(arr[j]) == col:
				flags[j] = true
				stack.append(j)
		if r < GRID - 1:
			var j2 := i + GRID
			if not bool(flags[j2]) and int(arr[j2]) == col:
				flags[j2] = true
				stack.append(j2)
		if c > 0:
			var j3 := i - 1
			if not bool(flags[j3]) and int(arr[j3]) == col:
				flags[j3] = true
				stack.append(j3)
		if c < GRID - 1:
			var j4 := i + 1
			if not bool(flags[j4]) and int(arr[j4]) == col:
				flags[j4] = true
				stack.append(j4)
	seen.sort()
	return seen


func _boundary_colors_of(arr: Array, fl: Array) -> Array:
	var in_flood: Array = []
	in_flood.resize(CELLS)
	in_flood.fill(false)
	for i in fl:
		in_flood[int(i)] = true
	var present: Array = []
	present.resize(COLORS)
	present.fill(false)
	for i in fl:
		var idx := int(i)
		var r := idx / GRID
		var c := idx % GRID
		if r > 0 and not bool(in_flood[idx - GRID]):
			present[int(arr[idx - GRID])] = true
		if r < GRID - 1 and not bool(in_flood[idx + GRID]):
			present[int(arr[idx + GRID])] = true
		if c > 0 and not bool(in_flood[idx - 1]):
			present[int(arr[idx - 1])] = true
		if c < GRID - 1 and not bool(in_flood[idx + 1]):
			present[int(arr[idx + 1])] = true
	var out: Array = []
	for cidx in range(COLORS):
		if bool(present[cidx]) and cidx != int(arr[0]):
			out.append(cidx)
	return out


func _refresh_flood() -> void:
	flooded = _flood_of(board)
	flooded_count = flooded.size()
	current_color = int(board[0]) if board.size() > 0 else 0


func color_present(idx: int) -> bool:
	return board.has(idx)


func snap_shot() -> Dictionary:
	return {
		"board": board.duplicate(),
		"moves": moves,
		"score": score,
		"combo": combo,
		"clean_align": level_complete and moves <= par,
		"last_color": last_color,
	}


func _restore_snap(s: Dictionary) -> void:
	board = s["board"].duplicate()
	moves = int(s["moves"])
	turns = moves
	score = int(s["score"])
	combo = int(s["combo"])
	last_color = int(s["last_color"])
	level_complete = false
	last_clean = false
	_refresh_flood()


## Flood the tide with one of five pigments.
## Returns {result, color, added, flooded, total, moves, par, combo, clean, gain}.
func pick_color(color_idx: int) -> Dictionary:
	if level_complete or chapter_complete or is_finished():
		return {"result": "complete", "flooded": flooded_count, "total": CELLS}
	if color_idx < 0 or color_idx >= COLORS:
		return {"result": "invalid", "flooded": flooded_count, "total": CELLS}
	if color_idx == current_color:
		return {"result": "same", "color": color_idx, "flooded": flooded_count, "total": CELLS, "moves": moves, "par": par}
	history.append(snap_shot())
	var before := flooded_count
	for i in flooded:
		board[int(i)] = color_idx
	moves += 1
	turns = moves
	total_moves += 1
	total_turns = total_moves
	last_color = color_idx
	_refresh_flood()
	var added := flooded_count - before
	last_added = added
	if added > 0:
		combo += 1
	else:
		combo = 0
	if flooded_count >= CELLS:
		level_complete = true
		clean_align = moves <= par
		last_clean = clean_align
		var gain := 100 + (par * 12 if clean_align else 0)
		score = gain
		total_score += gain
		if clean_align:
			clean_count += 1
		last_result = "level_complete"
		return {
			"result": "level_complete",
			"color": color_idx,
			"added": added,
			"flooded": flooded_count,
			"total": CELLS,
			"moves": moves,
			"turns": moves,
			"par": par,
			"combo": combo,
			"clean": clean_align,
			"gain": gain,
		}
	last_result = "flooded"
	return {
		"result": "flooded",
		"color": color_idx,
		"added": added,
		"flooded": flooded_count,
		"total": CELLS,
		"moves": moves,
		"turns": moves,
		"par": par,
		"combo": combo,
		"clean": false,
		"gain": 0,
	}


func click_cell(_flat: int) -> Dictionary:
	return {"result": "none"}


func rewind() -> bool:
	if level_complete or chapter_complete or is_finished():
		return false
	if history.is_empty():
		return false
	var s: Dictionary = history.pop_back()
	_restore_snap(s)
	total_moves = maxi(0, total_moves - 1)
	total_turns = total_moves
	last_result = "rewound"
	last_color = -1
	last_added = 0
	combo = 0
	return true


func reset_scene() -> void:
	if level_complete or chapter_complete or is_finished():
		return
	total_moves = maxi(0, total_moves - moves)
	total_turns = total_moves
	board = initial_board.duplicate()
	moves = 0
	turns = 0
	combo = 0
	score = 0
	last_color = -1
	last_added = 0
	history.clear()
	level_complete = false
	last_clean = false
	last_result = "reset"
	_refresh_flood()


## Exact BFS over canonical board states from the current position.
## Returns {"color": next_pigment, "steps": remaining_optimal_moves, "source": "bfs"}.
func find_hint() -> Dictionary:
	if level_complete or chapter_complete or is_finished():
		return {"color": -1, "steps": 0, "source": "complete"}
	var start := PackedByteArray(board)
	if _packed_solved(start):
		return {"color": -1, "steps": 0, "source": "complete"}
	var seen: Dictionary = {start: true}
	var parent: Dictionary = {}
	var move_of: Dictionary = {}
	var first_of: Dictionary = {}
	var queue: Array = [start]
	var head := 0
	var found := PackedByteArray()
	while head < queue.size():
		var cur: PackedByteArray = queue[head]
		head += 1
		var cur_arr: Array = []
		cur_arr.resize(CELLS)
		for i in range(CELLS):
			cur_arr[i] = int(cur[i])
		var fl := _flood_of(cur_arr)
		var cand := _boundary_colors_of(cur_arr, fl)
		for c in cand:
			var nb: PackedByteArray = cur.duplicate()
			for i in fl:
				nb[int(i)] = c
			if seen.has(nb):
				continue
			seen[nb] = true
			parent[nb] = cur
			move_of[nb] = c
			first_of[nb] = c if head == 1 and cur == start else int(first_of.get(cur, c))
			if _packed_solved(nb):
				found = nb
				break
			queue.append(nb)
		if found.size() == CELLS:
			break
	if found.size() != CELLS:
		return {"color": -1, "steps": 0, "source": "none"}
	var steps := 0
	var walk := found
	while parent.has(walk) and walk != start:
		walk = parent[walk]
		steps += 1
	return {"color": int(first_of[found]), "steps": steps, "source": "bfs"}


func _packed_solved(pb: PackedByteArray) -> bool:
	var c := pb[0]
	for i in range(1, CELLS):
		if pb[i] != c:
			return false
	return true


func par_text() -> String:
	if level_complete and clean_align:
		return "CLEAN MIX  ·  %d / %d FLOODS" % [moves, par]
	return "FLOODS %d  ·  PAR %d" % [moves, par]


func goal_progress_text() -> String:
	return "TIDE %d / %d  ·  FLOODS %d  ·  PAR %d" % [flooded_count, CELLS, moves, par]


func current_chapter() -> Dictionary:
	return Data.chapter(chapter_index)


func current_level() -> Dictionary:
	return Data.level(chapter_index, level_index)


func current_level_number() -> int:
	return chapter_index * Data.LEVELS_PER_CHAPTER + level_index + 1


func total_levels() -> int:
	return Data.CHAPTERS.size() * Data.LEVELS_PER_CHAPTER


func is_last_chapter() -> bool:
	return chapter_index >= Data.CHAPTERS.size() - 1


func is_finished() -> bool:
	return ending != ""


func start_new_game() -> void:
	chapter_index = 0
	level_index = 0
	chapter_complete = false
	level_complete = false
	choices = []
	ending = ""
	total_score = 0
	total_moves = 0
	total_turns = 0
	clean_count = 0
	hints_used = 0
	start_level(0, 0)


func start_chapter(index: int) -> void:
	chapter_index = clampi(index, 0, Data.CHAPTERS.size() - 1)
	if choices.size() > chapter_index:
		choices.resize(chapter_index)
	ending = ""
	start_level(chapter_index, 0)


func _apply_solution_to_board() -> void:
	var b := board.duplicate()
	for col in solution_colors:
		var fl := _flood_of(b)
		for i in fl:
			b[int(i)] = int(col)
	board = b
	_refresh_flood()


func start_level(ci: int, li: int, _unused: int = 0) -> void:
	chapter_index = clampi(ci, 0, Data.CHAPTERS.size() - 1)
	level_index = clampi(li, 0, Data.LEVELS_PER_CHAPTER - 1)
	level_complete = false
	chapter_complete = false
	stuck = false
	last_result = ""
	last_color = -1
	last_added = 0
	last_clean = false
	history.clear()
	_level = Data.level(chapter_index, level_index)
	initial_board = []
	for row in _level["grid"]:
		var s := str(row)
		for k in range(s.length()):
			var ch := s.substr(k, 1)
			initial_board.append(clampi(ch.to_int(), 0, COLORS - 1))
	while initial_board.size() < CELLS:
		initial_board.append(0)
	if initial_board.size() > CELLS:
		initial_board.resize(CELLS)
	board = initial_board.duplicate()
	solution_colors = []
	for v in _level["solution"]:
		solution_colors.append(int(v))
	par = int(_level["par"])
	moves = 0
	turns = 0
	combo = 0
	score = 0
	last_result = ""
	_refresh_flood()


func advance_level() -> bool:
	if not level_complete:
		return false
	if level_index >= Data.LEVELS_PER_CHAPTER - 1:
		chapter_complete = true
		level_complete = false
		stuck = false
		return true
	level_index += 1
	start_level(chapter_index, level_index)
	return false


func choice_made() -> bool:
	return choices.size() > chapter_index


func choose(choice_id: String) -> String:
	if not chapter_complete or choice_made():
		return "invalid"
	if choice_id != "print" and choice_id != "seal":
		return "invalid"
	choices.append(choice_id)
	if is_last_chapter():
		ending = "print" if print_count() >= Data.OPEN_NEEDED else "seal"
		return ending
	return "chosen"


func print_count() -> int:
	var n := 0
	for c in choices:
		if str(c) == "print":
			n += 1
	return n


func open_count() -> int:
	return print_count()


func advance_after_choice() -> String:
	if ending != "":
		return "ending"
	if not chapter_complete or not choice_made():
		return "invalid"
	chapter_index += 1
	chapter_complete = false
	level_complete = false
	level_index = 0
	start_level(chapter_index, 0)
	return "next_chapter"


func serialize() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"chapter_index": chapter_index,
		"level_index": level_index,
		"chapter_complete": chapter_complete,
		"level_complete": level_complete,
		"board": board.duplicate(),
		"moves": moves,
		"total_moves": total_moves,
		"clean_count": clean_count,
		"total_score": total_score,
		"hints_used": hints_used,
		"choices": choices.duplicate(),
		"ending": ending,
	}


func load_dict(raw: Variant) -> bool:
	if not (raw is Dictionary):
		return false
	var d: Dictionary = raw
	chapter_index = clampi(_to_int(d.get("chapter_index", 0), 0), 0, Data.CHAPTERS.size() - 1)
	level_index = clampi(_to_int(d.get("level_index", 0), 0), 0, Data.LEVELS_PER_CHAPTER - 1)
	ending = str(d.get("ending", ""))
	if ending != "" and not Data.ENDINGS.has(ending):
		ending = ""
	choices = []
	var raw_choices: Variant = d.get("choices", [])
	if raw_choices is Array:
		for c in raw_choices:
			if str(c) == "print" or str(c) == "seal":
				choices.append(str(c))
	if choices.size() > chapter_index + 1:
		choices.resize(chapter_index + 1)
	total_score = maxi(0, _to_int(d.get("total_score", 0), 0))
	total_moves = maxi(0, _to_int(d.get("total_moves", 0), 0))
	clean_count = clampi(_to_int(d.get("clean_count", 0), 0), 0, Data.TOTAL_LEVELS)
	hints_used = maxi(0, _to_int(d.get("hints_used", 0), 0))
	start_level(chapter_index, level_index)
	var raw_board: Variant = d.get("board", [])
	var valid_board: bool = raw_board is Array and raw_board.size() == CELLS
	if valid_board:
		for i in range(CELLS):
			var bv := _to_int(raw_board[i], -1)
			if bv < 0 or bv >= COLORS:
				valid_board = false
				break
			board[i] = bv
	if valid_board:
		moves = maxi(0, _to_int(d.get("moves", 0), 0))
		turns = moves
		_refresh_flood()
		level_complete = flooded_count >= CELLS
		if level_complete:
			clean_align = moves <= par
			last_clean = clean_align
			last_result = "level_complete"
	else:
		board = initial_board.duplicate()
		moves = 0
		turns = 0
		_refresh_flood()
		level_complete = false
		chapter_complete = false
	chapter_complete = bool(d.get("chapter_complete", false))
	if chapter_complete:
		start_level(chapter_index, Data.LEVELS_PER_CHAPTER - 1)
		_apply_solution_to_board()
		moves = par
		turns = moves
		chapter_complete = true
		level_complete = true
		clean_align = true
		last_clean = true
		last_result = "level_complete"
	history.clear()
	return true