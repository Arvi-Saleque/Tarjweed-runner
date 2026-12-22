extends RefCounted
## SoftUI - the premium prototype's small set of drawn controls. Rounded,
## soft-shadowed, lit from the top left, in the village palette; no flat
## rectangles and no beige panels. Everything is drawn in code (a few
## circles and polygons each), so it costs almost nothing on a phone.
##
##   PlayOrb    the one big ▶ (rotating soft rays, gold rim, glossy body)
##   OrbButton  a round picture button (a MapIcon or a ModeIcon inside)
##   PlaceBadge a floating round picture with a little tail, over a 3D place
##   Glow       a soft round light behind something (no shader)

const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const ModeIconScript = preload("res://scripts/ui/mode_icon.gd")

const GREEN := Color("2FA35A")
const GREEN_DARK := Color("1B6E3A")
const GOLD := Color("FFC94A")
const GOLD_DARK := Color("D98E1F")
const CREAM := Color("FFFBEF")
const INK := Color("1E3A2A")


const D = preload("res://scripts/ui/premium/soft_draw.gd")


## The one big play button.
class PlayOrb extends Button:
	var t: float = 0.0
	var press: float = 0.0
	var base_color: Color = Color("2FA35A")
	func _init() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		button_down.connect(func() -> void: press = 1.0)
	func _process(delta: float) -> void:
		t += delta
		press = move_toward(press, 0.0, delta * 4.0)
		queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5 * (1.0 - 0.06 * press) * (1.0 + 0.025 * sin(t * 2.4))
		# Soft sun rays turning slowly behind.
		for k in 12:
			var a := t * 0.25 + TAU * float(k) / 12.0
			var w := 0.11
			var p1 := c + Vector2(cos(a - w), sin(a - w)) * r * 1.02
			var p2 := c + Vector2(cos(a + w), sin(a + w)) * r * 1.02
			var p3 := c + Vector2(cos(a), sin(a)) * r * 1.42
			draw_colored_polygon(PackedVector2Array([p1, p3, p2]), Color(1.0, 0.93, 0.6, 0.28))
		draw_circle(c, r * 1.12, Color(1.0, 0.95, 0.7, 0.25), true, -1.0, true)
		SoftUI_shadow(c + Vector2(0, r * 0.86), r * 0.85)
		# Gold rim, then the glossy green body.
		draw_circle(c + Vector2(0, r * 0.06), r, Color("D98E1F"), true, -1.0, true)
		draw_circle(c, r, Color("FFC94A"), true, -1.0, true)
		draw_circle(c + Vector2(0, -r * 0.05), r * 0.95, Color("FFE08A"), true, -1.0, true)
		var body := base_color
		var br := r * 0.84
		draw_circle(c + Vector2(0, br * 0.05), br, body.darkened(0.3), true, -1.0, true)
		draw_circle(c, br * 0.97, body, true, -1.0, true)
		draw_circle(c + Vector2(0, -br * 0.1), br * 0.82, body.lightened(0.1), true, -1.0, true)
		var hl := PackedVector2Array()
		for i in 24:
			var a := PI + PI * float(i) / 23.0
			hl.append(c + Vector2(cos(a) * br * 0.72, -br * 0.22 + sin(a) * br * 0.52))
		draw_colored_polygon(hl, Color(1, 1, 1, 0.2))
		# The ▶, with a soft drop under it.
		var tri := c + Vector2(br * 0.08, 0)
		D.rounded_triangle(self, tri + Vector2(0, br * 0.06), br * 0.82, Color(0, 0.2, 0.05, 0.3))
		D.rounded_triangle(self, tri, br * 0.82, Color.WHITE)
	func SoftUI_shadow(c: Vector2, r: float) -> void:
		for k in 5:
			var f := float(k) / 4.0
			var rr := r * (1.0 + 0.12 * f)
			var pts := PackedVector2Array()
			for i in 28:
				var a := TAU * float(i) / 28.0
				pts.append(c + Vector2(cos(a) * rr, sin(a) * rr * 0.28))
			draw_colored_polygon(pts, Color(0, 0, 0, 0.09 * (1.0 - f)))


