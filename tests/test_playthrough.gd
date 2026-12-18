extends SceneTree
## Drives the real Main scene through title, overlays, all 24 pigment vats by
## optimal flood paths, free undo/hint/restart/stuck recovery, both endings and resume.

const Data = preload("res://scripts/data.gd")
const FloodState = preload("res://scripts/flood_state.gd")

var checks := 0
var failures := 0
var main: Node


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	OS.set_environment("DECK_TEST", "1")
	_run.call_deferred()


func _run() -> void:
	var path := "user://vermilion_tide_test_save.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	_test_title_and_overlays()
	_test_new_game_and_board_controls()
	_test_hint_undo_and_deny()
	_test_stuck_recovery_flow()
	_test_chapter_completion_and_print_ending()
	_test_full_campaign_seal_ending()
	print("PLAYTHROUGH ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	main.queue_free()
	await process_frame
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(0 if failures == 0 else 1)


func _overlay_has_text(fragment: String) -> bool:
	if main.overlay_vbox == null:
		return false
	for child in main.overlay_vbox.get_children():
		if child is Label or child is Button:
			if child.text.contains(fragment):
				return true
	return false


func _test_title_and_overlays() -> void:
	check(main.screen == "title", "starts on title")
	check(main.overlay_kind == "title", "title overlay open")
	check(main.scene_view.visible == false and main.board_view.visible == false and main.tray_view.visible == false, "gameplay hidden on title")
	check(main._title_cta_text() == "BEGIN THE FLOOD", "fresh CTA")
	check(_overlay_has_text("The Vermilion Tide"), "title name shown")
	check(_overlay_has_text("The river remembers in red."), "title tagline shown")
	check(_overlay_has_text("24 pigment vats"), "title scope shown")
	main._on_open_howto()
	check(main.overlay_kind == "howto", "howto opens")
	check(_overlay_has_text("seven-by-seven"), "howto explains board")
	check(_overlay_has_text("five glass vials"), "howto explains pigment choice")
	check(_overlay_has_text("HINT reads the exact shortest route"), "howto explains free hint")
	check(_overlay_has_text("two endings"), "howto explains branching endings")
	main._on_sub_back()
	check(main.overlay_kind == "title", "howto returns to title")
	main._on_open_characters()
	check(main.overlay_kind == "characters", "characters opens")
	check(_overlay_has_text("VESPER LYLE"), "vesper listed")
	check(_overlay_has_text("CORINNE ASHBY"), "corinne listed")
	check(_overlay_has_text("AMBROSE TULL"), "ambrose listed")
	check(_overlay_has_text("LUCIAN VANE"), "lucian listed")
	check(_overlay_has_text("Not yet met"), "later cast teased as unmet")
	check(_overlay_has_text("Who kept the record?"), "cast heading shown")
	main._on_sub_back()
	check(main.overlay_kind == "title", "characters returns to title")
	main._on_open_settings()
	check(main.overlay_kind == "settings", "settings opens")
	check(main.meta.get_setting("reduce_motion") == false, "motion default off")
	main._on_toggle_setting("reduce_motion")
	check(main.meta.get_setting("reduce_motion") == true, "reduce motion toggled")
	check(main.backdrop.reduce_motion == true and main.board_view.reduce_motion == true and main.scene_view.reduce_motion == true and main.tray_view.reduce_motion == true, "motion applied to all views")
	main._on_toggle_setting("high_contrast")
	check(main.meta.get_setting("high_contrast") == true and main.backdrop.high_contrast == true and main.board_view.high_contrast == true and main.scene_view.high_contrast == true and main.tray_view.high_contrast == true, "high contrast applied")
	main._on_toggle_setting("large_text")
	check(main.meta.get_setting("large_text") == true, "large text toggled")
	main._on_toggle_setting("sound_on")
	check(main.meta.get_setting("sound_on") == false, "sound toggled off")
	check(main.ambient_player.volume_db <= -79.0, "ambient muted")
	main._on_toggle_setting("reduce_motion")
	main._on_toggle_setting("high_contrast")
	main._on_toggle_setting("large_text")
	main._on_toggle_setting("sound_on")
	check(main.meta.get_setting("sound_on") == true, "sound restored")
	check(main.backdrop.reduce_motion == false and main.board_view.high_contrast == false, "accessibility restored")
	check(_overlay_has_text("Endings discovered: 0 of 2"), "settings shows ending count")
	main._on_sub_back()
	check(main.overlay_kind == "title", "settings returns to title")


func _test_new_game_and_board_controls() -> void:
	main._on_title_primary()
	check(main.screen == "game", "game screen after begin")
	check(main.state.chapter_index == 0 and main.state.level_index == 0, "state fresh")
	check(main.overlay_kind == "chapter_intro", "chapter intro opens")
	check(_overlay_has_text("The Oyster Gate"), "intro names chapter")
	check(_overlay_has_text("VESPER LYLE"), "intro names vesper")
	check(_overlay_has_text("Candlemas surge"), "intro sets flood night")
	check(_overlay_has_text("CORINNE ASHBY"), "intro names corinne")
	check(main._board_locked() == true, "board locked during intro")
	check(main.scene_view.visible == true and main.board_view.visible == true and main.tray_view.visible == true, "scene, board and tray visible under intro")
	var locked_color := int(main.state.solution_colors[0])
	main._on_color_picked(locked_color)
	check(main.state.moves == 0 and main.state.history.is_empty(), "pick ignored while intro open")
	main._on_chapter_begin()
	check(main.overlay_kind == "", "intro closes")
	check(main.tray_view.mouse_filter == Control.MOUSE_FILTER_STOP, "pigment shelf accepts taps")
	check(main.chapter_label.text.contains("CHAPTER I"), "header chapter label")
	check(main.chapter_title_label.text == "The Oyster Gate", "chapter title shown")
	check(main.goal_title_label.text == "First Tide", "first vat name shown")
	check(main.scene_counter_label.text == "VAT 01 / 24", "vat counter shown")
	check(main.goal_step_label.text.contains("VAT 1 OF 24"), "goal step shown")
	check(main.scene_view.left_id == "vesper" and main.scene_view.right_id == "corinne", "scene cast starts vesper and corinne")
	check(main.speaker_label.text == "THE VERMILION TIDE", "narrator speaker label")
	check(main.dialogue_label.text.length() > 40, "dialogue line shown")
	check(main.board_view.state == main.state and main.tray_view.state == main.state, "views bound to state")
	check(main.info_label.text.contains("UNDO is free"), "info line mentions free undo")
	check(main.goal_progress_label.text.begins_with("TIDE 29 / 49"), "progress label starts at initial tide")
	check(main.goal_progress_label.text.contains("FLOODS 0") and main.goal_progress_label.text.contains("PAR 3"), "progress label shows floods and par")
	check(main.footer_label.text.contains("No ads"), "footer shows no ads")
	check(main.undo_btn.disabled == true, "undo disabled at start")
	check(main.hint_btn.disabled == false, "hint enabled at start")
	check(is_equal_approx(main.board_view.size.x, main.board_view.size.y), "board is square")
	check(is_equal_approx(main.tray_view.size.x, main.board_view.size.x), "tray matches board width")
	check(main.tray_view.position.y > main.board_view.position.y + main.board_view.size.y, "tray sits below board")
	check(main.tray_view.position.y + main.tray_view.size.y <= main.info_label.position.y + 2.0, "info sits below tray")
	check(main.board_view.position.y >= 220.0 and main.board_view.size.x >= 280.0, "board has comfortable size on 360x640")
	check(main.board_view.cell_size() > 30.0, "cell size comfortable")
	for i in range(49):
		var cr: Rect2 = main.board_view.cell_rect(i)
		check(cr.size.x > 20.0 and cr.size.y > 20.0, "cell rect valid %d" % i)
		check(main.board_view.inner_rect().encloses(cr.grow(-0.01)), "cell inside vat inner rect %d" % i)
	check(main.board_view.cell_rect(0).position.x < main.board_view.cell_rect(1).position.x, "cells flow left to right")
	check(main.board_view.cell_rect(0).position.y < main.board_view.cell_rect(7).position.y, "cells flow top to bottom")
	for i in range(5):
		var sr: Rect2 = main.tray_view.slot_rect(i)
		check(main.tray_view.idx_from_pos(sr.get_center()) == i, "tray slot maps to pigment %d" % i)
	check(main.tray_view.idx_from_pos(Vector2(-10, 10)) == -1, "tray outside misses left")
	check(main.tray_view.idx_from_pos(Vector2(9999, 10)) == -1, "tray outside misses right")


func _test_hint_undo_and_deny() -> void:
	main._on_hint_pressed()
	var hinted := int(main.tray_view.hint_color)
	check(hinted == int(main.state.solution_colors[0]), "hint highlights optimal pigment")
	check(main.board_view.hint_color == hinted and main.board_view.hint_anchor == 0, "board hint halo mirrors shelf hint")
	check(main.state.hints_used == 1, "hint counter increments")
	check(main.info_label.text.contains("choose ") and main.info_label.text.contains("next"), "hint info shown")
	check(main.info_label.text.contains("flood"), "hint info states distance")
	main._on_color_picked(hinted)
	check(main.last_result == "flooded", "hinted pigment floods the tide")
	check(main.state.moves == 1 and main.state.turns == 1, "move counted")
	check(main.tray_view.hint_color == -1 and main.board_view.hint_color == -1, "hint clears after flood")
	check(main.board_view.pop_anims.size() > 0, "swallowed cells pop animation queued")
	check(main.board_view.particles.size() > 0, "swallowed cells emit pigment sparks")
	check(main.info_label.text.contains("Swallowed"), "flood info reports swallowed cells")
	check(main.goal_progress_label.text.contains("FLOODS 1"), "progress label updates after move")
	check(main.meta.has_progress(), "progress saved during play")
	check(main.undo_btn.disabled == false, "undo enabled after flood")
	# Same pigment is a free no-op.
	var cur: int = main.state.current_color
	main._on_color_picked(cur)
	check(main.last_result == "same", "same pigment reports same")
	check(main.state.moves == 1, "same pigment costs nothing")
	check(main.board_view.deny_time > 0.0, "same pigment deny flash")
	check(main.info_label.text.contains("already"), "same pigment info shown")
	# Absent pigment is refused for free.
	var absent := -1
	for c in range(5):
		if not main.state.color_present(c):
			absent = c
			break
	if absent >= 0:
		main._on_color_picked(absent)
		check(main.state.moves == 1, "absent pigment costs nothing")
		check(main.info_label.text.contains("No "), "absent pigment info shown")
		check(main.board_view.deny_time > 0.0, "absent pigment deny flash")
	# Free undo restores exact starting tide.
	main._on_undo_pressed()
	check(main.state.moves == 0 and main.state.flooded_count == 29, "undo restores tide")
	check(main.state.history.is_empty(), "undo clears history")
	check(main.last_result == "rewound", "undo sets result")
	check(main.info_label.text.contains("UNDO is free"), "undo info shown")
	check(main.undo_btn.disabled == true, "undo disabled again at start")
	check(main.board_view.pop_anims.is_empty(), "undo clears pop animations")
	main._on_undo_pressed()
	check(main.state.moves == 0, "undo at start is harmless")
	check(main.info_label.text.contains("Nothing to undo yet"), "empty undo message")


func _test_stuck_recovery_flow() -> void:
	var c0 := int(main.state.solution_colors[0])
	main._on_color_picked(c0)
	check(main.state.moves == 1, "flood before stuck")
	main.state.stuck = true
	main._begin_chapter_play()
	check(main.overlay_kind == "stuck", "stuck overlay opens from persisted stuck flag")
	check(_overlay_has_text("THE TIDE WAITS"), "stuck title shown")
	check(_overlay_has_text("UNDO ONE FLOOD"), "stuck offers undo")
	check(_overlay_has_text("RESTART THIS VAT"), "stuck offers restart")
	check(main.hint_btn.disabled == true and main.undo_btn.disabled == true, "game buttons disabled under stuck")
	main._on_stuck_undo()
	check(main.overlay_kind == "", "stuck undo closes overlay")
	check(main.state.stuck == false, "stuck flag cleared by undo")
	check(main.state.moves == 0, "stuck undo wound one flood back")
	check(main.info_label.text.contains("One flood wound back"), "stuck undo info shown")
	main._on_color_picked(c0)
	check(main.state.moves == 1, "flood before stuck restart")
	main.state.stuck = true
	main._begin_chapter_play()
	main._on_stuck_restart()
	check(main.overlay_kind == "", "stuck restart closes overlay")
	check(main.state.stuck == false and main.state.moves == 0 and main.undo_btn.disabled == true, "restart vat resets state and buttons")
	check(main.state.board == main.state.initial_board, "restart restores initial board")
	check(main.info_label.text.contains("The vat is reset"), "restart info shown")


func _solve_vat() -> void:
	var guard := 0
	while not main.state.level_complete and guard < 30:
		var idx: int = main.state.moves
		if idx >= main.state.solution_colors.size():
			break
		main._on_color_picked(int(main.state.solution_colors[idx]))
		guard += 1
	check(main.state.level_complete, "vat solved by optimal flood path")
	main.complete_delay = 0.0
	main._on_level_completed()


func _play_chapter_with_choice(choice_id: String) -> void:
	for li in range(4):
		if main.overlay_kind != "":
			check(false, "unexpected overlay before vat %d" % li)
			return
		_solve_vat()
		var last := li == 3
		if last:
			check(_overlay_has_text("FACE THE CHOICE"), "last vat offers choice")
		main._on_complete_next()
	check(main.overlay_kind == "choice", "choice overlay after chapter")
	main._on_choice(choice_id)
	check(main.overlay_kind == "chapter_outro", "outro after choice")
	main._on_outro_continue()


func _test_chapter_completion_and_print_ending() -> void:
	_solve_vat()
	check(main.overlay_kind == "level_complete", "vat complete overlay opens")
	check(_overlay_has_text("VAT RESTORED · 1 OF 24"), "vat complete counter")
	check(_overlay_has_text("First Tide"), "vat name shown")
	check(_overlay_has_text("CLEAN MIX"), "clean mix celebrated")
	check(_overlay_has_text("NEXT VAT"), "next vat button shown")
	check(main.meta.seen_characters.has("vesper") and main.meta.seen_characters.has("corinne"), "cast met recorded")
	main._on_complete_next()
	check(main.overlay_kind == "", "next vat closes overlay")
	check(main.state.level_index == 1 and main.state.moves == 0, "second vat loaded fresh")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "board unlocked on vat 2")
	check(main.scene_counter_label.text == "VAT 02 / 24", "counter advances")
	check(main.goal_title_label.text == "The Gatehouse Vat", "second vat title shown")
	for b in range(2):
		_solve_vat()
		check(_overlay_has_text("FACE THE CHOICE") == false, "mid chapter still says next")
		main._on_complete_next()
	check(main.state.level_index == 3, "on fourth vat")
	check(main.goal_title_label.text == "The Dyer's Postcard", "fourth vat title")
	_solve_vat()
	check(_overlay_has_text("FACE THE CHOICE"), "last vat offers choice")
	main._on_complete_next()
	check(main.overlay_kind == "choice", "choice overlay opens after chapter")
	check(_overlay_has_text("WHAT WILL YOU DO?"), "choice prompt header")
	check(_overlay_has_text("The Oyster Gate"), "choice names chapter")
	check(_overlay_has_text("PRINT THE FIRST LEAF"), "print choice label shown")
	check(_overlay_has_text("SEAL THE FIRST VAT"), "seal choice label shown")
	check(main.state.chapter_complete and not main.state.choice_made(), "chapter complete awaiting choice")
	main._on_choice("print")
	check(main.overlay_kind == "chapter_outro", "outro opens after choice")
	check(main.state.print_count() == 1, "print choice recorded")
	check(_overlay_has_text("CHAPTER I CLOSES"), "outro header")
	check(_overlay_has_text("Printed the register 1 time so far"), "outro tracks print count")
	main._on_outro_continue()
	check(main.state.chapter_index == 1 and main.state.level_index == 0, "chapter II begins")
	check(main.overlay_kind == "chapter_intro", "chapter II intro opens")
	check(_overlay_has_text("The Madder Shed"), "chapter II named")
	check(_overlay_has_text("12:25 a.m."), "chapter II room/time shown")
	main._on_chapter_begin()
	check(main.chapter_label.text.contains("CHAPTER II"), "header chapter II")
	check(main.chapter_title_label.text == "The Madder Shed", "chapter II title")
	check(main.scene_counter_label.text == "VAT 05 / 24", "counter at vat 5")
	check(main.goal_title_label.text == "Black Rafters", "vat 5 title")
	check(main.scene_view.left_id == "vesper" and main.scene_view.right_id == "lucian", "chapter II cast vesper and lucian")
	# Menu, sub-overlay return path, resume.
	main._on_menu_pressed()
	check(main.overlay_kind == "menu", "menu opens")
	check(_overlay_has_text("PAUSED"), "menu header")
	check(_overlay_has_text("Chapter II · Vat 1 of 4"), "menu chapter position")
	main._on_menu_howto()
	check(main.overlay_kind == "howto", "howto opens from menu")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "howto returns to menu")
	main._on_menu_characters()
	check(main.overlay_kind == "characters", "characters opens from menu")
	check(_overlay_has_text("He arrived from the Trust's London office"), "lucian bio unlocked after chapter I")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "characters returns to menu")
	main._on_menu_settings()
	check(main.overlay_kind == "settings", "settings opens from menu")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "settings returns to menu")
	main._on_resume()
	check(main.overlay_kind == "", "resume closes menu")
	check(main.tray_view.mouse_filter == Control.MOUSE_FILTER_STOP, "resume unlocks pigment shelf")
	# Restart this vat via menu.
	var c0 := int(main.state.solution_colors[0])
	main._on_color_picked(c0)
	check(main.state.moves == 1, "flood before restart vat")
	main._on_menu_pressed()
	main._on_restart_panel()
	check(main.overlay_kind == "" and main.state.moves == 0 and main.state.board == main.state.initial_board, "restart vat resets panel")
	# Restart chapter via menu.
	main._on_color_picked(c0)
	check(main.state.moves == 1, "flood before restart chapter")
	main._on_menu_pressed()
	main._on_restart_chapter()
	check(main.overlay_kind == "chapter_intro", "restart chapter shows intro")
	check(main.state.chapter_index == 1 and main.state.level_index == 0 and main.state.moves == 0, "restart chapter resets vat")
	check(main.state.choices == ["print"], "restart chapter keeps earlier chapters, drops current choice")
	main._on_chapter_begin()
	check(main.overlay_kind == "" and main.board_view.visible and main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "board ready after restart chapter")
	# Save at chapter II via menu title and continue from CTA.
	_solve_vat()
	main._on_complete_next()
	check(main.state.chapter_index == 1 and main.state.level_index == 1, "now on vat 6")
	main._on_menu_pressed()
	main._on_menu_title()
	check(main.screen == "title" and main.overlay_kind == "title", "menu title returns to title")
	check(main._title_cta_text() == "CONTINUE CHAPTER II", "continue CTA names chapter")
	check(_overlay_has_text("NEW GAME"), "new game offered when progress exists")
	main._on_title_primary()
	check(main.screen == "game" and main.overlay_kind == "", "continue resumes directly")
	check(main.state.chapter_index == 1 and main.state.level_index == 1, "resume restores vat 6")
	check(main.tray_view.mouse_filter == Control.MOUSE_FILTER_STOP, "shelf unlocked after resume")
	check(main.scene_counter_label.text == "VAT 06 / 24", "resume counter correct")
	# Finish chapter II with a print choice.
	for b in range(3):
		check(main.overlay_kind == "", "chapter II remaining vat board ready")
		_solve_vat()
		if b == 2:
			check(_overlay_has_text("FACE THE CHOICE"), "chapter II last vat offers choice")
		main._on_complete_next()
	check(main.overlay_kind == "choice", "chapter II choice overlay")
	main._on_choice("print")
	check(main.overlay_kind == "chapter_outro", "chapter II outro")
	main._on_outro_continue()
	check(main.state.chapter_index == 2 and main.overlay_kind == "chapter_intro", "chapter III intro follows")
	main._on_chapter_begin()
	# Play chapters III-V with print choices -> 5 prints total including chapters I-II.
	for ci in range(2, 5):
		_play_chapter_with_choice("print")
		check(main.state.chapter_index == ci + 1 and main.overlay_kind == "chapter_intro", "next chapter intro %d" % ci)
		main._on_chapter_begin()
	# Chapter VI: four vats, then print choice opens the print ending.
	for li in range(4):
		_solve_vat()
		main._on_complete_next()
	check(main.overlay_kind == "choice", "final choice overlay")
	main._on_choice("print")
	check(main.state.ending == "print", "ending computed on final choice")
	check(main.overlay_kind == "chapter_outro", "final outro before ending")
	main._on_outro_continue()
	check(main.overlay_kind == "ending", "ending overlay opens")
	check(_overlay_has_text("PRINT THE VERMILION"), "print ending title shown")
	check(_overlay_has_text("Let the tide be read."), "print ending subtitle shown")
	check(_overlay_has_text("You printed the register 6 times out of 6."), "print count on ending")
	check(_overlay_has_text("One other reading waits beneath the water."), "hint at second ending")
	check(main.meta.has_ending("print"), "print ending recorded in meta")
	check(main.state.clean_count >= 24, "clean mix counter high")
	main._on_ending_title()
	check(main.screen == "title" and main.overlay_kind == "title", "ending returns to title")
	check(main._title_cta_text() == "BEGIN AGAIN", "CTA after ending says begin again")
	main._on_title_primary()
	check(main.state.chapter_index == 0 and main.state.level_index == 0 and main.state.ending == "", "begin again resets story")
	check(main.overlay_kind == "chapter_intro", "begin again opens chapter I intro")
	main._on_chapter_begin()


