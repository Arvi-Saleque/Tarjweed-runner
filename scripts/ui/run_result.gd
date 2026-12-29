extends Control
## RunResult - "দৌড়ের ফল": how a run ended, at the finish line of the village lane (StoryStage) with the
## child's own hero and Doel. ListenHUD shows it after a level, GameOver after a run that ended early.
##
##   "title"     on the ribbon              "praise"  a short glad line
##   "stars"     0..3, or -1 for none       "score"   {"value", "best", "new"} instead of stars
##   "chips"     [[text, colour], ...]      "revise"  letter ids that were missed: touch to hear them
##   "learned"   how many letters were right all the way (shown when nothing was missed)
##   "note"      one more line              "write"   {"text", "letters"}: "খাতায় লেখো"
##   "main"      [word, Callable]           "again", "home"   Callables (home: may be missing)
##   "glad"      true at the finish line, false: a friendly "try again"

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const StoryStage = preload("res://scripts/story/story_stage.gd")
const PANEL := Rect2(748, 128, 790, 600)
const MOST := 6

var info: Dictionary = {}
var _root: Control
var _buttons: Array[Button] = []
var _score: Label
var _tiles: Array[Button] = []
var _said: Tween


func setup(what: Dictionary) -> Control:
	name = "RunResult"
	info = what
	return self


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	KidUI.hide_world(self)
	var glad := bool(info.get("glad", true))
	var place: Control = StoryStage.new().setup("finish" if glad else "try_again")
	place.set("low_part", 0.02)
	place.set("aside", 0.23)
	add_child(place)
	_root = KidUI.make_screen(self, Color(0, 0, 0, 0))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build()
	KidUI.open_screen(self, _root)


func _build() -> void:
	var title := str(info.get("title", ""))
	var ribbon := Kit.ribbon(title, 860.0, int(minf(58.0, 58.0 * 640.0 / maxf(1.0, Kit.font().get_string_size(Lang.t(title), HORIZONTAL_ALIGNMENT_LEFT, -1, 58).x))))
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(370, 6)
	_root.add_child(ribbon)
	_root.add_child(Kit.patch("panel", PANEL.size + Vector2(44, 44), PANEL.position - Vector2(22, 14)))
	var y := PANEL.position.y + 12.0
	if info.has("score"):
		y = _build_score(y)
	else:
		y = _build_stars(y)
	var praise := str(info.get("praise", ""))
	if not praise.is_empty():
		_words("Praise", praise, 40, Rect2(PANEL.position.x + 24.0, y, PANEL.size.x - 48.0, 58), Kit.GREEN)
		y += 60.0
	y = _build_chips(y)
	_build_letters(y)
	_build_buttons()


func _words(node_name: String, text: String, size_now: int, area: Rect2, color: Color, wrap: bool = false) -> Label:
	var node := Kit.label(text, size_now, color)
	node.name = node_name
	node.position = area.position
	node.size = area.size
	if wrap:
		node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		node.text_direction = Control.TEXT_DIRECTION_LTR
		node.add_theme_constant_override("line_spacing", -int(size_now * 0.36))
		var small := size_now
		while small > 20 and Kit.font().get_multiline_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_CENTER, area.size.x, small).y * 0.80 > area.size.y:
			small -= 1
		node.add_theme_font_size_override("font_size", small)
	else:
		var wide := Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, size_now).x
		node.add_theme_font_size_override("font_size", int(minf(float(size_now), float(size_now) * area.size.x / maxf(wide, 1.0))))
	_root.add_child(node)
	return node


