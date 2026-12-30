extends RefCounted
## Skills - what a question really asks of the child. One list for all games of stages 2 and 3, so that what is heard is never written down as seen (Mastery.record). A game of stage 1 says it itself
## (MiniGame.skill). Where one game asks different things, it answers skill_now() itself, or tells mark() what this answer was.
##
## A skill is "kind" or "kind:ear": the second when the names were heard and the ear was needed to answer. The kinds:
const AUDIO := "audio"                    # a name is heard, its letter (or murakkab) is found among others
const VISUAL := "visual"                  # the same shape, or the one that is not the same
const CONTEXT := "context"                # a letter in its joined shape: whose is it, or which shape belongs here
const PLACE := "place"                    # where it sits; which letter stands at a place
const SEQUENCE := "sequence"              # letters in their order: put together, or the right row
const JOINING := "joining"                # who holds whose hand
const ERROR := "error"                    # what is wrong here
## These prove nothing alone (Mastery): practice, what the child says of itself, what was only shown.
const PRACTICE := "practice"
const SELF := "self"
const SHOWN := "shown"

const KINDS: Array[String] = [AUDIO, VISUAL, CONTEXT, PLACE, SEQUENCE, JOINING, ERROR]
const NAMES := {AUDIO: "শুনে চেনা", VISUAL: "দেখে চেনা", CONTEXT: "জোড়া রূপ চেনা", PLACE: "জায়গা চেনা", SEQUENCE: "সাজানো", JOINING: "হাত ধরার নিয়ম", ERROR: "ভুল ধরা"}

## By the name of the script. What is not here counts like the game it is built on (shape_build, mk_make, mk_pick ...).
const OF := {
	# stage 2
	"shape_game": CONTEXT, "shape_rooms": PLACE, "shape_together": PLACE, "shape_trolley": PLACE, "shape_boxes": CONTEXT, "shape_odd": VISUAL, "shape_stamp": VISUAL,
	"shape_dots": AUDIO, "shape_count": AUDIO, "shape_fish": AUDIO, "shape_pairs": PRACTICE, "shape_stars": PRACTICE, "shape_orbs": PRACTICE,
	# stage 3
	"mk_game": AUDIO, "mk_pick": AUDIO, "mk_make": "sequence:ear", "mk_wagons": "sequence:ear", "mk_discs": "sequence:ear", "mk_groups": "sequence:ear", "mk_open": "place:ear", "mk_lens": "place:ear",
	"mk_ropes": "place:ear", "mk_lamps": PLACE, "mk_differ": VISUAL, "mk_fault": ERROR, "mk_hands": JOINING}
## The kinds of question of the checks of stage 3 (mk_check) and of the building games of stage 2.
const OF_KIND := {"whole": AUDIO, "order": "sequence:ear", "parts": SEQUENCE, "chunk": SEQUENCE, "missing": "place:ear", "first": PLACE, "middle": PLACE, "last": PLACE, "gap": JOINING, "wrong": ERROR, "twice": VISUAL,
	"room": CONTEXT, "where": PLACE, "who": CONTEXT}


## A game of a later stage says in its own script what it asks: const TEACHES := "audio" (one of the kinds above, ":ear" when the ear is needed), or NONE when it asks nothing that could be judged (looking, drawing,
## building). tests/stage_validator.gd wants it to be said.
const NONE := "none"


static func declared(script: Script) -> String:
	return str(says(script, "TEACHES", ""))


## What a game says of itself in a constant of its own or of the script it stands on.
static func says(script: Script, what: String, else_: Variant) -> Variant:
	while script != null:
		var those := script.get_script_constant_map()
		if those.has(what):
			return those[what]
		script = script.get_base_script()
	return else_


## const BREAKS := true: this game takes its things apart, hides, mixes, throws or shows them wrong. Then what is protected (StageBook.is_protected) never gets into it, whatever the level says.
static func breaks(script: Script) -> bool:
	return bool(says(script, "BREAKS", false))


static func of_script(script: Script) -> String:
	var said := declared(script)
	if not said.is_empty():
		return PRACTICE if said == NONE else said
	while script != null:
		var name_ := script.resource_path.get_file().get_basename()
		if OF.has(name_):
			return OF[name_]
		script = script.get_base_script()
	return VISUAL


static func kind(skill: String) -> String:
	return skill.get_slice(":", 0)


## Was the ear needed?
static func by_ear(skill: String) -> bool:
	return skill == AUDIO or skill.ends_with(":ear")


## Can it say anything about what the child knows alone?
static func proves(skill: String) -> bool:
	return kind(skill) in KINDS
