extends Control
## LetterAlbum - "ছবির অ্যালবাম": a real photo album, open on the table of a village house. Four
## openings of the book, seven photographs each, in the order of the letters and read from right to
## left (so the next opening lies to the left, as in an Arabic book).
##
## A photograph is hidden until its letter was picked right once: then it is a pencil drawing; the
## second time it gets its colours (LetterPictures). New ones get them before the child's eyes.
## Touching one shows it large and says the letter. Arrows or a finger across turn the leaf.

signal closed

const LetterPictures = preload("res://scripts/story/letter_pictures.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const LetterPhoto = preload("res://scripts/ui/letter_photo.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const PhotoPopup = preload("res://scripts/ui/letter_photo_popup.gd")
const StarBurst = preload("res://scripts/ui/star_burst.gd")

const PAGE_COUNT := 4
const EYE := Vector3(0.0, 12.6, 5.6)
const LOOK := Vector3(0.0, 0.0, 0.34)
const FOV := 30.0
## Where the photographs lie on the book (its own metres: x across, z towards the child), in the
## order of the letters: four on the right leaf, three on the left one.
const SPOTS: Array[Vector2] = [Vector2(3.02, -1.66), Vector2(1.26, -1.66), Vector2(3.02, 0.72), Vector2(1.26, 0.72), Vector2(-2.14, -1.66), Vector2(-1.26, 0.72), Vector2(-3.02, 0.72)]
const PHOTO := Vector2(1.62, 1.135)
## A leaf of the book: from its fold to its edge, from back to front.
const LEAF := Rect2(0.06, -2.72, 4.02, 5.44)
const TURN := 0.24

var page: int = 1
var _root: Control
var _left_edge: Control
var _right_edge: Control
var _stage: Control
var _wait: int = 0
var _leaves: Dictionary = {}     # -1 / 1 -> Control with the photographs of that side
var _count: Label
var _hint: Label
var _next: Button
var _prev: Button
var _new_ids: Array[String] = []
var _turning: bool = false
var _press_x: float = INF
var _swiped: int = -1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_new_ids = LetterPictures.get_new_unlocked()
	page = _first_page_with_new()
	_build_table()
	_root = KidUI.make_screen(self, Color(1.0, 0.95, 0.80, 0.0))
	_build()
	resized.connect(_fit)
	_fit()
	KidUI.open_screen(self, _root)
	LetterPictures.mark_all_seen()
	_colour_new.call_deferred(0.7)


func _first_page_with_new() -> int:
	for p in range(1, PAGE_COUNT + 1):
		for letter_id in letters_of(p):
			if _new_ids.has(letter_id):
				return p
	return 1


static func letters_of(p: int) -> Array[String]:
	var out: Array[String] = []
	for letter_id: String in LetterPictures.PICTURES.keys().slice((p - 1) * 7, p * 7):
		out.append(letter_id)
	return out


# =============================================================================
# The table and the book
# =============================================================================

func _build_table() -> void:
	_stage = Stage3D.new()
	_stage.name = "Table"
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)
	_stage.call("set_mood", "clear")
	_stage.env.background_mode = Environment.BG_COLOR
	_stage.env.background_color = Color("7A4A28")
	_stage.env.fog_enabled = false
	_stage.env.ambient_light_color = Color(0.98, 0.90, 0.78)
	_stage.env.ambient_light_energy = 1.05 if GraphicsSettings.get_level() == "low" else 0.74
	_stage.sun.rotation_degrees = Vector3(-46.0, -52.0, 0.0)
	_stage.sun.light_color = Color("FFEBC8")
	_stage.sun.light_energy *= 0.62
	_stage.call("add_village", "album_table", Vector3.ZERO, 1.0, 0.0)


func _build() -> void:
	_left_edge = Control.new()
	_right_edge = Control.new()
	for edge: Control in [_left_edge, _right_edge]:
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(edge)
	var ribbon := Kit.ribbon("ছবির অ্যালবাম", 700.0, 58)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(450, 2)
	_root.add_child(ribbon)
	var back: Button = Kit.RoundButton.new().setup("cream", 96.0, "s_leave", 0.72)
	back.name = "Back"
	back.position = Vector2(20, 16)
	back.pressed.connect(_close)
	_left_edge.add_child(back)
	var cross: Button = Kit.RoundButton.new().setup("red", 96.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1484, 16)
	cross.pressed.connect(_close)
	_right_edge.add_child(cross)
	_next = _arrow("Next", true, Vector2(20, 768), 1)
	_left_edge.add_child(_next)
	_prev = _arrow("Prev", false, Vector2(1476, 768), -1)
	_right_edge.add_child(_prev)
	_root.add_child(Kit.patch("pill_cream", Vector2(760, 82), Vector2(420, 816)))
	_hint = Kit.label("", 32)
	_hint.name = "Hint"
	_hint.position = Vector2(440, 816)
	_hint.size = Vector2(720, 66)
	_root.add_child(_hint)
	_count = Kit.label("", 32, Color.WHITE, Color(0.2, 0.08, 0.0, 0.8))
	_count.name = "Count"
	_count.position = Vector2(1190, 822)
	_count.size = Vector2(270, 60)
	_root.add_child(_count)


