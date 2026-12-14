extends Control
## SunRays - a soft warm glow with slowly turning rays, behind the one big
## button on a screen (the home ▶) or the stars at a level's end. Drawn in
## code and very light.

@export var color: Color = Color(1.0, 0.93, 0.6, 0.5)
@export var rays: int = 12
@export var speed: float = 0.12

var _angle := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	_angle = fmod(_angle + delta * speed, TAU)
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5
	for k in 4:
		var a := color
		a.a *= 0.22 * (1.0 - float(k) * 0.22)
		draw_circle(c, r * (0.42 + 0.14 * float(k)), a)
	var ray := color
	ray.a *= 0.35
	for i in rays:
		var a0 := _angle + TAU * float(i) / float(rays)
		var a1 := a0 + PI / float(rays) * 0.6
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(cos(a0), sin(a0)) * r * 0.3,
			c + Vector2(cos(a0), sin(a0)) * r,
			c + Vector2(cos(a1), sin(a1)) * r,
			c + Vector2(cos(a1), sin(a1)) * r * 0.3,
		]), ray)
