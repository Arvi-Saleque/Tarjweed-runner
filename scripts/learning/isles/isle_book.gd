extends Control
## IsleBook - the blue book of stage 3, open over the picture. Two spreads: the eight islands round the great bridge with the eight places for its parts; and the
## murakkab met so far, row by row as in the Qaida (a touch says the names of the letters). What was only met and what is known well look different.
## It shows what is saved and changes nothing.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const MkWord = preload("res://scripts/learning/isles/mk_word.gd")
const Plan = preload("res://scripts/learning/isles/isle_plan.gd")
const InventIsle = preload("res://scripts/learning/isles/invent_isle.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const BOOK := preload("res://assets/premium/ui/play/T_TownBook.webp")
const MEMOS: Array[Texture2D] = [preload("res://assets/premium/ui/play/T_Memo1.webp"), preload("res://assets/premium/ui/play/T_Memo2.webp"), preload("res://assets/premium/ui/play/T_Memo3.webp"), preload("res://assets/premium/ui/play/T_Memo4.webp"), preload("res://assets/premium/ui/play/T_Memo5.webp"), preload("res://assets/premium/ui/play/T_Memo6.webp"), preload("res://assets/premium/ui/play/T_Memo7.webp")]
const COG := preload("res://assets/premium/ui/play/T_TownCog.webp")
const PAGE := Rect2(130, 120, 1340, 720)
const MIDDLE := Vector2(800, 452)

## "parts" or "words": the spread it opens at.
var spread: String = "parts"
## Which leaf of the murakkab: [page of the Qaida, first row, last row].
var leaf_no := 0
## Only shown inside a story: no buttons.
var bare := false
## A part that has just been won flies in by itself (land_part).
var hide_part := 0
var _root: Control
var _leaf: Control
var _slots: Array[Control] = []


class Sea extends Control:
	var mine: Array = []
	func _draw() -> void:
		var c := size * 0.5
		draw_circle(c, 88.0, Color("BFE9E6"), true, -1.0, true)
		draw_circle(c, 80.0, Color("8ED3D2"), true, -1.0, true)
		draw_circle(c + Vector2(0, 26), 46.0, Color("D9C08A"), true, -1.0, true)
		# the great machine in the middle: a shut book with a star for the key; whole and golden when all eight parts are there
		var gold := Color("E8A92B")
		draw_colored_polygon(PackedVector2Array([c + Vector2(-46, -30), c + Vector2(46, -30), c + Vector2(52, 34), c + Vector2(-52, 34)]), Color("2A4FA8") if mine.size() < 8 else Color("2F66D8"))
		draw_polyline(PackedVector2Array([c + Vector2(-46, -30), c + Vector2(46, -30), c + Vector2(52, 34), c + Vector2(-52, 34), c + Vector2(-46, -30)]), gold, 6.0, true)
		for k in 8:
			var a := TAU * k / 8.0
			var on := k < mine.size()
			draw_colored_polygon(PackedVector2Array([c + Vector2.from_angle(a - 0.39) * 9.0, c + Vector2.from_angle(a) * 24.0, c + Vector2.from_angle(a + 0.39) * 9.0]), gold if on else Color(1, 1, 1, 0.30))
		draw_circle(c, 8.0, gold, true, -1.0, true)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE if bare else Control.MOUSE_FILTER_STOP
	if not bare:
		var dim := ColorRect.new()
		dim.color = Color(0.03, 0.14, 0.22, 0.62)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dim)
	_root = Control.new()
	_root.size = KidUI.BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	var book := TextureRect.new()
	book.texture = BOOK
	book.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	book.position = PAGE.position
	book.size = PAGE.size
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(book)
	_leaf = Control.new()
	_leaf.size = KidUI.BASE_SIZE
	_leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_leaf)
	if not bare:
		var out: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
		out.name = "Close"
		out.position = Vector2(1440, 40)
		out.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			ListenManager.hush_letter()
			closed.emit()
			queue_free())
		_root.add_child(out)
		var turn: Button = Kit.RoundButton.new().setup("green", 110.0, "s_arrow", 0.62)
		turn.name = "Turn"
		turn.position = Vector2(1430, 720)
		turn.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_open)
			leaf_no = 0 if spread == "parts" else leaf_no + 1
			spread = "words" if leaf_no < _leaves().size() else "parts"
			show_spread())
		_root.add_child(turn)
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	KidUI.fit_root(self, _root)
	show_spread()
	KidUI.pop_in(book)


