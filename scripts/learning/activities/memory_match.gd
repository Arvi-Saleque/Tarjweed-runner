extends "res://scripts/ui/mini_games/mini_game.gd"
## জোড়া মেলাও (memory matching) - cards lie face down. Half of them are
## sound cards (a speaker: turning one plays its letter), half are letter
## cards. The child turns two at a time and finds which sound goes with
## which letter. A matched pair stays open with a gold rim; two that don't
## match turn back after a moment. No clock, no limit on turns. Doel points
## at the partner card when help is asked for.
## Counts as practice (Mastery), since luck plays a part in memory games.

const StoryArt = preload("res://scripts/story/story_art.gd")
## (Smaller when there are three rows.)
var card_size := Vector2(168, 206)

class CardArt extends Control:
	var letter: String = ""
	var is_sound: bool = false
	## হরফের পরিবার: the "sound" card shows the plain letter (it still plays
	## its name), its partner one of the letter's shapes.
	var plain_card: bool = false
	var face: float = 0.0     # 0 back, 1 front
	var matched: bool = false
	var t: float = 0.0
	var sparkle_t: float = 9.0

	func _process(delta: float) -> void:
		t += delta
		sparkle_t += delta
		queue_redraw()

	func _draw() -> void:
		var showing_front := face >= 0.5
		var w := size.x * absf(face * 2.0 - 1.0)
		var rect := Rect2(Vector2((size.x - w) * 0.5, 0), Vector2(w, size.y))
		var box := StyleBoxFlat.new()
		box.set_corner_radius_all(18)
		box.shadow_color = Color(0, 0, 0, 0.22)
		box.shadow_size = 6
		box.shadow_offset = Vector2(0, 4)
		if showing_front:
			box.bg_color = Color("FFFDF3")
			box.border_color = Color("FFBE32") if matched else Color("E0A326")
			box.set_border_width_all(9 if matched else 5)
			draw_style_box(box, rect)
			if matched and sparkle_t < 1.2:
				var f := sparkle_t / 1.2
				for k in 10:
					var a := TAU * float(k) / 10.0
					draw_circle(size * 0.5 + Vector2(cos(a), sin(a)) * (60.0 + 70.0 * f), 7.0 * (1.0 - f), Color(1, 0.85, 0.3, 1.0 - f))
			if w > size.x * 0.6:
				var c := rect.get_center()
				if is_sound and plain_card:
					StoryArt.letter_glyph(self, letter, c + Vector2(0, -6), 104.0 * size.y / 206.0, Color("168FD5"))
					draw_arc(rect.position + Vector2(rect.size.x - 30, 30), 12.0, -0.8, 0.8, 8, Color("168FD5", 0.8), 4.0)
				elif is_sound:
					# A speaker with sound waves.
					draw_rect(Rect2(c + Vector2(-34, -16), Vector2(22, 32)), Color("168FD5"))
					draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -16), c + Vector2(14, -36), c + Vector2(14, 36), c + Vector2(-12, 16)]), Color("168FD5"))
					for k in 3:
						draw_arc(c + Vector2(18, 0), 16.0 + 14.0 * k, -0.7, 0.7, 8, Color("168FD5", 0.7), 4.0)
				else:
					StoryArt.letter_glyph(self, letter, c + Vector2(0, -6), 104.0 * size.y / 206.0, Color("103D30"))
		else:
			box.bg_color = Color("0B7A54")
			box.border_color = Color("F0B32C")
			box.set_border_width_all(6)
			draw_style_box(box, rect)
			# A little alpona flower pattern on the back.
			if w > size.x * 0.3:
				var cc := rect.get_center()
				for k in 8:
					var a := TAU * float(k) / 8.0
					draw_circle(cc + Vector2(cos(a), sin(a)) * 46.0 * (w / size.x), 9.0 * (w / size.x), Color(1, 1, 1, 0.25))
			if w > size.x * 0.5:
				StoryArt.doel(self, rect.get_center(), 0.55, "happy", t)


var _cards: Array[Button] = []
var _card_ids: Array[String] = []
var _arts: Array[CardArt] = []
var _open: Array[int] = []
var _busy: bool = false
var _pairs_left: int = 0
var _mismatches: int = 0
var _last_sound: String = ""
## হরফের পরিবার (World 2): match each plain letter with one of its shapes.
var family: bool = false


