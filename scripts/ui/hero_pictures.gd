extends RefCounted
## HeroPictures - the small pictures of the outfits on "আমার হিরো", taken of
## the real models by tools/godot/hero_thumbs.tscn. One picture for all, so
## the page does not have to load six children to show six cards.

const FILE := "res://assets/premium/ui/hero/T_HeroThumbs.png"
const SHEET := Vector2i(1152, 768)
const PLACES := {
	"bd_panjabi": Rect2i(2, 2, 296, 380), "bd_lungi": Rect2i(302, 2, 296, 380), "bd_school": Rect2i(602, 2, 296, 380),
	"bd_salwar": Rect2i(2, 386, 296, 380), "bd_frock": Rect2i(302, 386, 296, 380), "bd_school_girl": Rect2i(602, 386, 296, 380),
	"face_bd_panjabi": Rect2i(904, 2, 246, 246), "face_bd_salwar": Rect2i(904, 252, 246, 246),
}


static func pic(id: String, box: Vector2, at: Vector2) -> TextureRect:
	var part := AtlasTexture.new()
	part.atlas = load(FILE)
	part.region = Rect2(PLACES[id])
	var node := TextureRect.new()
	node.texture = part
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = at
	node.size = box
	return node