func _test_full_campaign_seal_ending() -> void:
	for ci in range(6):
		check(main.state.chapter_index == ci and main.overlay_kind == "", "chapter %d board ready" % ci)
		_play_chapter_with_choice("seal")
		if ci < 5:
			check(main.overlay_kind == "chapter_intro", "chapter %d intro follows" % (ci + 1))
			check(_overlay_has_text(str(Data.chapter(ci + 1)["title"])), "chapter %d title shown" % (ci + 1))
			main._on_chapter_begin()
	check(main.overlay_kind == "ending", "seal ending overlay opens")
	check(main.state.ending == "seal" and main.state.print_count() == 0, "seal ending with zero prints")
	check(_overlay_has_text("DROWN THE REGISTER"), "seal ending title shown")
	check(_overlay_has_text("The vats keep what the river knows."), "seal ending subtitle shown")
	check(_overlay_has_text("You printed the register 0 times out of 6."), "seal ending print count")
	check(_overlay_has_text("Both readings discovered."), "both endings acknowledged")
	check(main.meta.has_ending("seal") and main.meta.has_ending("print"), "both endings in meta")
	main._on_ending_title()
	check(main._title_cta_text() == "BEGIN AGAIN", "title after seal ending")
	main._on_open_characters()
	check(main.overlay_kind == "characters", "characters opens at end")
	check(_overlay_has_text("lived below the works in the old cistern"), "ambrose bio unlocked for final roster")
	check(not _overlay_has_text("Not yet met"), "no locked cast entries after full campaign")
	main._on_sub_back()
	check(main.overlay_kind == "title", "characters closes back to title")