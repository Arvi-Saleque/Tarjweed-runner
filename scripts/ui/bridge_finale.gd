extends Control
## BridgeFinale - "সাঁকো বানাও", the little game at the end of a stage.
##
## An elephant calf (stages 1, 3, 5) or a tiger cub (2, 4, 6) waits on one
## bank of a river; the child's hero is on the other. Five letters are said
## one by one; each right pick sends one bamboo plank flying from the pile
## into its place (it lands with a bounce and a puff of dust). A wrong pick
## only wiggles that button and says the letter again: nothing is lost, and
## no button is taken away (so the last one is never a free guess). With
## five planks the hero walks across, and the hero and the calf cross back
## together while everyone cheers.
## Runs while the game is paused (process mode always).

signal finished

const StoryArt = preload("res://scripts/story/story_art.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

const ROUNDS := 5
const CHOICES := 3
const SCENE_RECT := Rect2(Vector2(150, 120), Vector2(1300, 420))

var stage: int = 1

var _root: Control
var _canvas: Control
var _say_label: Label
var _speaker: Button
var _choice_row: HBoxContainer
var _done_button: Button
var _round_ids: Array[String] = []
var _pool: Array[String] = []
var _round: int = 0
var _results: Dictionary = {}
var _busy: bool = false
var _finished: bool = false


class BridgeCanvas extends Control:
	const Art = preload("res://scripts/story/story_art.gd")
	const RIVER_FROM := 0.30
	const RIVER_TO := 0.70
	const ROUNDS_IN_CANVAS := 5
	var animal: String = "elephant"
	var planks: int = 0
	var drop: float = 0.0          # 0..1 for the newest plank falling in
	var hero_x: float = 0.86
	var animal_x: float = 0.14
	var walking: bool = false
	var cheer: bool = false
	var time: float = 0.0

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var s := size.y / 520.0
		Art._sky(self, r, Art.SKY_DAY_TOP, Art.SKY_DAY_LOW)
		Art.sun(self, Vector2(size.x * 0.88, size.y * 0.16), 36.0 * s)
		Art.cloud(self, Vector2(size.x * 0.30, size.y * 0.14), 0.8 * s)
		Art._ground(self, r, 0.50, Art.GRASS)
		# River band between the banks.
		var river := Rect2(Vector2(size.x * RIVER_FROM, size.y * 0.50), Vector2(size.x * (RIVER_TO - RIVER_FROM), size.y * 0.5))
		draw_rect(river, Art.WATER)
		for row in 4:
			var y := river.position.y + (26.0 + 46.0 * float(row)) * s
			var x := river.position.x + fmod(time * 24.0 + 30.0 * float(row), 60.0) * s
			while x < river.end.x - 10.0 * s:
				draw_arc(Vector2(x, y), 12.0 * s, PI + 0.4, TAU - 0.4, 6, Art.WATER_LIGHT, 3.0 * s)
				x += 60.0 * s
		Art.tree(self, Vector2(size.x * 0.08, size.y * 0.56), 0.8 * s)
		Art.tree(self, Vector2(size.x * 0.95, size.y * 0.54), 0.7 * s)
		# Bridge posts and planks.
		var deck_y := size.y * 0.64
		var left := size.x * RIVER_FROM - 10.0 * s
		var right := size.x * RIVER_TO + 10.0 * s
		for px in [left, right]:
			draw_line(Vector2(px, deck_y - 50.0 * s), Vector2(px, deck_y + 30.0 * s), Art.WOOD_DARK, 10.0 * s)
		var plank_w := (right - left) / float(ROUNDS_IN_CANVAS)
		# The bamboo pile on the hero's bank (it shrinks as planks go in).
		var pile := Vector2(size.x * 0.80, deck_y + 34.0 * s)
		for k in maxi(0, ROUNDS_IN_CANVAS - planks):
			draw_rect(Rect2(pile + Vector2(-40.0 * s, -10.0 * s * float(k)), Vector2(80.0 * s, 9.0 * s)), Color("C9A55C").darkened(0.05 * float(k % 2)))
		for i in planks:
			var plank_pos := Vector2(left + plank_w * float(i) + 2.0 * s, deck_y - 8.0 * s)
			if i == planks - 1 and drop < 1.0:
				# Flies in an arc from the pile and lands.
				var from := pile + Vector2(-40.0 * s, -10.0 * s * float(ROUNDS_IN_CANVAS - planks))
				var p := from.lerp(plank_pos, drop)
				p.y -= sin(drop * PI) * 90.0 * s
				plank_pos = p
			var plank := Rect2(plank_pos, Vector2(plank_w - 4.0 * s, 18.0 * s))
			draw_rect(plank, Color("C9A55C"))
			draw_rect(plank, Art.WOOD, false, 2.0 * s)
			if i == planks - 1 and drop > 0.85 and drop < 1.0:
				for k in 5:
					var puff := plank.get_center() + Vector2((-2.0 + float(k)) * 16.0 * s, 10.0 * s)
					draw_circle(puff, (6.0 + 10.0 * (drop - 0.85) * 6.0) * s, Color(0.95, 0.9, 0.8, 0.6))
		if planks > 0:
			var rope_end := left + plank_w * float(planks)
			draw_line(Vector2(left, deck_y - 46.0 * s), Vector2(rope_end, deck_y - 40.0 * s), Art.WOOD_DARK, 3.0 * s)
		var bob := (4.0 * sin(time * 3.0) if not walking else 7.0 * absf(sin(time * 9.0))) * s
		var animal_on_bridge := animal_x > RIVER_FROM - 0.02 and animal_x < RIVER_TO + 0.02
		var animal_y := (deck_y + 6.0 * s) if animal_on_bridge else size.y * 0.67
		if animal == "tiger":
			Art.tiger_cub(self, Vector2(size.x * animal_x, animal_y - 2.0 * s + bob), 0.9 * s, time)
		else:
			Art.elephant(self, Vector2(size.x * animal_x, animal_y + 2.0 * s + bob), 0.85 * s, time)
		var on_bridge := hero_x > RIVER_FROM - 0.02 and hero_x < RIVER_TO + 0.02
		var hero_y := (deck_y + 8.0 * s if on_bridge else size.y * 0.70) - (6.0 * absf(sin(time * 9.0)) * s if walking else 0.0)
		Art.hero(self, Vector2(size.x * hero_x, hero_y), 0.85 * s, time, cheer)
		if cheer:
			Art._confetti(self, r, time)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = KidUI.make_screen(self, Color(0.04, 0.09, 0.05, 0.82))
	resized.connect(func(): KidUI.fit_root(self, _root))
	_pick_letters()
	_build()
	_next_round.call_deferred()


func _pick_letters() -> void:
	if stage >= 1 and stage <= 4:
		for letter_id in ListenManager.get_stage_info(stage).get("letters", []):
			_pool.append(str(letter_id))
	else:
		for entry: Dictionary in ListenManager.get_all_letters():
			_pool.append(str(entry.get("id", "")))
	var shuffled := _pool.duplicate()
	shuffled.shuffle()
	for i in mini(ROUNDS, shuffled.size()):
		_round_ids.append(str(shuffled[i]))
	while _round_ids.size() < ROUNDS and not _pool.is_empty():
		_round_ids.append(_pool[randi() % _pool.size()])


func _build() -> void:
	var animal_name := "বাঘের ছানা" if stage % 2 == 0 else "হাতির ছানা"
	var title := KidUI.make_label("সাঁকো বানাও!", 46, Color("FFF1BF"))
	title.position = Vector2(400, 20)
	title.size = Vector2(800, 60)
	_root.add_child(title)
	var sub := KidUI.make_label("%s নদী পার হতে চায়। শুনে ঠিক অক্ষর ছোঁও, প্রতিবার একটা বাঁশ বসবে।" % animal_name, 26, Color.WHITE)
	sub.position = Vector2(150, 72)
	sub.size = Vector2(1300, 44)
	_root.add_child(sub)

	var frame := Panel.new()
	frame.position = SCENE_RECT.position - Vector2(8, 8)
	frame.size = SCENE_RECT.size + Vector2(16, 16)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 24))
	_root.add_child(frame)

	_canvas = BridgeCanvas.new()
	_canvas.position = SCENE_RECT.position
	_canvas.size = SCENE_RECT.size
	_canvas.clip_contents = true
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.set("animal", "tiger" if stage % 2 == 0 else "elephant")
	_root.add_child(_canvas)

	_say_label = KidUI.make_label("", 30, Color("FFF1BF"))
	_say_label.position = Vector2(150, 556)
	_say_label.size = Vector2(1300, 50)
	_root.add_child(_say_label)

	_speaker = KidUI.make_button("♪ আবার শোনো", 26, Vector2(240, 110))
	_speaker.position = Vector2(150, 640)
	_speaker.pressed.connect(_say_current)
	_root.add_child(_speaker)

	_choice_row = HBoxContainer.new()
	_choice_row.position = Vector2(440, 620)
	_choice_row.size = Vector2(840, 180)
	_choice_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_choice_row.add_theme_constant_override("separation", 30)
	_choice_row.layout_direction = Control.LAYOUT_DIRECTION_RTL
	_root.add_child(_choice_row)

	_done_button = KidUI.make_button("চলো ▶", 38, Vector2(300, 100))
	_done_button.position = Vector2(650, 680)
	_done_button.visible = false
	_done_button.pressed.connect(_finish)
	_root.add_child(_done_button)

	var skip := KidUI.make_button("পরে খেলব", 22, Vector2(170, 60), Color("7C7C72"))
	skip.position = Vector2(1280, 820)
	skip.pressed.connect(_finish)
	_root.add_child(skip)


