extends RefCounted
## FamilyPlay - "দুজনে খেলি": playing a run together on one phone.
##
##   solo          - the usual game
##   turns         - পালা করে: the child and a grown-up (or brother, sister)
##                   take turns, one gate each; the top says whose turn it
##                   is and praise uses that name. Right answers count
##                   together ("দুজনে মিলে"); only the child's turns go into
##                   the learning report.
##   grownup_says  - বড়রা বলে: the phone stays quiet; the grown-up reads the
##                   letter's name from the top and says it aloud, the child
##                   picks the path. The speaker button still plays it.
##
## The choice lasts until the app closes (it is not saved), so the next
## day starts as the usual game.

const SOLO := "solo"
const TURNS := "turns"
const GROWNUP_SAYS := "grownup_says"

## Who plays with the child (the grown-up picks).
const PARTNERS: Array[String] = ["আম্মু", "আব্বু", "ভাইয়া", "আপু", "দাদু", "নানু"]

static var mode: String = SOLO
static var partner: String = "আম্মু"
static var partner_turn: bool = false


static func set_mode(new_mode: String, new_partner: String = "") -> void:
	mode = new_mode if [SOLO, TURNS, GROWNUP_SAYS].has(new_mode) else SOLO
	if not new_partner.is_empty():
		partner = new_partner
	partner_turn = false


static func is_together() -> bool:
	return mode != SOLO


## Name of whoever answers the next gate in turns mode.
static func get_turn_name(child_name: String) -> String:
	return partner if partner_turn else child_name


static func next_turn() -> void:
	if mode == TURNS:
		partner_turn = not partner_turn


## Short label for the map's play button.
static func get_mode_label() -> String:
	match mode:
		TURNS:
			return Lang.f("দুজনে: %s", partner)
		GROWNUP_SAYS:
			return "বড়রা বলবে"
	return ""