func _ready() -> void:
	family = activity_id == "family"
	if family:
		if game_title.is_empty():
			game_title = "হরফের পরিবার"
		var shapes: Array[String] = []
		for id in pool_override:
			var base := ListenManager.base_id(id)
			shapes.append(id if id.contains("@") else ListenManager.form_item(base, "initial" if ListenManager.is_connector(base) else "final"))
		pool_override = shapes
	if game_title.is_empty():
		game_title = "জোড়া মেলাও"
	skill = Mastery.SKILL_PRACTICE
	super._ready()


func _build_scene() -> void:
	# The cards lie on a woven mat (shital pati) in the courtyard; the child sits by.
	var here := _place_stage("yard")
	_stand_child(here)
	var mat := Panel.new()
	var weave := StyleBoxTexture.new()   # tools/blender/games/sign.py
	weave.texture = preload("res://assets/premium/games/T_Mat.png")
	weave.set_expand_margin_all(12.0)
	mat.add_theme_stylebox_override("panel", weave)
	mat.position = Vector2(270, 326)
	mat.size = Vector2(1060, 552)
	mat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(mat)


func _build_header() -> void:
	super._build_header()
	_seat_doel.call_deferred(_scene3d, Vector2(130, 800), 3.2)


func rounds_played() -> int:
	return rounds_total - _pairs_left


## The board is one long round: it ends when every pair is found.
func _next_round() -> void:
	if not is_inside_tree():
		return
	if _round == 0:
		_round = 1
		_deal()
		_round_started = _clock
		return
	if _pairs_left <= 0:
		# Stars stay gentle: only turns beyond one wrong try per pair count.
		_mistakes = maxi(0, _mismatches - rounds_total)
		_finish()


func _deal() -> void:
	for card in _cards:
		card.queue_free()
	_cards.clear()
	_card_ids.clear()
	_arts.clear()
	_open.clear()
	_mismatches = 0
	var pairs: int = mini(AgePreset.memory_pairs(), _pool.size())
	pairs = maxi(2, pairs)
	rounds_total = pairs
	var picked: Array[String] = []
	var guard := 0
	while picked.size() < pairs and picked.size() < _pool.size() and guard < 60:
		guard += 1
		var id := Mastery.pick(_pool, picked)
		if not picked.has(id) and not _same_letter(id, picked):
			picked.append(id)
		else:
			for other in _pool:
				if not picked.has(other) and not _same_letter(other, picked):
					picked.append(other)
					break
	_pairs_left = picked.size()
	rounds_total = _pairs_left
	var deck: Array = []
	for id in picked:
		deck.append([id, true])
		deck.append([id, false])
	deck.shuffle()
	var cols: int = int(ceil(float(deck.size()) / 2.0)) if deck.size() <= 8 else int(ceil(float(deck.size()) / 3.0))
	var rows: int = int(ceil(float(deck.size()) / float(cols)))
	var gap := Vector2(28, 26) if rows < 3 else Vector2(22, 16)
	card_size = Vector2(168, 206) if rows < 3 else Vector2(136, 160)
	var total := Vector2(float(cols) * card_size.x + float(cols - 1) * gap.x, float(rows) * card_size.y + float(rows - 1) * gap.y)
	var start := Vector2(800, 602) - total * 0.5
	for i in deck.size():
		var card := Button.new()
		card.flat = true
		card.focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			card.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		card.size = card_size
		card.position = start + Vector2(float(i % cols) * (card_size.x + gap.x), float(i / cols) * (card_size.y + gap.y))
		var art := CardArt.new()
		art.size = card_size
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.letter = letter_text(str(deck[i][0]))
		art.is_sound = bool(deck[i][1])
		if family and art.is_sound:
			art.plain_card = true
			art.letter = letter_text(ListenManager.base_id(str(deck[i][0])))
		card.add_child(art)
		card.pressed.connect(_on_card.bind(i))
		_root.add_child(card)
		_root.move_child(card, 2 + i)
		_cards.append(card)
		_card_ids.append(str(deck[i][0]))
		_arts.append(art)


