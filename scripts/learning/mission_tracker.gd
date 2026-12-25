extends Control
## MissionTracker - the story goal of a Learning World mission run in the run's HUD (top right): every
## right letter adds a piece. A bridge gets its bamboo, parcels are packed, gems fill the box, fireflies
## light up, balloons go up at a festival. It never takes a piece away.

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
## Little pictures of the game's own models (tools/godot/goal_pictures.tscn); the last four are for the
## feast days (FestivalBadge).
const SHEET := "res://assets/premium/ui/play/T_Goals.png"
const PIECE := 128
const PIECES: Array[String] = ["plank", "parcel", "gem", "balloon", "firefly", "sky_balloon", "crescent", "kite", "flag", "lantern"]
const OF_KIND := {"bridge": "plank", "delivery": "parcel", "treasure": "gem", "festival": "balloon", "fireflies": "firefly", "plane": "sky_balloon"}
const BOX := Vector2(330, 150)

var kind: String = "bridge"
var target: int = 6
var filled: int = 0
var _row: Control
var _pictures: Array[TextureRect] = []


static func piece(of: String, wide: float) -> TextureRect:
	var part := AtlasTexture.new()
	part.atlas = load(SHEET)
	part.region = Rect2(PIECE * maxi(PIECES.find(of), 0), 0, PIECE, PIECE)
	var node := TextureRect.new()
	node.texture = part
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.size = Vector2(wide, wide)
	node.pivot_offset = node.size * 0.5
	return node


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = BOX
	size = BOX
	add_child(Kit.patch("card", BOX + Vector2(28, 28), Vector2(-14, -10)))
	var title := Kit.label(str(Curriculum.KIND_NAMES.get(kind, "")), 34)
	title.name = "Title"
	title.position = Vector2(0, 2)
	title.size = Vector2(BOX.x, 56)
	add_child(title)
	_row = Control.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_row)
	_lay_out()
	ListenManager.progress_changed.connect(_on_progress)


func _exit_tree() -> void:
	if ListenManager.progress_changed.is_connected(_on_progress):
		ListenManager.progress_changed.disconnect(_on_progress)


## One place for every piece; the ones to come are pale.
func _lay_out() -> void:
	for old in _pictures:
		old.queue_free()
	_pictures.clear()
	var step := (BOX.x - 28.0) / float(target)
	var wide := minf(step * 1.12, 78.0)
	for i in target:
		var picture := piece(str(OF_KIND.get(kind, "gem")), wide)
		picture.position = Vector2(14.0 + step * (float(i) + 0.5) - wide * 0.5, 100.0 - wide * 0.5 + (5.0 if i % 2 else -5.0))
		_row.add_child(picture)
		_pictures.append(picture)
	_colour()


func _colour() -> void:
	for i in _pictures.size():
		_pictures[i].modulate = Color.WHITE if i < filled else Color(0.45, 0.42, 0.36, 0.28)


func _on_progress(count: int, needed: int) -> void:
	if maxi(1, needed) != target:
		target = maxi(1, needed)
		_lay_out()
	var more := count > filled
	filled = clampi(count, 0, target)
	_colour()
	if more and filled > 0:
		var newest := _pictures[filled - 1]
		newest.scale = Vector2.ONE * 1.7
		newest.create_tween().tween_property(newest, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