## Three large stars; the earned ones come in one after another, the middle one a little larger.
func _build_stars(y: float) -> float:
	var stars := int(info.get("stars", 0))
	for i in 3:
		var big := 156.0 if i == 1 else 128.0
		var star := Kit.pic("star", Vector2(big, big), Vector2(PANEL.get_center().x + (float(i) - 1.0) * 154.0 - big * 0.5, y + (0.0 if i == 1 else 20.0)))
		star.name = "Star_%d" % (i + 1)
		star.pivot_offset = Vector2(big, big) * 0.5
		if i >= stars:
			star.modulate = Color(0.55, 0.52, 0.46, 0.35)
		else:
			star.scale = Vector2.ZERO
			var pop := star.create_tween()
			pop.tween_interval(0.45 + 0.28 * float(i))
			pop.tween_callback(func() -> void: AudioManager.play_ui_sound(AudioManager.ui_sparkle))
			pop.tween_property(star, "scale", Vector2.ONE, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_root.add_child(star)
	if stars > 0:
		KidUI.add_confetti(_root, 60 + 25 * stars)
	return y + 154.0


## The points beside a large star; they count up.
func _build_score(y: float) -> float:
	var score: Dictionary = info["score"]
	_root.add_child(Kit.pic("star", Vector2(132, 132), Vector2(PANEL.position.x + 70.0, y + 2.0)))
	_score = Kit.label(KidUI.bn(0), 104)
	_score.name = "Score"
	_score.position = Vector2(PANEL.position.x + 200.0, y - 16.0)
	_score.size = Vector2(370, 150)   # (the red "নতুন রেকর্ড!" is on its right)
	_root.add_child(_score)
	var goal := int(score.get("value", 0))
	_score.add_theme_font_size_override("font_size", int(minf(104.0, 104.0 * 350.0 / Kit.font().get_string_size(Lang.t(KidUI.bn(goal)), HORIZONTAL_ALIGNMENT_LEFT, -1, 104).x)))
	var count := create_tween()
	count.tween_interval(0.4)
	count.tween_method(func(v: float) -> void: _score.text = KidUI.bn(int(v)), 0.0, float(goal), clampf(float(goal) / 500.0, 0.5, 2.0))
	var best := Lang.f("সবচেয়ে বেশি: %s", KidUI.bn(int(score.get("best", 0))))
	_words("Best", best, 32, Rect2(PANEL.position.x + 40.0, y + 122.0, PANEL.size.x - 80.0, 46), Color("8A5A10"))
	if bool(score.get("new", false)):
		var tag := Kit.badge("নতুন রেকর্ড!", 34)
		tag.position = Vector2(PANEL.end.x - tag.get_combined_minimum_size().x - 14.0, y - 4.0)
		_root.add_child(tag)
		KidUI.add_confetti(_root, 90)
	return y + 168.0


## What the run brought, on small pills in one or two rows.
func _build_chips(y: float) -> float:
	var chips: Array = info.get("chips", [])
	if chips.is_empty():
		return y
	var rows: Array = [[]]
	var wide: Array[float] = [0.0]
	for chip: Array in chips:
		var need := Kit.font().get_string_size(Lang.t(str(chip[0])), HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x + 52.0
		if wide[-1] > 0.0 and wide[-1] + need + 12.0 > PANEL.size.x - 40.0 and rows.size() < 2:
			rows.append([])
			wide.append(0.0)
		(rows[-1] as Array).append([chip, need])
		wide[-1] += need + 12.0
	for r in rows.size():
		var squeeze := minf(1.0, (PANEL.size.x - 40.0) / maxf(wide[r], 1.0))
		var x := PANEL.get_center().x - wide[r] * squeeze * 0.5 + 6.0
		for one: Array in rows[r]:
			var chip: Array = one[0]
			var box := Vector2(float(one[1]) * squeeze, 54)
			var plate := Panel.new()
			plate.name = "Chip"
			plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
			plate.position = Vector2(x, y)
			plate.size = box
			plate.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFFDF6"), chip[1], 3, 26))
			_root.add_child(plate)
			_words("ChipText", str(chip[0]), int(28.0 * squeeze), Rect2(x + 8.0, y - 1.0, box.x - 16.0, 50), (chip[1] as Color).darkened(0.35))
			x += box.x + 12.0 * squeeze
		y += 62.0
	return y + 4.0


## The letters that were missed, to hear them once more; or that all were right; or what to write.
func _build_letters(y: float) -> void:
	var left := PANEL.position.x + 30.0
	var wide := PANEL.size.x - 60.0
	var revise: Array = info.get("revise", [])
	var note := str(info.get("note", ""))
	var write: Dictionary = info.get("write", {})
	if not revise.is_empty():
		_words("ReviseTitle", "এগুলো আরেকবার শুনে নাও:", 32, Rect2(left, y, wide, 48), Color("8A5A10"))
		var many := mini(revise.size(), MOST)
		var box := Vector2(104, 110)
		for i in many:
			var id := str(revise[i])
			var tile: Button = Kit.PressButton.new()
			tile.name = "Revise_%s" % id.replace("@", "_")
			tile.size = box
			tile.pivot_offset = box * 0.5
			tile.position = Vector2(PANEL.get_center().x + (box.x + 14.0) * (float(many) * 0.5 - float(i) - 1.0) + 7.0, y + 50.0)
			var face := tile.get("face") as Control
			tile.add_child(face)
			var plate := Panel.new()
			plate.name = "Plate"
			plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
			plate.size = box - Vector2(0, 6)
			plate.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFFDF6"), Color("D9A53A"), 4, 22))
			face.add_child(plate)
			var letter := KidUI.make_arabic_label(str(ListenManager.get_letter(id).get("letter", "")), 60, Color("12392B"))
			letter.name = "Letter"
			letter.position = Vector2(0, -14)
			letter.size = Vector2(box.x, 118)
			face.add_child(letter)
			face.add_child(Kit.pic("s_sound_on", Vector2(30, 30), Vector2(box.x - 34.0, 4)))
			tile.pressed.connect(_say.bind(i, id))
			_root.add_child(tile)
			_tiles.append(tile)
		y += 172.0
	elif int(info.get("learned", 0)) > 0:
		_words("AllRight", "সব হরফ শুনে ঠিক ধরেছ!", 38, Rect2(left, y, wide, 60), Kit.INK)
		y += 64.0
	var room := PANEL.end.y - 14.0 - y
	if not write.is_empty() and room > 90.0:
		_words("WriteTitle", str(write.get("text", "")), 28, Rect2(left, y, wide, 42), Color("2F5D8A"))
		var letters := KidUI.make_arabic_label(str(write.get("letters", "")), 44, Color("12392B"))
		letters.name = "WriteLetters"
		letters.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		letters.position = Vector2(left, y + 30.0)
		letters.size = Vector2(wide, room - 30.0)
		var font := letters.get_theme_font("font")
		var size_now := 48
		while size_now > 18 and font.get_multiline_string_size(Lang.t(letters.text), HORIZONTAL_ALIGNMENT_CENTER, wide - 20.0, size_now).y > room - 26.0:
			size_now -= 2
		letters.add_theme_font_size_override("font_size", size_now)
		_root.add_child(letters)
	elif not note.is_empty() and room > 56.0:
		_words("Note", note, 28, Rect2(left, y, wide, room), Color("2F5D8A"), true)


## Its recording again; the card is golden while it sounds.
func _say(i: int, id: String) -> void:
	if not ListenManager.play_letter_sound(id):
		AudioManager.play_ui_sound(AudioManager.ui_click)
	if _said:
		_said.kill()
	for k in _tiles.size():
		(_tiles[k].get("face") as Control).modulate = Color(1.0, 0.90, 0.55) if k == i else Color.WHITE
	_said = create_tween()
	_said.tween_property(_tiles[i], "scale", Vector2.ONE * 1.08, 0.12)
	_said.tween_property(_tiles[i], "scale", Vector2.ONE, 0.2)
	_said.tween_interval(0.9)
	_said.tween_callback(func() -> void: (_tiles[i].get("face") as Control).modulate = Color.WHITE)


## One large green way on; "আবার" and "বাড়ি" round, on both sides of it.
func _build_buttons() -> void:
	var main: Array = info["main"]
	var middle := PANEL.get_center().x
	var go: Button = Kit.PillButton.new().setup(str(main[0]), "green", Vector2(450, 128), 52, str(main[2]) if main.size() > 2 else "s_play")
	go.name = "Main"
	go.position = Vector2(middle - 225.0, 750)
	go.pivot_offset = go.size * 0.5
	_add_button(go, main[1])
	KidUI.breathe(go, 0.035, 1.6)
	for side: Array in [["again", "Again", "gold", "s_again", "আবার", middle - 330.0], ["home", "Home", "cream", "i_home", "বাড়ি", middle + 330.0]]:
		if not info.has(side[0]):
			continue
		var round_one: Button = Kit.RoundButton.new().setup(side[2], 108.0, side[3], 0.70)
		round_one.name = side[1]
		round_one.position = Vector2(float(side[5]) - 54.0, 738)
		_add_button(round_one, info[side[0]])
		var word := Kit.label(side[4], 30, Color.WHITE, Color(0.0, 0.16, 0.06, 0.9))
		word.position = Vector2(float(side[5]) - 80.0, 836)
		word.size = Vector2(160, 44)
		_root.add_child(word)


## A press locks every button: the next scene is on its way.
func _add_button(button: Button, then: Callable) -> void:
	button.pressed.connect(func() -> void:
		for one in _buttons:
			one.disabled = true
		ListenManager.hush_letter()
		then.call())
	_buttons.append(button)
	_root.add_child(button)
