extends Node
## Pictures, a film and checks of "আমার কায়দা" and "খেলাঘর" (P3 scene 13C).
##   QP_DIR=<folder> QP_WANT=pages|rules|fit|cost|film FAM_LEVEL=low|medium|high
##   godot --path . --resolution 1600x900 res://tests/qaida_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const MyQaida = preload("res://scripts/learning/my_qaida.gd")
const QaidaBook = preload("res://scripts/learning/qaida_book.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")
const PlayCorner = preload("res://scripts/ui/mini_games/play_corner.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

var _page: Control
var _frame: SubViewport
var _passed: int = 0
var _failed: int = 0


func _env(key: String, other: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else other


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GraphicsSettings.set_level(_env("QP_LEVEL", "high"))
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile(_env("QP_HERO", "bd_salwar"), 0, "আয়েশা")
	Tutorial.mark("qaida")
	QaidaBook.force_preview = 1
	for want in _env("QP_WANT", "rules").split(","):
		await call("_" + want)
	if is_instance_valid(_page):
		_page.free()
	await _wait(0.3)
	print("qaida_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(what: String, ok: bool, more: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("CHECK FAIL: ", what, " ", more)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(shot_name: String) -> void:
	if not OS.has_environment("QP_DIR"):
		return
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [OS.get_environment("QP_DIR"), OS.get_environment("QP_TAG"), shot_name])


func _show(node: Control) -> Control:
	if is_instance_valid(_page):
		_page.free()
	_page = node
	(_frame if _frame else get_tree().root).add_child(node)
	return node


func _find(node_name: String) -> Control:
	return _page.find_child(node_name, true, false) as Control


func _press(node_name: String) -> void:
	(_find(node_name) as Button).pressed.emit()


func _back_key() -> void:
	var key := InputEventAction.new()
	key.action = "ui_cancel"
	key.pressed = true
	get_viewport().push_input(key)


func _pages() -> void:
	SaveManager.set_setting(MyQaida.KEY, {})
	_show(MyQaida.new())
	await _wait(1.2)
	await _shot("l1")
	_page.call("_play_row", 1)
	await _wait(0.35)
	await _shot("playing")
	for num in range(2, 8):
		_page.call("_show_lesson", num)
		await _wait(0.4)
		await _shot("l%d" % num)
	for step in [0, 4]:
		MyQaida.set_setting("font", step)
		for num in [1, 2, 4, 6]:
			_page.call("_show_lesson", num)
			await _wait(0.4)
			await _shot("l%d_f%d" % [num, step])
	_page.call("_open_guide")
	await _wait(0.6)
	await _shot("guide")


func _play() -> void:
	_show(PlayCorner.new())
	await _wait(1.6)
	await _shot("play")


# =============================================================================
# The page of the book
# =============================================================================

## The page with its recordings four times as fast: the same steps in less time.
func _quick(more: Dictionary = {}) -> void:
	SaveManager.set_setting(MyQaida.KEY, more)
	_show(MyQaida.new())
	await _wait(0.5)
	(_page.get("_player") as AudioStreamPlayer).pitch_scale = 4.0


func _place(button: Control) -> Rect2:
	return Rect2((button.get_parent() as Control).position + button.position, button.size)


## Every card of the lesson as it stands now against the book's data.
func _look_at_lesson(num: int, step: int) -> void:
	var rows: Array = QaidaBook.rows_of(num)
	var cells: Array = _page.get("_cells")
	var bad: Array[String] = []
	var taken: Array[Rect2] = []
	var area := Rect2(Vector2.ZERO, Vector2(MyQaida.ROWS.size.x, 1.0e6))
	if cells.size() != rows.size():
		bad.append("rows")
	for r in cells.size():
		var data: Array = rows[r]["cells"]
		var line: Array = cells[r]
		if line.size() != data.size():
			bad.append("row %d: cards" % r)
			continue
		var play := _place((line[0] as Control).get_parent().get_node("PlayRow"))
		for c in line.size():
			var card := line[c] as Button
			var text := card.find_child("Text", true, false) as Label
			var here := _place(card)
			if text.text != str(data[c]["text"]) or text.text_direction != Control.TEXT_DIRECTION_RTL or text.get_theme_font("font") != UITheme.font_arabic:
				bad.append("row %d card %d: text" % [r, c])
			if c > 0:
				var before := _place(line[c - 1])
				if not (here.end.x <= before.position.x or here.position.y >= before.end.y):
					bad.append("row %d card %d: not right to left" % [r, c])
			if play.position.x < here.end.x or not area.encloses(here):
				bad.append("row %d card %d: its button is not on the right" % [r, c])
			var big := text.get_theme_font_size("font_size")
			var ink: Rect2 = LessonCard.ink_of(text.get_theme_font("font"), text.text, big)
			var from := (text.size.x - text.get_theme_font("font").get_string_size(text.text, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x) * 0.5
			ink.position += text.position + Vector2(from, 0)
			if not Rect2(Vector2.ZERO, card.size).encloses(ink):
				bad.append("row %d card %d: cut %s of %s" % [r, c, ink, card.size])
			for other in taken:
				if other.intersects(here):
					bad.append("row %d card %d: lies on another" % [r, c])
			taken.append(here)
	_check("lesson %d, size %d: every card whole, right to left" % [num, step], bad.is_empty(), bad.slice(0, 4))


func _rules() -> void:
	await _quick()
	for info: Dictionary in QaidaBook.LESSONS:
		var button := _find("Lesson_%d" % int(info["num"]))
		_check("list: lesson %d with its name" % int(info["num"]), button != null and _text(button).contains("সবক %s" % KidUI.bn(int(info["num"]))) and _text(button).contains(str(info["bn"])))
	for step in 5:
		MyQaida.set_setting("font", step)
		for num in range(1, 8):
			_page.call("_show_lesson", num)
			_look_at_lesson(num, step)
	# One card, one row, once, three and seven times.
	await _quick({"last": {"lesson": 1, "row": 0}})
	var heard := await _listen(func() -> void: ((_page.get("_cells") as Array)[0][2] as Button).pressed.emit())
	_check("sound: a card is heard once", heard == ["0.2"], heard)
	heard = await _listen(func() -> void: _row_button(1).pressed.emit())
	_check("sound: a row from right to left, one by one", heard == ["1.0", "1.1", "1.2", "1.3", "1.4"], heard)
	for n: int in [3, 7]:
		_press("Pick_%d" % n)
		heard = await _listen(func() -> void: ((_page.get("_cells") as Array)[0][0] as Button).pressed.emit())
		_check("sound: %d times" % n, heard.size() == n and int(MyQaida.setting("repeat", 1)) == n, heard)
	# Pause, go on, stop.
	_row_button(2).pressed.emit()
	await _wait(0.12)
	_row_button(2).pressed.emit()
	var lit: Variant = _page.get("_lit")
	var player := _page.get("_player") as AudioStreamPlayer
	await _wait(1.2)
	_check("pause: it waits on the same card", lit != null and _page.get("_lit") == lit and player.stream_paused and bool(_page.get("_sounding")))
	_press("Pause")
	await _wait(0.9)
	_check("pause: it goes on", _page.get("_lit") != lit or not player.stream_paused)
	_press("Stop")
	await _wait(0.1)
	_check("stop: silent, nothing lit", _silent())
	_check("stop: the round buttons rest", (_find("Pause") as Button).disabled and (_find("Stop") as Button).disabled)
	# Many quick taps: only the last one is heard, never two.
	_press("Pick_1")
	var most := 0
	for i in 24:
		if i % 5 == 4:
			_row_button(i % 6).pressed.emit()
		else:
			((_page.get("_cells") as Array)[i % 6][(i * 3) % 5] as Button).pressed.emit()
		await get_tree().process_frame
		var gold := 0
		for row: Array in _page.get("_cells"):
			for card: Button in row:
				gold += 1 if (card.get("face") as Control).modulate != Color.WHITE else 0
		most = maxi(most, gold)
	heard = await _listen(func() -> void: ((_page.get("_cells") as Array)[3][3] as Button).pressed.emit())
	_check("taps: never two cards at once, the last one is heard", most == 1 and heard == ["3.3"], [most, heard])
	# Another lesson, another size, the guide: the sound stops.
	for what: Array in [["Lesson_2", "another lesson"], ["FontUp", "a larger letter"], ["Guide", "the guide"]]:
		_row_button(0).pressed.emit()
		await _wait(0.1)
		_press(what[0])
		await _wait(0.05)
		_check("stop: %s" % what[1], _silent())
	await _wait(0.3)
	# The guide, and the teacher's mark behind the gate.
	var guide := _page.get_node("QaidaGuide")
	_check("guide: tells the lesson", _text(guide).contains("সবক ২") and _text(guide).contains("মুরাক্কাবাত"))
	for on in [true, false]:
		(guide.find_child("Verify", true, false) as Button).pressed.emit()
		await get_tree().process_frame
		_check("guide: the mark asks a grown-up first", guide.get_node_or_null("Gate") != null and MyQaida.is_verified(2) != on)
		guide.get_node("Gate").emit_signal("passed")
		guide.get_node("Gate").free()
		_check("guide: marked %s" % on, MyQaida.is_verified(2) == on and (_find("LessonState") as Label).text.contains("শুনেছেন") == on)
	guide.free()
	# Lessons that are not there yet.
	_press("Lesson_9")
	await _wait(0.1)
	_check("list: a lesson still in the making opens nothing", int(_page.get("lesson")) == 2 and (_find("Toast") as Label).visible)
	# Colours on and off.
	_press("Colour")
	await _wait(0.1)
	var one := ((_page.get("_cells") as Array)[0][0] as Button).find_child("Text", true, false) as Label
	_check("colour: plain black", one.get_theme_color("font_color") == MyQaida.PLAIN and not bool(MyQaida.setting("colour", true)))
	_press("Colour")
	_check("colour: back again", one.get_theme_color("font_color") == MyQaida.CELL_COLORS[0])
	# The place is kept: the row heard last, or the one the child has read on to.
	(_page.get("_cells") as Array)[2][0].pressed.emit()
	(_page.get("_scroll") as ScrollContainer).scroll_vertical = 2000
	await _wait(0.1)
	var top := int(_page.call("_top_row"))
	_back_key()
	await _wait(0.4)
	_check("back: closes it", not is_instance_valid(_page))
	_check("place: kept", top > 2 and int((MyQaida.setting("last", {}) as Dictionary)["row"]) == top, [top, MyQaida.setting("last", {})])
	_show(MyQaida.new())
	await _wait(0.4)
	_check("place: opened there again", int(_page.get("lesson")) == 2 and absi(int(_page.call("_top_row")) - top) <= 1)
	# What an older version of the game has saved.
	for old: Array in [[1, 1], [3, 3], [5, 7], [7, 7]]:
		SaveManager.set_setting(MyQaida.KEY, {"repeat": old[0], "font": 3, "colour": false, "last": {"lesson": 1, "row": 4}, "verified": {"1": 3}})
		_show(MyQaida.new())
		await _wait(0.1)
		_check("old save: %d times" % old[0], MyQaida.repeats() == int(old[1]) and MyQaida.is_verified(1) and int(_page.get("lesson")) == 1)
	# For children (no previews): what the teacher has not signed off stays shut.
	QaidaBook.force_preview = 0
	SaveManager.set_setting(MyQaida.KEY, {"last": {"lesson": 5, "row": 1}})
	_show(MyQaida.new())
	await _wait(0.3)
	_check("children: opens at lesson 1", int(_page.get("lesson")) == 1)
	_press("Lesson_4")
	await _wait(0.1)
	_check("children: an unsigned lesson stays shut", int(_page.get("lesson")) == 1 and (_find("Toast") as Label).visible)
	QaidaBook.force_preview = 1
	# Closed in the middle of a row.
	_row_button(0).pressed.emit()
	await _wait(0.2)
	_press("Close")
	await _wait(0.5)
	_check("close: also while a row is heard", not is_instance_valid(_page))
	await _playroom()


func _row_button(r: int) -> Button:
	return _page.get("_rows_box").get_node("Row_%d/PlayRow" % r) as Button


func _silent() -> bool:
	return not (_page.get("_player") as AudioStreamPlayer).playing and _page.get("_lit") == null and not (_page.get("_glow") as Control).visible and int(_page.get("_playing_row")) == -1


## Which cards become golden, in order, until it is quiet.
func _listen(start: Callable) -> Array[String]:
	var out: Array[String] = []
	start.call()
	var last: Variant = null
	var until := Time.get_ticks_msec() + 30000
	while bool(_page.get("_sounding")) and Time.get_ticks_msec() < until:
		var lit: Variant = _page.get("_lit")
		if lit != last and lit != null:
			out.append("%s.%s" % [str((lit as Node).get_parent().name).trim_prefix("Row_"), str((lit as Node).name).trim_prefix("Cell_")])
		last = lit
		await get_tree().process_frame
	return out


func _text(node: Node) -> String:
	var out := ""
	for label: Label in node.find_children("*", "Label", true, false):
		if not label.is_queued_for_deletion():
			out += label.text + "\n"
	return out


# =============================================================================
# The playroom
# =============================================================================

func _playroom() -> void:
	_show(PlayCorner.new())
	await _wait(0.6)
	_check("play: four cards", _page.find_children("Game_*", "Button", true, false).size() == 4)
	for i in 4:
		var info: Dictionary = PlayCorner.GAMES[i]
		_press("Game_%s" % info["id"])
		_press("Game_%s" % PlayCorner.GAMES[(i + 1) % 4]["id"])   # (a second finger)
		await _wait(0.7)
		var game := _page.get("_game") as Control
		_check("play: %s opens, alone" % info["id"], game != null and game.get_script() == info["script"] and str(game.get("game_title")) == str(info["name"]) and _page.find_children("Game", "Control", false, false).size() == 1)
		_check("play: %s: the page is put away" % info["id"], not (_page.get("_root") as Control).visible)
		if i % 2 == 0:
			_back_key()
		else:
			game.call("_close")
		await _wait(0.6)
		_check("play: %s closes to the playroom" % info["id"], is_instance_valid(_page) and _page.get("_game") == null and (_page.get("_root") as Control).visible and (_page.get("_field") as Control).visible)
	_back_key()
	await _wait(0.4)
	_check("play: Back goes home", not is_instance_valid(_page))


func _fit() -> void:
	_frame = SubViewport.new()
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_frame)
	for box: Vector2i in [Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)]:
		_frame.size = box
		SaveManager.set_setting(MyQaida.KEY, {})
		_show(MyQaida.new())
		await _wait(1.0)
		await _shot("fit_qaida_%dx%d" % [box.x, box.y])
		for num in range(1, 8):
			_page.call("_show_lesson", num)
			await _wait(0.1)
			_look_over("%s lesson %d" % [box, num])
			_page.call("_open_guide")
			await _wait(0.4)
			_look_over("%s guide %d" % [box, num])
			_page.get_node("QaidaGuide").free()
		_show(PlayCorner.new())
		await _wait(1.0)
		_look_over("%s play" % box)
		await _shot("fit_play_%dx%d" % [box.x, box.y])


func _look_over(where: String) -> void:
	var screen := Rect2(Vector2.ZERO, _frame.size).grow(1.0)
	var bad: Array[String] = []
	for label: Label in _page.find_children("*", "Label", true, false):
		if not label.is_visible_in_tree() or label.text.is_empty() or label.is_queued_for_deletion():
			continue
		var scrolled := false
		var up: Node = label
		while up and up != _page:
			scrolled = scrolled or up is ScrollContainer
			up = up.get_parent()
		if not scrolled and not screen.encloses(label.get_global_rect()):
			bad.append("off the screen: " + label.text)
		if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
			if label.get_theme_font("font").get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x > label.size.x + 2.0:
				bad.append("too wide: " + label.text)
		elif label.get_minimum_size().y > maxf(label.custom_minimum_size.y, label.size.y) + 14.0 or label.get_line_count() * label.get_theme_font_size("font_size") * 1.25 > maxf(label.custom_minimum_size.y, label.size.y) + 14.0:
			bad.append("too tall: " + label.text)
	_check(where, bad.is_empty(), bad)


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	for one: Array in [["lesson 1", 1], ["lesson 5", 5], ["play", 0]]:
		SaveManager.set_setting(MyQaida.KEY, {"last": {"lesson": one[1], "row": 0}})
		var start := Time.get_ticks_msec()
		_show(MyQaida.new() if int(one[1]) > 0 else PlayCorner.new())
		await RenderingServer.frame_post_draw
		print("OPEN %s %d ms" % [one[0], Time.get_ticks_msec() - start])
		await _wait(1.8)
		var times: Array[float] = []
		var last := Time.get_ticks_usec()
		while times.size() < 600:
			await get_tree().process_frame
			times.append((Time.get_ticks_usec() - last) / 1000.0)
			last = Time.get_ticks_usec()
		times.sort()
		print("COST %-8s draws %3d tris %6d median %.2f p95 %.2f ms textures %3.0f MB" % [one[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), times[300], times[570], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])
		if int(one[1]) > 0:
			start = Time.get_ticks_usec()
			_page.call("_show_lesson", 5)
			print("CHANGE to lesson 5: %.1f ms" % ((Time.get_ticks_usec() - start) / 1000.0))


# =============================================================================
# The film
# =============================================================================

var _finger: Control


class Finger extends Control:
	var down: float = 0.0
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 34.0 - 8.0 * down, Color(1, 1, 1, 0.55), true, -1.0, true)
		draw_arc(Vector2.ZERO, 34.0 - 8.0 * down, 0.0, TAU, 32, Color(0.05, 0.3, 0.2, 0.9), 4.0, true)