func _arrow(node_name: String, left: bool, at: Vector2, step: int) -> Button:
	var button: Button = Kit.RoundButton.new().setup("gold", 108.0, "s_leave", 0.74)
	(button.get("mark") as TextureRect).flip_h = not left
	button.name = node_name
	button.position = at
	button.pressed.connect(func() -> void: turn(step))
	return button


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	var spare: Vector2 = KidUI.room(_root)
	_left_edge.position = -spare
	_right_edge.position = Vector2(spare.x, -spare.y)
	# On a squarer screen the eye opens wider: the whole book stays in sight.
	_stage.call("look", EYE, LOOK, rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV * 0.5)) * maxf(1.0, 16.0 / 9.0 * size.y / maxf(size.x, 1.0)))))
	_stage.call("freeze", false)
	_wait = 10
	_lay_page()


func _process(_delta: float) -> void:
	if _wait > 0:
		_wait -= 1
		if _wait == 0:
			_stage.call("freeze", true)


## A place on the book, on the board of 1600 x 900.
func _on_board(x: float, z: float) -> Vector2:
	# (The leaves are a little higher near the fold.)
	return ((_stage.call("project", Vector3(x, 0.40, z)) as Vector2) - _root.position) / _root.scale.x


# =============================================================================
# The leaves
# =============================================================================

func _lay_page() -> void:
	for side: int in _leaves:
		(_leaves[side] as Control).queue_free()
	_leaves.clear()
	for side in [-1, 1]:
		_leaves[side] = _make_leaf(side, page)
	_show_words()


## The photographs of one side; behind them the leaf's own paper, seen only while it turns.
func _make_leaf(side: int, p: int) -> Control:
	var leaf := Control.new()
	leaf.name = "Leaf_%s" % ("right" if side > 0 else "left")
	leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	leaf.pivot_offset = Vector2(_on_board(0.0, 0.0).x, 450.0)
	leaf.size = KidUI.BASE_SIZE
	var a := _on_board(LEAF.position.x, LEAF.position.y)
	var b := _on_board(LEAF.end.x, LEAF.position.y)
	var c := _on_board(LEAF.end.x, LEAF.end.y)
	var d := _on_board(LEAF.position.x, LEAF.end.y)
	var paper := Polygon2D.new()
	paper.name = "Paper"
	var outline := PackedVector2Array([a, b, c, d])
	if side < 0:
		for i in 4:
			outline[i].x = 2.0 * leaf.pivot_offset.x - outline[i].x
	paper.polygon = outline
	paper.vertex_colors = PackedColorArray([Color("D9C39A"), Color("FFF4D9"), Color("FFF1D2"), Color("CDB488")])
	paper.visible = false
	leaf.add_child(paper)
	var letters := letters_of(p)
	for i in letters.size():
		if (i < 4) != (side > 0):
			continue
		# (What lies nearer to the eye is a little larger.)
		var metre := _on_board(1.0, SPOTS[i].y).x - _on_board(0.0, SPOTS[i].y).x
		var fresh := _new_ids.has(letters[i])
		var photo: Button = LetterPhoto.new().setup(letters[i], PHOTO * metre, LetterPhoto.SKETCH if fresh else -1)
		var at := _on_board(SPOTS[i].x, SPOTS[i].y)
		photo.position = at - Vector2(PHOTO.x, PHOTO.y) * metre * 0.5
		photo.pressed.connect(_on_photo.bind(photo))
		leaf.add_child(photo)
	_root.add_child(leaf)
	_root.move_child(leaf, 2)
	return leaf


func _show_words() -> void:
	var opened := 0
	for letter_id: String in LetterPictures.PICTURES:
		opened += 1 if LetterPictures.is_unlocked(letter_id) else 0
	_count.text = Lang.f("রঙিন %s / ২৮", KidUI.bn(opened))
	say(Lang.f("পাতা %s / ৪ · ছবি ছুঁয়ে হরফ শোনো", KidUI.bn(page)))
	for one: Array in [[_next, page < PAGE_COUNT], [_prev, page > 1]]:
		(one[0] as Button).disabled = not one[1]
		(one[0] as Button).modulate.a = 1.0 if one[1] else 0.35


