extends RefCounted
## BugArt - fireflies (জোনাকি) and butterflies (প্রজাপতি) drawn in code, for
## the mini-games, the run's jar counter and the small menu pictures.
##
## A firefly is a real little beetle: a dark head with two feelers, a striped
## back, two see-through wings that flap, and a big round tail that glows and
## softly blinks. A letter can sit inside the glowing tail. A butterfly has
## four coloured wings that open and close, a thin body and feelers; a letter
## can sit on its wings.

const GLOW := Color("FFF27A")
const GLOW_WARM := Color("FFD84A")
const BODY := Color("2A2418")
const BACK := Color("C0562E")
const WING := Color(0.86, 0.93, 1.0, 0.55)
const WING_EDGE := Color(1.0, 1.0, 1.0, 0.8)


## Draws a firefly facing up, centred on `c`. `s` is about the full height
## in pixels. `t` (seconds) makes the wings flap and the tail blink; give
## each firefly its own `phase` so they don't blink together. Returns the
## centre and radius of the glowing tail (for a letter).
static func firefly(ci: CanvasItem, c: Vector2, s: float, t: float = 0.0, phase: float = 0.0,
		glow_boost: float = 0.0, golden: bool = false) -> Vector3:
	var blink: float = 0.72 + 0.28 * sin(t * 3.1 + phase) + glow_boost
	var glow_color: Color = GLOW_WARM if golden else GLOW
	var tail_c := c + Vector2(0, s * 0.18)
	var tail_r: float = s * 0.30
	# Soft halo round the tail.
	for k in 4:
		var f: float = 1.0 - float(k) * 0.22
		ci.draw_circle(tail_c, tail_r * (1.0 + 0.9 * f), Color(glow_color, 0.10 * blink * f))
	# Wings (behind the body): flap by squashing them sideways.
	var flap: float = 0.55 + 0.45 * absf(sin(t * 18.0 + phase))
	for side: float in [-1.0, 1.0]:
		var root := c + Vector2(side * s * 0.06, -s * 0.12)
		var tip := root + Vector2(side * s * 0.42 * flap, -s * 0.02)
		var pts := PackedVector2Array()
		for i in 12:
			var a: float = TAU * float(i) / 12.0
			pts.append((root + tip) * 0.5 + Vector2(cos(a) * s * 0.22 * flap, sin(a) * s * 0.11).rotated(side * 0.35))
		ci.draw_colored_polygon(pts, WING)
		pts.append(pts[0])
		ci.draw_polyline(pts, WING_EDGE, maxf(1.0, s * 0.012), true)
	# Back (the hard wing cases), with a stripe down the middle.
	_ellipse(ci, c + Vector2(0, -s * 0.10), s * 0.15, s * 0.17, BACK)
	ci.draw_line(c + Vector2(0, -s * 0.25), c + Vector2(0, s * 0.04), BODY, maxf(1.5, s * 0.025))
	# Head and feelers.
	var head := c + Vector2(0, -s * 0.30)
	ci.draw_circle(head, s * 0.09, BODY)
	ci.draw_circle(head + Vector2(-s * 0.04, -s * 0.02), s * 0.022, Color.WHITE)
	ci.draw_circle(head + Vector2(s * 0.04, -s * 0.02), s * 0.022, Color.WHITE)
	for side: float in [-1.0, 1.0]:
		var wave: float = sin(t * 4.0 + phase + side) * s * 0.03
		var mid := head + Vector2(side * s * 0.08, -s * 0.12)
		var end := head + Vector2(side * s * 0.16 + wave, -s * 0.22)
		ci.draw_line(head + Vector2(side * s * 0.03, -s * 0.06), mid, BODY, maxf(1.5, s * 0.018), true)
		ci.draw_line(mid, end, BODY, maxf(1.5, s * 0.018), true)
		ci.draw_circle(end, s * 0.02, BODY)
	# The glowing tail.
	ci.draw_circle(tail_c, tail_r, glow_color.darkened(0.25))
	ci.draw_circle(tail_c, tail_r * 0.92, Color(glow_color, clampf(0.75 + 0.25 * blink, 0.0, 1.0)))
	ci.draw_circle(tail_c + Vector2(-tail_r * 0.3, -tail_r * 0.35), tail_r * 0.22, Color(1, 1, 1, 0.55))
	# Little stripes on the tail end.
	for k in 2:
		var y: float = tail_c.y + tail_r * (0.55 + 0.18 * float(k))
		var half: float = sqrt(maxf(0.0, tail_r * tail_r - pow(y - tail_c.y, 2.0))) * 0.8
		ci.draw_line(Vector2(tail_c.x - half, y), Vector2(tail_c.x + half, y), Color(BODY, 0.35), maxf(1.0, s * 0.012))
	if golden:
		_sparkle(ci, tail_c + Vector2(tail_r * 0.9, -tail_r * 0.9), s * 0.08, Color.WHITE, t)
	return Vector3(tail_c.x, tail_c.y, tail_r)