## A round picture button: glossy coloured disc, white rim, an icon.
class OrbButton extends Button:
	var t: float = 0.0
	var press: float = 0.0
	var base_color: Color = Color("3BA7D8")
	var ring: bool = false
	var base_scale: float = 1.0
	var icon_node: Control
	func setup(kind: String, color: Color, diameter: float, mode_icon: bool = false) -> OrbButton:
		base_color = color
		size = Vector2(diameter, diameter)
		custom_minimum_size = size
		pivot_offset = size * 0.5
		flat = true
		focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		icon_node = Control.new()
		icon_node.set_script(ModeIconScript if mode_icon else MapIconScript)
		icon_node.set("kind", kind)
		if not mode_icon:
			icon_node.set("draw_badge", false)
		icon_node.name = "Icon"
		icon_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var inner := diameter * (0.62 if mode_icon else 0.6)
		icon_node.position = Vector2((diameter - inner) * 0.5, (diameter - inner) * 0.5 - diameter * 0.02)
		icon_node.size = Vector2(inner, inner)
		add_child(icon_node)
		button_down.connect(func() -> void: press = 1.0)
		return self
	func _process(delta: float) -> void:
		t += delta
		if press > 0.0:
			press = move_toward(press, 0.0, delta * 5.0)
			scale = Vector2.ONE * base_scale * (1.0 - 0.08 * press)
		queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5
		draw_circle(c + Vector2(0, r * 0.12), r * 1.03, Color(0, 0, 0, 0.12))
		if ring:
			draw_circle(c, r * 1.12, Color(Color("FFC94A"), 0.6 + 0.3 * sin(t * 4.0)), true, -1.0, true)
		draw_circle(c, r, Color.WHITE, true, -1.0, true)
		D.glossy_disc(self, c, r * 0.88, base_color)


## A round picture floating over a 3D place, with a small tail that
## points down at it. It bobs gently; `follow` is where the tail points.
class PlaceBadge extends Button:
	var t: float = 0.0
	var press: float = 0.0
	var base_color: Color = Color("2E9C6A")
	var phase: float = 0.0
	var diameter: float = 120.0
	func setup(kind: String, color: Color, d: float) -> PlaceBadge:
		base_color = color
		diameter = d
		size = Vector2(d, d * 1.25)
		pivot_offset = Vector2(d * 0.5, d * 1.2)
		flat = true
		focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		var icon := Control.new()
		icon.set_script(MapIconScript)
		icon.set("kind", kind)
		icon.set("draw_badge", false)
		icon.name = "Icon"
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var inner := d * 0.62
		icon.position = Vector2((d - inner) * 0.5, (d - inner) * 0.5 - d * 0.02)
		icon.size = Vector2(inner, inner)
		add_child(icon)
		button_down.connect(func() -> void: press = 1.0)
		return self
	## Places the tail's tip at `p` (screen point of the 3D place).
	func point_at(p: Vector2) -> void:
		position = p - Vector2(diameter * 0.5, diameter * 1.22 + 8.0 * sin(t * 2.2 + phase))
	func _process(delta: float) -> void:
		t += delta
		press = move_toward(press, 0.0, delta * 5.0)
		scale = Vector2.ONE * (1.0 - 0.1 * press + 0.03 * sin(t * 2.2 + phase))
		queue_redraw()
	func _draw() -> void:
		var r := diameter * 0.5
		var c := Vector2(r, r)
		var tip := Vector2(r, diameter * 1.2)
		draw_circle(c + Vector2(0, r * 0.14), r * 1.03, Color(0, 0, 0, 0.13))
		draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.32, r * 0.7), c + Vector2(r * 0.32, r * 0.7), tip]), Color.WHITE)
		draw_circle(c, r, Color.WHITE, true, -1.0, true)
		D.glossy_disc(self, c, r * 0.87, base_color)
		# A soft halo that breathes so the child sees it can be pressed.
		draw_arc(c, r * (1.08 + 0.04 * sin(t * 3.0 + phase)), 0.0, TAU, 40, Color(1, 1, 1, 0.45), 4.0, true)


## A soft round light (a few rings that fade), drawn behind things.
class Glow extends Control:
	var color: Color = Color(1.0, 0.92, 0.55)
	var strength: float = 0.5
	var t: float = 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5
		for k in 8:
			var f := float(k) / 7.0
			draw_circle(c, r * (1.0 - f * 0.85), Color(color, strength * 0.16 * (0.6 + 0.4 * sin(t * 1.5))), true, -1.0, true)