func _process(delta: float) -> void:
	if _canvas == null:
		return
	_canvas.set("time", float(_canvas.get("time")) + delta)
	_canvas.queue_redraw()


func _next_round() -> void:
	if _round >= _round_ids.size():
		_complete()
		return
	_busy = false
	for child in _choice_row.get_children():
		child.queue_free()
	var answer := _round_ids[_round]
	var options: Array[String] = [answer]
	var others := _pool.duplicate()
	others.shuffle()
	var answer_glyph := str(ListenManager.get_letter(answer).get("letter", ""))
	for other in others:
		if options.size() >= CHOICES:
			break
		var glyph := str(ListenManager.get_letter(str(other)).get("letter", ""))
		if str(other) != answer and glyph != answer_glyph and not options.has(str(other)):
			options.append(str(other))
	if options.size() < CHOICES:
		for entry: Dictionary in ListenManager.get_all_letters():
			var id := str(entry.get("id", ""))
			if options.size() >= CHOICES:
				break
			if not options.has(id) and str(entry.get("letter", "")) != answer_glyph:
				options.append(id)
	options.shuffle()
	for letter_id in options:
		var button := Button.new()
		button.custom_minimum_size = Vector2(220, 170)
		button.focus_mode = Control.FOCUS_NONE
		var style := KidUI.make_style(Color("FFFDF5"), KidUI.COL_PANEL_LINE, 5, 26, 6)
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			button.add_theme_stylebox_override(state, style)
		button.text = str(ListenManager.get_letter(letter_id).get("letter", ""))
		if UITheme.font_arabic:
			button.add_theme_font_override("font", UITheme.font_arabic)
		button.add_theme_font_size_override("font_size", 104)
		for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
			button.add_theme_color_override(color_name, KidUI.COL_DARK_GREEN)
		button.pressed.connect(_on_pick.bind(letter_id, button))
		_choice_row.add_child(button)
	_say_current()


