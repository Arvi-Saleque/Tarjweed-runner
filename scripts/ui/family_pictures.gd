extends RefCounted
## FamilyPictures - small pictures taken of the game itself: the faces of a family (six of the village's
## people), the seven Worlds' islands and the six steps of a mission. One sheet each, made by
## tools/godot/family_thumbs.tscn (the steps: tools/ui/step_thumbs.py), so a page loads no 3D for them.

const DIR := "res://assets/premium/ui/family/"
## Who is who -> the villager.
const FACES := {"আম্মু": "mother", "আব্বু": "visitor_man", "ভাইয়া": "student_boy", "আপু": "visitor_woman", "দাদু": "elder", "নানু": "tea_worker"}
const FACE := Vector2i(256, 256)
const WORLD := Vector2i(640, 384)
const STEP := Vector2i(480, 300)
const STEPS: Array[String] = ["intro", "practice", "run", "special", "check", "celebrate"]


static func face(who: String, box: Vector2, at: Vector2) -> TextureRect:
	return _part("T_Faces.png", Rect2(Vector2(FACE.x * maxi(FACES.keys().find(who), 0), 0), FACE), box, at)


## The island of World `index` (0..6).
static func world(index: int, box: Vector2, at: Vector2) -> TextureRect:
	return _part("T_Worlds.png", Rect2(Vector2(Vector2i(index % 2, index / 2) * WORLD), WORLD), box, at)


static func step(id: String, box: Vector2, at: Vector2) -> TextureRect:
	var i := maxi(STEPS.find(id), 0)
	return _part("T_Steps.png", Rect2(Vector2(Vector2i(i % 2, i / 2) * STEP), STEP), box, at)


static func _part(file: String, region: Rect2, box: Vector2, at: Vector2) -> TextureRect:
	var part := AtlasTexture.new()
	part.atlas = load(DIR + file)
	part.region = region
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
