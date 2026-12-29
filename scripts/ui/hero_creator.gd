extends Control
## HeroCreator - "আমার হিরো": who plays, what the hero wears, its colour and
## its name. The hero stands alive on a round stand on a veranda by the river
## (HeroRoom); a finger or the two round arrows turn it all the way round.
## Everything tried shows on it at once, but only "ঠিক আছে" keeps it: the
## arrow back, the ✕ and the phone's Back leave the hero as it was.
##
## All outfits are open. Colours 4 to 6 are festival gifts (Festival): one
## not given yet wears a lock, can be tried on, and says when it comes, but
## cannot be kept.
##
## Opens by itself the first time (then there is no way round it), from the
## hanger on Home and from আমার ঝুলি.

signal done

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const HeroRoom = preload("res://scripts/ui/hero_room.gd")
const HeroPictures = preload("res://scripts/ui/hero_pictures.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")
const KidCharacter = preload("res://scripts/player/kid_character.gd")
const Festival = preload("res://scripts/family/festival.gd")

const PANEL := Rect2(736, 146, 822, 738)
const CARD := Vector2(232, 240)
const GIFT_DAYS := {"eid_gold": "ঈদুল ফিতরে", "eid_emerald": "ঈদুল আযহায়", "boishakh_red": "পহেলা বৈশাখে"}

var _root: Control
var _room: Control
var _panel: Control
var _left: Control
var _right: Control
var _turn_left: Button
var _turn_right: Button
var _tabs: Dictionary = {}       # girl? -> [button, green back, cream back, tick, label]
var _cards: Dictionary = {}      # outfit -> CardButton
var _dyes: Array[Button] = []
var _first_dye: Button
var _note: Label
var _name_edit: LineEdit
var _ok: Button
var _outfit: String = PlayerOutfits.DEFAULT_OUTFIT
var _color: int = 0
var _picked: Dictionary = {}     # outfit -> the colour last chosen for it here
var _last_open: int = 0          # the colour to go back to from a locked one
var _first_time: bool = true
var _leaving: bool = false
var _held: float = 0.0
var _moved: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var profile := HeroProfile.get_profile()
	_first_time = not bool(profile.get("created", false))
	_outfit = str(profile.get("outfit", PlayerOutfits.DEFAULT_OUTFIT))
	_color = int(profile.get("color", 0))
	_picked[_outfit] = _color
	_last_open = _color
	_root = KidUI.make_screen(self, Color("BFE3F2"))
	_build_page(str(profile.get("name", "")))
	resized.connect(_fit)
	_fit()
	_show_outfits()
	_refresh()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.2)
	AudioManager.play_ui_sound(AudioManager.ui_open)


# =============================================================================
# Building
# =============================================================================

## The board of 1600x900 in the middle; the round buttons go out to the
## screen's edges. The room fills the whole screen and is made again only
## when the screen changes its shape.
func _fit() -> void:
	KidUI.fit_root(self, _root)
	var s := _root.scale.x
	if s <= 0.0:
		return
	var beside := _root.position.x / s
	var above := _root.position.y / s
	_left.position = Vector2(-beside, -above)
	_right.position = Vector2(beside, -above)
	_panel.position = PANEL.position + Vector2(beside * 0.5, 0.0)
	if _room and _room.size.is_equal_approx(size):
		return
	if _room:
		_room.queue_free()
	_room = HeroRoom.new()
	add_child(_room)
	move_child(_room, 1)
	# In the middle of what the page leaves free, a little nearer to it.
	var free := (_root.position.x + _panel.position.x * s) / size.x
	_room.setup(size, free * 0.52)
	_room.wear(_outfit, _color)
	_place_turners.call_deferred()


func _place_turners() -> void:
	for side in [-1.0, 1.0]:
		var button := _turn_left if side < 0.0 else _turn_right
		var at: Vector2 = (_room.spot(side * 1.34, -0.24) - _root.position) / _root.scale.x
		button.position = at - button.size * 0.5
		button.position.x = maxf(button.position.x, 14.0 + _left.position.x)