## Two shapes of one letter never share a board (their plain cards would
## look the same).
func _same_letter(id: String, picked: Array[String]) -> bool:
	for other in picked:
		if ListenManager.base_id(other) == ListenManager.base_id(id):
			return true
	return false


## A card turns over: it lifts a little, turns (the art squeezes through
## its edge) and settles back down.
func _flip(index: int, to_front: bool) -> void:
	var card := _cards[index]
	card.pivot_offset = card_size * 0.5
	var tween := create_tween()
	tween.tween_property(card, "scale", Vector2(1.08, 1.08), 0.08)
	tween.parallel().tween_property(card, "position:y", card.position.y - 10.0, 0.08)
	tween.tween_property(_arts[index], "face", 1.0 if to_front else 0.0, 0.26).set_trans(Tween.TRANS_SINE)
	tween.tween_property(card, "scale", Vector2.ONE, 0.1)
	tween.parallel().tween_property(card, "position:y", card.position.y, 0.1)


## A found pair hops together and gets a ring of sparkles.
func _celebrate_pair(a: int, b: int) -> void:
	get_tree().create_timer(0.42).timeout.connect(_joy_at.bind((_cards[a].position + _cards[b].position + card_size) * 0.5))
	for i in [a, b]:
		var card := _cards[i]
		var hop := create_tween()
		hop.tween_interval(0.3)
		hop.tween_property(card, "position:y", card.position.y - 34.0, 0.16).set_ease(Tween.EASE_OUT)
		hop.tween_property(card, "position:y", card.position.y, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		_arts[i].sparkle_t = 0.0


func _on_card(index: int) -> void:
	if _busy or _open.has(index) or _arts[index].matched:
		return
	_flip(index, true)
	_open.append(index)
	if _arts[index].is_sound:
		_last_sound = _card_ids[index]
		ListenManager.play_letter_sound(_card_ids[index])
	else:
		AudioManager.play_ui_sound(AudioManager.ui_click)
	if _open.size() == 1:
		# Doel's help points at this card's partner.
		_current = {"correct": _card_ids[index], "choices": []}
		_round_locked = false
		return
	var a := _open[0]
	var b := _open[1]
	_busy = true
	var same := _card_ids[a] == _card_ids[b] and _arts[a].is_sound != _arts[b].is_sound
	if same:
		_arts[a].matched = true
		_arts[b].matched = true
		_celebrate_pair(a, b)
		_pairs_left -= 1
		_count(_card_ids[a], true)
		Mastery.record(_card_ids[a], Mastery.SKILL_PRACTICE, true, _round_hinted)
		AudioManager.play_coin_sound()
		_doel.call("go_home")
		_round_hinted = false
		_help_offered = false
		_round_started = _clock
		_open.clear()
		_busy = false
		_current = {}
		if _pairs_left <= 0:
			_round_locked = true
			get_tree().create_timer(0.9).timeout.connect(_next_round)
		return
	_mismatches += 1
	if _child3d:
		_scene3d.call("act", _child3d, "Think", 1.4)
	if _arts[a].is_sound != _arts[b].is_sound:
		var sound_id := _card_ids[a] if _arts[a].is_sound else _card_ids[b]
		var shown_id := _card_ids[b] if _arts[a].is_sound else _card_ids[a]
		Mastery.record(sound_id, Mastery.SKILL_PRACTICE, false, false, shown_id, false)
	get_tree().create_timer(1.1).timeout.connect(_turn_back.bind(a, b))


func _turn_back(a: int, b: int) -> void:
	if not is_inside_tree() or a >= _arts.size() or b >= _arts.size():
		return
	_flip(a, false)
	_flip(b, false)
	_open.clear()
	_current = {}
	_busy = false


func _choice_control(letter_id: String) -> Control:
	if _open.is_empty():
		return null
	var first := _open[0]
	for i in _cards.size():
		if i != first and _card_ids[i] == letter_id and not _arts[i].matched and _arts[i].is_sound != _arts[first].is_sound:
			return _cards[i]
	return null


func _say_current() -> void:
	_name_hint.visible = false
	if not _last_sound.is_empty():
		ListenManager.play_letter_sound(_last_sound)


func _restart() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _end_panel:
		_end_panel.queue_free()
		_end_panel = null
	_round = 0
	_mistakes = 0
	_next_round()