func show_spread() -> void:
	for one in _leaf.get_children():
		one.queue_free()
	_slots.clear()
	if spread == "parts":
		_islands()
	else:
		_words()


func _head(text: String, x: float, wide: float = 520.0) -> void:
	var word := Kit.label(text, 40, Kit.GREEN)
	word.position = Vector2(x - wide * 0.5, 178)
	word.size = Vector2(wide, 60)
	_leaf.add_child(word)


func _islands() -> void:
	_head("আটটি দ্বীপ", 490)
	var parts: Array = Plan.parts().filter(func(n: int) -> bool: return n != hide_part)
	_head(Lang.f("মহাযন্ত্রের অংশ  %s/৮", KidUI.bn(parts.size())), 1112)
	var sea := Sea.new()
	sea.mine = parts
	sea.size = Vector2(200, 200)
	sea.position = Vector2(490, 500) - sea.size * 0.5
	sea.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_leaf.add_child(sea)
	for i in 8:
		var a := -PI * 0.5 + TAU * i / 8.0
		var seen: bool = i == 0 or parts.has(i)      # (one has been there: its picture; else only its number in the mist)
		var at_ := Vector2(490, 500) + Vector2(cos(a) * 232.0, sin(a) * 206.0)
		var isle := Kit.pic("disc_gold" if seen else "disc_cream", Vector2(112, 112) if seen else Vector2(84, 84), at_ - (Vector2(56, 56) if seen else Vector2(42, 42)))
		if seen and i < 7:
			var face := TextureRect.new()
			face.texture = MEMOS[i]
			face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			face.size = Vector2(92, 92)
			face.position = Vector2(10, 8)
			face.mouse_filter = Control.MOUSE_FILTER_IGNORE
			isle.add_child(face)
		else:
			var number := Kit.label(KidUI.bn(i + 1), 42 if not seen else 50, Color("8A7B62") if not seen else Color.WHITE, Color(1, 1, 1, 0.6) if not seen else Color(0, 0, 0, 0.4))
			number.position = Vector2(0, 6)
			number.size = Vector2(84, 64) if not seen else Vector2(112, 88)
			isle.add_child(number)
			isle.modulate.a = 1.0 if seen else 0.75
		_leaf.add_child(isle)
	for i in 8:
		var slot := Control.new()
		slot.size = Vector2(130, 130)
		slot.pivot_offset = slot.size * 0.5
		slot.position = Vector2(864.0 + 126.0 * (i % 4), 330.0 + 176.0 * (i / 4)) - Vector2(4, 0)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.set_meta("won", parts.has(i + 1))
		var own := "res://assets/premium/ui/rewards/R_isle_part%d.png" % (i + 1)
		if i == 7 and InventIsle.gem() != "turquoise":      # (the star key has the stones the child chose)
			own = own.replace(".png", "_%s.png" % InventIsle.gem())
		if ResourceLoader.exists(own):       # (loaded here: a picture first loaded while drawing comes out white)
			slot.set_meta("own", load(own))
		slot.draw.connect(_draw_slot.bind(slot, i))
		_leaf.add_child(slot)
		_slots.append(slot)