func _say_current() -> void:
	if _round >= _round_ids.size():
		return
	var answer := _round_ids[_round]
	var letter: Dictionary = ListenManager.get_letter(answer)
	if ListenManager.play_letter_sound(answer):
		_say_label.text = "সাঁকো %s / %s · শোনো, কোন অক্ষর?" % [KidUI.bn(_round + 1), KidUI.bn(ROUNDS)]
	else:
		_say_label.text = "সাঁকো %s / %s · খোঁজো: %s" % [KidUI.bn(_round + 1), KidUI.bn(ROUNDS), str(letter.get("bangla", ""))]


func _on_pick(letter_id: String, button: Button) -> void:
	if _busy or _round >= _round_ids.size():
		return
	var answer := _round_ids[_round]
	if letter_id == answer:
		_busy = true
		_add_result(answer, true)
		AudioManager.play_bridge_build()
		_canvas.set("planks", _round + 1)
		_canvas.set("drop", 0.0)
		_say_label.text = HeroProfile.get_praise() + " একটা বাঁশ বসল!"
		var tween := create_tween()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(_canvas, "drop", 1.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_interval(0.7)
		tween.tween_callback(func():
			_round += 1
			_next_round())
	else:
		_add_result(answer, false)
		var wiggle := create_tween()
		wiggle.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		button.pivot_offset = button.size * 0.5
		wiggle.tween_property(button, "rotation", 0.1, 0.07)
		wiggle.tween_property(button, "rotation", -0.1, 0.1)
		wiggle.tween_property(button, "rotation", 0.0, 0.07)
		_say_label.text = "আবার শোনো..."
		_say_current.call_deferred()


func _add_result(letter_id: String, right: bool) -> void:
	var entry: Dictionary = _results.get(letter_id, {"right": 0, "wrong": 0})
	entry["right" if right else "wrong"] = int(entry.get("right" if right else "wrong", 0)) + 1
	_results[letter_id] = entry


func _complete() -> void:
	ListenManager.record_letter_results(_results)
	_results.clear()
	for child in _choice_row.get_children():
		child.queue_free()
	_speaker.visible = false
	var animal_name := "বাঘের ছানা" if stage % 2 == 0 else "হাতির ছানা"
	_say_label.text = "সাঁকো তৈরি! %s আর %s নদী পার হলো!" % [HeroProfile.get_call_name(), animal_name]
	AudioManager.play_coin_sound()
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_callback(func(): _canvas.set("walking", true))
	tween.tween_property(_canvas, "hero_x", 0.24, 2.2).set_trans(Tween.TRANS_SINE)
	# Then the two friends cross back together.
	tween.tween_property(_canvas, "hero_x", 0.86, 2.4).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(_canvas, "animal_x", 0.78, 2.6).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		_canvas.set("walking", false)
		_canvas.set("cheer", true)
		_done_button.visible = true
		KidUI.pop_in(_done_button))


func _finish() -> void:
	if _finished:
		return
	_finished = true
	if not _results.is_empty():
		ListenManager.record_letter_results(_results)
	AudioManager.play_ui_sound(AudioManager.ui_click)
	finished.emit()
	queue_free()
