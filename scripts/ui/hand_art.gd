extends RefCounted
## HandArt - a friendly pointing hand drawn in code (no image file): the
## index finger up, the other fingers curled, a thumb at the side, a soft
## outline. Its fingertip is at `tip`. Used by Doel's tours and the games'
## "do it like this" hint, so the child sees one hand everywhere.

const SKIN := Color("FFE3C4")
const SKIN_SHADE := Color("F2C79E")
const LINE := Color("7A4A2A")


## `press` 0..1 squashes the finger a little (a tap); `alpha` fades it.
static func draw(ci: CanvasItem, tip: Vector2, scale: float = 1.0, alpha: float = 1.0, press: float = 0.0) -> void:
	var s := scale
	var skin := SKIN
	skin.a = alpha
	var shade := SKIN_SHADE
	shade.a = alpha
	var line := LINE
	line.a = alpha * 0.9
	var shadow := Color(0, 0, 0, 0.18 * alpha)
	var o := tip + Vector2(0, 6.0 * press) * s
	# Shadow under the hand.
	_round_rect(ci, Rect2(o + Vector2(-20, 70) * s + Vector2(8, 10) * s, Vector2(84, 74) * s), 26.0 * s, shadow)
	# Index finger (from the tip down to the palm).
	var finger := Rect2(o + Vector2(-13, 0) * s, Vector2(26, 86 - 10.0 * press) * s)
	_round_rect(ci, finger.grow(4.0 * s), 16.0 * s, line)
	# Palm with the curled fingers.
	var palm := Rect2(o + Vector2(-20, 62) * s, Vector2(84, 74) * s)
	_round_rect(ci, palm.grow(4.0 * s), 28.0 * s, line)
	# Thumb on the left.
	var thumb_a := o + Vector2(-20, 92) * s
	var thumb_b := o + Vector2(-44, 70) * s
	ci.draw_line(thumb_a, thumb_b, line, 30.0 * s)
	ci.draw_circle(thumb_b, 15.0 * s, line)
	ci.draw_line(thumb_a, thumb_b, skin, 22.0 * s)
	ci.draw_circle(thumb_b, 11.0 * s, skin)
	_round_rect(ci, palm, 26.0 * s, skin)
	_round_rect(ci, finger, 13.0 * s, skin)
	# Curled fingers: three bumps on top of the palm, right of the finger.
	for k in 3:
		var c := o + Vector2(24.0 + 15.0 * k, 66.0) * s
		ci.draw_circle(c, 12.0 * s, line)
		ci.draw_circle(c, 9.0 * s, shade)
	# A nail on the fingertip, and a cuff.
	_round_rect(ci, Rect2(o + Vector2(-7, 5) * s, Vector2(14, 14) * s), 6.0 * s, Color(1, 1, 1, 0.55 * alpha))
	var cuff := Rect2(o + Vector2(-16, 128) * s, Vector2(76, 22) * s)
	_round_rect(ci, cuff.grow(3.0 * s), 10.0 * s, line)
	_round_rect(ci, cuff, 9.0 * s, Color(0.35, 0.62, 0.85, alpha))


## A ring that grows and fades where the finger presses.
static func draw_ripple(ci: CanvasItem, at: Vector2, phase: float, scale: float = 1.0) -> void:
	var r := (18.0 + 46.0 * phase) * scale
	ci.draw_arc(at, r, 0.0, TAU, 40, Color(1, 0.95, 0.55, 0.9 * (1.0 - phase)), 7.0 * scale, true)


static func _round_rect(ci: CanvasItem, rect: Rect2, radius: float, color: Color) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(int(radius))
	box.anti_aliasing = true
	ci.draw_style_box(box, rect)
