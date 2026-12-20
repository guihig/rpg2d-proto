class_name ShakeCamera
extends Camera2D
## Trauma-based screen shake: offset = max_offset * trauma², trauma decays.

@export var max_offset: float = 4.0
@export var decay: float = 2.5

var _trauma: float = 0.0


func add_trauma(amount: float) -> void:
	_trauma = minf(1.0, _trauma + amount)


func _process(delta: float) -> void:
	if _trauma <= 0.0:
		offset = Vector2.ZERO
		return
	_trauma = maxf(0.0, _trauma - decay * delta)
	var strength: float = max_offset * _trauma * _trauma
	# Whole pixels keep the pixel art crisp while shaking.
	offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)).round() * strength
	offset = offset.round()
