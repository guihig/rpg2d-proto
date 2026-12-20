extends Node2D
## Scaling test room: a 16px checkerboard over the full 480×270 screen, a 1px
## border, and a label showing window size and current integer scale.
## Pixels should stay sharp and the image should only grow in whole steps.

const TILE: int = 16
const SCREEN: Vector2i = Vector2i(480, 270)
const COLOR_A: Color = Color("1a1c2c")
const COLOR_B: Color = Color("29366f")
const BORDER: Color = Color("ef7d57")

@onready var _info: Label = %Info


func _draw() -> void:
	for y: int in range(0, SCREEN.y, TILE):
		for x: int in range(0, SCREEN.x, TILE):
			var dark: bool = ((x / TILE) + (y / TILE)) % 2 == 0
			draw_rect(Rect2(x, y, TILE, TILE), COLOR_A if dark else COLOR_B)
	# 1px border on the outermost pixels: all four sides must be visible.
	draw_rect(Rect2(0.5, 0.5, SCREEN.x - 1, SCREEN.y - 1), BORDER, false, 1.0)


func _process(_delta: float) -> void:
	var window: Vector2i = get_window().size
	var scale_factor: int = mini(window.x / SCREEN.x, window.y / SCREEN.y)
	_info.text = "window %dx%d  scale x%d" % [window.x, window.y, scale_factor]
