extends RefCounted
## GamePictures - the pictures on the four cards of খেলাঘর: one sheet, taken of the games' own
## places and models by tools/godot/play_thumbs.tscn, so the page loads no 3D for them.

const FILE := "res://assets/premium/ui/play/T_Games.png"
const ONE := Vector2i(512, 600)
const GAMES: Array[String] = ["firefly", "boat_race", "butterfly", "trace"]


static func picture(id: String, box: Vector2, at: Vector2) -> TextureRect:
	var i := maxi(GAMES.find(id), 0)
	var part := AtlasTexture.new()
	part.atlas = load(FILE)
	part.region = Rect2(Vector2(Vector2i(i % 2, i / 2) * ONE), ONE)
	var node := TextureRect.new()
	node.name = "Picture"
	node.texture = part
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = at
	node.size = box
	return node