func _build_page(hero_name: String) -> void:
	# A finger on the hero's side turns it.
	var turn := Control.new()
	turn.name = "TurnArea"
	turn.position = Vector2(-900, -500)
	turn.size = Vector2(900 + PANEL.position.x, 1900)
	turn.gui_input.connect(_on_turn_input)
	_root.add_child(turn)
	_turn_left = _turner("TurnLeft", "s_turn_left")
	_turn_right = _turner("TurnRight", "s_turn_right")

	var ribbon := Kit.ribbon("আমার হিরো", 660, 62)
	ribbon.position = Vector2(470, 10)
	_root.add_child(ribbon)
	_left = Control.new()
	_right = Control.new()
	for edge: Control in [_left, _right]:
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(edge)
	if not _first_time:
		var back: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_leave", 0.72)
		back.name = "Back"
		back.position = Vector2(22, 18)
		back.pressed.connect(_leave)
		_left.add_child(back)
		var close: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
		close.name = "Close"
		close.position = Vector2(1478, 18)
		close.pressed.connect(_leave)
		_right.add_child(close)

	_panel = Control.new()
	_panel.name = "Panel"
	_panel.size = PANEL.size
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_panel)
	_panel.add_child(Kit.patch("panel", PANEL.size + Vector2(44, 44), Vector2(-22, -14)))
	for girl in [false, true]:
		_panel.add_child(_tab(girl))
	_build_dyes()
	_build_name(hero_name)
	_ok = Kit.PressButton.new()
	_ok.name = "Ok"
	_ok.size = Vector2(440, 108)
	_ok.position = Vector2((PANEL.size.x - 440.0) * 0.5, 607)
	_ok.add_child(_ok.get("face"))
	for art in ["tab_on", "tab_off"]:
		var back := Kit.patch(art, _ok.size + Vector2(20, 20), Vector2(-10, -7))
		back.name = art
		(_ok.get("face") as Control).add_child(back)
	var tick := Kit.pic("s_check", Vector2(96, 96), Vector2(50, 4))
	tick.name = "Tick"
	(_ok.get("face") as Control).add_child(tick)
	var word := Kit.label("ঠিক আছে", 60, Color.WHITE, Color(0, 0.20, 0.12, 0.6))
	word.position = Vector2(138, 0)
	word.size = Vector2(260, 102)
	(_ok.get("face") as Control).add_child(word)
	_ok.pressed.connect(_save)
	_panel.add_child(_ok)
	KidUI.breathe(_ok, 0.02, 2.2)


func _turner(node_name: String, sign_name: String) -> Button:
	var button: Button = Kit.RoundButton.new().setup("cream", 96.0, sign_name, 0.74)
	button.name = node_name
	button.button_down.connect(func() -> void: _held = 0.0)
	button.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		if _held < 0.3:
			_room.turn(PI * 0.25 * (-1.0 if button == _turn_left else 1.0)))
	_root.add_child(button)
	return button


## ছেলে or মেয়ে, with a face.
func _tab(girl: bool) -> Button:
	var box := Vector2(362, 100)
	var tab: Button = Kit.PressButton.new()
	tab.name = "Girl" if girl else "Boy"
	tab.size = box
	tab.position = Vector2(38.0 + (box.x + 22.0) * float(girl), 28)
	tab.set("depth", 4.0)
	var face := tab.get("face") as Control
	tab.add_child(face)
	var on := Kit.patch("tab_on", box + Vector2(20, 20), Vector2(-10, -7))
	var off := Kit.patch("row", box + Vector2(14, 12), Vector2(-7, -4))
	face.add_child(on)
	face.add_child(off)
	face.add_child(HeroPictures.pic("face_bd_salwar" if girl else "face_bd_panjabi", Vector2(94, 94), Vector2(42, 0)))
	var word := Kit.label("মেয়ে" if girl else "ছেলে", 50)
	word.position = Vector2(150, 0)
	word.size = Vector2(118, 90)
	face.add_child(word)
	var tick := Kit.pic("s_check", Vector2(74, 74), Vector2(268, 10))
	face.add_child(tick)
	tab.pressed.connect(_pick_gender.bind(girl))
	_tabs[girl] = [tab, on, off, tick, word]
	return tab


func _build_dyes() -> void:
	var word := Kit.label("রং", 46 if not Lang.is_en() else 32)      # ("Colour" is longer)
	word.position = Vector2(30 if not Lang.is_en() else 14, 396)
	word.size = Vector2(76 if not Lang.is_en() else 96, 78)
	_panel.add_child(word)
	# Back to the outfit's own colour; only there when another one is on.
	_first_dye = Kit.RoundButton.new().setup("cream", 66.0, "i_restore", 0.70)
	_first_dye.name = "OwnColor"
	_first_dye.position = Vector2(736, 404)
	_first_dye.pressed.connect(_pick_color.bind(0))
	_panel.add_child(_first_dye)
	_note = Kit.label("", 27, Color("8A5A10"))
	_note.name = "Note"
	_note.position = Vector2(30, 467)
	_note.size = Vector2(PANEL.size.x - 60, 42)
	_panel.add_child(_note)


