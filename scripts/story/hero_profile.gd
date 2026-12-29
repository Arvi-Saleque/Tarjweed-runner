extends RefCounted
## HeroProfile - the child's own hero: boy or girl, outfit, colour, name.
##
## Kept in the setting "hero_profile":
##   {"created": bool, "outfit": id, "color": index, "name": text}
## The outfit is also the runner variant (GameManager.current_player_variant),
## so the game, the map and the stories all show the same hero.
## The name is typed by a grown-up and may be empty; then the doel says
## "বন্ধু" (friend).

const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")

const KEY := "hero_profile"
const MAX_NAME_LENGTH := 14
## Four colours of each outfit and the three festival gifts: 0 to 6.
const LAST_COLOR := 6
const DEFAULT_CALL_NAME := "বন্ধু"


static func get_profile() -> Dictionary:
	var raw = SaveManager.get_setting(KEY, {})
	var profile: Dictionary = (raw as Dictionary).duplicate() if raw is Dictionary else {}
	var outfit := str(profile.get("outfit", ""))
	if not PlayerOutfits.is_outfit(outfit):
		var current := str(GameManager.current_player_variant)
		outfit = current if PlayerOutfits.is_outfit(current) else PlayerOutfits.DEFAULT_OUTFIT
	profile["outfit"] = outfit
	profile["gender"] = "girl" if PlayerOutfits.is_girl_outfit(outfit) else "boy"
	profile["color"] = clampi(int(profile.get("color", 0)), 0, LAST_COLOR)
	profile["name"] = str(profile.get("name", "")).strip_edges()
	profile["created"] = bool(profile.get("created", false))
	return profile


## True once the child has made their hero (the maker shows once, on the map).
static func is_created() -> bool:
	return bool(get_profile().get("created", false))


static func save_profile(outfit: String, color_index: int, hero_name: String) -> void:
	if not PlayerOutfits.is_outfit(outfit):
		outfit = PlayerOutfits.DEFAULT_OUTFIT
	var clean_name := hero_name.strip_edges().left(MAX_NAME_LENGTH)
	SaveManager.set_setting(KEY, {
		"created": true,
		"outfit": outfit,
		"color": clampi(color_index, 0, LAST_COLOR),
		"name": clean_name,
	})
	GameManager.current_player_variant = outfit
	SaveManager.set_selected_runner_id(outfit)
	SaveManager.save_now()


static func get_outfit() -> String:
	return str(get_profile().get("outfit", PlayerOutfits.DEFAULT_OUTFIT))


static func get_color_index() -> int:
	return int(get_profile().get("color", 0))


static func is_girl() -> bool:
	return str(get_profile().get("gender", "boy")) == "girl"


## The outfit's picked colour (for drawings of the hero in stories).
static func get_main_color() -> Color:
	return PlayerOutfits.get_color(get_outfit(), get_color_index())


## The typed name, or "" when none was typed.
static func get_hero_name() -> String:
	return str(get_profile().get("name", ""))


## What the doel calls the hero: the name, or "বন্ধু".
static func get_call_name() -> String:
	var hero_name := get_hero_name()
	return hero_name if not hero_name.is_empty() else Lang.t(DEFAULT_CALL_NAME)


## "সাবাশ, আয়েশা!" with a name, plain "সাবাশ!" without one.
static func get_praise() -> String:
	var hero_name := get_hero_name()
	if hero_name.is_empty():
		return "সাবাশ!"
	return Lang.f("সাবাশ, %s!", hero_name)


## Puts the hero's name into a story line ("{name}").
static func fill_name(text: String) -> String:
	var out := Lang.t(text).replace("{name}", get_call_name())
	return out if get_call_name() != "my friend" else out.replace("My friend, my friend", "My friend")
