extends SceneTree
## Pure rules, content, BFS proofs and hints, rewind, save/load, endings
## and meta persistence checks for Hidden Ones: The Vermilion Tide.

const Data = preload("res://scripts/data.gd")
const LevelData = preload("res://scripts/level_data.gd")
const FloodState = preload("res://scripts/flood_state.gd")
const MetaState = preload("res://scripts/meta_state.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	_test_data()
	_test_level_shapes()
	_test_flood_mechanics()
	_test_rewind_and_reset()
	_test_hints_and_proofs()
	_test_chapter_progression_and_endings()
	_test_save_load_and_corruption()
	_test_meta_state()
	print("RULES ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 else 1)


func _test_data() -> void:
	check(Data.CHAPTERS.size() == 6, "six chapters")
	check(Data.LEVEL_STORY.size() == 24, "24 vat stories")
	check(Data.LEVEL_AFTER.size() == 24, "24 aftermath lines")
	check(Data.LEVELS_PER_CHAPTER == 4 and Data.TOTAL_LEVELS == 24, "four vats per chapter")
	check(Data.GRID == 7 and Data.CELLS == 49, "seven-by-seven board constants")
	check(Data.OPEN_NEEDED == 4, "four print choices needed")
	check(Data.CHARACTERS.size() == 4, "four named characters")
	for cid in ["vesper", "ambrose", "corinne", "lucian"]:
		var ch: Dictionary = Data.CHARACTERS[cid]
		check(ch.has("name") and ch.has("role") and ch.has("bio"), "cast fields " + cid)
		check(str(ch["name"]).length() >= 8, "cast name " + cid)
		check(str(ch["role"]).length() >= 14, "cast role " + cid)
		check(str(ch["bio"]).length() >= 100, "cast bio substantial " + cid)
		check(ch["coat"] is Color and ch["skin"] is Color and ch["hair"] is Color and ch["hat"] is Color and ch["color"] is Color, "cast palette " + cid)
	check(Data.ENDINGS.has("print") and Data.ENDINGS.has("seal"), "two endings")
	check(str(Data.ENDINGS["print"]["title"]) == "PRINT THE VERMILION", "print ending title")
	check(str(Data.ENDINGS["seal"]["title"]) == "DROWN THE REGISTER", "seal ending title")
	for eid in ["print", "seal"]:
		check(str(Data.ENDINGS[eid]["sub"]).length() >= 20, "ending subtitle " + eid)
		check(str(Data.ENDINGS[eid]["body"]).length() >= 400, "ending body substantial " + eid)
	check(str(Data.STORE_COPY["tagline"]) == "The river remembers in red.", "store tagline")
	check(str(Data.STORE_COPY["line"]) == "A story-rich colour-flood mystery", "store line")
	check(FloodState.COLORS == 5 and FloodState.COLOR_NAMES.size() == 5 and FloodState.PALETTE.size() == 5, "five pigments defined")
	var expected_titles := ["The Oyster Gate", "The Madder Shed", "The Drying Lofts", "The Colour Vault", "The Cistern", "The Vermilion Tide"]
	var expected_nums := ["I", "II", "III", "IV", "V", "VI"]
	for ci in range(6):
		var ch: Dictionary = Data.CHAPTERS[ci]
		check(str(ch["num"]) == expected_nums[ci], "chapter numeral %d" % ci)
		check(str(ch["title"]) == expected_titles[ci], "chapter title %d" % ci)
		check(ch.has("room") and str(ch["room"]).length() >= 12, "chapter room %d" % ci)
		check(ch["tint"] is Color and ch["accent"] is Color, "chapter palette %d" % ci)
		check(ch["intro"].size() == 4, "four intro lines %d" % ci)
		var choice: Dictionary = ch["choice"]
		check(choice.has("prompt") and choice.has("left") and choice.has("right"), "choice fields %d" % ci)
		check(choice["left"].has("label") and choice["left"].has("desc"), "choice left %d" % ci)
		check(choice["right"].has("label") and choice["right"].has("desc"), "choice right %d" % ci)
		check(str(choice["left"]["label"]) != str(choice["right"]["label"]), "choice labels differ %d" % ci)
		check(str(choice["left"]["desc"]).length() >= 60, "choice left desc %d" % ci)
		check(str(choice["right"]["desc"]).length() >= 60, "choice right desc %d" % ci)
		check(ch["outro"].has("print") and ch["outro"].has("seal"), "outro branches %d" % ci)
		for line in ch["intro"]:
			check(Data.CHARACTERS.has(str(line[0])) or str(line[0]) == "narrator", "intro speaker valid %d" % ci)
			check(str(line[1]).length() > 20, "intro line substantial %d" % ci)
		for branch in ["print", "seal"]:
			check(ch["outro"][branch].size() >= 2, "outro branch count %d %s" % [ci, branch])
			for line in ch["outro"][branch]:
				check(Data.CHARACTERS.has(str(line[0])) or str(line[0]) == "narrator", "outro speaker valid %d" % ci)
				check(str(line[1]).length() > 30, "outro line substantial %d" % ci)
		var total_chars := 0
		for line in ch["intro"]:
			total_chars += str(line[1]).length()
		for branch in ["print", "seal"]:
			for line in ch["outro"][branch]:
				total_chars += str(line[1]).length()
		total_chars += str(choice["prompt"]).length()
		check(total_chars >= 700, "chapter %d narrative density (%d chars)" % [ci, total_chars])
	var expected_levels := [
		"First Tide", "The Gatehouse Vat", "Oyster Shells", "The Dyer's Postcard",
		"Black Rafters", "Charred Cost Book", "Ewan's Name", "The Receiver's Card",
		"Cloth and Wind", "The Long Line", "Nell's Apron", "Her Signature",
		"The Dead Lock", "Amber and Glass", "The Speaking Tube", "Vermilion Register",
		"Under the Works", "Seven Years Dark", "The Sluice Order", "Forty-Eight Names",
		"Candlemas Water", "The Last Vat", "4:50", "The Vermilion Tide",
	]
	for g in range(24):
		var lv: Dictionary = Data.level(g / 4, g % 4)
		check(str(lv["name"]) == expected_levels[g], "vat name %d" % (g + 1))
		check(int(lv["number"]) == g + 1 and int(lv["index"]) == g, "vat identity %d" % g)
		check(lv["cast"].size() == 2, "vat cast size %d" % g)
		check(Data.CHARACTERS.has(str(lv["cast"][0])) and Data.CHARACTERS.has(str(lv["cast"][1])), "vat cast valid %d" % g)
		check(str(lv["cast"][0]) != str(lv["cast"][1]), "vat cast distinct %d" % g)
		check(lv["line"].size() == 2, "vat line pair %d" % g)
		check(Data.CHARACTERS.has(str(lv["line"][0])) or str(lv["line"][0]) == "narrator", "vat speaker valid %d" % g)
		check(str(lv["line"][1]).length() > 40, "vat line substantial %d" % g)
		check(str(lv["after"]).length() > 40, "vat aftermath substantial %d" % g)
	check(str(Data.level(0, 0)["name"]) == "First Tide", "first vat name")
	check(str(Data.level(5, 3)["name"]) == "The Vermilion Tide", "last vat name")
	check(str(Data.level(99, 99)["name"]) == "The Vermilion Tide", "level clamps high")
	check(str(Data.level(-5, -5)["name"]) == "First Tide", "level clamps low")
	check(Data.speaker_name("narrator") == "THE VERMILION TIDE", "narrator label")
	check(Data.speaker_name("vesper") == "VESPER LYLE", "vesper label")
	check(Data.speaker_name("ambrose") == "AMBROSE TULL", "ambrose label")
	check(Data.speaker_name("corinne") == "CORINNE ASHBY", "corinne label")
	check(Data.speaker_name("lucian") == "LUCIAN VANE", "lucian label")
	check(Data.speaker_name("unknown") == "UNKNOWN", "unknown speaker uppercased")
	check(Data.speaker_color("narrator").is_equal_approx(Color(0.96, 0.50, 0.38)), "narrator colour")
	check(Data.speaker_color("vesper").is_equal_approx(Color(0.96, 0.50, 0.38)), "vesper colour")


func _test_level_shapes() -> void:
	check(LevelData.LEVELS.size() == 24, "24 generated levels")
	var pars: Array = []
	for g in range(24):
		var raw: Dictionary = LevelData.LEVELS[g]
		check(raw["grid"].size() == 7, "grid has seven rows %d" % g)
		var counts := [0, 0, 0, 0, 0]
		var valid_chars := true
		for r in range(7):
			var row := str(raw["grid"][r])
			check(row.length() == 7, "grid row width %d %d" % [g, r])
			for c in range(7):
				var ch := row.substr(c, 1)
				if not (ch in ["0", "1", "2", "3", "4"]):
					valid_chars = false
				else:
					counts[ch.to_int()] += 1
		check(valid_chars, "grid alphabet %d" % g)
		var distinct := 0
		for v in counts:
			if v > 0:
				distinct += 1
		check(distinct >= 4, "at least four pigments %d" % g)
		check(raw["solution"].size() == int(raw["par"]), "solution length equals par %d" % g)
		check(int(raw["par"]) >= 3 and int(raw["par"]) <= 9, "par range %d" % g)
		var prev := -1
		for c in raw["solution"]:
			var ci := int(c)
			check(ci >= 0 and ci < 5, "solution pigment valid %d" % g)
			check(ci != prev, "solution never repeats a pigment %d" % g)
			prev = ci
		check(not _is_unified(raw["grid"]), "fresh level not pre-solved %d" % g)
		pars.append(int(raw["par"]))
	check(int(pars[0]) == 3, "first vat gentle par")
	check(int(pars[23]) >= 9, "last vat deep par")
	var avg_first := 0.0
	var avg_last := 0.0
	for i in range(8):
		avg_first += float(pars[i]) / 8.0
		avg_last += float(pars[16 + i]) / 8.0
	check(avg_last > avg_first + 1.0, "average par grows in later chapters")


func _is_unified(grid: Array) -> bool:
	var first := str(grid[0]).substr(0, 1)
	for row in grid:
		for k in range(7):
			if str(row).substr(k, 1) != first:
				return false
	return true


func _test_flood_mechanics() -> void:
	# Synthetic 7x7: a 3-cell corner tide of 0 surrounded by 1s.
	var st = FloodState.new()
	st.board = []
	st.board.resize(49)
	st.board.fill(1)
	st.board[0] = 0
	st.board[1] = 0
	st.board[7] = 0
	st.initial_board = st.board.duplicate()
	st.par = 2
	st.moves = 0
	st.turns = 0
	st.total_moves = 0
	st.total_score = 0
	st.score = 0
	st.clean_count = 0
	st.combo = 0
	st.level_complete = false
	st.history.clear()
	st._refresh_flood()
	check(st.flooded_count == 3, "corner tide has three cells")
	check(st.current_color == 0, "tide colour reads corner pigment")
	check(st.color_present(1) and not st.color_present(2), "pigment presence helper")
	check(st.goal_progress_text() == "TIDE 3 / 49  ·  FLOODS 0  ·  PAR 2", "fresh progress text")
	var same: Dictionary = st.pick_color(0)
	check(str(same["result"]) == "same" and st.moves == 0 and st.history.is_empty(), "same colour is free no-op")
	var bad: Dictionary = st.pick_color(9)
	check(str(bad["result"]) == "invalid" and st.moves == 0, "out-of-range pigment rejected")
	var no_add: Dictionary = st.pick_color(2)
	check(str(no_add["result"]) == "flooded" and int(no_add["added"]) == 0 and st.moves == 1, "non-adjacent pigment changes tide without growth")
	check(st.combo == 0 and st.flooded_count == 3, "no-growth flood breaks streak")
	st.reset_scene()
	check(st.moves == 0 and st.flooded_count == 3 and st.board == st.initial_board, "reset restores synthetic board")
	var res: Dictionary = st.pick_color(1)
	check(str(res["result"]) == "level_complete", "one flood can unify synthetic board")
	check(bool(res["clean"]) and st.level_complete and st.clean_align, "under-par flood is clean")
	check(st.flooded_count == 49 and st.score == 124 and st.total_score == 124 and st.clean_count == 1, "score and clean counters on completion")
	check(st.find_hint()["source"] == "complete", "hint reports complete after solve")
	# Off-by-one boundary: flood does not leak diagonally.
	var diag = FloodState.new()
	diag.board = []
	diag.board.resize(49)
	diag.board.fill(2)
	diag.board[0] = 0
	diag.board[8] = 0  # diagonally adjacent only
	diag.initial_board = diag.board.duplicate()
	diag._refresh_flood()
	check(diag.flooded_count == 1, "diagonal cell does not join orthogonally")
	check(diag.board.size() == 49, "board always holds 49 cells")


func _test_rewind_and_reset() -> void:
	var st = FloodState.new()
	st.start_level(0, 0)
	var start_board: Array = st.board.duplicate()
	var start_flood: int = st.flooded_count
	check(start_flood == 29, "first vat opens with a broad corner tide")
	check(st.find_hint()["steps"] == st.par, "fresh hint equals par")
	var wrong := -1
	for c in range(5):
		if c != int(st.solution_colors[0]) and c != st.current_color and st.color_present(c):
			wrong = c
			break
	check(wrong >= 0, "a contrasting wrong pigment exists")
	st.pick_color(wrong)
	check(st.moves == 1 and st.turns == 1 and st.total_moves == 1, "flood counts a move")
	var after_wrong: Array = st.board.duplicate()
	check(after_wrong != start_board, "flood recolours the board")
	st.pick_color(int(st.solution_colors[0]))
	check(st.moves == 2, "second flood counted")
	check(st.rewind(), "rewind returns true with history")
	check(st.moves == 1 and st.total_moves == 1 and st.board == after_wrong, "rewind restores previous flood exactly")
	var res2: Dictionary = st.pick_color(int(st.solution_colors[0]))
	check(st.moves == 2 and str(res2.get("result", "")) != "complete", "replayed move advances again")
	st.rewind()
	check(st.rewind(), "rewind to start")
	check(st.moves == 0 and st.total_moves == 0 and st.board == start_board, "rewind restores exact initial board")
	check(st.history.is_empty() and not st.rewind(), "empty history refuses rewind")
	st.pick_color(int(st.solution_colors[0]))
	st.pick_color(int(st.solution_colors[1]))
	check(st.moves == 2 and not st.level_complete, "two optimal moves before reset")
	st.reset_scene()
	check(st.moves == 0 and st.total_moves == 0 and st.board == start_board and st.flooded_count == start_flood, "reset restores vat and move tally")
	check(st.history.is_empty() and st.last_result == "reset", "reset clears history")
	# Undo is refused once the vat is complete.
	st.pick_color(int(st.solution_colors[0]))
	st.pick_color(int(st.solution_colors[1]))
	st.pick_color(int(st.solution_colors[2]))
	st.reset_scene()
	check(st.level_complete and st.moves == st.par and not st.rewind(), "completed vat refuses undo and reset")
	check(st.pick_color(0)["result"] == "complete", "completed vat refuses further floods")

func _test_hints_and_proofs() -> void:
	# Initial hint on every vat must be a true optimal first move.
	for g in range(24):
		var st = FloodState.new()
		st.start_level(g / 4, g % 4)
		var h: Dictionary = st.find_hint()
		var raw: Dictionary = LevelData.LEVELS[g]
		check(int(h["steps"]) == int(raw["par"]), "hint steps equal par %d" % g)
		check(int(h["color"]) == int(raw["solution"][0]), "hint first move matches proof %d" % g)
		check(str(h["source"]) == "bfs", "hint source bfs %d" % g)
	# Full proof playthrough of every vat by its stored shortest solution.
	var total_score := 0
	for g in range(24):
		var st = FloodState.new()
		st.start_level(g / 4, g % 4)
		var sol: Array = st.solution_colors
		check(sol.size() == st.par, "solution length %d" % g)
		var guard := 0
		for c in sol:
			var before: int = st.flooded_count
			var res: Dictionary = st.pick_color(int(c))
			guard += 1
			check(st.flooded_count > before, "every proof move swallows cells %d" % g)
			if guard < sol.size():
				check(str(res["result"]) == "flooded", "intermediate proof result %d" % g)
			else:
				check(str(res["result"]) == "level_complete", "final proof result %d" % g)
		check(st.level_complete and st.flooded_count == 49, "proof unifies vat %d" % g)
		check(st.moves == st.par and st.clean_align, "proof finishes at par %d" % g)
		check(st.score == 100 + st.par * 12 and st.clean_count == 1, "clean score %d" % g)
		total_score += st.score
		check(st.par_text() == "CLEAN MIX  ·  %d / %d FLOODS" % [st.par, st.par], "clean par text %d" % g)
		check(st.goal_progress_text() == "TIDE 49 / 49  ·  FLOODS %d  ·  PAR %d" % [st.par, st.par], "completed progress text %d" % g)
	check(total_score > 2000, "full campaign clean score meaningful")
	# Following hints from an arbitrary wrong opening still finishes and each hint lowers remaining steps by one.
	var st3 = FloodState.new()
	st3.start_level(5, 1)
	var wrong3 := -1
	for c in range(5):
		if c != int(st3.solution_colors[0]) and c != st3.current_color and st3.color_present(c):
			wrong3 = c
			break
	st3.pick_color(wrong3)
	check(st3.moves == 1 and not st3.level_complete, "wrong opening records a move")
	var prev_steps := 999
	var steps_trace: Array = []
	for k in range(20):
		if st3.level_complete:
			break
		var h3: Dictionary = st3.find_hint()
		var hc := int(h3["color"])
		var hs := int(h3["steps"])
		check(hc >= 0 and hc < 5 and hs >= 1, "hint valid from arbitrary state step %d" % k)
		check(st3.color_present(hc), "hint colour exists on board step %d" % k)
		if prev_steps < 999:
			check(hs == prev_steps - 1, "hint steps decrement strictly (%d -> %d)" % [prev_steps, hs])
		prev_steps = hs
		steps_trace.append(hs)
		st3.pick_color(hc)
	check(st3.level_complete and st3.flooded_count == 49, "hint chain completes arbitrary state")
	check(st3.moves == 1 + steps_trace.size(), "hint chain move count matches")
	check(st3.moves >= st3.par, "wrong opening cannot beat par")
	# Hint after undo reflects the restored position.
	var st4 = FloodState.new()
	st4.start_level(1, 0)
	var first_hint := int(st4.find_hint()["color"])
	st4.pick_color(first_hint)
	var after_hint: Dictionary = st4.find_hint()
	check(int(after_hint["steps"]) == st4.par - 1, "hint after optimal move drops by one")
	st4.rewind()
	var again: Dictionary = st4.find_hint()
	check(int(again["steps"]) == st4.par and int(again["color"]) == int(st4.solution_colors[0]), "hint after rewind matches fresh optimal")
	# Recovered guess: taking undo back after a wrong move restores optimal hint.
	var wrong4 := -1
	for c in range(5):
		if c != int(st4.solution_colors[0]) and c != st4.current_color and st4.color_present(c):
			wrong4 = c
			break
	st4.pick_color(wrong4)
	st4.rewind()
	check(int(st4.find_hint()["steps"]) == st4.par, "undo clears wrong-move penalty in hint")


func _solve_level_with_solution(st) -> void:
	var sol: Array = st.solution_colors
	for c in sol:
		st.pick_color(int(c))


func _play_chapter_with_choice(st, choice_id: String) -> void:
	for li in range(4):
		check(not st.level_complete and not st.chapter_complete, "chapter level ready %d" % li)
		_solve_level_with_solution(st)
		check(st.level_complete, "level solved %d" % li)
		var ended: bool = st.advance_level()
		if li < 3:
			check(ended == false and not st.chapter_complete, "advance within chapter %d" % li)
		else:
			check(ended == true and st.chapter_complete, "chapter completes on fourth vat")
	var bad_choice: String = st.choose("open")
	check(bad_choice == "invalid" and not st.choice_made(), "old choice id rejected")
	check(st.choose(choice_id) != "invalid" and st.choice_made(), "choice recorded")
	check(st.choose(choice_id) == "invalid", "choice cannot be repeated")


func _test_chapter_progression_and_endings() -> void:
	# Print route: all six chapters printed.
	var st = FloodState.new()
	st.start_new_game()
	check(st.chapter_index == 0 and st.level_index == 0 and st.choices.is_empty() and st.ending == "", "fresh state clean")
	check(st.choose("print") == "invalid" and not st.chapter_complete, "cannot choose before chapter complete")
	check(st.advance_level() == false and st.advance_after_choice() == "invalid", "cannot advance before completing vat")
	for ci in range(6):
		check(st.chapter_index == ci and st.level_index == 0, "chapter start index %d" % ci)
		_play_chapter_with_choice(st, "print")
		check(st.print_count() == ci + 1 and st.open_count() == ci + 1, "print count after chapter %d" % ci)
		if ci < 5:
			var nxt: String = st.advance_after_choice()
			check(nxt == "next_chapter" and st.chapter_index == ci + 1 and not st.chapter_complete, "next chapter begins %d" % ci)
		else:
			check(st.ending == "print", "final print choice sets print ending")
			check(st.advance_after_choice() == "ending", "final outro reaches ending")
	check(st.is_finished() and st.print_count() == 6, "print ending after six prints")
	check(st.clean_count == 24 and st.total_score > 2000, "campaign tallies clean vats")
	# Seal route: exactly three prints and three seals yields seal ending (threshold four).
	var st2 = FloodState.new()
	st2.start_new_game()
	var choices := ["print", "print", "print", "seal", "seal", "seal"]
	for ci in range(6):
		_play_chapter_with_choice(st2, choices[ci])
		if ci < 5:
			st2.advance_after_choice()
		else:
			st2.advance_after_choice()
	check(st2.print_count() == 3 and st2.ending == "seal", "three prints below threshold yields seal ending")
	check(st2.choices == choices, "choice history preserved")
	# Exactly four prints reaches print ending.
	var st3 = FloodState.new()
	st3.start_new_game()
	var choices3 := ["print", "print", "seal", "seal", "print", "print"]
	for ci in range(6):
		_play_chapter_with_choice(st3, choices3[ci])
		st3.advance_after_choice()
	check(st3.print_count() == 4 and st3.ending == "print", "four prints reaches threshold")
	# start_chapter trims later choices and resets ending.
	st3.start_chapter(2)
	check(st3.chapter_index == 2 and st3.level_index == 0 and st3.ending == "" and st3.choices.size() == 2, "start_chapter trims choices")
	check(st3.choices == ["print", "print"], "start_chapter keeps earlier chapter choices")


func _test_save_load_and_corruption() -> void:
	# Partial progress at chapter I level 2 after one flood.
	var st = FloodState.new()
	st.start_new_game()
	_solve_level_with_solution(st)
	st.advance_level()
	st.start_level(0, 2)
	var chosen := int(st.solution_colors[0])
	st.pick_color(chosen)
	var snap: Dictionary = st.serialize()
	check(snap.has("board") and snap.has("moves") and snap.has("choices") and snap.has("ending"), "serialize fields")
	var st2 = FloodState.new()
	check(st2.load_dict(snap), "load_dict accepts valid save")
	check(st2.chapter_index == 0 and st2.level_index == 2, "load restores chapter and vat")
	check(st2.board == st.board and st2.moves == st.moves and st2.flooded_count == st.flooded_count, "load restores board, moves and tide")
	# Corrupt board falls back to the initial level while keeping position.
	var bad_board: Dictionary = snap.duplicate(true)
	bad_board["board"] = [0, 1, 2]
	var st3 = FloodState.new()
	check(st3.load_dict(bad_board), "load_dict tolerates corrupt board")
	check(st3.chapter_index == 0 and st3.level_index == 2, "fallback keeps chapter and vat")
	check(st3.board == st3.initial_board and st3.moves == 0 and st3.flooded_count == st3._flood_of(st3.initial_board).size(), "fallback resets board cleanly")
	check(st3.load_dict("not a dict") == false, "non-dict rejected")
	var bad_choice: Dictionary = snap.duplicate(true)
	bad_choice["choices"] = ["open", "print", "seal", "bogus"]
	bad_choice["ending"] = "bogus"
	var st4 = FloodState.new()
	st4.load_dict(bad_choice)
	check(st4.choices == ["print"] and st4.ending == "", "bad choices and ending filtered")
	var bad_color: Dictionary = snap.duplicate(true)
	var bogus_board: Array = []
	bogus_board.resize(49)
	bogus_board.fill(9)
	bad_color["board"] = bogus_board
	var st5 = FloodState.new()
	st5.load_dict(bad_color)
	check(st5.board == st5.initial_board and st5.moves == 0, "out-of-range pigment falls back")
	# Save at chapter completion restores the last vat solved and chapter_complete.
	var st6 = FloodState.new()
	st6.start_new_game()
	for li in range(4):
		_solve_level_with_solution(st6)
		st6.advance_level()
	check(st6.chapter_complete, "chapter complete before save")
	var ch_snap: Dictionary = st6.serialize()
	var st7 = FloodState.new()
	st7.load_dict(ch_snap)
	check(st7.chapter_complete and st7.level_index == 3 and st7.level_complete, "chapter_complete survives load")
	check(st7.flooded_count == 49 and st7.moves == st7.par, "saved chapter completion restores solved last vat")
	check(st7.choices.is_empty(), "no choice invented on load")
	check(st7.choose("seal") != "invalid", "loaded chapter completion accepts choice")
	# Save after final choice preserves ending.
	var st8 = FloodState.new()
	st8.start_new_game()
	for ci in range(6):
		_play_chapter_with_choice(st8, "print")
		st8.advance_after_choice()
	check(st8.ending == "print", "ending print to save")
	var end_snap: Dictionary = st8.serialize()
	var st9 = FloodState.new()
	st9.load_dict(end_snap)
	check(st9.ending == "print" and st9.print_count() == 6 and st9.is_finished(), "ending survives load")


func _test_meta_state() -> void:
	var path := "user://vermilion_tide_rules_test.json"
	var abs_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(abs_path)
	check(MetaState.DEFAULT_SAVE_PATH.contains("vermilion_tide"), "default save path is unique to this game")
	var meta = MetaState.new(path)
	meta._reset_defaults()
	check(meta.get_setting("sound_on") == true and meta.get_setting("reduce_motion") == false, "default settings")
	meta.set_setting("reduce_motion", true)
	check(meta.get_setting("reduce_motion") == true, "setting written")
	meta.mark_character("vesper")
	meta.mark_character("nobody")
	check(meta.seen_characters == ["vesper"], "mark_character filters unknown ids")
	meta.mark_ending("print")
	meta.mark_ending("bogus")
	check(meta.has_ending("print") and not meta.has_ending("bogus"), "mark_ending filters unknown ids")
	var st = FloodState.new()
	meta.save_progress(st)
	check(meta.seen_characters.has("vesper") and meta.seen_characters.has("corinne"), "starting pair unlocked by save")
	check(not meta.seen_characters.has("lucian") and not meta.seen_characters.has("ambrose"), "later cast stays locked at start")
	st.chapter_index = 1
	meta.save_progress(st)
	check(meta.seen_characters.has("lucian"), "lucian unlocked from chapter II")
	st.chapter_index = 3
	meta.save_progress(st)
	check(meta.seen_characters.has("ambrose"), "ambrose unlocked from chapter IV")
	st.ending = "print"
	meta.save_progress(st)
	check(meta.has_ending("print") and meta.has_progress(), "ending and progress stored")
	meta.seen_howto = true
	meta.save()
	var meta2 = MetaState.new(path)
	meta2.load_save()
	check(meta2.get_setting("reduce_motion") == true, "settings reloaded")
	check(meta2.seen_howto == true, "howto flag reloaded")
	check(meta2.seen_characters.has("ambrose") and meta2.has_ending("print"), "characters and endings reloaded")
	check(meta2.has_progress() and meta2.load_progress().has("board"), "progress reloaded")
	# Truncated/corrupt JSON is ignored safely.
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("{ definitely not json")
	f.close()
	var meta3 = MetaState.new(path)
	meta3.load_save()
	check(meta3.has_progress() == false and meta3.get_setting("reduce_motion") == false, "corrupt save ignored safely")
	DirAccess.remove_absolute(abs_path)
	check(not FileAccess.file_exists(path), "test save cleaned up")