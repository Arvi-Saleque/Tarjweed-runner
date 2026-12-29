extends "res://scripts/ui/kit/popup.gd"
## FamilyModePopup - "দুজনে খেলি": how the next runs are played. Alone; taking turns with somebody of
## the family (six faces to pick from); or the grown-up says the letter and the child finds
## it. "ঠিক আছে" counts; until the app is closed, as always (FamilyPlay keeps nothing).

signal chosen(mode: String, partner: String)

const FamilyPlay = preload("res://scripts/family/family_play.gd")
const Pictures = preload("res://scripts/ui/family_pictures.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const HeroPictures = preload("res://scripts/ui/hero_pictures.gd")
const WAYS: Array = [
	[FamilyPlay.SOLO, "একা খেলি", "আগের মতোই"],
	[FamilyPlay.TURNS, "পালা করে খেলি", "একটা হরফ তুমি, পরেরটা সে"],
	[FamilyPlay.GROWNUP_SAYS, "বড়রা বলবে, আমি দেখাব", "বড়রা হরফ বলবে, তুমি সেই পথে"],
]
const CARD := Vector2(376, 268)
const FACE := Vector2(168, 200)

var mode: String = FamilyPlay.SOLO
var partner: String = ""
var _cards: Dictionary = {}
var _faces: Dictionary = {}
var _row: Control
var _ask: Label
var _tip: Label


func _init() -> void:
	box = Vector2(1260, 772)
	title = "কীভাবে খেলবে?"
	name = "ModePopup"
	mode = FamilyPlay.mode
	partner = FamilyPlay.partner


func _fill() -> void:
	for i in WAYS.size():
		var way: Array = WAYS[i]
		var card: Button = Kit.CardButton.new().setup(CARD, false)
		card.name = "Mode_%s" % way[0]
		card.position = Vector2(48.0 + (CARD.x + 18.0) * float(i), 62)
		var face := card.get("face") as Control
		match str(way[0]):
			FamilyPlay.SOLO:
				face.add_child(_me(Vector2(150, 150), Vector2(113, 12)))
			FamilyPlay.TURNS:
				face.add_child(_me(Vector2(140, 140), Vector2(52, 16)))
				face.add_child(Kit.pic("s_turn_right", Vector2(56, 56), Vector2(160, 60)))
				face.get_child(-1).modulate = Kit.GREEN
				face.add_child(_round(partner, Vector2(128, 128), Vector2(208, 22), "Partner"))
			_:
				face.add_child(_round("আম্মু", Vector2(128, 128), Vector2(74, 22), "Says"))
				face.add_child(Kit.pic("i_waves", Vector2(80, 100), Vector2(212, 36)))
		var word := Kit.label(str(way[1]), 33)
		word.position = Vector2(8, 162)
		word.size = Vector2(CARD.x - 16.0, 50)
		word.add_theme_font_size_override("font_size", int(minf(33.0, 33.0 * (CARD.x - 30.0) / Kit.font().get_string_size(Lang.t(word.text), HORIZONTAL_ALIGNMENT_LEFT, -1, 33).x)))
		face.add_child(word)
		var under := Kit.label(str(way[2]), 24, Color("8A5A10"))
		under.position = Vector2(8, 212)
		under.size = Vector2(CARD.x - 16.0, 38)
		face.add_child(under)
		card.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_switch)
			mode = str(way[0])
			_show())
		panel.add_child(card)
		_cards[way[0]] = card
	_ask = Kit.label("কার সাথে?", 36)
	_ask.position = Vector2(40, 346)
	_ask.size = Vector2(box.x - 80.0, 54)
	panel.add_child(_ask)
	_row = Control.new()
	_row.name = "Partners"
	_row.position = Vector2(48, 402)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_row)
	for i in FamilyPlay.PARTNERS.size():
		var who := FamilyPlay.PARTNERS[i]
		var card: Button = Kit.CardButton.new().setup(FACE, false)
		card.name = "Partner_%d" % i
		card.position = Vector2((FACE.x + 31.0) * float(i), 0)
		var face := card.get("face") as Control
		face.add_child(_round(who, Vector2(124, 124), Vector2(22, 14), "Face"))
		(card.get("tick") as Control).scale = Vector2.ONE * 0.8
		face.move_child(card.get("tick"), -1)
		var word := Kit.label(who, 32)
		word.position = Vector2(4, 142)
		word.size = Vector2(FACE.x - 8.0, 46)
		face.add_child(word)
		card.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_switch)
			partner = who
			mode = FamilyPlay.TURNS
			_show())
		_row.add_child(card)
		_faces[who] = card
	_tip = Kit.label("হোমে \"খেলি\" চাপলেই এভাবে খেলা হবে। গেম বন্ধ করলে আবার একা খেলা।", 26, Color("4C6A5E"))
	_tip.position = Vector2(40, 612)
	_tip.size = Vector2(box.x - 80.0, 42)
	panel.add_child(_tip)
	var ok: Button = Kit.PillButton.new().setup("ঠিক আছে", "green", Vector2(380, 100), 46, "s_check")
	ok.name = "Ok"
	ok.position = Vector2((box.x - 380.0) * 0.5, 656)
	ok.pressed.connect(func() -> void:
		if _closing:
			return
		_closing = true
		AudioManager.play_ui_sound(AudioManager.ui_click)
		chosen.emit(mode, partner if mode == FamilyPlay.TURNS else "")
		queue_free())
	panel.add_child(ok)
	_show()


func _show() -> void:
	for key: String in _cards:
		(_cards[key] as Button).call("set_on", key == mode)
	for who: String in _faces:
		(_faces[who] as Button).call("set_on", mode == FamilyPlay.TURNS and who == partner)
	# The faces belong to playing in turns; with the others they wait, pale (a tap on one chooses turns).
	var on := mode == FamilyPlay.TURNS
	_row.modulate.a = 1.0 if on else 0.42
	_ask.modulate.a = 1.0 if on else 0.42
	var card := (_cards[FamilyPlay.TURNS] as Button).get("face") as Control
	var old := card.get_node_or_null("Partner")
	if old:
		var at := old.get_index()
		old.free()
		var new_face := _round(partner, Vector2(128, 128), Vector2(208, 22), "Partner")
		card.add_child(new_face)
		card.move_child(new_face, at)


## The child's own hero, as it is dressed (the small picture of the outfit).
func _me(room: Vector2, at: Vector2) -> Control:
	return HeroPictures.pic(HeroProfile.get_outfit(), room, at)


## A face of the family in a round golden frame.
static func _round(who: String, room: Vector2, at: Vector2, node_name: String) -> Control:
	var holder := Control.new()
	holder.name = node_name
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.position = at
	holder.size = room
	var picture := Pictures.face(who, room, Vector2.ZERO)
	var cut := ShaderMaterial.new()
	cut.shader = _circle()
	picture.material = cut
	holder.add_child(picture)
	holder.add_child(Kit.pic("ring", room * 1.17, room * -0.085))
	return holder


static func _circle() -> Shader:
	var shader := Shader.new()
	# (UV runs over the whole sheet: the place inside the picture comes from the vertex.)
	shader.code = "shader_type canvas_item;\nvarying vec2 at;\nvoid vertex() { at = vec2(float(VERTEX_ID == 1 || VERTEX_ID == 2), float(VERTEX_ID == 2 || VERTEX_ID == 3)); }\nvoid fragment() { COLOR = texture(TEXTURE, UV); COLOR.a *= 1.0 - smoothstep(0.46, 0.475, distance(at, vec2(0.5))); }"
	return shader
