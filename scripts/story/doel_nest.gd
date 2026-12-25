extends RefCounted
## DoelNest - "দোয়েলের বাসা", the doel's nest on the stage map.
##
## Every level the child finishes for the first time brings one thing for the
## nest (straw, a feather, kash flowers, a leaf, ...). The child puts it in
## the nest wherever they like, and the doel sings. Playing a level again
## gives nothing more, so there is nothing to grind for, and nothing is ever
## taken away.
##
## Kept in the setting "doel_nest": {"placed": [[kind, x, y, rot], ...]}
## with x, y relative to the nest's centre (1600x900 screen units).

const KEY := "doel_nest"
## Kind id -> Bangla name. Items come in this order, one per finished level.
const KINDS: Array[String] = ["straw", "feather", "kash", "leaf", "cotton", "twig", "joba", "bokul"]
const NAMES: Dictionary = {
	"straw": "খড়",
	"feather": "পালক",
	"kash": "কাশফুল",
	"leaf": "পাতা",
	"cotton": "শিমুল তুলো",
	"twig": "শুকনো ডাল",
	"joba": "জবা ফুল",
	"bokul": "বকুল ফুল",
}
## Kind -> the village's model of it (PremiumMeshes), and their pictures on the page's tray.
const MODELS := {"straw": "straw", "feather": "thing_feather", "kash": "thing_kash", "leaf": "thing_leaf", "cotton": "cotton", "twig": "twigs", "joba": "thing_joba", "bokul": "thing_bokul"}
const ICONS := "res://assets/premium/ui/album/T_NestThings.png"
const ICON := 224


static func icon(kind: String) -> AtlasTexture:
	var part := AtlasTexture.new()
	part.atlas = load(ICONS)
	part.region = Rect2(ICON * maxi(KINDS.find(kind), 0), 0, ICON, ICON)
	return part


## Levels finished at least once (any stars), over all stages.
static func get_earned_count() -> int:
	var count := 0
	for stage in range(1, ListenManager.get_stage_count() + 1):
		for level in range(1, ListenManager.get_level_count() + 1):
			if ListenManager.get_stage_level_stars(stage, level) > 0:
				count += 1
	return count


static func get_placed() -> Array:
	var raw = SaveManager.get_setting(KEY, {})
	if not (raw is Dictionary):
		return []
	var placed = (raw as Dictionary).get("placed", [])
	var out: Array = []
	if placed is Array:
		for item in placed:
			if item is Array and (item as Array).size() >= 4:
				out.append(item)
	return out


static func get_pending_count() -> int:
	return maxi(0, get_earned_count() - get_placed().size())


## The kind of the next thing waiting to go in the nest.
static func get_next_kind() -> String:
	return KINDS[get_placed().size() % KINDS.size()]


static func item_name(kind: String) -> String:
	return str(NAMES.get(kind, ""))


## Puts the next waiting thing at pos (relative to the nest's centre).
## Returns false when nothing is waiting.
static func place_next(pos: Vector2, rot: float) -> bool:
	if get_pending_count() <= 0:
		return false
	var placed := get_placed()
	placed.append([get_next_kind(), pos.x, pos.y, rot])
	SaveManager.set_setting(KEY, {"placed": placed})
	SaveManager.save_now()
	return true
