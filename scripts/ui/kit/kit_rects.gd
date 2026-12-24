extends RefCounted
## Written by tools/ui/kit.py: where each piece of T_UIKit.png is, in pixels.

const SCALE := 1.5
const RECTS := {
	"card": Rect2(280, 708, 240, 240),
	"disc_blue": Rect2(552, 436, 264, 264),
	"disc_coral": Rect2(824, 436, 264, 264),
	"disc_cream": Rect2(1368, 436, 264, 264),
	"disc_green": Rect2(8, 436, 264, 264),
	"disc_lip": Rect2(1640, 436, 264, 264),
	"disc_purple": Rect2(280, 436, 264, 264),
	"disc_red": Rect2(1096, 436, 264, 264),
	"glow": Rect2(677, 980, 135, 135),
	"i_book": Rect2(1316, 708, 186, 186),
	"i_kite": Rect2(1704, 708, 186, 186),
	"i_map": Rect2(1510, 708, 186, 186),
	"panel": Rect2(8, 8, 420, 420),
	"pill_cream": Rect2(474, 980, 195, 138),
	"pill_green": Rect2(8, 980, 225, 174),
	"pill_red": Rect2(241, 980, 225, 174),
	"play": Rect2(436, 8, 669, 339),
	"play_lip": Rect2(1113, 8, 669, 339),
	"ribbon": Rect2(528, 708, 780, 207),
	"ring": Rect2(8, 708, 264, 264),
	"s_check": Rect2(1758, 980, 126, 126),
	"s_cross": Rect2(1490, 980, 126, 126),
	"s_gear": Rect2(1222, 980, 126, 126),
	"s_hanger": Rect2(1356, 980, 126, 126),
	"s_help": Rect2(820, 980, 126, 126),
	"s_play": Rect2(1624, 980, 126, 126),
	"s_sound_off": Rect2(1088, 980, 126, 126),
	"s_sound_on": Rect2(954, 980, 126, 126),
	"star": Rect2(1892, 980, 126, 126),
	"tail": Rect2(8, 1162, 90, 75),
}
## Edges that keep their size when a piece grows: left, top, right, bottom.
const PATCH := {
	"card": [90, 84, 90, 96],
	"panel": [156, 147, 156, 171],
	"pill_cream": [75, 63, 75, 69],
	"pill_green": [90, 75, 90, 78],
	"pill_red": [90, 75, 90, 78],
	"ribbon": [195, 0, 195, 0],
}
