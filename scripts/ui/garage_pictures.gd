extends RefCounted
## GaragePictures - the small pictures of all rides, taken of the real models by tools/godot/ride_thumbs.tscn.
## One picture for all: the garage never loads five cars to show five cards.

const FILE := "res://assets/premium/ui/garage/T_Rides.png"
const CELL := Vector2i(256, 180)
const COLUMNS := 4
const ORDER: Array[String] = ["jeep", "mini", "cng", "pickup", "sports", "bicycle", "scooter", "rickshaw", "motorbike", "dingi", "painted", "sail", "fishing", "small"]


static func pic(id: String, box: Vector2, at: Vector2) -> TextureRect:
	var part := AtlasTexture.new()
	part.atlas = load(FILE)
	var i := maxi(ORDER.find(id), 0)
	part.region = Rect2(Vector2(i % COLUMNS, i / COLUMNS) * Vector2(CELL), Vector2(CELL))
	var node := TextureRect.new()
	node.texture = part
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = at
	node.size = box
	return node
