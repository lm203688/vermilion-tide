extends SceneTree
## Deterministic screenshot lane for README, store pages and visual QA.
## Run: DECK_CAPTURE=1 DECK_SHOT_DIR=... xvfb-run -a godot --path . --resolution 720x1280 --rendering-driver opengl3 -s res://scripts/capture_shots.gd

var main: Node
var out_dir := ""
var anim := 0.0


func _initialize() -> void:
	OS.set_environment("DECK_CAPTURE", "1")
	out_dir = OS.get_environment("DECK_SHOT_DIR")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://shots")
	DirAccess.make_dir_recursive_absolute(out_dir)
	_capture.call_deferred()


func _freeze_views() -> void:
	main.backdrop.set_process(false)
	main.scene_view.set_process(false)
	main.board_view.set_process(false)
	main.tray_view.set_process(false)


func _tick_views() -> void:
	anim += 0.7
	if main.backdrop != null:
		main.backdrop.anim_time = anim * 0.6
		main.backdrop.queue_redraw()
	if main.scene_view != null:
		main.scene_view.anim_time = anim
		main.scene_view.queue_redraw()
	if main.board_view != null:
		main.board_view.anim_time = anim
		main.board_view.queue_redraw()
	if main.tray_view != null:
		main.tray_view.anim_time = anim
		main.tray_view.queue_redraw()


func _snap(file_name: String) -> void:
	_tick_views()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	var path := out_dir.path_join(file_name)
	var err := img.save_png(path)
	print("SHOT ", path, " ", img.get_size(), " err=", err)


func _reset_fx() -> void:
	main.board_view.clear_hint()
	main.board_view.hover_cell = -1
	main.board_view.deny_time = 0.0
	main.board_view.particles.clear()
	main.board_view.pop_anims.clear()
	if main.tray_view != null:
		main.tray_view.clear_hint()
		main.tray_view.hover_idx = -1
	main.complete_delay = 0.0


func _apply_hint_steps(steps: int) -> void:
	for _k in range(steps):
		if main.state.level_complete or main.state.chapter_complete:
			break
		var ci := int(main.state.find_hint().get("color", -1))
		if ci < 0:
			break
		main._on_color_picked(ci)
		await create_timer(0.015).timeout
		main.board_view.particles.clear()
		main.board_view.pop_anims.clear()
	main.complete_delay = 0.0


func _open_chapter_board(ci: int, li: int = 0) -> void:
	main.complete_delay = 0.0
	main.overlay_kind = ""
	main._clear_overlay()
	main.screen = "game"
	main.state.start_level(ci, li)
	main._set_gameplay_visible(true)
	main._board_enable()
	main._refresh_game_ui()
	_reset_fx()
	main._set_info(main._default_info())


func _solve_current_vat() -> void:
	var safety := 0
	while not main.state.level_complete and safety < 30:
		var idx: int = main.state.moves
		if idx >= main.state.solution_colors.size():
			break
		main._on_color_picked(int(main.state.solution_colors[idx]))
		await create_timer(0.012).timeout
		main.board_view.particles.clear()
		main.board_view.pop_anims.clear()
		safety += 1
	main.complete_delay = 0.0
	if main.state.level_complete:
		if main.overlay_kind != "level_complete":
			main._on_level_completed()
	else:
		print("CAPTURE_SOLVE_INCOMPLETE vat=", main.state.current_level_number(), " flooded=", main.state.flooded_count)


func _capture() -> void:
	var cap_save := "user://vermilion_tide_capture_save.json"
	if FileAccess.file_exists(cap_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cap_save))
	main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.25).timeout
	_freeze_views()
	main.backdrop.anim_time = 2.0
	main.scene_view.anim_time = 2.0
	main.board_view.anim_time = 2.0
	main.tray_view.anim_time = 2.0

	await _snap("01-title.png")

	main._on_open_howto()
	await _snap("02-howto.png")
	main._on_sub_back()

	# Campaign roster as seen late in the story, all four lives unlocked.
	for cid in ["vesper", "ambrose", "corinne", "lucian"]:
		main.meta.mark_character(cid)
	main._on_open_characters()
	await _snap("03-characters.png")
	main._on_sub_back()

	main._on_open_settings()
	await _snap("04-settings.png")
	main._on_sub_back()

	main._on_title_primary()
	await _snap("05-ch1-intro.png")

	main._on_chapter_begin()
	await _apply_hint_steps(1)
	await _snap("06-ch1-board.png")

	main._on_hint_pressed()
	await _snap("07-ch1-hint.png")

	var hinted := int(main.tray_view.hint_color)
	if hinted < 0:
		hinted = int(main.state.find_hint().get("color", 0))
	main._on_color_picked(hinted)
	main.complete_delay = 0.0
	for anim_item in main.board_view.pop_anims:
		anim_item["age"] = 0.14
	for p in main.board_view.particles:
		p["pos"] = p["pos"] + p["vel"] * 0.12
		p["life"] = float(p["life"]) * 0.6
	await _snap("08-flood-swallow.png")

	await _solve_current_vat()
	await _snap("09-vat-restored.png")
	main._on_complete_next()
	for _p in range(3):
		await _solve_current_vat()
		main._on_complete_next()
	await _snap("10-ch1-choice.png")

	main._on_choice("print")
	await _snap("11-ch1-outro.png")
	main._on_outro_continue()
	main._on_chapter_begin()

	# Chapter II: The Madder Shed.
	_open_chapter_board(1, 1)
	await _apply_hint_steps(2)
	main._on_hint_pressed()
	await _snap("12-ch2-madder-shed.png")

	# Chapter III: The Drying Lofts.
	_open_chapter_board(2, 2)
	await _apply_hint_steps(3)
	main._on_hint_pressed()
	await _snap("13-ch3-drying-lofts.png")

	# Chapter IV: The Colour Vault — Ambrose's ledgers.
	_open_chapter_board(3, 2)
	await _apply_hint_steps(3)
	main._on_hint_pressed()
	await _snap("14-ch4-colour-vault.png")

	# Chapter V: The Cistern — seven years below the works.
	_open_chapter_board(4, 1)
	await _apply_hint_steps(4)
	main._on_hint_pressed()
	await _snap("15-ch5-cistern.png")

	# Chapter VI: The Vermilion Tide, final vat mid-flood.
	_open_chapter_board(5, 3)
	await _apply_hint_steps(4)
	main._on_hint_pressed()
	await _snap("16-ch6-vermilion-tide.png")

	main.overlay_kind = ""
	main._clear_overlay()
	main.screen = "game"
	main._set_gameplay_visible(true)
	main.state.chapter_index = 5
	main.state.level_index = 3
	main.state.chapter_complete = true
	main.state.choices = ["print", "print", "seal", "print", "print", "print"]
	main.state.ending = "print"
	main.meta.mark_ending("print")
	main._refresh_game_ui()
	main._open_overlay("ending")
	await _snap("17-ending-print.png")

	if FileAccess.file_exists(cap_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cap_save))
	main.queue_free()
	await process_frame
	quit(0)