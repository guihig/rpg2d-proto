extends Node2D
## Placeholder test room (built by tools/build_test_room.gd, editable in the editor).
## The label shows window size and integer scale, to keep an eye on pixel scaling.

const SCREEN: Vector2i = Vector2i(480, 270)

@onready var _info: Label = %Info


func _process(_delta: float) -> void:
	var window: Vector2i = get_window().size
	var scale_factor: int = mini(window.x / SCREEN.x, window.y / SCREEN.y)
	_info.text = "window %dx%d  scale x%d" % [window.x, window.y, scale_factor]
