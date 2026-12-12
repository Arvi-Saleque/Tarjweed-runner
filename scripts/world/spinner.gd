extends Node3D
## Spinner - turns a node slowly about its own Z axis (the nagordola wheel).

@export var speed: float = 0.35


func _process(delta: float) -> void:
	rotation.z = wrapf(rotation.z + speed * delta, -PI, PI)