func _draw_slot(slot: Control, i: int) -> void:
	var box := Rect2(Vector2(5, 5), Vector2(120, 120))
	if slot.get_meta("won"):
		if slot.has_meta("own"):
			slot.draw_texture_rect(slot.get_meta("own"), Rect2(Vector2(-3, -3), Vector2(136, 136)), false)
			return
		slot.draw_texture_rect(COG, box, false)
		slot.draw_circle(Vector2(65, 65), 25.0, Color("17877F"), true, -1.0, true)
		slot.draw_circle(Vector2(65, 65), 19.0, Color("35C9BD"), true, -1.0, true)
		slot.draw_circle(Vector2(59, 58), 6.0, Color(1, 1, 1, 0.7), true, -1.0, true)
		return
	slot.draw_texture_rect(COG, box, false, Color(0.30, 0.26, 0.24, 0.20))
	slot.draw_arc(Vector2(65, 65), 58.0, 0.0, TAU, 40, Color(0.45, 0.32, 0.16, 0.55), 4.0, true)
	slot.draw_string(Kit.font(), Vector2(0, 82), KidUI.bn(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 130, 44, Color(0.45, 0.32, 0.16, 0.7))


## The part of an island comes out of the light and sets itself into its place.
func land_part(island: int) -> void:
	hide_part = 0
	var slot := _slots[island - 1]
	slot.set_meta("won", true)
	slot.queue_redraw()
	var home := slot.position
	slot.position = Vector2(735, 380)
	slot.scale = Vector2.ONE * 2.4
	var fly := create_tween()
	fly.tween_property(slot, "rotation", TAU, 1.0).set_trans(Tween.TRANS_SINE)
	fly.tween_property(slot, "position", home, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	fly.parallel().tween_property(slot, "scale", Vector2.ONE, 0.8)
	fly.tween_callback(func() -> void:
		AudioManager.play_impact()
		for one in _leaf.get_children():
			if one is Label and (one as Label).text.begins_with("মহাযন্ত্রের"):
				(one as Label).text = Lang.f("মহাযন্ত্রের অংশ  %s/৮", KidUI.bn(Plan.parts().size())))


## The leaves of the murakkab, as far as one has come (the first is always there).
func _leaves() -> Array:
	var out: Array = []
	for page: int in Murakkab.PAGES:
		var rows := (Murakkab.PAGES[page] as Array).size()
		var step := 5 if page == 15 else 4
		for from in range(1, rows + 1, step):
			var leaf := [page, from, mini(rows, from + step - 1)]
			if out.is_empty() or range(leaf[1], int(leaf[2]) + 1).any(func(n: int) -> bool: return Murakkab.row(page, n).any(Murakkab.met)):
				out.append(leaf)
	return out


func _words() -> void:
	var leaf: Array = _leaves()[mini(leaf_no, _leaves().size() - 1)]
	_head("মুরাক্কাব", 490)
	_head(Lang.f("কায়দার পাতা %s", KidUI.bn(leaf[0])), 1112)
	var seen := 0
	var well := 0
	var tall := 92.0 if leaf[0] == 15 else 112.0
	for number in range(leaf[1], int(leaf[2]) + 1):
		var ids := Murakkab.row(leaf[0], number)
		var half := ceili(ids.size() / 2.0)
		var wide := 148.0 if half > 2 else 210.0
		for i in ids.size():
			var met := Murakkab.met(ids[i])
			var good: bool = met and Mastery.state(ids[i]) in [Mastery.STATE_GOOD, Mastery.STATE_MASTERED]
			seen += int(met)
			well += int(good)
			var right := i < half                # (the row begins on the right leaf)
			var at := Vector2((1262.0 - wide * i) if right else (640.0 - wide * (i - half)), 296.0 + tall * (number - int(leaf[1])))
			var tile := Button.new()
			tile.focus_mode = Control.FOCUS_NONE
			tile.size = Vector2(wide - 12.0, tall - 6.0)
			tile.position = at - tile.size * 0.5
			var paper := StyleBoxFlat.new()
			paper.bg_color = Color("FFFBEA") if met else Color(0.55, 0.45, 0.30, 0.13)
			paper.border_color = Color("E8A92B") if good else (Color("2FA79B") if met else Color(0.55, 0.45, 0.30, 0.3))
			paper.set_border_width_all(6 if good else 3)
			paper.set_corner_radius_all(20)
			for state: String in ["normal", "hover", "pressed", "disabled"]:
				tile.add_theme_stylebox_override(state, paper)
			tile.disabled = not met
			_leaf.add_child(tile)
			if met:
				var word: Control = MkWord.new().setup(ids[i], tile.size - Vector2(30, 30), 80.0)
				word.position = Vector2(15, 15)
				tile.add_child(word)
				if good:
					tile.add_child(Kit.pic("star", Vector2(36, 36), Vector2(tile.size.x - 32.0, -10)))
				tile.pressed.connect(func() -> void:
					word.call("hop")
					ListenManager.play_letter_sound(ids[i]))
	var sum := Kit.label(Lang.f("দেখা হয়েছে %sটা · ভালো চিনি %sটা", [KidUI.bn(seen), KidUI.bn(well)]), 32, Color("6B4A1E"))
	sum.position = Vector2(500, 706)
	sum.size = Vector2(600, 50)
	_leaf.add_child(sum)