func _build_name(hero_name: String) -> void:
	var line := Control.new()
	line.position = Vector2(38, 517)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.size = Vector2(PANEL.size.x - 76, 70)
	_panel.add_child(line)
	line.add_child(Kit.patch("pill_cream", line.size + Vector2(12, 16), Vector2(-6, -4)))
	line.add_child(Kit.pic("i_pencil", Vector2(60, 60), Vector2(22, 3)))
	_name_edit = LineEdit.new()
	_name_edit.name = "Name"
	_name_edit.position = Vector2(96, 0)
	_name_edit.size = Vector2(line.size.x - 120, 66)
	_name_edit.max_length = HeroProfile.MAX_NAME_LENGTH
	_name_edit.placeholder_text = "নাম লেখো (বাংলা বা English)"
	_name_edit.context_menu_enabled = false
	_name_edit.add_theme_font_override("font", Kit.font())
	_name_edit.add_theme_font_size_override("font_size", 42)
	_name_edit.add_theme_color_override("font_color", Kit.INK)
	_name_edit.add_theme_color_override("caret_color", Kit.GREEN)
	_name_edit.add_theme_color_override("font_placeholder_color", Color(Kit.INK, 0.42))
	for style_name in ["normal", "focus", "read_only"]:
		_name_edit.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	_name_edit.text = hero_name
	_name_edit.text_submitted.connect(func(_text: String) -> void: _name_edit.release_focus())
	line.add_child(_name_edit)


# =============================================================================
# What is chosen
# =============================================================================

## The three cards of this child, and the colours of the outfit.
func _show_outfits() -> void:
	for card: Button in _cards.values():
		card.free()   # (at once: the new ones take their names)
	_cards.clear()
	var girl := PlayerOutfits.is_girl_outfit(_outfit)
	var ids := PlayerOutfits.GIRL_OUTFITS if girl else PlayerOutfits.BOY_OUTFITS
	for i in ids.size():
		var id := ids[i]
		var card: Button = Kit.CardButton.new().setup(CARD, id == _outfit)
		card.name = "Outfit_%s" % id
		card.position = Vector2(38.0 + (CARD.x + 25.0) * float(i), 144)
		var picture := HeroPictures.pic(id, Vector2(180, 214), Vector2(26, 10))
		(card.get("face") as Control).add_child(picture)
		(card.get("face") as Control).move_child(picture, 1)
		card.pressed.connect(_pick_outfit.bind(id))
		_panel.add_child(card)
		_cards[id] = card
	_show_dyes()


func _show_dyes() -> void:
	for dye in _dyes:
		dye.free()
	_dyes.clear()
	for i in PlayerOutfits.get_color_names(_outfit).size():
		var dye: Button = Kit.DyeButton.new().setup(PlayerOutfits.get_color(_outfit, i), 78.0)
		dye.name = "Dye_%d" % i
		dye.position = Vector2(112.0 + 88.0 * float(i), 396)
		dye.pressed.connect(_pick_color.bind(i))
		_panel.add_child(dye)
		_dyes.append(dye)


## The colours the child may keep: the four of the outfit, the gifts it has,
## and the one it already wears.
func _is_open(index: int) -> bool:
	return Festival.get_open_color_indexes().has(index) \
			or (_outfit == HeroProfile.get_outfit() and index == HeroProfile.get_color_index() and not _first_time)


func _refresh() -> void:
	var girl := PlayerOutfits.is_girl_outfit(_outfit)
	for key: bool in _tabs:
		var parts: Array = _tabs[key]
		var on: bool = key == girl
		parts[1].visible = on
		parts[2].visible = not on
		parts[3].visible = on
		(parts[4] as Label).add_theme_color_override("font_color", Color.WHITE if on else Kit.INK)
	for id: String in _cards:
		_cards[id].call("set_on", id == _outfit)
	for i in _dyes.size():
		_dyes[i].call("show_state", i == _color, not _is_open(i))
	_first_dye.visible = _color != 0
	var open := _is_open(_color)
	_note.text = "" if open else _gift_line(_color)
	(_ok.get("face").get_node("Tick") as TextureRect).texture = Kit.piece("s_check" if open else "s_lock")
	# Not to be kept: the button is grey (a tap on it still says why).
	(_ok.get("face").get_node("tab_on") as Control).visible = open
	(_ok.get("face").get_node("tab_off") as Control).visible = not open