func _touch(node_name: String, wait: float) -> void:
	var button := _find(node_name)
	if button == null:
		print("CHECK FAIL: film: no ", node_name)
		return
	await _tap(button, wait)


func _tap(button: Button, wait: float) -> void:
	var go := create_tween()
	go.tween_property(_finger, "position", button.get_global_rect().get_center(), 0.5).set_trans(Tween.TRANS_SINE)
	await go.finished
	_finger.set("down", 1.0)
	button.button_down.emit()
	await _wait(0.1)
	button.button_up.emit()
	button.pressed.emit()
	_finger.set("down", 0.0)
	await _wait(wait)


func _begin_film(at: Vector2) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_finger = Finger.new()
	_finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finger.position = at
	layer.add_child(_finger)
	return layer


## Reading: a card, a row, pause, a repeat, another lesson, larger letters.
func _film() -> void:
	SaveManager.set_setting(MyQaida.KEY, {})
	var layer := _begin_film(Vector2(900, 800))
	_show(MyQaida.new())
	await _wait(4.2)
	var cells := func(r: int, c: int) -> Control: return (_page.get("_cells") as Array)[r][c]
	await _tap(cells.call(0, 0), 1.6)
	await _tap(cells.call(0, 3), 1.6)
	await _tap(_row_button(1), 3.0)
	await _touch("Pause", 1.4)
	await _touch("Pause", 5.0)
	await _touch("Pick_3", 0.6)
	await _tap(cells.call(2, 1), 5.0)
	await _touch("Pick_1", 0.6)
	await _touch("Lesson_2", 1.6)
	await _tap(cells.call(1, 4), 3.4)
	await _touch("FontUp", 1.2)
	await _touch("FontUp", 1.4)
	await _touch("FontDown", 0.7)
	await _touch("FontDown", 1.0)
	await _touch("Colour", 1.4)
	await _touch("Colour", 1.0)
	for num in [4, 6]:
		await _touch("Lesson_%d" % num, 2.4)
	await _touch("Guide", 3.4)
	layer.queue_free()


## The four games, in and out.
func _film2() -> void:
	AudioManager.start_menu_music(0.5)
	for id in ["firefly_catch", "boat_race", "butterfly_catch", "letter_trace", "firefly", "butterfly", "trace"]:
		Tutorial.mark("game_" + id)
	var layer := _begin_film(Vector2(900, 800))
	_show(PlayCorner.new())
	await _wait(3.0)
	for info: Dictionary in PlayCorner.GAMES:
		await _touch("Game_%s" % info["id"], 5.4)
		_page.get("_game").call("_close")
		await _wait(1.3)
	layer.queue_free()