func say(text: String) -> void:
	_hint.text = text
	var wide := Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
	_hint.add_theme_font_size_override("font_size", int(minf(32.0, 32.0 * 710.0 / maxf(wide, 1.0))))


## Turns the leaf: the one that goes folds up to the middle and comes down on the other side.
func turn(step: int) -> void:
	if _turning or page + step < 1 or page + step > PAGE_COUNT:
		return
	_turning = true
	AudioManager.play_ui_sound(AudioManager.ui_open)
	page += step
	# The next opening lies to the left: the left leaf comes over to the right.
	var goes := -step
	var old_going := _leaves[goes] as Control
	var old_other := _leaves[-goes] as Control
	var under := _make_leaf(goes, page)
	var over := _make_leaf(-goes, page)
	_root.move_child(old_other, 2)
	_root.move_child(under, 2)
	_leaves = {goes: under, -goes: over}
	(old_going.get_node("Paper") as Polygon2D).visible = true
	(over.get_node("Paper") as Polygon2D).visible = true
	_root.move_child(old_going, _hint.get_index() - 1)
	_root.move_child(over, _hint.get_index() - 1)
	over.scale.x = 0.0
	over.visible = false
	_show_words()
	var fold := create_tween()
	fold.tween_property(old_going, "scale:x", 0.0, TURN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	fold.tween_callback(func() -> void:
		old_going.queue_free()
		over.visible = true)
	fold.tween_property(over, "scale:x", 1.0, TURN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fold.tween_callback(func() -> void:
		old_other.queue_free()
		(over.get_node("Paper") as Polygon2D).visible = false
		_root.move_child(over, 2)
		_turning = false
		_colour_new(0.1))


func _photo(letter_id: String) -> Button:
	for side: int in _leaves:
		var photo := (_leaves[side] as Control).get_node_or_null("Photo_" + letter_id) as Button
		if photo:
			return photo
	return null


## The new ones of this opening get their colours, one after the other.
func _colour_new(delay: float) -> void:
	var here := page
	var i := 0
	for letter_id in letters_of(page):
		if not _new_ids.has(letter_id):
			continue
		get_tree().create_timer(delay + 0.75 * float(i)).timeout.connect(func() -> void:
			var photo := _photo(letter_id)
			if page != here or photo == null or not _new_ids.has(letter_id):
				return
			_new_ids.erase(letter_id)
			photo.set("state", LetterPhoto.COLOUR)
			photo.call("reveal")
			photo.call("bounce", 1.10)
			AudioManager.play_coin_sound()
			var stars := StarBurst.new()
			_root.add_child(stars)
			stars.burst(photo.position + photo.pivot_offset, 16)
			say(Lang.f("নতুন ছবি! %s", LetterPictures.get_caption(letter_id))))
		i += 1


# =============================================================================
# Ways
# =============================================================================

func _on_photo(photo: Button) -> void:
	if _swiped == Engine.get_process_frames() or _turning:
		return
	var letter_id := str(photo.get("letter_id"))
	var letter_name := str(ListenManager.get_letter(letter_id).get("bangla", ""))
	match int(photo.get("state")):
		LetterPhoto.COLOUR:
			AudioManager.play_ui_sound(AudioManager.ui_open)
			photo.call("bounce")
			add_child(PhotoPopup.new().setup(letter_id))
			return
		LetterPhoto.SKETCH:
			if _new_ids.has(letter_id):
				return
			say(Lang.f("%s আর একবার ঠিক ধরলেই ছবিতে রং আসবে", letter_name))
			photo.call("bounce")
		_:
			say(Lang.f("খেলায় %s ঠিক ধরলে এই ছবি আসবে", letter_name))
			photo.call("shake")
	if not ListenManager.play_letter_sound(letter_id, true):
		AudioManager.play_ui_sound(AudioManager.ui_click)


## A finger across the book turns the leaf (a photograph under it is not opened then).
func _input(event: InputEvent) -> void:
	if has_node("PhotoPopup") or not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		_press_x = event.position.x
	elif _press_x != INF:
		var way: float = (event.position.x - _press_x) / maxf(_root.scale.x, 0.01)
		_press_x = INF
		if absf(way) > 130.0:
			_swiped = Engine.get_process_frames()
			turn(1 if way > 0.0 else -1)
			get_viewport().set_input_as_handled()


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	ListenManager.hush_letter()
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