func _gift_line(index: int) -> String:
	for gift: String in Festival.GIFT_COLOR_INDEX:
		if int(Festival.GIFT_COLOR_INDEX[gift]) == index:
			return Lang.f("এই রং %s উপহার পাবে!", GIFT_DAYS[gift])
	return ""


func _pick_gender(girl: bool) -> void:
	if girl == PlayerOutfits.is_girl_outfit(_outfit):
		AudioManager.play_ui_sound(AudioManager.ui_click)
		return
	_put_on(PlayerOutfits.DEFAULT_GIRL_OUTFIT if girl else PlayerOutfits.DEFAULT_OUTFIT)
	_show_outfits()
	_refresh()


func _pick_outfit(id: String) -> void:
	if id == _outfit:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		return
	_put_on(id)
	_show_dyes()
	_refresh()


func _put_on(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	_outfit = id
	_color = int(_picked.get(id, 0))
	_last_open = _color
	_room.wear(_outfit, _color)


func _pick_color(index: int) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_color = index
	if _is_open(index):
		_picked[_outfit] = index
		_last_open = index
	_room.dye(index)
	_refresh()


# =============================================================================
# Turning
# =============================================================================

func _on_turn_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		_moved += absf((event as InputEventMouseMotion).relative.x)
		_room.turn((event as InputEventMouseMotion).relative.x * 0.011)
	elif event is InputEventMouseButton and event.pressed:
		_name_edit.release_focus()
		_moved = 0.0
	elif event is InputEventMouseButton and _moved < 12.0:   # only a tap: the hero (or Doel) answers
		_room.touch(get_local_mouse_position())


func _process(delta: float) -> void:
	# A finger that stays on an arrow keeps the hero turning.
	for button: Button in [_turn_left, _turn_right]:
		if button.button_pressed:
			_held += delta
			if _held >= 0.3:
				_room.turn(delta * 2.6 * (-1.0 if button == _turn_left else 1.0))
	# The phone's keyboard must not hide the name: the page moves up.
	if OS.has_feature("mobile"):
		var up := 0.0
		if _name_edit.has_focus():
			var keys := float(DisplayServer.virtual_keyboard_get_height()) * size.y / maxf(1.0, float(DisplayServer.window_get_size().y))
			var under := _name_edit.get_global_rect().end.y - position.y + 16.0
			up = maxf(0.0, under - (size.y - keys)) if keys > 0.0 else 0.0
		position.y = lerpf(position.y, -up, minf(1.0, delta * 12.0))


# =============================================================================
# Leaving
# =============================================================================

func _save() -> void:
	if _leaving:
		return
	if not _is_open(_color):
		# Only tried on: back to the last colour that is the child's own.
		AudioManager.play_ui_sound(AudioManager.ui_release)
		var line := _gift_line(_color)
		_color = _last_open
		_room.dye(_color)
		_refresh()
		_note.text = line
		return
	_leaving = true
	_name_edit.release_focus()
	HeroProfile.save_profile(_outfit, _color, _name_edit.text)
	AudioManager.play_ui_sound(AudioManager.ui_cheer)
	_room.cheer()
	_sparkle()
	var end := create_tween()
	end.tween_interval(1.7)
	end.tween_property(self, "modulate:a", 0.0, 0.22)
	end.tween_callback(_end)


## A handful of gold stars from behind the hero, once.
func _sparkle() -> void:
	var from: Vector2 = _room.spot(0.0, 1.3)
	var unit := size.y / 900.0
	for i in 16:
		var star := Kit.pic("star", Vector2(54, 54) * unit * randf_range(0.6, 1.2))
		star.pivot_offset = star.size * 0.5
		star.position = from - star.size * 0.5
		add_child(star)
		var way := Vector2.from_angle(TAU * float(i) / 16.0 + randf_range(-0.15, 0.15)) * randf_range(190.0, 330.0) * unit
		var fly := star.create_tween().set_parallel(true)
		fly.tween_property(star, "position", star.position + way, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		fly.tween_property(star, "position:y", star.position.y + way.y + 130.0 * unit, 0.6).set_delay(0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fly.tween_property(star, "rotation", randf_range(-2.5, 2.5), 1.5)
		fly.tween_property(star, "scale", Vector2.ONE * 0.2, 0.5).set_delay(1.0)
		fly.tween_property(star, "modulate:a", 0.0, 0.4).set_delay(1.1)


## Back, ✕ and the phone's Back: nothing is kept.
func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	KidUI.close_screen(self, _end)


func _end() -> void:
	KidCharacter.forget_others(HeroProfile.get_outfit().replace("bd_", "kid_"))
	done.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if not _first_time:
			_leave()
