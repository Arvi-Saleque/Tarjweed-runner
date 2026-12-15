extends Control
## HomeDiorama - the living 3D picture behind the home screen
## (ShowcaseWorld in its own SubViewport). show_mode() swaps the place with a
## soft white flash and a slow camera push-in.

const ShowcaseWorldScript = preload("res://scripts/ui/showcase_world.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

var _viewport: SubViewport
var _world: Node3D
var _flash: ColorRect
var _flash_tween: Tween


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := SubViewportContainer.new()
	box.stretch = true
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Low: draw the 3D at half size to keep old phones cool.
	if GraphicsSettings.get_level() == "low":
		box.stretch_shrink = 2
	add_child(box)
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.msaa_3d = Viewport.MSAA_DISABLED if GraphicsSettings.get_level() == "low" else Viewport.MSAA_2X
	box.add_child(_viewport)
	_world = Node3D.new()
	_world.set_script(ShowcaseWorldScript)
	_viewport.add_child(_world)

	_flash = ColorRect.new()
	_flash.color = Color(1.0, 0.98, 0.92, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_flash)


func show_mode(mode: String, animate: bool = true) -> void:
	if _world == null:
		return
	if not animate or str(_world.get("mode")).is_empty():
		_world.call("show_mode", mode)
		return
	if str(_world.get("mode")) == mode:
		return
	if _flash_tween:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash, "color:a", 0.85, 0.16)
	_flash_tween.tween_callback(func() -> void: _world.call("show_mode", mode))
	_flash_tween.tween_property(_flash, "color:a", 0.0, 0.45)


## Builds the picture again (after the garage changed the vehicle's look).
func rebuild(mode: String) -> void:
	if _world == null:
		return
	_world.set("mode", "")
	_world.call("show_mode", mode)