## Draws a butterfly centred on `c`, about `s` pixels wide. Its wings open and
## close with `t`. Returns the open-wing width factor (0..1) so a caller can
## squash a letter label with the wings.
static func butterfly(ci: CanvasItem, c: Vector2, s: float, t: float = 0.0, phase: float = 0.0,
		wing: Color = Color("F28DB2"), spot: Color = Color("FFD166")) -> float:
	var open: float = 0.35 + 0.65 * absf(cos(t * 5.0 + phase))
	for side: float in [-1.0, 1.0]:
		# Upper wing.
		var up := PackedVector2Array()
		for i in 14:
			var a: float = PI * float(i) / 13.0
			var p := Vector2(sin(a) * s * 0.46 * open, -cos(a) * s * 0.30 - s * 0.10)
			up.append(c + Vector2(side * p.x, p.y))
		up.append(c)
		ci.draw_colored_polygon(up, wing)
		# Lower wing.
		var low := PackedVector2Array()
		for i in 12:
			var a: float = PI * float(i) / 11.0
			var p := Vector2(sin(a) * s * 0.32 * open, cos(a) * -s * 0.04 + s * 0.06 + (1.0 - cos(a)) * s * 0.12)
			low.append(c + Vector2(side * p.x, p.y))
		low.append(c)
		ci.draw_colored_polygon(low, wing.darkened(0.12))
		ci.draw_circle(c + Vector2(side * s * 0.26 * open, -s * 0.20), s * 0.07 * maxf(open, 0.4), spot)
		ci.draw_circle(c + Vector2(side * s * 0.17 * open, s * 0.16), s * 0.045 * maxf(open, 0.4), Color.WHITE)
	# Body and feelers.
	_ellipse(ci, c + Vector2(0, s * 0.02), s * 0.035, s * 0.20, BODY)
	ci.draw_circle(c + Vector2(0, -s * 0.20), s * 0.05, BODY)
	for side: float in [-1.0, 1.0]:
		var end := c + Vector2(side * s * 0.12, -s * 0.38)
		ci.draw_line(c + Vector2(0, -s * 0.22), end, BODY, maxf(1.5, s * 0.015), true)
		ci.draw_circle(end, s * 0.018, BODY)
	return open


static func _ellipse(ci: CanvasItem, center: Vector2, rx: float, ry: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 18:
		var a: float = TAU * float(i) / 18.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(pts, color)


static func _sparkle(ci: CanvasItem, center: Vector2, size: float, color: Color, t: float) -> void:
	var k: float = 0.7 + 0.3 * sin(t * 6.0)
	ci.draw_line(center + Vector2(-size * k, 0), center + Vector2(size * k, 0), color, maxf(1.5, size * 0.2), true)
	ci.draw_line(center + Vector2(0, -size * k), center + Vector2(0, size * k), color, maxf(1.5, size * 0.2), true)
