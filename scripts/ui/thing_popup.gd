extends "res://scripts/ui/kit/popup.gd"
## ThingPopup - one thing of "আমার সংগ্রহ" from near, with its name and the mission it came
## from; one not won yet stays a shadow and says which mission brings it.

const Rewards = preload("res://scripts/learning/rewards.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")
const SunRays = preload("res://scripts/ui/kit/sun_rays.gd")

var _id: String = ""
var _got: bool = false


func show_thing(id: String, got: bool) -> Control:
	_id = id
	_got = got
	name = "ThingPopup"
	box = Vector2(820, 690)
	return self


func _fill() -> void:
	var middle := Vector2(box.x * 0.5, 266)
	if _got:
		var rays := Control.new()
		rays.set_script(SunRays)
		rays.set("color", Color(1.0, 0.80, 0.30, 0.42))
		rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rays.size = Vector2(470, 470)
		rays.position = middle - rays.size * 0.5
		rays.clip_contents = true
		panel.add_child(rays)
	var art := TextureRect.new()
	art.name = "Picture"
	art.texture = CollectibleArt.picture(Rewards.look_of(_id))
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.size = Vector2(380, 380)
	art.pivot_offset = art.size * 0.5
	art.position = middle - art.size * 0.5
	panel.add_child(art)
	var mission: Dictionary = Curriculum.mission(Rewards.mission_of(_id))
	var world: Dictionary = Curriculum.world(Curriculum.world_of(mission))
	var name_label := Kit.label(Rewards.name_of(_id) if _got else "এটা এখনো আসেনি", 60)
	name_label.name = "Name"
	name_label.position = Vector2(30, 470)
	name_label.size = Vector2(box.x - 60.0, 88)
	panel.add_child(name_label)
	var from := Kit.label(Lang.f("%s, মিশন %s: %s", [world.get("name", ""), KidUI.bn(Curriculum.mission_index(Rewards.mission_of(_id)) + 1), mission.get("title", "")]), 32, Color("8A5A10"))
	from.name = "From"
	from.position = Vector2(30, 556)
	from.size = Vector2(box.x - 60.0, 52)
	var wide := Kit.font().get_string_size(Lang.t(from.text), HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
	if wide > from.size.x:
		from.add_theme_font_size_override("font_size", int(32.0 * from.size.x / wide))
	panel.add_child(from)
	var more := Kit.label("এই মিশনটা শেষ করে পেয়েছ" if _got else "এই মিশনটা শেষ করলে পাবে", 28, Color("4C6A5E"))
	more.position = Vector2(30, 606)
	more.size = Vector2(box.x - 60.0, 46)
	panel.add_child(more)
	if _got:
		KidUI.pop_in(art)
		KidUI.bob(art, 10.0, 1.8)
	else:
		art.modulate = Color(0.16, 0.20, 0.18, 0.38)
		panel.add_child(Kit.pic("i_lock", Vector2(130, 130), middle + Vector2(40, 40)))
