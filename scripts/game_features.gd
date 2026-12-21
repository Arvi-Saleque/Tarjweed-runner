extends RefCounted
## GameFeatures - what this game is.
##
## This is the children's learning game only (Letters mode and the Learning
## Worlds). The old endless run, Quiz, voice mode, runner chooser and
## leaderboard were removed; Extreme Adventure is its own game (git branch
## extreme/full-game).

## Always true here: the player only sees the children's learning game.
const LETTERS_ONLY := true


## The mode a run uses.
static func default_mode() -> String:
	return "listen"


## True when the player may pick this mode id (only the letters game).
static func is_mode_enabled(mode_id: String) -> bool:
	return mode_id == "listen"
